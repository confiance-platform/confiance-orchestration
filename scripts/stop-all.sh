#!/bin/bash

# Confiance Backend - Stop All Services

echo "========================================="
echo " Confiance Financial Platform"
echo " Stopping All Services"
echo "========================================="
echo ""

docker-compose down

echo ""
echo "All services stopped successfully."
echo ""
echo "To remove volumes (WARNING: This will delete all data):"
echo "docker-compose down -v"
echo ""