class_name TimekeeperFightSettings
extends Resource
## TimekeeperFightSettings - Bauplan der Werte-Datei für die Regie des Kampfs gegen den Taktgeber
## (L4c): data/world/timekeeper_fight.tres.

## So oft muss er ablaufen.
@export_range(1, 9) var rounds := 3
## Dorthin rückt die Uhr nach jeder Runde: Stunden und Minuten. Die letzte ist sechs Uhr.
@export var times: Array[Vector2i] = [Vector2i(17, 57), Vector2i(17, 59), Vector2i(18, 0)]
## Mit dieser Zeit beginnt es.
@export var start_time := Vector2i(17, 55)
## So lange zieht er sich vor einer Runde auf, in Sekunden.
@export_range(0.0, 10.0, 0.1) var wind_time := 1.1
## So lange rücken die Zeiger nach einer Runde vor, in Sekunden.
@export_range(0.1, 10.0, 0.1) var slow_time := 2.0
## So lange blickt die Kamera zum größten Zahnrad, wenn es dort piepst, in Sekunden.
@export_range(0.1, 10.0, 0.1) var listen_time := 1.9
## So lange dauert ein Schlag, wenn es sechs schlägt, in Sekunden, und so oft schlägt es.
@export_range(0.1, 5.0, 0.05) var gong_time := 0.75
@export_range(0, 12) var gongs := 3
## So lange schlüpft der Kuckuck heraus, bevor er spricht, in Sekunden.
@export_range(0.0, 10.0, 0.1) var cuckoo_time := 0.9
## So weit folgt die Kamera im Kampf der Figur, zur Seite und nach oben und unten: 0 bleibt sie in
## der Mitte des Zifferblatts, 1 bei der Figur.
@export var camera_share := Vector2(0.3, 0.5)
## So viele Pixel rückt sie nach oben, solange die Uhrzeit im Bild steht - sonst stünde sie vor ihm.
@export_range(0.0, 80.0, 1.0) var call_shift := 30.0
## Ab hier - als Teil des Radius - gilt das Zifferblatt als betreten.
@export_range(0.1, 1.2, 0.01) var enter_share := 0.84
## Ist so lange niemand mehr da, hört er auf, in Sekunden.
@export_range(0.5, 20.0, 0.5) var empty_time := 2.0
