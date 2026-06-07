# Webpaket Per FTP Auf Debian Deployen - User `valk`, Standalone-HTTPS-Webserver Port `8788`

Diese Anleitung beschreibt, wie das Godot-Webpaket von Escape Vector mit FileZilla von einem Windows-Client per FTP auf einen Debian-Linux-Server hochgeladen und dort ohne Nginx als eigener Standalone-Webserver auf Port `8788` gestartet wird.

Wichtig: Godot 4 Webexports brauchen im Browser einen Secure Context. Auf einem oeffentlichen Server reicht `http://167.235.65.113:8788/` nicht aus. Der Webserver muss per HTTPS erreichbar sein, z.B. `https://deine-domain.example:8788/`.

## Zielbild

```text
Windows-Client:
  FileZilla laedt EscapeVector-Web.zip per FTP hoch.

Webspiel:
  https://deine-domain.example:8788/

Online-PvP-Relay:
  wss://deine-domain.example:8787/ws

Linux-Benutzer:
  valk

Web-Dateien:
  /home/valk/escape-vector-web/current

FTP-Upload:
  /home/valk/ftp/upload/EscapeVector-Web.zip

Webserver-Script:
  /home/valk/escape-vector-relay/server/start_web_debian.sh

TLS-Zertifikate:
  /home/valk/escape-vector-web/certs/fullchain.pem
  /home/valk/escape-vector-web/certs/privkey.pem
```

Der Webserver auf Port `8788` liefert nur die statischen Godot-Webdateien aus. Das Online-PvP-Relay bleibt separat auf Port `8787`. Wenn das Spiel per HTTPS geladen wird, muss das Relay fuer Online-PvP ebenfalls per WSS erreichbar sein, sonst blockiert der Browser die unsichere WebSocket-Verbindung.

## Warum HTTPS Pflicht Ist

Wenn der Browser diese Meldung zeigt:

```text
Secure Context - Check web server configuration (use HTTPS)
```

dann wurde das Webpaket ueber einen unsicheren Kontext geladen. Das passiert bei einer oeffentlichen IP ueber HTTP, z.B.:

```text
http://167.235.65.113:8788/
```

Das ist kein Fehler im Exportpaket. Die Loesung ist HTTPS mit einem vertrauenswuerdigen Zertifikat. Fuer Produktion ist eine Domain empfohlen, die per DNS auf `167.235.65.113` zeigt. Ein selbstsigniertes Zertifikat ist nur fuer schnelle Tests geeignet und erzeugt Browser-Warnungen.

## Lokales Webpaket Auf Windows

Das aktuelle Webpaket liegt lokal hier:

```text
C:\Users\Harzm\DevProjects\EscapeVector\builds\EscapeVector-Web.zip
```

Das ZIP enthaelt unter anderem:

```text
index.html
index.js
index.wasm
index.pck
index.audio.worklet.js
index.audio.position.worklet.js
index.png
```

## 1. Debian-Pakete Installieren

Auf dem Debian-Server als sudo/admin Benutzer:

```bash
sudo apt-get update
sudo apt-get install -y python3 unzip vsftpd certbot openssl
```

Es wird kein Nginx benoetigt. Der Webserver wird durch `server/web_static_server.py` gestartet und nutzt nur die Python-Standardbibliothek. `certbot` wird nur fuer ein echtes Let's-Encrypt-Zertifikat benoetigt; `openssl` reicht fuer ein lokales Testzertifikat.

## 2. Projektdateien Fuer Scripts Bereitstellen

Die Webserver-Scripts liegen im Projekt unter `server/`. Wenn das Relay-Projekt bereits fuer Benutzer `valk` deployed wurde, sollte dieser Pfad existieren:

```text
/home/valk/escape-vector-relay/server
```

Falls noch nicht vorhanden, Projekt als `valk` klonen oder kopieren:

```bash
cd /home/valk
git clone <your-repo-url> escape-vector-relay
```

Oder nach dem Kopieren:

```bash
sudo chown -R valk:valk /home/valk/escape-vector-relay
```

Script ausfuehrbar machen:

```bash
chmod +x /home/valk/escape-vector-relay/server/start_web_debian.sh
sed -i 's/\r$//' /home/valk/escape-vector-relay/server/start_web_debian.sh
```

## 3. Verzeichnisse Fuer FTP Und Webroot Vorbereiten

Als sudo/admin Benutzer:

```bash
sudo mkdir -p /home/valk/ftp/upload
sudo mkdir -p /home/valk/escape-vector-web/releases
sudo mkdir -p /home/valk/escape-vector-web/current
sudo mkdir -p /home/valk/escape-vector-web/certs

sudo chown root:root /home/valk/ftp
sudo chmod 755 /home/valk/ftp

sudo chown -R valk:valk /home/valk/ftp/upload
sudo chown -R valk:valk /home/valk/escape-vector-web

sudo chmod 755 /home/valk
sudo find /home/valk/escape-vector-web -type d -exec chmod 755 {} \;
sudo find /home/valk/escape-vector-web -type f -exec chmod 644 {} \;
```

Der FTP-Root `/home/valk/ftp` gehoert absichtlich `root`, damit `vsftpd` den Benutzer sauber einsperren kann. Der Upload-Ordner darunter gehoert `valk`.

## 4. FTP Fuer FileZilla Einrichten

Bestehende FTP-Konfiguration sichern:

```bash
sudo cp /etc/vsftpd.conf /etc/vsftpd.conf.bak
```

Bearbeiten:

```bash
sudo nano /etc/vsftpd.conf
```

Empfohlene Minimal-Konfiguration:

```text
listen=YES
listen_ipv6=NO
anonymous_enable=NO
local_enable=YES
write_enable=YES
local_umask=022

chroot_local_user=YES
allow_writeable_chroot=NO
user_sub_token=$USER
local_root=/home/$USER/ftp

pasv_enable=YES
pasv_min_port=40000
pasv_max_port=40100
```

FTP neu starten:

```bash
sudo systemctl restart vsftpd
sudo systemctl enable vsftpd
sudo systemctl status vsftpd
```

Firewall oeffnen, falls `ufw` genutzt wird:

```bash
sudo ufw allow 21/tcp
sudo ufw allow 40000:40100/tcp
```

## 5. Upload Mit FileZilla Von Windows

FileZilla auf dem Windows-Client:

```text
Server: 167.235.65.113
Protokoll: FTP
Verschluesselung: Nur unverschluesseltes FTP verwenden, wenn kein FTPS eingerichtet ist
Benutzer: valk
Passwort: Passwort des Linux-Benutzers valk
Port: 21
```

Lokale Datei:

```text
C:\Users\Harzm\DevProjects\EscapeVector\builds\EscapeVector-Web.zip
```

Remote-Ziel:

```text
/upload/EscapeVector-Web.zip
```

Nach dem Upload liegt die Datei auf dem Server hier:

```text
/home/valk/ftp/upload/EscapeVector-Web.zip
```

## 6. Webpaket Entpacken Und Aktivieren

Nach dem FTP-Upload als Benutzer `valk`:

```bash
set -e

RELEASE="$(date +%Y%m%d-%H%M%S)"
WEB_ROOT="/home/valk/escape-vector-web"
UPLOAD_ZIP="/home/valk/ftp/upload/EscapeVector-Web.zip"
RELEASE_DIR="$WEB_ROOT/releases/$RELEASE"

mkdir -p "$RELEASE_DIR"
unzip -o "$UPLOAD_ZIP" -d "$RELEASE_DIR"

test -f "$RELEASE_DIR/index.html"
test -f "$RELEASE_DIR/index.js"
test -f "$RELEASE_DIR/index.wasm"
test -f "$RELEASE_DIR/index.pck"

ln -sfn "$RELEASE_DIR" "$WEB_ROOT/current"
```

Rechte nachziehen:

```bash
chmod -R u=rwX,go=rX /home/valk/escape-vector-web
```

## 7. HTTPS-Zertifikat Bereitstellen

### Variante A: Echtes Zertifikat Mit Domain

Empfohlen fuer Produktion: Lege eine Domain oder Subdomain an, z.B. `deine-domain.example`, und setze den DNS-A-Record auf:

```text
167.235.65.113
```

Zertifikat mit Let's Encrypt erstellen:

```bash
sudo certbot certonly --standalone -d deine-domain.example
```

Danach die Zertifikate in den Webserver-Bereich kopieren, damit der Dienst als Benutzer `valk` darauf zugreifen kann:

```bash
sudo mkdir -p /home/valk/escape-vector-web/certs
sudo cp /etc/letsencrypt/live/deine-domain.example/fullchain.pem /home/valk/escape-vector-web/certs/fullchain.pem
sudo cp /etc/letsencrypt/live/deine-domain.example/privkey.pem /home/valk/escape-vector-web/certs/privkey.pem
sudo chown -R valk:valk /home/valk/escape-vector-web/certs
sudo chmod 644 /home/valk/escape-vector-web/certs/fullchain.pem
sudo chmod 600 /home/valk/escape-vector-web/certs/privkey.pem
```

Optionaler Renewal-Hook, damit erneuerte Zertifikate automatisch in den `valk`-Bereich kopiert werden:

```bash
sudo tee /etc/letsencrypt/renewal-hooks/deploy/escape-vector-web-copy-certs.sh >/dev/null <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

DOMAIN="deine-domain.example"
TARGET="/home/valk/escape-vector-web/certs"

install -o valk -g valk -m 0644 "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" "$TARGET/fullchain.pem"
install -o valk -g valk -m 0600 "/etc/letsencrypt/live/$DOMAIN/privkey.pem" "$TARGET/privkey.pem"
systemctl restart escape-vector-web.service || true
EOF

sudo chmod +x /etc/letsencrypt/renewal-hooks/deploy/escape-vector-web-copy-certs.sh
```

### Variante B: Selbstsigniertes Testzertifikat

Nur fuer schnelle Tests, nicht fuer Produktion:

```bash
sudo -u valk mkdir -p /home/valk/escape-vector-web/certs
sudo -u valk openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /home/valk/escape-vector-web/certs/privkey.pem \
  -out /home/valk/escape-vector-web/certs/fullchain.pem \
  -subj "/CN=167.235.65.113"

sudo chmod 600 /home/valk/escape-vector-web/certs/privkey.pem
sudo chmod 644 /home/valk/escape-vector-web/certs/fullchain.pem
```

Der Browser zeigt dabei eine Zertifikatswarnung. Fuer echte Nutzer sollte eine Domain mit einem vertrauenswuerdigen Zertifikat genutzt werden.

## 8. Standalone-Webserver Manuell Starten

Als `valk`:

```bash
cd /home/valk/escape-vector-relay/server
HOST=0.0.0.0 \
PORT=8788 \
WEB_ROOT=/home/valk/escape-vector-web/current \
TLS_CERT=/home/valk/escape-vector-web/certs/fullchain.pem \
TLS_KEY=/home/valk/escape-vector-web/certs/privkey.pem \
./start_web_debian.sh
```

Der Server meldet dann sinngemaess:

```text
Serving Escape Vector Web from /home/valk/escape-vector-web/current on https://0.0.0.0:8788/
```

Firewall fuer den Web-Port:

```bash
sudo ufw allow 8788/tcp
```

Im Browser:

```text
https://deine-domain.example:8788/
```

Mit `Ctrl+C` kann der manuelle Test beendet werden.

## 9. systemd Dienst Fuer Den Webserver

Eine vorbereitete systemd-Unit liegt im Projekt:

```text
/home/valk/escape-vector-relay/server/deploy/debian/escape-vector-web-https-existing-user.service
```

Installieren:

```bash
sudo cp /home/valk/escape-vector-relay/server/deploy/debian/escape-vector-web-https-existing-user.service /etc/systemd/system/escape-vector-web.service
sudo sed -i 's/\r$//' /etc/systemd/system/escape-vector-web.service
sudo systemctl daemon-reload
sudo systemctl enable --now escape-vector-web
sudo systemctl status escape-vector-web
```

Logs:

```bash
journalctl -u escape-vector-web -f
```

Stoppen oder neu starten:

```bash
sudo systemctl stop escape-vector-web
sudo systemctl restart escape-vector-web
```

Die Unit startet intern:

```text
/home/valk/escape-vector-relay/server/start_web_debian.sh
```

mit:

```text
HOST=0.0.0.0
PORT=8788
WEB_ROOT=/home/valk/escape-vector-web/current
TLS_CERT=/home/valk/escape-vector-web/certs/fullchain.pem
TLS_KEY=/home/valk/escape-vector-web/certs/privkey.pem
```

Wenn der Dienst mit `status=203/EXEC` beendet wird, ist meistens das Startscript nicht ausfuehrbar oder hat Windows-Zeilenenden. Diese Befehle beheben beides:

```bash
chmod +x /home/valk/escape-vector-relay/server/start_web_debian.sh
sed -i 's/\r$//' /home/valk/escape-vector-relay/server/start_web_debian.sh
sudo systemctl restart escape-vector-web
```

## 10. Relay Parallel Auf Port `8787`

Der Webserver auf `8788` ist unabhaengig vom Online-PvP-Relay. Fuer Solo-Spiel, Tutorial und lokales PvP reicht der HTTPS-Webserver. Fuer Online-PvP muss das Relay separat erreichbar sein.

Aktuell ist der Client lokal auf diese Relay-URL vorkonfiguriert:

```text
wss://167.235.65.113:8787/ws
```

Diese URL setzt voraus, dass der Relay-Dienst auf Port `8787` ebenfalls mit TLS laeuft und der Browser das Zertifikat fuer diese IP akzeptiert. Fuer echte Nutzer ist eine Domain sauberer. Wenn du mit einer Domain statt direkt mit der IP arbeitest, stelle die Online-PvP-Relay-URL fuer den Webbuild auf dieselbe Domain um:

```text
wss://deine-domain.example:8787/ws
```

Solange das Relay nur als `ws://...` laeuft, startet das Spiel zwar per HTTPS, aber Online-PvP wird im Browser wegen Mixed Content blockiert. Fuer den naechsten Online-PvP-Deploy muss der Godot-Client mit der WSS-Relay-URL exportiert und der Relay-Dienst ebenfalls mit TLS betrieben werden.

Eine vorbereitete WSS-Unit fuer den bestehenden Benutzer `valk` liegt hier:

```text
/home/valk/escape-vector-relay/server/deploy/debian/escape-vector-relay-wss-existing-user.service
```

Installieren:

```bash
sudo cp /home/valk/escape-vector-relay/server/deploy/debian/escape-vector-relay-wss-existing-user.service /etc/systemd/system/escape-vector-relay.service
sudo sed -i 's/\r$//' /etc/systemd/system/escape-vector-relay.service
chmod +x /home/valk/escape-vector-relay/server/start_relay_debian.sh
sed -i 's/\r$//' /home/valk/escape-vector-relay/server/start_relay_debian.sh
sudo systemctl daemon-reload
sudo systemctl enable --now escape-vector-relay
sudo systemctl status escape-vector-relay
```

Pruefen:

```bash
sudo systemctl status escape-vector-relay
journalctl -u escape-vector-relay -n 50
sudo ss -tulpn | grep ':8787'
```

Healthcheck fuer WSS/TLS:

```bash
curl -k https://127.0.0.1:8787/health
curl https://deine-domain.example:8787/health
```

Wenn der Relay noch ohne TLS laeuft, sind die alten HTTP-Healthchecks:

```bash
curl http://127.0.0.1:8787/health
curl http://167.235.65.113:8787/health
```

Falls der Relay nur intern auf `127.0.0.1:8787` laeuft, ist er von aussen nicht direkt erreichbar. Dann muss der Relay-Service auf `0.0.0.0:8787` binden oder spaeter hinter einem HTTPS/WSS-Reverse-Proxy laufen.

## 11. Validierung

Auf dem Server:

```bash
curl -kI https://127.0.0.1:8788/
curl -kI https://127.0.0.1:8788/index.wasm
curl -kI https://127.0.0.1:8788/index.pck
```

Von Windows im Browser:

```text
https://deine-domain.example:8788/
```

Ports pruefen:

```bash
sudo ss -tulpn | grep -E ':8787|:8788'
```

Erwartung:

```text
8787 -> Flask/Gunicorn Relay
8788 -> Python Standalone-Webserver
```

## 12. Update Mit Neuer Web-Version

1. Lokal einen neuen Web-Build erzeugen.
2. `C:\Users\Harzm\DevProjects\EscapeVector\builds\EscapeVector-Web.zip` per FileZilla erneut nach `/upload/EscapeVector-Web.zip` hochladen.
3. Abschnitt 6 erneut als `valk` ausfuehren.
4. Webserver neu starten:

```bash
sudo systemctl restart escape-vector-web
```

5. Browsercache leeren oder Seite hart neu laden.

Optional alte Releases auf die letzten fuenf begrenzen:

```bash
ls -1dt /home/valk/escape-vector-web/releases/* | tail -n +6 | xargs -r rm -rf
```

## 13. Troubleshooting

Webserver-Status:

```bash
sudo systemctl status escape-vector-web
journalctl -u escape-vector-web -f
```

Dateien pruefen:

```bash
ls -lah /home/valk/escape-vector-web/current
test -f /home/valk/escape-vector-web/current/index.html && echo OK
```

Ports pruefen:

```bash
sudo ss -tulpn | grep -E ':8787|:8788'
```

Wenn Port `8788` bereits belegt ist:

```bash
sudo ss -tulpn | grep ':8788'
```

Dann entweder den bestehenden Dienst stoppen oder in `/etc/systemd/system/escape-vector-web.service` den `PORT` auf einen freien Port aendern.
