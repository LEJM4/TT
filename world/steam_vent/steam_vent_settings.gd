class_name SteamVentSettings
extends Resource
## SteamVentSettings - Werte einer Dampfdüse (L4b): der Takt, der Schaden, der Schubs.
##
## Dateien: data/world/steam_vent.tres für die Düsen im Takt, steam_vent_steady.tres für die, aus
## denen es ohne Pause zischt.

@export_group("Takt")
## So lange ist Ruhe, in Sekunden. 0: Es zischt ohne Pause.
@export_range(0.0, 20.0, 0.05) var rest_time := 1.6
## So lange zischt sie vorher leise, in Sekunden - die Zeit zum Stehenbleiben.
@export_range(0.05, 5.0, 0.05) var warn_time := 0.7
## So lange kommt heisser Dampf, in Sekunden.
@export_range(0.05, 20.0, 0.05) var blow_time := 1.1

@export_group("Treffer")
## Schaden je Treffer. 20 ist ein Herz.
@export_range(0.0, 100.0, 1.0) var damage := 10.0
## So viele Sekunden liegen zwischen zwei Treffern, wenn jemand im Dampf bleibt.
@export_range(0.05, 5.0, 0.05) var hit_interval := 0.7
## So weit stösst er einen zurück, in Pixeln - zu der Seite, von der man kam.
@export_range(0.0, 100.0, 1.0) var push_distance := 24.0
## So lange dauert das, in Sekunden.
@export_range(0.05, 1.0, 0.01) var push_time := 0.16
