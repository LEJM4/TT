class_name WanderSettings
extends Resource
## WanderSettings - Werte für Figuren, die von selbst gehen (N2), etwa
## data/npcs/wander.tres. Benutzt vom Baustein Wander.

@export_group("Gehen")
## Tempo in Pixeln pro Sekunde - ein gemütlicher Gang.
@export var speed := 24.0

@export_group("Pausen")
## So lange steht die Figur an einem Wegpunkt mindestens, in Sekunden.
@export var pause_min := 2.0
## ... und höchstens.
@export var pause_max := 5.0
## So oft schaut sie sich dabei um, alle so viele Sekunden.
@export var look_interval := 1.3

@export_group("Umkreis")
## Ein neuer Punkt im Umkreis liegt mindestens so weit vom alten, als Anteil des Umkreises.
@export_range(0.0, 0.9, 0.05) var roam_min_share := 0.35

@export_group("Im Weg")
## Steht eine Figur näher als so viele Pixel vor ihr ...
@export var block_distance := 18.0
## ... und höchstens so weit neben ihrem Weg, in Pixeln, wartet sie.
@export var block_width := 10.0
## So lange wartet sie, dann kehrt sie um, in Sekunden. Auf dem Weg zum Schlafplatz
## wartet sie, bis der Weg frei ist.
@export var block_wait := 1.5
