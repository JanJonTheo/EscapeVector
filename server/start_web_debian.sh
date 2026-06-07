#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8788}"
WEB_ROOT="${WEB_ROOT:-/home/valk/escape-vector-web/current}"
PYTHON_BIN="${PYTHON_BIN:-python3}"
TLS_CERT="${TLS_CERT:-}"
TLS_KEY="${TLS_KEY:-}"

if [ ! -d "$WEB_ROOT" ]; then
  echo "Web root does not exist: $WEB_ROOT" >&2
  exit 1
fi

if [ ! -f "$WEB_ROOT/index.html" ]; then
  echo "Web root has no index.html: $WEB_ROOT" >&2
  exit 1
fi

ARGS=(
  "$SCRIPT_DIR/web_static_server.py"
  --host "$HOST"
  --port "$PORT"
  --root "$WEB_ROOT"
)

if [ -n "$TLS_CERT" ] || [ -n "$TLS_KEY" ]; then
  if [ -z "$TLS_CERT" ] || [ -z "$TLS_KEY" ]; then
    echo "TLS_CERT and TLS_KEY must be set together." >&2
    exit 1
  fi
  if [ ! -f "$TLS_CERT" ]; then
    echo "TLS certificate does not exist: $TLS_CERT" >&2
    exit 1
  fi
  if [ ! -f "$TLS_KEY" ]; then
    echo "TLS private key does not exist: $TLS_KEY" >&2
    exit 1
  fi
  ARGS+=(--certfile "$TLS_CERT" --keyfile "$TLS_KEY")
fi

exec "$PYTHON_BIN" "${ARGS[@]}"
