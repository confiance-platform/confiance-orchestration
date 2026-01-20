#!/bin/bash

# Confiance Backend - Start All Services (Local Build)

echo "========================================="
echo " Confiance Financial Platform"
echo " Starting All Services (Local Build)"
echo "========================================="
echo ""

# Get the script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker first."
    exit 1
fi

echo "Choose startup mode:"
echo "1) Local Build (builds from source - slower but uses latest code)"
echo "2) Docker Hub Images (uses pre-built images - faster)"
echo ""
read -p "Enter choice [1/2] (default: 1): " choice

case $choice in
    2)
        echo ""
        echo "Starting with Docker Hub images..."
        docker-compose -f flux/docker-compose-local.yml down 2>/dev/null
        # Create a temp compose file for Docker Hub images
        docker-compose -f docker-compose.yml up -d
        COMPOSE_FILE="docker-compose.yml"
        ;;
    *)
        echo ""
        echo "Building and starting all services from source..."
        echo "This may take several minutes on first run..."
        echo ""
        docker-compose -f flux/docker-compose-local.yml up -d --build
        COMPOSE_FILE="flux/docker-compose-local.yml"
        ;;
esac

echo ""
echo "Waiting for services to be healthy..."
sleep 30

echo ""
echo "========================================="
echo " Service Status"
echo "========================================="
docker-compose -f "$COMPOSE_FILE" ps

echo ""
echo "========================================="
echo " Access Points"
echo "========================================="
echo "Eureka Dashboard:     http://localhost:8761"
echo "API Gateway:          http://localhost:8080"
echo "Config Service:       http://localhost:8888"
echo "Auth Service:         http://localhost:8081"
echo "User Service:         http://localhost:8082"
echo "Notification Service: http://localhost:8083"
echo "Investment Service:   http://localhost:8084"
echo "Transaction Service:  http://localhost:8085"
echo "Portfolio Service:    http://localhost:8086"
echo ""
echo "Swagger UI (via Gateway): http://localhost:8080/swagger-ui.html"
echo ""
echo "========================================="
echo " View Logs"
echo "========================================="
echo "All services:         docker-compose -f $COMPOSE_FILE logs -f"
echo "Specific service:     docker-compose -f $COMPOSE_FILE logs -f <service-name>"
echo ""
echo "========================================="
echo " Stop Services"
echo "========================================="
echo "docker-compose -f $COMPOSE_FILE down"
echo ""
