# Testing Docker Push to GHCR Locally

This guide shows how to test your Docker build and push workflow locally, including actually pushing to GitHub Container Registry (GHCR).

## Prerequisites

1. **GitHub Personal Access Token** with these permissions:
   - `repo` (if private repository)
   - `write:packages` 
   - `read:packages`
   - `delete:packages` (optional, for cleanup)

2. **Docker logged in to GHCR**:
   ```bash
   echo $GITHUB_TOKEN | docker login ghcr.io -u USERNAME --password-stdin
   ```

## Quick Test: Manual Docker Push

### 1. Build and Tag Locally
```bash
# Build your optimized image
docker build -t ghcr.io/aaronaddleman/easy-mkdocs:test .

# Test the image locally first
docker run -p 8000:8000 ghcr.io/aaronaddleman/easy-mkdocs:test serve
```

### 2. Push to GHCR
```bash
# Push to GitHub Container Registry
docker push ghcr.io/aaronaddleman/easy-mkdocs:test

# View your packages at: https://github.com/aaronaddleman?tab=packages
```

### 3. Test Pull from GHCR
```bash
# Remove local image
docker rmi ghcr.io/aaronaddleman/easy-mkdocs:test

# Pull from registry
docker pull ghcr.io/aaronaddleman/easy-mkdocs:test

# Run pulled image
docker run -p 8000:8000 ghcr.io/aaronaddleman/easy-mkdocs:test serve
```

## Test Full GitHub Actions Workflow Locally

### 1. Setup Secrets for Act
```bash
# Create .secrets file with your real GitHub token
echo "GITHUB_TOKEN=ghp_your_actual_token_here" > .secrets
```

### 2. Test the Workflow
```bash
# Test fast build workflow (will actually push to GHCR!)
act push -W .github/workflows/docker-fast.yml

# Or test with verbose output
act push -W .github/workflows/docker-fast.yml -v
```

### 3. Verify Push Worked
```bash
# Check your GitHub packages page
# https://github.com/aaronaddleman/easy-mkdocs/pkgs/container/easy-mkdocs

# Or pull the image that was just pushed
docker pull ghcr.io/aaronaddleman/easy-mkdocs:main
```

## Testing Different Tags

### Development Testing
```bash
# Build and push a dev tag
docker build -t ghcr.io/aaronaddleman/easy-mkdocs:dev-$(date +%Y%m%d) .
docker push ghcr.io/aaronaddleman/easy-mkdocs:dev-$(date +%Y%m%d)
```

### Release Testing
```bash
# Test release workflow locally (multi-arch build)
act release -W .github/workflows/docker-release.yml \
  --eventpath tests/release-event.json
```

## Cleanup Commands

### Remove Test Images
```bash
# Remove local test images
docker rmi ghcr.io/aaronaddleman/easy-mkdocs:test
docker rmi ghcr.io/aaronaddleman/easy-mkdocs:dev-*

# Clean up Docker build cache
docker builder prune
```

### Delete GHCR Packages (if needed)
```bash
# Use GitHub CLI to delete test packages
gh api --method DELETE /user/packages/container/easy-mkdocs/versions/VERSION_ID

# Or delete via GitHub web interface:
# https://github.com/aaronaddleman?tab=packages
```

## Full End-to-End Test Script

Create this script to test everything:

```bash
#!/bin/bash
set -e

echo "🚀 Testing Docker build and push to GHCR..."

# Build image
echo "📦 Building Docker image..."
docker build -t ghcr.io/aaronaddleman/easy-mkdocs:test .

# Test locally
echo "🧪 Testing image locally..."
docker run -d -p 8001:8000 --name mkdocs-test ghcr.io/aaronaddleman/easy-mkdocs:test
sleep 5
curl -f http://localhost:8001 > /dev/null && echo "✅ Local test passed"
docker stop mkdocs-test && docker rm mkdocs-test

# Push to GHCR
echo "📤 Pushing to GitHub Container Registry..."
docker push ghcr.io/aaronaddleman/easy-mkdocs:test

# Test pull from GHCR
echo "📥 Testing pull from GHCR..."
docker rmi ghcr.io/aaronaddleman/easy-mkdocs:test
docker pull ghcr.io/aaronaddleman/easy-mkdocs:test

# Final test
echo "🎯 Final test from pulled image..."
docker run -d -p 8002:8000 --name mkdocs-ghcr-test ghcr.io/aaronaddleman/easy-mkdocs:test
sleep 5
curl -f http://localhost:8002 > /dev/null && echo "✅ GHCR test passed"
docker stop mkdocs-ghcr-test && docker rm mkdocs-ghcr-test

echo "🎉 All tests passed! Your Docker workflow is working correctly."
```

## Security Notes

- **Real pushes**: Unlike `act -n`, this actually pushes to GHCR
- **Use test tags**: Don't overwrite production tags during testing
- **Token security**: Never commit your `.secrets` file
- **Package visibility**: GHCR packages are public by default
- **Cleanup**: Remember to delete test images to avoid storage costs
