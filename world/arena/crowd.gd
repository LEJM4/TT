class_name Crowd
extends Node2D
## Crowd - die Zuschauer im Stadion (L2b): Sie hüpfen, jubeln und buhen.
##
## Jedes Kind, das ein Sprite2D ist, ist ein Zuschauer. Ab und zu hüpft einer von selbst.
## Trifft die Figur im Wettwerfen (contest), jubeln viele; trifft Herkules, ein paar; für die
## goldene Scheibe und am Ende alle. Wirft er Krüge, buhen sie, und über einigen steht ein
## böses Gesicht (boo_emote).
## Rein fürs Auge - sie entscheiden nichts.
##
## Abschalten: Knoten löschen - die Ränge sind vorn leer.

## Der Wettkampf, dem sie zusehen. Leer: Sie hüpfen nur ab und zu.
@export var contest: ThrowingContest
## So hoch hüpfen sie, in Pixeln.
@export_range(0.0, 12.0, 0.5) var hop_height := 4.0
## So lange dauert ein Hüpfer, in Sekunden.
@export_range(0.05, 2.0, 0.05) var hop_time := 0.28
## So oft hüpft jeder von selbst, je Sekunde.
@export_range(0.0, 2.0, 0.01) var idle_rate := 0.06
## Emote beim Buhen. Leer: keins.
@export var boo_emote: EffectData
## Emote beim Jubeln. Leer: keins.
@export var cheer_emote: EffectData

var _people: Array[Sprite2D] = []
var _homes: PackedVector2Array = []
# Noch so viele Hüpfer, und so weit im jetzigen.
var _hops: PackedInt32Array = []
var _clocks: PackedFloat32Array = []


func _ready() -> void:
	for child in get_children():
		var person := child as Sprite2D
		if person == null:
			continue
		_people.append(person)
		_homes.append(person.position)
		_hops.append(0)
		_clocks.append(0.0)
	if contest == null:
		return
	contest.started.connect(func(_player: Node2D) -> void: cheer(0.5, 2))
	contest.scored.connect(_on_scored)
	contest.cheated.connect(func(_at: Vector2) -> void: boo())
	contest.finished.connect(func(won: bool) -> void: cheer(1.0 if won else 0.6, 8))


func _process(delta: float) -> void:
	for index in _people.size():
		if _hops[index] <= 0:
			if randf() < idle_rate * delta:
				_hops[index] = 1
			continue
		_clocks[index] += delta / hop_time
		if _clocks[index] >= 1.0:
			_clocks[index] = 0.0
			_hops[index] -= 1
		_people[index].position = _homes[index] - Vector2(0.0, sin(maxf(_clocks[index], 0.0) * PI) * hop_height)


## Ein Anteil share von ihnen hüpft hops Mal.
func cheer(share: float, hops := 2) -> void:
	for index in _people.size():
		if randf() < share:
			_hops[index] = maxi(_hops[index], hops)
			# Nicht alle im Gleichtakt.
			_clocks[index] = -randf() * 0.6
	_show_emotes(cheer_emote, 0.05 * share * float(hops))


## Sie buhen: ein paar böse Gesichter.
func boo() -> void:
	_show_emotes(boo_emote, 0.16)


func _on_scored(by_player: bool, points: int, _at: Vector2) -> void:
	if points > 1:
		cheer(0.9, 3)
	else:
		cheer(0.4 if by_player else 0.15, 1)


func _show_emotes(emote: EffectData, share: float) -> void:
	if emote == null:
		return
	for person in _people:
		if randf() < share:
			OneShotEffect.spawn(emote, person.global_position, self)
