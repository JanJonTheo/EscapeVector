# Debian Deployment With Existing User `valk`

Use this variant when the Linux user already exists and should own/run the relay. The examples use:

```text
User: valk
Project path: /home/valk/escape-vector-relay
Server path: /home/valk/escape-vector-relay/server
```

## Copy Or Clone The Project

As `valk`:

```bash
cd /home/valk
git clone <your-repo-url> escape-vector-relay
```

Or copy the project folder to `/home/valk/escape-vector-relay`, then ensure ownership:

```bash
sudo chown -R valk:valk /home/valk/escape-vector-relay
```

## Install Relay Dependencies

As `valk`:

```bash
cd /home/valk/escape-vector-relay/server
chmod +x install_relay_debian.sh start_relay_debian.sh test_relay_debian.sh
./install_relay_debian.sh
```

If `valk` has no `sudo`, install system packages once as root first:

```bash
apt-get update
apt-get install -y python3 python3-venv python3-pip
```

Then run `./install_relay_debian.sh` again as `valk`.

## Test Direct Start

As `valk`:

```bash
cd /home/valk/escape-vector-relay/server
HOST=127.0.0.1 PORT=8787 ./start_relay_debian.sh
```

Stop with `Ctrl+C` after testing.

## Install systemd Service

As a sudo/admin user:

```bash
sudo cp /home/valk/escape-vector-relay/server/deploy/debian/escape-vector-relay-existing-user.service /etc/systemd/system/escape-vector-relay.service
sudo systemctl daemon-reload
sudo systemctl enable --now escape-vector-relay
sudo systemctl status escape-vector-relay
```

Logs:

```bash
journalctl -u escape-vector-relay -f
```

## Nginx / WSS

Use `deploy/debian/nginx_escape_vector_relay.conf` as the reverse-proxy template. It proxies public `/ws` traffic to:

```text
http://127.0.0.1:8787/ws
```

After enabling HTTPS, configure Godot:

```text
escape_vector/online/relay_url = wss://your-domain.example/ws
```

## Web Export Via FTP

For deploying the Godot Web export as user `valk` via FTP with a separate web server on public port `8788`, see:

```text
deploy/debian/README_web_ftp_valk.md
```

## If Your Existing User Is Not `valk`

Copy `escape-vector-relay-existing-user.service` and replace:

- `User=valk`
- `Group=valk`
- `/home/valk/escape-vector-relay/server`

with your real username, group, and project path.
