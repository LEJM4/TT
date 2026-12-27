class_name BoulderStrikeSettings
extends Resource
## BoulderStrikeSettings - Bauplan der Werte-Datei für den Aufschlag eines Felsbrockens (L2c):
## data/world/boulder_strike.tres.

## Schaden für jeden, der im Kreis steht. Ein Herz sind 20.
@export_range(0.0, 200.0, 1.0) var damage := 20.0
## Halbe Breite des roten Kreises, in Pixeln. Getroffen wird, wer die Füße darin hat.
@export_range(4.0, 80.0, 0.5) var radius := 15.5
## Verhältnis Höhe zu Breite: Der Kreis liegt flach am Boden.
@export_range(0.2, 1.0, 0.05) var flatness := 0.5
## So lange trifft der Aufschlag, in Sekunden.
@export_range(0.05, 1.0, 0.01) var strike_time := 0.12
## So weit stößt er weg, in Pixeln.
@export_range(0.0, 200.0, 1.0) var knockback := 26.0
## So lange dauert der Rückstoß, in Sekunden.
@export_range(0.05, 1.0, 0.01) var knockback_time := 0.18
