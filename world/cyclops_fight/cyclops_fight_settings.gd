class_name CyclopsFightSettings
extends Resource
## CyclopsFightSettings - Bauplan der Werte-Datei für die Regie des Kampfs gegen den Zyklopen (L2c):
## data/world/cyclops_fight.tres.

## Sooft muss man ihm die Brille aufsetzen; beim letzten Mal bleibt sie sitzen.
@export_range(1, 9) var rounds := 3
## So lange schaut er durch das Glas, bevor er etwas sagt, in Sekunden.
@export_range(0.0, 10.0, 0.1) var fit_pause := 1.0
## So lange schüttelt er sie ab, in Sekunden.
@export_range(0.1, 10.0, 0.1) var shake_time := 1.0
## Beim letzten Mal schaut er so lange, in Sekunden.
@export_range(0.0, 10.0, 0.1) var see_pause := 2.0
## So weit fliegt die Brille mindestens und höchstens, in Pixeln.
@export var glasses_distance := Vector2(52.0, 96.0)
## So weit folgt die Kamera im Kampf der Figur, zur Seite und nach unten: 0 bleibt sie in der Mitte
## des Platzes, 1 bei der Figur.
@export var camera_share := Vector2(0.4, 0.1)
## Ist so lange niemand mehr da, hört er auf, in Sekunden.
@export_range(0.5, 20.0, 0.5) var empty_time := 2.0
## So lange braucht er aus der Höhle zu seinem Platz, in Sekunden.
@export_range(0.0, 10.0, 0.1) var walk_out_time := 1.1
