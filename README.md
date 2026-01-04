# Confiance Financial Platform

**Version:** 1.0.0
**Last Updated:** January 3, 2026
**Status:** All Systems Operational ✅

---

## Quick Links

- **[📖 Complete Guide](COMPLETE_GUIDE.md)** - Comprehensive documentation with all fixes and timeline
- **[🔧 Scripts Documentation](scripts/README.md)** - All automation scripts with usage examples
- **[🚀 Quick Start](#quick-start)** - Get started in 5 minutes

---

## Overview

A comprehensive microservices-based financial investment platform built with Spring Boot and Spring Cloud.

### Key Features

- **Microservices Architecture** - 9 independently deployable services
- **JWT Authentication** - Stateless token-based security
- **Role-Based Access Control** - 14 fine-grained permissions
- **Investment Management** - Multiple investment product types
- **Transaction Processing** - Complete financial transaction lifecycle
- **Portfolio Analytics** - Real-time portfolio tracking
- **CI/CD Pipeline** - Fully automated GitHub Actions workflows

### Technology Stack

- **Framework**: Spring Boot 3.2.1, Spring Cloud 2023.0.0
- **Security**: Spring Security, JWT
- **Database**: MySQL 8.0
- **Cache**: Redis
- **Build**: Maven 3.11.0
- **Java**: 17
- **Container**: Docker
- **CI/CD**: GitHub Actions

---

## Quick Start

### Prerequisites

- Docker 20.10+
- Docker Compose 2.0+
- 8GB RAM minimum
- 20GB free disk space

### Start All Services

```bash
# 1. Clone repository
git clone https://github.com/confiance-platform/confiance-backend.git
cd confiance-backend

# 2. Start services
cd scripts
./start-all.sh

# 3. Wait 2-3 minutes for services to start

# 4. Access services
open http://localhost:8761  # Eureka Dashboard
open http://localhost:8080  # API Gateway
```

### Stop All Services

```bash
cd scripts
./stop-all.sh
```

---

## Services

| Service | Port | Purpose |
|---------|------|---------|
| Discovery Service | 8761 | Eureka service registry |
| Config Service | 8888 | Centralized configuration |
| API Gateway | 8080 | Routing, load balancing |
| Auth Service | 8081 | Authentication, JWT |
| User Service | 8082 | User management, RBAC |
| Notification Service | 8083 | Email notifications |
| Investment Service | 8084 | Investment products |
| Transaction Service | 8085 | Financial transactions |
| Portfolio Service | 8086 | Portfolio management |

---

## Documentation

### Main Documentation
- **[COMPLETE_GUIDE.md](COMPLETE_GUIDE.md)** - Full documentation including:
  - Complete timeline of all fixes (Jan 3, 2026)
  - Architecture details
  - GitHub Actions CI/CD setup
  - Multi-repository structure
  - Build & deployment order
  - API documentation
  - RBAC system
  - Troubleshooting guide

### Scripts Documentation
- **[scripts/README.md](scripts/README.md)** - Detailed script documentation:
  - GitHub deployment scripts
  - Local development scripts
  - Build & maintenance scripts
  - Usage examples
  - Expected outputs

---

## Project Structure

```
confiance-backend/               ← Main repository
├── COMPLETE_GUIDE.md           ← 📖 Complete documentation
├── README.md                    ← This file
├── docker-compose.yml          ← Docker Compose configuration
├── pom.xml                      ← Parent POM
│
├── scripts/                     ← 🔧 All automation scripts
│   ├── README.md               ← Scripts documentation
│   ├── start-all.sh            ← Start services
│   ├── stop-all.sh             ← Stop services
│   ├── clean-build.sh          ← Clean build
│   ├── push-all-repos.sh       ← Push to GitHub
│   └── ... (more scripts)
│
├── confiance-parent/           ← Parent POM (submodule)
├── common-lib/                 ← Common library (submodule)
├── discovery-service/          ← Eureka server (submodule)
├── config-service/             ← Config server (submodule)
├── api-gateway/                ← API Gateway (submodule)
├── auth-service/               ← Auth service (submodule)
├── user-service/               ← User service (submodule)
├── notification-service/       ← Notification service (submodule)
├── investment-service/         ← Investment service (submodule)
├── transaction-service/        ← Transaction service (submodule)
└── portfolio-service/          ← Portfolio service (submodule)
```

---

## Recent Updates (January 3, 2026)

All GitHub Actions CI/CD issues have been resolved:

✅ Parent POM published to GitHub Packages
✅ Common-lib published to GitHub Packages
✅ All workflows updated from artifact v3 to v4
✅ Dockerfiles created for all 9 services
✅ Security scans fixed (CodeQL v3 + permissions)
✅ Multi-repo structure documented and automated
✅ Complete CI/CD pipeline operational

**See [COMPLETE_GUIDE.md](COMPLETE_GUIDE.md) for detailed timeline and fixes.**

---

## Development Workflow

### Daily Development

```bash
# Start services
cd scripts && ./start-all.sh

# Make code changes...

# Rebuild specific service (if needed)
cd scripts && ./build-common-lib.sh
cd ../user-service && mvn clean package

# View logs
docker-compose logs -f confiance-user-service

# Stop services
cd scripts && ./stop-all.sh
```

### Deploying to GitHub

```bash
# Build everything
cd scripts && ./clean-build.sh

# Push all changes
cd scripts && ./push-all-repos.sh

# GitHub Actions will automatically:
# - Build JARs
# - Build Docker images
# - Run security scans
# - Push to Docker Hub
```

---

## API Examples

### Authentication

```bash
# Register user
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john.doe",
    "email": "john@example.com",
    "password": "SecurePass123!",
    "firstName": "John",
    "lastName": "Doe"
  }'

# Login
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john.doe",
    "password": "SecurePass123!"
  }'
```

### Investments

```bash
# Get all investments
curl http://localhost:8080/api/investments \
  -H "Authorization: Bearer <token>"

# Create investment
curl -X POST http://localhost:8080/api/investments \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "High Yield Bond",
    "type": "BOND",
    "riskLevel": "MEDIUM",
    "minInvestment": 5000.00,
    "expectedReturn": 7.5
  }'
```

**See [COMPLETE_GUIDE.md](COMPLETE_GUIDE.md) for full API documentation.**

---

## Troubleshooting

### Services won't start
```bash
# Check Docker is running
docker ps

# View logs
docker-compose logs -f

# Clean restart
cd scripts
./stop-all.sh
./clean-build.sh
./start-all.sh
```

### Build failures
```bash
# Clean rebuild
cd scripts && ./clean-build.sh

# Rebuild common-lib
cd scripts && ./build-common-lib.sh
```

### GitHub Actions failures
- Check [COMPLETE_GUIDE.md](COMPLETE_GUIDE.md) - Troubleshooting section
- All known issues have been resolved as of Jan 3, 2026

---

## Support & Resources

- **Documentation**: [COMPLETE_GUIDE.md](COMPLETE_GUIDE.md)
- **Scripts**: [scripts/README.md](scripts/README.md)
- **GitHub**: https://github.com/confiance-platform
- **Issues**: https://github.com/confiance-platform/confiance-backend/issues

---

## License

Copyright © 2026 Confiance Platform. All rights reserved.

---

**For complete documentation with timeline of all fixes, see [COMPLETE_GUIDE.md](COMPLETE_GUIDE.md)**
