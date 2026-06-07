#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PYTHON="$SCRIPT_DIR/.venv/bin/python"
if [[ ! -x "$PYTHON" ]]; then
	echo "Relay virtual environment is missing. Run ./install_relay_debian.sh first." >&2
	exit 1
fi

exec "$PYTHON" -m unittest test_relay_core
