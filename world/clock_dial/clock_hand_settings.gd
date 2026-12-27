class_name ClockHandSettings
extends Resource
## ClockHandSettings - Bauplan der Werte-Datei für einen Zeiger, der über das Zifferblatt fegt
## (L4c): data/world/clock_hand.tres.

## Schaden, wenn er jemanden erwischt. 20 ist ein Herz.
@export_range(0.0, 1000.0, 1.0) var damage := 10.0
## Sekunden, bis er denselben noch einmal trifft.
@export_range(0.05, 10.0, 0.05) var hit_pause := 0.9
## So weit schubst er einen mit, in Pixeln.
@export_range(0.0, 200.0, 1.0) var push := 22.0
## So lange dauert das, in Sekunden.
@export_range(0.05, 1.0, 0.01) var push_time := 0.16
## So schnell kommt er auf Tempo und wieder zum Stehen, in Runden je Sekunde und Sekunde.
@export_range(0.01, 20.0, 0.01) var acceleration := 0.35
## So hoch über dem Boden fegt er, in Pixeln.
@export_range(0.0, 30.0, 0.5) var height := 5.0
