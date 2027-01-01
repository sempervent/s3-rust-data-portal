# Getting started

This repository is the Rust Blacklake data portal (`sempervent/s3-rust-data-portal`). It is a different codebase from [Python Blacklake](https://sempervent.github.io/blacklake/).

GitHub Pages hosts documentation only. Committed `blacklake-api` currently does not compile. Upload and retrieve need a local API, object storage, and a JWT.

Start with the [Upload workflow](upload.md) if you already have a checkout and want the CLI shape first.

## Prerequisites

- Git
- Docker and Docker Compose
- Rust, to build `blacklake` from `crates/cli`

## Clone

```bash
git clone https://github.com/sempervent/s3-rust-data-portal.git
cd s3-rust-data-portal
```

## Build the CLI

```bash
cargo build -p blacklake-cli
./target/debug/blacklake --help
./target/debug/blacklake put --help
./target/debug/blacklake get --help
./target/debug/blacklake init --help
```

The binary name is `blacklake`. Help text is the source of truth when a page and `--help` disagree.

## Local stack

Committed `blacklake-api` currently does not compile. Compose `api` in `docker-compose.simple.yml` builds `Dockerfile.api`, which runs `cargo build --release --bin api`. That image build currently fails, so `docker compose -f docker-compose.simple.yml up -d api` currently fails. The commands below are intended local-stack steps. They are not evidence that the committed API currently starts.

The simple Compose file is intended to start Postgres, MinIO, Redis, Keycloak, Solr, and the API:

```bash
# Intended: start dependencies. These services do not build `blacklake-api`.
docker compose -f docker-compose.simple.yml up -d db minio redis keycloak solr
docker compose -f docker-compose.simple.yml run --rm migrations

# Intended: start the API. Currently fails because committed `blacklake-api` does not compile.
docker compose -f docker-compose.simple.yml up -d api
```

The API is intended to listen on port 8080 by default. Liveness is `GET /live`. Readiness is `GET /ready`. This process does not register `GET /health`.

`/live` is an intended check only when a working isolated stack is running. These curls are not current verification that the committed API is up:

```bash
# Intended liveness and readiness checks, only when a working isolated stack is running.
curl -sf http://localhost:8080/live
curl -sf http://localhost:8080/ready
```

The Compose `api` healthcheck still calls `/health`. If a working isolated stack is running and that check stays unhealthy while `/live` succeeds, use the process logs and `/live` rather than the Compose health field.

A full stack also needs migrations that match the running schema. See [Local testing](local_testing.md).

## First repository and artifact

These steps need a working isolated stack and a JWT the API accepts. Committed `blacklake-api` currently does not compile, so they are not current proof that upload currently succeeds on this checkout.

Create a repository, then upload one file. Replace `TOKEN` with a JWT the API accepts.

```bash
./target/debug/blacklake --token "$TOKEN" repo create my-first-repo

echo 'hello, artifact' > /tmp/sample.bin
./target/debug/blacklake --token "$TOKEN" put my-first-repo main /tmp/sample.bin \
  --path artifacts/sample.bin \
  --non-interactive

./target/debug/blacklake --token "$TOKEN" get my-first-repo main artifacts/sample.bin \
  --out /tmp/sample.out

shasum -a 256 /tmp/sample.bin /tmp/sample.out
```

Search that repository:

```bash
./target/debug/blacklake --token "$TOKEN" search my-first-repo --q sample --limit 10
```

Initialize local artifact metadata (path argument, not `--name`):

```bash
./target/debug/blacklake init ./my-artifact-dir --recursive --dry-run
```

## Authentication

Pass a JWT with `--token`. There is no `blacklake auth login` command.

OIDC/Keycloak settings live in the Compose environment (`OIDC_ISSUER`, `OIDC_AUDIENCE`). Do not put production tokens or tenant data in documentation examples.

## Commands that are not in this CLI

These names appear in older drafts and do not match the current binary:

- `blacklake upload` / `blacklake download`
- `blacklake-cli init --name`
- `blacklake search "query"` without a repository argument
- `blacklake repo create NAME --description`

Use [CLI reference](cli.md) and `blacklake --help`.

## Next

- [Upload workflow](upload.md)
- [CLI reference](cli.md)
- [Local testing](local_testing.md)
- [Architecture](architecture.md)
