#!/bin/bash

# Confiance Backend - Stop All Services

echo "========================================="
echo " Confiance Financial Platform"
echo " Stopping All Services"
echo "========================================="
echo ""

# Get the script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

# Stop both possible docker-compose configurations
echo "Stopping local build services..."
docker-compose -f flux/docker-compose-local.yml down 2>/dev/null

echo "Stopping docker hub services..."
docker-compose -f docker-compose.yml down 2>/dev/null

echo ""
echo "All services stopped successfully."
echo ""
echo "To remove volumes (WARNING: This will delete all data):"
echo "docker-compose -f flux/docker-compose-local.yml down -v"
echo "docker-compose -f docker-compose.yml down -v"
echo ""
