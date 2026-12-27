class_name LostItem
extends Node2D
## LostItem - eine Fundstelle: Ein Gegenstand für eine Mission geht nie verloren (L2b).
##
## Ist die Mission after_mission erfüllt, muss jemand item haben - bis until_mission erfüllt ist.
## Trägt ihn niemand, und liegt er auch nirgends im Level, liegt er nach patience Sekunden
## hier: So geht es weiter, wenn das Inventar voll war und der Gegenstand auf dem Boden blieb,
## bis man das Level verließ. Aufgehoben wird er wie jede Beute (Pickup).
## Was jemand in die Lagerkiste gelegt hat, sieht er nicht; dann gibt es eben ein zweites
## Stück.
## Ob er hier liegt, entscheidet nur dieser Knoten - auch später im Mehrspieler.
##
## Abschalten: Knoten löschen - verloren ist verloren.

## Der Gegenstand liegt jetzt hier.
signal appeared

## Alle so viele Sekunden sieht er nach.
const CHECK_TIME := 1.0

## Der Gegenstand.
@export var item: ItemData
## Szene eines Gegenstands am Boden (Pickup).
@export var pickup_scene: PackedScene
## Ab dieser erfüllten Mission muss ihn jemand haben, etwa "contest".
@export var after_mission: StringName = &""
## Bis zu dieser erfüllten Mission wird er gebraucht, etwa "glasses".
@export var until_mission: StringName = &""
## So lange darf er fehlen, in Sekunden.
@export_range(1.0, 60.0, 0.5) var patience := 4.0

var _level_id := ""
var _is_needed := false
var _wait := 0.0
var _missing := 0.0
var _pickup: Pickup


func _ready() -> void:
	if item == null or pickup_scene == null or after_mission == &"":
		push_warning("LostItem %s: Gegenstand, Szene oder Mission fehlt." % name)
		set_physics_process(false)
		return
	var state := get_node_or_null("/root/GameState")
	if state != null:
		_level_id = String(state.call("level_id_of", self))
	EventBus.mission_list_changed.connect(_on_mission_list_changed)


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = CHECK_TIME
	if not _is_needed or is_lying() or _is_somewhere():
		_missing = 0.0
		return
	_missing += CHECK_TIME
	if _missing >= patience:
		_missing = 0.0
		_place()


## Liegt er gerade hier?
func is_lying() -> bool:
	return is_instance_valid(_pickup) and not _pickup.is_queued_for_deletion()


## Zeigt ein Tipp hierher? Nur, solange er hier liegt.
func is_hint_target() -> bool:
	return is_lying()


# Trägt ihn jemand, oder liegt er noch irgendwo im Level?
func _is_somewhere() -> bool:
	for player in get_tree().get_nodes_in_group("players"):
		var inventory := player.get_node_or_null("Inventory") as Inventory
		if inventory != null and inventory.has(item):
			return true
	for node in get_tree().current_scene.find_children("*", "Pickup", true, false):
		var other := node as Pickup
		if other != null and other.item == item and other.amount > 0 and not other.is_queued_for_deletion():
			return true
	return false


func _place() -> void:
	_pickup = pickup_scene.instantiate() as Pickup
	if _pickup == null:
		return
	_pickup.item = item
	_pickup.amount = 1
	add_child(_pickup)
	appeared.emit()


func _on_mission_list_changed(level_id: String, entries: Array) -> void:
	if not _level_id.is_empty() and level_id != _level_id:
		return
	var had := false
	var done := false
	for entry: Variant in entries:
		if not entry is Dictionary:
			continue
		var is_done := String((entry as Dictionary).get("state", "")) == MissionTracker.DONE
		var id := String((entry as Dictionary).get("id", ""))
		had = had or (id == String(after_mission) and is_done)
		done = done or (id == String(until_mission) and is_done)
	_is_needed = had and not done
	if done and is_lying():
		_pickup.queue_free()
