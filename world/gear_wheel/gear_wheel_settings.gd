class_name GearWheelSettings
extends Resource
## GearWheelSettings - Bauplan der Werte-Datei für die liegenden Zahnräder im Uhrturm (L4c):
## data/world/gear_wheel.tres.

## So lange braucht ein Rad mit reference_radius für eine Runde, in Sekunden. Größere brauchen
## länger, kleinere sind schneller: Alle Zähne laufen gleich schnell.
@export_range(0.5, 120.0, 0.1) var turn_time := 9.0
## Das ist sein Radius, in Pixeln.
@export_range(4.0, 400.0, 1.0) var reference_radius := 48.0
## So schnell läuft es nach einem Stun wieder an, in Runden je Sekunde und Sekunde.
@export_range(0.01, 20.0, 0.01) var acceleration := 0.6
## So viel weiter als sein Rand trägt es noch, in Pixeln.
@export_range(0.0, 16.0, 0.5) var rim := 3.0
