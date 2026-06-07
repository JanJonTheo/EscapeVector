# Escape Vector

Escape Vector ist ein taktisches Godot-4.6-Brettspiel fuer Desktop, Mobile und Tablet. Das Spiel ist asymmetrisch: Eine Seite versucht, den AI Core zu einem der vier Eck-Sprungtore zu eskortieren. Die andere Seite baut eine Blockade auf, klemmt gegnerische Einheiten ein und versucht, den Core bewegungsunfaehig zu machen.

Das Spiel ist von Hnefatafl-artigen Fluchtspielen inspiriert, nutzt aber ein eigenes Sci-Fi-Regelwerk mit AI Core, Escorts, Blockade-Drohnen, Sandwich-Captures, Kampagnenmissionen, lokalem PvP, privatem Online-PvP und Close Battle gegen Endlosschleifen.

## Aktueller Stand

- Engine: Godot 4.6
- Hauptszene: `res://scenes/Main.tscn`
- Standardbrett: 9x9 Felder
- Standardspiel: Escape gegen Blockade
- Solo: Mensch gegen KI
- Multiplayer: lokales PvP auf einem Geraet und Online-PvP per privatem Match-Code
- Kampagne: 10 Level unter `res://data/levels`
- Tutorial: 5 interaktive Lernschritte unter `res://data/tutorial/tutorial_steps.json`
- Windows-Export: `builds/windows/EscapeVector-Windows.zip`
- Online-Relay-Client-Default: `wss://167.235.65.113:8787/ws`

## Spielziel

Escape Vector hat zwei Rollen mit unterschiedlichen Zielen:

- Escape fuehrt den AI Core und seine Escorts. Escape gewinnt sofort, wenn der AI Core eines der vier Eckfelder erreicht.
- Blockade fuehrt die Drohnen. Blockade gewinnt, wenn der AI Core eingeschlossen ist, keine legalen Zuege mehr hat und seine orthogonalen Nachbarfelder durch Drohnen oder Brettkanten blockiert sind.
- Zusaetzlich verliert jede Seite sofort, wenn sie am Zug ist und keine legalen Zuege mehr hat. In diesem Fall gewinnt die Gegenseite.

## Rollen Und Einheiten

### Escape

Escape besteht aus dem AI Core und mehreren Escorts.

- AI Core: Die zentrale Figur. Nur der Core darf ein Eck-Sprungtor betreten. Er gewinnt das Spiel fuer Escape, sobald er dort ankommt.
- Escorts: Unterstuetzungseinheiten. Sie oeffnen Linien, schuetzen den Core und koennen Drohnen durch Sandwich-Captures entfernen.

### Blockade

Blockade besteht aus Drohnen.

- Drones: Blockade-Einheiten. Sie schneiden Bewegungswege ab, klemmen Escorts ein und versuchen, den AI Core zu immobilisieren.

## Standardaufstellung

Das Standardspiel wird auf einem 9x9-Brett gespielt. Koordinaten werden intern als `Vector2i(x, y)` gespeichert, jeweils von `0` bis `8`.

Wichtige Felder:

- Sprungtore: `(0,0)`, `(8,0)`, `(0,8)`, `(8,8)`
- Zentrum: `(4,4)`

Escape startet mit:

- Core: `(4,4)`
- Escorts: `(4,3)`, `(4,5)`, `(3,4)`, `(5,4)`, `(3,3)`, `(3,5)`, `(5,3)`, `(5,5)`

Blockade startet mit:

- Oben: `(3,0)`, `(4,0)`, `(5,0)`, `(4,1)`
- Unten: `(3,8)`, `(4,8)`, `(5,8)`, `(4,7)`
- Links: `(0,3)`, `(0,4)`, `(0,5)`, `(1,4)`
- Rechts: `(8,3)`, `(8,4)`, `(8,5)`, `(7,4)`

## Bedienung

- Eine eigene Figur antippen oder anklicken, um sie auszuwaehlen.
- Legale Zielfelder werden hervorgehoben.
- Ein hervorgehobenes Ziel antippen oder anklicken, um den Zug auszufuehren.
- Nach einem Capture wird der Capture-Ablauf kurz als Vorschau auf dem Brett markiert.
- `Reset` startet die aktuelle Partie neu.
- `Home` kehrt zum Hauptmenue zurueck.
- Am Spielende wird zuerst eine Endvorschau auf dem finalen Brett gezeigt. Danach fuehren `Next` oder `Statistics` zur Ergebnisansicht.

Im Solo-Modus sind nur Zuege der gewaehlten Spielerrolle erlaubt. Die Gegenseite wird von der KI gespielt. Im lokalen PvP sind beide Seiten menschlich. Im Online-PvP sind nur Zuege der lokalen Seite erlaubt; gegnerische Zuege kommen ueber die Relay-Session.

## Hauptmenue

Das Hauptmenue bietet diese Einstiege:

- `Start`: Startet ein Standardspiel gegen die KI nach Rollenauswahl.
- `Multiplayer`: Fuehrt zur Auswahl zwischen lokalem PvP und Online-PvP.
- `Campaign`: Oeffnet die Kampagnenkarte mit freigeschalteten und gesperrten Sektoren.
- `Tutorial`: Startet das interaktive Tutorial.
- `Options`: Oeffnet Audio-, Effekt- und Capture-Hinweis-Optionen.
- `Exit`: Beendet das Spiel.

## Spielmodi

### Start

Der Startmodus beginnt mit der Rollenauswahl:

- `Escape`: Du steuerst AI Core und Escorts gegen die KI-Blockade.
- `Blockade`: Du steuerst Drohnen gegen die KI-Escape-Seite.

Danach startet ein Standardspiel auf Basis von `level_001_default.json`.

### Campaign

Die Kampagne besteht aus zehn Sektoren. Level werden nacheinander freigeschaltet. Ein Level ist verfuegbar, wenn die jeweilige `unlock_condition` erfuellt ist. Der Fortschritt wird ueber den SaveStore gespeichert.

Jedes Kampagnenlevel definiert:

- Level-ID und Index
- Missionsname
- Brettgroesse
- Spielerrolle
- KI-Schwierigkeit
- Missionsziel
- Startpositionen
- Freischaltbedingung

Aktuelle Kampagne:

| Sektor | Name | Rolle | Schwierigkeit | Ziel |
| --- | --- | --- | --- | --- |
| 01 | Sol Gate Breach | Escape | 1 | Escort the AI Core to any corner jump gate. |
| 02 | Open Lane | Escape | 1 | Use the open file to move the Core toward a jump gate. |
| 03 | Clamp Drill | Escape | 2 | Capture blockade drones while preserving the Core route. |
| 04 | Containment Shift | Blockade | 2 | Command the blockade and immobilize the Core. |
| 05 | Crossfire Grid | Escape | 3 | Break through crossing blockade lanes. |
| 06 | Gate Watch | Blockade | 3 | Deny the Core's visible gate lanes. |
| 07 | Long Burn | Escape | 4 | Preserve escorts through a longer extraction route. |
| 08 | Pressure Net | Blockade | 4 | Tighten the net before the Core clears a gate line. |
| 09 | Last Lane | Escape | 5 | Find the final open lane under heavy pressure. |
| 10 | Event Horizon | Blockade | 5 | Finish the campaign by sealing the Core's escape vector. |

### Tutorial

Das Tutorial besteht aus fuenf interaktiven Schritten:

- Goal: AI Core auswaehlen und das Ziel des Spiels verstehen.
- Movement: Orthogonale Bewegung entlang freier Linien lernen.
- Capture: Eine gegnerische Drohne per Sandwich-Capture entfernen.
- Escape: Den AI Core in ein Eck-Sprungtor bewegen.
- Role Choice: Escape oder Blockade fuer ein lokales Match waehlen.

### Local PvP

Lokales PvP ist ein Zwei-Spieler-Modus auf einem Geraet.

- Beide Seiten sind menschlich.
- Es wird keine KI eingeplant.
- Escape und Blockade wechseln sich wie im normalen Regelwerk ab.
- Die HUD-Anzeige zeigt `Mode: Local PvP`.

### Online PvP

Online-PvP verwendet private Raeume mit Match-Code. Es gibt kein oeffentliches Matchmaking, keine Accounts, keine Ranglisten und keinen Chat.

Host-Ablauf:

- `Multiplayer` oeffnen.
- `Online` waehlen.
- Rolle als Host waehlen: Escape, Blockade oder Random.
- Der Relay-Server erstellt einen Raum und gibt einen sechsstelligen Match-Code aus.
- Diesen Code gezielt an den zweiten Spieler weitergeben.

Gast-Ablauf:

- `Multiplayer` oeffnen.
- `Online` waehlen.
- Match-Code eingeben.
- Dem Raum beitreten.
- Der Gast erhaelt automatisch die Gegenseite der Host-Rolle.

Wenn beide Clients verbunden sind, startet das Match mit identischem Startzustand, identischer Regelkonfiguration und gleicher Regelversion. Der HUD-Status zeigt die Online-Seite und den Netzwerkstatus.

Moegliche Online-Statuswerte:

- `Waiting`: Client wartet auf Verbindung oder Gegner.
- `Connected`: Match ist verbunden.
- `Reconnecting`: Gegner getrennt oder Relay-Problem.
- `Desync`: Die Clients haben unterschiedliche Spielzustaende erkannt.
- `Offline`: Keine aktive Online-Session.

## Online-Technik

Der Godot-Client nutzt `WebSocketPeer` und liest die Relay-Adresse aus:

```text
escape_vector/online/relay_url
```

Aktueller Default:

```text
wss://167.235.65.113:8787/ws
```

Der Online-Modus arbeitet als deterministic lockstep:

- Der Relay-Server kennt keine Spielregeln.
- Der Relay-Server erstellt Raeume, verbindet zwei Peers und leitet Nachrichten weiter.
- Uebertragen werden nur Zuege und Acks, keine kompletten Brettzustaende.
- Jeder Client validiert eingehende Zuege lokal mit `RulesEngine`.
- Jeder Zug enthaelt `turn_index`, `piece_id`, `from`, `to` und `previous_state_hash`.
- Nach einem akzeptierten Zug sendet der empfangende Client ein `ack` mit `resulting_state_hash`.
- Wenn Hashes nicht uebereinstimmen, wird die Partie als `Desync` markiert und Eingabe gesperrt.

Der Relay-Server liegt in `server/` und nutzt Flask mit Flask-Sock.

Wichtige Endpunkte:

- `GET /health`: Healthcheck, antwortet mit `{ "ok": true }`
- `GET /ws`: WebSocket-Endpunkt fuer Godot

Wichtige Nachrichten:

- `create_room`: Host erstellt einen Raum.
- `room_created`: Server sendet Match-Code und zugewiesene Host-Rolle.
- `join_room`: Gast tritt per Match-Code bei.
- `match_ready`: Beide Clients erhalten Rollen und Match-Metadaten.
- `move`: Zugpaket wird unveraendert an den Gegner weitergeleitet.
- `ack`: Ergebnis-Hash wird an den Sender weitergeleitet.
- `desync`: Desync-Meldung wird an den Gegner weitergeleitet.
- `peer_left`: Gegner hat die Verbindung verlassen.
- `error`: Relay-Fehler wie `room_not_found`, `room_full`, `invalid_message` oder `peer_not_ready`.

Fuer v1 liegen Raeume im Arbeitsspeicher des Flask-Prozesses. Deshalb muss der Relay in Produktion als einzelner Prozess oder Worker laufen. Wenn spaeter mehrere Worker oder mehrere Serverinstanzen gebraucht werden, muss die Raumverwaltung auf Redis, SQLite plus Pub/Sub oder eine aehnliche gemeinsame Infrastruktur umgestellt werden.

## Optionen

Das Optionsmenue bietet vier Schalter:

- `Audio`: Schaltet Musik, SFX, UI-Sounds und Ambience an oder aus.
- `Effects`: Schaltet visuelle Effekte an oder aus.
- `Show my possible Sandwich-Captures`: Zeigt Hinweise fuer eigene moegliche Sandwich-Captures.
- `Show possible Opponent Sandwich-Captures`: Zeigt Hinweise fuer moegliche gegnerische Sandwich-Captures.

Die Sandwich-Hinweise sind reine UI-Hilfen. Sie aendern keine Regeln und keine KI-Entscheidungen.

## Vollstaendige Spielregeln

### Zugreihenfolge

- Escape beginnt, sofern ein Level nichts anderes definiert.
- Danach wechseln sich Escape und Blockade ab.
- Ein Spielzustand ist entweder `RUNNING`, `ESCAPE_WIN`, `BLOCKADE_WIN` oder `DRAW`.
- `DRAW` bleibt im Enum vorhanden, wird aber fuer Wiederholungsschleifen nicht als Standardloesung verwendet.

### Bewegung

- Alle Figuren bewegen sich orthogonal, also horizontal oder vertikal.
- Eine Figur darf beliebig viele freie Felder weit ziehen, aehnlich wie ein Turm im Schach.
- Figuren duerfen nicht diagonal ziehen.
- Figuren duerfen nicht ueber andere Figuren springen.
- Eine Figur darf nur auf einem leeren Feld landen.
- Nur der AI Core darf ein Eck-Sprungtor betreten.
- Escorts und Drohnen duerfen keine Eck-Sprungtore betreten.

### Normale Captures

Normale Captures gelten nur fuer Nicht-Core-Figuren, also Escorts und Drohnen.

Nach jedem Zug werden alle vier orthogonalen Richtungen geprueft:

- Eine gegnerische Nicht-Core-Figur wird geschlagen, wenn sie direkt neben der gezogenen Figur steht und direkt dahinter eine eigene Nicht-Core-Figur als Anker steht.
- Das Muster ist also: eigene Figur - gegnerische Figur - eigene Figur.
- Ein Zug kann mehrere gegnerische Figuren gleichzeitig schlagen.
- Eine gezogene Nicht-Core-Figur kann sich auch selbst in eine gegnerische Klemme bewegen. Dann wird sie entfernt, wenn sie direkt zwischen zwei gegnerischen Nicht-Core-Figuren auf derselben Reihe oder Spalte landet.

Der AI Core ist von normalen Sandwich-Captures ausgenommen:

- Der Core wird durch normale Sandwich-Regeln nicht entfernt.
- Der Core fuehrt keine normalen Sandwich-Captures aus.
- Der Core zaehlt nicht als Anker fuer normale Sandwich-Captures.
- Der Core zaehlt nicht als hostile side fuer Selbst-Captures.

### Capture Des AI Core

Der AI Core wird nicht wie normale Figuren geschlagen. Blockade gewinnt durch Core-Containment:

- Alle vier orthogonalen Nachbarfelder des Core sind durch Blockade-Drohnen oder Brettkanten blockiert.
- Der Core hat gleichzeitig keine legalen Zuege mehr.

Brettkanten koennen also Teil der Core-Einschliessung sein. Beispiel: Steht der Core am Rand, zaehlt die ausserhalb liegende Richtung als blockiert.

### Siegbedingungen

Escape gewinnt, wenn:

- der AI Core ein Eck-Sprungtor erreicht, oder
- Blockade am Zug ist und keine legalen Zuege mehr hat.

Blockade gewinnt, wenn:

- der AI Core nach den Containment-Regeln gefangen ist, oder
- Escape am Zug ist und keine legalen Zuege mehr hat.

Ein gewinnender Zug beendet das Spiel sofort. Der aktive Spieler wechselt danach nicht mehr.

### Close Battle Gegen Endlosschleifen

Close Battle ist standardmaessig aktiv und verhindert endlose Wiederholungsschleifen.

Konfiguration:

- `close_battle_enabled = true`
- `close_battle_start_move = 100`
- `anti_repeat_window = 2`

`Spielzug 100` bedeutet technisch: `state.move_history.size() >= 100`. Es geht also um 100 Halbzuege insgesamt, nicht 100 volle Runden pro Seite.

Ab diesem Zeitpunkt filtert `RulesEngine.get_legal_moves` verbotene Wiederholungszuege heraus:

- Eine Figur darf keinen ihrer letzten zwei eigenen Zuege exakt wiederholen.
- Eine Figur darf keinen ihrer letzten zwei eigenen Zuege direkt umkehren.
- Die Regel gilt fuer Escape, Blockade, KI, lokales PvP und Online-PvP.

Wenn nach Close-Battle-Filterung keine legalen Zuege mehr uebrig sind, greift die normale No-Legal-Moves-Regel: Die aktive Seite verliert.

Vor Close Battle bleiben Wiederholungszuege legal. Die KI bewertet direkte Wiederholungen und Rueckzuege aber schlechter, damit Schleifen moeglichst frueh vermieden werden.

## KI

Die KI nutzt eine Minimax-Suche mit Alpha-Beta-Pruning. Die Suchtiefe wird standardmaessig auf 2 gesetzt und in Kampagnenleveln ueber die Level-Schwierigkeit auf 1 bis 3 begrenzt.

Die Bewertung beruecksichtigt unter anderem:

- unmittelbare Siege und Niederlagen
- Anzahl aktiver Escorts oder Drohnen
- Captures
- Core-Mobilitaet
- offene Linien des Core zu Eck-Sprungtoren
- Distanz des Core zu den naechsten Ecken
- blockierte Nachbarfelder des Core
- Naehe der Blockade zum Core
- Wiederholungszuege als Strafwert

Ab Close Battle kann die KI keine verbotenen Wiederholungszuege waehlen, weil sie nur die durch `RulesEngine` gefilterten legalen Zuege sieht.

## Ergebnisansicht

Nach Spielende zeigt Escape Vector:

- Gewinner oder Niederlage aus Spielerperspektive
- Statusgrund, zum Beispiel `Core reached a jump gate` oder `Core containment complete`
- Anzahl Halbzuege
- Anzahl geschlagener Figuren
- gespielte Rolle oder Modus
- bei Kampagnenmatches die Leveldaten fuer Fortschritt und Freischaltung

## Projektstruktur

Wichtige Verzeichnisse:

- `scripts/domain`: reine Spielregeln und Datenmodelle
- `scripts/game`: Controller, Presenter, KI, Audio, Multiplayer-Session
- `scripts/ui`: Screens, UI-Logik und Komponenten
- `scenes/game`: wiederverwendbare Spielbrett- und Figuren-Szenen
- `scenes/screens`: Hauptscreens
- `scenes/ui`: wiederverwendbare UI-Komponenten
- `data/levels`: Kampagnenlevel
- `data/tutorial`: Tutorialdaten
- `docs`: Regel- und Implementierungsdokumentation
- `server`: Flask-WebSocket-Relay fuer Online-PvP
- `tests`: Godot-Tests
- `builds/windows`: lokaler Windows-Export

## Setup Im Godot Editor

1. Godot 4.6 oder neuer starten.
2. Dieses Projektverzeichnis oeffnen.
3. Als Hauptszene ist `res://scenes/Main.tscn` konfiguriert.
4. Projekt starten.

Die Relay-URL kann im Editor unter dem ProjectSetting `escape_vector/online/relay_url` angepasst werden.

## Windows-Build

Ein Windows-Build liegt unter:

```text
builds/windows/EscapeVector-Windows.zip
```

Das ZIP enthaelt:

- `EscapeVector.exe`
- `EscapeVector.pck`
- `README-Windows.txt`

Start:

1. ZIP entpacken.
2. `EscapeVector.exe` und `EscapeVector.pck` im selben Ordner lassen.
3. `EscapeVector.exe` starten.

Manueller Windows-Export aus dem Projektroot:

```powershell
godot --headless --path . --export-release "Windows Desktop" "builds/windows/EscapeVector.exe"
```

## Relay Lokal Starten

### Windows

```powershell
cd server
.\start_relay_windows.ps1
```

Oder:

```bat
server\start_relay_windows.cmd
```

Firewall fuer Port 8787 oeffnen:

```powershell
cd server
.\open_firewall_windows.ps1 -Port 8787
```

### Debian Linux

```bash
cd server
chmod +x install_relay_debian.sh start_relay_debian.sh test_relay_debian.sh
./install_relay_debian.sh
./start_relay_debian.sh
```

Fuer systemd und Nginx liegen Vorlagen in:

```text
server/deploy/debian/
```

Fuer einen bestehenden Linux-Benutzer wie `valk`:

```text
server/deploy/debian/README_existing_user_valk.md
```

Produktionshinweis fuer v1:

```bash
gunicorn --workers 1 --threads 50 -b 0.0.0.0:8787 app:app
```

Nur ein Worker ist wichtig, weil die Raeume im Prozessspeicher liegen.

## Tests

Godot-Tests aus dem Projektroot:

```powershell
godot --headless --path . -s tests/run_tests.gd
```

Falls `godot` nicht im PATH liegt, den vollstaendigen Pfad zur Godot-Konsole verwenden.

Relay-Core-Tests unter Windows:

```powershell
cd server
.\test_relay_windows.ps1
```

Relay-Core-Tests unter Debian:

```bash
cd server
./test_relay_debian.sh
```

## Entwicklungsregeln

- Regelverhalten bleibt in `scripts/domain` und unabhaengig von Szenen und UI.
- Jede Regelveraenderung muss in `docs/rules_spec.md` dokumentiert werden.
- Neue Regelveraenderungen brauchen Tests in `tests/`.
- UI-Assets zur Laufzeit liegen unter `res://assets/ui/escape_vector/`.
- `scripts/ui/EscapeVectorUiAssets.gd` ist die zentrale Registry fuer UI-Assets.
- `contact_sheet_*.png` sind Referenzdateien und werden nicht zur Laufzeit geladen.
- UI-Texte bleiben echte Godot-Labels oder Buttons und werden nicht in Vollbild-PNGs gebacken.
