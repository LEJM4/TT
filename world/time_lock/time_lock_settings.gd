class_name TimeLockSettings
extends Resource
## TimeLockSettings - Werte eines Zeitschlosses (L4b): wie schnell sein Zeiger läuft und wie genau
## man ihn anhalten muss.
##
## Dateien: data/world/time_lock_door.tres für die Tür zum Büro, time_lock_safe.tres für den Tresor.

## So lange braucht der Zeiger einmal herum, in Sekunden.
@export_range(0.5, 60.0, 0.1) var turn_time := 5.0
## Auf dieser Zahl muss er stehen bleiben.
@export_range(1.0, 12.0, 0.5) var goal_hour := 6.0
## So viele Stunden darf er danebenliegen, nach beiden Seiten.
@export_range(0.05, 3.0, 0.05) var tolerance := 0.8
## Nach jedem Fehlversuch läuft er so viel langsamer: 1,2 heisst ein Fünftel mehr Zeit. 1: nie.
@export_range(1.0, 3.0, 0.05) var easier_factor := 1.2
## Langsamer als so wird er nicht, in Sekunden je Runde.
@export_range(0.5, 60.0, 0.1) var slowest_turn := 8.0
