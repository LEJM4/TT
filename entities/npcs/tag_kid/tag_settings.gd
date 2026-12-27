class_name TagSettings
extends Resource
## TagSettings - Bauplan einer Werte-Datei fürs Fangen (L3b): data/npcs/tag_kid.tres.

@export_group("Spiel")
## So oft muss man das Kind fangen.
@export_range(1, 10, 1) var catches := 3
## So lange hat man dafür Zeit, in Sekunden.
@export_range(5.0, 300.0, 5.0) var time_limit := 45.0
## So viel Vorsprung bekommt das Kind zu Beginn, in Sekunden.
@export_range(0.0, 10.0, 0.1) var head_start := 1.2
## So nah muss man heran, in Pixeln von Mitte zu Mitte.
@export_range(4.0, 40.0, 1.0) var catch_distance := 14.0
## So lange ist es danach nicht zu fangen, in Sekunden - es saust erst einmal davon.
@export_range(0.0, 5.0, 0.1) var safe_time := 1.4

@export_group("Laufen")
## Tempo beim Weglaufen, in Pixeln pro Sekunde. Die Figur läuft 80 und sprintet 130.
@export_range(10.0, 300.0, 1.0) var run_speed := 116.0
## Tempo beim Vorsprung und gleich nach dem Fangen, in Pixeln pro Sekunde.
@export_range(10.0, 400.0, 1.0) var burst_speed := 160.0
## So lange rennt es, bevor es außer Puste ist, in Sekunden.
@export_range(0.5, 20.0, 0.1) var run_time := 3.4
## Tempo außer Puste, in Pixeln pro Sekunde.
@export_range(5.0, 300.0, 1.0) var tired_speed := 58.0
## So lange ist es außer Puste, in Sekunden.
@export_range(0.0, 20.0, 0.1) var tired_time := 1.6
## Nach so vielen Sekunden sucht es sich eine neue Richtung.
@export_range(0.1, 5.0, 0.1) var decide_time := 0.7

@export_group("Spielen")
## Tempo, wenn es für sich spielt, in Pixeln pro Sekunde.
@export_range(5.0, 200.0, 1.0) var play_speed := 62.0
## So lange bleibt es zwischendurch stehen, in Sekunden.
@export_range(0.0, 20.0, 0.1) var play_pause := 1.2
## Kommt eine Figur so nah, bleibt es stehen und schaut sie an, in Pixeln.
@export_range(0.0, 120.0, 1.0) var notice_distance := 40.0
