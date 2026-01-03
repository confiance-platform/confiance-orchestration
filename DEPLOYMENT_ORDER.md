# GitHub Actions Deployment Order

## Critical: Build Order Matters!

Services have dependencies on each other. You **MUST** publish in this order:

```
1. confiance-parent (POM only) ✅ ALREADY DONE
       ↓
2. common-lib (JAR library) ⏳ DO THIS NEXT
       ↓
3. All 9 services (any order) ⏳ WAIT FOR #2
```

## Why Order Matters

**Problem:** Maven needs to download dependencies before building.

- `common-lib` depends on `confiance-parent` POM
- **ALL services depend on `common-lib` JAR**
- If `common-lib` isn't published, service builds FAIL with:
  ```
  Could not find artifact com.confiance:common-lib:jar:1.0.0
  ```

## Deployment Steps

### Step 1: Publish confiance-parent (DONE ✅)

Already published to: `com.confiance.confiance-parent`

### Step 2: Publish common-lib (DO THIS NOW!)

**Option A: Manual Trigger**
1. Go to: https://github.com/confiance-platform/confiance-common-lib
2. Actions → "Publish Common Lib" → "Run workflow"

**Option B: Git Push**
```bash
cd /path/to/confiance-backend
git add common-lib/
git commit -m "Publish common-lib to GitHub Packages"
git push origin main
```

**Verify:**
- Workflow succeeds with green checkmark ✅
- Package appears at: https://github.com/orgs/confiance-platform/packages
- Set package visibility to **PUBLIC**

### Step 3: Build Services (After Step 2 Completes)

Once `common-lib` is published, push any service:

```bash
git add user-service/
git commit -m "Update user-service"
git push origin main
```

The workflow will:
1. Download `confiance-parent` from GitHub Packages ✅
2. Download `common-lib` from GitHub Packages ✅ (now available!)
3. Build successfully ✅

## Troubleshooting

### Error: "Could not find artifact com.confiance:common-lib"

**Cause:** common-lib not published yet

**Solution:**
1. Publish common-lib first (see Step 2 above)
2. Ensure package is PUBLIC
3. Retry service build

### Error: "Could not find artifact com.confiance:confiance-parent"

**Cause:** confiance-parent not published or not PUBLIC

**Solution:**
1. Check: https://github.com/orgs/confiance-platform/packages
2. Verify `com.confiance.confiance-parent` exists
3. Set visibility to PUBLIC

## Checking Build Status

### Check Published Packages

Visit: https://github.com/orgs/confiance-platform/packages

You should see:
- ✅ `com.confiance.confiance-parent` (version 1.0.0)
- ⏳ `com.confiance.confiance-common-lib` (version 1.0.0) ← MUST BE HERE

### Check Workflow Status

For each repository, check Actions tab:
- Green ✅ = Success
- Red ❌ = Failed (check logs)
- Yellow ⏳ = Running

## Build Order Diagram

```
┌─────────────────────┐
│ confiance-parent    │ ← 1. Publish first (DONE ✅)
│ (POM only)          │
└──────────┬──────────┘
           │
           ↓
┌─────────────────────┐
│ common-lib          │ ← 2. Publish second (DO NOW!)
│ (JAR library)       │
└──────────┬──────────┘
           │
           ├─────────────────────────────────┐
           │                                 │
           ↓                                 ↓
┌─────────────────────┐         ┌─────────────────────┐
│ discovery-service   │         │ config-service      │
└─────────────────────┘         └─────────────────────┘
           ↓                                 ↓
┌─────────────────────┐         ┌─────────────────────┐
│ api-gateway         │         │ auth-service        │
└─────────────────────┘         └─────────────────────┘
           ↓                                 ↓
┌─────────────────────┐         ┌─────────────────────┐
│ user-service        │ ... (and 4 more services)
└─────────────────────┘
```

## Quick Reference

### ✅ Already Published
- confiance-parent

### ⏳ Must Publish Next
- common-lib

### ⏳ Can Publish After common-lib
- discovery-service
- config-service
- api-gateway
- auth-service
- user-service
- notification-service
- investment-service
- transaction-service
- portfolio-service

---

**Remember: Always publish common-lib BEFORE building any service!**