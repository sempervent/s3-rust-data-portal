# Documentation index

This page is the site map for the Rust data portal docs. It is not the product home. Start at [Blacklake (Rust data portal)](index.md) for identity, or go straight to a task below.

GitHub Pages hosts this documentation only. Upload, search, and retrieve need a working local API and credentials. The committed `blacklake-api` crate currently does not compile, so treat HTTP examples as the route contract in `crates/api`, not as proof of a running service.

## How to use this site

1. Confirm this repository is `sempervent/s3-rust-data-portal`, not [Python Blacklake](https://sempervent.github.io/blacklake/).
2. Follow [Getting started](getting-started.md) to clone and build `blacklake`. Starting the committed API currently fails because `blacklake-api` does not compile.
3. Use [Upload workflow](upload.md) for the current `put` / `get` / `init` CLI shape.
4. Confirm every flag with `blacklake --help` on your build. CLI help wins when a page disagrees.

## Task pages

- **[Getting started](getting-started.md)** — clone and build the CLI. Starting the committed API currently fails.
- **[Upload workflow](upload.md)** — upload and retrieve one artifact with `blacklake put` and `blacklake get`.
- **[CLI reference](cli.md)** — current `blacklake` commands.
- **[Search](SEARCH.md)** — `blacklake search <REPO> --q`.
- **[Local testing](local_testing.md)** — Compose, migrations, and local checks.
- **[Repository overview](repository-overview.md)** — workspace crates and current `/v1` HTTP routes.
- **[Architecture](architecture.md)** — API, storage, and jobs.
- **[Project status](PROJECT_STATUS.md)** — current limitations. Not a readiness claim.
- **[Changelog](CHANGELOG.md)** — historical week-by-week implementation notes.

## Current HTTP routes

Committed routes in `crates/api/src/main.rs` use `/v1/...`. Older drafts used `/api/v1/...`. Those older paths are not the current contract.

Examples below assume a local API at `http://localhost:8080` and a JWT the API accepts. Replace `$JWT_TOKEN`. These calls require a working isolated stack.

```bash
# Create a repository. CreateRepoRequest accepts only "name".
curl -X POST http://localhost:8080/v1/repos \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name": "my-repo"}'

# List repositories
curl -X GET http://localhost:8080/v1/repos \
  -H "Authorization: Bearer $JWT_TOKEN"
```

Upload is not a single multipart `POST .../upload`. The CLI `put` path is:

1. `POST /v1/repos/<REPO>/upload-init` with JSON `path`, `size`, and optional `media_type`
2. `PUT` the file bytes to the returned presigned `upload_url`
3. `POST /v1/repos/<REPO>/commit` with `ref`, `message`, `changes`, and `expected_parent`

```bash
# Initialize an upload
curl -X POST http://localhost:8080/v1/repos/my-repo/upload-init \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"path":"data/hello.txt","size":18,"media_type":"text/plain"}'

# Search one repository. The CLI sends --q as the query parameter "query".
curl -X GET "http://localhost:8080/v1/repos/my-repo/search?query=hello&limit=10" \
  -H "Authorization: Bearer $JWT_TOKEN"

# Fetch blob metadata and a download URL
curl -X GET http://localhost:8080/v1/repos/my-repo/blob/main/data/hello.txt \
  -H "Authorization: Bearer $JWT_TOKEN"
```

There is no committed `POST /v1/repos/<REPO>/upload` route. Prefer [Upload workflow](upload.md) and the CLI unless you are matching the handlers above.

Solr search also registers `GET /v1/search`. The CLI search command calls `GET /v1/repos/<REPO>/search`. See [Search](SEARCH.md).

## Health

The API process registers `GET /live` and `GET /ready`. These curls are intended checks only when a working isolated stack is running. Committed `blacklake-api` currently does not compile, so they are not current verification of a working committed stack.

```bash
# Intended checks, only when a working isolated stack is running
curl -sf http://localhost:8080/live
curl -sf http://localhost:8080/ready
```

## Boundaries

- Do not put production tokens, tenant names, or homelab hostnames in examples.
- Compose files, Kubernetes manifests, and Helm charts in the repository are deployment artifacts. They are not evidence that a production deployment is running.
- Historical week-by-week notes live under Development: [Changelog](CHANGELOG.md) and [Implementation summary](IMPLEMENTATION_SUMMARY.md).

## Edit and source

- Source: [`sempervent/s3-rust-data-portal`](https://github.com/sempervent/s3-rust-data-portal)
- Issues: [GitHub Issues](https://github.com/sempervent/s3-rust-data-portal/issues)
- Discussions are not enabled. Use Issues.
