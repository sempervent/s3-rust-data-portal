# CLI reference

The published binary is `blacklake` (`crates/cli`). Confirm flags on your build:

```bash
cargo build -p blacklake-cli
./target/debug/blacklake --help
```

Global options:

```text
blacklake [--api-url http://localhost:8080] [--token TOKEN] [-v] <COMMAND>
```

Upload and download require a running API. The default `--api-url` is `http://localhost:8080`. Pass `--token` with a JWT the API accepts. Committed `blacklake-api` currently does not compile, so this checkout does not currently start that API.

## Upload and retrieve

`put` takes positional repository, ref, and local file, plus `--path` for the logical object key:

```text
blacklake put [OPTIONS] --path <PATH> <REPO> <REF> <LOCAL_FILE>
```

```bash
echo 'hello, artifact' > /tmp/sample.bin
./target/debug/blacklake put my-repo main /tmp/sample.bin \
  --path artifacts/sample.bin \
  --non-interactive
```

Retrieve with `get`:

```text
blacklake get [OPTIONS] <REPO> <REF> <PATH>
```

```bash
./target/debug/blacklake get my-repo main artifacts/sample.bin --out /tmp/sample.out
```

Compare SHA-256 of the local file and the retrieved file. Details: [Upload workflow](upload.md).

## Initialize artifact metadata

`init` takes a **path** (file or directory). It does not take `--name`.

```text
blacklake init [OPTIONS] <PATH>
```

```bash
./target/debug/blacklake init ./my-artifact-dir --recursive --dry-run
```

Useful flags from `blacklake init --help`: `--namespace`, `--label`, `--meta`, `--class`, `--owner`, `--set`, `--overwrite`, `--dry-run`.

## Repositories

```bash
./target/debug/blacklake repo create my-repo
./target/debug/blacklake repo list
```

`repo create` takes a repository name only. There is no `--description` flag.

## Search

Search is scoped to one repository:

```text
blacklake search [OPTIONS] <REPO>
```

```bash
./target/debug/blacklake search my-repo --q "sample" --limit 10
```

Filters include `--file-type`, `--org`, `--tag`, `--from`, `--to`, `--json`.

## Other commands

These subcommands exist on the current CLI. Run `blacklake <command> --help` before scripting:

| Command | Role |
| --- | --- |
| `add` | Stage a local path |
| `rm` / `mv` / `cp` | Remove, move, or copy a path |
| `ls` | List files in a repository |
| `show` | Show file information |
| `meta edit` | Edit metadata for a file |
| `rdf get` | Fetch RDF for an artifact |
| `commit -m` | Commit staged changes |
| `log` / `status` / `info` / `diff` | History and status |
| `branch` / `tag` | Branch and tag operations |
| `completions` | Shell completions |

On a rebuilt `blacklake-cli` from this checkout, `blacklake branch --help` prints usage (`Usage: blacklake branch [OPTIONS] [REPO] [NAME]`) and exits 0. Confirm flags with `--help` on your build before scripting.

## What this CLI does not provide

The current binary has no `upload`, `download`, `auth login`, `hooks`, or `export`/`import` commands. Older pages that show `blacklake-cli init --name` or `blacklake upload` do not match `crates/cli/src/main.rs`.

## Health of a local API

The API process registers `GET /live` and `GET /ready`. Compose healthchecks that call `GET /health` do not match those routes. Those endpoints are intended checks only when a working isolated stack is running. Committed `blacklake-api` currently does not compile.

## Related

- [Getting started](getting-started.md)
- [Upload workflow](upload.md)
- [Local testing](local_testing.md)
