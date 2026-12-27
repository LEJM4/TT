class_name StateCue
extends Node
## StateCue - meldet den Missionen, dass ein Ding an ist (L2c) - auch wenn die Mission später beginnt.
##
## Hängt als Kind an einem Ding mit dem Signal state_changed(is_on) und dem Wert is_on, etwa an
## einem Seil (Rope). Geht es an, meldet er event wie ein MissionCue. War es schon an, bevor die
## Mission mission_id begann, meldet er es, sobald sie beginnt: Wer das Seil zu früh
## durchgeschnitten hat, muss es nicht noch einmal tun.
##
## Abschalten: Knoten löschen - das Ding zählt für keine Mission.

## Name des Ereignisses, so wie es in den Zielen der Mission steht.
@export var event: StringName = &""
## Diese Mission zählt es.
@export var mission_id: StringName = &""

var _holder: Node
var _level_id := ""


func _ready() -> void:
	_holder = get_parent()
	if event == &"" or _holder == null or not _holder.has_signal("state_changed"):
		push_warning("StateCue: Ereignis fehlt, oder \"%s\" hat kein Signal state_changed." % (_holder.name if _holder != null else &"?"))
		return
	var state := get_node_or_null("/root/GameState")
	if state != null:
		_level_id = String(state.call("level_id_of", self))
	_holder.connect("state_changed", func(is_on: bool) -> void: _announce(is_on))
	EventBus.mission_changed.connect(_on_mission_changed)


func _on_mission_changed(level_id: String, changed_id: StringName, state: String) -> void:
	if changed_id != mission_id or state != MissionTracker.ACTIVE or (not _level_id.is_empty() and level_id != _level_id):
		return
	# Erst wenn der MissionTracker mit ihr fertig ist.
	_announce.call_deferred(_holder.get("is_on") == true)


func _announce(is_on: bool) -> void:
	if is_on and is_inside_tree():
		EventBus.mission_event.emit(event, 1)
