class_name StagedNpc
extends Npc
## StagedNpc - ein NPC, der durch mehrere Missionen führt (L2a): die Erfinderin.
##
## Er erbt alles vom Npc und wählt sein Gespräch aus einer Liste von Stufen (stages): Es gilt
## die letzte, deren Mission so weit ist, wie sie verlangt. So sagt er zu jedem Schritt das
## Richtige, und ein neuer Schritt ist nur eine neue Zeile in der Liste.
## Die Sprechblase zeigt er bei Stufen mit is_news.
## Ist das Gespräch einer Stufe bis zum Ende gelaufen, meldet er ihr done_event an die Missionen.
## Starten und Abgeben von Missionen steht wie beim Auftraggeber (QuestGiver) in den Zeilen
## des Gesprächs; entscheiden tut der MissionTracker. Passt keine Stufe, spricht er wie ein
## gewöhnlicher NPC dialog und repeat_dialog.
##
## Abschalten: Knoten löschen - seine Missionen lassen sich nicht annehmen.

## Die Stufen, der Reihe nach.
@export var stages: Array[DialogStage] = []

# Stand je Mission, wie ihn die Meldungen bringen - gilt nur ohne GameState.
var _heard_states := {}
# Erfüllte Ziele laufender Missionen, je "mission#ziel" (L2b), aus mission_list_changed.
var _heard_goals := {}
# Die Stufe, mit der das laufende Gespräch begann.
var _talk_stage: DialogStage


func _ready() -> void:
	EventBus.mission_changed.connect(_on_mission_changed)
	EventBus.mission_list_changed.connect(_on_mission_list_changed)
	talk_started.connect(func(_by: Node2D) -> void: _talk_stage = current_stage())
	talk_finished.connect(_on_talk_finished)
	super()


## Das Gespräch, das er jetzt führen würde, oder null.
func current_dialog() -> DialogData:
	var stage := current_stage()
	return stage.dialog if stage != null else super()


## Die Stufe, die gerade gilt, oder null.
func current_stage() -> DialogStage:
	var result: DialogStage = null
	for stage in stages:
		if stage != null and stage.dialog != null and _is_reached(stage):
			result = stage
	return result


## Hat er etwas Neues zu sagen?
func has_news() -> bool:
	var stage := current_stage()
	return stage.is_news if stage != null else super()


## Alle Gespräche, die er führen kann - für den Spielstand.
func get_dialogs() -> Array[DialogData]:
	var result: Array[DialogData] = super()
	for stage in stages:
		if stage != null and stage.dialog != null and not result.has(stage.dialog):
			result.append(stage.dialog)
	return result


func _is_reached(stage: DialogStage) -> bool:
	if stage.objective >= 0 and _state_of(stage.mission_id) != MissionTracker.DONE and not _heard_goals.has(_goal_key(stage.mission_id, stage.objective)):
		return false
	match stage.need:
		DialogStage.Need.ALWAYS:
			return true
		DialogStage.Need.STARTED:
			return not _state_of(stage.mission_id).is_empty()
		DialogStage.Need.READY:
			return _state_of(stage.mission_id) in [MissionTracker.READY, MissionTracker.DONE]
		DialogStage.Need.HAND_IN:
			return _state_of(stage.mission_id) == MissionTracker.READY
	return _state_of(stage.mission_id) == MissionTracker.DONE


# Stand einer Mission: "active", "ready", "done" oder leer - nicht angenommen.
func _state_of(mission_id: StringName) -> String:
	var state := get_node_or_null("/root/GameState")
	if state == null:
		return String(_heard_states.get(mission_id, ""))
	var data: Dictionary = state.call("get_mission_state", state.call("level_id_of", self), String(mission_id))
	var value: Variant = data.get("state")
	return String(value) if value is String else ""


func _on_mission_changed(_level_id: String, mission_id: StringName, state: String) -> void:
	_heard_states[mission_id] = state
	_refresh_bubble()
	_report()


# Welche Ziele erfüllt sind, steht nur in der Liste, die der MissionTracker meldet (L2b).
func _on_mission_list_changed(level_id: String, entries: Array) -> void:
	var state := get_node_or_null("/root/GameState")
	if state != null and String(state.call("level_id_of", self)) != level_id:
		return
	_heard_goals.clear()
	for entry: Variant in entries:
		if not entry is Dictionary:
			continue
		var goals: Variant = (entry as Dictionary).get("objectives")
		if not goals is Array:
			continue
		for index in (goals as Array).size():
			var goal: Variant = (goals as Array)[index]
			if goal is Dictionary and (goal as Dictionary).get("done") == true:
				_heard_goals[_goal_key(StringName(String((entry as Dictionary).get("id", ""))), index)] = true
	_refresh_bubble()


func _goal_key(mission_id: StringName, index: int) -> String:
	return "%s#%d" % [mission_id, index]


func _on_talk_finished(completed: bool) -> void:
	var stage := _talk_stage
	_talk_stage = null
	if completed and stage != null and stage.done_event != &"":
		EventBus.mission_event.emit(stage.done_event, 1)
