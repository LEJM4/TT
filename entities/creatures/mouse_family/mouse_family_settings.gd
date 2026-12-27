class_name MouseFamilySettings
extends Resource
## MouseFamilySettings - Bauplan der Werte-Datei für die Mäusefamilie (L4c):
## data/creatures/mouse_family.tres.

## So weit hinter der Figur läuft die erste Maus, in Pixeln.
@export_range(4.0, 200.0, 1.0) var first_gap := 17.0
## So weit laufen sie voneinander, in Pixeln: neben Vater oder Mutter und zwischen den Kindern.
@export var gaps := Vector2(12.0, 8.5)
## So schnell laufen sie höchstens, in Pixeln pro Sekunde.
@export_range(10.0, 600.0, 1.0) var speed := 175.0
## So schnell laufen sie, wenn sie sich aufstellen oder einziehen, in Pixeln pro Sekunde.
@export_range(10.0, 600.0, 1.0) var line_speed := 62.0
## So viele Sekunden nach der vorigen kommt die nächste aus der Tür.
@export_range(0.0, 5.0, 0.05) var next_delay := 0.28
## Bilder je Pixel Weg.
@export_range(0.01, 2.0, 0.01) var steps_per_pixel := 0.16
## Stehen sie, hüpft ungefähr alle so viele Sekunden eine.
@export_range(0.2, 60.0, 0.1) var hop_every := 1.3
## So hoch, in Pixeln.
@export_range(0.0, 20.0, 0.5) var hop_height := 4.0
## Springt die Figur weiter als so viele Pixel - durch eine Tür -, kommen sie einzeln nach.
@export_range(10.0, 1000.0, 1.0) var door_jump := 60.0
