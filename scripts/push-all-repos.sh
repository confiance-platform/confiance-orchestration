#!/bin/bash

echo "====================================="
echo "Pushing All Updated Workflows"
echo "====================================="
echo ""

# Array of all service directories (git submodules)
REPOS=(
    "confiance-parent"
    "common-lib"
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

# Function to update a single repo
update_repo() {
    local repo=$1
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "📦 Updating: $repo"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    if [ ! -d "$repo" ]; then
        echo "⚠️  Directory not found: $repo"
        echo ""
        return 1
    fi

    cd "$repo" || return 1

    # Check if it's a git repo
    if [ ! -d ".git" ]; then
        echo "⚠️  Not a git repository: $repo"
        cd ..
        echo ""
        return 1
    fi

    # Check git status
    if git diff --quiet && git diff --cached --quiet; then
        echo "✓ No changes in $repo"
        cd ..
        echo ""
        return 0
    fi

    # Show what changed
    echo "Changes in $repo:"
    git status --short
    echo ""

    # Add all changes
    git add .

    # Commit
    git commit -m "Update workflows: fix artifact v4, add GitHub Packages auth, remove Docker from common-lib" || echo "Nothing to commit"

    # Push
    echo "Pushing to GitHub..."
    if git push origin main 2>&1; then
        echo "✅ Successfully pushed $repo"
    else
        echo "❌ Failed to push $repo"
        echo "   You may need to set up the remote or check credentials"
    fi

    cd ..
    echo ""
}

# Update each repository
for repo in "${REPOS[@]}"; do
    update_repo "$repo"
done

echo "====================================="
echo "✅ All repositories processed!"
echo "====================================="
echo ""
echo "Next steps:"
echo "1. Check GitHub Actions for each repo"
echo "2. Ensure common-lib publishes successfully first"
echo "3. Then other services can build"