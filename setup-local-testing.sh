#!/bin/bash
set -e

echo "🚀 Setting up local GitHub Actions testing with 'act'"

# Check if act is installed
if ! command -v act &> /dev/null; then
    echo "❌ 'act' is not installed."
    echo "📋 Install options:"
    echo "   macOS: brew install act"
    echo "   Linux: curl -s https://raw.githubusercontent.com/nektos/act/master/install.sh | sudo bash"
    echo "   Windows: choco install act-cli"
    exit 1
fi

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi

# Create secrets file from example if it doesn't exist
if [ ! -f ".secrets" ]; then
    echo "📝 Creating .secrets file from template..."
    cp .secrets.example .secrets
    echo "⚠️  IMPORTANT: Edit .secrets file with your actual tokens!"
    echo "   GitHub token: https://github.com/settings/tokens"
    echo "   Required permissions: repo, write:packages, read:packages"
fi

# Pull the recommended runner image
echo "📦 Pulling recommended runner image (this may take a few minutes)..."
docker pull catthehacker/ubuntu:act-latest

echo "✅ Setup complete!"
echo ""
echo "🧪 Test your workflows:"
echo "   act -l                           # List all workflows"
echo "   act push -n                      # Dry run push event"
echo "   act -W .github/workflows/docker-fast.yml    # Test fast build"
echo ""
echo "📖 See LOCAL_TESTING.md for detailed instructions"
