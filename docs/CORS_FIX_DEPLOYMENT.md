# CORS Fix Deployment Guide

## Problem Summary

Your API is working in Postman but failing with CORS errors from browser-based frontends (localhost:5173 and Vercel deployment).

**Root Cause:** API Gateway had wildcard CORS configuration (`allowedOrigins: "*"`) with `allowCredentials: false`, which doesn't work properly with modern browsers when sending Authorization headers.

## What Was Changed

### File: `api-gateway/src/main/resources/application.yml`

**Before:**
```yaml
globalcors:
  corsConfigurations:
    '[/**]':
      allowedOrigins: "*"
      allowedMethods: [GET, POST, PUT, DELETE, PATCH, OPTIONS]
      allowedHeaders: "*"
      allowCredentials: false
```

**After:**
```yaml
globalcors:
  corsConfigurations:
    '[/**]':
      allowedOriginPatterns:
        - "http://localhost:*"
        - "https://frontend-two-wheat-xx7if4udbl.vercel.app"
        - "https://confiance-application*.app.runonflux.io"
        - "https://*.vercel.app"
      allowedMethods:
        - GET
        - POST
        - PUT
        - DELETE
        - PATCH
        - OPTIONS
      allowedHeaders:
        - "*"
      exposedHeaders:
        - "Authorization"
        - "Content-Type"
      allowCredentials: true
      maxAge: 3600
```

**Key Changes:**
1. ✅ Changed `allowedOrigins` to `allowedOriginPatterns` (supports wildcards properly)
2. ✅ Added specific frontend URLs:
   - `http://localhost:*` - All localhost ports (dev environment)
   - Your Vercel deployment URL
   - Flux deployment URLs
   - All Vercel subdomains
3. ✅ Set `allowCredentials: true` - Allows Authorization headers (JWT tokens)
4. ✅ Added `exposedHeaders` - Allows frontend to read these headers
5. ✅ Added `maxAge: 3600` - Caches preflight requests for 1 hour

---

## Deployment Steps

### Option 1: Quick Rebuild Using Docker (Recommended)

```bash
# 1. Navigate to api-gateway directory
cd api-gateway

# 2. Build the service locally
mvn clean package -DskipTests

# 3. Build Docker image
docker build -t rahulb15/confiance-api-gateway:latest .

# 4. Push to Docker Hub
docker push rahulb15/confiance-api-gateway:latest

# 5. Go back to root
cd ..
```

### Option 2: Use GitHub Actions (Automated)

```bash
# 1. Commit and push changes
cd api-gateway
git add src/main/resources/application.yml
git commit -m "Fix CORS configuration for frontend integration"
git push origin main

# 2. GitHub Actions will automatically:
#    - Build the API Gateway
#    - Create Docker image
#    - Push to Docker Hub (rahulb15/confiance-api-gateway:latest)
```

### Option 3: Full Rebuild All Services

```bash
# Use the provided script
cd scripts
./push-all-repos.sh
```

---

## Update Flux Deployment

### Method 1: Restart Service (Quickest)

1. Go to Flux Dashboard: https://cloud.runonflux.com
2. Find your `confiance-application` app
3. Locate the `confiancegateway` component
4. Click **Restart** or **Redeploy**
5. Flux will pull the latest `rahulb15/confiance-api-gateway:latest` image

### Method 2: Full Redeployment

If restart doesn't work, redeploy the entire application:

1. Go to Flux Dashboard
2. **Stop** the `confiance-application` app
3. **Delete** the app (volumes will be preserved)
4. Upload `flux-deployment-fixed.yml` again
5. Deploy the application

---

## Verify the Fix

### Step 1: Check API Gateway is Running

```bash
# Via Flux URL (replace with your actual Flux URL)
curl https://confiance-application_8080.app.runonflux.io/actuator/health

# Expected response:
{"status":"UP"}
```

### Step 2: Test CORS from Browser Console

Open your browser console (F12) on your frontend page and run:

```javascript
// Test from localhost:5173 or Vercel deployment
fetch('https://confiance-application_8080.app.runonflux.io/api/v1/auth/login', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  credentials: 'include',
  body: JSON.stringify({
    username: 'testuser',
    password: 'Test123!'
  })
})
.then(response => response.json())
.then(data => console.log('Success:', data))
.catch(error => console.error('Error:', error));
```

**If CORS is fixed:** You'll see the response or authentication error (401), not a CORS error.

**If CORS still fails:** You'll see `Access to fetch at '...' from origin '...' has been blocked by CORS policy`

### Step 3: Test with Axios (Frontend Code)

```javascript
import axios from 'axios';

const API_BASE_URL = 'https://confiance-application_8080.app.runonflux.io';

// Configure axios with credentials
const apiClient = axios.create({
  baseURL: API_BASE_URL,
  withCredentials: true,
  headers: {
    'Content-Type': 'application/json',
  }
});

// Test login
apiClient.post('/api/v1/auth/login', {
  username: 'testuser',
  password: 'Test123!'
})
.then(response => {
  console.log('Login success:', response.data);

  // Store JWT token
  const token = response.data.token;
  localStorage.setItem('authToken', token);

  // Make authenticated request
  return apiClient.get('/api/v1/users/profile', {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
})
.then(response => {
  console.log('Profile:', response.data);
})
.catch(error => {
  console.error('Error:', error.response || error);
});
```

---

## Frontend Integration

### Update Frontend Environment Variables

**For Vite/React (.env)**
```env
VITE_API_BASE_URL=https://confiance-application_8080.app.runonflux.io
```

**For Next.js (.env.local)**
```env
NEXT_PUBLIC_API_BASE_URL=https://confiance-application_8080.app.runonflux.io
```

### Configure Axios in Frontend

**Create `src/api/client.js`:**
```javascript
import axios from 'axios';

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL ||
                    process.env.NEXT_PUBLIC_API_BASE_URL ||
                    'https://confiance-application_8080.app.runonflux.io';

const apiClient = axios.create({
  baseURL: API_BASE_URL,
  withCredentials: true,
  headers: {
    'Content-Type': 'application/json',
  }
});

// Add request interceptor to add JWT token
apiClient.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('authToken');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

// Add response interceptor to handle errors
apiClient.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Token expired or invalid
      localStorage.removeItem('authToken');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

export default apiClient;
```

**Usage in Components:**
```javascript
import apiClient from './api/client';

// Login
const login = async (username, password) => {
  try {
    const response = await apiClient.post('/api/v1/auth/login', {
      username,
      password
    });

    localStorage.setItem('authToken', response.data.token);
    return response.data;
  } catch (error) {
    console.error('Login failed:', error);
    throw error;
  }
};

// Get profile
const getProfile = async () => {
  try {
    const response = await apiClient.get('/api/v1/users/profile');
    return response.data;
  } catch (error) {
    console.error('Failed to fetch profile:', error);
    throw error;
  }
};
```

---

## Troubleshooting

### Issue 1: Still Getting CORS Errors

**Possible Causes:**
1. Old Docker image still running on Flux
2. Browser cache

**Solutions:**
```bash
# 1. Verify new image was pushed
docker pull rahulb15/confiance-api-gateway:latest
docker inspect rahulb15/confiance-api-gateway:latest | grep Created

# 2. Hard restart Flux service
#    - Stop service
#    - Wait 30 seconds
#    - Start service

# 3. Clear browser cache
#    - Chrome: Ctrl+Shift+Delete
#    - Firefox: Ctrl+Shift+Delete
#    - Clear "Cached images and files"
```

### Issue 2: OPTIONS Preflight Failing

**Symptom:** Browser shows CORS error on preflight request

**Check:**
```bash
# Test OPTIONS request
curl -X OPTIONS \
  https://confiance-application_8080.app.runonflux.io/api/v1/auth/login \
  -H "Origin: https://frontend-two-wheat-xx7if4udbl.vercel.app" \
  -H "Access-Control-Request-Method: POST" \
  -H "Access-Control-Request-Headers: Content-Type,Authorization" \
  -v
```

**Expected headers in response:**
```
Access-Control-Allow-Origin: https://frontend-two-wheat-xx7if4udbl.vercel.app
Access-Control-Allow-Methods: GET,POST,PUT,DELETE,PATCH,OPTIONS
Access-Control-Allow-Headers: *
Access-Control-Allow-Credentials: true
Access-Control-Max-Age: 3600
```

### Issue 3: Credentials Not Being Sent

**Symptom:** Authorization header missing in backend

**Fix in Frontend:**
```javascript
// Ensure withCredentials is set
axios.create({
  baseURL: API_BASE_URL,
  withCredentials: true  // CRITICAL!
});

// For fetch API
fetch(url, {
  credentials: 'include'  // CRITICAL!
});
```

### Issue 4: Need to Add More Origins

If you deploy to a new domain, update the configuration:

```yaml
# api-gateway/src/main/resources/application.yml
allowedOriginPatterns:
  - "http://localhost:*"
  - "https://frontend-two-wheat-xx7if4udbl.vercel.app"
  - "https://confiance-application*.app.runonflux.io"
  - "https://*.vercel.app"
  - "https://your-new-domain.com"  # Add here
```

Then rebuild and redeploy the API Gateway.

---

## Testing Checklist

- [ ] API Gateway rebuilt with new CORS config
- [ ] Docker image pushed to Docker Hub
- [ ] Flux deployment restarted/redeployed
- [ ] Health check passes: `/actuator/health`
- [ ] OPTIONS preflight works from browser
- [ ] POST /api/v1/auth/login works from localhost:5173
- [ ] POST /api/v1/auth/login works from Vercel deployment
- [ ] Authenticated requests work (with Authorization header)
- [ ] No CORS errors in browser console
- [ ] Frontend successfully receives responses

---

## Quick Reference

**API Gateway Docker Image:**
```
rahulb15/confiance-api-gateway:latest
```

**Flux Deployment URL:**
```
https://confiance-application_8080.app.runonflux.io
```

**Frontend URLs:**
```
http://localhost:5173
https://frontend-two-wheat-xx7if4udbl.vercel.app
```

**API Endpoints:**
```
POST /api/v1/auth/register
POST /api/v1/auth/login
GET  /api/v1/users/profile
GET  /api/v1/investments
GET  /api/v1/portfolio/my-portfolio
```

---

## Summary

1. ✅ **Fixed CORS configuration** in API Gateway
2. ✅ **Enabled credentials** for Authorization headers
3. ✅ **Whitelisted specific origins** (localhost, Vercel, Flux)
4. ✅ **Added exposed headers** for Authorization
5. ✅ **Set maxAge** for preflight caching

**Next Steps:**
1. Build and push new API Gateway image
2. Restart/redeploy on Flux
3. Test from your frontend
4. Verify no CORS errors

---

**Last Updated:** January 10, 2026
**Status:** Ready for deployment
**Service:** API Gateway (Port 8080)
