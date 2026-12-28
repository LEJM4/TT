class_name ContestSettings
extends Resource
## ContestSettings - Bauplan der Werte-Datei für das Wettwerfen (L2b): data/world/contest.tres.

## So lange dauert es, in Sekunden.
@export_range(10.0, 180.0, 1.0) var duration := 30.0
## So viele Sekunden wird vorher gezählt.
@export_range(1, 5) var countdown := 3
## So lange bleibt "Schluss!" stehen, bevor der Gegner spricht, in Sekunden.
@export_range(0.0, 5.0, 0.1) var end_pause := 1.4
## So viele Wurfsterne hat jeder am Anfang mindestens.
@export_range(1, 30) var start_ammo := 10
## So lange liegt eine getroffene Scheibe, in Sekunden.
@export_range(0.2, 20.0, 0.1) var down_time := 2.4
## So viele Punkte kostet es die Figur, wenn sie danebenwirft; nie unter null (27.12.2026). 0: nichts.
@export_range(0, 10) var miss_points := 1
@export_group("Der Gegner")
## So lange braucht er von einem Wurf zum nächsten, in Sekunden, wenn es unentschieden steht.
@export_range(0.2, 10.0, 0.05) var throw_pause := 1.9
## So viel schwankt das, als Anteil.
@export_range(0.0, 0.9, 0.05) var throw_spread := 0.3
## So oft trifft er, als Anteil.
@export_range(0.0, 1.0, 0.05) var hit_chance := 0.8
## So schnell fliegt sein Wurf, in Pixeln je Sekunde.
@export_range(50.0, 600.0, 5.0) var throw_speed := 170.0
## Liegt er zurück, wirft er schneller: Faktor auf die Pause bei lead_range Punkten Rückstand.
@export_range(0.2, 1.0, 0.05) var behind_factor := 0.75
## Führt er, wird er träge: Faktor auf die Pause bei lead_range Punkten Vorsprung.
@export_range(1.0, 4.0, 0.05) var ahead_factor := 1.6
## Ab so vielen Punkten Abstand gelten die beiden Faktoren ganz.
@export_range(1, 20) var lead_range := 4
## Ab so viel Vorsprung gibt er an, statt zu werfen.
@export_range(1, 20) var boast_lead := 4
## So lange gibt er an, in Sekunden.
@export_range(0.0, 10.0, 0.1) var boast_time := 2.2
## Nach jeder Niederlage der Figur wird er so viel langsamer, als Anteil.
@export_range(0.0, 1.0, 0.01) var ease_per_loss := 0.15
## Höchstens so viel langsamer.
@export_range(0.0, 2.0, 0.05) var ease_max := 0.6
@export_group("Krüge")
## Von so viel der Zeit an schummelt er: 0,5 heißt ab der Hälfte.
@export_range(0.0, 1.0, 0.05) var cheat_from := 0.5
## Alle so viele Sekunden wirft er einen Krug in die Bahn.
@export_range(0.5, 30.0, 0.1) var jug_pause := 4.0
## Höchstens so viele stehen zugleich im Weg.
@export_range(0, 10) var jug_limit := 3
@export_group("Goldene Scheibe")
## So viele Punkte zählt sie.
@export_range(1, 10) var golden_points := 3
## Alle so viele Sekunden zeigt sie sich.
@export_range(1.0, 60.0, 0.5) var golden_pause := 13.0
## So lange bleibt sie, in Sekunden.
@export_range(1.0, 30.0, 0.5) var golden_time := 5.0
