#!/bin/bash
set -e

echo "🚀 End-to-End Docker + GHCR Test"
echo "================================="

# Check prerequisites
if [ -z "$GITHUB_TOKEN" ] && [ ! -f ".secrets" ]; then
    echo "❌ No GITHUB_TOKEN found. Either:"
    echo "   export GITHUB_TOKEN=your_token"
    echo "   OR create .secrets file with GITHUB_TOKEN=your_token"
    exit 1
fi

# Load token from .secrets if not in environment
if [ -f ".secrets" ] && [ -z "$GITHUB_TOKEN" ]; then
    export $(grep GITHUB_TOKEN .secrets | xargs)
fi

# Login to GHCR
echo "🔐 Logging into GitHub Container Registry..."
echo $GITHUB_TOKEN | docker login ghcr.io -u aaronaddleman --password-stdin

# Build image
echo "📦 Building Docker image..."
TEST_TAG="ghcr.io/aaronaddleman/easy-mkdocs:test-$(date +%Y%m%d-%H%M%S)"
docker build -t $TEST_TAG .

# Test locally
echo "🧪 Testing image locally..."
docker run -d -p 8001:8000 --name mkdocs-test $TEST_TAG serve
echo "Waiting for container to start..."
sleep 10

# Check if it's responding
if curl -f http://localhost:8001 > /dev/null 2>&1; then
    echo "✅ Local test passed"
else
    echo "❌ Local test failed"
    docker logs mkdocs-test
    docker stop mkdocs-test && docker rm mkdocs-test
    exit 1
fi

docker stop mkdocs-test && docker rm mkdocs-test

# Push to GHCR
echo "📤 Pushing to GitHub Container Registry..."
docker push $TEST_TAG

# Test pull from GHCR
echo "📥 Testing pull from GHCR..."
docker rmi $TEST_TAG
docker pull $TEST_TAG

# Final test
echo "🎯 Final test from pulled image..."
docker run -d -p 8002:8000 --name mkdocs-ghcr-test $TEST_TAG serve
echo "Waiting for pulled container to start..."
sleep 10

if curl -f http://localhost:8002 > /dev/null 2>&1; then
    echo "✅ GHCR test passed"
    echo "🎉 All tests passed! Your Docker workflow is working correctly."
    echo "📦 Pushed image: $TEST_TAG"
    echo "🌐 View at: https://github.com/aaronaddleman/easy-mkdocs/pkgs/container/easy-mkdocs"
else
    echo "❌ GHCR test failed"
    docker logs mkdocs-ghcr-test
    exit 1
fi

docker stop mkdocs-ghcr-test && docker rm mkdocs-ghcr-test

# Cleanup
echo "🧹 Cleaning up local test image..."
docker rmi $TEST_TAG

echo ""
echo "🎯 Next steps:"
echo "   - View your package: https://github.com/aaronaddleman?tab=packages"
echo "   - Test full workflow: act push -W .github/workflows/docker-fast.yml"
echo "   - Clean up test packages in GitHub if needed"
