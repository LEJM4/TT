class_name SeaCrossingSettings
extends Resource
## SeaCrossingSettings - Bauplan der Werte-Datei für die Überfahrt (L2c):
## data/world/sea_crossing.tres.

@export_group("Fahrt")
## So lange dauert sie, in Sekunden.
@export_range(5.0, 300.0, 1.0) var duration := 48.0
## So schnell zieht das Meer vorbei, in Pixeln pro Sekunde.
@export_range(0.0, 300.0, 1.0) var speed := 44.0
## So lange nach dem Ablegen geschieht noch nichts, in Sekunden.
@export_range(0.0, 60.0, 0.5) var calm_time := 4.0
## So lange vor dem Ende ist Ruhe: Land in Sicht, in Sekunden.
@export_range(0.0, 60.0, 0.5) var landing_time := 4.0

@export_group("Felsbrocken")
## Pause zwischen zwei Brocken, am Anfang und am Ende der Fahrt, in Sekunden.
@export var boulder_pause := Vector2(4.6, 2.6)
## So viele davon treffen das Boot, 0 bis 1; die anderen platschen daneben.
@export_range(0.0, 1.0, 0.05) var deck_share := 0.65
## So weit neben der Figur schlägt er höchstens ein, in Pixeln.
@export_range(0.0, 100.0, 1.0) var spread := 9.0

@export_group("Tintenfische")
## Zu diesen Zeiten tauchen welche auf, in Sekunden nach dem Ablegen.
@export var octopus_times: Array[float] = [9.0, 21.0, 33.0]
## So viele sind es dann jeweils.
@export var octopus_counts: Array[int] = [1, 1, 2]
## So oft taucht jeder auf, bevor er aufgibt.
@export_range(1, 20) var octopus_runs := 3

@export_group("Kamera")
## So weit schaukelt das Bild, in Pixeln.
@export_range(0.0, 10.0, 0.1) var sway := 1.5
## So stark ruckt es, wenn ein Brocken einschlägt, in Pixeln.
@export_range(0.0, 30.0, 0.5) var kick := 5.0
