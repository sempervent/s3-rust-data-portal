# Blacklake (Rust data portal)

**Repository:** [`sempervent/s3-rust-data-portal`](https://github.com/sempervent/s3-rust-data-portal) — versioned ML artifacts on S3-compatible storage with Postgres JSONB metadata and search.

This is **not** the Python [Blacklake](https://sempervent.github.io/blacklake/) dataset tool. Same problem domain (versioned artifacts), different codebase and CLI.

| | Python Blacklake | This Rust portal |
| --- | --- | --- |
| Repo | `sempervent/blacklake` | `sempervent/s3-rust-data-portal` |
| Stack | Python, JSON-LD, Solr | Rust Axum, JSONB, optional Solr |
| Docs | [sempervent.github.io/blacklake/](https://sempervent.github.io/blacklake/) | This site |

## Upload a dataset (first task)

Start with **[Upload workflow](upload.md)** — isolated local Compose, `blacklake` CLI, and verification without production credentials.

## What this site covers

- **[Getting started](getting-started.md)** — concepts and local stack (verify commands against your checkout).
- **[CLI](cli.md)** — `blacklake` / `blacklake-cli` commands (see `cargo run -p blacklake-cli -- --help`).
- **[Architecture](architecture.md)** — API, storage, jobs.
- **[Project status](PROJECT_STATUS.md)** — implementation notes and changelog pointers (not a marketing readiness claim).

## Deployment boundaries

Running the full API, UI, Solr, and object storage locally requires Docker resources and configured secrets. **GitHub Pages carries documentation only.** Do not expose homelab endpoints or real tenant data in these pages.

## Parent index

[sempervent.github.io — Projects](https://sempervent.github.io/projects/#s3-rust-data-portal)