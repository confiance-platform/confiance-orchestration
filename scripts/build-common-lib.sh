#!/bin/bash

# Build Common Library Script
# Useful when working on multiple services locally

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}"
echo "╔═══════════════════════════════════════════════╗"
echo "║   Building Common Library                    ║"
echo "╚═══════════════════════════════════════════════╝"
echo -e "${NC}"

# Get project root
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
echo -e "${YELLOW}Project root: ${PROJECT_ROOT}${NC}\n"

# Build common-lib
echo -e "${YELLOW}🔨 Building common-lib...${NC}"
cd "${PROJECT_ROOT}/common-lib"

if mvn clean install -DskipTests; then
    echo -e "${GREEN}✅ Common library built successfully!${NC}\n"

    echo -e "${BLUE}📦 Generated artifacts:${NC}"
    ls -lh target/*.jar 2>/dev/null | grep -v "original" || echo "No JAR files found"

    echo ""
    echo -e "${GREEN}✨ Common library is ready for use!${NC}"
    echo -e "${YELLOW}You can now run any service that depends on it.${NC}"
else
    echo -e "${RED}❌ Build failed!${NC}"
    exit 1
fi

echo ""
echo -e "${BLUE}Next steps:${NC}"
echo "1. Run your service from IntelliJ"
echo "2. Or use: cd SERVICE_NAME && mvn spring-boot:run"
echo ""