class_name SpotMover
extends Node
## SpotMover - ein NPC geht an einen anderen Platz, sobald eine Mission so weit ist (L3a).
##
## Hängt als Kind "SpotMover" an einem NPC, etwa der Dorfmagd. Sein Kind "Condition"
## (MissionCondition) sagt, wann: Ist sie erfüllt und das Gespräch zu Ende, geht der NPC
## zu spot (ein Marker2D) und bleibt dort, mit Blick nach look_there. Den Weg um Häuser und
## Zäune findet sein Geschwister "Navigator" (N1); ohne ihn geht er geradewegs.
## Unterwegs lässt er sich nicht ansprechen und hält niemanden auf. Galt die Bedingung
## schon, als das Level begann, steht er gleich am neuen Platz.
## Der Spielstand merkt sich nichts davon: Wo er steht, folgt aus der Mission.
## Werte: data/npcs/spot_mover.tres.
##
## Abschalten: Knoten löschen - der NPC bleibt, wo er ist.

## Er ist am neuen Platz angekommen.
signal arrived

## Werte-Datei.
@export var settings: SpotMoverSettings
## Der neue Platz.
@export var spot: Node2D
## Blickrichtung am neuen Platz.
@export var look_there := Vector2.DOWN

var _age := 0.0
var _due := false
var _walking := false
var _layer := 0
var _body: Node2D

@onready var _condition := get_node_or_null("Condition") as MissionCondition


func _ready() -> void:
	if settings == null:
		push_warning("SpotMover: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = SpotMoverSettings.new()
	_body = get_parent() as Node2D
	if _body == null or spot == null or _condition == null:
		push_warning("SpotMover %s: Figur, Platz oder Bedingung fehlt - sie bleibt stehen." % get_path())
		set_physics_process(false)
		return
	_condition.met_changed.connect(_on_met_changed)


func _physics_process(delta: float) -> void:
	_age += delta
	if not _due:
		return
	if not is_instance_valid(spot):
		_give_up()
		return
	if not _walking:
		if _body.has_method("is_talking") and _body.call("is_talking") == true:
			return
		_begin_walk()
	_walk(delta)


## Ist sie gerade unterwegs?
func is_walking() -> bool:
	return _walking


func _on_met_changed(is_met: bool) -> void:
	if not is_met or _due:
		return
	if _age <= settings.place_within:
		_body.global_position = spot.global_position
		_look(look_there)
		arrived.emit()
		return
	_due = true


func _begin_walk() -> void:
	_walking = true
	_set_reachable(false)


func _walk(delta: float) -> void:
	var goal := spot.global_position
	var navigator := _body.get_node_or_null("Navigator") as Navigator
	var next := navigator.next_point(goal) if navigator != null else goal
	var way := next - _body.global_position
	var step := settings.speed * delta
	if way.length() > 0.01:
		_look(way)
	_body.global_position = _body.global_position.move_toward(next, step)
	if _body.global_position.distance_to(goal) > settings.arrive_distance:
		return
	_body.global_position = goal
	_walking = false
	_due = false
	_look(look_there)
	_set_reachable(true)
	arrived.emit()


# Den neuen Platz gibt es nicht mehr: Sie bleibt, wo sie gerade ist.
func _give_up() -> void:
	_due = false
	if _walking:
		_walking = false
		_set_reachable(true)


func _look(direction: Vector2) -> void:
	if _body.get("facing") is Vector2:
		_body.set("facing", direction.normalized())


# Unterwegs: nicht ansprechbar und kein Hindernis.
func _set_reachable(reachable: bool) -> void:
	var interactable := _body.get_node_or_null("Interactable") as Interactable
	if interactable != null:
		interactable.enabled = reachable
	var body := _body as CollisionObject2D
	if body == null:
		return
	if reachable:
		body.collision_layer = _layer
	else:
		_layer = body.collision_layer
		body.collision_layer = 0
