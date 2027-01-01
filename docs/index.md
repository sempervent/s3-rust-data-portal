# Blacklake (Rust data portal)

**Repository:** [`sempervent/s3-rust-data-portal`](https://github.com/sempervent/s3-rust-data-portal) — versioned ML artifacts on S3-compatible storage with Postgres JSONB metadata and search.

This is **not** the Python [Blacklake](https://sempervent.github.io/blacklake/) dataset tool. Same problem domain (versioned artifacts), different codebase and CLI.

Python Blacklake
:   Repo: `sempervent/blacklake`
:   Stack: Python, JSON-LD, Solr
:   Docs: [sempervent.github.io/blacklake/](https://sempervent.github.io/blacklake/)

This Rust portal
:   Repo: `sempervent/s3-rust-data-portal`
:   Stack: Rust Axum, JSONB, optional Solr
:   Docs: This site

## Upload a dataset (first task)

Start with **[Upload workflow](upload.md)** — isolated local Compose, `blacklake` CLI, and verification without production credentials.

## What this site covers

- **[Getting started](getting-started.md)** — clone and build `blacklake`. Committed `blacklake-api` currently does not compile, so starting the committed local API currently fails.
- **[CLI](cli.md)** — `blacklake` commands from `crates/cli` (`cargo build -p blacklake-cli`).
- **[Architecture](architecture.md)** — API, storage, jobs.
- **[Project status](PROJECT_STATUS.md)** — current limitations. Historical week-by-week notes are in the [Changelog](CHANGELOG.md).

## Deployment boundaries

Running the full API, UI, Solr, and object storage locally requires Docker resources and configured secrets. **GitHub Pages carries documentation only.** Do not expose homelab endpoints or real tenant data in these pages.

## Parent index

[sempervent.github.io — Projects](https://sempervent.github.io/projects/#s3-rust-data-portal)