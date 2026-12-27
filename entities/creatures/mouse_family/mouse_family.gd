class_name MouseFamily
extends Node2D
## MouseFamily - die Mäusefamilie aus dem größten Zahnrad (L4c): Vater, fünf Kinder, Mutter.
##
## Was sie tun, sagt die Regie:
##   line_up(door, places)  sie kommen aus der Tür und stellen sich auf (lined_up)
##   follow(player)         sie laufen im Gänsemarsch hinter der Figur her, auch durch Türen
##   go_in(door)            eine nach der anderen verschwindet in einer Tür (went_in)
##   vanish()               sie sind weg
## Nach dem Laden laufen sie von selbst weiter mit: Hat sie zwei Kinder "Started" und "Home"
## (MissionCondition) und einen Platz door, folgen sie der nächsten Figur, solange die Mission läuft
## und sie noch kein Zuhause haben; ist das Ziel erfüllt, ziehen sie bei door ein.
## Sie haben keine Kollision, niemand kann ihnen etwas tun, und sie entscheiden nichts. Im
## Mehrspieler laufen sie einer Figur nach; ist die fort, der nächsten.
## Der Ort dieses Knotens ist egal. Gehört auf dieselbe Ebene wie die Räume, mit Y-Sort.
## Werte: data/creatures/mouse_family.tres.
##
## Abschalten: Knoten löschen - es läuft niemand mit, das Level geht trotzdem weiter.

## Alle stehen an ihrem Platz.
signal lined_up
## Alle sind drin.
signal went_in

enum Mode { HIDDEN, LINING, WAITING, FOLLOWING, ENTERING }

const KIDS := 5
## Spalten im Blatt: Blick nach unten, oben, links, rechts.
const DOWN := 0
const UP := 1
const LEFT := 2
const RIGHT := 3
## Punkte auf der Spur liegen so weit auseinander, in Pixeln.
const TRAIL_STEP := 2.0
## So lang ist die Spur höchstens, in Punkten.
const TRAIL_LIMIT := 120

## Werte-Datei.
@export var settings: MouseFamilySettings
## Blätter mit 4 x 4 Bildern.
@export var father_sheet: Texture2D
@export var mother_sheet: Texture2D
## Die Kinder, fünf Blätter nebeneinander.
@export var kids_sheet: Texture2D
@export var shadow: Texture2D
## Dort ziehen sie ein, sobald das Ziel "Home" erfüllt ist.
@export var door: Node2D
## Ein Piepsen über einer von ihnen. Leer: keins.
@export var squeak: EffectData

var mode := Mode.HIDDEN

# Je Maus: der Knoten, sein Bild, die Farbe unter den Kindern (-1: Vater oder Mutter), der Weg.
var _mice: Array[Node2D] = []
var _pictures: Array[Sprite2D] = []
var _kid: Array[int] = []
var _walked: Array[float] = []
var _look: Array[int] = []
var _hop: Array[float] = []
var _places: Array[Vector2] = []
var _delay: Array[float] = []
var _trail: Array[Vector2] = []
var _leader: Node2D
var _next_hop := 1.0
var _clock := 0.0

@onready var _started := get_node_or_null("Started") as MissionCondition
@onready var _home := get_node_or_null("Home") as MissionCondition


func _ready() -> void:
	if settings == null:
		push_warning("MouseFamily: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = MouseFamilySettings.new()
	y_sort_enabled = true
	global_position = Vector2.ZERO
	for index in KIDS + 2:
		_add_mouse(-1 if index == 0 or index == KIDS + 1 else index - 1, mother_sheet if index == KIDS + 1 else father_sheet if index == 0 else kids_sheet)
	if _started != null:
		_started.met_changed.connect(_on_mission_changed.unbind(1))
	if _home != null:
		_home.met_changed.connect(_on_mission_changed.unbind(1))


func _physics_process(delta: float) -> void:
	_clock += delta
	match mode:
		Mode.LINING, Mode.ENTERING:
			_go_to_places(delta)
		Mode.FOLLOWING:
			_follow_leader(delta)
	if mode != Mode.HIDDEN:
		_play_around(delta)
		for index in _mice.size():
			_show(index)


## Sie kommen aus der Tür und stellen sich an diesen Orten auf.
func line_up(from: Vector2, places: Array[Vector2]) -> void:
	_places.clear()
	for index in _mice.size():
		_mice[index].global_position = from
		_mice[index].visible = false
		_places.append(places[mini(index, places.size() - 1)])
		_delay[index] = index * settings.next_delay
	mode = Mode.LINING


## Sie laufen dieser Figur nach.
func follow(player: Node2D) -> void:
	_leader = player
	if player == null:
		return
	if mode == Mode.HIDDEN:
		# Eben erst da: Sie kommen eine nach der anderen hinter ihr hervor.
		for mouse in _mice:
			mouse.visible = false
			mouse.global_position = player.global_position + Pit.FEET
	_trail = [player.global_position + Pit.FEET]
	mode = Mode.FOLLOWING


## Eine nach der anderen verschwindet dort in der Tür.
func go_in(at: Vector2) -> void:
	_places.clear()
	for index in _mice.size():
		_places.append(at)
		_delay[index] = index * settings.next_delay
	mode = Mode.ENTERING


## Weg.
func vanish() -> void:
	mode = Mode.HIDDEN
	for mouse in _mice:
		mouse.visible = false


## Laufen sie gerade jemandem nach?
func is_following() -> bool:
	return mode == Mode.FOLLOWING


## So viele sind gerade zu sehen.
func count_visible() -> int:
	var count := 0
	for mouse in _mice:
		if mouse.visible:
			count += 1
	return count


# Die Mission sagt, ob sie mitlaufen oder schon ein Zuhause haben.
func _on_mission_changed() -> void:
	if _started == null or _home == null or not _started.is_met:
		return
	if _home.is_met:
		if mode == Mode.FOLLOWING:
			go_in(door.global_position if door != null else _leader.global_position if is_instance_valid(_leader) else Vector2.ZERO)
		return
	if mode == Mode.HIDDEN:
		_join_nearest.call_deferred()


# Einen Augenblick später: Beim Laden melden sich beide Bedingungen nacheinander.
func _join_nearest() -> void:
	if mode == Mode.HIDDEN and not _home.is_met:
		follow(_nearest_player())


func _nearest_player() -> Node2D:
	var best: Node2D = null
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and (best == null or player.global_position.length_squared() < best.global_position.length_squared()):
			best = player
	return best


# --- Laufen ----------------------------------------------------------------------------------------

func _go_to_places(delta: float) -> void:
	var is_all_there := true
	for index in _mice.size():
		if _delay[index] > 0.0:
			_delay[index] -= delta
			is_all_there = false
			continue
		var mouse := _mice[index]
		if mode == Mode.LINING:
			mouse.visible = true
		elif not mouse.visible:
			continue
		if not _step(index, _places[index], settings.line_speed, delta):
			is_all_there = false
		elif mode == Mode.ENTERING:
			mouse.visible = false
	if not is_all_there:
		return
	if mode == Mode.LINING:
		mode = Mode.WAITING
		for index in _look.size():
			_look[index] = DOWN
		lined_up.emit()
	else:
		vanish()
		went_in.emit()


func _follow_leader(delta: float) -> void:
	if not is_instance_valid(_leader) or _leader.is_queued_for_deletion():
		_leader = _nearest_player()
		if _leader == null:
			return
		_trail = [_leader.global_position + Pit.FEET]
	var head := _leader.global_position + Pit.FEET
	if head.distance_to(_trail[0]) > settings.door_jump:
		# Durch eine Tür: Sie kommen einzeln nach.
		_trail = [head]
		for mouse in _mice:
			mouse.visible = false
			mouse.global_position = head
	elif head.distance_to(_trail[0]) >= TRAIL_STEP:
		_trail.push_front(head)
		if _trail.size() > TRAIL_LIMIT:
			_trail.pop_back()
	var way := settings.first_gap
	for index in _mice.size():
		if index > 0:
			way += settings.gaps.y if _kid[index] >= 0 and _kid[index - 1] >= 0 else settings.gaps.x
		var goal: Variant = _on_trail(way)
		if goal == null:
			continue
		_mice[index].visible = true
		_step(index, goal, settings.speed, delta)


# Der Ort so weit hinter der Figur auf ihrer Spur; null: So lang ist sie noch nicht.
func _on_trail(way: float) -> Variant:
	var left := way
	for index in range(1, _trail.size()):
		var piece := _trail[index - 1].distance_to(_trail[index])
		if left <= piece:
			return _trail[index - 1].lerp(_trail[index], left / maxf(piece, 0.01))
		left -= piece
	return null


# Ein Schritt auf das Ziel zu; liefert, ob sie dort ist.
func _step(index: int, goal: Vector2, speed: float, delta: float) -> bool:
	var mouse := _mice[index]
	var way := goal - mouse.global_position
	if way.length() < 0.4:
		return true
	var move := way.limit_length(speed * delta)
	mouse.global_position += move
	_walked[index] += move.length()
	if move.length() > 0.05:
		if absf(move.x) > absf(move.y):
			_look[index] = RIGHT if move.x > 0.0 else LEFT
		else:
			_look[index] = DOWN if move.y > 0.0 else UP
	return mouse.global_position.distance_to(goal) < 0.4


# Ab und zu hüpft eine und piepst.
func _play_around(delta: float) -> void:
	for index in _hop.size():
		_hop[index] = maxf(_hop[index] - delta, 0.0)
	_next_hop -= delta
	if _next_hop > 0.0:
		return
	_next_hop = randf_range(0.5, 1.5) * settings.hop_every
	var index := randi() % _mice.size()
	if not _mice[index].visible:
		return
	_hop[index] = 0.3
	if squeak != null and randf() < 0.4:
		OneShotEffect.spawn(squeak, _mice[index].global_position + Vector2(0.0, -12.0), get_tree().current_scene)


# --- Bild ------------------------------------------------------------------------------------------

func _add_mouse(kid: int, sheet: Texture2D) -> void:
	var mouse := Node2D.new()
	mouse.name = "Mouse%d" % _mice.size()
	mouse.visible = false
	if shadow != null:
		var dark := Sprite2D.new()
		dark.texture = shadow
		dark.scale = Vector2(0.5, 0.5) * (0.5 if kid >= 0 else 0.85)
		dark.modulate.a = 0.6
		mouse.add_child(dark)
	var picture := Sprite2D.new()
	picture.texture = sheet
	picture.scale = Vector2(0.5, 0.5)
	picture.hframes = 4 * (KIDS if kid >= 0 else 1)
	picture.vframes = 4
	# Der Ort einer Maus sind ihre Füße.
	picture.offset = Vector2(0.0, -7.0 if kid >= 0 else -14.0)
	mouse.add_child(picture)
	add_child(mouse)
	_mice.append(mouse)
	_pictures.append(picture)
	_kid.append(kid)
	_walked.append(float(kid) * 3.0)
	_look.append(DOWN)
	_hop.append(0.0)
	_delay.append(0.0)


func _show(index: int) -> void:
	var picture := _pictures[index]
	if picture.texture == null:
		return
	var row := int(_walked[index] * settings.steps_per_pixel) % 4
	picture.frame = row * picture.hframes + maxi(_kid[index], 0) * 4 + _look[index]
	var jump := sin(_hop[index] / 0.3 * PI) * settings.hop_height
	picture.position.y = -jump
