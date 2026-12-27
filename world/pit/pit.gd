class_name Pit
extends Node2D
## Pit - ein Abgrund (L4c): Wer hineintritt, fällt und steht gleich darauf wieder dort, wo er
## zuletzt festen Boden unter den Füßen hatte.
##
## Wo es hinuntergeht, sagen die CollisionPolygon2D unter seinem Kind "Holes"; im Editor sieht man
## sie und kann sie verschieben. Es zählen die Füße, nicht das Bild. Hinüber kommt man auf allem,
## was in der Gruppe "pit_bridges" steht und an dieser Stelle trägt (carries), etwa auf einem
## Zahnrad (GearWheel) - und mit dem Dash: Solange er läuft, fällt niemand.
## Zurück geht es nie an einen Ort, an dem gleich wieder etwas herunterstößt: Danach fragt er alles in
## der Gruppe "pit_dangers" (threatens), etwa ein Pendel über einem Steg.
## Ein Sturz kostet etwas Leben. Fallen können nur Spielfiguren, jede für sich; wer fällt und wohin
## er zurückkommt, entscheidet nur dieser Knoten - auch später im Mehrspieler.
## Was man hineinwirft, ist weg (is_open_at, danach fragt Leftover). Beute fällt nie hinein
## (is_ground_at, danach fragt der LootSpawner).
## Werte: data/world/pit.tres.
##
## Abschalten: Knoten löschen - man läuft über das Dunkel wie über festen Boden.

## Diese Figur ist hineingefallen.
signal fell(player: Node2D)
## Sie steht wieder oben.
signal returned(player: Node2D)

## Gruppe aller Abgründe.
const GROUP := &"pits"
## Gruppe der Dinge, die über einen Abgrund tragen.
const BRIDGES := &"pit_bridges"
## Gruppe der Dinge, die einen vom Rand stoßen.
const DANGERS := &"pit_dangers"
## So weit unter der Mitte einer Figur sind ihre Füße, in Pixeln.
const FEET := Vector2(0.0, 5.0)
## Nach allen Seiten wird nachgesehen, ob rundum Boden ist.
const AROUND: Array[Vector2] = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN, Vector2(0.7, 0.7), Vector2(-0.7, 0.7), Vector2(0.7, -0.7), Vector2(-0.7, -0.7)]

## Werte-Datei.
@export var settings: PitSettings
## Hierhin kommt zurück, wer noch nie festen Boden hatte. Leer: an den Ort dieses Knotens.
@export var fallback: NodePath

# Je Figur: wo sie zuletzt sicher stand, seit wann sie über dem Rand ist, wie lange sie schon fällt.
var _safe := {}
var _over := {}
var _falling := {}

@onready var _holes := get_node_or_null("Holes")


func _ready() -> void:
	add_to_group(GROUP)
	if settings == null:
		push_warning("Pit %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = PitSettings.new()
	if _holes == null:
		push_warning("Pit %s: Das Kind Holes fehlt - hier fällt niemand." % name)


func _physics_process(delta: float) -> void:
	var seen: Array[int] = []
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player == null:
			continue
		var id := player.get_instance_id()
		seen.append(id)
		if _falling.has(id):
			_fall(player, id, delta)
		else:
			_watch(player, id, delta)
	# Wer mitten im Fallen verschwindet, soll nicht gesperrt bleiben.
	for id: int in _falling.keys():
		if not seen.has(id):
			_release(id)


func _exit_tree() -> void:
	for id: int in _falling.keys():
		var player := instance_from_id(id) as Node2D
		if player != null:
			var view := player.get_node_or_null("CharacterView") as Node2D
			if view != null:
				view.scale = _falling[id]["size"]
			player.modulate.a = 1.0
		_release(id)


## Geht es an diesem Ort der Welt hinunter?
func has_hole_at(point: Vector2) -> bool:
	if _holes == null:
		return false
	for child in _holes.get_children():
		var hole := child as CollisionPolygon2D
		if hole != null and not hole.disabled and Geometry2D.is_point_in_polygon(hole.to_local(point), hole.polygon):
			return true
	return false


## Fällt diese Figur gerade?
func is_falling(player: Node2D) -> bool:
	return player != null and _falling.has(player.get_instance_id())


## Dort stand diese Figur zuletzt sicher.
func safe_place(player: Node2D) -> Vector2:
	if player != null and _safe.has(player.get_instance_id()):
		return _safe[player.get_instance_id()]
	var spot := get_node_or_null(fallback) as Node2D if not fallback.is_empty() else null
	return spot.global_position if spot != null else global_position


## Ist an diesem Ort irgendein Abgrund offen? Fragt etwa, wer etwas fallen lässt.
static func is_open_at(tree: SceneTree, point: Vector2) -> bool:
	for node in tree.get_nodes_in_group(GROUP):
		var pit := node as Pit
		if pit != null and pit.can_process() and pit.has_hole_at(point) and not is_bridged(tree, point):
			return true
	return false


## Ist dort fester Boden, und margin Pixel ringsum auch? Fragt, wer etwas hinlegt, etwa Beute. Was
## nur überbrückt ist, zählt nicht: Auf einem Zahnrad soll nichts liegen bleiben.
static func is_ground_at(tree: SceneTree, point: Vector2, margin := 0.0) -> bool:
	for node in tree.get_nodes_in_group(GROUP):
		var pit := node as Pit
		if pit == null or not pit.can_process():
			continue
		if pit.has_hole_at(point):
			return false
		if margin <= 0.0:
			continue
		for way in AROUND:
			if pit.has_hole_at(point + way * margin):
				return false
	return true


## Stößt an diesem Ort etwas hinunter?
static func is_threatened(tree: SceneTree, point: Vector2) -> bool:
	for node in tree.get_nodes_in_group(DANGERS):
		if node.has_method("threatens") and node.can_process() and node.call("threatens", point) == true:
			return true
	return false


## Trägt dort etwas über den Abgrund?
static func is_bridged(tree: SceneTree, point: Vector2) -> bool:
	for node in tree.get_nodes_in_group(BRIDGES):
		if node.has_method("carries") and node.can_process() and node.call("carries", point) == true:
			return true
	return false


func _watch(player: Node2D, id: int, delta: float) -> void:
	if player.get("is_dead") == true or not player.visible:
		_over[id] = 0.0
		return
	var feet := player.global_position + FEET
	if not has_hole_at(feet):
		_over[id] = 0.0
		if _is_firm(feet):
			_safe[id] = player.global_position
		return
	var dash := player.get_node_or_null("Dash") as Dash
	if (dash != null and dash.is_dashing) or is_bridged(get_tree(), feet):
		_over[id] = 0.0
		return
	_over[id] = float(_over.get(id, 0.0)) + delta
	if _over[id] > settings.grace_time:
		_drop(player, id)


# Rundum Boden, und zwar festen: Auf einem Zahnrad kommt niemand wieder zu sich.
func _is_firm(feet: Vector2) -> bool:
	for way in AROUND:
		if has_hole_at(feet + way * settings.safe_margin):
			return false
	return not is_bridged(get_tree(), feet) and not is_threatened(get_tree(), feet)


func _drop(player: Node2D, id: int) -> void:
	_over[id] = 0.0
	var view := player.get_node_or_null("CharacterView") as Node2D
	var player_id := int(player.get("player_id"))
	_falling[id] = {"time": 0.0, "size": view.scale if view != null else Vector2.ONE, "is_back": false, "player_id": player_id}
	EventBus.menu_changed.emit(player_id, true)
	fell.emit(player)


func _fall(player: Node2D, id: int, delta: float) -> void:
	var state: Dictionary = _falling[id]
	state["time"] = float(state["time"]) + delta
	var view := player.get_node_or_null("CharacterView") as Node2D
	if state["is_back"] == true:
		if float(state["time"]) >= settings.rest_time:
			_release(id)
			returned.emit(player)
		return
	var share := clampf(float(state["time"]) / settings.fall_time, 0.0, 1.0)
	var full: Vector2 = state["size"]
	if view != null:
		view.scale = full * lerpf(1.0, settings.fall_size, share)
	player.modulate.a = 1.0 - share * share
	if share < 1.0:
		return
	# Wieder oben: dort, wo sie zuletzt sicher stand.
	state["is_back"] = true
	state["time"] = 0.0
	if view != null:
		view.scale = full
	player.modulate.a = 1.0
	player.global_position = safe_place(player)
	player.set("velocity", Vector2.ZERO)
	var hurtbox := player.get_node_or_null("Hurtbox") as Hurtbox
	if hurtbox != null and settings.damage > 0.0:
		hurtbox.receive_hit(settings.damage)


# Die Figur gehört wieder dem Spieler.
func _release(id: int) -> void:
	var state: Dictionary = _falling[id]
	_falling.erase(id)
	EventBus.menu_changed.emit(int(state["player_id"]), false)
