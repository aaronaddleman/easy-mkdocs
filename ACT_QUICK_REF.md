# Quick Reference: Local GitHub Actions Testing

## Essential Commands

```bash
# Setup (one time)
brew install act                    # Install act
./setup-local-testing.sh          # Setup secrets & config

# Validation
act -l                             # List all workflows/jobs
act push -n                        # Validate without running

# Testing (local only)
act push                           # Test push event (all workflows)
act -W .github/workflows/docker-fast.yml    # Test specific workflow

# Testing (with real GHCR push)
./test-ghcr.sh                     # End-to-end test with real push
act push -W .github/workflows/docker-fast.yml   # Full workflow with push

# Debugging
act push -v                        # Verbose output
act push --list                    # Show what would run
```

## Real GHCR Push Testing

```bash
# Quick manual test
docker build -t ghcr.io/aaronaddleman/easy-mkdocs:test .
docker push ghcr.io/aaronaddleman/easy-mkdocs:test

# Full automated test
./test-ghcr.sh

# Test with act (real GitHub Actions workflow)
act push -W .github/workflows/docker-fast.yml
```

## Workflow-Specific Testing

```bash
# Fast development build
act push -W .github/workflows/docker-fast.yml

# Release build (multi-arch)
act release -W .github/workflows/docker-release.yml

# Pull request test
act pull_request -W .github/workflows/docker-fast.yml
```

## Troubleshooting

```bash
# If Docker permission errors
sudo usermod -aG docker $USER      # Add user to docker group
newgrp docker                      # Refresh group membership

# If slow startup
act -P ubuntu-latest=node:16-buster-slim    # Use smaller image

# If secrets not working
cat .secrets                       # Check format (no spaces around =)
act --secret-file .secrets         # Specify secrets file explicitly
```

## File Structure
```
.secrets.example    # Template for secrets
.secrets           # Your actual secrets (gitignored)
.actrc             # Default act configuration
tests/             # Sample event files
├── push-event.json
└── release-event.json
```

## Safety Notes
- `.secrets` is in `.gitignore` - never commit it!
- Use personal access tokens, not passwords
- Test with `-n` flag first to validate syntax
- Local tests may behave slightly differently than GitHub
