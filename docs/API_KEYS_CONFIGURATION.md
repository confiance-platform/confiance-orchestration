# API Keys Configuration Guide

This document contains all the required API keys and configuration variables for the Confiance Financial Platform services.

## Table of Contents
- [Email Service Configuration](#email-service-configuration)
- [Twilio OTP/SMS Configuration](#twilio-otpsms-configuration)
- [Cloudinary File Upload Configuration](#cloudinary-file-upload-configuration)
- [Razorpay Payment Gateway Configuration](#razorpay-payment-gateway-configuration)
- [Environment Variables Summary](#environment-variables-summary)

---

## Email Service Configuration

The email service supports multiple providers. You can switch between them by setting the `EMAIL_PROVIDER` environment variable.

### Option 1: SMTP (Gmail / Custom SMTP)

**Provider:** `smtp` (default)

| Variable | Description | Required | Example |
|----------|-------------|----------|---------|
| `EMAIL_PROVIDER` | Email provider to use | No | `smtp` |
| `MAIL_HOST` | SMTP server hostname | Yes | `smtp.gmail.com` |
| `MAIL_PORT` | SMTP server port | Yes | `587` |
| `MAIL_USERNAME` | SMTP username/email | Yes | `your-email@gmail.com` |
| `MAIL_PASSWORD` | SMTP password/app password | Yes | `your-app-password` |
| `EMAIL_FROM_ADDRESS` | Sender email address | No | `noreply@confiance.com` |
| `EMAIL_FROM_NAME` | Sender display name | No | `Confiance Financial` |

**For Gmail:**
1. Go to Google Account → Security → 2-Step Verification → App passwords
2. Generate a new app password for "Mail"
3. Use that password as `MAIL_PASSWORD`

### Option 2: SendGrid

**Provider:** `sendgrid`

| Variable | Description | Required | Example |
|----------|-------------|----------|---------|
| `EMAIL_PROVIDER` | Set to `sendgrid` | Yes | `sendgrid` |
| `SENDGRID_API_KEY` | SendGrid API key | Yes | `SG.xxxxxx...` |
| `EMAIL_FROM_ADDRESS` | Verified sender email | Yes | `noreply@yourdomain.com` |
| `EMAIL_FROM_NAME` | Sender display name | No | `Confiance Financial` |

**To get SendGrid API Key:**
1. Sign up at [SendGrid](https://sendgrid.com)
2. Go to Settings → API Keys → Create API Key
3. Give it "Full Access" or "Mail Send" permissions
4. Copy the API key (shown only once)

### Option 3: AWS SES

**Provider:** `aws-ses`

| Variable | Description | Required | Example |
|----------|-------------|----------|---------|
| `EMAIL_PROVIDER` | Set to `aws-ses` | Yes | `aws-ses` |
| `AWS_SES_REGION` | AWS region | Yes | `ap-south-1` |
| `AWS_ACCESS_KEY` | AWS Access Key ID | Yes | `AKIAIOSFODNN7...` |
| `AWS_SECRET_KEY` | AWS Secret Access Key | Yes | `wJalrXUtnFE...` |
| `EMAIL_FROM_ADDRESS` | Verified sender email | Yes | `noreply@yourdomain.com` |

---

## Twilio OTP/SMS Configuration

Used for sending OTP via SMS for phone verification, 2FA, etc.

| Variable | Description | Required | Example |
|----------|-------------|----------|---------|
| `OTP_PROVIDER` | OTP provider | No | `twilio` (default) |
| `TWILIO_ACCOUNT_SID` | Twilio Account SID | Yes | `ACxxxxxxxx...` |
| `TWILIO_AUTH_TOKEN` | Twilio Auth Token | Yes | `your_auth_token` |
| `TWILIO_PHONE_NUMBER` | Twilio phone number | Yes | `+1234567890` |
| `TWILIO_VERIFY_SERVICE_SID` | Twilio Verify Service SID | Yes | `VAxxxxxxxx...` |
| `OTP_LENGTH` | OTP code length | No | `6` (default) |
| `OTP_EXPIRY_MINUTES` | OTP expiry time in minutes | No | `5` (default) |
| `OTP_MAX_ATTEMPTS` | Max verification attempts | No | `3` (default) |

**To get Twilio credentials:**

1. Sign up at [Twilio](https://www.twilio.com)
2. From the Twilio Console Dashboard:
   - Copy **Account SID** → `TWILIO_ACCOUNT_SID`
   - Copy **Auth Token** → `TWILIO_AUTH_TOKEN`
3. Buy a phone number:
   - Go to Phone Numbers → Buy a Number
   - Copy the number → `TWILIO_PHONE_NUMBER`
4. Create Verify Service:
   - Go to Verify → Services → Create new Service
   - Name it "Confiance OTP" or similar
   - Copy the **Service SID** → `TWILIO_VERIFY_SERVICE_SID`

**Test Mode:**
- For testing without sending actual SMS, you can use Twilio's test credentials
- In test mode, use phone number `+15005550006` which always succeeds

---

## Cloudinary File Upload Configuration

Used for uploading images, documents, and videos.

| Variable | Description | Required | Example |
|----------|-------------|----------|---------|
| `CLOUDINARY_CLOUD_NAME` | Cloudinary cloud name | Yes | `your-cloud-name` |
| `CLOUDINARY_API_KEY` | Cloudinary API key | Yes | `123456789012345` |
| `CLOUDINARY_API_SECRET` | Cloudinary API secret | Yes | `abcdefghijk...` |
| `CLOUDINARY_FOLDER` | Default upload folder | No | `confiance` (default) |
| `CLOUDINARY_MAX_FILE_SIZE` | Max file size in bytes | No | `10485760` (10MB default) |

**To get Cloudinary credentials:**

1. Sign up at [Cloudinary](https://cloudinary.com)
2. From the Cloudinary Console Dashboard:
   - Find **Cloud Name** → `CLOUDINARY_CLOUD_NAME`
   - Find **API Key** → `CLOUDINARY_API_KEY`
   - Find **API Secret** → `CLOUDINARY_API_SECRET`

**File Type Support:**
- **Images:** jpg, jpeg, png, gif, webp, svg
- **Documents:** pdf, doc, docx, xls, xlsx, ppt, pptx, txt, csv
- **Videos:** mp4, avi, mov, wmv, mkv

---

## Razorpay Payment Gateway Configuration

Used for processing payments.

| Variable | Description | Required | Example |
|----------|-------------|----------|---------|
| `RAZORPAY_KEY_ID` | Razorpay Key ID | Yes | `rzp_test_xxxxx` or `rzp_live_xxxxx` |
| `RAZORPAY_KEY_SECRET` | Razorpay Key Secret | Yes | `your_key_secret` |
| `RAZORPAY_WEBHOOK_SECRET` | Webhook signature secret | Yes | `your_webhook_secret` |
| `RAZORPAY_CURRENCY` | Default currency | No | `INR` (default) |

**To get Razorpay credentials:**

1. Sign up at [Razorpay](https://razorpay.com)
2. Go to Account & Settings → API Keys
3. For Test Mode:
   - Generate Test API Keys
   - Copy **Key ID** → `RAZORPAY_KEY_ID`
   - Copy **Key Secret** → `RAZORPAY_KEY_SECRET`
4. For Live Mode:
   - Complete KYC verification
   - Generate Live API Keys
   - Use `rzp_live_` prefixed keys

**Setting up Webhooks:**

1. Go to Account & Settings → Webhooks
2. Add New Webhook:
   - URL: `https://your-domain.com/api/v1/payments/webhook`
   - Events to subscribe:
     - `payment.authorized`
     - `payment.captured`
     - `payment.failed`
     - `refund.created`
3. Copy the **Webhook Secret** → `RAZORPAY_WEBHOOK_SECRET`

---

## Environment Variables Summary

### .env file template

```bash
# ===========================================
# EMAIL CONFIGURATION
# ===========================================
EMAIL_PROVIDER=smtp
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USERNAME=your-email@gmail.com
MAIL_PASSWORD=your-app-password
EMAIL_FROM_ADDRESS=noreply@confiance.com
EMAIL_FROM_NAME=Confiance Financial

# SendGrid (Alternative)
# EMAIL_PROVIDER=sendgrid
# SENDGRID_API_KEY=SG.xxxxxx...

# AWS SES (Alternative)
# EMAIL_PROVIDER=aws-ses
# AWS_SES_REGION=ap-south-1
# AWS_ACCESS_KEY=AKIAIOSFODNN7EXAMPLE
# AWS_SECRET_KEY=wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY

# ===========================================
# TWILIO OTP/SMS CONFIGURATION
# ===========================================
OTP_PROVIDER=twilio
TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
TWILIO_AUTH_TOKEN=your_auth_token_here
TWILIO_PHONE_NUMBER=+1234567890
TWILIO_VERIFY_SERVICE_SID=VAxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx

# OTP Settings
OTP_LENGTH=6
OTP_EXPIRY_MINUTES=5
OTP_MAX_ATTEMPTS=3

# ===========================================
# CLOUDINARY CONFIGURATION
# ===========================================
CLOUDINARY_CLOUD_NAME=your-cloud-name
CLOUDINARY_API_KEY=123456789012345
CLOUDINARY_API_SECRET=abcdefghijklmnopqrstuvwx
CLOUDINARY_FOLDER=confiance
CLOUDINARY_MAX_FILE_SIZE=10485760

# ===========================================
# RAZORPAY CONFIGURATION
# ===========================================
# Test Mode
RAZORPAY_KEY_ID=rzp_test_xxxxxxxxxx
RAZORPAY_KEY_SECRET=your_test_key_secret
RAZORPAY_WEBHOOK_SECRET=your_webhook_secret
RAZORPAY_CURRENCY=INR

# Live Mode (replace test keys)
# RAZORPAY_KEY_ID=rzp_live_xxxxxxxxxx
# RAZORPAY_KEY_SECRET=your_live_key_secret

# ===========================================
# DATABASE CONFIGURATION
# ===========================================
MYSQL_HOST=localhost
MYSQL_PORT=3306
MYSQL_USERNAME=root
MYSQL_PASSWORD=root

# ===========================================
# REDIS CONFIGURATION
# ===========================================
SPRING_REDIS_HOST=localhost
SPRING_REDIS_PORT=6379
SPRING_REDIS_PASSWORD=

# ===========================================
# JWT CONFIGURATION
# ===========================================
JWT_SECRET=confianceSecretKeyForJWTTokenGenerationAndValidation2024
JWT_EXPIRATION=86400000
```

---

## Docker Compose Environment Variables

Add these to your `docker-compose.yml` under the notification-service:

```yaml
notification-service:
  environment:
    # Email
    - EMAIL_PROVIDER=${EMAIL_PROVIDER:-smtp}
    - MAIL_HOST=${MAIL_HOST:-smtp.gmail.com}
    - MAIL_PORT=${MAIL_PORT:-587}
    - MAIL_USERNAME=${MAIL_USERNAME}
    - MAIL_PASSWORD=${MAIL_PASSWORD}
    - EMAIL_FROM_ADDRESS=${EMAIL_FROM_ADDRESS:-noreply@confiance.com}
    - SENDGRID_API_KEY=${SENDGRID_API_KEY:-}

    # Twilio
    - TWILIO_ACCOUNT_SID=${TWILIO_ACCOUNT_SID}
    - TWILIO_AUTH_TOKEN=${TWILIO_AUTH_TOKEN}
    - TWILIO_PHONE_NUMBER=${TWILIO_PHONE_NUMBER}
    - TWILIO_VERIFY_SERVICE_SID=${TWILIO_VERIFY_SERVICE_SID}

    # Cloudinary
    - CLOUDINARY_CLOUD_NAME=${CLOUDINARY_CLOUD_NAME}
    - CLOUDINARY_API_KEY=${CLOUDINARY_API_KEY}
    - CLOUDINARY_API_SECRET=${CLOUDINARY_API_SECRET}

    # Razorpay
    - RAZORPAY_KEY_ID=${RAZORPAY_KEY_ID}
    - RAZORPAY_KEY_SECRET=${RAZORPAY_KEY_SECRET}
    - RAZORPAY_WEBHOOK_SECRET=${RAZORPAY_WEBHOOK_SECRET}
```

---

## API Endpoints

### Email Service
- `POST /api/v1/notifications/send-email` - Send email
- `POST /api/v1/notifications/send-email/simple` - Send simple text email
- `POST /api/v1/notifications/send-email/template` - Send templated email
- `POST /api/v1/notifications/send-email/async` - Send email asynchronously

### OTP Service
- `POST /api/v1/otp/send` - Send OTP
- `POST /api/v1/otp/verify` - Verify OTP
- `POST /api/v1/otp/resend` - Resend OTP

### File Upload Service
- `POST /api/v1/files/upload/image` - Upload image
- `POST /api/v1/files/upload/document` - Upload document
- `POST /api/v1/files/upload/video` - Upload video
- `POST /api/v1/files/upload` - Upload any file
- `GET /api/v1/files/{publicId}` - Get file details
- `GET /api/v1/files/entity/{entityType}/{entityId}` - Get files by entity
- `DELETE /api/v1/files/{publicId}` - Delete file

### Payment Service
- `POST /api/v1/payments/create-order` - Create payment order
- `POST /api/v1/payments/verify` - Verify payment
- `GET /api/v1/payments/order/{orderId}` - Get payment by order ID
- `GET /api/v1/payments/user/{userId}` - Get user payments
- `POST /api/v1/payments/refund/{razorpayPaymentId}` - Refund payment
- `POST /api/v1/payments/webhook` - Razorpay webhook endpoint

---

## Security Notes

1. **Never commit API keys to version control**
2. Use environment variables or secrets management
3. For production, use:
   - AWS Secrets Manager
   - HashiCorp Vault
   - Kubernetes Secrets
4. Rotate keys periodically
5. Use test/sandbox keys for development
6. Enable webhook signature verification
7. Use HTTPS in production

---

## Troubleshooting

### Email not sending
- Check SMTP credentials
- For Gmail, ensure "Less secure app access" is enabled or use App Passwords
- Verify sender email is verified (for SendGrid/SES)

### OTP not received
- Verify Twilio credentials
- Check phone number format (include country code)
- Ensure Twilio account has sufficient balance
- Check Twilio logs for errors

### File upload failing
- Verify Cloudinary credentials
- Check file size limits
- Ensure file type is allowed

### Payment issues
- Verify Razorpay API keys (test vs live)
- Check webhook URL is accessible
- Verify webhook signature secret
- Review Razorpay dashboard for error logs
