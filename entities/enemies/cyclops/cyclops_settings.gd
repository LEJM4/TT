class_name CyclopsSettings
extends EnemyStats
## CyclopsSettings - Bauplan der Werte-Datei für den Zyklopen aus der Nähe (L2c):
## data/enemies/cyclops.tres.
##
## Gekämpft wird in Runden. Wo eine Liste steht, gilt der erste Eintrag für die erste Runde, der
## zweite für die zweite und so weiter; sind es mehr Runden als Einträge, gilt der letzte.
## Sein Leben - so viel muss man ihn kitzeln - steht für die erste Runde in
## data/enemies/cyclops_health.tres.

@export_group("Runden")
## So viel mehr Leben hat er in jeder Runde.
@export var extra_health: Array[float] = [0.0, 18.0, 36.0]
## So lange horcht er vor einem Wurf, in Sekunden.
@export var listen_time: Array[float] = [1.3, 1.0, 0.8]
## So lange hebt er den Brocken hoch, bevor er wirft, in Sekunden.
@export var lift_time: Array[float] = [0.85, 0.7, 0.55]
## So lange schaut er nach dem Aufschlag noch hin, in Sekunden. Solange er schaut, wirken Treffer.
@export var look_time: Array[float] = [1.1, 0.8, 0.6]
## So viele Brocken wirft er hintereinander.
@export var throws: Array[int] = [1, 1, 2]
## Hat er nichts gehört, rät er: So oft rät er ungefähr richtig, 0 nie, 1 immer.
@export var guess_near: Array[float] = [0.45, 0.7, 0.85]
## Ab dieser Runde stampft er auf, wenn ihm jemand zu nahe kommt; 1 ist die erste.
@export_range(1, 9) var stomp_from_round := 2

@export_group("Hören")
## So gut hört er: Faktor auf die Reichweite eines Geräuschs.
@export_range(0.0, 20.0, 0.1) var sharpness := 4.0
## Näher als so viele Kacheln an ihm selbst zählt ein Geräusch nicht - etwa ein Wurfstern an seinem Fell.
@export_range(0.0, 10.0, 0.25) var deaf_tiles := 2.5
## Schneller als so viele Pixel pro Sekunde sind Schritte laut: Laufen ist 80, Sprinten 130.
@export_range(0.0, 400.0, 1.0) var loud_speed := 100.0
## So lange weiß er noch, wo es laut war, in Sekunden.
@export_range(0.1, 30.0, 0.1) var memory_time := 4.0
## So weit daneben liegt er beim Raten, in Pixeln.
@export_range(0.0, 200.0, 1.0) var guess_spread := 22.0

@export_group("Glocke")
## So lange dreht er sich nach einer Glocke um, in Sekunden.
@export_range(0.1, 20.0, 0.1) var turn_time := 2.8
## Nach so vielen Treffern in den Rücken merkt er es und dreht sich zurück.
@export_range(1, 20) var turn_hits := 2
## So oft fällt er auf dieselbe Glocke herein: höchstens alle so viele Sekunden.
@export_range(0.0, 120.0, 0.5) var bell_pause := 10.0

@export_group("Aufstampfen")
## Wer näher ist, vor dem stampft er auf, in Pixeln.
@export_range(0.0, 200.0, 1.0) var stomp_distance := 46.0
## So lange hebt er vorher das Bein, in Sekunden.
@export_range(0.05, 5.0, 0.05) var stomp_windup := 0.75
## So lange steht er danach, in Sekunden.
@export_range(0.05, 5.0, 0.05) var stomp_rest := 0.7

@export_group("Schwindlig")
## So lange sitzt er benommen da, in Sekunden.
@export_range(0.5, 60.0, 0.5) var dizzy_time := 8.0
## Hat ihm niemand die Brille aufgesetzt, kommt er zu sich - mit so viel von seinem Leben.
@export_range(0.05, 1.0, 0.05) var recover_share := 0.5

@export_group("Gehen")
## So schnell tappt er beim Horchen dorthin, wo es laut war, in Pixeln pro Sekunde.
@export_range(0.0, 200.0, 1.0) var shuffle_speed := 20.0
## So weit entfernt er sich höchstens von seinem Platz, in Pixeln.
@export var roam := Vector2(46.0, 14.0)


## Der Eintrag einer Liste für diese Runde, ab 0 gezählt.
static func at(list: Array, round_index: int, fallback: Variant) -> Variant:
	if list.is_empty():
		return fallback
	return list[clampi(round_index, 0, list.size() - 1)]
