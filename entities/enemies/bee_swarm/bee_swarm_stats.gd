class_name BeeSwarmStats
extends Resource
## BeeSwarmStats - Werte des wütenden Bienenschwarms (T3).
##
## Eine Datei: data/enemies/bee_swarm.tres. Zum Vergleich: Die Figur geht 80 Pixel je
## Sekunde und sprintet 130; ein Herz sind 20 Leben.

@export_group("Jagd")
## So lange quillt er nach dem Zerstören aus dem Stock, bevor er losfliegt, in Sekunden.
@export_range(0.0, 3.0, 0.05) var start_delay := 0.5
## Tempo im Anflug, solange die Figur weiter weg ist als lose_tiles, in Pixeln je Sekunde:
## schneller, als sie geht - wer aus der Ferne wirft, entkommt ihm nicht im Gehen -,
## langsamer, als sie sprintet.
@export_range(10.0, 300.0, 1.0) var approach_speed := 110.0
## Tempo, sobald er die Figur einmal erreicht hat, in Pixeln je Sekunde: schneller, als sie
## geht, langsamer, als sie sprintet.
@export_range(10.0, 300.0, 1.0) var speed := 90.0
## So schnell ändert er Tempo und Richtung, in Pixeln je Sekunde im Quadrat - wenig
## heißt: Er wendet träge, ein Dash zur Seite schüttelt ihn kurz ab.
@export_range(10.0, 3000.0, 10.0) var acceleration := 320.0
## So lange verfolgt er die Figur, in Sekunden; dann verfliegt er.
@export_range(1.0, 60.0, 0.5) var chase_time := 15.0
## Erreicht hat er die Figur, sobald sie ihm einmal so nah ist, in Kacheln. Ist sie danach
## weiter weg - oder ist sie unsichtbar, auch schon im Anflug - ...
@export_range(1.0, 30.0, 0.5) var lose_tiles := 8.0
## ... und das so lange, in Sekunden, gibt er auf und verfliegt.
@export_range(0.0, 10.0, 0.1) var lose_time := 1.0

@export_group("Stich")
## Schaden je Stich: ein Viertel Herz.
@export_range(0.0, 100.0, 0.5) var sting_damage := 5.0
## Höchstens ein Stich je Figur in dieser Zeit, in Sekunden.
@export_range(0.1, 10.0, 0.05) var sting_interval := 1.0

@export_group("Aussehen")
## So viele Bienen malt er.
@export_range(1, 30) var bee_count := 10
## So weit schwirren die Bienen um seine Mitte, in Pixeln.
@export_range(1.0, 24.0, 0.5) var spread := 7.0
## So hoch über dem Boden schwirrt er, in Pixeln; sein Schatten bleibt am Boden.
@export_range(0.0, 24.0, 0.5) var hover_height := 8.0
## So lange dauert das Verfliegen am Ende, in Sekunden.
@export_range(0.1, 5.0, 0.1) var disperse_time := 1.5
## Aussehen der Bienen - dieselbe Datei wie für die Bienen am Stock.
@export var look: BeeSettings
## Name der Zeile in der Debug-Anzeige; leer: keine Zeile.
@export var debug_name := "Schwarm"
