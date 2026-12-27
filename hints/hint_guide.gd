class_name HintGuide
extends Node
## HintGuide - weiß, welcher Tipp einer Spielfigur gerade weiterhilft (L1d).
##
## Er liest die Tipp-Liste des Levels (data/hints/levels/, Kennung des Levels als
## Name) und hört mit: auf die Missionen (mission_list_changed), die Tageszeit und
## Bitten um Rat (hint_requested). Daraus weiß er für jede Spielfigur, welche Tipps
## gerade gelten - der erste der Liste ist der wichtigste.
## Meldet er mit hint_state_changed, dass es einen neuen Tipp gibt, zeigt der
## Begleiter eine Sprechblase (Baustein HintGiver). Neu ist der wichtigste Tipp,
## solange ihn die Figur nicht gehört hat - aber erst, wenn quiet_time Sekunden lang
## nichts voranging. Kommt sie repeat_time Sekunden nicht weiter, ist er wieder neu.
## Fragt die Figur (hint_requested), antwortet er mit hint_given: dem fertigen Text
## und der Richtung zum Ziel. Fragt sie noch einmal, kommt der nächste, der gilt,
## nach dem letzten wieder der erste.
## Ziele sucht er selbst: Alle Dinge im Level, die aus der Szene target_scene des
## Tipps entstanden sind. Nichts im Level muss dafür markiert werden, und Dinge
## lassen sich frei verschieben, verdoppeln und löschen. Was gerade kein E anbietet -
## ein leerer Busch, der geerntete Bienenstock -, zählt nicht als Ziel, außer der
## Tipp erlaubt es (only_usable aus).
## Geheime Nebenmissionen verrät er nur, wenn ein Tipp sie ausdrücklich nennt.
## Fragt das Admin-Fenster, wo es mit den Pflichtmissionen weitergeht (goal_requested, 27.12.2026),
## nennt er den Ort, zu dem der wichtigste passende Tipp zeigt.
## Er entscheidet nichts im Spiel; im Online-Spiel rechnet jeder Rechner selbst.
## Liegt im LevelFrame; die Testkammer hat ihn direkt.
##
## Abschalten: Knoten löschen - der Begleiter weiß keinen Rat und zeigt kein E.

## So oft prüft er, welche Tipps gelten, in Sekunden.
const CHECK_INTERVAL := 0.25
## Name des Inventars an einer Spielfigur.
const INVENTORY_NAME := "Inventory"
## Name des Bausteins, an dem ein Ding sagt, ob es gerade E anbietet.
const INTERACTABLE_NAME := "Interactable"

## Werte-Datei: Ordner der Listen, Zeiten und Richtungen.
@export var settings: HintSettings

var _list: HintList
# Die Missionen des Levels, wie sie der MissionTracker zuletzt gemeldet hat: Name -> Eintrag.
var _missions := {}
var _phase: StringName = &"day"
# Dinge im Level je Szene, die ein Tipp als Ziel nennt: Pfad der Szene -> Array der Knoten.
var _things := {}
# Je Spielfigur: gehörte Tipps, die dieser Runde, die ruhige Zeit und die letzte Meldung.
var _heard := {}
var _round := {}
var _quiet := {}
var _reported := {}
var _left := 0.0


func _ready() -> void:
	if settings == null:
		push_warning("HintGuide: keine Werte-Datei gesetzt - der Begleiter weiß keinen Rat.")
		return
	for problem in settings.check():
		push_warning("HintGuide: %s - %s" % [settings.resource_path, problem])
	var path := settings.list_path(_find_level_id())
	if path.is_empty():
		return
	_list = load(path) as HintList
	if _list == null:
		push_warning("HintGuide: %s ist keine Tipp-Liste." % path)
		return
	for problem in _list.check():
		push_warning("HintGuide: %s - %s" % [path, problem])
	EventBus.mission_list_changed.connect(_on_mission_list_changed)
	EventBus.day_time_changed.connect(_on_day_time_changed)
	EventBus.hint_requested.connect(_on_hint_requested)
	EventBus.hint_state_requested.connect(_on_hint_state_requested)
	EventBus.goal_requested.connect(_on_goal_requested)
	EventBus.day_time_requested.emit()
	# Erst wenn das ganze Level im Baum ist, stehen alle Dinge an ihrem Ort.
	_find_things.call_deferred()


func _process(delta: float) -> void:
	if _list == null:
		return
	_left -= delta
	if _left > 0.0:
		return
	var passed := CHECK_INTERVAL - _left
	_left = CHECK_INTERVAL
	for player in _players():
		_check_player(player, passed)


## Alle Tipps, die für diese Spielfigur gerade gelten, der wichtigste zuerst.
func valid_hints(player: Node2D) -> Array[HintData]:
	var result: Array[HintData] = []
	if _list == null:
		return result
	for hint in _list.hints:
		if hint != null and _is_valid(hint, player):
			result.append(hint)
	return result


# Meldet für eine Spielfigur, ob es Tipps gibt und ob der wichtigste neu ist.
func _check_player(player: Node2D, passed: float) -> void:
	var id := _id_of(player)
	var quiet: float = _quiet.get(id, 0.0) + passed
	if settings.repeat_time > 0.0 and quiet > settings.repeat_time:
		quiet = settings.quiet_time
		_heard.erase(id)
		_round.erase(id)
	_quiet[id] = quiet
	var hints := valid_hints(player)
	# Von selbst meldet sich der Begleiter nur mit dem wichtigsten Tipp, der das darf.
	var is_new := false
	for hint in hints:
		if hint.announce:
			is_new = quiet >= settings.quiet_time and not _listed(_heard, id).has(hint.id)
			break
	var state := [not hints.is_empty(), is_new]
	if _reported.get(id) != state:
		_reported[id] = state
		EventBus.hint_state_changed.emit(id, state[0], state[1])


func _is_valid(hint: HintData, player: Node2D) -> bool:
	if hint.mission != &"" and not _fits_mission(hint):
		return false
	if hint.when_all_done and not _is_all_done():
		return false
	if hint.with_item != null and _count(player, hint.with_item) < hint.item_amount:
		return false
	if hint.without_item != null and _count(player, hint.without_item) >= hint.item_amount:
		return false
	if hint.with_unlock != &"" and not _is_unlocked(hint.with_unlock):
		return false
	if hint.without_unlock != &"" and _is_unlocked(hint.without_unlock):
		return false
	if not hint.phases.is_empty() and not hint.phases.has(_phase):
		return false
	if hint.unless_flag != &"" and _has_flag(hint.unless_flag):
		return false
	if hint.target_scene == null:
		return true
	var target := _nearest(hint.target_scene, player.global_position, hint.only_usable)
	if target == null:
		return false
	var point := _point_of(target, player.global_position)
	if hint.same_room and _is_elsewhere(point, player.global_position):
		return false
	return hint.within_tiles <= 0.0 or point.distance_to(player.global_position) <= ViewSettings.tiles(hint.within_tiles)


# Hat die Mission den Stand, den der Tipp verlangt?
func _fits_mission(hint: HintData) -> bool:
	var entry: Variant = _missions.get(String(hint.mission))
	if not entry is Dictionary:
		return false
	var state := String((entry as Dictionary).get("state", ""))
	match hint.mission_state:
		HintData.MissionState.READY:
			return state == MissionTracker.READY
		HintData.MissionState.NOT_TAKEN:
			return state.is_empty()
		HintData.MissionState.DONE:
			return state == MissionTracker.DONE
	if state != MissionTracker.ACTIVE:
		return false
	if hint.objective < 0:
		return true
	var objectives: Array = (entry as Dictionary).get("objectives", [])
	if hint.objective >= objectives.size() or _is_objective_done(objectives[hint.objective]):
		return false
	if hint.in_order:
		for index in hint.objective:
			if not _is_objective_done(objectives[index]):
				return false
	return true


func _is_objective_done(objective: Variant) -> bool:
	return objective is Dictionary and bool((objective as Dictionary).get("done", false))


# Sind alle Pflichtmissionen erfüllt? Ohne Missionen im Level: nein.
func _is_all_done() -> bool:
	if _missions.is_empty():
		return false
	for entry: Dictionary in _missions.values():
		if bool(entry.get("required", false)) and String(entry.get("state", "")) != MissionTracker.DONE:
			return false
	return true


# Beantwortet die Bitte einer Spielfigur: der nächste Tipp, der gilt.
func _on_hint_requested(player_id: int, source_id: int) -> void:
	if not is_inside_tree():
		return
	var player := _player(player_id)
	if player == null:
		return
	_find_things()
	var hints := valid_hints(player)
	if hints.is_empty():
		return
	var told := _listed(_round, player_id)
	var chosen: HintData = null
	for hint in hints:
		if not told.has(hint.id):
			chosen = hint
			break
	if chosen == null:
		# Alles erzählt - er beginnt wieder beim wichtigsten.
		told.clear()
		chosen = hints[0]
	told[chosen.id] = true
	_listed(_heard, player_id)[chosen.id] = true
	_quiet[player_id] = 0.0
	var exit := _exit_to(chosen, player)
	if exit != null:
		# Dass es dort hinausgeht, sagt er nur einmal - nicht für jedes Ziel draußen.
		for hint in hints:
			if _exit_to(hint, player) != null:
				told[hint.id] = true
	_answer(chosen, exit, player, source_id)
	_check_player(player, 0.0)


# Wo geht es mit den Pflichtmissionen weiter? Der Ort des ersten Tipps, der dazu etwas sagt.
func _on_goal_requested(player_id: int) -> void:
	var player := _player(player_id)
	if player == null or not is_inside_tree():
		return
	_find_things()
	for hint in valid_hints(player):
		if hint.target_scene == null or hint.same_room or not _is_about_duty(hint):
			continue
		var from := player.global_position
		var target := _nearest(hint.target_scene, from, hint.only_usable)
		if target != null:
			EventBus.goal_given.emit(player_id, true, _point_of(target, from))
			return
	EventBus.goal_given.emit(player_id, false, Vector2.ZERO)


# Hilft der Tipp bei einer Pflichtmission weiter, oder ist alles erfüllt und er führt zur Zeitkapsel?
func _is_about_duty(hint: HintData) -> bool:
	if hint.mission == &"":
		return hint.when_all_done
	var entry: Variant = _missions.get(String(hint.mission))
	return entry is Dictionary and bool((entry as Dictionary).get("required", false))


# Meldet den fertigen Text. exit: Durchgang, wenn das Ziel in einem anderen Raum liegt.
func _answer(hint: HintData, exit: Node2D, player: Node2D, source_id: int) -> void:
	var from := player.global_position
	var target := exit
	if target == null and hint.target_scene != null:
		target = _nearest(hint.target_scene, from, hint.only_usable)
	var direction := _point_of(target, from) - from if target != null else Vector2.ZERO
	var text := hint.text if exit == null else settings.other_room_text
	text = text.replace(HintData.DIRECTION, settings.describe(direction))
	EventBus.hint_given.emit(_id_of(player), source_id, text, direction)


# Der Durchgang, durch den es zuerst gehen muss, weil das Ziel in einem anderen Raum
# liegt. null: Das Ziel ist hier, es gibt keins, oder es ist selbst ein Durchgang.
func _exit_to(hint: HintData, player: Node2D) -> Node2D:
	if hint.target_scene == null or settings.passage_scene == null or hint.target_scene == settings.passage_scene:
		return null
	var from := player.global_position
	var target := _nearest(hint.target_scene, from, hint.only_usable)
	if target == null or not _is_elsewhere(_point_of(target, from), from):
		return null
	return _nearest(settings.passage_scene, from, false)


# Sucht alle Dinge im Level, zu denen ein Tipp zeigen kann - und die Durchgänge.
func _find_things() -> void:
	_things.clear()
	if _list == null or not is_inside_tree():
		return
	for hint in _list.hints:
		if hint != null and hint.target_scene != null:
			_things[hint.target_scene.resource_path] = []
	if settings.passage_scene != null:
		_things[settings.passage_scene.resource_path] = []
	_collect(_level_root())


func _collect(node: Node) -> void:
	if node == null:
		return
	if _things.has(node.scene_file_path) and node is Node2D:
		(_things[node.scene_file_path] as Array).append(node)
	for child in node.get_children():
		_collect(child)


# Das nächste Ding dieser Szene; Dinge im selben Raum gehen vor. Mit only_usable
# zählen nur die, die gerade E anbieten. null, wenn es keins gibt.
func _nearest(scene: PackedScene, from: Vector2, only_usable: bool) -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	var best_elsewhere := true
	for thing: Variant in _things.get(scene.resource_path, []):
		if not is_instance_valid(thing) or not _counts(thing as Node2D, only_usable):
			continue
		var point := _point_of(thing as Node2D, from)
		var elsewhere := _is_elsewhere(point, from)
		var distance := point.distance_squared_to(from)
		if best == null or (best_elsewhere and not elsewhere) or (best_elsewhere == elsewhere and distance < best_distance):
			best = thing as Node2D
			best_distance = distance
			best_elsewhere = elsewhere
	return best


# Zählt das Ding als Ziel? Zerstörtes nie; was kein E hat, immer - außer es sagt selbst nein.
func _counts(thing: Node2D, only_usable: bool) -> bool:
	if thing == null or not thing.is_inside_tree() or thing.is_queued_for_deletion():
		return false
	var destroyed: Variant = thing.call("is_destroyed") if thing.has_method("is_destroyed") else thing.get("is_destroyed")
	if destroyed == true:
		return false
	# Ein Ding kann selbst sagen, dass es kein Ziel mehr ist (L2a) - etwa ein Schaf im Pferch.
	if thing.has_method("is_hint_target") and thing.call("is_hint_target") != true:
		return false
	if not only_usable:
		return true
	var interactable := thing.get_node_or_null(INTERACTABLE_NAME) as Interactable
	return interactable == null or interactable.can_interact()


# Wo das Ding von from aus am nächsten ist. Meist sein Ort; Wasser hat keinen - dort
# zählt die nächste Stelle der Flächen, an denen E wirkt.
func _point_of(thing: Node2D, from: Vector2) -> Vector2:
	var shore := thing as WaterShore
	return shore.closest_point(from) if shore != null else thing.global_position


# Liegen die beiden Punkte in verschiedenen Räumen?
func _is_elsewhere(point: Vector2, from: Vector2) -> bool:
	var here := _room_at(from)
	var there := _room_at(point)
	return here != null and there != null and here != there


func _room_at(point: Vector2) -> Room:
	for node in get_tree().get_nodes_in_group("rooms"):
		var room := node as Room
		if room != null and room.contains(point):
			return room
	return null


# Das Wörterbuch dieser Spielfigur in holder; legt es an, wenn es fehlt.
func _listed(holder: Dictionary, player_id: int) -> Dictionary:
	if not holder.has(player_id):
		holder[player_id] = {}
	return holder[player_id]


func _count(player: Node2D, item: ItemData) -> int:
	var inventory := player.get_node_or_null(INVENTORY_NAME) as Inventory
	return inventory.count(item) if inventory != null else 0


func _is_unlocked(unlock_id: StringName) -> bool:
	var state := _game_state()
	return state != null and bool(state.call("is_unlocked", unlock_id))


func _has_flag(flag_id: StringName) -> bool:
	var state := _game_state()
	return state != null and bool(state.call("has_flag", flag_id))


func _players() -> Array[Node2D]:
	var result: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group("players"):
		if node is Node2D and node.get("player_id") is int:
			result.append(node as Node2D)
	return result


func _player(player_id: int) -> Node2D:
	for player in _players():
		if _id_of(player) == player_id:
			return player
	return null


func _id_of(player: Node2D) -> int:
	return int(player.get("player_id"))


# Neuer Stand der Missionen: Ging etwas voran, beginnt die ruhige Zeit von vorn, und
# auf Nachfrage kommt wieder der wichtigste Tipp zuerst.
func _on_mission_list_changed(_level_id: String, entries: Array) -> void:
	var missions := {}
	for entry: Variant in entries:
		if entry is Dictionary:
			missions[String((entry as Dictionary).get("id", ""))] = entry
	if missions == _missions:
		return
	_missions = missions
	_quiet.clear()
	_round.clear()


func _on_day_time_changed(_seconds: float, phase: StringName, _darkness: float) -> void:
	_phase = phase


# Jemand kam später dazu: Bei der nächsten Prüfung meldet er den Stand aller Figuren neu.
func _on_hint_state_requested() -> void:
	_reported.clear()


func _level_root() -> Node:
	var root: Node = self
	while root.owner != null:
		root = root.owner
	return root


func _find_level_id() -> String:
	var state := _game_state()
	if state != null:
		return String(state.call("level_id_of", self))
	return _level_root().scene_file_path.get_file().get_basename()


func _game_state() -> Node:
	return get_node_or_null("/root/GameState")
