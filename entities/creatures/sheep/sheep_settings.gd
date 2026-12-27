class_name SheepSettings
extends Resource
## SheepSettings - Bauplan der Werte-Datei für ein Schaf (L2a): data/creatures/sheep.tres.

@export_group("Grasen")
## Tempo beim Grasen, in Pixeln pro Sekunde.
@export_range(2.0, 100.0, 1.0) var stroll_speed := 14.0
## So weit geht es dabei höchstens am Stück, in Pixeln.
@export_range(0.0, 100.0, 1.0) var stroll_distance := 22.0
## So lange frisst es dazwischen: mindestens, in Sekunden.
@export_range(0.0, 30.0, 0.1) var graze_min := 2.0
## Höchstens so lange, in Sekunden.
@export_range(0.0, 30.0, 0.1) var graze_max := 6.0

@export_group("Erschrecken")
## So lange zuckt es zusammen, bevor es losrennt, in Sekunden.
@export_range(0.0, 2.0, 0.01) var startle_time := 0.16
## So hoch springt es dabei, in Pixeln.
@export_range(0.0, 20.0, 0.5) var hop_height := 5.0
## Tempo auf der Flucht, in Pixeln pro Sekunde.
@export_range(10.0, 300.0, 1.0) var run_speed := 84.0
## So weit rennt es, in Kacheln.
@export_range(0.5, 20.0, 0.25) var run_tiles := 4.5
## So lange verschnauft es danach, in Sekunden. Erschrecken lässt es sich trotzdem.
@export_range(0.0, 10.0, 0.1) var calm_time := 0.8

@export_group("Pferch")
## Ab hier sieht es das offene Gatter und rennt hinein, statt weiterzufliehen, in Kacheln.
@export_range(0.0, 20.0, 0.25) var gate_tiles := 5.0
## Aber nur, wenn das Gatter höchstens so weit neben der Fluchtrichtung liegt, in Grad.
@export_range(0.0, 180.0, 1.0) var gate_angle := 80.0
