# Escape Vector Online Relay

This relay is intentionally rule-blind. It creates private rooms, pairs two players by match code, and forwards `move`, `ack`, and `desync` messages between them. Godot clients validate all game rules locally.

## Local Setup

### Windows

Start the relay from PowerShell:

```powershell
cd server
.\start_relay_windows.ps1
```

Or double-click/run:

```bat
server\start_relay_windows.cmd
```

The script creates `server\.venv`, installs `requirements-windows.txt`, and starts the relay on `ws://127.0.0.1:8787/ws`.

Run the relay tests on Windows:

```powershell
cd server
.\test_relay_windows.ps1
```

To allow other devices to connect to a Windows host on the LAN or internet, open the firewall from an elevated PowerShell prompt:

```powershell
cd server
.\open_firewall_windows.ps1 -Port 8787
```

### Manual Setup

```powershell
cd server
python -m venv .venv
.\.venv\Scripts\pip install -r requirements.txt
.\.venv\Scripts\python app.py
```

The local relay listens on `ws://127.0.0.1:8787/ws`.

### Debian Linux

Install and test the relay:

```bash
cd server
chmod +x install_relay_debian.sh start_relay_debian.sh test_relay_debian.sh
./install_relay_debian.sh
```

Start it directly:

```bash
./start_relay_debian.sh
```

Use environment variables to override the bind address:

```bash
HOST=127.0.0.1 PORT=8787 ./start_relay_debian.sh
```

For a standalone WSS relay without Nginx, provide certificate files:

```bash
HOST=0.0.0.0 \
PORT=8787 \
TLS_CERT=/home/valk/escape-vector-web/certs/fullchain.pem \
TLS_KEY=/home/valk/escape-vector-web/certs/privkey.pem \
./start_relay_debian.sh
```

For production with systemd and Nginx, see `deploy/debian/README.md`.
For an existing Linux user such as `valk`, see `deploy/debian/README_existing_user_valk.md`.
For FTP deployment of the Web build with a standalone HTTPS server, see `deploy/debian/README_web_ftp_valk.md`.

## Production

Run one worker/process for v1 because rooms live in process memory:

```bash
gunicorn --workers 1 --threads 50 -b 0.0.0.0:8787 app:app
```

`gunicorn` is for Linux-style hosting. On Windows, use `start_relay_windows.ps1` for the relay process and put it behind your web server or reverse proxy if you need public `wss://`.

Either put it behind an HTTPS reverse proxy or run Gunicorn with `TLS_CERT` and `TLS_KEY`, then configure the Godot project to use:

```text
wss://your-domain.example:8787/ws
```

## Message Types

- `create_room`: `{ "type": "create_room", "role": "escape|blockade|random" }`
- `room_created`: `{ "type": "room_created", "match_code": "ABC123", "assigned_role": "escape" }`
- `join_room`: `{ "type": "join_room", "match_code": "ABC123" }`
- `match_ready`: sent to both clients with `assigned_role`, `opponent_role`, and `is_host`
- `move`: forwarded unchanged with a Godot `MoveCodec` packet under `packet`
- `ack`: forwarded unchanged with `resulting_state_hash`
- `peer_left`: sent when the opponent disconnects
- `error`: `{ "type": "error", "code": "room_not_found|room_full|invalid_message|peer_not_ready" }`
