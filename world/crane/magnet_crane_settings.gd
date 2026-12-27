class_name MagnetCraneSettings
extends Resource
## MagnetCraneSettings - Bauplan der Werte-Datei für den Magnetkran (L4a):
## data/world/magnet_crane.tres.

@export_group("Fahren")
## So schnell fährt er der Figur nach, in Pixeln je Sekunde. Eine Figur geht 80.
@export_range(5.0, 300.0, 1.0) var speed := 70.0
## So viele Sekunden schaut er voraus: Er fährt dorthin, wo die Figur gleich sein wird.
@export_range(0.0, 2.0, 0.05) var lead_time := 0.3
## So schnell fährt er zurück, wenn niemand da ist.
@export_range(5.0, 300.0, 1.0) var home_speed := 30.0
## So genau muss er über der Figur stehen, damit er zielt, in Pixeln.
@export_range(1.0, 64.0, 1.0) var aim_distance := 9.0
@export_group("Fallen lassen")
## So lange füllt sich der rote Kreis, bevor der Schrott fällt, in Sekunden.
@export_range(0.1, 5.0, 0.05) var aim_time := 0.85
## Diesen Anteil der Zeit fährt er beim Zielen noch nach; danach bleibt der Kreis liegen.
@export_range(0.0, 1.0, 0.05) var track_share := 0.35
## So lange fällt er, in Sekunden.
@export_range(0.05, 2.0, 0.01) var fall_time := 0.17
## Schaden für jeden, der im Kreis steht. Ein Herz sind 20.
@export_range(0.0, 200.0, 1.0) var damage := 10.0
## Halbe Breite des Kreises, in Pixeln.
@export_range(4.0, 80.0, 0.5) var radius := 16.0
## Verhältnis Höhe zu Breite: Der Kreis liegt flach am Boden.
@export_range(0.2, 1.0, 0.05) var flatness := 0.5
## So lange trifft der Aufschlag, in Sekunden.
@export_range(0.05, 1.0, 0.01) var strike_time := 0.12
## So weit stößt er weg, in Pixeln.
@export_range(0.0, 200.0, 1.0) var knockback := 22.0
## So lange dauert der Rückstoß, in Sekunden.
@export_range(0.05, 1.0, 0.01) var knockback_time := 0.18
## So weit ist der Aufschlag zu hören, in Kacheln.
@export_range(0.0, 20.0, 0.5) var noise_tiles := 5.0
@export_group("Aufheben")
## So lange bleibt der Schrott liegen, bevor der Magnet kommt, in Sekunden.
@export_range(0.0, 10.0, 0.05) var rest_time := 0.9
## So lange braucht der Magnet hinunter, in Sekunden.
@export_range(0.05, 5.0, 0.05) var lower_time := 0.5
## So lange braucht er mit dem Schrott wieder hinauf, in Sekunden.
@export_range(0.05, 5.0, 0.05) var lift_time := 0.7
@export_group("Maße")
## So hoch hängt der Magnet beim Fahren, in Pixeln.
@export_range(16.0, 200.0, 1.0) var high := 40.0
## So tief kommt er herunter.
@export_range(0.0, 200.0, 1.0) var low := 20.0
## So hoch liegt der Balken, in Pixeln.
@export_range(32.0, 300.0, 1.0) var beam_height := 84.0
