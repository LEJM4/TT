class_name LootToastSettings
extends Resource
## LootToastSettings - Werte der Beute-Einblendung über der Figur (05.12.2026).
##
## Die Werte stehen in data/ui/loot_toast.tres.
## Ändern: die .tres-Datei im Dateisystem doppelklicken und im Inspektor anpassen.
## Pixel heißt hier, wenn nicht anders gesagt, Pixel des Bildes wie im HUD.

@export_group("Text")
## Text einer Zeile: {name} wird zum Namen des Gegenstands, {count} zur Menge.
@export var line_format := "{name} {count}x"
## Text, wenn ein Gegenstand nicht mehr ins Inventar passt.
@export var full_text := "Inventar voll"
## Text, wenn die Figur davon schon so viele trägt, wie sie darf, etwa drei Heiltränke (Z2).
@export var limit_text := "Mehr trägst du nicht"
## Schriftgröße in Pixeln; die Schrift des Pakets bleibt bei 9 scharf.
@export var font_size := 9
## Farbe des Textes.
@export var text_color := Color(1.0, 1.0, 1.0)
## Farbe der Zeile "Inventar voll".
@export var full_color := Color(1.0, 0.35, 0.3)
## Farbe des Rands um den Text.
@export var outline_color := Color(0.0, 0.0, 0.0)
## Breite des Rands um den Text, in Pixeln; 0 schaltet ihn ab.
@export_range(0, 4) var outline_size := 1

@export_group("Zeit")
## So lange steht eine Zeile, in Sekunden - Ein- und Ausblenden eingeschlossen.
## Kommt derselbe Gegenstand nach, beginnt die Zeit von vorn.
@export_range(0.2, 10.0, 0.05) var duration := 1.6
## So lange blendet eine Zeile am Ende aus, in Sekunden.
@export_range(0.0, 2.0, 0.05) var fade_time := 0.4
## So lange blendet eine Zeile am Anfang ein, in Sekunden.
@export_range(0.0, 1.0, 0.01) var fade_in_time := 0.1

@export_group("Lage")
## Ort der untersten Zeile, vom Mittelpunkt der Figur aus, in Pixeln der Welt -
## über der Taste E, die dort beim Bedienen steht.
@export var offset := Vector2(0.0, -27.0)
## Maßstab gegenüber der Welt: 0,5 zeigt Schrift und Symbol bei Zoom 2 so groß wie im HUD.
@export_range(0.25, 2.0, 0.25) var world_scale := 0.5
## Höchstens so viele Zeilen zugleich; kommt eine dazu, weicht die älteste.
@export_range(1, 10) var max_rows := 4
## Höhe einer Zeile in Pixeln.
@export var row_height := 17.0
## Größe des Symbols in Pixeln; die Symbole des Pakets sind 16 groß.
@export var icon_size := 16.0
## Abstand zwischen Symbol und Text, in Pixeln.
@export var icon_gap := 2.0
## So schnell rücken die Zeilen nach oben, wenn unten eine neue erscheint, in Pixeln je Sekunde.
@export var slide_speed := 120.0
