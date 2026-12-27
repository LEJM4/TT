class_name RescueSettings
extends Resource
## RescueSettings - Bauplan der Werte-Datei für die Rettung der Drachenmutter (L3c):
## data/world/dragon_rescue.tres.

## So schnell fliegt der Babydrache herein, in Pixeln pro Sekunde.
@export_range(10.0, 400.0, 1.0) var kid_speed := 105.0
## So schnell kommt der Hauptmann herein.
@export_range(10.0, 400.0, 1.0) var captain_speed := 72.0
## Vom letzten zerbrochenen Pfeiler, bis sie sich aufrichtet, in Sekunden.
@export_range(0.0, 10.0, 0.1) var break_pause := 0.7
## So lange brüllt sie, in Sekunden.
@export_range(0.1, 10.0, 0.1) var roar_time := 1.7
## So lange danach spricht sie, in Sekunden.
@export_range(0.0, 10.0, 0.1) var calm_time := 0.9
## So lange dauert das Abheben, bis man im Dorf ist, in Sekunden.
@export_range(0.1, 10.0, 0.1) var flight_time := 1.3
## Ist nach der Rettung niemand mehr so nah, ist sie schon vorausgeflogen, in Pixeln.
@export_range(100.0, 4000.0, 10.0) var leave_distance := 520.0
