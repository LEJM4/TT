class_name SpotMoverSettings
extends Resource
## SpotMoverSettings - Bauplan einer Werte-Datei für SpotMover (L3a): data/npcs/spot_mover.tres.

## Tempo in Pixeln pro Sekunde.
@export_range(1.0, 200.0, 1.0) var speed := 48.0
## Gilt die Bedingung schon so kurz nach dem Betreten des Levels, in Sekunden, steht die
## Figur gleich an ihrem Platz, statt hinzulaufen.
@export_range(0.0, 5.0, 0.1) var place_within := 1.0
## Näher als so viele Pixel am Platz ist sie da.
@export_range(0.5, 16.0, 0.5) var arrive_distance := 1.0
