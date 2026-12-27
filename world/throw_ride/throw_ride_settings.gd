class_name ThrowRideSettings
extends Resource
## ThrowRideSettings - Bauplan der Werte-Datei für einen Flug in hohem Bogen (L2c):
## data/world/throw_ride.tres.

## So lange hält ihn der Werfer hoch, bevor es losgeht, in Sekunden.
@export_range(0.0, 5.0, 0.05) var hold_time := 0.9
## So hoch hält er ihn, in Pixeln über dem Boden.
@export_range(0.0, 200.0, 1.0) var hold_height := 42.0
## So lange steigt der Flieger, bis er aus dem Bild ist, in Sekunden.
@export_range(0.1, 5.0, 0.05) var rise_time := 0.75
## So hoch steigt er dabei, in Pixeln.
@export_range(10.0, 1000.0, 1.0) var rise_height := 210.0
## So weit fliegt er dabei zur Seite, in Pixeln.
@export_range(0.0, 1000.0, 1.0) var rise_distance := 90.0
## So hoch über dem Ziel taucht er wieder auf, in Pixeln.
@export_range(10.0, 1000.0, 1.0) var fall_height := 150.0
## So lange fällt er, in Sekunden.
@export_range(0.1, 5.0, 0.05) var fall_time := 0.6
## So lange nach der Ankunft fällt er erst - das Bild muss wieder hell sein -, in Sekunden.
@export_range(0.0, 5.0, 0.05) var fall_delay := 0.3
## So lange liegt er am Boden, bis er aufsteht, in Sekunden.
@export_range(0.0, 5.0, 0.05) var lie_time := 0.5
## Umdrehungen pro Sekunde im Flug.
@export_range(0.0, 10.0, 0.1) var spin := 2.2
