# BlackLake Quick Start Guide

This page records intended local setup steps. It does not currently get a committed checkout up and running.

Committed `blacklake-api` currently does not compile. Compose `api` currently fails to build. This host's `just --list`, `just bake`, `just setup-step-by-step`, `just setup-all`, and `just migrate` currently fail to parse because the justfile uses an unknown setting `DATABASE_URL`. First-path readers should build the CLI: `cargo build -p blacklake-cli`. See [Getting started](getting-started.md) and [Project status](PROJECT_STATUS.md).

## 🚀 Step-by-Step Setup

### 1. Prerequisites
```bash
# Install required tools
cargo install cargo-chef
brew install just
```

### 2. Build All Services
```bash
# Intended: build all Docker images first.
# Currently fails to parse: this host's `just bake` exits with `unknown setting DATABASE_URL`.
# Compose `api` currently fails to build because committed `blacklake-api` does not compile.
just bake
```

### 3. Start Everything (Simplified)
```bash
# Intended: start all services at once.
# Currently fails to parse: this host's `just setup-step-by-step` exits with `unknown setting DATABASE_URL`.
just setup-step-by-step
```

### 4. Alternative: Manual Step-by-Step
```bash
# Step 1: Start database and dependencies
docker compose -f docker-compose.simple.yml up -d db minio redis keycloak solr

# Step 2: Run migrations
# Intended just recipe. Currently fails to parse (`unknown setting DATABASE_URL`).
just migrate

# Step 3: Start API and UI
# Intended Compose start. Currently fails: committed `blacklake-api` does not compile, so the API image does not build.
docker compose -f docker-compose.simple.yml up -d api ui
```

### 5. Intended checks when a working isolated stack is running
These checks assume a running local API. They are not current verification that the committed stack is up. Committed `blacklake-api` currently does not compile.

```bash
# Check Compose service status
docker compose -f docker-compose.simple.yml ps

# Intended API liveness check, only when a working isolated stack is running
curl http://localhost:8080/live

# Intended UI check, only when the UI is running
open http://localhost:5173

# Intended MinIO check
open http://localhost:9001
```

## 🔧 Alternative: One-Command Setup

These are intended just recipes after a successful image build. This host's `just` currently fails to parse the justfile. Compose `api` currently fails to build because committed `blacklake-api` does not compile.

```bash
# Intended: build first. Currently fails to parse.
just bake

# Intended: start everything. Currently fails to parse.
just dev

# Intended: run migrations. Currently fails to parse.
just migrate
```

## 🧪 Test CLI Functionality

The host CLI build `cargo build -p blacklake-cli` currently succeeds. The container recipes below are intended just commands. This host's `just` currently fails to parse the justfile.

```bash
# Intended: CLI shell in Compose. Currently fails to parse.
just cli-shell
# Inside container: blacklake --help
# Inside container: blacklake init --help
# Inside container: blacklake put --help
```

## 🌐 Service URLs

These are intended URLs when a working isolated stack exists. They are not current results of setup. Committed `blacklake-api` currently does not compile.

- **API**: http://localhost:8080
- **UI (Dev)**: http://localhost:5173
- **MinIO**: http://localhost:9001
- **Keycloak**: http://localhost:8081
- **PostgreSQL**: localhost:5432

## 🐛 Troubleshooting

### If UI doesn't start:
```bash
# Check if UI service is running
docker compose ps ui-dev

# Check UI logs
docker compose logs ui-dev

# Restart UI
docker compose restart ui-dev
```

### If API doesn't start:
The Compose `api` image currently fails to build because committed `blacklake-api` does not compile. These commands are intended diagnostics when a working isolated stack exists.

```bash
# Check API logs
docker compose logs api

# Check if database is ready
docker compose logs db
```

### If migrations fail:
```bash
# Check database is running
docker compose ps db

# Run migrations manually
docker compose run --rm migrations
```

## 📋 Service Dependencies

The correct startup order is:
1. **Database** (PostgreSQL)
2. **Dependencies** (MinIO, Redis, Keycloak, Solr)
3. **Migrations** (Database schema)
4. **API** (Backend service)
5. **UI** (Frontend service)

## 🎯 Next Steps

These next steps apply only when a working isolated stack is running. Committed `blacklake-api` currently does not compile, and this host's `just` currently fails to parse the justfile.

1. **Intended API check**: Visit http://localhost:8080/live only when a working isolated stack is running
2. **Intended UI check**: Visit http://localhost:5173 only when the UI is running
3. **CLI**: Build on the host with `cargo build -p blacklake-cli`. Intended container shell: `just cli-shell` currently fails to parse.
4. **Create your first repository**: Dry-run `blacklake init ./my-project --recursive --dry-run` currently succeeds on the host CLI. Write-mode init currently fails with permission denied. Upload needs a working isolated stack.
