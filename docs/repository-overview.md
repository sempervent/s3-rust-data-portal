# Blacklake

A Rust-based, S3-backed, Git-style data artifact service for managing machine learning models and datasets with version control, content addressing, and metadata search capabilities.

## Features

- **Git-style Version Control**: Commit, branch, and tag your data artifacts
- **Content-Addressed Storage**: SHA256-based deduplication with S3 backend
- **Metadata Search**: JSON Schema validation and PostgreSQL JSONB search
- **Model Format Support**: ONNX and PyTorch metadata extraction
- **RESTful API**: HTTP API with JWT/OIDC authentication
- **Developer CLI**: Command-line interface for common operations
- **Docker Compose**: Complete development environment with Postgres, MinIO, and Keycloak
- **Multi-Arch Images**: AMD64 and ARM64 support with Docker Buildx
- **Production Ready**: Comprehensive monitoring, security, and operations tooling
- **Performance Testing**: K6-based load, stress, and spike testing

## Architecture

Blacklake consists of six main crates:

- **`api`**: Axum HTTP server with REST endpoints
- **`core`**: Domain types, schemas, and business logic
- **`index`**: PostgreSQL database access layer
- **`storage`**: S3-compatible storage with presigned URLs
- **`modelx`**: ONNX/PyTorch metadata sniffers
- **`cli`**: Developer command-line interface

## 📚 Documentation

**Comprehensive documentation is available in this site:**

- **[Project Status](PROJECT_STATUS.md)** - Current project status and completion summary
- **[Fast Setup](FAST_SETUP.md)** - Quick setup guide with build optimization
- **[Verification](VERIFICATION.md)** - Comprehensive verification of all systems
- **[Implementation Summary](IMPLEMENTATION_SUMMARY.md)** - Week-by-week implementation details
- **[Deployment](DEPLOYMENT.md)** - Production deployment guide
- **[Operations](OPERATIONS.md)** - Operations runbooks and procedures

## Quick Start

### Prerequisites

- Rust 1.70+
- Docker and Docker Compose
- `just` command runner (optional, for dev commands)

## Local Initialization

The `blacklake init` command initializes a file or directory as a BlackLake artifact. Confirm flags with `blacklake init --help`. The command takes a **path**. It does not take `--name`.

### Basic Initialization

```bash
# Initialize a file or directory
blacklake init ./my-artifact --dry-run

# Initialize a project directory
blacklake init ./my-ml-project --dry-run

# Initialize with custom metadata
blacklake init ./my-project --set artifact.description="Machine Learning Pipeline" --dry-run
```

### Advanced Initialization

```bash
# Initialize a directory and set metadata with --set
blacklake init ./advanced-ml-project --recursive \
  --set artifact.description="Advanced Machine Learning Pipeline" \
  --owner "Data Science Team" \
  --dry-run
```

### Initialization Options

```text
blacklake init [OPTIONS] <PATH>
```

Flags from the current `blacklake init --help`:

```text
      --recursive
      --max-depth <MAX_DEPTH>
      --include-hidden
      --follow-symlinks
      --namespace <NAMESPACE>
      --label <LABEL>
      --meta <META>
      --class <CLASS>
      --owner <OWNER>
      --no-hash
      --hash <HASH>
      --set <SET>
      --overwrite
      --dry-run
      --with-authorization
```

There is no `--name`, `--description`, `--author`, `--license`, `--tags`, `--version`, or `--force` flag. Use `--overwrite` to replace existing metadata files.

### Generated Structure

A write-mode `blacklake init ./my-project --recursive` creates a `.bl/` directory. It does not create `.blacklake/`.

```
my-project/
├── .bl/
│   ├── config.toml
│   ├── metadata.json
│   ├── .gitignore
│   ├── hooks/
│   ├── objects/
│   └── refs/
└── ... existing project files ...
```

### Configuration File

Observed default `.bl/config.toml` after `blacklake init ./my-project --recursive`:

```toml
[repository]
name = "default"
description = "Machine Learning Pipeline"
author = "Data Science Team"
license = "MIT"
version = "1.0.0"
tags = ["ml,ai,pipeline"]

[storage]
backend = "s3"
bucket = "blacklake"
region = "us-east-1"

[search]
backend = "postgres"
index_metadata = true
index_content = true

[auth]
provider = "oidc"
issuer = "https://keycloak.example.com/realms/blacklake"

[hooks]
pre_commit = "blacklake-cli hooks pre-commit"
post_commit = "blacklake-cli hooks post-commit"
pre_push = "blacklake-cli hooks pre-push"
```

`--namespace` sets the repository `name` written into this file. The current CLI has no `hooks` subcommand, even though the generated config still names hook scripts.

### Metadata Template

Observed default `.bl/metadata.json` uses the `--namespace` value (`default` unless set):

```json
{
  "repository": {
    "name": "default",
    "description": "Machine Learning Pipeline",
    "author": "Data Science Team",
    "license": "MIT",
    "version": "1.0.0",
    "tags": ["ml", "ai", "pipeline"],
    "created_at": "2024-01-15T10:00:00Z",
    "updated_at": "2024-01-15T10:00:00Z"
  },
  "data": {
    "format": "mixed",
    "size": "0B",
    "files": 0,
    "directories": 0
  },
  "models": {
    "count": 0,
    "formats": [],
    "total_size": "0B"
  },
  "datasets": {
    "count": 0,
    "formats": [],
    "total_size": "0B"
  },
  "dependencies": {
    "python": [],
    "r": [],
    "julia": [],
    "other": []
  },
  "environment": {
    "os": "linux",
    "python_version": "3.11",
    "r_version": "4.3",
    "julia_version": "1.9"
  },
  "workflow": {
    "stages": [],
    "pipeline": [],
    "artifacts": []
  },
  "compliance": {
    "data_classification": "internal",
    "retention_policy": "7y",
    "access_control": "team",
    "audit_logging": true
  }
}
```

## Development Setup

### 1. Clone and Build

```bash
git clone https://github.com/sempervent/s3-rust-data-portal.git
cd s3-rust-data-portal

# Build all crates
cargo build --workspace

# Run tests
cargo test --workspace
```

### 2. Start Services

```bash
# Start all services
docker-compose up -d

# Or use just (if installed)
just up-dev
```

### 3. Initialize and upload

```bash
# Initialize local artifact metadata
blacklake init ./my-ml-project --recursive --dry-run

# Create a remote repository, then upload with put/get
blacklake --token "$TOKEN" repo create my-repo
echo "Hello, BlackLake!" > /tmp/hello.txt
blacklake --token "$TOKEN" put my-repo main /tmp/hello.txt \
  --path data/hello.txt \
  --non-interactive
blacklake --token "$TOKEN" get my-repo main data/hello.txt --out /tmp/hello.out
```

`blacklake add` and `blacklake commit -m` exist on the current binary. Upload and retrieve of repository objects use `put` and `get`. See [Upload workflow](upload.md).

## API Usage

### Authentication

```bash
# Get JWT token from Keycloak
curl -X POST http://localhost:8081/realms/blacklake/protocol/openid-connect/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=admin&password=admin&grant_type=password&client_id=blacklake"
```

### Repository Operations

```bash
# Create repository
curl -X POST http://localhost:8080/api/v1/repos \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name": "my-repo", "description": "My ML Repository"}'

# List repositories
curl -X GET http://localhost:8080/api/v1/repos \
  -H "Authorization: Bearer $JWT_TOKEN"

# Upload file
curl -X POST http://localhost:8080/api/v1/repos/my-repo/upload \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -F "file=@data/model.onnx"
```

### Search Operations

```bash
# Search files
curl -X GET "http://localhost:8080/api/v1/search?q=model&type=onnx" \
  -H "Authorization: Bearer $JWT_TOKEN"

# Search by metadata
curl -X POST http://localhost:8080/api/v1/search \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"query": {"metadata.tags": "production"}, "limit": 10}'
```

## Production Deployment

### Docker Compose

```bash
# Production deployment
docker-compose -f docker-compose.prod.yml up -d

# With custom configuration
BLACKLAKE_DOMAIN=blacklake.example.com docker-compose -f docker-compose.prod.yml up -d
```

### Kubernetes

```bash
# Deploy to Kubernetes
kubectl apply -f k8s/

# With Helm
helm install blacklake ./helm/blacklake -f helm/blacklake/values.yaml
```

## Monitoring

### Health Checks

```bash
# API health
curl http://localhost:8080/live

# Database health
curl http://localhost:8080/ready

# Storage health
curl http://localhost:8080/ready
```

### Metrics

- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3000 (admin/admin)
- **Jaeger**: http://localhost:16686

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## License

MIT License - see [LICENSE](https://github.com/sempervent/s3-rust-data-portal/blob/main/LICENSE) file for details.

## Support

- **Documentation**: [Home](index.md)
- **Issues**: https://github.com/sempervent/s3-rust-data-portal/issues
- **Discussions**: not enabled on this repository. Use Issues: https://github.com/sempervent/s3-rust-data-portal/issues


