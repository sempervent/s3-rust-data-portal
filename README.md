# Blacklake (Rust data portal)

Repository: [`sempervent/s3-rust-data-portal`](https://github.com/sempervent/s3-rust-data-portal). This is a Rust, S3-backed, Git-style data artifact service for versioned models and datasets, with content addressing and metadata search.

This repository is a different codebase from [Python Blacklake](https://sempervent.github.io/blacklake/) (`sempervent/blacklake`). The two projects share a problem domain and a similar name. They do not share a CLI, stack, or documentation site.

## Current status

GitHub Pages hosts documentation only. Committed `blacklake-api` currently does not compile. Local examples need a working isolated stack.

- Docs site: [https://sempervent.github.io/s3-rust-data-portal/](https://sempervent.github.io/s3-rust-data-portal/)
- Current limitations: [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md)
- Getting started: [docs/getting-started.md](docs/getting-started.md)
- Historical week-by-week notes: [docs/CHANGELOG.md](docs/CHANGELOG.md) and root [CHANGELOG.md](CHANGELOG.md)

Upload, search, and retrieve need a local API, object storage, and a JWT. HTTP examples on this page describe the route shape. They are not evidence of a running committed API.

## Workspace crates

The workspace includes these crates:

- **`api`**: Axum HTTP server with REST endpoints
- **`core`**: Domain types, schemas, and business logic
- **`index`**: PostgreSQL database access layer
- **`storage`**: S3-compatible storage with presigned URLs
- **`modelx`**: ONNX/PyTorch metadata sniffers
- **`cli`**: Developer command-line interface (`blacklake`)

## Documentation

Published documentation is on the [docs site](https://sempervent.github.io/s3-rust-data-portal/). Source pages live in [`docs/`](docs/):

- **[Project status](docs/PROJECT_STATUS.md)** - Current limitations. Not a readiness claim.
- **[Getting started](docs/getting-started.md)** - Clone and build `blacklake`. Committed `blacklake-api` currently does not compile, so starting the committed local API currently fails.
- **[Upload workflow](docs/upload.md)** - Upload and retrieve with `blacklake put` and `blacklake get`
- **[CLI reference](docs/cli.md)** - Current `blacklake` commands
- **[Documentation index](docs/documentation.md)** - Site map for the published docs
- **[Changelog](docs/CHANGELOG.md)** - Historical week-by-week implementation notes

## Quick Start

### Prerequisites

- Rust 1.70+
- Docker and Docker Compose
- `just` command runner (optional, for dev commands)

## Local Initialization

`blacklake init` takes a path. Confirm flags with `blacklake init --help`. Dry-run and write-mode currently behave differently; see Generated Files.

### Basic Usage

```bash
# Initialize a directory (top-level files only)
blacklake init ./dataset \
  --namespace org/projectA \
  --label domain=air --label pii=false \
  --meta source=field --meta instrument=ats6502

# Initialize a single file with sidecar metadata
blacklake init ./model.onnx \
  --with-authorization \
  --class internal \
  --meta framework=onnx

# Initialize recursively with depth control
blacklake init ./dataset \
  --recursive \
  --max-depth 2 \
  --include-hidden \
  --follow-symlinks
```

### Advanced Configuration

```bash
# Override nested fields via dot notation
blacklake init ./dataset \
  --set policy.readers[0]=group:data-science \
  --set auth.allowed_audiences[0]=urn:ml:prod \
  --set user_metadata.calibration='{"date":"2025-09-01","operator":"mx-12"}'

# Preview changes without writing files
blacklake init ./dataset --dry-run

# Overwrite existing metadata
blacklake init ./dataset --overwrite
```

### Generated Files

Dry-run `blacklake init ./dataset --dry-run` currently prints YAML sidecar names and does not write files. Observed dry-run names for a directory:

- `.bl/_artifact.metadata.yaml` - Directory-level manifest
- `.bl/*.metadata.yaml` - Per-file metadata sidecars
- `.bl/policy.yaml` - Access control policy
- `.bl/authorization.yaml` - Usage authorization
- `.bl/README.md` - Documentation
- `.bl/.gitignore` - Git ignore rules
- `.bl/provenance.yaml` - Lineage information

For single files, dry-run names:
- `<file>.bl.metadata.yaml` - File metadata sidecar
- `<file>.bl.authorization.yaml` - Authorization template (if `--with-authorization`)

Write-mode `blacklake init <dir> --recursive` currently creates a different `.bl` layout, then fails. Observed leftover files after that failure: `config.toml`, `metadata.json`, `.gitignore`, `hooks/`, `objects/`, and `refs/`. The process then exits with permission denied. Write-mode init currently stops at that leftover layout.

### Security Defaults

Dry-run output describes restrictive policy and authorization templates. Write-mode init currently fails with permission denied before those YAML sidecars are written.

### 1. Clone and Setup

```bash
git clone https://github.com/sempervent/s3-rust-data-portal.git
cd s3-rust-data-portal
cp env.example .env
```

### 2. Start Infrastructure

The current justfile does not define an `up` recipe. On this host, `just up` currently fails to parse because the justfile uses an unknown setting `DATABASE_URL`. Committed `blacklake-api` currently does not compile, so Compose services that build the API currently fail.

```bash
# Intended: start Postgres, MinIO, and Keycloak
docker compose up -d --wait

# Intended just recipe. There is no `up` recipe. Currently fails to parse.
just up
```

## 🚀 Fast Setup Guide

These Fast Setup commands are intended setup notes. They are not a current one-command success path. This host's `just setup-all` currently fails to parse (`unknown setting DATABASE_URL`). API image builds currently fail because committed `blacklake-api` does not compile. First-path CLI build: `cargo build -p blacklake-cli`.

### ⚡ **One-Command Setup**
```bash
# Intended complete setup: build all images and start development stack.
# Currently does not succeed as a committed one-command setup: API image build currently fails because committed `blacklake-api` does not compile.
./quick-setup.sh

# Intended just recipe. Currently fails to parse (`unknown setting DATABASE_URL`).
just setup-all
```

### 🔧 **Alternative Setup Methods**

#### **Using Optimized Build Script**
```bash
# Development stack (recommended)
./build-optimized.sh dev

# Core services only (fastest)
./build-optimized.sh core

# All services with monitoring
./build-optimized.sh all

# Fast build (single platform)
./build-optimized.sh fast
```

#### **Using Docker Buildx Bake (DRY Approach)**
Bake groups that compile `blacklake-api` currently fail because committed `blacklake-api` does not compile.

```bash
# Intended: build all images locally with caching. API targets currently fail.
docker buildx bake --set *.output=type=docker local

# Build specific groups
docker buildx bake --set *.output=type=docker core    # API, UI, Gateway
docker buildx bake --set *.output=type=docker dev     # API, UI only
docker buildx bake --set *.output=type=docker all     # Everything

# Build with parallel execution
docker buildx bake --set *.output=type=docker --parallel all
```

#### **Using Just Commands**
These are intended just recipes. This host's `just` currently fails to parse the justfile (`unknown setting DATABASE_URL`).

```bash
# Intended complete setup. Currently fails to parse.
just setup-all

# Intended quick development. Currently fails to parse.
just setup-dev

# Intended production setup. Currently fails to parse.
just setup-prod

# Intended: build all images. Currently fails to parse.
just build-all

# Intended: build core services. Currently fails to parse.
just build-core
```

### 📋 **Build Groups (Smart & DRY)**

The `docker-bake.hcl` defines optimized build groups:

| Group | Targets | Use Case | Build Time |
|-------|---------|----------|------------|
| `local` | api-local, ui-local, gateway-local | Development | ~2-3 min |
| `dev` | api, ui | Development essentials | ~1-2 min |
| `core` | api, ui, gateway | Core services | ~3-4 min |
| `prod` | api, ui, gateway | Production stack | ~3-4 min |
| `all` | All services | Complete build | ~5-8 min |

### 🎯 **Recommended Workflow**

#### **First Time Setup**
```bash
# Intended option 1: one command. Currently does not succeed as committed one-command setup.
./quick-setup.sh

# Intended option 2: optimized build
./build-optimized.sh dev

# Intended option 3: manual. API image currently fails to build.
docker buildx bake --set *.output=type=docker local
docker compose --profile dev up -d --wait
```

#### **Daily Development**
```bash
# Intended quick start. Currently fails to parse.
just setup-dev

# With specific features
docker compose --profile dev --profile search-os up -d
```

#### **Production Deployment**
```bash
# Intended: build production images
./build-optimized.sh prod

# Intended just recipe. Currently fails to parse.
just setup-prod
```

### 🌐 **Access Points After Setup**
These are intended URLs when a working isolated stack exists. They are not the current result of setup. Committed `blacklake-api` currently does not compile, and this host's `just` currently fails to parse the justfile.

- **API** (intended, when a working isolated stack is running): http://localhost:8080
- **UI**: http://localhost:8080 (served by gateway)
- **Grafana**: http://localhost:3000 (admin/admin)
- **Solr**: http://localhost:8983
- **MinIO**: http://localhost:9001 (minioadmin/minioadmin)
- **Keycloak**: http://localhost:8081 (admin/admin)

### 📚 **For More Details**
See [FAST_SETUP.md](FAST_SETUP.md) for comprehensive build strategies and optimization tips.

## Container, Compose, and monitoring commands

The repository includes Docker Bake files, Compose profiles, and K6 scripts. The commands below show how those files are invoked. They are not a production deployment record. GitHub Pages carries documentation only. API image builds currently fail because committed `blacklake-api` does not compile.

### Multi-Architecture Support

These bake commands are intended. API targets currently fail because committed `blacklake-api` does not compile.

```bash
# Intended: build multi-arch images. API targets currently fail.
docker buildx bake all

# Build and push to registry
docker buildx bake --push all

# Build specific targets
docker buildx bake api ui
```

### Docker Compose Profiles

These Compose profiles are intended. Starting the committed API currently fails because `blacklake-api` does not compile.

```bash
# Intended development profile. API currently fails to build.
docker compose --profile dev up -d

# Production with monitoring
docker compose --profile prod up -d

# With OpenSearch
docker compose --profile dev --profile search-os up -d

# With antivirus scanning
docker compose --profile dev --profile av up -d

# With MLflow
docker compose --profile dev --profile ml up -d
```

### Performance Testing

These are intended K6 just recipes. This host's `just` currently fails to parse the justfile.

```bash
# Intended load testing. Currently fails to parse.
just k6-load

# Stress testing
just k6-stress

# Spike testing
just k6-spike

# All tests
just k6-all
```

### Monitoring & Observability

Access monitoring dashboards:

- **Grafana**: http://localhost:3000 (admin/admin)
- **Prometheus**: http://localhost:9090
- **Jaeger**: http://localhost:16686 (development)
- **MinIO Console**: http://localhost:9001 (minioadmin/minioadmin)

### Operations

These are intended just recipes. This host's `just` currently fails to parse the justfile.

```bash
# Intended: view logs. Currently fails to parse.
just logs

# Intended: backup database. Currently fails to parse.
just backup

# Intended: security scan. Currently fails to parse.
just scan

# Intended: clean up. Currently fails to parse.
just clean
```

### 3. Run Database Migrations

```bash
# Intended just recipe. Currently fails to parse (`unknown setting DATABASE_URL`).
just migrate

# Or manually
SQLX_OFFLINE=true sqlx migrate run
```

### 4. Build and Run

First-path readers should build the CLI. See [Getting started](docs/getting-started.md) and [Project status](docs/PROJECT_STATUS.md).

```bash
# Build the CLI
cargo build -p blacklake-cli
./target/debug/blacklake --help
```

Committed `blacklake-api` currently does not compile. The current justfile does not define a `run` recipe. On this host, `just --list` currently fails because the justfile uses an unknown setting `DATABASE_URL`.

The commands below are intended API-run commands. They currently fail. They do not currently make the API server available at `http://localhost:8080`.

```bash
# Intended: build the project (just currently fails to parse; workspace build includes the API crate)
just build

# Intended: run the API server (just currently fails to parse; there is no `run` recipe)
just run

# Intended: run the API crate. Currently fails: workspace package is `blacklake-api`, and committed `blacklake-api` does not compile.
cargo run -p api
```

### 5. CLI-First Workflow

```bash
# Build CLI
cargo build -p blacklake-cli

# Create a repository
./target/debug/blacklake repo create my-data-repo

# Upload a file with interactive metadata
./target/debug/blacklake put my-data-repo main ./data/sample.csv --path datasets/sample.csv
# Follow the interactive prompts for metadata

# Edit metadata for an existing file
./target/debug/blacklake meta edit my-data-repo main datasets/sample.csv
# Opens editor or prompts for metadata updates

# Search your repository
./target/debug/blacklake search my-data-repo --org "MyLab" --file-type "text/csv" --sort size

# Download a file
./target/debug/blacklake get my-data-repo main datasets/sample.csv --out downloaded.csv

# View RDF metadata
./target/debug/blacklake rdf get my-data-repo main datasets/sample.csv --format turtle
```

## API Examples

### Create Repository

```bash
curl -X POST http://localhost:8080/v1/repos \
  -H "Content-Type: application/json" \
  -d '{"name": "my-models"}'
```

### Initialize Upload

HTTP route shape: `POST /v1/repos/<REPO>/upload-init`. Committed `blacklake-api` currently does not compile.

```bash
curl -X POST http://localhost:8080/v1/repos/my-models/upload-init \
  -H "Content-Type: application/json" \
  -d '{
    "path": "models/resnet50.onnx",
    "size": 1024000,
    "media_type": "application/octet-stream"
  }'
```

### Upload File

```bash
# Use the presigned URL from upload-init response
curl -X PUT -T model.onnx "https://presigned-url-here"
```

### Create Commit

```bash
curl -X POST http://localhost:8080/v1/repos/my-models/commit \
  -H "Content-Type: application/json" \
  -d '{
    "ref": "main",
    "message": "Add ResNet-50 model",
    "changes": [
      {
        "op": "add",
        "path": "models/resnet50.onnx",
        "sha256": "a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3",
        "meta": {
          "name": "ResNet-50 ONNX Model",
          "description": "Pre-trained ResNet-50 model",
          "version": "1.0.0",
          "tags": ["computer-vision", "image-classification"]
        }
      }
    ]
  }'
```

### Get Blob

```bash
curl http://localhost:8080/v1/repos/my-models/blob/main/models/resnet50.onnx
```

### List Tree

```bash
curl http://localhost:8080/v1/repos/my-models/tree/main
```

### Search

```bash
curl "http://localhost:8080/v1/repos/my-models/search?tags=computer-vision"
```

## CLI Usage

### Repository Management

```bash
# Create repository
blacklake repo create my-dataset

# List repositories
blacklake repo list
```

### Upload and Commit

Upload a local file with `put`. Live `commit` usage is `blacklake commit [OPTIONS] --message <MESSAGE>`. These examples need a working local API and JWT.

```bash
# Upload and commit a local file
blacklake put my-dataset main ./train.json --path data/train.json

# Commit staged changes
blacklake commit --message "Add training data"
```

Confirm flags with `blacklake put --help` and `blacklake commit --help`.

## Development

### Project Structure

```
blacklake/
├── crates/
│   ├── api/          # HTTP API server
│   ├── core/         # Domain types and schemas
│   ├── index/        # Database access layer
│   ├── storage/      # S3 storage adapter
│   ├── modelx/       # Model metadata extractors
│   └── cli/          # Command-line interface
├── migrations/       # Database migrations
├── docker-compose.yml
├── justfile         # Development commands
└── README.md
```

### Development Commands

The current justfile does not define `run`. This host's `just --list` currently fails with `unknown setting DATABASE_URL`. Treat the recipes below as intended development commands. They are not evidence that the API currently starts. First-path CLI build: `cargo build -p blacklake-cli`. Current limitations: [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md).

```bash
# Intended: build all crates (just currently fails to parse)
just build

# Intended: run API server (just currently fails to parse; there is no `run` recipe)
just run

# Intended: run tests
just test

# Intended: check code
just check

# Intended: run clippy
just clippy

# Intended: format code
just fmt

# Intended: start infrastructure
just up

# Intended: stop infrastructure
just down

# Intended: run migrations
just migrate

# Intended: prepare sqlx data
just prepare
```

### Environment Variables

Copy `env.example` to `.env` and configure:

```bash
# Server
APP_HOST=0.0.0.0
APP_PORT=8080
RUST_LOG=info,blacklake=debug

# Database
DATABASE_URL=postgres://postgres:postgres@localhost:5432/postgres

# S3 / MinIO
S3_ENDPOINT=http://localhost:9000
S3_REGION=us-east-1
S3_BUCKET=blacklake
S3_ACCESS_KEY=minio
S3_SECRET_KEY=minio123
S3_FORCE_PATH_STYLE=true

# Auth (OIDC / JWT)
OIDC_ISSUER=http://localhost:8081/realms/master
OIDC_AUDIENCE=blacklake
```

## Database Schema

The system uses PostgreSQL with the following main tables:

- **`repo`**: Repository metadata
- **`ref`**: Branches and tags
- **`commit`**: Commit history
- **`object`**: Content-addressed objects
- **`entry`**: File/directory entries per commit
- **`acl`**: Access control lists
- **`audit_log`**: Audit trail

## Storage Layout

Objects are stored in S3 using content-addressed keys:

```
sha256/{first-2-chars}/{next-2-chars}/{full-sha256}
```

Example: `sha256/a6/65/a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3`

## Model Format Support

The `modelx` crate provides metadata extraction for:

- **ONNX**: Extracts opset version, producer info, IR version
- **PyTorch**: Detects version, model type, state dict presence

## Authentication

Currently uses mock authentication. In production, integrate with:

- OIDC providers (Keycloak, Auth0, etc.)
- JWT token validation
- Role-based access control

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Intended checks: `just test` and `just clippy` currently fail to parse on this host.
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Metadata & Dublin Core

Blacklake supports rich metadata management with three complementary approaches:

### 1. JSONB-in-DB (Source of Truth)
All metadata is stored as JSONB in the `entry.meta` column, providing flexibility and extensibility. This is the canonical source of truth for all artifact metadata.

### 2. Normalized Index Table (Fast Queries)
Common metadata fields are automatically indexed in the `entry_meta_index` table for fast filtering and sorting operations. This includes:
- `creation_dt`, `creator`, `file_name`, `file_type`, `file_size`
- `org_lab`, `description`, `data_source`, `data_collection_method`
- `version`, `notes`, `tags`, `license`

### 3. Optional RDF/Dublin Core
Artifacts can optionally generate RDF representations using Dublin Core metadata standards, stored in both JSON-LD and Turtle formats.

### Metadata Schema

The canonical metadata structure follows Dublin Core mapping:

**Required fields:**
- `creation_dt`: ISO 8601 timestamp
- `creator`: Creator email/identifier
- `file_name`: Human-readable file name
- `file_type`: MIME type
- `file_size`: Size in bytes
- `org_lab`: Organization/lab identifier
- `description`: Human-readable description
- `data_source`: Source of the data
- `data_collection_method`: How data was collected
- `version`: Version identifier

**Optional fields:**
- `notes`: Additional notes
- `tags`: Array of string tags
- `license`: License identifier

### Example Metadata

```json
{
  "creation_dt": "2025-01-17T18:28:00Z",
  "creator": "you@example.org",
  "file_name": "demo.csv",
  "file_type": "text/csv",
  "file_size": 1234,
  "org_lab": "ORNL",
  "description": "Demo dataset",
  "data_source": "sensor",
  "data_collection_method": "manual",
  "version": "1.0",
  "tags": ["demo", "csv"],
  "license": "CC-BY-4.0"
}
```

### RDF Generation

#### Commit with RDF Emission

```bash
curl -X POST \
  "http://localhost:8080/v1/repos/mylab/commit?emit_rdf=true" \
  -H 'Content-Type: application/json' \
  -d '{
    "ref": "main",
    "message": "add example with RDF",
    "changes": [{
      "op": "add",
      "path": "datasets/demo.csv",
      "sha256": "a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3",
      "meta": {
        "creation_dt": "2025-01-17T18:28:00Z",
        "creator": "you@example.org",
        "file_name": "demo.csv",
        "file_type": "text/csv",
        "file_size": 1234,
        "org_lab": "ORNL",
        "description": "Demo dataset",
        "data_source": "sensor",
        "data_collection_method": "manual",
        "version": "1.0",
        "tags": ["demo", "csv"],
        "license": "CC-BY-4.0"
      }
    }]
  }'
```

#### Get RDF in Turtle Format

```bash
curl "http://localhost:8080/v1/repos/mylab/rdf/main/datasets/demo.csv?format=turtle"
```

#### Get RDF in JSON-LD Format

```bash
curl "http://localhost:8080/v1/repos/mylab/rdf/main/datasets/demo.csv?format=jsonld"
```

### CLI Usage

#### Put with RDF Emission

Live `put` accepts `--emit-rdf`. Live `commit` usage is `blacklake commit --message <MESSAGE>`.

```bash
blacklake put mylab main ./demo.csv --path datasets/demo.csv --emit-rdf
```

```bash
blacklake commit --message "Add dataset with RDF"
```

#### Get RDF

```bash
# Get Turtle format
blacklake rdf get mylab main datasets/demo.csv --format turtle > demo.ttl

# Get JSON-LD format
blacklake rdf get mylab main datasets/demo.csv --format jsonld > demo.jsonld
```

#### Set Repository Features

```bash
# Enable auto-RDF generation
blacklake repo features set mylab auto_rdf true
```

### Fast Search with Metadata Index

The metadata index enables fast filtering on common fields:

```bash
# Search by file type
curl "http://localhost:8080/v1/repos/mylab/search?file_type=text/csv"

# Search by organization
curl "http://localhost:8080/v1/repos/mylab/search?org_lab=ORNL"

# Search by tags
curl "http://localhost:8080/v1/repos/mylab/search?tags=demo"

# Search by date range
curl "http://localhost:8080/v1/repos/mylab/search?creation_dt_after=2025-01-01&creation_dt_before=2025-12-31"
```

### Dublin Core Mapping

The system maps canonical metadata to Dublin Core terms:

| Canonical Field | Dublin Core Term | Description |
|----------------|------------------|-------------|
| `file_name` | `dc:title` | Human-readable title |
| `creator` | `dc:creator` | Creator identifier |
| `description` | `dc:description` | Description |
| `creation_dt` | `dcterms:created` | Creation timestamp |
| `file_type` | `dc:format` | MIME type |
| `file_size` | `dcterms:extent` | Size in bytes |
| `data_source` | `dc:source` | Data source |
| `data_collection_method` | `dcterms:methodOfAccrual` | Collection method |
| `org_lab` | `dcterms:publisher` | Publisher/organization |
| `license` | `dcterms:license` | License |
| `tags[*]` | `dc:subject` | Subject tags |
| `version` | `dcterms:hasVersion` | Version |

## Security Model

### Authentication & Authorization

Blacklake implements a comprehensive security model with multiple layers:

#### OIDC/JWT Authentication
- **JWKS-based token verification** with automatic key rotation
- **Audience and issuer validation** for token integrity
- **Scope-based authorization** for fine-grained access control
- **Request ID tracking** for audit trails

#### Rate Limiting
- **Per-user rate limits** (configurable via `RATE_LIMIT_PER_USER`)
- **Per-IP rate limits** (configurable via `RATE_LIMIT_PER_IP`)
- **Global rate limits** with burst capacity
- **Automatic cleanup** of expired rate limit entries

#### Input Validation
- **Repository name validation** (alphanumeric, length limits, no path traversal)
- **Path normalization** and sanitization
- **Content-type validation** with dangerous type blocking
- **File size limits** with configurable maximums
- **Metadata schema validation** with Dublin Core compliance

#### Quota Management
- **Repository quotas**: size, file count, commit count limits
- **User quotas**: repository count, total storage limits
- **Real-time quota tracking** with usage history
- **Automatic quota enforcement** at commit and upload time

### Health & Monitoring

#### Health Endpoints
- **`/live`**: Liveness probe for container orchestration
- **`/ready`**: Readiness probe with dependency checks
- **`/metrics`**: Prometheus metrics for monitoring

#### Metrics
- **HTTP request metrics**: total requests, duration, status codes
- **Database metrics**: connection pool, query performance
- **S3 metrics**: operation counts, error rates
- **Custom metrics**: repository counts, storage usage

### Operations

#### Backup & Restore
```bash
# Database backup
pg_dump -h localhost -U blacklake blacklake > backup.sql

# S3 backup
aws s3 sync s3://blacklake s3://blacklake-backup --delete
```

#### Emergency Access
```bash
# Generate emergency token
curl -X POST http://localhost:8081/realms/master/protocol/openid-connect/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=password" \
  -d "client_id=blacklake" \
  -d "username=emergency-admin" \
  -d "password=[password]"
```

## Web UI

Blacklake includes a modern React-based web interface for managing data artifacts.

### Features
- **OIDC Authentication**: Secure login with OpenID Connect
- **Repository Management**: Create, browse, and manage repositories
- **File Operations**: Upload, download, and view files with metadata
- **RDF Preview**: View Dublin Core metadata in Turtle format
- **Search Interface**: Search across repositories with filters
- **Responsive Design**: Modern UI built with Tailwind CSS

### Quick Start
```bash
# Start the UI development server
cd ui
pnpm install
pnpm dev
```

The UI will be available at `http://localhost:5173`.

### Configuration
Copy `ui/env.example` to `ui/.env.development` and configure:
- `VITE_API_BASE_URL`: Blacklake API URL (default: http://localhost:8080)
- `VITE_OIDC_ISSUER`: OIDC provider URL (default: http://localhost:8081/realms/master)
- `VITE_OIDC_CLIENT_ID`: OIDC client ID (default: blacklake)

## Current limitations

GitHub Pages hosts documentation only. Committed `blacklake-api` currently does not compile. Local examples need a working isolated stack.

See [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md) for the current status page.

Historical week-by-week notes are kept in [CHANGELOG.md](CHANGELOG.md) and [docs/CHANGELOG.md](docs/CHANGELOG.md). Those notes are historical. They are not current status.

See [TODO.md](TODO.md) for remaining notes and later ideas. Current status is on [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md).

## Documentation

- Docs site: [https://sempervent.github.io/s3-rust-data-portal/](https://sempervent.github.io/s3-rust-data-portal/)
- **Project status**: [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md)
- **Getting started**: [docs/getting-started.md](docs/getting-started.md)
- **Upload workflow**: [docs/upload.md](docs/upload.md)
- **CLI reference**: [docs/cli.md](docs/cli.md)
- **Operations Guide**: See [docs/OPERATIONS.md](docs/OPERATIONS.md)
- **Deployment Guide**: See [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)
- **Search Documentation**: See [docs/SEARCH.md](docs/SEARCH.md)
- **Session Management**: See [docs/SESSIONS.md](docs/SESSIONS.md)
- **Image Management**: See [docs/IMAGES.md](docs/IMAGES.md)

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Intended checks: `just test` and `just clippy` currently fail to parse on this host.
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.