# Local GitHub Actions Testing

This guide shows how to run your GitHub Actions workflows locally using `act`.

## Install `act`

### macOS (using Homebrew)
```bash
brew install act
```

### Linux/WSL
```bash
# Using curl
curl -s https://raw.githubusercontent.com/nektos/act/master/install.sh | sudo bash

# Or using GitHub CLI
gh extension install https://github.com/nektos/gh-act
```

### Windows
```powershell
# Using Chocolatey
choco install act-cli

# Using Scoop
scoop install act
```

## Setup Docker

`act` requires Docker to be running since it uses Docker containers to simulate GitHub Actions runners.

```bash
# Verify Docker is running
docker --version
```

## Quick Start Guide

### 1. Install and Setup
```bash
# Install act (macOS)
brew install act

# Run setup script
./setup-local-testing.sh

# Or manually create secrets file
cp .secrets.example .secrets
# Edit .secrets with your GitHub token
```

### 2. Test Your Workflows
```bash
# Step 1: Validate workflow syntax (no Docker containers created)
act -l

# Step 2: Dry run to check workflow logic
act push -n

# Step 3: Run the fast build workflow for real
act push -W .github/workflows/docker-fast.yml

# Step 4: Test release workflow with sample event
act release -W .github/workflows/docker-release.yml \
  --eventpath tests/release-event.json
```

### 3. Common Commands
```bash
# List all available jobs
act -l

# Test specific workflow file
act -W .github/workflows/docker-fast.yml

# Use dry run for validation only
act push -n

# Verbose output for debugging
act push -v

# Test with custom event data
act push --eventpath tests/push-event.json
```

### Basic Usage

```bash
# List all available workflows and jobs
act -l

# Run all workflows (from your repository root)
act

# Run specific workflow
act -W .github/workflows/docker-fast.yml

# Run specific job
act -j build-and-push

# Dry run - validate workflow without execution
act push -n

# Verbose output for debugging
act push -v

# Use specific platform
act -P ubuntu-latest=catthehacker/ubuntu:act-latest
```

### Simulating Different Events

```bash
# Simulate push to main branch
act push

# Simulate pull request
act pull_request

# Simulate release creation
act release

# Simulate manual workflow dispatch
act workflow_dispatch
```

### Using Secrets Locally

Create a `.secrets` file in your repository root:

```bash
# .secrets file (add to .gitignore!)
GITHUB_TOKEN=your_personal_access_token_here
DOCKERHUB_USERNAME=your_dockerhub_username
DOCKERHUB_TOKEN=your_dockerhub_token
```

Then run with secrets:
```bash
act --secret-file .secrets
```

### Platform Selection

```bash
# Use different runner images
act -P ubuntu-latest=catthehacker/ubuntu:act-latest
act -P ubuntu-latest=nektos/act-environments-ubuntu:18.04

# Use smaller images for faster startup
act -P ubuntu-latest=node:16-buster-slim
```

## Local Testing Configuration

Create an `.actrc` file in your repository root for default settings:

```bash
# .actrc - Default settings for act
--secret-file .secrets
--platform ubuntu-latest=catthehacker/ubuntu:act-latest
--container-architecture linux/amd64
```

## Testing Your Docker Workflows

### Test Fast Development Build
```bash
# Test the fast docker build workflow
act push -W .github/workflows/docker-fast.yml

# Test with verbose output
act push -W .github/workflows/docker-fast.yml -v

# Dry run (don't actually execute)
act push -W .github/workflows/docker-fast.yml -n
```

### Test Release Workflow
```bash
# Simulate a release event
act release -W .github/workflows/docker-release.yml

# Test with specific release data
act release -W .github/workflows/docker-release.yml \
  -e tests/release-event.json
```

## Limitations and Considerations

### What Works
- ✅ Most GitHub Actions steps
- ✅ Docker builds and pushes (with proper secrets)
- ✅ Environment variables and secrets
- ✅ Matrix builds
- ✅ Conditional logic

### What Doesn't Work Perfectly
- ❌ Some GitHub-specific features (GitHub CLI, etc.)
- ❌ Exact runner environment matching
- ❌ Some marketplace actions may behave differently
- ❌ Network access restrictions

### Performance Tips
- Use smaller runner images for faster startup
- Cache Docker images between runs
- Use `--list` to verify job detection
- Use `-n` for dry run (syntax checking without execution)

## Troubleshooting

### Common Issues

1. **Docker not running**
   ```bash
   # Start Docker Desktop or Docker daemon
   docker info
   ```

2. **Permission issues**
   ```bash
   # Add user to docker group (Linux)
   sudo usermod -aG docker $USER
   ```

3. **Large runner images**
   ```bash
   # Use smaller images
   act -P ubuntu-latest=node:16-buster-slim
   ```

4. **Secrets not working**
   ```bash
   # Verify secrets file format (no spaces around =)
   cat .secrets
   ```

## Example: Testing Your Docker Build

```bash
# 1. Create secrets file (add your real tokens)
echo "GITHUB_TOKEN=ghp_your_token_here" > .secrets

# 2. Test the fast build workflow
act push -W .github/workflows/docker-fast.yml --secret-file .secrets

# 3. Test without actually pushing (dry run)
act push -W .github/workflows/docker-fast.yml -n

# 4. Test specific branch simulation
act push -W .github/workflows/docker-fast.yml \
  --eventpath tests/push-event.json
```

## Security Notes

- **Never commit `.secrets` file** - Add to `.gitignore`
- Use personal access tokens, not your main password
- Consider using limited-scope tokens for testing
- Be careful with Docker registry pushes during testing
