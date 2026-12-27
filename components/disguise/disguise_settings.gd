class_name DisguiseSettings
extends Resource
## DisguiseSettings - Bauplan einer Werte-Datei fürs Verkleiden (L3b): data/player/disguise.tres.

## Effekt beim Umziehen, etwa eine kleine Wolke. Leer: keiner.
@export var effect: EffectData
## Ort des Effekts, von der Figur aus in Pixeln.
@export var effect_offset := Vector2(0.0, -4.0)
## So lange dauert es bis zum nächsten Umziehen, in Sekunden.
@export_range(0.0, 5.0, 0.05) var pause := 0.4
## Hinweis oben im Bild, sobald die Figur eine Verkleidung bekommt. Leer: keiner.
@export var notice_kind := "Verkleidung"
## Darunter: zuerst der Name der Verkleidung, dann die Taste.
@export var notice_text := "%s: Taste %s"
