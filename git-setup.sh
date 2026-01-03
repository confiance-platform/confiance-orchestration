#!/bin/bash

# Confiance Platform - Git Repository Setup Script (macOS Compatible)
# This script helps initialize all microservice repositories

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Confiance Platform - Git Repository Setup ===${NC}\n"

# Configuration
ORG_NAME="confiance-platform"  # Change this to your GitHub username or organization
BASE_DIR="$(pwd)"

echo -e "${YELLOW}Current directory: ${BASE_DIR}${NC}"
echo -e "${YELLOW}GitHub username/org: ${ORG_NAME}${NC}\n"

read -p "Is this correct? (y/n): " confirm
if [ "$confirm" != "y" ]; then
    echo -e "${RED}Please edit the script and change ORG_NAME at line 14${NC}"
    exit 1
fi

# Function to create .gitignore
create_gitignore() {
    local service_dir=$1
    cat > "$service_dir/.gitignore" <<'EOF'
# Maven
target/
!.mvn/wrapper/maven-wrapper.jar
*.jar
*.war
*.ear
*.zip
*.tar.gz
*.rar

# Eclipse
.settings/
.project
.classpath

# IntelliJ IDEA
.idea/
*.iml
*.iws
*.ipr

# VS Code
.vscode/

# Mac
.DS_Store

# Logs
logs/
*.log

# Environment
.env
.env.local

# Spring Boot
application-local.yml
application-local.properties

# Database
*.db
*.sql

# Docker
docker-compose.override.yml
EOF
}

# Function to create README template
create_readme() {
    local service_name=$1
    local service_dir=$2
    local port=$3

    cat > "$service_dir/README.md" <<EOF
# Confiance ${service_name}

## Overview
Part of the Confiance Financial Platform microservices architecture.

## Port
- **Default Port**: ${port}

## Technology Stack
- Java 17
- Spring Boot 3.2.0
- Maven

## Building

\`\`\`bash
mvn clean package
\`\`\`

## Running Locally

\`\`\`bash
mvn spring-boot:run
\`\`\`

## Docker

\`\`\`bash
docker build -t confiance/${service_name}:latest .
docker run -p ${port}:${port} confiance/${service_name}:latest
\`\`\`

## Environment Variables

See \`application.yml\` for required configuration.

## Documentation

- [Main Documentation](https://github.com/${ORG_NAME}/confiance-platform)
- [API Documentation](../docs/API.md)

## License
Proprietary - Confiance Financial Platform
EOF
}

# Function to get port for service
get_port() {
    local service_name=$1
    case "$service_name" in
        "common-lib") echo "N/A" ;;
        "discovery-service") echo "8761" ;;
        "config-service") echo "8888" ;;
        "api-gateway") echo "8080" ;;
        "auth-service") echo "8081" ;;
        "user-service") echo "8082" ;;
        "notification-service") echo "8083" ;;
        "investment-service") echo "8084" ;;
        "transaction-service") echo "8085" ;;
        "portfolio-service") echo "8086" ;;
        *) echo "8080" ;;
    esac
}

# Function to initialize Git repository
init_git_repo() {
    local service_name=$1
    local service_dir=$2
    local port=$3

    echo -e "${YELLOW}Initializing ${service_name}...${NC}"

    if [ ! -d "$service_dir" ]; then
        echo -e "${RED}Directory $service_dir not found. Skipping...${NC}"
        return
    fi

    cd "$service_dir"

    # Initialize git if not already initialized
    if [ ! -d ".git" ]; then
        git init
        echo -e "${GREEN}✓ Git initialized${NC}"
    else
        echo -e "${YELLOW}✓ Git already initialized${NC}"
    fi

    # Create .gitignore
    create_gitignore "$service_dir"
    echo -e "${GREEN}✓ .gitignore created${NC}"

    # Create README
    create_readme "$service_name" "$service_dir" "$port"
    echo -e "${GREEN}✓ README.md created${NC}"

    # Initial commit
    git add .
    if git commit -m "Initial commit: ${service_name}" 2>/dev/null; then
        echo -e "${GREEN}✓ Initial commit created${NC}"
    else
        echo -e "${YELLOW}✓ Commit skipped (no changes or already committed)${NC}"
    fi

    echo -e "${GREEN}✓ ${service_name} initialized successfully${NC}\n"

    cd "$BASE_DIR"
}

# Main execution
echo -e "${YELLOW}Starting repository initialization...${NC}\n"

# Services list
services=(
    "common-lib"
    "discovery-service"
    "config-service"
    "api-gateway"
    "auth-service"
    "user-service"
    "investment-service"
    "transaction-service"
    "portfolio-service"
    "notification-service"
)

# Initialize each service
for service in "${services[@]}"; do
    service_dir="$BASE_DIR/$service"
    port=$(get_port "$service")
    init_git_repo "$service" "$service_dir" "$port"
done

echo -e "${GREEN}=== Setup Complete! ===${NC}\n"
echo -e "${YELLOW}Next Steps:${NC}"
echo "1. Create repositories on GitHub (if not already created):"
for service in "${services[@]}"; do
    echo "   ${GREEN}✓${NC} https://github.com/${ORG_NAME}/confiance-${service}"
done
echo ""
echo "2. Add remote and push to each repository:"
echo "   ${YELLOW}cd <service-directory>${NC}"
echo "   ${YELLOW}git remote add origin https://github.com/${ORG_NAME}/confiance-<service>.git${NC}"
echo "   ${YELLOW}git branch -M main${NC}"
echo "   ${YELLOW}git push -u origin main${NC}"
echo ""
echo "3. Or use the automated push script I'll create next!"
echo ""
echo -e "${GREEN}Setup completed successfully!${NC}"