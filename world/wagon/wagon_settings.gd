class_name WagonSettings
extends Resource
## WagonSettings - Bauplan einer Werte-Datei für den Wagen (L3a): data/world/wagon.tres.

## Tempo auf der Fahrt, in Pixeln pro Sekunde.
@export_range(5.0, 200.0, 1.0) var speed := 38.0
## So lange wartet er nach dem Einsteigen, in Sekunden - bis dahin kann man wieder heraus.
@export_range(0.0, 5.0, 0.1) var board_time := 1.2
## So lange steht er nach dem Gespräch, bis das Tor offen ist, in Sekunden.
@export_range(0.0, 5.0, 0.1) var gate_time := 0.7
## So viele Pixel vor dem letzten Wegpunkt wird es dunkel, und alle steigen aus.
@export_range(0.0, 100.0, 1.0) var fade_distance := 16.0
## So stark rumpelt er beim Fahren, in Pixeln.
@export_range(0.0, 3.0, 0.1) var bump_height := 0.7
## So oft rumpelt er, in Stößen pro Sekunde.
@export_range(0.0, 20.0, 0.5) var bump_rate := 5.0
