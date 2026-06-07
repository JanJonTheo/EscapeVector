#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8787}"
WORKERS="${WORKERS:-1}"
THREADS="${THREADS:-50}"
TLS_CERT="${TLS_CERT:-}"
TLS_KEY="${TLS_KEY:-}"
PYTHON="$SCRIPT_DIR/.venv/bin/python"
GUNICORN="$SCRIPT_DIR/.venv/bin/gunicorn"

if [[ ! -x "$PYTHON" || ! -x "$GUNICORN" ]]; then
	echo "Relay virtual environment is missing. Run ./install_relay_debian.sh first." >&2
	exit 1
fi

ARGS=(
	--workers "$WORKERS"
	--threads "$THREADS"
	--bind "$HOST:$PORT"
)

SCHEME="ws"
if [[ -n "$TLS_CERT" || -n "$TLS_KEY" ]]; then
	if [[ -z "$TLS_CERT" || -z "$TLS_KEY" ]]; then
		echo "TLS_CERT and TLS_KEY must be set together." >&2
		exit 1
	fi
	if [[ ! -f "$TLS_CERT" ]]; then
		echo "TLS certificate does not exist: $TLS_CERT" >&2
		exit 1
	fi
	if [[ ! -f "$TLS_KEY" ]]; then
		echo "TLS private key does not exist: $TLS_KEY" >&2
		exit 1
	fi
	ARGS+=(--certfile "$TLS_CERT" --keyfile "$TLS_KEY")
	SCHEME="wss"
fi

echo "Starting Escape Vector relay on $SCHEME://$HOST:$PORT/ws"
exec "$GUNICORN" \
	"${ARGS[@]}" \
	app:app
