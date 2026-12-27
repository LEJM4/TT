class_name AdminWindow
extends MenuScreen
## AdminWindow - alles, was beim Prüfen Zeit spart, an einer Stelle (27.12.2026), nur im Debug-Build.
##
##   P         Admin-Modus an und aus: schneller, durch alles gleiten, kein Schaden, Energie immer voll.
##             Anwenden tut ihn der Baustein AdminMode an der Figur (admin_mode_requested)
##   O         dieses Fenster auf und zu
##   T halten  Zeitraffer: Das ganze Spiel läuft time_lapse-mal so schnell, auch Gespräche, Szenen und
##             Fahrten. Die Schritte der Physik bleiben gleich lang, es kommen nur mehr davon
## Im Fenster:
##   Aufgabe   der Titel der nächsten Pflichtmission. "Zum nächsten Ziel" springt dorthin, wohin auch der
##             Bär schicken würde (goal_requested, der HintGuide antwortet). "Mission erfüllen" hakt sie
##             ab (mission_finish_requested, das tut der MissionTracker): Ereignisse, Gegenstände und
##             Belohnung kommen wie sonst, Türen und Kämpfe bleiben, wie sie sind
##   Hilfen    alle Gegner im Raum besiegen - wer gerade nicht zu treffen ist, fällt, sobald er es ist, ein
##             großer Gegner verliert so eine Runde; alles freischalten und Test-Sachen ins Inventar
##   Orte      springt in einen Raum des Levels: dorthin, wo man ankommt, wenn man hineingeht
##   Level     beginnt ein Level von vorn, alles davor gilt als geschafft (SceneManager.jump_to_level);
##             "Level abschliessen" geht in die Zeitkapsel, wie Bild auf
## Solange der Modus an ist, steht "ADMIN" im Bild (Kind Badge), im Zeitraffer auch, wie schnell es geht.
## Das Fenster entscheidet nichts, es bittet nur. Mehrspieler: Es gehört zu einer Figur (player_id); den
## Zeitraffer gibt es nur im Einzelspiel.
## Werte: data/ui/admin_window.tres.
##
## Abschalten: Knoten aus dem LevelFrame löschen - P, O und T bewirken nichts.

const ACTION_MODE := &"debug_admin_mode"
const ACTION_WINDOW := &"debug_admin_window"
const ACTION_LAPSE := &"debug_time_lapse"
## Größe eines Knopfs, in Pixeln.
const BUTTON_SIZE := Vector2(134.0, 14.0)

## Werte-Datei.
@export var settings: AdminWindowSettings

var _is_admin := false
var _open_menus := 0
var _missions: Array = []
var _is_fast := false
var _normal_ticks := 60
# Leben der Gegner, die noch fallen sollen (als Nummern: Bis dahin kann einer verschwinden), und wie lange noch.
var _doomed: Array[int] = []
var _doomed_left := 0.0

@onready var _mode := $Root/Window/Interior/Rows/Columns/Help/Mode as Button
@onready var _task := $Root/Window/Interior/Rows/Columns/Help/Task as Label
@onready var _goal := $Root/Window/Interior/Rows/Columns/Help/Goal as Button
@onready var _finish := $Root/Window/Interior/Rows/Columns/Help/Finish as Button
@onready var _defeat := $Root/Window/Interior/Rows/Columns/Help/Defeat as Button
@onready var _give := $Root/Window/Interior/Rows/Columns/Help/Give as Button
@onready var _places := $Root/Window/Interior/Rows/Columns/Places/Scroll/List as VBoxContainer
@onready var _levels := $Root/Window/Interior/Rows/Columns/Levels/List as VBoxContainer
@onready var _complete := $Root/Window/Interior/Rows/Columns/Levels/Complete as Button
@onready var _badge := $Badge as Label


func _ready() -> void:
	super._ready()
	set_physics_process(false)
	_badge.visible = false
	if not OS.is_debug_build():
		set_process(false)
		set_process_unhandled_input(false)
		return
	if settings == null:
		push_warning("AdminWindow: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = AdminWindowSettings.new()
	_mode.pressed.connect(_toggle_mode)
	_goal.pressed.connect(_on_goal_pressed)
	_finish.pressed.connect(_on_finish_pressed)
	_defeat.pressed.connect(_on_defeat_pressed)
	_give.pressed.connect(_on_give_pressed)
	_complete.pressed.connect(_on_complete_pressed)
	EventBus.admin_mode_changed.connect(_on_admin_mode_changed)
	EventBus.menu_changed.connect(_on_menu_changed)
	EventBus.mission_list_changed.connect(_on_mission_list_changed)
	EventBus.goal_given.connect(_on_goal_given)


func _exit_tree() -> void:
	_set_fast(false)


func _process(_delta: float) -> void:
	_set_fast(Input.is_action_pressed(ACTION_LAPSE) and not get_tree().paused and _is_single_player())


func _unhandled_input(event: InputEvent) -> void:
	var manager := _service("SceneManager")
	if manager != null and manager.call("is_changing"):
		return
	if event.is_action_pressed(ACTION_MODE):
		get_viewport().set_input_as_handled()
		_toggle_mode()
	elif event.is_action_pressed(ACTION_WINDOW):
		get_viewport().set_input_as_handled()
		if is_open():
			close()
		elif _open_menus == 0:
			open()


func _before_open() -> void:
	_show_mode()
	_show_task()
	_build_places()
	_build_levels()
	var state := _service("GameState")
	_complete.disabled = state == null or not state.call("has_run")


# --- Modus und Zeitraffer ---------------------------------------------------------------------------

func _toggle_mode() -> void:
	EventBus.admin_mode_requested.emit(player_id)


func _on_admin_mode_changed(id: int, is_on: bool) -> void:
	if id != player_id:
		return
	_is_admin = is_on
	_show_mode()


func _show_mode() -> void:
	_mode.text = "Admin-Modus: an" if _is_admin else "Admin-Modus: aus"
	var parts := PackedStringArray()
	if _is_admin:
		parts.append("ADMIN")
	if _is_fast:
		parts.append("x%d" % roundi(settings.time_lapse))
	_badge.text = " ".join(parts)
	_badge.visible = not parts.is_empty()


# Schneller heißt: mehr Schritte je Sekunde, jeder so lang wie sonst. So rechnet die Physik gleich genau.
func _set_fast(now_fast: bool) -> void:
	if now_fast == _is_fast:
		return
	_is_fast = now_fast
	if now_fast:
		_normal_ticks = Engine.physics_ticks_per_second
		Engine.physics_ticks_per_second = roundi(_normal_ticks * settings.time_lapse)
		Engine.time_scale = settings.time_lapse
	else:
		Engine.physics_ticks_per_second = _normal_ticks
		Engine.time_scale = 1.0
	_show_mode()


# --- Aufgabe ----------------------------------------------------------------------------------------

func _on_mission_list_changed(_level_id: String, entries: Array) -> void:
	_missions = entries
	if is_open():
		_show_task()


# Die Pflichtmission, die dran ist: die erste laufende, sonst die erste, die noch niemand angenommen hat.
func _next_duty() -> Dictionary:
	var waiting := {}
	for entry: Dictionary in _missions:
		if not bool(entry.get("required", false)):
			continue
		var state := String(entry.get("state", ""))
		if state == MissionTracker.ACTIVE or state == MissionTracker.READY:
			return entry
		if state.is_empty() and waiting.is_empty():
			waiting = entry
	return waiting


func _show_task() -> void:
	var duty := _next_duty()
	_finish.disabled = duty.is_empty()
	if not duty.is_empty():
		_task.text = String(duty.get("title", ""))
	elif _missions.is_empty():
		_task.text = "Hier gibt es keine Missionen"
	else:
		_task.text = "Alle Pflichtmissionen erfüllt"


func _on_goal_pressed() -> void:
	EventBus.goal_requested.emit(player_id)
	var duty := _next_duty()
	if is_open() and not duty.is_empty() and String(duty.get("state", "")).is_empty():
		# Wer Missionen überspringt, hat auch das Gespräch verpasst, das diese hier beginnt.
		EventBus.mission_start_requested.emit(player_id, StringName(String(duty.get("id", ""))))
		EventBus.goal_requested.emit(player_id)
	if is_open():
		close()
		EventBus.notice_requested.emit("Admin", "Kein Ziel bekannt")


# Der HintGuide antwortet sofort. Weiß er keinen Ort, bleibt das Fenster offen.
func _on_goal_given(id: int, found: bool, target: Vector2) -> void:
	if id == player_id and is_open() and found:
		_jump(_free_spot(target + settings.goal_offset))


func _on_finish_pressed() -> void:
	var duty := _next_duty()
	if not duty.is_empty():
		EventBus.mission_finish_requested.emit(player_id, StringName(String(duty.get("id", ""))))


# --- Hilfen -----------------------------------------------------------------------------------------

func _on_defeat_pressed() -> void:
	var player := _player()
	var room := _room_at(player.global_position) if player != null else null
	_doomed.clear()
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Node2D
		if enemy == null or (room != null and not room.contains(enemy.global_position)):
			continue
		var health := enemy.get_node_or_null("Health") as Health
		if health != null and not health.is_dead:
			_doomed.append(health.get_instance_id())
	_doomed_left = settings.defeat_time
	set_physics_process(not _doomed.is_empty())
	close()
	EventBus.notice_requested.emit("Admin", "Kein Gegner hier" if _doomed.is_empty() else "Gegner fallen")


# Mancher ist nur kurz zu treffen, etwa der Zyklop, solange er schaut. Darum so lange, bis jeder getroffen ist.
func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	_doomed_left -= delta
	for id: int in _doomed.duplicate():
		var health := instance_from_id(id) as Health
		if health == null or health.is_dead or health.apply_damage(settings.defeat_damage) > 0.0:
			_doomed.erase(id)
	if _doomed.is_empty() or _doomed_left <= 0.0:
		_doomed.clear()
		set_physics_process(false)


func _on_give_pressed() -> void:
	var state := _service("GameState")
	if state != null:
		state.call("unlock_all")
	var player := _player()
	if player != null and settings.test_items != null:
		for stack in settings.test_items.roll():
			EventBus.loot_granted.emit(stack.item, stack.amount, player.global_position, player)
	close()


# --- Orte -------------------------------------------------------------------------------------------

func _build_places() -> void:
	_clear(_places)
	for node in get_tree().get_nodes_in_group(&"rooms"):
		var room := node as Room
		if room == null:
			continue
		var spot: Variant = _arrival_in(room)
		if spot is Vector2:
			_add_button(_places, room.get_display_name(), _jump.bind(spot))


# Wo man in diesem Raum ankommt: am Startpunkt, hinter dem Durchgang, der hierher führt, oder am Zeitanker.
func _arrival_in(room: Room) -> Variant:
	for node in get_tree().get_nodes_in_group(&"player_spawn"):
		var start := node as Node2D
		if start != null and room.contains(start.global_position):
			return start.global_position
	for node in _passages():
		var arrival: Variant = node.call("get_target_position")
		if arrival is Vector2 and room.contains(arrival) and not room.contains((node as Node2D).global_position):
			return arrival
	for node in get_tree().get_nodes_in_group(&"time_anchors"):
		var anchor := node as TimeAnchor
		if anchor != null and room.contains(anchor.global_position):
			return anchor.global_position + anchor.spawn_offset
	return null


func _passages() -> Array[Node]:
	var scene := get_tree().current_scene
	return scene.find_children("*", "Passage", true, false) if scene != null else []


func _jump(spot: Vector2) -> void:
	close()
	EventBus.teleport_requested.emit(player_id, spot)


# Wer gleitet, darf überall stehen; sonst muss dort Platz sein.
func _free_spot(point: Vector2) -> Vector2:
	var navigation := get_tree().get_first_node_in_group(&"level_navigation") as LevelNavigation
	return navigation.closest_spot(point) if navigation != null else point


func _room_at(point: Vector2) -> Room:
	for node in get_tree().get_nodes_in_group(&"rooms"):
		var room := node as Room
		if room != null and room.contains(point):
			return room
	return null


# --- Level ------------------------------------------------------------------------------------------

func _build_levels() -> void:
	_clear(_levels)
	var state := _service("GameState")
	var epochs: EpochSettings = state.call("get_epochs") if state != null else null
	if epochs == null:
		return
	for info in epochs.epochs:
		if info != null and not settings.hidden_levels.has(info.level_id):
			_add_button(_levels, info.title, _on_level_pressed.bind(info.level_id))
	for level_id in epochs.test_levels:
		if not settings.hidden_levels.has(level_id):
			_add_button(_levels, _level_title(level_id), _on_level_pressed.bind(level_id))


func _level_title(level_id: String) -> String:
	var manager := _service("SceneManager")
	var travel := manager.get("travel") as TravelSettings if manager != null else null
	var info := travel.find(level_id) if travel != null else null
	return info.title if info != null else level_id


func _on_level_pressed(level_id: String) -> void:
	var manager := _service("SceneManager")
	if manager != null and manager.call("jump_to_level", level_id):
		close()


func _on_complete_pressed() -> void:
	close()
	EventBus.level_exit_requested.emit(player_id)


# --- Kleinigkeiten ----------------------------------------------------------------------------------

func _clear(holder: Node) -> void:
	for child in holder.get_children():
		holder.remove_child(child)
		child.queue_free()


func _add_button(holder: Node, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = BUTTON_SIZE
	button.clip_text = true
	button.pressed.connect(action)
	holder.add_child(button)


func _player() -> Node2D:
	for node in get_tree().get_nodes_in_group(&"players"):
		if node.get("player_id") == player_id:
			return node as Node2D
	return null


func _on_menu_changed(id: int, now_open: bool) -> void:
	if id == player_id:
		_open_menus = maxi(_open_menus + (1 if now_open else -1), 0)


func _is_single_player() -> bool:
	var peer := multiplayer.multiplayer_peer
	return peer == null or peer is OfflineMultiplayerPeer


func _service(service_name: String) -> Node:
	return get_node_or_null("/root/" + service_name)
