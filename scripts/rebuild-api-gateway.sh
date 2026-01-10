#!/bin/bash

# Rebuild and Deploy API Gateway with CORS Fix
# This script rebuilds the API Gateway with the new CORS configuration
# and pushes it to Docker Hub for Flux deployment

set -e  # Exit on error

echo "=================================================="
echo "  Confiance API Gateway - CORS Fix Deployment"
echo "=================================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Configuration
SERVICE_NAME="api-gateway"
DOCKER_IMAGE="rahulb15/confiance-api-gateway:latest"
SERVICE_DIR="../${SERVICE_NAME}"

echo -e "${BLUE}Step 1: Navigating to ${SERVICE_NAME}${NC}"
cd "${SERVICE_DIR}" || {
    echo -e "${RED}ERROR: Could not find ${SERVICE_DIR}${NC}"
    exit 1
}
echo -e "${GREEN}✓ Found ${SERVICE_NAME} directory${NC}"
echo ""

echo -e "${BLUE}Step 2: Building ${SERVICE_NAME} with Maven${NC}"
echo "This may take a few minutes..."
mvn clean package -DskipTests || {
    echo -e "${RED}ERROR: Maven build failed${NC}"
    exit 1
}
echo -e "${GREEN}✓ Maven build successful${NC}"
echo ""

echo -e "${BLUE}Step 3: Building Docker image${NC}"
docker build -t "${DOCKER_IMAGE}" . || {
    echo -e "${RED}ERROR: Docker build failed${NC}"
    exit 1
}
echo -e "${GREEN}✓ Docker image built: ${DOCKER_IMAGE}${NC}"
echo ""

echo -e "${BLUE}Step 4: Pushing to Docker Hub${NC}"
echo "Make sure you're logged in to Docker Hub (docker login)"
echo ""
docker push "${DOCKER_IMAGE}" || {
    echo -e "${RED}ERROR: Docker push failed${NC}"
    echo -e "${YELLOW}Did you run 'docker login'?${NC}"
    exit 1
}
echo -e "${GREEN}✓ Image pushed to Docker Hub${NC}"
echo ""

echo "=================================================="
echo -e "${GREEN}✓ API Gateway rebuilt and deployed successfully!${NC}"
echo "=================================================="
echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo "1. Go to Flux Dashboard: https://cloud.runonflux.com"
echo "2. Find your 'confiance-application' app"
echo "3. Restart the 'confiancegateway' component"
echo "4. Wait for the service to pull the new image"
echo "5. Test from your frontend to verify CORS is fixed"
echo ""
echo -e "${BLUE}Testing:${NC}"
echo "curl https://confiance-application_8080.app.runonflux.io/actuator/health"
echo ""
echo -e "${GREEN}Done!${NC}"