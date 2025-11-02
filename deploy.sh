#!/bin/bash

# Radiant1 PMS API Documentation Deployment Script
# This script helps deploy the documentation to GitHub Pages using GitHub CLI

set -e

echo "🚀 Radiant1 PMS API Documentation Deployment"
echo "============================================"

# Check if GitHub CLI is installed
if ! command -v gh &> /dev/null; then
    echo "❌ GitHub CLI (gh) is not installed."
    echo "Please install it first: https://cli.github.com/"
    exit 1
fi

# Check if user is logged in
if ! gh auth status &> /dev/null; then
    echo "❌ You are not logged in to GitHub CLI."
    echo "Please run: gh auth login"
    exit 1
fi

# Get repository information
read -p "📝 Enter your GitHub username: " USERNAME
read -p "📝 Enter repository name (default: radiant1-pms-api): " REPO_NAME
REPO_NAME=${REPO_NAME:-radiant1-pms-api}

echo ""
echo "🔧 Configuration:"
echo "Username: $USERNAME"
echo "Repository: $REPO_NAME"
echo ""

read -p "✅ Continue? (y/N): " confirm
if [[ $confirm != [yY] ]]; then
    echo "❌ Deployment cancelled."
    exit 0
fi

# Initialize git repository if not already done
if [ ! -d ".git" ]; then
    echo "📦 Initializing git repository..."
    git init
    git add .
    git commit -m "Initial commit: Complete API documentation"
else
    echo "📦 Git repository already exists, staging changes..."
    git add .
    git commit -m "Update API documentation"
fi

# Create GitHub repository if it doesn't exist
echo "🌐 Creating GitHub repository..."
if gh repo view "$USERNAME/$REPO_NAME" &> /dev/null; then
    echo "✅ Repository already exists"
else
    gh repo create "$USERNAME/$REPO_NAME" --public --description "Complete Radiant1 PMS API Documentation" --clone=false
    echo "✅ Repository created successfully"
fi

# Add remote and push
echo "📤 Setting up remote and pushing to GitHub..."
git remote add origin "https://github.com/$USERNAME/$REPO_NAME.git" 2>/dev/null || true
git branch -M main
git push -u origin main

# Enable GitHub Pages
echo "🌐 Enabling GitHub Pages..."
gh api repos/"$USERNAME"/REPO_NAME/pages -X POST -f source[branch]=main -f source[path]/ || echo "Pages might already be enabled"

# Wait for Pages to be ready
echo "⏳ Waiting for GitHub Pages to be ready..."
sleep 10

# Get the Pages URL
PAGES_URL=$(gh api repos/"$USERNAME/$REPO_NAME/pages --jq .html_url 2>/dev/null || echo "https://$USERNAME.github.io/$REPO_NAME")

echo ""
echo "🎉 Deployment Complete!"
echo "======================="
echo "📱 Your API documentation is now live at:"
echo "🔗 $PAGES_URL"
echo ""
echo "📚 What's included:"
echo "   • Complete interactive documentation site"
echo "   • All API endpoints and examples"
echo "   • Business validation rules"
echo "   • Download ready markdown files"
echo ""
echo "⚠️  Note: It may take a few minutes for GitHub Pages to fully deploy."
echo "    You can check the status at: https://github.com/$USERNAME/$REPO_NAME/settings/pages"
echo ""
echo "🔧 To update the documentation in the future:"
echo "   1. Make changes to the files"
echo "   2. Run: git add . && git commit -m 'Update docs' && git push"
echo "   3. GitHub Pages will automatically update"