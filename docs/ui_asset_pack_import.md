# Escape Vector – Godot UI Asset Pack

Dieses Paket enthält einzeln exportierte PNG-UI-Elemente für ein Godot-4-Projekt: Panels, Buttons, HUD-Leisten, Board-Zellen, Spielfiguren, Icons, VFX, Kampagnenknoten und Rollen-Karten.

## Import in Godot

1. Kopiere den Ordner `png/` nach `res://assets/ui/escape_vector/`.
2. Für Panels, Buttons, Badges und Cards empfiehlt sich `StyleBoxTexture` oder `TextureRect`.
3. Nutze bei Dateien mit `_9slice_` die angegebenen Slice-Margins aus `manifest.json`.
4. Füge Button-Texte nicht in die PNGs ein, sondern als Godot-Label/Button-Text. So bleiben Lokalisierung und responsive UI sauber.
5. Board-Zellen, Figuren und VFX können als `Sprite2D`, `TextureRect` oder `TextureButton` verwendet werden.

## Empfohlene Godot-Zuordnung

- `button_primary_*`: Button normal/hover/pressed/disabled Texturen.
- `panel_*_9slice_*`: Dialoge, Tooltips, HUD-Flächen.
- `cell_*`: BoardCell-Zustände.
- `piece_*`: Spielfiguren für Core, Escort und Blockade.
- `vfx_*`: Overlays für Auswahl, Zugpfad, Capture und Hypergate.
- `icon_*`: TextureButton Icons.
- `campaign_*`: Kampagnenkarte.

## 9-Slice Beispiel

Für `panel_hologlass_9slice_1024x512.png`:

```gdscript
var style := StyleBoxTexture.new()
style.texture = preload("res://assets/ui/escape_vector/panel_hologlass_9slice_1024x512.png")
style.texture_margin_left = 64
style.texture_margin_top = 64
style.texture_margin_right = 64
style.texture_margin_bottom = 64
$Panel.add_theme_stylebox_override("panel", style)
```

## Hinweis

Die PNGs sind als fiktionale Sci-Fi-Rendergrafiken mit transparenten Hintergründen angelegt. Für ein final veröffentlichtes Spiel solltest du später ausgewählte Assets manuell nachpolieren, testen und ggf. als Texture Atlases optimieren.
