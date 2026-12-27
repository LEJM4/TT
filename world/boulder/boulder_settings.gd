class_name BoulderSettings
extends Resource
## BoulderSettings - Bauplan der Werte-Datei für einen Felsbrocken im Flug (L2a):
## data/world/boulder.tres.

## So lange fliegt er, in Sekunden.
@export_range(0.2, 10.0, 0.1) var flight_time := 1.9
## So hoch steigt er über die Strecke, in Pixeln.
@export_range(0.0, 400.0, 1.0) var peak_height := 104.0
## So hoch über dem Boden beginnt er, in Pixeln - etwa in den Händen des Zyklopen.
@export_range(0.0, 100.0, 1.0) var start_height := 26.0
## So viele Umdrehungen macht er im Flug.
@export_range(-10.0, 10.0, 0.25) var turns := 1.5
## Halbe Breite seines Schattens am Boden, in Pixeln.
@export_range(1.0, 60.0, 0.5) var shadow_radius := 11.0
## So weit ist der Aufschlag zu hören, in Kacheln.
@export_range(0.0, 40.0, 0.5) var impact_tiles := 12.0
