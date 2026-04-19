# Notification Service API Documentation

Base URL: `http://localhost:8080` (via API Gateway)

---

## Table of Contents
- [OTP Service](#otp-service)
- [Email Service](#email-service)
- [File Upload Service](#file-upload-service)
- [Payment Service (Razorpay)](#payment-service-razorpay)

---

## OTP Service

### 1. Send OTP

Send OTP to phone number or email.

**Endpoint:** `POST /api/v1/otp/send`

**Authentication:** Not required (Public)

**Request Body:**
```json
{
  "identifier": "+919717806407",
  "purpose": "REGISTRATION",
  "userId": 1,
  "countryCode": "+91"
}
```

**Parameters:**
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| identifier | string | Yes | Phone number (with country code) or email |
| purpose | string | Yes | Purpose of OTP (see below) |
| userId | number | No | User ID if available |
| countryCode | string | No | Country code (e.g., +91) |

**OTP Purpose Values:**
- `REGISTRATION` - New user registration
- `LOGIN` - Login verification
- `PASSWORD_RESET` - Password reset
- `PHONE_VERIFICATION` - Phone number verification
- `EMAIL_VERIFICATION` - Email verification
- `TRANSACTION` - Transaction verification
- `TWO_FACTOR_AUTH` - 2FA authentication

**Response (Success):**
```json
{
  "success": true,
  "message": "OTP sent successfully",
  "data": {
    "identifier": "+919717806407",
    "status": "SENT",
    "message": "OTP sent successfully",
    "expiresAt": "2026-01-16T21:29:10.237358168",
    "remainingAttempts": 3
  },
  "timestamp": "2026-01-16T21:24:10.249599376"
}
```

**Response (Error):**
```json
{
  "success": false,
  "message": "Failed to send OTP",
  "error": "Rate limit exceeded. Please try again later.",
  "timestamp": "2026-01-16T21:24:10.249599376"
}
```

---

### 2. Verify OTP

Verify the OTP entered by user.

**Endpoint:** `POST /api/v1/otp/verify`

**Authentication:** Not required (Public)

**Request Body:**
```json
{
  "identifier": "+919717806407",
  "otp": "123456",
  "purpose": "REGISTRATION"
}
```

**Parameters:**
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| identifier | string | Yes | Phone number or email used to send OTP |
| otp | string | Yes | 6-digit OTP code |
| purpose | string | Yes | Must match the purpose used when sending |

**Response (Success):**
```json
{
  "success": true,
  "message": "OTP verified successfully",
  "data": {
    "identifier": "+919717806407",
    "verified": true,
    "message": "OTP verified successfully"
  },
  "timestamp": "2026-01-16T21:25:10.249599376"
}
```

**Response (Error):**
```json
{
  "success": false,
  "message": "OTP verification failed",
  "error": "Invalid OTP",
  "timestamp": "2026-01-16T21:25:10.249599376"
}
```

---

### 3. Resend OTP

Resend OTP to the same identifier.

**Endpoint:** `POST /api/v1/otp/resend`

**Authentication:** Not required (Public)

**Request Body:**
```json
{
  "identifier": "+919717806407",
  "purpose": "REGISTRATION"
}
```

**Response:** Same as Send OTP

---

## Email Service

### 1. Send Simple Email

Send a simple text email.

**Endpoint:** `POST /api/v1/notifications/email/simple`

**Authentication:** Required (Bearer Token)

**Headers:**
```
Authorization: Bearer <access_token>
Content-Type: application/json
```

**Request Body:**
```json
{
  "to": "user@example.com",
  "subject": "Welcome to Confiance",
  "body": "Thank you for registering with us!"
}
```

**Parameters:**
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| to | string | Yes | Recipient email address |
| subject | string | Yes | Email subject |
| body | string | Yes | Email body (plain text) |
| cc | string[] | No | CC recipients |
| bcc | string[] | No | BCC recipients |

**Response (Success):**
```json
{
  "success": true,
  "message": "Email sent successfully",
  "data": {
    "messageId": "abc123",
    "to": "user@example.com",
    "status": "SENT"
  },
  "timestamp": "2026-01-16T21:24:10.249599376"
}
```

---

### 2. Send Template Email

Send email using predefined templates.

**Endpoint:** `POST /api/v1/notifications/email/template`

**Authentication:** Required (Bearer Token)

**Request Body:**
```json
{
  "to": "user@example.com",
  "templateName": "welcome",
  "variables": {
    "userName": "John Doe",
    "activationLink": "https://confiance.com/activate?token=xyz"
  }
}
```

**Available Templates:**
- `welcome` - Welcome email for new users
- `otp` - OTP verification email
- `payment-success` - Payment confirmation email
- `password-reset` - Password reset email

**Parameters:**
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| to | string | Yes | Recipient email address |
| templateName | string | Yes | Name of email template |
| variables | object | Yes | Template variables |
| subject | string | No | Override template subject |

**Response:** Same as Simple Email

---

### 3. Send Email with Attachment

**Endpoint:** `POST /api/v1/notifications/email/attachment`

**Authentication:** Required (Bearer Token)

**Content-Type:** `multipart/form-data`

**Form Data:**
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| to | string | Yes | Recipient email |
| subject | string | Yes | Email subject |
| body | string | Yes | Email body |
| attachments | file[] | Yes | File attachments |

---

## File Upload Service

### 1. Upload Image

Upload image files (jpg, jpeg, png, gif, webp, svg).

**Endpoint:** `POST /api/v1/files/upload/image`

**Authentication:** Required (Bearer Token)

**Content-Type:** `multipart/form-data`

**Form Data:**
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| file | file | Yes | Image file (max 10MB) |
| userId | number | No | User ID |
| folder | string | No | Custom folder name |
| entityType | string | No | Entity type (e.g., "user", "kyc") |
| entityId | number | No | Entity ID |

**cURL Example:**
```bash
curl -X POST http://localhost:8080/api/v1/files/upload/image \
  -H "Authorization: Bearer <access_token>" \
  -F "file=@/path/to/image.jpg" \
  -F "userId=1" \
  -F "entityType=profile" \
  -F "entityId=1"
```

**Response (Success):**
```json
{
  "success": true,
  "message": "File uploaded successfully",
  "data": {
    "fileId": "1",
    "publicId": "confiance/abc123-def456",
    "url": "http://res.cloudinary.com/dh187xay8/image/upload/v123/confiance/abc123.jpg",
    "secureUrl": "https://res.cloudinary.com/dh187xay8/image/upload/v123/confiance/abc123.jpg",
    "fileName": "confiance/abc123-def456",
    "originalFileName": "profile.jpg",
    "fileType": "IMAGE",
    "format": "jpg",
    "size": 102400,
    "width": 800,
    "height": 600,
    "folder": "confiance",
    "uploadedAt": "2026-01-16T21:24:49.419348422"
  },
  "timestamp": "2026-01-16T21:24:49.435006839"
}
```

---

### 2. Upload Document

Upload document files (pdf, doc, docx, xls, xlsx, ppt, pptx, txt, csv).

**Endpoint:** `POST /api/v1/files/upload/document`

**Authentication:** Required (Bearer Token)

**Content-Type:** `multipart/form-data`

**Form Data:** Same as Upload Image

**cURL Example:**
```bash
curl -X POST http://localhost:8080/api/v1/files/upload/document \
  -H "Authorization: Bearer <access_token>" \
  -F "file=@/path/to/document.pdf" \
  -F "userId=1" \
  -F "entityType=kyc" \
  -F "entityId=1"
```

---

### 3. Upload Video

Upload video files (mp4, avi, mov, wmv, mkv).

**Endpoint:** `POST /api/v1/files/upload/video`

**Authentication:** Required (Bearer Token)

**Content-Type:** `multipart/form-data`

**Form Data:** Same as Upload Image

---

### 4. Upload Any File

Auto-detect file type and upload.

**Endpoint:** `POST /api/v1/files/upload`

**Authentication:** Required (Bearer Token)

**Content-Type:** `multipart/form-data`

**Form Data:** Same as Upload Image

---

### 5. Get File by Public ID

**Endpoint:** `GET /api/v1/files/{publicId}`

**Authentication:** Required (Bearer Token)

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| publicId | string | Cloudinary public ID |

**Response:** Same as Upload response

---

### 6. Get Files by Entity

Get all files associated with an entity.

**Endpoint:** `GET /api/v1/files/entity/{entityType}/{entityId}`

**Authentication:** Required (Bearer Token)

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| entityType | string | Entity type (e.g., "user", "kyc") |
| entityId | number | Entity ID |

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "fileId": "1",
      "publicId": "confiance/abc123",
      "secureUrl": "https://...",
      "fileType": "IMAGE",
      ...
    }
  ],
  "timestamp": "2026-01-16T21:24:49.435006839"
}
```

---

### 7. Delete File

**Endpoint:** `DELETE /api/v1/files/{publicId}`

**Authentication:** Required (Bearer Token)

**Response:**
```json
{
  "success": true,
  "message": "File deleted successfully",
  "timestamp": "2026-01-16T21:24:49.435006839"
}
```

---

## Payment Service (Razorpay)

### 1. Create Payment Order

Create a new payment order.

**Endpoint:** `POST /api/v1/payments/create-order`

**Authentication:** Required (Bearer Token)

**Request Body:**
```json
{
  "amount": 1000.00,
  "userId": 1,
  "currency": "INR",
  "receipt": "receipt_001",
  "description": "Investment payment",
  "notes": {
    "investmentId": "123",
    "planName": "Gold Plan"
  },
  "customer": {
    "name": "John Doe",
    "email": "john@example.com",
    "contact": "+919717806407"
  }
}
```

**Parameters:**
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| amount | number | Yes | Amount in INR (e.g., 1000.00 for Rs.1000) |
| userId | number | Yes | User ID |
| currency | string | No | Currency code (default: INR) |
| receipt | string | No | Receipt ID for your reference |
| description | string | No | Payment description |
| notes | object | No | Additional metadata |
| customer | object | No | Customer details |

**Response (Success):**
```json
{
  "success": true,
  "message": "Payment order created successfully",
  "data": {
    "orderId": "order_8be3379ef60647dd",
    "razorpayOrderId": "order_S4hIdmZhTUxAZW",
    "amount": 1000.00,
    "amountPaid": 0,
    "amountDue": 1000.00,
    "currency": "INR",
    "receipt": "receipt_001",
    "status": "CREATED",
    "userId": 1,
    "razorpayKeyId": "rzp_test_S4gvc2ax50znlu",
    "notes": {
      "investmentId": "123",
      "planName": "Gold Plan"
    },
    "createdAt": "2026-01-16T21:24:32.027400345"
  },
  "timestamp": "2026-01-16T21:24:32.04509522"
}
```

---

### 2. Frontend Integration (Razorpay Checkout)

Use the response from Create Order to open Razorpay checkout:

```javascript
// Frontend JavaScript
const options = {
  key: response.data.razorpayKeyId, // "rzp_test_S4gvc2ax50znlu"
  amount: response.data.amount * 100, // Amount in paise
  currency: response.data.currency,
  name: "Confiance Financial",
  description: "Investment Payment",
  order_id: response.data.razorpayOrderId, // "order_S4hIdmZhTUxAZW"
  handler: function (paymentResponse) {
    // Send to backend for verification
    verifyPayment({
      razorpayOrderId: paymentResponse.razorpay_order_id,
      razorpayPaymentId: paymentResponse.razorpay_payment_id,
      razorpaySignature: paymentResponse.razorpay_signature
    });
  },
  prefill: {
    name: "John Doe",
    email: "john@example.com",
    contact: "+919717806407"
  },
  theme: {
    color: "#3399cc"
  }
};

const rzp = new Razorpay(options);
rzp.open();
```

**Include Razorpay Script:**
```html
<script src="https://checkout.razorpay.com/v1/checkout.js"></script>
```

---

### 3. Verify Payment

Verify payment after Razorpay checkout success.

**Endpoint:** `POST /api/v1/payments/verify`

**Authentication:** Required (Bearer Token)

**Request Body:**
```json
{
  "razorpayOrderId": "order_S4hIdmZhTUxAZW",
  "razorpayPaymentId": "pay_S4hIxxxxxx",
  "razorpaySignature": "signature_string_from_razorpay"
}
```

**Parameters:**
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| razorpayOrderId | string | Yes | Order ID from Razorpay |
| razorpayPaymentId | string | Yes | Payment ID from Razorpay |
| razorpaySignature | string | Yes | Signature from Razorpay |

**Response (Success):**
```json
{
  "success": true,
  "message": "Payment verified successfully",
  "data": {
    "id": 1,
    "orderId": "order_8be3379ef60647dd",
    "razorpayOrderId": "order_S4hIdmZhTUxAZW",
    "razorpayPaymentId": "pay_S4hIxxxxxx",
    "amount": 1000.00,
    "currency": "INR",
    "status": "CAPTURED",
    "userId": 1,
    "method": "upi",
    "description": "Investment payment",
    "createdAt": "2026-01-16T21:24:32.027400345",
    "updatedAt": "2026-01-16T21:25:32.027400345"
  },
  "timestamp": "2026-01-16T21:25:32.04509522"
}
```

**Response (Error):**
```json
{
  "success": false,
  "message": "Payment verification failed",
  "error": "Payment signature verification failed",
  "timestamp": "2026-01-16T21:25:32.04509522"
}
```

---

### 4. Get Payment by Order ID

**Endpoint:** `GET /api/v1/payments/order/{orderId}`

**Authentication:** Required (Bearer Token)

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| orderId | string | Internal order ID |

---

### 5. Get User Payments

Get all payments for a user with pagination.

**Endpoint:** `GET /api/v1/payments/user/{userId}`

**Authentication:** Required (Bearer Token)

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| userId | number | User ID |

**Query Parameters:**
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| page | number | 0 | Page number |
| size | number | 20 | Page size |

**Response:**
```json
{
  "success": true,
  "data": {
    "content": [
      {
        "id": 1,
        "orderId": "order_xxx",
        "amount": 1000.00,
        "status": "CAPTURED",
        ...
      }
    ],
    "pageNumber": 0,
    "pageSize": 20,
    "totalElements": 5,
    "totalPages": 1,
    "last": true,
    "first": true,
    "empty": false
  },
  "timestamp": "2026-01-16T21:24:49.435006839"
}
```

---

### 6. Refund Payment

Refund a captured payment.

**Endpoint:** `POST /api/v1/payments/refund/{razorpayPaymentId}`

**Authentication:** Required (Bearer Token)

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| razorpayPaymentId | string | Razorpay Payment ID |

**Query Parameters:**
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| amount | number | No | Partial refund amount (full refund if not provided) |

**Response:**
```json
{
  "success": true,
  "message": "Payment refunded successfully",
  "data": {
    "id": 1,
    "status": "REFUNDED",
    ...
  },
  "timestamp": "2026-01-16T21:24:49.435006839"
}
```

---

### 7. Webhook Endpoint (Server-to-Server)

Razorpay sends payment events to this endpoint.

**Endpoint:** `POST /api/v1/payments/webhook`

**Authentication:** Not required (Signature verified)

**Note:** This endpoint is called by Razorpay servers, not frontend.

---

## Payment Status Values

| Status | Description |
|--------|-------------|
| CREATED | Order created, payment not initiated |
| AUTHORIZED | Payment authorized but not captured |
| CAPTURED | Payment successful |
| REFUNDED | Payment refunded |
| FAILED | Payment failed |
| CANCELLED | Payment cancelled |

---

## Error Response Format

All error responses follow this format:

```json
{
  "success": false,
  "message": "Error description",
  "error": "Detailed error message",
  "timestamp": "2026-01-16T21:24:49.435006839"
}
```

**Common HTTP Status Codes:**
| Code | Description |
|------|-------------|
| 200 | Success |
| 201 | Created |
| 400 | Bad Request (validation error) |
| 401 | Unauthorized (missing/invalid token) |
| 403 | Forbidden (insufficient permissions) |
| 404 | Not Found |
| 500 | Internal Server Error |

---

## Authentication

Most endpoints require JWT authentication.

**Get Token:**
```bash
POST /api/v1/auth/login
{
  "email": "user@example.com",
  "password": "password"
}
```

**Use Token:**
```
Authorization: Bearer eyJhbGciOiJIUzM4NCJ9...
```

---

## Rate Limits

All APIs are protected by rate limiting to prevent abuse. When rate limit is exceeded, API returns HTTP 429 (Too Many Requests).

### Rate Limit Response

```json
{
  "success": false,
  "message": "Rate limit exceeded. Please try again after 60 seconds.",
  "error": "RATE_LIMIT_EXCEEDED",
  "retryAfterSeconds": 60,
  "timestamp": 1705437850123
}
```

**Headers on Rate Limit:**
| Header | Description |
|--------|-------------|
| Retry-After | Seconds to wait before retry |
| X-RateLimit-Remaining | Remaining requests (0 when limited) |

### OTP Rate Limits

| Type | Limit |
|------|-------|
| Cooldown between sends | 60 seconds |
| Max sends per minute | 2 |
| Max sends per hour | 10 |
| Max sends per day | 20 |
| Max verification attempts | 5 per OTP |

### Payment Rate Limits

| Type | Limit |
|------|-------|
| Payment order creation | 5 per minute |
| Payment order creation | 30 per hour |
| Payment verification | 10 per minute |

### File Upload Rate Limits

| Type | Limit |
|------|-------|
| File uploads per minute | 10 |
| File uploads per hour | 50 |
| Max file size | 10MB |

### Global API Rate Limits (per IP)

| Type | Limit |
|------|-------|
| Requests per second | 10 |
| Burst capacity | 20 |

### IP Blocking

Suspicious activity (repeated failed attempts) may result in temporary IP blocking:
- Max failed attempts before block: 10
- Block duration: 30 minutes

---

## Test Credentials

**Razorpay Test Mode:**
- Key ID: `rzp_test_S4gvc2ax50znlu`
- Use test cards from [Razorpay Test Cards](https://razorpay.com/docs/payments/payments/test-card-upi-details/)

**Test Card:**
- Card Number: `4111 1111 1111 1111`
- Expiry: Any future date
- CVV: Any 3 digits

**Test UPI:**
- UPI ID: `success@razorpay`
