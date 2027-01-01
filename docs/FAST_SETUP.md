# BlackLake Fast Setup Guide

This guide provides a quick setup for the BlackLake data platform with optimized build configurations.

## Prerequisites

- Rust 1.70+
- Docker and Docker Compose
- `just` command runner (optional, for dev commands)

## Quick Start

Committed `blacklake-api` currently does not compile. A workspace release build currently fails. Start with the CLI build. See [Getting started](getting-started.md) and [Project status](PROJECT_STATUS.md).

### 1. Clone and Build

```bash
git clone https://github.com/sempervent/s3-rust-data-portal.git
cd s3-rust-data-portal

# Build the CLI
cargo build -p blacklake-cli
./target/debug/blacklake --help
```

An intended workspace release build is:

```bash
# Intended workspace release build. Currently fails because committed `blacklake-api` does not compile.
cargo build --workspace --release

# Intended workspace tests. Currently fail for the same compile limitation.
cargo test --workspace
```

### 2. Start Services

These Compose commands are setup notes. HTTP examples need a working isolated stack. The committed API crate currently does not compile. This host's `just --list` currently fails with `unknown setting DATABASE_URL`.

```bash
# Start Compose services
docker-compose up -d

# Intended just recipe. Currently fails to parse.
just up-dev
```

### 3. Verify Setup

Liveness and readiness checks assume a running local API. They are not evidence that the committed API currently builds.

```bash
# Check Compose service status
docker-compose ps

# Intended API health check, when a local stack is running
curl http://localhost:8080/live

# Intended readiness check, when a local stack is running
curl http://localhost:8080/ready
```

## Optimized Build Configuration

### **Cargo.toml Optimizations**

```toml
[profile.release]
opt-level = 3
lto = true
codegen-units = 1
panic = "abort"
strip = true
```

### **Docker Build Optimizations**

The image build below is an intended API image recipe. It currently fails because committed `blacklake-api` does not compile, matching the Quick Start compile limitation on this page. Compose `api` currently fails to build for the same reason.

```dockerfile
# Intended multi-stage API image. Currently fails because committed `blacklake-api` does not compile.
FROM rust:1.70-slim as builder
WORKDIR /app
COPY . .
RUN cargo build --release

FROM debian:bookworm-slim
COPY --from=builder /app/target/release/blacklake-api /usr/local/bin/
CMD ["blacklake-api"]
```

### **Environment Variables**

```bash
# Performance optimizations
RUST_LOG=info
RUST_BACKTRACE=1
DATABASE_POOL_SIZE=20
REDIS_POOL_SIZE=10
CACHE_TTL=3600
```

## Development Workflow

### **Using Just Commands**

These are intended just recipes. This host's `just --list` currently fails with `unknown setting DATABASE_URL`. `just clean-build` is not defined in the current justfile.

```bash
# Intended: show available commands. Currently fails to parse.
just --list

# Intended: start development environment
just up-dev

# Intended: run tests
just test

# Intended: build optimized release
just build-release

# Intended: clean and rebuild
just clean-build
```

### **Hot Reload Development**

These are intended just recipes. This host's `just` currently fails to parse the justfile (`unknown setting DATABASE_URL`).

```bash
# Intended: start with hot reload. Currently fails to parse.
just dev

# Intended: watch for changes. Currently fails to parse.
just watch

# Intended: run specific tests. Currently fail to parse.
just test-unit
just test-integration
```

## Performance Tuning

### **Database Optimization**

```bash
# Set database connection pool size
export DATABASE_POOL_SIZE=20

# Enable query logging
export DATABASE_LOG_QUERIES=true

# Set connection timeout
export DATABASE_TIMEOUT=30s
```

### **Redis Configuration**

```bash
# Set Redis pool size
export REDIS_POOL_SIZE=10

# Set cache TTL
export CACHE_TTL=3600

# Enable Redis clustering
export REDIS_CLUSTER=true
```

### **S3 Storage Optimization**

```bash
# Set S3 connection pool size
export S3_POOL_SIZE=5

# Enable S3 multipart uploads
export S3_MULTIPART_THRESHOLD=100MB

# Set S3 timeout
export S3_TIMEOUT=60s
```

## Monitoring Setup

### **Prometheus Configuration**

```yaml
# prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'blacklake-api'
    static_configs:
      - targets: ['api:8080']
```

### **Grafana Dashboards**

```bash
# Import dashboards
curl -X POST http://localhost:3000/api/dashboards/db \
  -H "Content-Type: application/json" \
  -d @docs/grafana/dashboards/system-overview.json
```

## Troubleshooting

### **Common Issues**

1. **Build Failures**

   Committed `blacklake-api` currently does not compile, so a workspace rebuild currently fails. Build the CLI with `cargo build -p blacklake-cli`.

   ```bash
   # Intended workspace rebuild. Currently fails because committed `blacklake-api` does not compile.
   cargo clean
   cargo build --workspace
   ```

2. **Database Connection Issues**
   ```bash
   # Check database status
   docker-compose logs db
   
   # Reset database
   docker-compose down -v
   docker-compose up -d db
   ```

3. **Storage Issues**
   ```bash
   # Check MinIO status
   docker-compose logs minio
   
   # Reset storage
   docker-compose down -v
   docker-compose up -d minio
   ```

### **Performance Issues**

1. **Slow API Responses**
   - Check database connection pool
   - Verify Redis connectivity
   - Monitor memory usage

2. **High Memory Usage**
   - Reduce connection pool sizes
   - Enable garbage collection
   - Monitor for memory leaks

3. **Database Performance**
   - Check query performance
   - Verify indexes
   - Monitor connection pool

## Production Deployment

These commands are intended deployment notes. They currently cannot start the committed API, because `blacklake-api` does not compile.

### **Docker Compose Production**

```bash
# Intended production deployment. Currently fails because committed `blacklake-api` does not compile.
docker-compose -f docker-compose.prod.yml up -d

# With custom configuration
BLACKLAKE_DOMAIN=blacklake.example.com docker-compose -f docker-compose.prod.yml up -d
```

### **Kubernetes Deployment**

```bash
# Deploy to Kubernetes
kubectl apply -f k8s/

# With Helm
helm install blacklake ./helm/blacklake -f helm/blacklake/values.yaml
```

## Additional Resources

- [Local Testing Guide](local_testing.md)
- [Migration Setup](MIGRATION_SETUP.md)
- [CLI Documentation](cli.md)
- [Project Status](PROJECT_STATUS.md)
- [Implementation Summary](IMPLEMENTATION_SUMMARY.md)

## Support

- **Documentation**: [Documentation Home](index.md)
- **Issues**: [GitHub Issues](https://github.com/sempervent/s3-rust-data-portal/issues)
- **Discussions**: GitHub Discussions are not enabled on this repository. Use [GitHub Issues](https://github.com/sempervent/s3-rust-data-portal/issues) instead.