class_name MissionProgress
extends RefCounted
## MissionProgress - wie weit die Missionen eines Levels sind, aus dem Spielstand gelesen (Z).
##
## Der MissionTracker führt die Missionen des Levels, in dem man gerade ist. Wer von außen
## wissen will, was in einem Level noch offen ist - die Zeitkarte -, liest es hiermit: aus der
## Missionen-Datei des Levels und dem Stand in GameState. Gezählt wird wie im
## MissionTracker: Pflicht, Neben, Geheim. Er ändert nichts.

## Pflichtmissionen: erfüllt und alle.
var required_done := 0
var required_all := 0
## Nebenmissionen, von denen man weiß: erfüllt und alle.
var side_done := 0
var side_all := 0
## Geheime Nebenmissionen: erfüllt und alle.
var secret_done := 0
var secret_all := 0


## Der Fortschritt eines Levels; missions ist seine Missionen-Datei, state GameState.
## Ohne Datei oder ohne GameState ist alles 0.
static func read(level_id: String, missions: MissionList, state: Node) -> MissionProgress:
	var result := MissionProgress.new()
	if missions == null:
		return result
	for mission in missions.missions:
		if mission == null or mission.id == &"":
			continue
		var data: Dictionary = state.call("get_mission_state", level_id, String(mission.id)) if state != null else {}
		var done := int(String(data.get("state", "")) == MissionTracker.DONE)
		if mission.required:
			result.required_all += 1
			result.required_done += done
		elif mission.is_hidden():
			result.secret_all += 1
			result.secret_done += done
		else:
			result.side_all += 1
			result.side_done += done
	return result


## Gibt es hier noch etwas Geheimes, das nicht gelüftet ist?
func has_open_secret() -> bool:
	return secret_done < secret_all


## Ist alles erledigt, auch das Geheime?
func is_complete() -> bool:
	return required_done == required_all and side_done == side_all and secret_done == secret_all
