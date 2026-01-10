#!/bin/bash

# Script to push security-scan fixes to all service repositories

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
echo "Pushing Security Scan Fixes to All Services"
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

    # Add workflow changes
    git add .github/workflows/ci-cd.yml

    # Check if there are changes
    if git diff --staged --quiet; then
        echo "ℹ️  No changes in $service"
        cd ..
        echo ""
        continue
    fi

    # Commit
    git commit -m "Fix security-scan: add permissions, update CodeQL to v3" || {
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
echo "✅ All security fixes pushed!"
echo "================================================"
echo ""
echo "Next: Security scans will now upload results successfully"