class_name BouncePreviewSettings
extends Resource
## BouncePreviewSettings - Bauplan der Werte-Datei für die Vorschau beim Abprallen (L2b):
## data/player/bounce_preview.tres.

## Kantenlänge eines Punkts, in Pixeln.
@export_range(0.5, 4.0, 0.25) var dot_size := 1.0
## Abstand der Punkte, in Pixeln.
@export_range(2.0, 32.0, 0.5) var dot_gap := 6.0
## So schnell wandern sie, in Pixeln je Sekunde.
@export_range(0.0, 100.0, 1.0) var dot_speed := 12.0
## Farbe der Punkte.
@export var dot_color := Color(1.0, 0.98, 0.9)
## Farbe des Rands.
@export var outline_color := Color(0.1, 0.1, 0.12, 0.75)
## Halbe Breite des Rings am Ziel, in Pixeln.
@export_range(1.0, 32.0, 0.5) var ring_radius := 7.0
## Farbe des Rings am Ziel.
@export var ring_color := Color(1.0, 0.85, 0.35)
## Wände, an denen ein Wurf endet: Ebene 1 "world".
@export_flags_2d_physics var wall_mask := 1
## Halbe Breite eines Geschosses, in Pixeln: So knapp kommt es an einer Kante vorbei.
@export_range(0.0, 8.0, 0.25) var half_width := 1.5
