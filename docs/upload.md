# Upload workflow

Upload artifacts with the **`blacklake`** CLI (`crates/cli`, binary name `blacklake`). Positional arguments follow `main.rs` — always confirm on your build:

```bash
cargo build -p blacklake-cli
./target/debug/blacklake put --help
./target/debug/blacklake init --help
```

## `put` (positional repo, ref, local file)

```text
blacklake put <REPO> <REF> <LOCAL_FILE> --path <logical/path> [flags]
```

Example shape (replace names with your dev API and repository):

```bash
echo 'hello, artifact' > /tmp/sample.bin
./target/debug/blacklake put my-repo main /tmp/sample.bin \
  --path artifacts/sample.bin \
  --non-interactive
```

Download with:

```bash
./target/debug/blacklake get my-repo main artifacts/sample.bin --out /tmp/sample.out
```

Compare checksums of `/tmp/sample.bin` and `/tmp/sample.out` locally.

## `init` (path-based ingest)

`init` takes a **path** argument (file or directory), not `--name`:

```bash
./target/debug/blacklake init ./my-artifact-dir --recursive --dry-run
```

Use `--dry-run` first; see `init` flags in `--help` for namespace, labels, and metadata.

## Boundaries

This page documents CLI shape from source. A full upload round trip requires a running API and credentials from your Compose profile ([Local testing](local_testing.md)). Committed `blacklake-api` currently does not compile, so this checkout does not currently start that API. Do not run against production tenants from documentation examples.

## Related

- [CLI reference](cli.md)
- [Python Blacklake](https://sempervent.github.io/blacklake/) — different tool