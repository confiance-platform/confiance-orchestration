# Confiance Financial Platform - Complete Visual Architecture Guide

**Version:** 3.0
**Last Updated:** January 18, 2026
**Status:** Production Ready

---

## Table of Contents

1. [Platform Introduction](#1-platform-introduction)
2. [High-Level Architecture](#2-high-level-architecture)
3. [Microservices Deep Dive](#3-microservices-deep-dive)
4. [Database Architecture](#4-database-architecture)
5. [Authentication & Security Flow](#5-authentication--security-flow)
6. [API Flow Diagrams](#6-api-flow-diagrams)
7. [User Journey Flows](#7-user-journey-flows)
8. [Third-Party Integrations](#8-third-party-integrations)
9. [Deployment Architecture](#9-deployment-architecture)
10. [Complete API Reference](#10-complete-api-reference)

---

## 1. Platform Introduction

### What is Confiance?

**Confiance** is a comprehensive **Financial Investment Platform** that enables users to:

- **Register & Manage Profiles** - Create accounts, verify identity via OTP, manage personal information
- **Track Investment Portfolios** - Monitor investments across multiple asset classes
- **Execute Trades** - Buy/sell stocks, mutual funds, bonds, crypto, etc.
- **View Recommendations** - Get expert stock recommendations for NSE, BSE, NASDAQ, NYSE
- **Track Transactions** - Complete history of all financial movements
- **Referral Program** - Earn commissions by referring new users
- **Multi-Channel Notifications** - Email, SMS, and in-app notifications
- **Payment Processing** - Secure payments via Razorpay

### Technology Stack Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        CONFIANCE TECH STACK                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │
│  │   BACKEND       │  │   DATA LAYER    │  │  INTEGRATIONS   │         │
│  ├─────────────────┤  ├─────────────────┤  ├─────────────────┤         │
│  │ Java 21         │  │ MySQL 8.0       │  │ Twilio (SMS)    │         │
│  │ Spring Boot 3.2 │  │ Redis 7         │  │ Cloudinary      │         │
│  │ Spring Cloud    │  │ JPA/Hibernate   │  │ Razorpay        │         │
│  │ Spring Security │  │                 │  │ SMTP/SendGrid   │         │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘         │
│                                                                         │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │
│  │   DEVOPS        │  │   SECURITY      │  │  MONITORING     │         │
│  ├─────────────────┤  ├─────────────────┤  ├─────────────────┤         │
│  │ Docker          │  │ JWT (HS256)     │  │ Spring Actuator │         │
│  │ GitHub Actions  │  │ BCrypt          │  │ Eureka Dashboard│         │
│  │ Flux Cloud      │  │ RBAC + ABAC     │  │ Health Checks   │         │
│  │ Railway         │  │                 │  │                 │         │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘         │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 2. High-Level Architecture

### System Architecture Overview

```
                            ┌─────────────────────────────────────┐
                            │         FRONTEND CLIENTS            │
                            │   (Web App / Mobile / Admin Panel)  │
                            └───────────────┬─────────────────────┘
                                            │ HTTPS
                                            ▼
┌───────────────────────────────────────────────────────────────────────────────┐
│                              API GATEWAY (Port 8080)                          │
│  ┌──────────────────────────────────────────────────────────────────────────┐ │
│  │  • Request Routing & Load Balancing                                      │ │
│  │  • JWT Token Validation                                                  │ │
│  │  • CORS Configuration                                                    │ │
│  │  • Rate Limiting                                                         │ │
│  │  • Request/Response Logging                                              │ │
│  └──────────────────────────────────────────────────────────────────────────┘ │
└───────────────────────────────────┬───────────────────────────────────────────┘
                                    │
            ┌───────────────────────┼───────────────────────┐
            │                       │                       │
            ▼                       ▼                       ▼
┌───────────────────┐   ┌───────────────────┐   ┌───────────────────┐
│  SERVICE REGISTRY │   │   CONFIG SERVER   │   │   BUSINESS        │
│  (Eureka - 8761)  │   │   (Port 8888)     │   │   SERVICES        │
│                   │   │                   │   │                   │
│  • Service        │   │  • Centralized    │   │  See detailed     │
│    Discovery      │   │    Configuration  │   │  breakdown below  │
│  • Health Check   │   │  • Environment    │   │                   │
│  • Load Balancing │   │    Management     │   │                   │
└───────────────────┘   └───────────────────┘   └───────────────────┘
```

### Microservices Network Topology

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                           MICROSERVICES NETWORK                                  │
│                                                                                 │
│    ┌──────────────────────────────────────────────────────────────────────┐    │
│    │                     INFRASTRUCTURE LAYER                              │    │
│    │  ┌────────────────────┐          ┌────────────────────┐              │    │
│    │  │  DISCOVERY SERVICE │◄────────►│   CONFIG SERVICE   │              │    │
│    │  │     (Eureka)       │          │  (Spring Config)   │              │    │
│    │  │     Port: 8761     │          │     Port: 8888     │              │    │
│    │  └────────────────────┘          └────────────────────┘              │    │
│    └──────────────────────────────────────────────────────────────────────┘    │
│                                    ▲                                            │
│                                    │ Register & Discover                        │
│    ┌───────────────────────────────┴────────────────────────────────────┐      │
│    │                      BUSINESS SERVICES LAYER                        │      │
│    │                                                                     │      │
│    │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌───────────┐  │      │
│    │  │   AUTH      │  │    USER     │  │ INVESTMENT  │  │TRANSACTION│  │      │
│    │  │  SERVICE    │  │   SERVICE   │  │   SERVICE   │  │  SERVICE  │  │      │
│    │  │  Port:8081  │  │  Port:8082  │  │  Port:8084  │  │ Port:8085 │  │      │
│    │  └─────────────┘  └─────────────┘  └─────────────┘  └───────────┘  │      │
│    │                                                                     │      │
│    │  ┌─────────────┐  ┌─────────────┐                                  │      │
│    │  │ PORTFOLIO   │  │NOTIFICATION │                                  │      │
│    │  │  SERVICE    │  │   SERVICE   │                                  │      │
│    │  │  Port:8086  │  │  Port:8083  │                                  │      │
│    │  └─────────────┘  └─────────────┘                                  │      │
│    │                                                                     │      │
│    └─────────────────────────────────────────────────────────────────────┘      │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
                                    │
                    ┌───────────────┴───────────────┐
                    ▼                               ▼
          ┌─────────────────┐             ┌─────────────────┐
          │   MySQL 8.0    │             │    Redis 7      │
          │  (Persistence) │             │    (Cache)      │
          │   Port: 3306   │             │   Port: 6379    │
          └─────────────────┘             └─────────────────┘
```

---

## 3. Microservices Deep Dive

### Service Summary Matrix

| Service | Port | Database | Purpose | Key Responsibilities |
|---------|------|----------|---------|---------------------|
| **Discovery** | 8761 | None | Service Registry | Service discovery, health monitoring |
| **Config** | 8888 | None | Configuration | Centralized config management |
| **API Gateway** | 8080 | None | Entry Point | Routing, security, CORS |
| **Auth** | 8081 | confiance_auth | Authentication | Login, JWT, password reset |
| **User** | 8082 | confiance_users | User Management | Profiles, roles, referrals |
| **Notification** | 8083 | confiance_notifications | Notifications | Email, SMS, OTP, Payments |
| **Investment** | 8084 | confiance_investments | Products | Investment catalog, recommendations |
| **Transaction** | 8085 | confiance_transactions | Transactions | Financial transaction tracking |
| **Portfolio** | 8086 | confiance_portfolios | Portfolios | Holdings, trades, returns |

---

### 3.1 Discovery Service (Eureka)

**Purpose:** Central service registry for microservice discovery and health monitoring.

```
┌─────────────────────────────────────────────────────────────────┐
│                    EUREKA SERVICE REGISTRY                       │
│                        Port: 8761                                │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│   ┌───────────────────────────────────────────────────────┐    │
│   │              REGISTERED SERVICES                       │    │
│   ├───────────────────────────────────────────────────────┤    │
│   │                                                        │    │
│   │   ┌─────────────┐    ┌─────────────┐    ┌──────────┐  │    │
│   │   │auth-service │    │user-service │    │api-gateway│ │    │
│   │   │  Instance 1 │    │  Instance 1 │    │Instance 1 │ │    │
│   │   │    UP ✓     │    │    UP ✓     │    │   UP ✓    │ │    │
│   │   └─────────────┘    └─────────────┘    └──────────┘  │    │
│   │                                                        │    │
│   │   ┌─────────────┐    ┌─────────────┐    ┌──────────┐  │    │
│   │   │investment-  │    │transaction- │    │portfolio-│  │    │
│   │   │  service    │    │  service    │    │ service  │  │    │
│   │   │    UP ✓     │    │    UP ✓     │    │   UP ✓   │  │    │
│   │   └─────────────┘    └─────────────┘    └──────────┘  │    │
│   │                                                        │    │
│   │   ┌─────────────┐                                      │    │
│   │   │notification-│                                      │    │
│   │   │  service    │                                      │    │
│   │   │    UP ✓     │                                      │    │
│   │   └─────────────┘                                      │    │
│   │                                                        │    │
│   └───────────────────────────────────────────────────────┘    │
│                                                                 │
│   Features:                                                     │
│   • Self-preservation mode (disabled for faster failover)       │
│   • 10-second eviction timer                                    │
│   • Health check dashboard at /eureka                           │
│   • Load balancing support via Ribbon                           │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

### 3.2 API Gateway

**Purpose:** Single entry point for all client requests. Handles routing, security, and cross-cutting concerns.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           API GATEWAY (Port 8080)                            │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                    REQUEST PROCESSING PIPELINE                      │    │
│  │                                                                     │    │
│  │   ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐    │    │
│  │   │  CORS    │───►│   JWT    │───►│  ROUTE   │───►│  LOAD    │    │    │
│  │   │  FILTER  │    │  FILTER  │    │ MATCHING │    │ BALANCER │    │    │
│  │   └──────────┘    └──────────┘    └──────────┘    └──────────┘    │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                         ROUTE CONFIGURATION                         │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │  /api/v1/auth/**        ──────────►  auth-service:8081             │    │
│  │  /api/v1/users/**       ──────────►  user-service:8082             │    │
│  │  /api/v1/admin/**       ──────────►  user-service:8082             │    │
│  │  /api/v1/referrals/**   ──────────►  user-service:8082             │    │
│  │  /api/v1/investments/** ──────────►  investment-service:8084       │    │
│  │  /api/v1/recommendations/** ──────►  investment-service:8084       │    │
│  │  /api/v1/transactions/**──────────►  transaction-service:8085      │    │
│  │  /api/v1/portfolio/**   ──────────►  portfolio-service:8086        │    │
│  │  /api/v1/trades/**      ──────────►  portfolio-service:8086        │    │
│  │  /api/v1/holdings/**    ──────────►  portfolio-service:8086        │    │
│  │  /api/v1/notifications/**─────────►  notification-service:8083     │    │
│  │  /api/v1/otp/**         ──────────►  notification-service:8083     │    │
│  │  /api/v1/files/**       ──────────►  notification-service:8083     │    │
│  │  /api/v1/payments/**    ──────────►  notification-service:8083     │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  CORS Allowed Origins:                                                      │
│  • localhost:*                                                              │
│  • *.vercel.app                                                             │
│  • *.runonflux.io                                                           │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

### 3.3 Auth Service

**Purpose:** Handles all authentication, authorization, and token management.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         AUTH SERVICE (Port 8081)                             │
│                         Database: confiance_auth                             │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                          ENDPOINTS                                  │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │  POST /api/v1/auth/login          → Authenticate & get JWT tokens   │    │
│  │  POST /api/v1/auth/refresh        → Refresh expired access token    │    │
│  │  POST /api/v1/auth/logout         → Revoke tokens & end session     │    │
│  │  POST /api/v1/auth/forgot-password→ Initiate password reset         │    │
│  │  GET  /api/v1/auth/verify-reset-token → Validate reset token        │    │
│  │  POST /api/v1/auth/reset-password → Complete password reset         │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                    TOKEN CONFIGURATION                              │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │  Algorithm:           HS256 (HMAC-SHA256)                          │    │
│  │  Access Token TTL:    24 hours (86,400,000 ms)                     │    │
│  │  Refresh Token TTL:   7 days (604,800,000 ms)                      │    │
│  │  Token Type:          Bearer                                        │    │
│  │  Secret:              Configured via JWT_SECRET env variable        │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                       DATA ENTITIES                                 │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │  ┌─────────────────┐         ┌─────────────────────────┐           │    │
│  │  │  RefreshToken   │         │   PasswordResetToken    │           │    │
│  │  ├─────────────────┤         ├─────────────────────────┤           │    │
│  │  │ id              │         │ id                      │           │    │
│  │  │ userId          │         │ userId                  │           │    │
│  │  │ token           │         │ token                   │           │    │
│  │  │ expiryDate      │         │ expiryDate              │           │    │
│  │  │ revoked         │         │ used                    │           │    │
│  │  │ createdAt       │         │ createdAt               │           │    │
│  │  └─────────────────┘         └─────────────────────────┘           │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

### 3.4 User Service

**Purpose:** Manages user accounts, profiles, roles, permissions, and referral program.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         USER SERVICE (Port 8082)                             │
│                         Database: confiance_users                            │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                    USER CONTROLLER ENDPOINTS                        │    │
│  │                    Base: /api/v1/users                              │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  POST /register          → Register new user account                │    │
│  │  GET  /{id}              → Get user by ID                           │    │
│  │  GET  /{id}/info         → Get detailed user info                   │    │
│  │  PUT  /{id}              → Update user profile                      │    │
│  │  DELETE /{id}            → Soft delete user                         │    │
│  │  GET  /                  → Get all users (paginated)                │    │
│  │  POST /validate-credentials → Validate for auth                     │    │
│  │  POST /{id}/roles        → Add role to user                         │    │
│  │  DELETE /{id}/roles      → Remove role from user                    │    │
│  │  GET  /by-email          → Find user by email                       │    │
│  │  PUT  /{id}/password     → Change user password                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                    ADMIN CONTROLLER ENDPOINTS                       │    │
│  │                    Base: /api/v1/admin                              │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  GET  /permissions/available      → List all permissions            │    │
│  │  GET  /permissions/user/{userId}  → Get user's permissions          │    │
│  │  POST /permissions/grant          → Grant permissions to user       │    │
│  │  POST /permissions/revoke         → Revoke permissions              │    │
│  │  PUT  /permissions/user/{userId}  → Set user permissions            │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                    REFERRAL CONTROLLER ENDPOINTS                    │    │
│  │                    Base: /api/v1/referrals                          │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  GET  /user/{userId}     → Get user's referrals                     │    │
│  │  GET  /commission/{userId} → Get commission summary                 │    │
│  │  POST /                   → Record new referral                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                         USER ENTITY                                 │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │   ┌─────────────────────────────────────────────────────────┐      │    │
│  │   │  User                                                    │      │    │
│  │   ├─────────────────────────────────────────────────────────┤      │    │
│  │   │  id: Long (PK)                                          │      │    │
│  │   │  email: String (unique, indexed)                        │      │    │
│  │   │  password: String (BCrypt encrypted)                    │      │    │
│  │   │  salutation: Enum (MR, MS, MRS, DR...)                  │      │    │
│  │   │  firstName, middleName, lastName: String                │      │    │
│  │   │  contactNumber: String (indexed)                        │      │    │
│  │   │  dateOfBirth: LocalDate                                 │      │    │
│  │   │  address, city, state, country, postalCode: String      │      │    │
│  │   │  roles: Set<UserRole>                                   │      │    │
│  │   │  permissions: Set<Permission>                           │      │    │
│  │   │  status: UserStatus                                     │      │    │
│  │   │  emailVerified, phoneVerified: Boolean                  │      │    │
│  │   │  referralCode: String (unique, auto-generated, indexed) │      │    │
│  │   │  referredByCode: String                                 │      │    │
│  │   │  createdAt, updatedAt, lastLoginAt: LocalDateTime       │      │    │
│  │   └─────────────────────────────────────────────────────────┘      │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                    ROLES & PERMISSIONS                              │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │   ROLES:                          PERMISSIONS (14 total):          │    │
│  │   ┌─────────────────┐             ┌───────────────────────────┐    │    │
│  │   │ ROLE_ADMIN      │             │ READ_USER, WRITE_USER     │    │    │
│  │   │ ROLE_USER       │             │ DELETE_USER               │    │    │
│  │   │ ROLE_MANAGER    │             │ READ_INVESTMENT           │    │    │
│  │   └─────────────────┘             │ WRITE_INVESTMENT          │    │    │
│  │                                   │ DELETE_INVESTMENT         │    │    │
│  │   STATUSES:                       │ READ_TRANSACTION          │    │    │
│  │   ┌─────────────────┐             │ WRITE_TRANSACTION         │    │    │
│  │   │ PENDING_VERIFY  │             │ READ_PORTFOLIO            │    │    │
│  │   │ ACTIVE          │             │ WRITE_PORTFOLIO           │    │    │
│  │   │ INACTIVE        │             │ ADMIN_PANEL_ACCESS        │    │    │
│  │   │ SUSPENDED       │             │ PERMISSION_GRANT          │    │    │
│  │   └─────────────────┘             │ PERMISSION_REVOKE         │    │    │
│  │                                   │ PERMISSION_VIEW           │    │    │
│  │                                   └───────────────────────────┘    │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

### 3.5 Notification Service

**Purpose:** Handles multi-channel notifications including Email, SMS/OTP, File Uploads, and Payment Processing.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                     NOTIFICATION SERVICE (Port 8083)                         │
│                     Database: confiance_notifications                        │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                    OTP CONTROLLER ENDPOINTS                         │    │
│  │                    Base: /api/v1/otp                                │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  POST /send              → Send OTP via SMS/Email                   │    │
│  │  POST /verify            → Verify OTP code                          │    │
│  │  POST /resend            → Resend OTP                               │    │
│  │                                                                     │    │
│  │  Rate Limits: 2/min, 10/hour, 20/day                               │    │
│  │  Max Verification Attempts: 5 per OTP                              │    │
│  │  OTP Validity: 5 minutes                                           │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                   PAYMENT CONTROLLER ENDPOINTS                      │    │
│  │                   Base: /api/v1/payments                            │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  POST /create-order              → Create Razorpay order            │    │
│  │  POST /verify                    → Verify payment signature         │    │
│  │  GET  /order/{orderId}           → Get payment details              │    │
│  │  GET  /user/{userId}             → Get user's payment history       │    │
│  │  POST /refund/{razorpayPaymentId}→ Initiate refund                  │    │
│  │  POST /webhook                   → Handle Razorpay webhooks         │    │
│  │                                                                     │    │
│  │  Rate Limits: 5 create/min, 10 verify/min                          │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                    FILE UPLOAD ENDPOINTS                            │    │
│  │                    Base: /api/v1/files                              │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  POST /upload            → Upload file to Cloudinary                │    │
│  │  GET  /{id}              → Get file details                         │    │
│  │  DELETE /{id}            → Delete file                              │    │
│  │                                                                     │    │
│  │  Max File Size: 10MB                                               │    │
│  │  Rate Limits: 10/min, 50/hour                                      │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                    THIRD-PARTY INTEGRATIONS                         │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │   ┌──────────────┐  ┌──────────────┐  ┌──────────────┐             │    │
│  │   │    TWILIO    │  │  CLOUDINARY  │  │   RAZORPAY   │             │    │
│  │   ├──────────────┤  ├──────────────┤  ├──────────────┤             │    │
│  │   │ SMS/OTP      │  │ Image/File   │  │ Payment      │             │    │
│  │   │ Sending      │  │ Storage      │  │ Gateway      │             │    │
│  │   │              │  │              │  │              │             │    │
│  │   │ Verify SID   │  │ Cloud Name   │  │ Key ID       │             │    │
│  │   │ Auth Token   │  │ API Key      │  │ Key Secret   │             │    │
│  │   │ Phone Number │  │ API Secret   │  │ Webhook      │             │    │
│  │   └──────────────┘  └──────────────┘  └──────────────┘             │    │
│  │                                                                     │    │
│  │   ┌──────────────────────────────────────────────────┐             │    │
│  │   │              EMAIL PROVIDERS                      │             │    │
│  │   ├──────────────────────────────────────────────────┤             │    │
│  │   │  SMTP (Gmail)  │  SendGrid  │  AWS SES           │             │    │
│  │   │  Port: 587     │  API Key   │  Region: us-east-1 │             │    │
│  │   └──────────────────────────────────────────────────┘             │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

### 3.6 Investment Service

**Purpose:** Manages investment products catalog and stock/fund recommendations.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                      INVESTMENT SERVICE (Port 8084)                          │
│                      Database: confiance_investments                         │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                 INVESTMENT CONTROLLER ENDPOINTS                     │    │
│  │                 Base: /api/v1/investments                           │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  GET  /                  → Get all products (paginated, 20/page)    │    │
│  │  GET  /{id}              → Get product by ID                        │    │
│  │  POST /                  → Create new product (admin only)          │    │
│  │  PUT  /{id}              → Update product                           │    │
│  │  DELETE /{id}            → Delete product                           │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │               RECOMMENDATION CONTROLLER ENDPOINTS                   │    │
│  │               Base: /api/v1/recommendations                         │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  GET  /                  → Get all recommendations (with filters)   │    │
│  │  GET  /{id}              → Get recommendation by ID                 │    │
│  │  GET  /status/{status}   → Filter by status (OPEN/CLOSED)           │    │
│  │  GET  /market/{market}   → Filter by market (NSE/BSE/NASDAQ/NYSE)   │    │
│  │  POST /                  → Create recommendation (admin only)       │    │
│  │  PUT  /{id}              → Update recommendation                    │    │
│  │  PUT  /{id}/close        → Close recommendation (set exit details)  │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                    INVESTMENT PRODUCT ENTITY                        │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │  ┌─────────────────────────────────────────────────────────────┐   │    │
│  │  │  InvestmentProduct                                          │   │    │
│  │  ├─────────────────────────────────────────────────────────────┤   │    │
│  │  │  id: Long (PK)                                              │   │    │
│  │  │  name: String                                               │   │    │
│  │  │  description: String                                        │   │    │
│  │  │  type: InvestmentType                                       │   │    │
│  │  │  expectedReturns: BigDecimal (2 decimal precision)          │   │    │
│  │  │  minInvestment: BigDecimal                                  │   │    │
│  │  │  maxInvestment: BigDecimal                                  │   │    │
│  │  │  lockInPeriod: Integer (months)                             │   │    │
│  │  │  status: InvestmentStatus (ACTIVE/INACTIVE/CLOSED)          │   │    │
│  │  │  createdAt: LocalDateTime                                   │   │    │
│  │  └─────────────────────────────────────────────────────────────┘   │    │
│  │                                                                     │    │
│  │  Investment Types:                                                  │    │
│  │  ┌───────────────────────────────────────────────────────────┐     │    │
│  │  │ MUTUAL_FUND │ STOCK │ BOND │ FIXED_DEPOSIT │ GOLD │ CRYPTO│    │    │
│  │  └───────────────────────────────────────────────────────────┘     │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                     RECOMMENDATION ENTITY                           │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │  ┌─────────────────────────────────────────────────────────────┐   │    │
│  │  │  Recommendation                                             │   │    │
│  │  ├─────────────────────────────────────────────────────────────┤   │    │
│  │  │  id: Long (PK)                                              │   │    │
│  │  │  market: Market (NSE/BSE/NASDAQ/NYSE)                       │   │    │
│  │  │  currency: String (default: INR)                            │   │    │
│  │  │  tickerSymbol: String (indexed)                             │   │    │
│  │  │  companyName: String                                        │   │    │
│  │  │  tradeType: TradeType (BUY/SELL/HOLD)                       │   │    │
│  │  │  recommendationDate: LocalDate (indexed)                    │   │    │
│  │  │  entryPrice: BigDecimal (3 decimal precision)               │   │    │
│  │  │  targetPrice: BigDecimal                                    │   │    │
│  │  │  stopLossPrice: BigDecimal                                  │   │    │
│  │  │  riskRewardRatio: BigDecimal (calculated)                   │   │    │
│  │  │  sellPrice: BigDecimal (actual exit)                        │   │    │
│  │  │  exitDate: LocalDate                                        │   │    │
│  │  │  holdingPeriod: Integer (days, calculated)                  │   │    │
│  │  │  status: RecommendationStatus (indexed)                     │   │    │
│  │  │  remarks: String (up to 1000 chars)                         │   │    │
│  │  │  createdByUserId: Long                                      │   │    │
│  │  │  createdAt, updatedAt: LocalDateTime                        │   │    │
│  │  └─────────────────────────────────────────────────────────────┘   │    │
│  │                                                                     │    │
│  │  Recommendation Statuses:                                           │    │
│  │  ┌────────────────────────────────────────────────────────────┐    │    │
│  │  │ OPEN │ CLOSED │ CANCELLED │ HIT_TARGET │ HIT_STOPLOSS      │    │    │
│  │  └────────────────────────────────────────────────────────────┘    │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

### 3.7 Transaction Service

**Purpose:** Records and tracks all financial transactions in the platform.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                     TRANSACTION SERVICE (Port 8085)                          │
│                     Database: confiance_transactions                         │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                TRANSACTION CONTROLLER ENDPOINTS                     │    │
│  │                Base: /api/v1/transactions                           │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  GET  /user/{userId}     → Get user's transactions (paginated)      │    │
│  │  GET  /{id}              → Get transaction by ID                    │    │
│  │  POST /                  → Create new transaction                   │    │
│  │  PUT  /{id}/status       → Update transaction status                │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                     TRANSACTION ENTITY                              │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │  ┌─────────────────────────────────────────────────────────────┐   │    │
│  │  │  Transaction                                                │   │    │
│  │  ├─────────────────────────────────────────────────────────────┤   │    │
│  │  │  id: Long (PK)                                              │   │    │
│  │  │  userId: Long (FK reference)                                │   │    │
│  │  │  type: TransactionType                                      │   │    │
│  │  │  amount: BigDecimal (19 digits, 2 decimal)                  │   │    │
│  │  │  status: TransactionStatus                                  │   │    │
│  │  │  description: String                                        │   │    │
│  │  │  referenceId: String (links to external transactions)       │   │    │
│  │  │  createdAt: LocalDateTime (auto-set)                        │   │    │
│  │  └─────────────────────────────────────────────────────────────┘   │    │
│  │                                                                     │    │
│  │  Transaction Types:                                                 │    │
│  │  ┌─────────────────────────────────────────────────────────────┐   │    │
│  │  │ DEPOSIT    │ WITHDRAWAL  │ INVESTMENT │ DIVIDEND            │   │    │
│  │  │ INTEREST   │ REFUND      │ COMMISSION │ FEE                 │   │    │
│  │  └─────────────────────────────────────────────────────────────┘   │    │
│  │                                                                     │    │
│  │  Transaction Statuses:                                              │    │
│  │  ┌─────────────────────────────────────────────────────────────┐   │    │
│  │  │ INITIATED │ PENDING │ COMPLETED │ FAILED │ CANCELLED │REVERSED│ │    │
│  │  └─────────────────────────────────────────────────────────────┘   │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                   TRANSACTION FLOW                                  │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │    INITIATED ──► PENDING ──► COMPLETED                             │    │
│  │         │            │            │                                 │    │
│  │         ▼            ▼            ▼                                 │    │
│  │    CANCELLED      FAILED      REVERSED                             │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

### 3.8 Portfolio Service

**Purpose:** Manages user investment portfolios, holdings, and trade execution.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                       PORTFOLIO SERVICE (Port 8086)                          │
│                       Database: confiance_portfolios                         │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                 PORTFOLIO CONTROLLER ENDPOINTS                      │    │
│  │                 Base: /api/v1/portfolio                             │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  GET  /user/{userId}     → Get user's portfolio (auto-creates)      │    │
│  │  PUT  /user/{userId}     → Update portfolio values                  │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                   TRADE CONTROLLER ENDPOINTS                        │    │
│  │                   Base: /api/v1/trades                              │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  GET  /user/{userId}     → Get user's trade history (paginated)     │    │
│  │  GET  /{id}              → Get trade by ID                          │    │
│  │  POST /                  → Execute new trade (BUY/SELL)             │    │
│  │  PUT  /{id}/close        → Close trade position                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                  HOLDING CONTROLLER ENDPOINTS                       │    │
│  │                  Base: /api/v1/holdings                             │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │  GET  /user/{userId}     → Get user's current holdings              │    │
│  │  GET  /{id}              → Get holding details                      │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                        ENTITIES                                     │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │  ┌─────────────────────┐  ┌─────────────────────┐                  │    │
│  │  │    Portfolio        │  │      Trade          │                  │    │
│  │  ├─────────────────────┤  ├─────────────────────┤                  │    │
│  │  │ id                  │  │ id                  │                  │    │
│  │  │ userId (unique)     │  │ userId              │                  │    │
│  │  │ totalInvested       │  │ ticker/productId    │                  │    │
│  │  │ currentValue        │  │ tradeType (BUY/SELL)│                  │    │
│  │  │ totalReturns        │  │ quantity            │                  │    │
│  │  │ returnsPercentage   │  │ pricePerUnit        │                  │    │
│  │  │ createdAt           │  │ totalCost           │                  │    │
│  │  │ updatedAt           │  │ tradeDate           │                  │    │
│  │  └─────────────────────┘  │ status              │                  │    │
│  │                           └─────────────────────┘                  │    │
│  │                                                                     │    │
│  │  ┌─────────────────────┐                                           │    │
│  │  │    UserHolding      │                                           │    │
│  │  ├─────────────────────┤                                           │    │
│  │  │ id                  │                                           │    │
│  │  │ userId              │                                           │    │
│  │  │ ticker/productId    │                                           │    │
│  │  │ quantityHeld        │                                           │    │
│  │  │ avgCostPerUnit      │                                           │    │
│  │  │ currentMarketPrice  │                                           │    │
│  │  │ currentValue        │                                           │    │
│  │  │ unrealizedGainLoss  │                                           │    │
│  │  │ lastUpdated         │                                           │    │
│  │  └─────────────────────┘                                           │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 4. Database Architecture

### Database Per Service Pattern

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         DATABASE ARCHITECTURE                                │
│                         MySQL 8.0 (Railway)                                 │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                     ONE DATABASE PER SERVICE                          │  │
│  │            (Microservices Database Isolation Pattern)                 │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│   ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐        │
│   │ confiance_auth  │    │ confiance_users │    │confiance_invest │        │
│   ├─────────────────┤    ├─────────────────┤    │     ments       │        │
│   │ refresh_tokens  │    │ users           │    ├─────────────────┤        │
│   │ password_reset  │    │ user_roles      │    │ investment_     │        │
│   │   _tokens       │    │ user_permissions│    │   products      │        │
│   └─────────────────┘    │ referrals       │    │ recommendations │        │
│                          │ commission_slabs│    └─────────────────┘        │
│                          └─────────────────┘                               │
│                                                                             │
│   ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐        │
│   │ confiance_      │    │ confiance_      │    │ confiance_      │        │
│   │  transactions   │    │  portfolios     │    │  notifications  │        │
│   ├─────────────────┤    ├─────────────────┤    ├─────────────────┤        │
│   │ transactions    │    │ portfolios      │    │ email_logs      │        │
│   │                 │    │ trades          │    │ otp_logs        │        │
│   │                 │    │ user_holdings   │    │ file_uploads    │        │
│   │                 │    │                 │    │ payments        │        │
│   │                 │    │                 │    │ user_notif...   │        │
│   └─────────────────┘    └─────────────────┘    └─────────────────┘        │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Entity Relationship Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    ENTITY RELATIONSHIPS (Simplified)                         │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│                           ┌───────────────┐                                 │
│                           │     USER      │                                 │
│                           │    (Core)     │                                 │
│                           └───────┬───────┘                                 │
│                                   │                                         │
│        ┌──────────────────────────┼──────────────────────────┐             │
│        │              │           │           │              │             │
│        ▼              ▼           ▼           ▼              ▼             │
│  ┌───────────┐  ┌───────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐      │
│  │ PORTFOLIO │  │  TRADES   │  │HOLDINGS │  │REFERRALS│  │PAYMENTS │      │
│  └───────────┘  └───────────┘  └─────────┘  └─────────┘  └─────────┘      │
│        │                                                                    │
│        └──────────────────────────┐                                        │
│                                   ▼                                         │
│                          ┌───────────────┐                                 │
│                          │ TRANSACTIONS  │                                 │
│                          └───────────────┘                                 │
│                                                                             │
│                    ┌──────────────────────────┐                            │
│                    │   INVESTMENT_PRODUCTS    │                            │
│                    └────────────┬─────────────┘                            │
│                                 │                                           │
│                    ┌────────────▼─────────────┐                            │
│                    │    RECOMMENDATIONS       │                            │
│                    │  (Stock/Fund Picks)      │                            │
│                    └──────────────────────────┘                            │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 5. Authentication & Security Flow

### JWT Authentication Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        JWT AUTHENTICATION FLOW                               │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                        1. USER LOGIN                                │    │
│  │                                                                     │    │
│  │   Client                   API Gateway              Auth Service    │    │
│  │     │                          │                         │          │    │
│  │     │  POST /api/v1/auth/login │                         │          │    │
│  │     │  {email, password}       │                         │          │    │
│  │     │─────────────────────────►│                         │          │    │
│  │     │                          │  Forward request        │          │    │
│  │     │                          │────────────────────────►│          │    │
│  │     │                          │                         │          │    │
│  │     │                          │    Validate credentials │          │    │
│  │     │                          │    (calls User Service) │          │    │
│  │     │                          │                         │          │    │
│  │     │                          │   Generate JWT tokens   │          │    │
│  │     │                          │◄────────────────────────│          │    │
│  │     │                          │   {accessToken,         │          │    │
│  │     │   Return tokens          │    refreshToken,        │          │    │
│  │     │◄─────────────────────────│    tokenType: "Bearer"} │          │    │
│  │     │                          │                         │          │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                  2. AUTHENTICATED REQUEST                           │    │
│  │                                                                     │    │
│  │   Client                   API Gateway              Target Service  │    │
│  │     │                          │                         │          │    │
│  │     │  GET /api/v1/portfolio/user/1                      │          │    │
│  │     │  Header: Authorization: Bearer <token>             │          │    │
│  │     │─────────────────────────►│                         │          │    │
│  │     │                          │                         │          │    │
│  │     │                          │  Validate JWT:          │          │    │
│  │     │                          │  - Check signature      │          │    │
│  │     │                          │  - Verify expiry        │          │    │
│  │     │                          │  - Extract claims       │          │    │
│  │     │                          │                         │          │    │
│  │     │                          │  Forward with user context          │    │
│  │     │                          │────────────────────────►│          │    │
│  │     │                          │                         │          │    │
│  │     │                          │   Process request       │          │    │
│  │     │                          │   Check permissions     │          │    │
│  │     │                          │                         │          │    │
│  │     │   Return response        │   Return data           │          │    │
│  │     │◄─────────────────────────│◄────────────────────────│          │    │
│  │     │                          │                         │          │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                     3. TOKEN REFRESH                                │    │
│  │                                                                     │    │
│  │   Client                   API Gateway              Auth Service    │    │
│  │     │                          │                         │          │    │
│  │     │  POST /api/v1/auth/refresh                         │          │    │
│  │     │  {refreshToken}          │                         │          │    │
│  │     │─────────────────────────►│                         │          │    │
│  │     │                          │────────────────────────►│          │    │
│  │     │                          │                         │          │    │
│  │     │                          │   Validate refresh token│          │    │
│  │     │                          │   Generate new tokens   │          │    │
│  │     │                          │◄────────────────────────│          │    │
│  │     │   Return new tokens      │                         │          │    │
│  │     │◄─────────────────────────│                         │          │    │
│  │     │                          │                         │          │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### JWT Token Structure

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          JWT TOKEN ANATOMY                                   │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌───────────────────────────────────────────────────────────────────────┐ │
│  │  eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9                                  │ │
│  │  .                                                                      │ │
│  │  eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4iLCJpYXQiOjE1MTYyMzkwMjJ9 │ │
│  │  .                                                                      │ │
│  │  SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c                           │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
│        │                              │                           │         │
│        │                              │                           │         │
│        ▼                              ▼                           ▼         │
│  ┌─────────────┐              ┌─────────────┐              ┌─────────────┐ │
│  │   HEADER    │              │   PAYLOAD   │              │  SIGNATURE  │ │
│  │  (Base64)   │              │  (Base64)   │              │  (Encoded)  │ │
│  ├─────────────┤              ├─────────────┤              ├─────────────┤ │
│  │ {           │              │ {           │              │ HMACSHA256( │ │
│  │   "alg":    │              │   "sub":    │              │   header +  │ │
│  │    "HS256", │              │    userId,  │              │   "." +     │ │
│  │   "typ":    │              │   "email":  │              │   payload,  │ │
│  │    "JWT"    │              │    "...",   │              │   secret    │ │
│  │ }           │              │   "roles":  │              │ )           │ │
│  │             │              │    [...],   │              │             │ │
│  │             │              │   "iat":    │              │             │ │
│  │             │              │    issued,  │              │             │ │
│  │             │              │   "exp":    │              │             │ │
│  │             │              │    expiry   │              │             │ │
│  │             │              │ }           │              │             │ │
│  └─────────────┘              └─────────────┘              └─────────────┘ │
│                                                                             │
│  Token Configuration:                                                       │
│  ├── Algorithm: HS256 (HMAC-SHA256)                                        │
│  ├── Access Token Expiry: 24 hours                                         │
│  ├── Refresh Token Expiry: 7 days                                          │
│  └── Secret: Configured via JWT_SECRET environment variable                │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Role-Based Access Control (RBAC)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    ROLE-BASED ACCESS CONTROL (RBAC)                          │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                         ROLE HIERARCHY                              │    │
│  │                                                                     │    │
│  │                      ┌─────────────────┐                            │    │
│  │                      │   ROLE_ADMIN    │                            │    │
│  │                      │  (Full Access)  │                            │    │
│  │                      └────────┬────────┘                            │    │
│  │                               │                                     │    │
│  │                      ┌────────▼────────┐                            │    │
│  │                      │  ROLE_MANAGER   │                            │    │
│  │                      │ (Manage Users)  │                            │    │
│  │                      └────────┬────────┘                            │    │
│  │                               │                                     │    │
│  │                      ┌────────▼────────┐                            │    │
│  │                      │   ROLE_USER     │                            │    │
│  │                      │ (Self Access)   │                            │    │
│  │                      └─────────────────┘                            │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                    PERMISSION MATRIX (14 Permissions)               │    │
│  ├────────────────────────────────────────────────────────────────────┤    │
│  │                                                                     │    │
│  │  Permission              │ ADMIN │ MANAGER │ USER │ Description    │    │
│  │  ────────────────────────┼───────┼─────────┼──────┼───────────────│    │
│  │  READ_USER               │   ✓   │    ✓    │  ✓*  │ View users    │    │
│  │  WRITE_USER              │   ✓   │    ✓    │  ✓*  │ Edit users    │    │
│  │  DELETE_USER             │   ✓   │    ✗    │  ✗   │ Delete users  │    │
│  │  READ_INVESTMENT         │   ✓   │    ✓    │  ✓   │ View products │    │
│  │  WRITE_INVESTMENT        │   ✓   │    ✗    │  ✗   │ Create/edit   │    │
│  │  DELETE_INVESTMENT       │   ✓   │    ✗    │  ✗   │ Delete        │    │
│  │  READ_TRANSACTION        │   ✓   │    ✓    │  ✓*  │ View txns     │    │
│  │  WRITE_TRANSACTION       │   ✓   │    ✗    │  ✓*  │ Create txns   │    │
│  │  READ_PORTFOLIO          │   ✓   │    ✓    │  ✓*  │ View portfolio│    │
│  │  WRITE_PORTFOLIO         │   ✓   │    ✗    │  ✓*  │ Edit portfolio│    │
│  │  ADMIN_PANEL_ACCESS      │   ✓   │    ✓    │  ✗   │ Admin panel   │    │
│  │  PERMISSION_GRANT        │   ✓   │    ✗    │  ✗   │ Grant perms   │    │
│  │  PERMISSION_REVOKE       │   ✓   │    ✗    │  ✗   │ Revoke perms  │    │
│  │  PERMISSION_VIEW         │   ✓   │    ✓    │  ✗   │ View perms    │    │
│  │                                                                     │    │
│  │  * USER role: Only for own data                                     │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 6. API Flow Diagrams

### User Registration Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                       USER REGISTRATION FLOW                                 │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│    CLIENT              API GATEWAY         USER SERVICE     NOTIFICATION    │
│      │                     │                    │              SERVICE      │
│      │                     │                    │                 │         │
│      │  1. POST /register  │                    │                 │         │
│      │  {email, password,  │                    │                 │         │
│      │   firstName, ...}   │                    │                 │         │
│      │────────────────────►│                    │                 │         │
│      │                     │                    │                 │         │
│      │                     │  2. Route to user  │                 │         │
│      │                     │────────────────────►                 │         │
│      │                     │                    │                 │         │
│      │                     │      3. Validate input               │         │
│      │                     │      - Check email unique            │         │
│      │                     │      - Validate password             │         │
│      │                     │      - Generate referral code        │         │
│      │                     │                    │                 │         │
│      │                     │      4. Create user (PENDING_VERIFY) │         │
│      │                     │      - BCrypt password               │         │
│      │                     │      - Assign ROLE_USER              │         │
│      │                     │                    │                 │         │
│      │                     │                    │  5. Send OTP    │         │
│      │                     │                    │────────────────►│         │
│      │                     │                    │                 │         │
│      │                     │                    │  (via Twilio/   │         │
│      │                     │                    │   Email)        │         │
│      │                     │                    │                 │         │
│      │                     │  6. Return user    │◄────────────────│         │
│      │   7. Success        │◄───────────────────│                 │         │
│      │◄────────────────────│                    │                 │         │
│      │                     │                    │                 │         │
│      │  8. POST /otp/verify│                    │                 │         │
│      │────────────────────►│─────────────────────────────────────►│         │
│      │                     │                    │                 │         │
│      │                     │                    │  9. Verify OTP  │         │
│      │                     │                    │  Update status  │         │
│      │                     │                    │  to ACTIVE      │         │
│      │                     │                    │◄────────────────│         │
│      │  10. Verified       │                    │                 │         │
│      │◄────────────────────│◄───────────────────│                 │         │
│      │                     │                    │                 │         │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Investment Purchase Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                       INVESTMENT PURCHASE FLOW                               │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  CLIENT    GATEWAY   INVESTMENT  NOTIFICATION  TRANSACTION  PORTFOLIO      │
│    │          │        SERVICE     SERVICE       SERVICE     SERVICE       │
│    │          │           │           │             │            │          │
│    │  1. GET products     │           │             │            │          │
│    │─────────────────────►│           │             │            │          │
│    │          │───────────►           │             │            │          │
│    │  2. Products list    │           │             │            │          │
│    │◄─────────────────────│◄──────────│             │            │          │
│    │          │           │           │             │            │          │
│    │  3. SELECT product   │           │             │            │          │
│    │  POST /payments/create-order     │             │            │          │
│    │─────────────────────────────────►│             │            │          │
│    │          │           │           │             │            │          │
│    │  4. Razorpay order created       │             │            │          │
│    │  {orderId, amount}   │           │             │            │          │
│    │◄─────────────────────────────────│             │            │          │
│    │          │           │           │             │            │          │
│    │  5. Complete payment (Razorpay UI)             │            │          │
│    │          │           │           │             │            │          │
│    │  6. POST /payments/verify        │             │            │          │
│    │─────────────────────────────────►│             │            │          │
│    │          │           │           │             │            │          │
│    │  7. Verify signature │           │             │            │          │
│    │     Update payment status COMPLETED            │            │          │
│    │          │           │           │             │            │          │
│    │          │           │           │  8. Create  │            │          │
│    │          │           │           │  INVESTMENT │            │          │
│    │          │           │           │  transaction│            │          │
│    │          │           │           │────────────►│            │          │
│    │          │           │           │             │            │          │
│    │          │           │           │             │ 9. Update  │          │
│    │          │           │           │             │ portfolio  │          │
│    │          │           │           │             │───────────►│          │
│    │          │           │           │             │            │          │
│    │  10. Investment successful       │             │            │          │
│    │◄─────────────────────────────────│◄────────────│◄───────────│          │
│    │          │           │           │             │            │          │
│    │  11. Send confirmation email     │             │            │          │
│    │          │           │           │             │            │          │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Password Reset Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        PASSWORD RESET FLOW                                   │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│    CLIENT              API GATEWAY         AUTH SERVICE     NOTIFICATION    │
│      │                     │                    │              SERVICE      │
│      │                     │                    │                 │         │
│      │  1. POST /forgot-password               │                 │         │
│      │  {email}            │                    │                 │         │
│      │────────────────────►│                    │                 │         │
│      │                     │                    │                 │         │
│      │                     │  2. Forward        │                 │         │
│      │                     │────────────────────►                 │         │
│      │                     │                    │                 │         │
│      │                     │     3. Generate reset token          │         │
│      │                     │     - Create UUID token              │         │
│      │                     │     - Store with expiry (1hr)        │         │
│      │                     │                    │                 │         │
│      │                     │                    │  4. Send email  │         │
│      │                     │                    │────────────────►│         │
│      │                     │                    │  with reset link│         │
│      │                     │                    │                 │         │
│      │   5. Check email    │◄───────────────────│◄────────────────│         │
│      │◄────────────────────│                    │                 │         │
│      │                     │                    │                 │         │
│      │  ═══════════════════════════════════════════════════════════        │
│      │                   USER CLICKS EMAIL LINK                            │
│      │  ═══════════════════════════════════════════════════════════        │
│      │                     │                    │                 │         │
│      │  6. GET /verify-reset-token?token=xxx   │                 │         │
│      │────────────────────►│                    │                 │         │
│      │                     │────────────────────►                 │         │
│      │                     │                    │                 │         │
│      │   7. Token valid    │     Validate token │                 │         │
│      │◄────────────────────│◄───────────────────│                 │         │
│      │                     │                    │                 │         │
│      │  8. POST /reset-password                │                 │         │
│      │  {token, newPassword}                   │                 │         │
│      │────────────────────►│                    │                 │         │
│      │                     │────────────────────►                 │         │
│      │                     │                    │                 │         │
│      │                     │     9. Validate token                │         │
│      │                     │     - BCrypt new password            │         │
│      │                     │     - Update user                    │         │
│      │                     │     - Mark token used                │         │
│      │                     │                    │                 │         │
│      │  10. Password reset │◄───────────────────│                 │         │
│      │      successful     │                    │                 │         │
│      │◄────────────────────│                    │                 │         │
│      │                     │                    │                 │         │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 7. User Journey Flows

### Complete User Journey

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                       COMPLETE USER JOURNEY MAP                              │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │  ONBOARDING PHASE                                                    │   │
│  │  ════════════════                                                    │   │
│  │                                                                      │   │
│  │   ┌─────────┐    ┌──────────┐    ┌──────────┐    ┌─────────────┐   │   │
│  │   │ REGISTER│───►│VERIFY OTP│───►│ COMPLETE │───►│    LOGIN    │   │   │
│  │   │  (1)    │    │   (2)    │    │ PROFILE  │    │     (4)     │   │   │
│  │   └─────────┘    └──────────┘    │   (3)    │    └─────────────┘   │   │
│  │                                  └──────────┘                       │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                          │                                  │
│                                          ▼                                  │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │  INVESTMENT PHASE                                                    │   │
│  │  ════════════════                                                    │   │
│  │                                                                      │   │
│  │   ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌─────────────┐  │   │
│  │   │  BROWSE  │───►│  SELECT  │───►│   MAKE   │───►│   CONFIRM   │  │   │
│  │   │ PRODUCTS │    │ PRODUCT  │    │ PAYMENT  │    │ INVESTMENT  │  │   │
│  │   │   (5)    │    │   (6)    │    │   (7)    │    │    (8)      │  │   │
│  │   └──────────┘    └──────────┘    └──────────┘    └─────────────┘  │   │
│  │                                                                      │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                          │                                  │
│                                          ▼                                  │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │  MANAGEMENT PHASE                                                    │   │
│  │  ════════════════                                                    │   │
│  │                                                                      │   │
│  │   ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌─────────────┐  │   │
│  │   │   VIEW   │    │   VIEW   │    │   VIEW   │    │    VIEW     │  │   │
│  │   │PORTFOLIO │    │ HOLDINGS │    │  TRADES  │    │TRANSACTIONS │  │   │
│  │   │   (9)    │    │  (10)    │    │  (11)    │    │   (12)      │  │   │
│  │   └──────────┘    └──────────┘    └──────────┘    └─────────────┘  │   │
│  │                                                                      │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                          │                                  │
│                                          ▼                                  │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │  ENGAGEMENT PHASE                                                    │   │
│  │  ════════════════                                                    │   │
│  │                                                                      │   │
│  │   ┌──────────┐    ┌──────────┐    ┌──────────┐                      │   │
│  │   │   VIEW   │    │  REFER   │    │   EARN   │                      │   │
│  │   │ RECOMMEND│    │ FRIENDS  │    │COMMISSION│                      │   │
│  │   │  ATIONS  │    │  (14)    │    │  (15)    │                      │   │
│  │   │  (13)    │    └──────────┘    └──────────┘                      │   │
│  │   └──────────┘                                                       │   │
│  │                                                                      │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 8. Third-Party Integrations

### Integration Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                     THIRD-PARTY INTEGRATIONS                                 │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│                         NOTIFICATION SERVICE                                 │
│                              (Port 8083)                                    │
│                                   │                                         │
│         ┌─────────────────────────┼─────────────────────────┐               │
│         │                         │                         │               │
│         ▼                         ▼                         ▼               │
│  ┌─────────────────┐      ┌─────────────────┐      ┌─────────────────┐     │
│  │     TWILIO      │      │   CLOUDINARY    │      │    RAZORPAY     │     │
│  │   (SMS & OTP)   │      │ (File Storage)  │      │   (Payments)    │     │
│  ├─────────────────┤      ├─────────────────┤      ├─────────────────┤     │
│  │                 │      │                 │      │                 │     │
│  │ • Send SMS      │      │ • Upload images │      │ • Create orders │     │
│  │ • Verify OTP    │      │ • Upload files  │      │ • Verify payment│     │
│  │ • Phone verify  │      │ • Manage assets │      │ • Process refund│     │
│  │                 │      │ • CDN delivery  │      │ • Webhooks      │     │
│  │                 │      │                 │      │                 │     │
│  │ Config:         │      │ Config:         │      │ Config:         │     │
│  │ - Account SID   │      │ - Cloud Name    │      │ - Key ID        │     │
│  │ - Auth Token    │      │ - API Key       │      │ - Key Secret    │     │
│  │ - Phone Number  │      │ - API Secret    │      │ - Webhook Secret│     │
│  │ - Verify SID    │      │ - Folder        │      │                 │     │
│  │                 │      │                 │      │                 │     │
│  └─────────────────┘      └─────────────────┘      └─────────────────┘     │
│                                                                             │
│         ┌─────────────────────────────────────────────────────┐             │
│         │                   EMAIL PROVIDERS                    │             │
│         ├─────────────────────────────────────────────────────┤             │
│         │                                                      │             │
│         │  ┌──────────┐    ┌──────────────┐    ┌───────────┐  │             │
│         │  │   SMTP   │    │   SENDGRID   │    │  AWS SES  │  │             │
│         │  │ (Gmail)  │    │    (API)     │    │  (Cloud)  │  │             │
│         │  ├──────────┤    ├──────────────┤    ├───────────┤  │             │
│         │  │smtp.gmail│    │ API Key      │    │ Access Key│  │             │
│         │  │.com:587  │    │              │    │ Secret Key│  │             │
│         │  └──────────┘    └──────────────┘    └───────────┘  │             │
│         │                                                      │             │
│         │         Configurable via EMAIL_PROVIDER env         │             │
│         │                                                      │             │
│         └─────────────────────────────────────────────────────┘             │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Payment Flow with Razorpay

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                      RAZORPAY PAYMENT FLOW                                   │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│   CLIENT              NOTIFICATION           RAZORPAY                       │
│     │                   SERVICE                 │                           │
│     │                      │                    │                           │
│     │  1. Create Order     │                    │                           │
│     │  {amount, userId,    │                    │                           │
│     │   description}       │                    │                           │
│     │─────────────────────►│                    │                           │
│     │                      │                    │                           │
│     │                      │  2. orders.create()│                           │
│     │                      │───────────────────►│                           │
│     │                      │                    │                           │
│     │                      │  3. Order created  │                           │
│     │                      │◄───────────────────│                           │
│     │                      │                    │                           │
│     │  4. Return order     │                    │                           │
│     │  {orderId, amount,   │                    │                           │
│     │   currency, key}     │                    │                           │
│     │◄─────────────────────│                    │                           │
│     │                      │                    │                           │
│     │  ════════════════════════════════════════                            │
│     │  5. Open Razorpay Checkout                │                           │
│     │     (Client-side SDK)                     │                           │
│     │                      │                    │                           │
│     │     6. User completes payment             │                           │
│     │─────────────────────────────────────────►│                           │
│     │                      │                    │                           │
│     │  7. Payment response │                    │                           │
│     │  {paymentId, orderId,│                    │                           │
│     │   signature}         │                    │                           │
│     │◄─────────────────────────────────────────│                           │
│     │  ════════════════════════════════════════                            │
│     │                      │                    │                           │
│     │  8. Verify Payment   │                    │                           │
│     │  {paymentId, orderId,│                    │                           │
│     │   signature}         │                    │                           │
│     │─────────────────────►│                    │                           │
│     │                      │                    │                           │
│     │                      │  9. Verify signature                           │
│     │                      │  HMAC-SHA256(orderId|paymentId, secret)        │
│     │                      │                    │                           │
│     │                      │  10. Update payment status                     │
│     │                      │      to COMPLETED  │                           │
│     │                      │                    │                           │
│     │  11. Payment verified│                    │                           │
│     │◄─────────────────────│                    │                           │
│     │                      │                    │                           │
│     │                      │  12. Webhook       │                           │
│     │                      │◄───────────────────│                           │
│     │                      │  (async notify)    │                           │
│     │                      │                    │                           │
│                                                                             │
│   Payment Entity:                                                           │
│   ├── internalOrderId: UUID (unique)                                        │
│   ├── razorpayOrderId: String                                               │
│   ├── razorpayPaymentId: String                                             │
│   ├── razorpaySignature: String                                             │
│   ├── amount, paidAmount, dueAmount: BigDecimal                             │
│   ├── currency: INR (default)                                               │
│   ├── status: CREATED → PENDING → COMPLETED/FAILED/REFUNDED                │
│   └── webhookPayload: JSON                                                  │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 9. Deployment Architecture

### Production Deployment (Flux + Railway)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                     PRODUCTION DEPLOYMENT ARCHITECTURE                       │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                        FLUX CLOUD                                   │    │
│  │                   (cloud.runonflux.com)                             │    │
│  │                                                                     │    │
│  │   ┌─────────────────────────────────────────────────────────────┐  │    │
│  │   │                   DOCKER CONTAINERS                          │  │    │
│  │   │                                                              │  │    │
│  │   │  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐    │  │    │
│  │   │  │Discovery │  │   API    │  │   Auth   │  │   User   │    │  │    │
│  │   │  │ :8761    │  │ Gateway  │  │ Service  │  │ Service  │    │  │    │
│  │   │  │          │  │  :8080   │  │  :8081   │  │  :8082   │    │  │    │
│  │   │  └──────────┘  └──────────┘  └──────────┘  └──────────┘    │  │    │
│  │   │                                                              │  │    │
│  │   │  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐    │  │    │
│  │   │  │Notificat │  │Investment│  │Transact- │  │Portfolio │    │  │    │
│  │   │  │ion :8083 │  │  :8084   │  │ion :8085 │  │  :8086   │    │  │    │
│  │   │  └──────────┘  └──────────┘  └──────────┘  └──────────┘    │  │    │
│  │   │                                                              │  │    │
│  │   └─────────────────────────────────────────────────────────────┘  │    │
│  │                                                                     │    │
│  │   Image Source: Docker Hub (rahulb15/confiance-*)                  │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                    │                                        │
│                                    │ HTTPS                                  │
│                                    ▼                                        │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                       RAILWAY CLOUD                                 │    │
│  │                     (railway.app)                                   │    │
│  │                                                                     │    │
│  │   ┌─────────────────────────┐    ┌─────────────────────────┐       │    │
│  │   │        MySQL 8.0        │    │        Redis 7          │       │    │
│  │   │                         │    │                         │       │    │
│  │   │  Host: caboose.proxy.   │    │  Host: hopper.proxy.    │       │    │
│  │   │        rlwy.net         │    │        rlwy.net         │       │    │
│  │   │  Port: 12992            │    │  Port: 36629            │       │    │
│  │   │                         │    │                         │       │    │
│  │   │  Databases:             │    │  Usage:                 │       │    │
│  │   │  • confiance_auth       │    │  • Session cache        │       │    │
│  │   │  • confiance_users      │    │  • Token storage        │       │    │
│  │   │  • confiance_investments│    │  • Rate limiting        │       │    │
│  │   │  • confiance_transactions    │  • OTP storage          │       │    │
│  │   │  • confiance_portfolios │    │                         │       │    │
│  │   │  • confiance_notifications   │                         │       │    │
│  │   │                         │    │                         │       │    │
│  │   └─────────────────────────┘    └─────────────────────────┘       │    │
│  │                                                                     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### CI/CD Pipeline

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         CI/CD PIPELINE                                       │
│                     (GitHub Actions)                                        │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│   ┌─────────┐      ┌─────────┐      ┌─────────┐      ┌─────────┐          │
│   │  CODE   │      │  BUILD  │      │  TEST   │      │  PUSH   │          │
│   │ COMMIT  │─────►│  MAVEN  │─────►│ (Unit)  │─────►│ DOCKER  │          │
│   └─────────┘      └─────────┘      └─────────┘      │   HUB   │          │
│        │                                              └────┬────┘          │
│        │                                                   │               │
│        │  Trigger: push to main                            │               │
│        │  or manual dispatch                               ▼               │
│        │                                        ┌─────────────────┐        │
│        │                                        │     DEPLOY      │        │
│        │                                        │    TO FLUX      │        │
│        │                                        └─────────────────┘        │
│        │                                                                    │
│   ┌────▼────────────────────────────────────────────────────────────────┐  │
│   │                    WORKFLOW STEPS                                    │  │
│   │                                                                      │  │
│   │  1. Checkout code                                                    │  │
│   │  2. Setup Java 21                                                    │  │
│   │  3. Cache Maven dependencies                                         │  │
│   │  4. Build with Maven (mvn clean package -DskipTests)                │  │
│   │  5. Build Docker image                                               │  │
│   │  6. Login to Docker Hub                                              │  │
│   │  7. Push image with :latest tag                                      │  │
│   │                                                                      │  │
│   └─────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│   Docker Images (Docker Hub):                                               │
│   ├── rahulb15/confiance-discovery-service:latest                          │
│   ├── rahulb15/confiance-api-gateway:latest                                │
│   ├── rahulb15/confiance-auth-service:latest                               │
│   ├── rahulb15/confiance-user-service:latest                               │
│   ├── rahulb15/confiance-notification-service:latest                       │
│   ├── rahulb15/confiance-investment-service:latest                         │
│   ├── rahulb15/confiance-transaction-service:latest                        │
│   └── rahulb15/confiance-portfolio-service:latest                          │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 10. Complete API Reference

### Authentication APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `POST` | `/api/v1/auth/login` | User login, returns JWT tokens | No |
| `POST` | `/api/v1/auth/refresh` | Refresh access token | No |
| `POST` | `/api/v1/auth/logout` | Logout and revoke tokens | Yes |
| `POST` | `/api/v1/auth/forgot-password` | Request password reset | No |
| `GET` | `/api/v1/auth/verify-reset-token` | Validate reset token | No |
| `POST` | `/api/v1/auth/reset-password` | Complete password reset | No |

### User APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `POST` | `/api/v1/users/register` | Register new user | No |
| `GET` | `/api/v1/users/{id}` | Get user by ID | Yes |
| `GET` | `/api/v1/users/{id}/info` | Get detailed user info | Yes |
| `PUT` | `/api/v1/users/{id}` | Update user profile | Yes |
| `DELETE` | `/api/v1/users/{id}` | Soft delete user | Yes (Admin) |
| `GET` | `/api/v1/users` | Get all users (paginated) | Yes (Admin) |
| `POST` | `/api/v1/users/{id}/roles` | Add role to user | Yes (Admin) |
| `DELETE` | `/api/v1/users/{id}/roles` | Remove role from user | Yes (Admin) |
| `GET` | `/api/v1/users/by-email` | Find user by email | Yes |
| `PUT` | `/api/v1/users/{id}/password` | Change password | Yes |

### Admin APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `GET` | `/api/v1/admin/permissions/available` | List all permissions | Yes (Admin) |
| `GET` | `/api/v1/admin/permissions/user/{userId}` | Get user's permissions | Yes (Admin) |
| `POST` | `/api/v1/admin/permissions/grant` | Grant permissions | Yes (Admin) |
| `POST` | `/api/v1/admin/permissions/revoke` | Revoke permissions | Yes (Admin) |
| `PUT` | `/api/v1/admin/permissions/user/{userId}` | Set user permissions | Yes (Admin) |

### Investment APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `GET` | `/api/v1/investments` | Get all products (paginated) | Yes |
| `GET` | `/api/v1/investments/{id}` | Get product by ID | Yes |
| `POST` | `/api/v1/investments` | Create new product | Yes (Admin) |
| `PUT` | `/api/v1/investments/{id}` | Update product | Yes (Admin) |
| `DELETE` | `/api/v1/investments/{id}` | Delete product | Yes (Admin) |

### Recommendation APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `GET` | `/api/v1/recommendations` | Get all recommendations | Yes |
| `GET` | `/api/v1/recommendations/{id}` | Get recommendation by ID | Yes |
| `GET` | `/api/v1/recommendations/status/{status}` | Filter by status | Yes |
| `GET` | `/api/v1/recommendations/market/{market}` | Filter by market | Yes |
| `POST` | `/api/v1/recommendations` | Create recommendation | Yes (Admin) |
| `PUT` | `/api/v1/recommendations/{id}` | Update recommendation | Yes (Admin) |
| `PUT` | `/api/v1/recommendations/{id}/close` | Close recommendation | Yes (Admin) |

### Transaction APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `GET` | `/api/v1/transactions/user/{userId}` | Get user's transactions | Yes |
| `GET` | `/api/v1/transactions/{id}` | Get transaction by ID | Yes |
| `POST` | `/api/v1/transactions` | Create transaction | Yes |
| `PUT` | `/api/v1/transactions/{id}/status` | Update transaction status | Yes (Admin) |

### Portfolio APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `GET` | `/api/v1/portfolio/user/{userId}` | Get user's portfolio | Yes |
| `PUT` | `/api/v1/portfolio/user/{userId}` | Update portfolio | Yes |

### Trade APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `GET` | `/api/v1/trades/user/{userId}` | Get user's trades | Yes |
| `GET` | `/api/v1/trades/{id}` | Get trade by ID | Yes |
| `POST` | `/api/v1/trades` | Execute trade | Yes |
| `PUT` | `/api/v1/trades/{id}/close` | Close trade position | Yes |

### Holding APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `GET` | `/api/v1/holdings/user/{userId}` | Get user's holdings | Yes |
| `GET` | `/api/v1/holdings/{id}` | Get holding details | Yes |

### Notification APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `POST` | `/api/v1/notifications/send` | Send notification | Yes |
| `GET` | `/api/v1/notifications/user/{userId}` | Get user notifications | Yes |

### OTP APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `POST` | `/api/v1/otp/send` | Send OTP | No |
| `POST` | `/api/v1/otp/verify` | Verify OTP | No |
| `POST` | `/api/v1/otp/resend` | Resend OTP | No |

### Payment APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `POST` | `/api/v1/payments/create-order` | Create Razorpay order | Yes |
| `POST` | `/api/v1/payments/verify` | Verify payment | Yes |
| `GET` | `/api/v1/payments/order/{orderId}` | Get payment details | Yes |
| `GET` | `/api/v1/payments/user/{userId}` | Get user's payments | Yes |
| `POST` | `/api/v1/payments/refund/{paymentId}` | Initiate refund | Yes (Admin) |
| `POST` | `/api/v1/payments/webhook` | Razorpay webhook | No |

### File Upload APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `POST` | `/api/v1/files/upload` | Upload file | Yes |
| `GET` | `/api/v1/files/{id}` | Get file details | Yes |
| `DELETE` | `/api/v1/files/{id}` | Delete file | Yes |

### Referral APIs

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `GET` | `/api/v1/referrals/user/{userId}` | Get user's referrals | Yes |
| `GET` | `/api/v1/referrals/commission/{userId}` | Get commission summary | Yes |
| `POST` | `/api/v1/referrals` | Record new referral | Yes |

---

## Standard API Response Format

### Success Response
```json
{
  "success": true,
  "message": "Operation successful",
  "data": { /* response data */ },
  "timestamp": "2026-01-18T10:30:00"
}
```

### Error Response
```json
{
  "success": false,
  "message": "Error description",
  "timestamp": "2026-01-18T10:30:00"
}
```

### Paginated Response
```json
{
  "success": true,
  "message": "Success",
  "data": {
    "content": [ /* array of items */ ],
    "pageNumber": 0,
    "pageSize": 20,
    "totalElements": 100,
    "totalPages": 5,
    "last": false,
    "first": true
  },
  "timestamp": "2026-01-18T10:30:00"
}
```

---

## Environment Variables Reference

### Database Configuration
```
MYSQL_HOST=caboose.proxy.rlwy.net
MYSQL_PORT=12992
MYSQL_USERNAME=root
MYSQL_PASSWORD=<password>
```

### Redis Configuration
```
SPRING_REDIS_HOST=hopper.proxy.rlwy.net
SPRING_REDIS_PORT=36629
SPRING_REDIS_PASSWORD=<password>
```

### JWT Configuration
```
JWT_SECRET=<your-secret-key>
JWT_EXPIRATION=86400000
```

### Service Discovery
```
EUREKA_HOST=discovery-service
EUREKA_CLIENT_SERVICEURL_DEFAULTZONE=http://discovery-service:8761/eureka
```

### Twilio (SMS/OTP)
```
TWILIO_ACCOUNT_SID=<account-sid>
TWILIO_AUTH_TOKEN=<auth-token>
TWILIO_PHONE_NUMBER=<phone-number>
TWILIO_VERIFY_SERVICE_SID=<verify-service-sid>
```

### Cloudinary (File Upload)
```
CLOUDINARY_CLOUD_NAME=<cloud-name>
CLOUDINARY_API_KEY=<api-key>
CLOUDINARY_API_SECRET=<api-secret>
```

### Razorpay (Payments)
```
RAZORPAY_KEY_ID=<key-id>
RAZORPAY_KEY_SECRET=<key-secret>
RAZORPAY_WEBHOOK_SECRET=<webhook-secret>
```

### Email Configuration
```
EMAIL_PROVIDER=smtp|sendgrid|ses
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USERNAME=<email>
MAIL_PASSWORD=<password>
SENDGRID_API_KEY=<api-key>
```

---

## Quick Start Commands

### Local Development
```bash
# Start all services
cd flux
docker-compose -f docker-compose-local.yml up -d

# View logs
docker-compose -f docker-compose-local.yml logs -f

# Stop services
docker-compose -f docker-compose-local.yml down

# Stop and remove data
docker-compose -f docker-compose-local.yml down -v
```

### Access Points (Local)
- **API Gateway:** http://localhost:8080
- **Eureka Dashboard:** http://localhost:8761
- **MySQL:** localhost:3306
- **Redis:** localhost:6379

---

## Summary

**Confiance Financial Platform** is a production-ready, enterprise-grade microservices architecture for financial investment management. Key highlights:

1. **9 Microservices** - Each with dedicated responsibility and database
2. **Comprehensive Security** - JWT authentication + RBAC + 14 fine-grained permissions
3. **Multi-channel Notifications** - Email, SMS, OTP via Twilio
4. **Payment Processing** - Razorpay integration with webhooks
5. **File Management** - Cloudinary-based storage
6. **Investment Management** - Products, recommendations, portfolios
7. **Transaction Tracking** - Complete financial audit trail
8. **Referral System** - Commission-based user referrals
9. **Production-ready DevOps** - Docker, GitHub Actions CI/CD, Flux deployment

---

**Document Version:** 1.0
**Last Updated:** January 18, 2026
**Maintained By:** Confiance Development Team
