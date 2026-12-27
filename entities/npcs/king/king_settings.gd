class_name KingSettings
extends Resource
## KingSettings - Bauplan der Werte-Datei für den König (L3c): data/npcs/king.tres.

## So lange isst er, in Sekunden.
@export_range(0.0, 30.0, 0.1) var eat_time := 3.0
## So oft wechselt sein Bild, solange er hungrig ist, in Bildern pro Sekunde.
@export_range(0.1, 20.0, 0.1) var hungry_rate := 2.4
## So oft beim Essen.
@export_range(0.1, 20.0, 0.1) var eat_rate := 4.0
## So oft im Schlaf - sein Bauch hebt und senkt sich.
@export_range(0.1, 20.0, 0.1) var sleep_rate := 0.9
