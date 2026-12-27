class_name AmbushSettings
extends Resource
## AmbushSettings - Bauplan einer Werte-Datei für den Hinterhalt (L3b): data/world/guard_ambush.tres.

@export_group("Verstecken")
## So lange hat die Figur Zeit, ins Fass zu kommen, in Sekunden.
@export_range(1.0, 30.0, 0.5) var hide_time := 7.0
## So lange bleibt es still, wenn sie drin sitzt, in Sekunden.
@export_range(0.0, 5.0, 0.1) var quiet_time := 0.9

@export_group("Wachen")
## Tempo der Wachen, in Pixeln pro Sekunde.
@export_range(5.0, 200.0, 1.0) var walk_speed := 46.0
## Tempo, wenn sie zum Fass eilen, in Pixeln pro Sekunde.
@export_range(5.0, 200.0, 1.0) var rush_speed := 78.0
## Die zweite Wache kommt so viel später herein, in Sekunden.
@export_range(0.0, 3.0, 0.1) var second_guard_delay := 0.5
## Nach so vielen Sekunden schauen sie woandershin.
@export_range(0.1, 5.0, 0.1) var look_time := 0.8
## So lange gehen sie schon zur Tür, bis der Drache kommt, in Sekunden.
@export_range(0.0, 5.0, 0.1) var leave_time := 0.6

@export_group("Drache")
## Tempo des Drachen, in Pixeln pro Sekunde.
@export_range(10.0, 300.0, 1.0) var dragon_speed := 95.0
## So lange kichert er, bevor die Wachen ihn hören, in Sekunden.
@export_range(0.0, 5.0, 0.1) var giggle_time := 1.1

@export_group("Fass")
## So lange wackelt das Fass, bevor es zerbricht, in Sekunden.
@export_range(0.0, 5.0, 0.1) var shake_time := 0.9
## So weit wackelt es, in Grad.
@export_range(0.0, 30.0, 0.5) var shake_angle := 7.0
