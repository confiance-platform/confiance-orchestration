#!/bin/bash

# Confiance Backend - Clean Build

echo "========================================="
echo " Confiance Financial Platform"
echo " Clean Build All Services"
echo "========================================="
echo ""

echo "Cleaning Maven projects..."
mvn clean

echo ""
echo "Building all services..."
mvn install

echo ""
echo "Build completed successfully!"
echo ""
echo "To build Docker images:"
echo "./scripts/start-all.sh"
echo ""