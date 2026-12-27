class_name PendulumSettings
extends Resource
## PendulumSettings - Bauplan der Werte-Datei für ein Pendel über einem Steg (L4c):
## data/world/pendulum.tres.

@export_group("Schwung")
## So lange braucht es hin und zurück, in Sekunden.
@export_range(0.2, 20.0, 0.05) var swing_time := 2.6
## So weit schwingt es zu jeder Seite, in Pixeln.
@export_range(4.0, 400.0, 1.0) var reach := 52.0
## So lang ist seine Stange, in Pixeln.
@export_range(20.0, 600.0, 1.0) var rod := 120.0
## So hoch hängt es ganz unten über dem Boden, in Pixeln.
@export_range(0.0, 60.0, 0.5) var clearance := 3.0

@export_group("Treffer")
## Schaden. 20 ist ein Herz.
@export_range(0.0, 1000.0, 1.0) var damage := 10.0
## So weit schubst es einen mit, in Pixeln.
@export_range(0.0, 200.0, 1.0) var push := 34.0
## So lange dauert das, in Sekunden.
@export_range(0.05, 1.0, 0.01) var push_time := 0.2
