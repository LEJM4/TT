class_name ClosingTimeSettings
extends Resource
## ClosingTimeSettings - Bauplan der Werte-Datei für die Szene am Feierabend (L4c):
## data/world/closing_time.tres. Alle Zeiten in Sekunden.

## So lange nach dem Einzug der Mäuse geht es los.
@export_range(0.0, 10.0, 0.1) var start_delay := 0.8
## So lange braucht die Kamera hinauf zur Uhr.
@export_range(0.1, 10.0, 0.1) var look_time := 1.6
## So lange rücken die Zeiger auf sechs vor.
@export_range(0.1, 10.0, 0.1) var turn_time := 2.0
## Ein Schlag, und so oft schlägt es.
@export_range(0.1, 5.0, 0.05) var gong_time := 0.55
@export_range(1, 12) var gongs := 6
## So lange strömen die Leute aus den Hallen.
@export_range(0.1, 20.0, 0.1) var yard_time := 5.0
## So lange rennt der Direktor.
@export_range(0.1, 20.0, 0.1) var rush_time := 2.4
## So lange blickt die Kamera über den Platz.
@export_range(0.1, 20.0, 0.1) var street_time := 3.0
## So schnell gehen die Leute heim, rennt Fritzis Mama, rennt der Direktor, in Pixeln pro Sekunde.
@export var speeds := Vector3(64.0, 108.0, 178.0)
## Dann ist es sechs, in Minuten seit Mitternacht.
@export_range(0, 1439) var closing_minutes := 1080
