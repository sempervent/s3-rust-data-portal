# Local Testing Guide

This page records intended local Docker and Rust setup steps. It is not evidence that the committed stack currently starts.

Committed `blacklake-api` currently does not compile. Compose `api` currently fails to build. This host's `just setup-all`, `just dev`, `just migrate`, and `just --list` currently fail to parse because the justfile uses an unknown setting `DATABASE_URL`. First-path readers should build the CLI: `cargo build -p blacklake-cli`. See [Getting started](getting-started.md) and [Project status](PROJECT_STATUS.md).

## 🚀 Quick Start

### One-Command Setup
```bash
# Intended complete setup in one command.
# Currently fails to parse: this host's `just setup-all` exits with `unknown setting DATABASE_URL`.
just setup-all && just dev && just migrate
```

## 📋 Prerequisites

### Required Tools
```bash
# Install cargo-chef for optimal Docker builds
cargo install cargo-chef

# Install just (command runner)
brew install just

# Install Docker and Docker Compose
# Docker Desktop for Mac/Windows or Docker Engine for Linux
```

### Verify Installation
```bash
# Check tools are installed
cargo --version
just --version
docker --version
docker compose --version
```

## 🏗️ Building Services

Compose and bake targets that compile `blacklake-api` currently fail because committed `blacklake-api` does not compile. CLI image builds are a separate target from the API image.

### Build All Services (Optimized)
```bash
# Intended bake of all services. API targets currently fail because committed `blacklake-api` does not compile.
docker buildx bake all

# Intended individual targets. `api-local` currently fails for the same compile limitation.
docker buildx bake api-local
docker buildx bake cli-local
docker buildx bake ui-local
docker buildx bake gateway-local
```

### Build for Specific Platform
```bash
# Build for ARM64 (Apple Silicon)
docker buildx build --platform linux/arm64 -f Dockerfile.cli -t blacklake-cli:arm64 .

# Build for AMD64 (Intel)
docker buildx build --platform linux/amd64 -f Dockerfile.cli -t blacklake-cli:amd64 .
```

## 🚀 Starting Development Environment

### Start All Services
```bash
# Intended: start all services with migrations.
# Currently fails to parse: this host's `just dev` exits with `unknown setting DATABASE_URL`.
just dev

# Intended manual Compose start. API currently fails to build because committed `blacklake-api` does not compile.
docker compose --profile dev up -d --wait
```

### Run Database Migrations
```bash
# Intended just recipe. Currently fails to parse (`unknown setting DATABASE_URL`).
just migrate

# Manual migration step
docker compose run --rm migrations
```

## 🧪 Testing CLI Functionality

Host CLI `cargo build -p blacklake-cli` currently succeeds. The just recipes below currently fail to parse.

### Test CLI Commands
```bash
# Intended: open CLI shell. Currently fails to parse.
just cli-shell
# Inside container: blacklake --help
# Inside container: blacklake init --help
# Inside container: blacklake put --help

# Intended CLI commands. Currently fail to parse.
just cli-run "init --help"
just cli-run "put --help"
```

### Test CLI with Direct Build
```bash
# Test with optimized build
./test-cli-direct.sh

# Test with standard build
./test-cli-native.sh
```

## 🌐 Accessing Services

These are intended URLs and checks when a working isolated stack exists. They are not current results of setup. Committed `blacklake-api` currently does not compile.

### Service URLs
- **API** (intended, when a working isolated stack is running): http://localhost:8080
- **UI**: http://localhost:3000
- **MinIO**: http://localhost:9001
- **PostgreSQL**: localhost:5432

### Service Health Checks
```bash
# Intended API liveness check, only when a working isolated stack is running.
# This is not current verification that the committed API is up.
curl http://localhost:8080/live

# Check UI
curl http://localhost:3000

# Check MinIO
curl http://localhost:9001/minio/health/live
```

## 🔧 Development Commands

This host's `just` currently fails to parse the justfile. The recipes below are intended development commands.

### View Logs
```bash
# Intended: view all logs. Currently fails to parse.
just logs

# View specific service logs
docker compose logs api
docker compose logs cli
docker compose logs db
```

### Stop Services
```bash
# Intended just recipe. Currently fails to parse.
just stop

# Or manually
docker compose down
```

### Clean Up
```bash
# Intended just recipe. Currently fails to parse.
just clean

# Or manually
docker compose down -v
docker system prune -f
```

### Rebuild Services
```bash
# Intended rebuild. `api-local` currently fails because committed `blacklake-api` does not compile.
docker buildx bake api-local --no-cache
docker buildx bake cli-local --no-cache

# Intended rebuild of all services. API targets currently fail for the same compile limitation.
docker buildx bake all --no-cache
```

## 🧪 Testing Workflows

### Test Complete CLI Workflow
These `just cli-run` recipes currently fail to parse. Host dry-run init currently succeeds after `cargo build -p blacklake-cli`.

```bash
# 1. Intended: initialize a directory. Currently fails to parse.
just cli-run "init ./test-data --recursive --dry-run"

# 2. Intended upload. Currently fails to parse. Upload also needs a working isolated stack.
just cli-run "put test-repo main ./test-data/sample.bin --path artifacts/sample.bin --non-interactive"

# 3. Intended search. Currently fails to parse.
just cli-run "search test-repo --q test"
```

### Test API Endpoints
These HTTP examples describe route shape. They require a working isolated stack. They are not proof that the committed API currently runs.

```bash
# Intended API route examples, only when a working isolated stack is running
curl -X GET http://localhost:8080/v1/repos
curl -X GET http://localhost:8080/v1/repos/test-repo/tree/main
curl -X GET "http://localhost:8080/v1/repos/test-repo/search?query=test&limit=10"
```

## 🐛 Troubleshooting

### Common Issues

#### Platform Mismatch (Apple Silicon)
```bash
# Error: GLIBC version not found
# Solution: Use ARM64 platform
docker buildx build --platform linux/arm64 -f Dockerfile.cli -t blacklake-cli:arm64 .
```

#### Database Connection Issues
```bash
# Check database is running
docker compose ps db

# Check database logs
docker compose logs db

# Restart database
docker compose restart db
```

#### Build Cache Issues
```bash
# Clear build cache
docker buildx prune -f

# Rebuild without cache
docker buildx bake all --no-cache
```

### Debug Commands
```bash
# Check running containers
docker compose ps

# Check container logs
docker compose logs -f api

# Execute commands in running container
docker compose exec api bash
docker compose exec cli bash
```

## 📊 Performance Optimization

### Build Optimization
- **cargo-chef**: Dependency caching for faster builds
- **Multi-stage builds**: Smaller final images
- **Layer caching**: Reuse unchanged layers
- **Multi-platform**: ARM64 + AMD64 support

### Runtime Optimization
- **Non-root user**: Security best practices
- **Minimal runtime**: Debian slim base images
- **Resource limits**: Configured in docker-compose.yml

## 🔄 Development Workflow

### Daily Development
```bash
# Intended: start development environment. Currently fails to parse.
just dev

# Make code changes
# ... edit code ...

# Rebuild affected services. `api-local` currently fails because committed `blacklake-api` does not compile.
docker buildx bake api-local
docker buildx bake cli-local

# Intended: test changes. Currently fails to parse.
just cli-run "init --help"
```

### Testing Changes
```bash
# Intended: run tests. Currently fails to parse.
just test

# Intended specific test. Currently fails to parse.
just cli-run "init ./test-data --dry-run"
```

## 📝 Additional Resources

### Documentation
- [Implementation Summary](IMPLEMENTATION_SUMMARY.md)
- [Migration Setup](MIGRATION_SETUP.md)
- [API Documentation](https://github.com/sempervent/s3-rust-data-portal/tree/main/crates/api)

### Useful Commands
```bash
# Intended: show all available just commands. Currently fails to parse (`unknown setting DATABASE_URL`).
just --list

# Show Docker Compose services
docker compose config --services

# Show build targets
docker buildx bake --print
```

## 🎯 Next Steps

1. **Build the CLI** with `cargo build -p blacklake-cli`
2. **Dry-run init** with `blacklake init ./my-project --recursive --dry-run`
3. **API, just, and Compose `api` steps** remain intended. This host's `just` currently fails to parse. Committed `blacklake-api` currently does not compile.
4. **HTTP and upload examples** need a working isolated stack. They are not current proof that the committed stack is running.

For more detailed information, see the main [documentation.md](documentation.md) and [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md).

