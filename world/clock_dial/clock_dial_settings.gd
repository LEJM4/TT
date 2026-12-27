class_name ClockDialSettings
extends Resource
## ClockDialSettings - Bauplan der Werte-Datei für das große Zifferblatt am Boden (L4c):
## data/world/clock_dial.tres.

## Schaden, wenn es in einem Feld einschlägt. 20 ist ein Herz.
@export_range(0.0, 1000.0, 1.0) var damage := 20.0
## So lange trifft ein Einschlag, in Sekunden.
@export_range(0.02, 1.0, 0.01) var strike_time := 0.1
## So weit schubst er einen weg, in Pixeln.
@export_range(0.0, 200.0, 1.0) var push := 12.0
## So lange dauert das, in Sekunden.
@export_range(0.05, 1.0, 0.01) var push_time := 0.12
## So schmal ist der Streifen am Rand eines Felds, der noch nicht trifft, in Pixeln. Mit 7 zählen
## die Füße: Wer sie gerade aus dem Licht hat, dem geschieht nichts.
@export_range(0.0, 20.0, 0.5) var edge := 7.0
## Farbe über einem Feld, sobald es warnt.
@export var warn_color := Color(1.0, 0.5, 0.16, 0.42)
## So lange blitzt es nach dem Einschlag, in Sekunden.
@export_range(0.0, 2.0, 0.02) var flash_time := 0.16
