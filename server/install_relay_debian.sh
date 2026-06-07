#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if command -v apt-get >/dev/null 2>&1; then
	if [[ "$(id -u)" -eq 0 ]]; then
		echo "Installing Debian packages: python3 python3-venv python3-pip"
		apt-get update
		apt-get install -y python3 python3-venv python3-pip
	elif command -v sudo >/dev/null 2>&1; then
		echo "Installing Debian packages: python3 python3-venv python3-pip"
		sudo apt-get update
		sudo apt-get install -y python3 python3-venv python3-pip
	else
		echo "sudo not found; assuming python3, python3-venv, and python3-pip are already installed."
	fi
fi

if ! command -v python3 >/dev/null 2>&1; then
	echo "python3 was not found. Install python3 and python3-venv first." >&2
	exit 1
fi

echo "Creating virtual environment in $SCRIPT_DIR/.venv"
python3 -m venv .venv

echo "Installing relay dependencies"
"$SCRIPT_DIR/.venv/bin/python" -m pip install --upgrade pip
"$SCRIPT_DIR/.venv/bin/python" -m pip install -r requirements.txt

echo "Running relay tests"
"$SCRIPT_DIR/.venv/bin/python" -m unittest test_relay_core

cat <<EOF

Debian relay setup complete.

Start locally:
  ./start_relay_debian.sh

Install as a service:
  sudo cp deploy/debian/escape-vector-relay.service /etc/systemd/system/
  sudo systemctl daemon-reload
  sudo systemctl enable --now escape-vector-relay

EOF
