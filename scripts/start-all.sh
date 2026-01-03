#!/bin/bash

# Confiance Backend - Start All Services

echo "========================================="
echo " Confiance Financial Platform"
echo " Starting All Services"
echo "========================================="
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker first."
    exit 1
fi

# Check if .env file exists
if [ ! -f .env ]; then
    echo "Warning: .env file not found. Copying from .env.example..."
    cp .env.example .env
    echo "Please edit .env file with your credentials and run this script again."
    exit 1
fi

echo "Building and starting all services..."
echo ""

# Build and start services
docker-compose up -d --build

echo ""
echo "Waiting for services to be healthy..."
sleep 30

echo ""
echo "========================================="
echo " Service Status"
echo "========================================="
docker-compose ps

echo ""
echo "========================================="
echo " Access Points"
echo "========================================="
echo "Eureka Dashboard:     http://localhost:8761"
echo "API Gateway:          http://localhost:8080"
echo "User Service Swagger: http://localhost:8082/swagger-ui.html"
echo "Auth Service Swagger: http://localhost:8081/swagger-ui.html"
echo ""
echo "========================================="
echo " View Logs"
echo "========================================="
echo "All services:         docker-compose logs -f"
echo "Specific service:     docker-compose logs -f <service-name>"
echo ""
echo "========================================="
echo " Stop Services"
echo "========================================="
echo "docker-compose down"
echo ""