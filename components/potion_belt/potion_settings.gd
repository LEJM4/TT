class_name PotionSettings
extends Resource
## PotionSettings - Werte-Datei für den Baustein PotionBelt (Z2).
##
## Die Spielfigur hat data/player/potion_belt.tres. Was ein Trank heilt, steht beim Trank.

## So lange dauert es, bis die nächste Flasche an der Reihe ist, in Sekunden.
@export var pause := 0.8
## In dieser Zeit füllen sich die Herzen, in Sekunden. 0: sofort.
@export var heal_time := 0.5
@export_group("Bild")
## Effekt beim Trinken; er bleibt an der Figur. Leer: keiner.
@export var effect: EffectData
## Ort des Effekts, von der Figur aus in Pixeln.
@export var effect_offset := Vector2.ZERO
@export_group("Hinweis")
## Obere Zeile des Hinweises beim allerersten Trank. Leer: kein Hinweis.
@export var notice_kind := ""
## Untere Zeile; %s ist die Taste.
@export var notice_text := "%s"
## Merker im Spielstand: Der Hinweis stand schon da, und das HUD zeigt den Platz.
@export var known_flag: StringName = &"potion_known"
