# Repository and crate overview

This page describes the `sempervent/s3-rust-data-portal` workspace: crates, binaries, and the HTTP routes registered in `crates/api`. It is not the documentation home. Use [Documentation index](documentation.md) for the site map, or [Blacklake (Rust data portal)](index.md) for product identity.

GitHub Pages publishes docs only. Local HTTP examples need a working isolated stack. The committed `blacklake-api` crate currently does not compile.

## Workspace crates

`Cargo.toml` lists these workspace members:

| Crate | Role |
| --- | --- |
| `api` | Axum HTTP server (`blacklake-api`) |
| `core` | Domain types, schemas, and request bodies |
| `index` | PostgreSQL access |
| `storage` | S3-compatible storage and presigned URLs |
| `modelx` | ONNX/PyTorch metadata sniffers |
| `cli` | `blacklake` command-line interface |
| `connectors` | Connector integration |

Build the CLI with `cargo build -p blacklake-cli`. The binary name is `blacklake`.

## CLI entry points

Upload and retrieve of repository objects use `put` and `get`. `init` takes a path. Confirm flags on your build:

```bash
cargo build -p blacklake-cli
./target/debug/blacklake --help
./target/debug/blacklake put --help
./target/debug/blacklake get --help
./target/debug/blacklake init --help
```

```bash
./target/debug/blacklake repo create my-repo
echo "Hello, BlackLake!" > /tmp/hello.txt
./target/debug/blacklake --token "$TOKEN" put my-repo main /tmp/hello.txt \
  --path data/hello.txt \
  --non-interactive
./target/debug/blacklake --token "$TOKEN" get my-repo main data/hello.txt --out /tmp/hello.out
```

`repo create` takes a repository name only. Details: [CLI reference](cli.md) and [Upload workflow](upload.md).

### `init` metadata files

Dry-run `blacklake init ./my-project --recursive --dry-run` currently prints YAML sidecar names and writes no files. That is the documented preview path:

```bash
./target/debug/blacklake init ./my-project --recursive --dry-run
```

Observed dry-run names for a directory:

- `.bl/_artifact.metadata.yaml`
- `.bl/*.metadata.yaml`
- `.bl/policy.yaml`
- `.bl/authorization.yaml`
- `.bl/README.md`
- `.bl/.gitignore`
- `.bl/provenance.yaml`

Write-mode `blacklake init ./my-project --recursive` currently creates a different `.bl/` layout, then fails. Observed leftover files after that failure:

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

The process then exits with permission denied. Write-mode init currently stops at that leftover layout. The generated `.bl/config.toml` still names `blacklake-cli hooks ...` even though the current CLI has no `hooks` subcommand.

## Current HTTP routes

Routes below are registered in committed `crates/api`. Paths use `/v1`, not `/api/v1`. Calls need a JWT except `/live`, `/ready`, and `/metrics`.

### Health

- `GET /live`
- `GET /ready`
- `GET /metrics`

### Repositories and objects

- `POST /v1/repos` — create. Body: `{"name":"<REPO>"}` (`CreateRepoRequest`)
- `GET /v1/repos` — list
- `POST /v1/repos/<REPO>/upload-init` — body: `path`, `size`, optional `media_type`
- `POST /v1/repos/<REPO>/commit` — body: `ref`, `message`, `changes`, `expected_parent`
- `GET /v1/repos/<REPO>/tree/<REF>`
- `GET /v1/repos/<REPO>/blob/<REF>/<PATH>`
- `GET /v1/repos/<REPO>/rdf/<REF>/<PATH>`
- `GET /v1/repos/<REPO>/search`

There is no `GET /v1/repos/<REPO>` route in `main.rs`. OpenAPI text that lists that path is not registered on the router. There is no `POST /v1/repos/<REPO>/upload` route.

### Search

- CLI and `main.rs`: `GET /v1/repos/<REPO>/search`. The CLI maps `--q` to the query parameter `query`.
- Solr module: `GET /v1/search` (and `/v1/search/suggest`, `/v1/search/schema`, `/v1/search/status`, `/v1/search/reindex`)

Older pages used `GET /api/v1/search`. That path is not the current CLI contract.

### Example curl

These examples need a running API. They do not prove the committed API binary currently builds.

```bash
curl -X POST http://localhost:8080/v1/repos \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name": "my-repo"}'

curl -X GET http://localhost:8080/v1/repos \
  -H "Authorization: Bearer $JWT_TOKEN"

curl -X POST http://localhost:8080/v1/repos/my-repo/upload-init \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"path":"data/hello.txt","size":18,"media_type":"text/plain"}'

curl -X GET "http://localhost:8080/v1/repos/my-repo/search?query=hello&limit=10" \
  -H "Authorization: Bearer $JWT_TOKEN"

curl -X GET http://localhost:8080/v1/repos/my-repo/tree/main \
  -H "Authorization: Bearer $JWT_TOKEN"
```

After `upload-init`, `PUT` the file to the returned `upload_url`, then `POST /v1/repos/my-repo/commit`. Prefer `blacklake put` for that sequence.

## Related

- [Documentation index](documentation.md)
- [Getting started](getting-started.md)
- [Project status](PROJECT_STATUS.md)
- [Source repository](https://github.com/sempervent/s3-rust-data-portal)
