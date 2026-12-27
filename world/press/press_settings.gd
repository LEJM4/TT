class_name PressSettings
extends Resource
## PressSettings - Werte einer Presse (L4b): der Takt, der Schaden, die Fläche.
##
## Dateien: data/world/press.tres für die Pressen im Presswerk, stamp.tres für den Stempel in der
## Packhalle.

@export_group("Takt")
## So lange bleibt sie oben, in Sekunden.
@export_range(0.1, 20.0, 0.05) var up_time := 1.3
## So lange zittert sie vorher, in Sekunden.
@export_range(0.0, 5.0, 0.05) var warn_time := 0.5
## So schnell fällt sie, in Sekunden.
@export_range(0.03, 2.0, 0.01) var fall_time := 0.12
## So lange bleibt sie unten, in Sekunden.
@export_range(0.0, 5.0, 0.05) var down_time := 0.35
## So lange dauert der Weg nach oben, in Sekunden.
@export_range(0.05, 5.0, 0.05) var lift_time := 0.55

@export_group("Treffer")
## Schaden für Figuren. 20 ist ein Herz. 0: Sie tut nicht weh, meldet aber, wen sie erwischt hat.
@export_range(0.0, 1000.0, 1.0) var damage := 20.0
## Schaden für Gegner: Auch Roboter passen nicht darunter.
@export_range(0.0, 1000.0, 1.0) var enemy_damage := 60.0
## So weit stösst sie einen hinaus, über ihren Rand hinweg, in Pixeln.
@export_range(0.0, 100.0, 1.0) var push_margin := 8.0
## So lange dauert das, in Sekunden.
@export_range(0.05, 1.0, 0.01) var push_time := 0.16
## So weit ist der Aufschlag zu hören, in Kacheln.
@export_range(0.0, 30.0, 0.5) var noise_tiles := 0.0

@export_group("Bild")
## So hoch hängt sie, in Pixeln.
@export_range(4.0, 120.0, 1.0) var height := 44.0
