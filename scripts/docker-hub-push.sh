#!/bin/bash

# Docker Hub Push Script for Confiance Platform
set -e

# Configuration - CHANGE THESE VALUES
DOCKERHUB_USERNAME="your-dockerhub-username"  # ⚠️ CHANGE THIS
VERSION="${1:-latest}"  # Default to 'latest' or use first argument

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Banner
echo -e "${BLUE}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║   Confiance Platform - Docker Hub Deployment Script      ║"
echo "║   Building and pushing all microservices...              ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Verify Docker Hub username
if [ "$DOCKERHUB_USERNAME" == "your-dockerhub-username" ]; then
    echo -e "${RED}❌ ERROR: Please set your Docker Hub username in the script!${NC}"
    echo -e "${YELLOW}Edit this file and change DOCKERHUB_USERNAME on line 6${NC}"
    exit 1
fi

echo -e "${YELLOW}📦 Docker Hub Username: ${DOCKERHUB_USERNAME}${NC}"
echo -e "${YELLOW}🏷️  Version Tag: ${VERSION}${NC}"
echo ""

# Confirm before proceeding
read -p "Continue with build and push? (y/n): " confirm
if [ "$confirm" != "y" ]; then
    echo -e "${RED}❌ Deployment cancelled${NC}"
    exit 0
fi

# Services to build and push
services=(
    "discovery-service:8761"
    "config-service:8888"
    "api-gateway:8080"
    "auth-service:8081"
    "user-service:8082"
    "notification-service:8083"
    "investment-service:8084"
    "transaction-service:8085"
    "portfolio-service:8086"
)

# Track success/failure
success_count=0
fail_count=0

# Build and push each service
for service_port in "${services[@]}"; do
    service=$(echo $service_port | cut -d: -f1)
    port=$(echo $service_port | cut -d: -f2)

    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "${YELLOW}📦 Processing: ${service}${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"

    # Build image
    echo -e "${YELLOW}🔨 Building ${service}...${NC}"
    if docker-compose build $service; then
        echo -e "${GREEN}✓ Build successful${NC}"
    else
        echo -e "${RED}❌ Build failed for ${service}${NC}"
        fail_count=$((fail_count + 1))
        continue
    fi

    # Tag with latest
    echo -e "${YELLOW}🏷️  Tagging ${service}:latest...${NC}"
    docker tag confiance-${service}:latest ${DOCKERHUB_USERNAME}/confiance-${service}:latest

    # Tag with version
    if [ "$VERSION" != "latest" ]; then
        echo -e "${YELLOW}🏷️  Tagging ${service}:${VERSION}...${NC}"
        docker tag confiance-${service}:latest ${DOCKERHUB_USERNAME}/confiance-${service}:${VERSION}
    fi

    # Tag with date
    DATE_TAG=$(date +%Y%m%d)
    echo -e "${YELLOW}🏷️  Tagging ${service}:${DATE_TAG}...${NC}"
    docker tag confiance-${service}:latest ${DOCKERHUB_USERNAME}/confiance-${service}:${DATE_TAG}

    # Push all tags
    echo -e "${YELLOW}⬆️  Pushing to Docker Hub...${NC}"

    if docker push ${DOCKERHUB_USERNAME}/confiance-${service}:latest; then
        echo -e "${GREEN}✓ Pushed: ${service}:latest${NC}"
    else
        echo -e "${RED}❌ Failed to push ${service}:latest${NC}"
        fail_count=$((fail_count + 1))
        continue
    fi

    if [ "$VERSION" != "latest" ]; then
        docker push ${DOCKERHUB_USERNAME}/confiance-${service}:${VERSION}
        echo -e "${GREEN}✓ Pushed: ${service}:${VERSION}${NC}"
    fi

    docker push ${DOCKERHUB_USERNAME}/confiance-${service}:${DATE_TAG}
    echo -e "${GREEN}✓ Pushed: ${service}:${DATE_TAG}${NC}"

    success_count=$((success_count + 1))
    echo -e "${GREEN}✓ ${service} completed successfully${NC}"
done

# Summary
echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}📊 DEPLOYMENT SUMMARY${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Successful: ${success_count}${NC}"
if [ $fail_count -gt 0 ]; then
    echo -e "${RED}❌ Failed: ${fail_count}${NC}"
fi
echo ""

if [ $fail_count -eq 0 ]; then
    echo -e "${GREEN}🎉 All services deployed successfully!${NC}"
    echo -e "${YELLOW}🔗 View on Docker Hub: https://hub.docker.com/u/${DOCKERHUB_USERNAME}${NC}"
else
    echo -e "${RED}⚠️  Some deployments failed. Check the logs above.${NC}"
    exit 1
fi