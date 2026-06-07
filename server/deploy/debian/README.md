# Debian Deployment

There are two supported deployment styles:

- Dedicated system user `escapevector` under `/opt/escape-vector-relay`.
- Existing Linux user, for example `valk`, under `/home/valk/escape-vector-relay`.

For the existing-user variant, see `README_existing_user_valk.md`.

For FTP deployment of the Godot Web export with existing user `valk`, see `README_web_ftp_valk.md`.

## Dedicated System User Variant

These files assume the relay is deployed to:

```text
/opt/escape-vector-relay/server
```

## One-Time Setup

```bash
sudo adduser --system --group --home /opt/escape-vector-relay escapevector
sudo mkdir -p /opt/escape-vector-relay
sudo chown escapevector:escapevector /opt/escape-vector-relay
```

Copy or clone the project so that `server/` exists at `/opt/escape-vector-relay/server`, then run:

```bash
cd /opt/escape-vector-relay/server
chmod +x install_relay_debian.sh start_relay_debian.sh test_relay_debian.sh
./install_relay_debian.sh
```

## systemd

```bash
sudo cp deploy/debian/escape-vector-relay.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now escape-vector-relay
sudo systemctl status escape-vector-relay
```

Logs:

```bash
journalctl -u escape-vector-relay -f
```

## Nginx Reverse Proxy

Copy the sample site and edit `server_name`:

```bash
sudo cp deploy/debian/nginx_escape_vector_relay.conf /etc/nginx/sites-available/escape-vector-relay
sudo ln -s /etc/nginx/sites-available/escape-vector-relay /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

Add HTTPS with Certbot or your existing TLS setup. In Godot, configure:

```text
escape_vector/online/relay_url = wss://your-domain.example/ws
```
