class_name OctopusSettings
extends EnemyStats
## OctopusSettings - Bauplan der Werte-Datei für den Tintenfisch (L2c): data/enemies/octopus.tres.

@export_group("Auftauchen")
## So lange ist er unter Wasser, bevor es wieder blubbert, in Sekunden.
@export_range(0.0, 20.0, 0.1) var hidden_time := 1.2
## So lange blubbert es, bevor er auftaucht, in Sekunden: Da sieht man, wo er kommt.
@export_range(0.0, 5.0, 0.05) var bubble_time := 0.7
## So lange braucht er zum Auftauchen und zum Abtauchen, in Sekunden.
@export_range(0.05, 3.0, 0.05) var rise_time := 0.28
@export_group("Spucken")
## So lange zielt er, bevor er spuckt, in Sekunden.
@export_range(0.0, 5.0, 0.05) var aim_time := 0.9
## So oft spuckt er, bevor er abtaucht.
@export_range(0, 9) var shots := 1
## Pause nach jedem Schuss, in Sekunden.
@export_range(0.0, 5.0, 0.05) var shot_pause := 0.8
## So weit sieht er, in Pixeln. Ist niemand so nah, taucht er wieder ab.
@export_range(10.0, 1000.0, 1.0) var sight := 210.0
