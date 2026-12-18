class_name FlagCue
extends Node
## FlagCue - meldet ein Ereignis für Missionen, sobald ein Merker gesetzt ist (C4).
##
## Benutzung: die Szene flag_cue.tscn ins Level hängen und im Inspektor wählen:
##   flag   Merker in GameState, etwa "werewolf_curse_broken" - so heißt er beim
##          Wolf in curse_flag
##   event  Name des Ereignisses, so wie es in den Zielen der Missionen steht,
##          etwa "werewolf_cured"
## Wird der Merker gesetzt, meldet er das Ereignis über den EventBus
## (mission_event), wie ein MissionCue. Dazu meldet er es noch einmal, wenn im
## Level eine Mission beginnt und der Merker schon gesetzt ist, und einmal beim
## Betreten des Levels. So zählt auch, was vor der Mission geschah: Bricht die
## Figur den Fluch des Wolfes bei einer Reise, bevor der Jäger darum gebeten hat,
## ist "Der Fluch des Wolfes" bereit, sobald sie die Mission annimmt.
## Welche Mission das Ereignis zählt, entscheidet der MissionTracker; laufende
## Missionen zählt er höchstens bis count, mehrfache Meldungen schaden nicht.
## Er entscheidet nichts: über Merker GameState, über Missionen der MissionTracker.
##
## Abschalten: Knoten löschen - das Ereignis kommt nur noch im Augenblick selbst,
## etwa vom MissionCue am Wolf, und nur, wenn die Mission da schon läuft.

## Das Ereignis wurde gemeldet.
signal cued(event: StringName)

## Merker in GameState, etwa "werewolf_curse_broken".
@export var flag: StringName = &""
## Name des Ereignisses, so wie es in den Zielen der Missionen steht.
@export var event: StringName = &""

var _level_id := ""
var _listed := false


func _ready() -> void:
	if flag == &"" or event == &"":
		push_warning("FlagCue %s: Merker oder Ereignis fehlt." % name)
		return
	var state := _game_state()
	if state != null:
		_level_id = String(state.call("level_id_of", self))
	EventBus.flag_changed.connect(_on_flag_changed)
	EventBus.mission_changed.connect(_on_mission_changed)
	EventBus.mission_list_changed.connect(_on_mission_list_changed)


## Ist der Merker gesetzt? Ohne GameState nie.
func is_set() -> bool:
	var state := _game_state()
	return state != null and state.call("has_flag", flag) == true


func _on_flag_changed(flag_id: StringName) -> void:
	if flag_id == flag:
		_cue.call_deferred()


# Eine Mission beginnt: Ist der Merker schon gesetzt, zählt das Ereignis gleich.
func _on_mission_changed(level_id: String, _mission_id: StringName, state: String) -> void:
	if not _is_here(level_id) or state != MissionTracker.ACTIVE:
		return
	if is_set():
		_cue.call_deferred()


# Die erste Liste nach dem Betreten bringt den Stand aus dem Spielstand - danach
# zählen laufende Missionen das Ereignis, falls der Merker schon gesetzt ist.
func _on_mission_list_changed(level_id: String, _entries: Array) -> void:
	if _listed or not _is_here(level_id):
		return
	_listed = true
	if is_set():
		_cue.call_deferred()


func _cue() -> void:
	if not is_inside_tree():
		return
	EventBus.mission_event.emit(event, 1)
	cued.emit(event)


func _is_here(level_id: String) -> bool:
	return _level_id.is_empty() or level_id == _level_id


func _game_state() -> Node:
	return get_node_or_null("/root/GameState")
