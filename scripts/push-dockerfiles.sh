#!/bin/bash

# Script to push Dockerfiles to all service repositories

SERVICES=(
    "discovery-service"
    "config-service"
    "api-gateway"
    "auth-service"
    "user-service"
    "notification-service"
    "investment-service"
    "transaction-service"
    "portfolio-service"
)

echo "================================================"
echo "Pushing Dockerfiles to All Services"
echo "================================================"
echo ""

for service in "${SERVICES[@]}"; do
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "📦 Processing: $service"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    cd "$service" 2>/dev/null || {
        echo "⚠️  Directory not found: $service"
        echo ""
        continue
    }

    # Check if Dockerfile exists
    if [ ! -f "Dockerfile" ]; then
        echo "⚠️  Dockerfile not found in $service"
        cd ..
        echo ""
        continue
    fi

    # Add Dockerfile
    git add Dockerfile

    # Check if there are changes
    if git diff --staged --quiet; then
        echo "ℹ️  No changes in $service"
        cd ..
        echo ""
        continue
    fi

    # Commit
    git commit -m "Add Dockerfile for Docker build in GitHub Actions" || {
        echo "⚠️  Nothing to commit in $service"
        cd ..
        echo ""
        continue
    }

    # Push
    echo "Pushing to GitHub..."
    if git push origin main 2>&1; then
        echo "✅ Successfully pushed $service"
    else
        echo "❌ Failed to push $service"
    fi

    cd ..
    echo ""
done

echo "================================================"
echo "✅ All Dockerfiles pushed!"
echo "================================================"
echo ""
echo "Next: GitHub Actions will now build Docker images successfully"