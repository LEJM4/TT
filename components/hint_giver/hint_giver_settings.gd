class_name HintGiverSettings
extends Resource
## HintGiverSettings - Werte für einen Begleiter, der Tipps gibt (L1d), etwa
## data/companions/bear_hints.tres.

## So nah muss die Spielfigur sein, um ihn zu fragen, in Pixeln von Mitte zu Mitte.
@export_range(0.0, 100.0, 1.0) var ask_distance := 30.0
## Ohne Sprechblase zeigt er E nur, wenn die Figur ihn ansieht: Ihr Blick darf
## höchstens so viele Grad an ihm vorbeigehen.
@export_range(0.0, 180.0, 5.0) var look_angle := 50.0
## So viele Sekunden blickt er nach dem Tipp noch in die Richtung des Ziels.
@export_range(0.0, 10.0, 0.5) var look_time := 2.0
