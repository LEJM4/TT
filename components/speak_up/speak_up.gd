class_name SpeakUp
extends Node
## SpeakUp - ein NPC spricht die Figur von selbst an, sobald eine Mission so weit ist (L4a).
##
## Hängt als Kind "SpeakUp" an einem NPC. Sein Kind "Condition" (MissionCondition) sagt, wann.
## Wird sie erfüllt, während man im Level ist, wartet er delay Sekunden und spricht dann die
## nächste Figur in distance an - so ruft Fritzi, sobald die Schranke aufgeht. Geht der NPC
## gerade woandershin (SpotMover), wartet er, bis er da ist; ist niemand in der Nähe, auch das.
## Es geschieht einmal je Besuch. Galt die Bedingung schon beim Betreten, bleibt er still.
## Was gesagt wird, steht wie immer beim NPC.
##
## Abschalten: Knoten löschen - er wartet, bis man ihn anspricht.

## Nach so vielen Sekunden im Level gilt eine Bedingung als schon vorher erfüllt - nicht mehr.
const KNOWN_WITHIN := 0.5

## So lange wartet er noch, in Sekunden.
@export_range(0.0, 10.0, 0.1) var delay := 0.4
## So nah muss jemand sein, in Pixeln.
@export_range(16.0, 400.0, 1.0) var distance := 90.0

var _age := 0.0
var _due := false
var _wait := 0.0

@onready var _condition := get_node_or_null("Condition") as MissionCondition


func _ready() -> void:
	if _condition == null:
		push_warning("SpeakUp %s: Die Bedingung fehlt - er bleibt still." % get_path())
		set_physics_process(false)
		return
	_condition.met_changed.connect(_on_met_changed)


func _physics_process(delta: float) -> void:
	_age += delta
	if not _due:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	var interactable := get_parent().get_node_or_null("Interactable") as Interactable
	if interactable == null or not interactable.can_interact():
		return
	var player := _nearest_player()
	if player != null and interactable.interact(player):
		_due = false


func _on_met_changed(is_met: bool) -> void:
	if not is_met or _age <= KNOWN_WITHIN:
		return
	_due = true
	_wait = delay


func _nearest_player() -> Node2D:
	var here := get_parent() as Node2D
	if here == null:
		return null
	var best: Node2D = null
	var best_gap := distance
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player == null or player.get("is_dead") == true:
			continue
		var gap := here.global_position.distance_to(player.global_position)
		if gap <= best_gap:
			best = player
			best_gap = gap
	return best
