class_name MissionCondition
extends Node
## MissionCondition - sagt einem Ding, ob ein Missionsziel erfüllt ist (L1a).
##
## Benutzung: die Szene mission_condition.tscn als Kind an ein Ding hängen, im
## Inspektor die Mission (mission_id) und das Ziel (objective) wählen und im
## Ding is_met fragen oder auf met_changed hören. So reagiert die große Eiche erst,
## wenn die Zeichen an der Höhlenwand gedeutet sind.
## Den Stand liest der Baustein aus der Liste, die der MissionTracker des Levels
## meldet (EventBus.mission_list_changed) - die erste Meldung nach dem Betreten
## bringt den Stand aus dem Spielstand. Er entscheidet nichts: über Missionen der
## MissionTracker, über das, was daraus folgt, das Ding.
## Ohne mission_id gilt die Bedingung immer als erfüllt.
##
## Abschalten: Knoten löschen - das Ding fragt nicht mehr nach und reagiert gleich.

## Die Bedingung ist erfüllt worden - oder nicht mehr.
signal met_changed(is_met: bool)

## Name der Mission in der Missionen-Datei des Levels, etwa "cave_riddle". Leer: immer erfüllt.
@export var mission_id: StringName = &""
## Nummer des Ziels, ab 0 gezählt - so wie die Ziele in der Mission stehen.
## -1: Die ganze Mission muss erfüllt sein.
@export var objective := -1
## Reicht es schon, dass die Mission angenommen ist (L2a)? So geht das Gatter der Schafe auf,
## sobald der Hirte um Hilfe gebeten hat. objective zählt dann nicht.
@export var when_started := false

## Ist die Bedingung erfüllt?
var is_met := false

var _level_id := ""


func _ready() -> void:
	if mission_id == &"":
		is_met = true
		return
	var state := get_node_or_null("/root/GameState")
	if state != null:
		_level_id = String(state.call("level_id_of", self))
	EventBus.mission_list_changed.connect(_on_mission_list_changed)


func _on_mission_list_changed(level_id: String, entries: Array) -> void:
	if not _level_id.is_empty() and level_id != _level_id:
		return
	var now := _check(entries)
	if now == is_met:
		return
	is_met = now
	met_changed.emit(is_met)


# Steht die Mission in der Liste und ist das Ziel erfüllt?
func _check(entries: Array) -> bool:
	for entry: Variant in entries:
		if not entry is Dictionary or String((entry as Dictionary).get("id", "")) != String(mission_id):
			continue
		var mission := entry as Dictionary
		if when_started:
			return not String(mission.get("state", "")).is_empty()
		if String(mission.get("state", "")) == MissionTracker.DONE:
			return true
		if objective < 0:
			return false
		var objectives: Variant = mission.get("objectives")
		if not objectives is Array or objective >= (objectives as Array).size():
			return false
		var goal: Variant = (objectives as Array)[objective]
		return goal is Dictionary and (goal as Dictionary).get("done") == true
	return false
