# Search in BlackLake

Search one repository with the current `blacklake` CLI. Confirm flags on your build:

```bash
blacklake search --help
```

```text
blacklake search [OPTIONS] <REPO>
```

A repository argument is required. The query flag is `--q`, not `--query`.

## Current CLI

```bash
blacklake search my-repo --q "sample" --limit 10
blacklake search my-repo --file-type text/csv --org MyLab --tag training
blacklake search my-repo --from 2024-01-01 --to 2024-12-31 --json
blacklake search my-repo --q sample --sort path --fields path,size,description
```

Filters from `blacklake search --help`:

- `--file-type`
- `--org`
- `--tag`
- `--from`
- `--to`
- `--q`
- `--limit`
- `--sort` (`path`, `size`, `creation_dt`, `file_type`, `org_lab`)
- `--fields`
- `--json`

The CLI calls `GET /v1/repos/<REPO>/search` on the API. Search needs a running API. Committed `blacklake-api` currently does not compile, so this checkout does not currently start that API. See [CLI reference](cli.md) and [Getting started](getting-started.md).

## Commands the current CLI does not provide

These forms appear in older drafts. They do not match `blacklake search --help` or `blacklake --help`. Treat them as obsolete:

- `blacklake search "machine learning"` with no repository argument
- `blacklake search --query ...`
- Solr-style operators as CLI syntax (`AND` / `OR` phrase queries, wildcards, field queries)
- `--type`, `--size`, `--created`, `--facets`, `--semantic`, `--hybrid`
- `--suggest`, `--save`, `--list-saved`, `--saved`, `--share`, `--make-public`
- `--reindex`, `--reindex-all`, `--status`, `--optimize`, `--health`, `--stats`, `--monitor`
- `blacklake config set ...`

There is no `blacklake config` subcommand.

## API notes

Older pages used `GET /api/v1/search`. The current API search route used by the CLI is:

```http
GET /v1/repos/<REPO>/search
```

This page documents the current CLI contract. It does not claim Solr facets, saved searches, or semantic ranking on that route.
