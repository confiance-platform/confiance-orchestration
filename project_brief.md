# Confiance Financial Platform - Project Brief

## Executive Summary

Confiance is a comprehensive **financial investment management platform** built using a microservices architecture. It enables users to manage investments, track portfolios, execute trades, receive stock recommendations, and process payments - all through a unified API gateway.

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Technology Stack](#technology-stack)
3. [Microservices Description](#microservices-description)
4. [Complete API Reference](#complete-api-reference)
5. [Database Schema](#database-schema)
6. [Security & Authentication](#security--authentication)
7. [Deployment Configuration](#deployment-configuration)

---

## Architecture Overview

```
                                    ┌─────────────────┐
                                    │   Client Apps   │
                                    │  (Web/Mobile)   │
                                    └────────┬────────┘
                                             │
                                             ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         API GATEWAY (Port 8080)                         │
│                    Spring Cloud Gateway + JWT Auth                      │
│                         CORS: All Origins Allowed                       │
└─────────────────────────────────────────────────────────────────────────┘
                                             │
            ┌────────────────────────────────┼────────────────────────────────┐
            │                                │                                │
            ▼                                ▼                                ▼
┌───────────────────┐            ┌───────────────────┐            ┌───────────────────┐
│  CONFIG SERVICE   │            │ DISCOVERY SERVICE │            │    COMMON-LIB     │
│    (Port 8888)    │◄──────────►│    (Port 8761)    │            │  (Shared Module)  │
│  Centralized      │            │  Eureka Registry  │            │  DTOs, Security   │
│  Configuration    │            │  Service Mesh     │            │  JWT, Utilities   │
└───────────────────┘            └───────────────────┘            └───────────────────┘
                                             │
        ┌──────────────┬──────────────┬──────┴───────┬──────────────┬──────────────┐
        │              │              │              │              │              │
        ▼              ▼              ▼              ▼              ▼              ▼
┌──────────────┐┌──────────────┐┌──────────────┐┌──────────────┐┌──────────────┐┌──────────────┐
│ AUTH SERVICE ││ USER SERVICE ││  INVESTMENT  ││  PORTFOLIO   ││ TRANSACTION  ││ NOTIFICATION │
│              ││              ││   SERVICE    ││   SERVICE    ││   SERVICE    ││   SERVICE    │
│ - Login      ││ - Profiles   ││ (Port 8084)  ││ (Port 8086)  ││ (Port 8085)  ││ (Port 8083)  │
│ - Register   ││ - Referrals  ││              ││              ││              ││              │
│ - JWT Tokens ││ - Admin      ││ - Products   ││ - Portfolios ││ - Txn CRUD   ││ - Email      │
│              ││              ││ - Stock Recs ││ - Trades     ││ - History    ││ - SMS/OTP    │
│              ││              ││              ││ - Holdings   ││              ││ - Payments   │
│              ││              ││              ││              ││              ││ - Files      │
└──────┬───────┘└──────┬───────┘└──────┬───────┘└──────┬───────┘└──────┬───────┘└──────┬───────┘
       │               │               │               │               │               │
       ▼               ▼               ▼               ▼               ▼               ▼
┌─────────────────────────────────────────────────────────────────────────────────────────────┐
│                                      MySQL 8.0 + Redis 7                                    │
│                                (Separate DB per Service Pattern)                            │
└─────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Technology Stack

| Category | Technology | Version |
|----------|------------|---------|
| **Language** | Java | 21 |
| **Framework** | Spring Boot | 3.2.1 |
| **Cloud** | Spring Cloud | 2023.0.0 |
| **Gateway** | Spring Cloud Gateway | - |
| **Discovery** | Netflix Eureka | - |
| **Configuration** | Spring Cloud Config | - |
| **Security** | Spring Security + JWT (JJWT) | 0.12.3 |
| **ORM** | Spring Data JPA + Hibernate | - |
| **Database** | MySQL | 8.0.33 |
| **Cache** | Redis | 7-alpine |
| **Build Tool** | Maven | - |
| **API Docs** | Springdoc OpenAPI | 2.3.0 |
| **Email** | Spring Mail + SendGrid + AWS SES | - |
| **SMS** | Twilio SDK | 9.14.1 |
| **Payments** | Razorpay SDK | 1.4.6 |
| **File Storage** | Cloudinary | 1.36.0 |
| **Rate Limiting** | Bucket4j | 8.7.0 |
| **Containerization** | Docker + Docker Compose | 3.8 |

---

## Microservices Description

### 1. Discovery Service (Port 8761)
**Purpose:** Service registry and discovery using Netflix Eureka

- Enables dynamic service registration
- Provides service health monitoring
- Facilitates load-balanced inter-service communication
- Dashboard available at `http://localhost:8761`

### 2. Config Service (Port 8888)
**Purpose:** Centralized configuration management

- Externalizes configuration for all microservices
- Supports environment-specific profiles (dev, docker, prod)
- Enables runtime configuration updates

### 3. API Gateway (Port 8080)
**Purpose:** Single entry point for all client requests

- Routes requests to appropriate microservices
- Handles JWT authentication/authorization
- Implements CORS policies
- Provides request/response transformation
- Load balances across service instances

### 4. Auth Service
**Purpose:** User authentication and authorization

- User registration and login
- JWT token generation and validation
- Refresh token management
- Password reset functionality

### 5. User Service
**Purpose:** User profile and account management

- User profile CRUD operations
- Admin user management
- Referral system management
- Role and permission management

### 6. Investment Service (Port 8084)
**Purpose:** Investment products and stock recommendations

- Investment product catalog management
- Stock/crypto recommendation creation and tracking
- Market-wise filtering (NSE, BSE, Crypto, US Markets)
- Recommendation performance tracking

### 7. Portfolio Service (Port 8086)
**Purpose:** User portfolio and trade management

- Portfolio creation and tracking
- Trade recording (buy/sell operations)
- Holdings management with P&L calculation
- Position tracking and summary reports

### 8. Transaction Service (Port 8085)
**Purpose:** Financial transaction management

- Transaction recording and tracking
- Transaction history with pagination
- Transaction categorization

### 9. Notification Service (Port 8083)
**Purpose:** Multi-channel notifications and integrations

- **Email:** SMTP, SendGrid, AWS SES providers
- **SMS/OTP:** Twilio integration with rate limiting
- **Payments:** Razorpay integration with webhooks
- **Files:** Cloudinary file upload/management

---

## Complete API Reference

### API Gateway Routes

| Route Pattern | Target Service | Description |
|---------------|----------------|-------------|
| `/api/v1/auth/**` | auth-service | Authentication endpoints |
| `/api/v1/users/**` | user-service | User management |
| `/api/v1/admin/**` | user-service | Admin operations |
| `/api/v1/referrals/**` | user-service | Referral system |
| `/api/v1/investments/**` | investment-service | Investment products |
| `/api/v1/recommendations/**` | investment-service | Stock recommendations |
| `/api/v1/transactions/**` | transaction-service | Transactions |
| `/api/v1/portfolio/**` | portfolio-service | Portfolio management |
| `/api/v1/trades/**` | portfolio-service | Trade operations |
| `/api/v1/holdings/**` | portfolio-service | Holdings management |
| `/api/v1/notifications/**` | notification-service | Email notifications |
| `/api/v1/otp/**` | notification-service | OTP operations |
| `/api/v1/files/**` | notification-service | File uploads |
| `/api/v1/payments/**` | notification-service | Payment processing |

---

### Investment Service APIs (Port 8084)

#### Investment Products

| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| `GET` | `/api/v1/investments` | Get all products (paginated) | Yes |
| `GET` | `/api/v1/investments/{id}` | Get product by ID | Yes |
| `POST` | `/api/v1/investments` | Create investment product | Admin |

**Request/Response Examples:**

```json
// POST /api/v1/investments
{
  "name": "High Growth Equity Fund",
  "description": "Diversified equity mutual fund",
  "type": "MUTUAL_FUND",
  "expectedReturns": 15.5,
  "minInvestment": 5000,
  "maxInvestment": 1000000,
  "lockInPeriodMonths": 36,
  "status": "ACTIVE"
}
```

#### Stock Recommendations

| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| `POST` | `/api/v1/recommendations` | Create recommendation | Admin |
| `PUT` | `/api/v1/recommendations/{id}` | Update recommendation | Admin |
| `GET` | `/api/v1/recommendations` | Get all (paginated) | Yes |
| `GET` | `/api/v1/recommendations/{id}` | Get by ID | Yes |
| `GET` | `/api/v1/recommendations/filter` | Filter by market/status | Yes |
| `GET` | `/api/v1/recommendations/open` | Get active recommendations | Yes |
| `GET` | `/api/v1/recommendations/market/{market}` | Get by market | Yes |
| `DELETE` | `/api/v1/recommendations/{id}` | Delete recommendation | Admin |

**Request/Response Examples:**

```json
// POST /api/v1/recommendations
{
  "market": "NSE",
  "currency": "INR",
  "tickerSymbol": "RELIANCE",
  "companyName": "Reliance Industries Ltd",
  "tradeType": "BUY",
  "recommendationDate": "2024-01-15",
  "entryPrice": 2450.00,
  "targetPrice": 2800.00,
  "stopLoss": 2300.00,
  "remarks": "Strong quarterly results expected"
}

// GET /api/v1/recommendations/filter?market=NSE&status=OPEN
// Response
{
  "success": true,
  "data": {
    "content": [...],
    "totalElements": 25,
    "totalPages": 3
  }
}
```

**Market Types:** `NSE`, `BSE`, `MCX`, `CRYPTO`, `US_MARKET`, `FOREX`

**Recommendation Status:** `OPEN`, `CLOSED`, `INVALID`

---

### Portfolio Service APIs (Port 8086)

#### Portfolio Management

| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| `GET` | `/api/v1/portfolio/user/{userId}` | Get/create user portfolio | Yes |

#### Trade Operations

| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| `POST` | `/api/v1/trades/user/{userId}` | Record buy trade | Yes |
| `PUT` | `/api/v1/trades/{tradeId}/user/{userId}` | Update trade | Yes |
| `POST` | `/api/v1/trades/{tradeId}/user/{userId}/sell` | Record sell | Yes |
| `GET` | `/api/v1/trades/{tradeId}/user/{userId}` | Get trade details | Yes |
| `GET` | `/api/v1/trades/user/{userId}` | Get user trades (paginated) | Yes |
| `GET` | `/api/v1/trades/user/{userId}/filter` | Filter trades | Yes |
| `GET` | `/api/v1/trades/user/{userId}/status/{status}` | Get by status | Yes |
| `GET` | `/api/v1/trades/user/{userId}/date-range` | Get by date range | Yes |
| `GET` | `/api/v1/trades/user/{userId}/summary` | Get P&L summary | Yes |
| `GET` | `/api/v1/trades/admin/all` | Get all trades | Admin |
| `DELETE` | `/api/v1/trades/{tradeId}/user/{userId}` | Delete trade | Yes |

**Request/Response Examples:**

```json
// POST /api/v1/trades/user/123 (Buy Trade)
{
  "market": "NSE",
  "symbol": "TCS",
  "companyName": "Tata Consultancy Services",
  "currency": "INR",
  "buyDate": "2024-01-10",
  "buyPrice": 3850.50,
  "buyQuantity": 10,
  "notes": "Long term investment"
}

// POST /api/v1/trades/456/user/123/sell (Sell Trade)
{
  "sellDate": "2024-02-15",
  "sellPrice": 4100.00,
  "sellQuantity": 5
}

// GET /api/v1/trades/user/123/summary
{
  "success": true,
  "data": {
    "totalTrades": 15,
    "openTrades": 8,
    "closedTrades": 7,
    "totalInvested": 250000.00,
    "totalReturns": 32500.00,
    "returnsPercentage": 13.0,
    "profitableTrades": 5,
    "lossTrades": 2
  }
}
```

**Trade Status:** `OPEN`, `CLOSED`, `PARTIALLY_SOLD`

#### Holdings Management

| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| `GET` | `/api/v1/holdings/user/{userId}` | Get all holdings | Yes |
| `GET` | `/api/v1/holdings/user/{userId}/paged` | Get holdings (paginated) | Yes |
| `GET` | `/api/v1/holdings/user/{userId}/market/{market}` | Get by market | Yes |
| `GET` | `/api/v1/holdings/user/{userId}/summary` | Get holdings summary | Yes |
| `GET` | `/api/v1/holdings/user/{userId}/symbol/{symbol}` | Get by symbol | Yes |
| `GET` | `/api/v1/holdings/admin/symbol/{symbol}` | All holdings by symbol | Admin |
| `GET` | `/api/v1/holdings/admin/users-with-holdings` | Users with holdings | Admin |

---

### Transaction Service APIs (Port 8085)

| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| `GET` | `/api/v1/transactions/user/{userId}` | Get transactions (paginated) | Yes |
| `POST` | `/api/v1/transactions` | Create transaction | Yes |

**Request/Response Examples:**

```json
// POST /api/v1/transactions
{
  "userId": 123,
  "type": "DEPOSIT",
  "amount": 50000.00,
  "description": "Initial deposit",
  "referenceId": "TXN-2024-001"
}
```

**Transaction Types:** `DEPOSIT`, `WITHDRAWAL`, `TRANSFER`, `FEE`, `REFUND`

---

### Notification Service APIs (Port 8083)

#### Email Notifications

| Method | Endpoint | Description | Auth | Rate Limit |
|--------|----------|-------------|------|------------|
| `POST` | `/api/v1/notifications/send-email` | Send email | Yes | 5/min |
| `POST` | `/api/v1/notifications/send-email/simple` | Send text email | Yes | 5/min |
| `POST` | `/api/v1/notifications/send-email/template` | Send templated email | Yes | 5/min |
| `POST` | `/api/v1/notifications/send-email/async` | Send async email | Yes | 5/min |

**Request Example:**

```json
// POST /api/v1/notifications/send-email/template
{
  "to": "user@example.com",
  "subject": "Welcome to Confiance",
  "templateName": "welcome",
  "variables": {
    "userName": "John Doe",
    "accountId": "ACC-12345"
  }
}
```

#### OTP Operations

| Method | Endpoint | Description | Auth | Rate Limit |
|--------|----------|-------------|------|------------|
| `POST` | `/api/v1/otp/send` | Send OTP | No | 2/min, 10/hr, 20/day |
| `POST` | `/api/v1/otp/verify` | Verify OTP | No | 5/min |
| `POST` | `/api/v1/otp/resend` | Resend OTP | No | 2/min |

**Request Example:**

```json
// POST /api/v1/otp/send
{
  "identifier": "+919876543210",
  "purpose": "LOGIN",
  "channel": "SMS"
}

// POST /api/v1/otp/verify
{
  "identifier": "+919876543210",
  "otp": "123456",
  "purpose": "LOGIN"
}
```

**OTP Purposes:** `LOGIN`, `REGISTRATION`, `PASSWORD_RESET`, `TRANSACTION`

#### Payment Processing (Razorpay)

| Method | Endpoint | Description | Auth | Rate Limit |
|--------|----------|-------------|------|------------|
| `POST` | `/api/v1/payments/create-order` | Create payment order | Yes | 5/min |
| `POST` | `/api/v1/payments/verify` | Verify payment | Yes | - |
| `GET` | `/api/v1/payments/order/{orderId}` | Get by order ID | Yes | - |
| `GET` | `/api/v1/payments/razorpay-order/{id}` | Get by Razorpay ID | Yes | - |
| `GET` | `/api/v1/payments/user/{userId}` | Get user payments | Yes | - |
| `POST` | `/api/v1/payments/refund/{paymentId}` | Initiate refund | Admin | - |
| `POST` | `/api/v1/payments/webhook` | Razorpay webhook | No | - |

**Request Example:**

```json
// POST /api/v1/payments/create-order
{
  "amount": 10000.00,
  "currency": "INR",
  "receipt": "order_123",
  "userId": 123,
  "description": "Portfolio subscription",
  "customerName": "John Doe",
  "customerEmail": "john@example.com",
  "customerContact": "+919876543210"
}

// POST /api/v1/payments/verify
{
  "razorpayOrderId": "order_xyz",
  "razorpayPaymentId": "pay_abc",
  "razorpaySignature": "signature_hash"
}
```

#### File Upload (Cloudinary)

| Method | Endpoint | Description | Auth | Rate Limit |
|--------|----------|-------------|------|------------|
| `POST` | `/api/v1/files/upload/image` | Upload image | Yes | 10/min |
| `POST` | `/api/v1/files/upload/document` | Upload document | Yes | 10/min |
| `POST` | `/api/v1/files/upload/video` | Upload video | Yes | 10/min |
| `POST` | `/api/v1/files/upload` | Upload any file | Yes | 10/min |
| `GET` | `/api/v1/files/{publicId}` | Get file info | Yes | - |
| `GET` | `/api/v1/files/entity/{type}/{id}` | Get by entity | Yes | - |
| `DELETE` | `/api/v1/files/{publicId}` | Delete file | Yes | - |

**Request Example (multipart/form-data):**

```
POST /api/v1/files/upload/image
Content-Type: multipart/form-data

file: [binary]
folder: profiles
entityType: USER
entityId: 123
```

---

## Database Schema

### Investment Service Database (`confiance_investments`)

#### investment_product
| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT (PK) | Auto-increment ID |
| name | VARCHAR(255) | Product name |
| description | TEXT | Product description |
| type | ENUM | MUTUAL_FUND, STOCK, BOND, etc. |
| expected_returns | DECIMAL(10,2) | Expected annual returns % |
| min_investment | DECIMAL(15,2) | Minimum investment amount |
| max_investment | DECIMAL(15,2) | Maximum investment amount |
| lock_in_period_months | INT | Lock-in period |
| status | ENUM | ACTIVE, INACTIVE, CLOSED |
| created_at | DATETIME | Creation timestamp |

#### recommendation
| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT (PK) | Auto-increment ID |
| market | ENUM | NSE, BSE, CRYPTO, etc. |
| currency | VARCHAR(10) | INR, USD, etc. |
| ticker_symbol | VARCHAR(50) | Stock symbol |
| company_name | VARCHAR(255) | Company name |
| trade_type | ENUM | BUY, SELL |
| recommendation_date | DATE | Recommendation date |
| entry_price | DECIMAL(15,4) | Entry price |
| target_price | DECIMAL(15,4) | Target price |
| stop_loss | DECIMAL(15,4) | Stop loss price |
| risk_reward_ratio | DECIMAL(5,2) | Calculated R:R ratio |
| sell_price | DECIMAL(15,4) | Actual sell price |
| exit_date | DATE | Exit date |
| holding_period_days | INT | Days held |
| status | ENUM | OPEN, CLOSED, INVALID |
| remarks | TEXT | Additional notes |
| created_by_user_id | BIGINT | Creator user ID |
| created_at | DATETIME | Creation timestamp |
| updated_at | DATETIME | Last update timestamp |

### Portfolio Service Database (`confiance_portfolios`)

#### portfolio
| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT (PK) | Auto-increment ID |
| user_id | BIGINT (UNIQUE) | Owner user ID |
| total_invested | DECIMAL(15,2) | Total invested amount |
| current_value | DECIMAL(15,2) | Current portfolio value |
| total_returns | DECIMAL(15,2) | Total returns |
| returns_percentage | DECIMAL(8,4) | Returns % |
| created_at | DATETIME | Creation timestamp |
| updated_at | DATETIME | Last update timestamp |

#### trade
| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT (PK) | Auto-increment ID |
| user_id | BIGINT (INDEX) | Owner user ID |
| market | ENUM (INDEX) | Trading market |
| symbol | VARCHAR(50) (INDEX) | Stock symbol |
| company_name | VARCHAR(255) | Company name |
| currency | VARCHAR(10) | Currency |
| buy_date | DATE (INDEX) | Purchase date |
| buy_price | DECIMAL(15,4) | Purchase price |
| buy_quantity | DECIMAL(15,4) | Purchase quantity |
| sell_date | DATE | Sell date |
| sell_price | DECIMAL(15,4) | Sell price |
| sell_quantity | DECIMAL(15,4) | Sell quantity |
| profit_loss | DECIMAL(15,2) | Calculated P&L |
| profit_loss_percentage | DECIMAL(8,4) | P&L % |
| position_held_days | INT | Days position held |
| status | ENUM (INDEX) | OPEN, CLOSED, PARTIALLY_SOLD |
| remaining_quantity | DECIMAL(15,4) | Remaining qty |
| invested_amount | DECIMAL(15,2) | Total invested |
| current_value | DECIMAL(15,2) | Current value |
| notes | TEXT | Trade notes |
| created_at | DATETIME | Creation timestamp |
| updated_at | DATETIME | Last update timestamp |

#### user_holding
| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT (PK) | Auto-increment ID |
| user_id | BIGINT (INDEX) | Owner user ID |
| market | ENUM (INDEX) | Trading market |
| symbol | VARCHAR(50) (INDEX) | Stock symbol |
| company_name | VARCHAR(255) | Company name |
| currency | VARCHAR(10) | Currency |
| quantity | DECIMAL(15,4) | Current quantity |
| average_buy_price | DECIMAL(15,4) | Average cost |
| bought_on | DATE | First purchase date |
| invested_amount | DECIMAL(15,2) | Total invested |
| current_price | DECIMAL(15,4) | Current market price |
| current_value | DECIMAL(15,2) | Current value |
| unrealized_pl | DECIMAL(15,2) | Unrealized P&L |
| unrealized_pl_percentage | DECIMAL(8,4) | Unrealized P&L % |
| created_at | DATETIME | Creation timestamp |
| updated_at | DATETIME | Last update timestamp |
| **UNIQUE** | (user_id, symbol, market) | Composite unique |

### Transaction Service Database (`confiance_transactions`)

#### transaction
| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT (PK) | Auto-increment ID |
| user_id | BIGINT | User ID |
| type | ENUM | DEPOSIT, WITHDRAWAL, etc. |
| amount | DECIMAL(15,2) | Transaction amount |
| status | ENUM | PENDING, COMPLETED, FAILED |
| description | VARCHAR(500) | Description |
| reference_id | VARCHAR(100) | External reference |
| created_at | DATETIME | Creation timestamp |

### Notification Service Database (`confiance_notifications`)

#### payment
| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT (PK) | Auto-increment ID |
| order_id | VARCHAR(100) (UNIQUE) | Internal order ID |
| razorpay_order_id | VARCHAR(100) (UNIQUE) | Razorpay order ID |
| razorpay_payment_id | VARCHAR(100) | Payment ID |
| razorpay_signature | VARCHAR(255) | Signature |
| amount | DECIMAL(15,2) | Order amount |
| amount_paid | DECIMAL(15,2) | Paid amount |
| amount_due | DECIMAL(15,2) | Due amount |
| currency | VARCHAR(10) | Currency |
| receipt | VARCHAR(100) | Receipt |
| status | ENUM | CREATED, PAID, FAILED, REFUNDED |
| user_id | BIGINT | User ID |
| method | VARCHAR(50) | Payment method |
| description | TEXT | Description |
| customer_name | VARCHAR(255) | Customer name |
| customer_email | VARCHAR(255) | Customer email |
| customer_contact | VARCHAR(20) | Customer phone |
| notes | TEXT | Notes |
| error_code | VARCHAR(50) | Error code |
| error_description | TEXT | Error description |
| webhook_payload | TEXT | Webhook data |
| created_at | DATETIME | Creation timestamp |
| updated_at | DATETIME | Last update |
| paid_at | DATETIME | Payment timestamp |

#### otp_log
| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT (PK) | Auto-increment ID |
| identifier | VARCHAR(100) | Phone/Email |
| purpose | ENUM | LOGIN, REGISTER, etc. |
| provider | ENUM | TWILIO, SMS_PROVIDER |
| status | VARCHAR(20) | Status |
| user_id | BIGINT | User ID |
| attempt_count | INT | Verification attempts |
| error_message | TEXT | Error message |
| created_at | DATETIME | Creation timestamp |
| verified_at | DATETIME | Verification timestamp |
| expires_at | DATETIME | Expiry timestamp |

#### email_log
| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT (PK) | Auto-increment ID |
| recipient | VARCHAR(255) | To email |
| cc | VARCHAR(500) | CC emails |
| bcc | VARCHAR(500) | BCC emails |
| subject | VARCHAR(255) | Subject |
| body | TEXT | Email body |
| template_name | VARCHAR(100) | Template used |
| status | VARCHAR(20) | Status |
| message_id | VARCHAR(255) | Provider message ID |
| provider | ENUM | SMTP, SENDGRID, AWS_SES |
| error_message | TEXT | Error message |
| user_id | BIGINT | User ID |
| created_at | DATETIME | Creation timestamp |
| sent_at | DATETIME | Sent timestamp |

#### file_upload
| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT (PK) | Auto-increment ID |
| public_id | VARCHAR(255) (UNIQUE) | Cloudinary public ID |
| url | VARCHAR(500) | HTTP URL |
| secure_url | VARCHAR(500) | HTTPS URL |
| original_file_name | VARCHAR(255) | Original name |
| file_name | VARCHAR(255) | Stored name |
| file_type | ENUM | IMAGE, DOCUMENT, VIDEO |
| format | VARCHAR(20) | File format |
| size | BIGINT | Size in bytes |
| width | INT | Width (images) |
| height | INT | Height (images) |
| folder | VARCHAR(100) | Storage folder |
| user_id | BIGINT | Uploader user ID |
| entity_type | VARCHAR(50) | Related entity type |
| entity_id | BIGINT | Related entity ID |
| created_at | DATETIME | Upload timestamp |
| deleted_at | DATETIME | Soft delete timestamp |

---

## Security & Authentication

### JWT Authentication Flow

```
1. User Login → Auth Service
2. Auth Service validates credentials
3. JWT Access Token (24h) + Refresh Token (7d) generated
4. Client includes token in Authorization header
5. API Gateway validates JWT on each request
6. User ID extracted and forwarded to services
```

### Security Headers

```
Authorization: Bearer <jwt_token>
X-User-Id: <user_id> (added by gateway after validation)
X-Forwarded-For: <client_ip>
X-Real-IP: <real_ip>
```

### Rate Limiting Configuration

| Endpoint | Per Minute | Per Hour | Per Day |
|----------|------------|----------|---------|
| OTP Send | 2 | 10 | 20 |
| OTP Verify | 5 | 30 | - |
| Payment Create | 5 | 30 | - |
| File Upload | 10 | 50 | - |
| Email Send | 5 | 50 | - |

---

## Deployment Configuration

### Docker Compose Services

```yaml
Services:
  - confiance-mysql (MySQL 8.0, Port 3306)
  - confiance-redis (Redis 7, Port 6379)
  - discovery-service (Port 8761)
  - config-service (Port 8888)
  - api-gateway (Port 8080)
  - auth-service
  - user-service
  - investment-service (Port 8084)
  - notification-service (Port 8083)
  - portfolio-service (Port 8086)
  - transaction-service (Port 8085)
```

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `MYSQL_HOST` | MySQL host | localhost |
| `MYSQL_USER` | MySQL username | root |
| `MYSQL_PASSWORD` | MySQL password | root |
| `SPRING_REDIS_HOST` | Redis host | localhost |
| `SPRING_REDIS_PORT` | Redis port | 6379 |
| `EUREKA_HOST` | Eureka server host | localhost |
| `JWT_SECRET` | JWT signing secret | (configured) |
| `JWT_EXPIRATION` | Token expiry (ms) | 86400000 |
| `TWILIO_ACCOUNT_SID` | Twilio account SID | - |
| `TWILIO_AUTH_TOKEN` | Twilio auth token | - |
| `RAZORPAY_KEY_ID` | Razorpay key ID | - |
| `RAZORPAY_KEY_SECRET` | Razorpay secret | - |
| `CLOUDINARY_CLOUD_NAME` | Cloudinary cloud | - |
| `CLOUDINARY_API_KEY` | Cloudinary key | - |
| `CLOUDINARY_API_SECRET` | Cloudinary secret | - |

### Swagger/OpenAPI Documentation

| Service | Swagger UI URL |
|---------|----------------|
| Investment Service | http://localhost:8084/swagger-ui.html |
| Portfolio Service | http://localhost:8086/swagger-ui.html |
| Transaction Service | http://localhost:8085/swagger-ui.html |
| Notification Service | http://localhost:8083/swagger-ui.html |

---

## Project Summary

**Confiance** is a production-ready financial investment platform that provides:

1. **Investment Management** - Browse and invest in various financial products
2. **Stock Recommendations** - Expert stock picks with entry/exit tracking
3. **Portfolio Tracking** - Complete trade and holdings management with P&L
4. **Transaction History** - Full audit trail of financial activities
5. **Multi-channel Notifications** - Email, SMS, and push notifications
6. **Payment Processing** - Secure payments via Razorpay
7. **File Management** - Document and image uploads via Cloudinary

The platform follows microservices best practices with:
- Service discovery and load balancing
- Centralized configuration
- API gateway pattern
- JWT-based security
- Rate limiting and caching
- Comprehensive logging and monitoring

---

## Auto-Versioning System

The platform includes an automatic versioning system that helps track deployments in Flux or any other Kubernetes deployment tool.

### How It Works

1. **Auto-increment on Startup:** Every time a service starts (after a new deployment), the version automatically increments
2. **Decimal Versioning:** Uses format `MAJOR.MINOR.BUILD` (e.g., `1.0.0`, `1.0.1`, `1.0.2`)
3. **Database Tracking:** All versions are stored in a `service_version` table in each service's database
4. **Startup Logging:** Version information is prominently logged on startup for easy verification

### Version Logging Output

When a service starts, you'll see logs like this:
```
╔══════════════════════════════════════════════════════════════╗
║                    SERVICE VERSION INFO                       ║
╠══════════════════════════════════════════════════════════════╣
║  Service Name  : investment-service                          ║
║  Version       : 1.0.5                                       ║
║  Build Number  : 5                                           ║
║  Environment   : docker                                      ║
║  Host          : pod-abc123                                  ║
║  Git Commit    : e285c90                                     ║
║  Git Branch    : main                                        ║
║  Deployed At   : 2024-01-26T12:30:45                         ║
╚══════════════════════════════════════════════════════════════╝
```

### Verifying Deployment in Flux

To verify your updated code is deployed:
1. Check the pod logs: `kubectl logs <pod-name> | grep "SERVICE VERSION INFO"`
2. Call the version API endpoint: `GET /api/v1/version`
3. Check version history: `GET /api/v1/version/history`

### Version API Endpoints

Each service exposes version endpoints. Access them through the API Gateway:

| Method | Gateway Endpoint | Target Service |
|--------|------------------|----------------|
| `GET` | `/api/v1/version/investment` | Investment Service version |
| `GET` | `/api/v1/version/investment/history` | Investment Service version history |
| `GET` | `/api/v1/version/portfolio` | Portfolio Service version |
| `GET` | `/api/v1/version/portfolio/history` | Portfolio Service version history |
| `GET` | `/api/v1/version/transaction` | Transaction Service version |
| `GET` | `/api/v1/version/transaction/history` | Transaction Service version history |
| `GET` | `/api/v1/version/notification` | Notification Service version |
| `GET` | `/api/v1/version/notification/history` | Notification Service version history |

Or directly on each service:

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/v1/version` | Get current service version |
| `GET` | `/api/v1/version/history` | Get last 10 version deployments |

**Example Response:**
```json
{
  "success": true,
  "data": {
    "serviceName": "investment-service",
    "version": "1.0.5",
    "majorVersion": 1,
    "minorVersion": 0,
    "buildNumber": 5,
    "gitCommit": "e285c90",
    "gitBranch": "main",
    "environment": "docker",
    "hostName": "investment-service-pod-abc123",
    "deployedAt": "2024-01-26T12:30:45",
    "buildTimestamp": "2024-01-26T12:30:45"
  }
}
```

### Version Database Table

The `service_version` table (auto-created in each service's database):

| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT (PK) | Auto-increment ID |
| service_name | VARCHAR(100) | Service name |
| version | VARCHAR(20) | Full version string (1.0.5) |
| major_version | INT | Major version number |
| minor_version | INT | Minor version number |
| build_number | INT | Build/patch number (auto-increments) |
| git_commit | VARCHAR(50) | Git commit hash |
| git_branch | VARCHAR(100) | Git branch name |
| build_timestamp | DATETIME | When the build was created |
| deployed_at | DATETIME | When this version was deployed |
| environment | VARCHAR(50) | Environment (dev, docker, prod) |
| host_name | VARCHAR(255) | Host/pod name |
| notes | VARCHAR(500) | Optional notes |

### Configuration

Versioning is enabled by default. To disable:
```yaml
confiance:
  versioning:
    enabled: false
```

### Services with Versioning

| Service | Versioning Enabled |
|---------|-------------------|
| investment-service | Yes |
| portfolio-service | Yes |
| transaction-service | Yes |
| notification-service | Yes |
| api-gateway | No (no database) |
| config-service | No (no database) |
| discovery-service | No (no database) |

---

*Document Generated: 2024*
*Platform: Confiance Financial Services*
