#!/usr/bin/env bash
# Disposable local API stack: upload + retrieve one artifact; record SHA-256 evidence.
# Uses docker-compose.simple.yml only — no production endpoints.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

EVIDENCE_DIR="${EVIDENCE_DIR:-$ROOT/../sempervent.github.io/consolidatio/a09-rust-blacklake}"
COMPOSE_FILE="${COMPOSE_FILE:-docker-compose.simple.yml}"
REPO_NAME="${REPO_NAME:-a09-disposable}"
REF_NAME="${REF_NAME:-main}"
LOGICAL_PATH="${LOGICAL_PATH:-artifacts/a09-sample.bin}"
JWT_SECRET="${JWT_SECRET:-your-jwt-secret-key}"
API_BASE="${API_BASE:-http://localhost:8080}"

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
WORKDIR="$(mktemp -d)"
INPUT="$WORKDIR/sample.bin"
OUTPUT="$WORKDIR/sample.out"
EVIDENCE_FILE="$EVIDENCE_DIR/roundtrip-checksums-${STAMP}.txt"

cleanup() {
  if [[ "${KEEP_STACK:-0}" != "1" ]]; then
  docker compose -f "$COMPOSE_FILE" down -v --remove-orphans >/dev/null 2>&1 || true
  fi
  rm -rf "$WORKDIR"
}
trap cleanup EXIT

mkdir -p "$EVIDENCE_DIR"
printf 'A09 disposable round-trip evidence — %s\n' "$STAMP" >"$EVIDENCE_FILE"
printf 'compose: %s\nrepo: %s ref: %s path: %s\n\n' "$COMPOSE_FILE" "$REPO_NAME" "$REF_NAME" "$LOGICAL_PATH" >>"$EVIDENCE_FILE"

echo "hello, a09 disposable $(date -u +%s)" >"$INPUT"
INPUT_SHA="$(shasum -a 256 "$INPUT" | awk '{print $1}')"
printf 'input_sha256=%s\n' "$INPUT_SHA" >>"$EVIDENCE_FILE"

if [[ "${SKIP_COMPOSE:-0}" == "1" ]]; then
  echo "SKIP_COMPOSE=1 — using existing API at $API_BASE" | tee -a "$EVIDENCE_FILE"
else
  echo "Starting disposable stack…" | tee -a "$EVIDENCE_FILE"
  docker compose -f "$COMPOSE_FILE" up -d db minio redis keycloak solr
  docker compose -f "$COMPOSE_FILE" run --rm migrations
  docker compose -f "$COMPOSE_FILE" up -d api --build
  for _ in $(seq 1 60); do
    if curl -sf "$API_BASE/health" >/dev/null 2>&1; then
      break
    fi
    sleep 5
  done
  curl -sf "$API_BASE/health" >>"$EVIDENCE_FILE" || { echo "API health failed" >>"$EVIDENCE_FILE"; exit 1; }
fi

mint_token() {
  python3 - <<'PY'
import json, os, time
import hmac, hashlib, base64

def b64url(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()

secret = os.environ["JWT_SECRET"].encode()
header = b64url(json.dumps({"alg": "HS256", "typ": "JWT"}, separators=(",", ":")).encode())
now = int(time.time())
payload = {
    "sub": "a09-disposable",
    "email": "a09-disposable@example.com",
    "email_verified": True,
    "name": "A09 Disposable",
    "iat": now,
    "exp": now + 3600,
}
payload_b = b64url(json.dumps(payload, separators=(",", ":")).encode())
signing_input = f"{header}.{payload_b}".encode()
sig = b64url(hmac.new(secret, signing_input, hashlib.sha256).digest())
print(f"{header}.{payload_b}.{sig}")
PY
}

export JWT_SECRET
export BLACKLAKE_TOKEN
BLACKLAKE_TOKEN="$(mint_token)"
export BLACKLAKE_TOKEN
printf 'blacklake_token_issued=ok\n' >>"$EVIDENCE_FILE"

curl -sf -X POST "$API_BASE/v1/repos" \
  -H "Authorization: Bearer $BLACKLAKE_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"name\":\"$REPO_NAME\"}" >>"$EVIDENCE_FILE" 2>&1 || true
printf '\n' >>"$EVIDENCE_FILE"

CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-4}"
export CARGO_BUILD_JOBS
cargo build -p blacklake-cli -q

CLI=(./target/debug/blacklake --api-url "$API_BASE" --token "$BLACKLAKE_TOKEN")

"${CLI[@]}" put "$REPO_NAME" "$REF_NAME" "$INPUT" \
  --path "$LOGICAL_PATH" --non-interactive >>"$EVIDENCE_FILE" 2>&1

"${CLI[@]}" get "$REPO_NAME" "$REF_NAME" "$LOGICAL_PATH" \
  --out "$OUTPUT" >>"$EVIDENCE_FILE" 2>&1

OUTPUT_SHA="$(shasum -a 256 "$OUTPUT" | awk '{print $1}')"
printf 'output_sha256=%s\n' "$OUTPUT_SHA" >>"$EVIDENCE_FILE"

if [[ "$INPUT_SHA" == "$OUTPUT_SHA" ]]; then
  printf 'verdict=PASS checksums_match\n' >>"$EVIDENCE_FILE"
  echo "PASS: checksums match — evidence at $EVIDENCE_FILE"
else
  printf 'verdict=FAIL checksums_mismatch\n' >>"$EVIDENCE_FILE"
  echo "FAIL: checksum mismatch" >&2
  exit 1
fi