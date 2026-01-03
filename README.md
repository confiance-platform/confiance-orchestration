# Confiance Financial Platform

**Version:** 1.0.0
**Last Updated:** 2026-01-03

A comprehensive microservices-based financial investment platform built with Spring Boot and Spring Cloud.

---

## Table of Contents

1. [Overview](#overview)
2. [Quick Start](#quick-start)
3. [GitHub Actions CI/CD Setup](#github-actions-cicd-setup)
4. [Local Development](#local-development)
5. [Architecture](#architecture)
6. [API Documentation](#api-documentation)
7. [RBAC System](#rbac-system)
8. [Deployment](#deployment)
9. [Troubleshooting](#troubleshooting)
10. [Changelog](#changelog)

---

## Overview

### Key Features

- **Microservices Architecture** - 9 independently deployable services
- **JWT Authentication** - Stateless token-based security
- **Role-Based Access Control** - 14 fine-grained permissions
- **Investment Management** - Multiple investment product types
- **Transaction Processing** - Complete financial transaction lifecycle
- **Portfolio Analytics** - Real-time portfolio tracking
- **Email Notifications** - Automated notification system
- **Service Discovery** - Eureka-based service registration
- **API Gateway** - Centralized routing and security

### Technology Stack

- **Framework**: Spring Boot 3.2.1, Spring Cloud 2023.0.0
- **Security**: Spring Security, JWT (JJWT 0.12.3)
- **Database**: MySQL 8.0.33
- **Cache**: Redis
- **Build**: Maven 3.11.0
- **Java**: 17
- **Containerization**: Docker, Docker Compose
- **CI/CD**: GitHub Actions
- **API Docs**: Swagger/OpenAPI 3

### Microservices

| Service | Port | Purpose |
|---------|------|---------|
| Discovery Service | 8761 | Eureka service registry |
| Config Service | 8888 | Centralized configuration |
| API Gateway | 8080 | Routing, load balancing |
| Auth Service | 8081 | Authentication, JWT tokens |
| User Service | 8082 | User management, RBAC |
| Notification Service | 8083 | Email notifications |
| Investment Service | 8084 | Investment products |
| Transaction Service | 8085 | Financial transactions |
| Portfolio Service | 8086 | Portfolio management |

---

## Quick Start

### Prerequisites

- Docker 20.10+
- Docker Compose 2.0+
- 8GB RAM minimum
- 20GB free disk space

### 1. Clone and Setup

```bash
# Clone the repository
git clone https://github.com/confiance-platform/confiance-backend.git
cd confiance-backend

# Copy environment template
cp .env.example .env
```

### 2. Start All Services

```bash
# Build and start
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f
```

### 3. Verify Deployment

```bash
# Check Eureka Dashboard
open http://localhost:8761

# Check API Gateway health
curl http://localhost:8080/actuator/health
```

### 4. Test Login

```bash
curl -X POST http://localhost:8080/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@confiance.com",
    "password": "Admin@123"
  }'
```

### Default Admin Credentials

**⚠️ SECURITY WARNING: Change these credentials immediately after first login!**

- **Super Admin**
  - Email: `superadmin@confiance.com`
  - Password: `Admin@123`
  - Role: `ROLE_SUPER_ADMIN` (All 14 permissions)

- **Admin**
  - Email: `admin@confiance.com`
  - Password: `Admin@123`
  - Role: `ROLE_ADMIN` (12 permissions)

---

## GitHub Actions CI/CD Setup

### Architecture Overview

Your multi-repo setup works as follows:

```
confiance-parent (GitHub Packages - PUBLIC)
    ↓
common-lib (GitHub Packages - PUBLIC)
    ↓
All 9 services (depend on parent + common-lib)
    ↓
GitHub Actions builds each service independently
    ↓
Docker images pushed to Docker Hub
```

### Current Status

✅ **Completed:**
- Root POM renamed to `confiance-parent`
- All service POMs updated to use `confiance-parent`
- All services configured to use GitHub Packages
- `common-lib` configured for GitHub Packages publishing
- `discovery-service` workflow updated as template
- Local builds working perfectly

⏳ **Remaining Tasks:**
- Update remaining service workflows (8 services)
- Ensure GitHub Packages are PUBLIC
- Push all changes to GitHub
- Verify all builds succeed

### How It Works

#### For Local Development

```bash
# Build from root - uses local parent POM
cd /path/to/confiance-backend
mvn clean install
```

**No GitHub authentication needed!** Perfect for development.

#### For GitHub Actions

When you push to GitHub:
1. Workflow downloads `confiance-parent` from GitHub Packages
2. Workflow downloads `common-lib` from GitHub Packages
3. Service builds using downloaded dependencies
4. Docker image builds and pushes to Docker Hub

### Package Configuration

All service POMs include repositories configuration:

```xml
<repositories>
    <repository>
        <id>github-parent</id>
        <url>https://maven.pkg.github.com/confiance-platform/confiance-parent</url>
    </repository>
    <repository>
        <id>github-common</id>
        <url>https://maven.pkg.github.com/confiance-platform/confiance-common-lib</url>
    </repository>
</repositories>
```

### Updating Remaining Workflows

Use `discovery-service/.github/workflows/ci-cd.yml` as template:

**Key Changes Needed:**
1. Add `permissions: { contents: read, packages: read }`
2. Configure Maven with GitHub Packages authentication
3. Update artifact actions to v4
4. Add GITHUB_TOKEN env vars to build/test steps

**Example Workflow Structure:**

```yaml
jobs:
  build-and-test:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: read

    steps:
      - name: Configure Maven for GitHub Packages
        run: |
          mkdir -p ~/.m2
          cat > ~/.m2/settings.xml << 'MAVEN_SETTINGS'
          <settings>
            <servers>
              <server>
                <id>github-parent</id>
                <username>${env.GITHUB_ACTOR}</username>
                <password>${env.GITHUB_TOKEN}</password>
              </server>
              <server>
                <id>github-common</id>
                <username>${env.GITHUB_ACTOR}</username>
                <password>${env.GITHUB_TOKEN}</password>
              </server>
            </servers>
          </settings>
          MAVEN_SETTINGS

      - name: Build with Maven
        run: mvn clean package -DskipTests
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
          GITHUB_ACTOR: ${{ github.actor }}
```

### Making Packages PUBLIC

**CRITICAL STEP:**

1. Go to: https://github.com/orgs/confiance-platform/packages
2. Click on `com.confiance.confiance-parent`
3. Click "Package settings"
4. Change visibility to "Public"
5. Repeat for `com.confiance.confiance-common-lib`

### Troubleshooting GitHub Actions

**Issue:** `Could not find artifact com.confiance:confiance-parent`

**Solution:**
- Verify package is published: https://github.com/orgs/confiance-platform/packages
- Ensure package visibility is PUBLIC
- Check workflow has `packages: read` permission

**Issue:** `401 Unauthorized` when downloading packages

**Solution:**
- Ensure packages are PUBLIC (no auth needed for public packages)
- Verify Maven settings.xml is configured correctly in workflow
- Check GITHUB_TOKEN is passed as environment variable

---

## Local Development

### Prerequisites

- Java 17 (JDK)
- Maven 3.6+
- IntelliJ IDEA (recommended) or any IDE
- Docker Desktop (for infrastructure services)

### IntelliJ IDEA Setup

#### Fix Java Version Mismatch

If you see: `javac 25.0.1 was used to compile java sources`

**Solution:**

1. **Set Project SDK to Java 17**
   - Press `Cmd + ;` (Mac) or `Ctrl + Alt + Shift + S` (Windows)
   - Project → SDK → Select "17"
   - Language level → "17"

2. **Set Java Compiler to 17**
   - Press `Cmd + ,` (Mac) or `Ctrl + Alt + S` (Windows)
   - Build, Execution, Deployment → Compiler → Java Compiler
   - Project bytecode version → "17"

3. **Set Maven JDK to 17**
   - Build, Execution, Deployment → Build Tools → Maven
   - JRE for importer → "Use Project JDK (17)"
   - JRE for runner → "Use Project JDK (17)"

4. **Reload and Rebuild**
   - Maven → Reload All Maven Projects
   - File → Invalidate Caches → Invalidate and Restart
   - Build → Rebuild Project

### Running Services Locally

#### Option 1: Full Local Build

```bash
# Build everything from root
cd /path/to/confiance-backend
mvn clean install

# All JARs available in target/ folders
# Installed to ~/.m2/repository
```

#### Option 2: Mixed (Infrastructure in Docker, Services in IDE)

```bash
# Start infrastructure only
docker-compose up -d mysql redis discovery-service

# Build common-lib first
cd common-lib
mvn clean install

# Run service from IntelliJ
# Open UserServiceApplication.java → Right-click → Run
```

#### Option 3: Run Single Service

```bash
# Start dependencies
docker-compose up -d mysql redis discovery-service auth-service

# Run specific service
cd user-service
mvn spring-boot:run
```

### Development Workflow

1. **Start Infrastructure**
   ```bash
   docker-compose up -d mysql redis discovery-service
   ```

2. **Build Common Library**
   ```bash
   cd common-lib && mvn clean install && cd ..
   ```

3. **Run Service in Debug Mode**
   - Open IntelliJ
   - Run/Debug `UserServiceApplication`
   - Set breakpoints

4. **Make Changes**
   - Edit code
   - Save (auto-reload with DevTools)
   - Test immediately

5. **Test Integration**
   ```bash
   curl http://localhost:8082/actuator/health
   ```

### Environment Profiles

Create `application-local.yml` for local development:

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/confiance_users
    username: root
    password: root

  redis:
    host: localhost
    port: 6379

  jpa:
    show-sql: true

logging:
  level:
    com.confiance: DEBUG

server:
  port: 8082
```

Run with profile:
```bash
mvn spring-boot:run -Dspring-boot.run.profiles=local
```

---

## Architecture

### System Overview

```
                    ┌──────────────────────┐
                    │   API Gateway :8080  │
                    │  (Routing, Security) │
                    └──────────┬───────────┘
                               │
        ┌──────────────────────┼──────────────────────┐
        │                      │                      │
┌───────▼──────┐     ┌────────▼────────┐    ┌───────▼──────┐
│ Auth Service │     │  User Service   │    │  Investment  │
│    :8081     │     │     :8082       │    │    :8084     │
└──────────────┘     └─────────────────┘    └──────────────┘
        │                      │                      │
        └──────────────────────┼──────────────────────┘
                               │
                ┌──────────────┼──────────────┐
                │              │              │
        ┌───────▼──────┐  ┌───▼────────┐  ┌──▼──────────┐
        │ Transaction  │  │ Portfolio  │  │Notification │
        │    :8085     │  │   :8086    │  │   :8083     │
        └──────────────┘  └────────────┘  └─────────────┘
                               │
                ┌──────────────┼──────────────┐
                │              │              │
        ┌───────▼──────┐  ┌───▼──────┐  ┌───▼─────────┐
        │   MySQL      │  │   Redis  │  │   Eureka    │
        │   :3306      │  │  :6379   │  │   :8761     │
        └──────────────┘  └──────────┘  └─────────────┘
```

### Security Architecture

- **Stateless Authentication**: JWT tokens (15 min access, 7 days refresh)
- **Session Management**: Redis-based session tracking
- **CSRF Protection**: Disabled for stateless API
- **Password Encryption**: BCrypt hashing
- **Permission-Based Access**: 14 fine-grained permissions

### Authentication Flow

```
1. Login → Validate credentials → Generate tokens → Store session
2. API Request → Validate token → Check permissions → Route to service
3. Token Refresh → Validate refresh token → Generate new access token
4. Logout → Invalidate session → Remove from Redis
```

---

## API Documentation

### Base URL

**Production/Gateway**: `http://localhost:8080/api/v1`

### Authentication Endpoints

#### Login

**POST** `/api/v1/auth/login`

**Request:**
```json
{
  "email": "admin@confiance.com",
  "password": "Admin@123"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "accessToken": "eyJhbGciOiJIUzM4NCJ9...",
    "refreshToken": "63c27051-a982-49de-9c25-f739e5f3c285",
    "tokenType": "Bearer",
    "expiresIn": 900,
    "user": {
      "id": 2,
      "email": "admin@confiance.com",
      "roles": ["ROLE_ADMIN"],
      "permissions": ["USER_READ", "USER_WRITE", ...]
    }
  }
}
```

#### Refresh Token

**POST** `/api/v1/auth/refresh`

**Request:**
```json
{
  "refreshToken": "63c27051-a982-49de-9c25-f739e5f3c285"
}
```

#### Logout

**POST** `/api/v1/auth/logout`

**Headers:**
```
Authorization: Bearer {accessToken}
X-Session-Id: {sessionId}
```

### User Management

#### Register User

**POST** `/api/v1/users/register`

**Password Requirements:**
- Minimum 8 characters
- At least one uppercase letter
- At least one lowercase letter
- At least one digit
- At least one special character (@#$%^&+=)

**Request:**
```json
{
  "email": "john.doe@example.com",
  "password": "SecurePass@123",
  "firstName": "John",
  "lastName": "Doe",
  "contactNumber": "+1234567890",
  "country": "United States",
  "state": "California",
  "city": "San Francisco",
  "address": "123 Main Street",
  "postalCode": "94102"
}
```

#### Get User

**GET** `/api/v1/users/{id}`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `USER_READ`

#### Update User

**PUT** `/api/v1/users/{id}`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `USER_WRITE` or own profile

#### Delete User

**DELETE** `/api/v1/users/{id}`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `USER_DELETE`

#### List Users (Paginated)

**GET** `/api/v1/users?page=0&size=20&sortBy=id&sortDirection=asc`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `USER_READ`

### Investment Endpoints

#### Get Investment Products

**GET** `/api/v1/investments?page=0&size=20`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `INVESTMENT_READ`

**Investment Types:**
- `MUTUAL_FUND`, `EQUITY`, `BOND`, `FIXED_DEPOSIT`, `RECURRING_DEPOSIT`, `GOLD`, `REAL_ESTATE`, `CRYPTO`, `OTHER`

#### Create Investment Product

**POST** `/api/v1/investments`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `INVESTMENT_WRITE`

**Request:**
```json
{
  "name": "Premium Bond Fund",
  "description": "Conservative bond fund",
  "type": "BOND",
  "expectedReturns": 8.25,
  "minInvestment": 25000.00,
  "maxInvestment": 5000000.00,
  "lockInPeriodMonths": 36,
  "status": "ACTIVE"
}
```

### Transaction Endpoints

#### Get User Transactions

**GET** `/api/v1/transactions/user/{userId}?page=0&size=20`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `TRANSACTION_READ`

**Transaction Types:**
- `DEPOSIT`, `WITHDRAWAL`, `INVESTMENT`, `RETURN`, `DIVIDEND`, `INTEREST`, `FEE`, `REFUND`

**Transaction Status:**
- `PENDING`, `PROCESSING`, `COMPLETED`, `FAILED`, `CANCELLED`, `REFUNDED`

#### Create Transaction

**POST** `/api/v1/transactions`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `TRANSACTION_WRITE`

**Request:**
```json
{
  "userId": 1,
  "type": "DEPOSIT",
  "amount": 75000.00,
  "status": "PENDING",
  "description": "Monthly deposit",
  "referenceId": "TXN-2025-005"
}
```

### Portfolio Endpoints

#### Get User Portfolio

**GET** `/api/v1/portfolio/user/{userId}`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `PORTFOLIO_READ`

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "userId": 1,
    "totalInvested": 125000.00,
    "currentValue": 142500.00,
    "totalReturns": 17500.00,
    "returnsPercentage": 14.00
  }
}
```

**Note:** Portfolio is auto-created if it doesn't exist.

### Permission Management (Admin Only)

#### Get Available Permissions

**GET** `/api/v1/admin/permissions/available`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `PERMISSION_VIEW`

#### Grant Permissions

**POST** `/api/v1/admin/permissions/grant`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `PERMISSION_GRANT` (SUPER_ADMIN only)

**Request:**
```json
{
  "userId": 123,
  "permissions": ["USER_WRITE", "INVESTMENT_WRITE"]
}
```

#### Revoke Permissions

**POST** `/api/v1/admin/permissions/revoke`

**Headers:** `Authorization: Bearer {token}`
**Permissions:** `PERMISSION_REVOKE` (SUPER_ADMIN only)

### HTTP Status Codes

| Code | Description | Usage |
|------|-------------|-------|
| 200 | OK | Successful GET, PUT, DELETE |
| 201 | Created | Successful POST |
| 400 | Bad Request | Validation errors |
| 401 | Unauthorized | Missing/invalid token |
| 403 | Forbidden | Insufficient permissions |
| 404 | Not Found | Resource not found |
| 409 | Conflict | Duplicate resource |
| 500 | Internal Server Error | Unexpected errors |

### Response Formats

**Success:**
```json
{
  "success": true,
  "message": "Operation successful",
  "data": { /* response data */ },
  "timestamp": "2026-01-03T10:30:00"
}
```

**Error:**
```json
{
  "success": false,
  "message": "Error description",
  "error": {
    "code": "ERROR_CODE",
    "details": "Detailed information"
  },
  "timestamp": "2026-01-03T10:30:00"
}
```

**Paginated:**
```json
{
  "success": true,
  "data": {
    "content": [ /* items */ ],
    "page": {
      "number": 0,
      "size": 20,
      "totalElements": 100,
      "totalPages": 5
    },
    "first": true,
    "last": false
  }
}
```

### Swagger/OpenAPI Documentation

Access interactive API documentation:

- Auth Service: http://localhost:8081/swagger-ui.html
- User Service: http://localhost:8082/swagger-ui.html
- Investment Service: http://localhost:8084/swagger-ui.html
- Transaction Service: http://localhost:8085/swagger-ui.html
- Portfolio Service: http://localhost:8086/swagger-ui.html

---

## RBAC System

### Permissions (14 Total)

**User Permissions:**
- `USER_READ` - Read user information
- `USER_WRITE` - Create and update users
- `USER_DELETE` - Delete users

**Investment Permissions:**
- `INVESTMENT_READ` - Read investment products
- `INVESTMENT_WRITE` - Create and update investments
- `INVESTMENT_DELETE` - Delete investments

**Transaction Permissions:**
- `TRANSACTION_READ` - Read transactions
- `TRANSACTION_WRITE` - Create and update transactions

**Portfolio Permissions:**
- `PORTFOLIO_READ` - Read portfolio data
- `PORTFOLIO_WRITE` - Update portfolio data

**Admin Permissions:**
- `ADMIN_PANEL_ACCESS` - Access admin panel
- `PERMISSION_GRANT` - Grant permissions (SUPER_ADMIN only)
- `PERMISSION_REVOKE` - Revoke permissions (SUPER_ADMIN only)
- `PERMISSION_VIEW` - View user permissions

### Roles

**ROLE_USER** (4 permissions)
- USER_READ, INVESTMENT_READ, TRANSACTION_READ, PORTFOLIO_READ

**ROLE_ADMIN** (12 permissions)
- All USER permissions + All INVESTMENT permissions + All TRANSACTION permissions + All PORTFOLIO permissions + ADMIN_PANEL_ACCESS + PERMISSION_VIEW

**ROLE_SUPER_ADMIN** (14 permissions)
- All permissions including PERMISSION_GRANT and PERMISSION_REVOKE

### Security Rules

- SUPER_ADMIN cannot revoke own permissions
- Only SUPER_ADMIN can grant/revoke permissions
- Permissions automatically assigned based on roles
- JWT includes permissions for stateless verification

---

## Deployment

### Docker Deployment

```bash
# Build images
docker-compose build

# Start services
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f [service-name]

# Stop services
docker-compose down

# Stop and remove volumes
docker-compose down -v
```

### Scaling Services

```bash
# Scale specific service
docker-compose up -d --scale user-service=3
```

### AWS ECS Deployment

1. Push images to ECR
2. Create RDS MySQL instance
3. Create ElastiCache Redis cluster
4. Deploy services to ECS
5. Set up Application Load Balancer

### Monitoring

Add Prometheus + Grafana to `docker-compose.yml`:

```yaml
prometheus:
  image: prom/prometheus
  ports:
    - "9090:9090"

grafana:
  image: grafana/grafana
  ports:
    - "3000:3000"
```

### Backup

```bash
# Backup MySQL
docker exec confiance-mysql mysqldump -u root -proot --all-databases > backup.sql

# Backup Redis
docker exec confiance-redis redis-cli SAVE
docker cp confiance-redis:/data/dump.rdb backup.rdb
```

---

## Troubleshooting

### Common Issues

**1. CSRF Token Error**
- **Solution**: CSRF is disabled in API Gateway. Restart API Gateway if issue persists.

**2. Forbidden (403) After Login**
- **Solution**: Verify JWT token in Authorization header, check user permissions, ensure token hasn't expired.

**3. Services Not Registering with Eureka**
- **Solution**: Wait 30-60 seconds, verify Eureka is running (port 8761), check service logs.

**4. Database Connection Failed**
- **Solution**: Verify MySQL container is running, check credentials in application.yml, ensure database exists.

**5. Build Failures**
- **Solution**: Clear Maven cache (`rm -rf ~/.m2/repository/com/confiance`), rebuild from root (`mvn clean install`).

**6. Port Already in Use**
```bash
# Find and kill process
lsof -i :8082
kill -9 <PID>

# Or stop Docker container
docker-compose stop user-service
```

### Service Startup Order

1. MySQL, Redis (infrastructure)
2. Discovery Service (Eureka)
3. Config Service
4. All other microservices
5. API Gateway (last)

### Logs

```bash
# View specific service logs
docker-compose logs -f [service-name]

# View all logs
docker-compose logs -f

# View last 100 lines
docker-compose logs --tail=100 [service-name]
```

### Health Checks

```bash
# Check service health
curl http://localhost:8080/actuator/health  # API Gateway
curl http://localhost:8081/actuator/health  # Auth Service
curl http://localhost:8082/actuator/health  # User Service
```

### Complete Reset

```bash
# Stop everything
docker-compose down -v

# Remove all images
docker-compose down --rmi all

# Clean build
docker-compose build --no-cache

# Start fresh
docker-compose up -d
```

---

## Changelog

### Version 1.0.0 (2026-01-03)

**GitHub Actions Setup:**
- ✅ Root POM renamed to `confiance-parent`
- ✅ All service POMs configured for GitHub Packages
- ✅ `common-lib` configured for GitHub Packages publishing
- ✅ Discovery-service workflow updated as template
- ✅ Local builds working without GitHub authentication
- ⏳ Remaining workflows need updates

**Fixed Issues:**

1. **CSRF Token Issue**
   - Created SecurityConfig in API Gateway to disable CSRF

2. **RestTemplate Deserialization Bug**
   - Used ParameterizedTypeReference with RestTemplate.exchange()

3. **Default Admin Users**
   - Auto-create admin users on startup
   - Super Admin: superadmin@confiance.com
   - Admin: admin@confiance.com

4. **RBAC Implementation**
   - Complete RBAC with 14 fine-grained permissions
   - Permission management endpoints

5. **Swagger Documentation**
   - API documentation with Swagger UI

6. **Circular Dependency Fix**
   - Moved shared DTOs to common-lib

7. **JAR Build Fix**
   - Added repackage goal to Spring Boot Maven plugin

**New Features:**

1. Complete API Documentation
2. Permission Management (Full RBAC)
3. Auto User Creation (Default admins)
4. Swagger UI (Interactive API docs)
5. Security Enhancements (JWT with permissions)

**Database Changes:**

1. New table: `user_permissions`
2. Updated `users` table
3. Auto-initialization of default users

---

## Support

For issues, questions, or contributions:

1. Check this README
2. Review Swagger API docs
3. Check service logs
4. Verify all prerequisites are met
5. Try rebuilding: `mvn clean install`

---

**Built with ❤️ using Spring Boot and Spring Cloud**

**End of Documentation**
