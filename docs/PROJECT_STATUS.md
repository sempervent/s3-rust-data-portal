# Project status

Current status: GitHub Pages hosts documentation only. Committed `blacklake-api` currently does not compile. Local examples need a working isolated stack.

## What is true now

- This site is documentation for [`sempervent/s3-rust-data-portal`](https://github.com/sempervent/s3-rust-data-portal). GitHub Pages carries docs only.
- The CLI binary name is `blacklake`. Upload and retrieve use `put` and `get`. See [Upload workflow](upload.md) and [CLI reference](cli.md).
- Committed API routes use `/v1/...` as registered in `crates/api/src/main.rs`. See [Repository overview](repository-overview.md).
- Local upload, search, and retrieve examples require a working isolated Compose stack, object storage, Postgres, and a JWT the API accepts.

## Current limitations

- Committed `blacklake-api` does not compile. Do not treat HTTP examples as evidence of a running committed API.
- Historical notes describe intended features, Compose files, Kubernetes manifests, and Helm charts. Those files are not a production deployment record.
- Do not expose homelab endpoints or real tenant data in these pages.

## Where the history lives

Week-by-week and phase implementation notes are historical. They are kept under Development:

- [Changelog](CHANGELOG.md)
- [Implementation summary](IMPLEMENTATION_SUMMARY.md)

Those pages are not a current operations status.

## Related

- [Documentation index](documentation.md)
- [Getting started](getting-started.md)
- [Architecture](architecture.md)
