extends MenuScreen
## TimeMapWindow - die Zeitkarte am Kristall der Zeitkapsel (Z): alle Epochen am Zeitstrom, mit
## dem, was dort noch offen ist.
##
## Sie geht auf, wenn die eigene Figur am Kristall E drückt
## (EventBus.travel_window_requested mit ihrer player_id) - nur, wenn sonst kein Fenster
## dieser Figur offen ist. Jede Epoche ist eine Station: hell und mit Haken, wenn sie
## abgeschlossen ist, hell, wenn sie offen ist, sonst dunkel. Bis zur neuesten leuchtet der
## Strom. Unten steht zur gewählten Station: Pflicht, Neben und ob noch etwas verborgen ist -
## was, verrät sie nicht.
## Eine offene Station meldet travel_requested und schließt die Karte; reisen tut der
## SceneManager, auch zurück in alte Level. Gewählt ist beim Öffnen die erste Epoche, die
## offen und noch nicht abgeschlossen ist.
## Unten links der Begleiter: Der Knopf wechselt durch alle, die sich angeschlossen haben, und
## "niemand" (EventBus.companion_choice_requested). Im Debug-Build stehen daneben die
## Testlevel.
## Sie entscheidet nichts: Epochen, Reihenfolge und Begleiter sagt GameState, die Missionen
## stehen in data/missions/ (MissionProgress zählt), die Texte in data/ui/time_map.tres.
## Im Online-Spiel hat jeder Spieler seine Karte (player_id); gereist wird gemeinsam.
##
## Abschalten: Knoten aus dem LevelFrame löschen - am Kristall geht dann wieder das einfache
## Zeitreise-Fenster aus M21 auf. Es steht im LevelFrame hinter ihr und merkt, dass schon ein
## Fenster offen ist. Ebenso ohne Epochen-Datei oder ohne GameState.

## Größe des Knopfs einer Station in Pixeln.
const STATION_SIZE := Vector2(40, 40)
## Breite des Namens unter einer Station.
const NAME_WIDTH := 78.0
## Name des Hakens im Knopf.
const CHECK_NAME := "Check"

## Werte und Texte.
@export var settings: TimeMapSettings
## Die Reisedaten - für die Namen der Testlevel.
@export var travel: TravelSettings
## Rahmen einer Station: offen, gewählt, gesperrt.
@export var frame_open: Texture2D
@export var frame_chosen: Texture2D
@export var frame_locked: Texture2D
## Haken an einer abgeschlossenen Station.
@export var check_icon: Texture2D

var _open_menus := 0
var _stations: Array[Button] = []
var _names: Array[Label] = []
var _frontier: Button
var _last_station: Button

@onready var _map := $Root/Window/Interior/Rows/Map as Control
@onready var _bright := $Root/Window/Interior/Rows/Map/Reached as Control
@onready var _title := $Root/Window/Interior/Rows/Details/Lines/Top/Name as Label
@onready var _status := $Root/Window/Interior/Rows/Details/Lines/Top/Status as Label
@onready var _progress := $Root/Window/Interior/Rows/Details/Lines/Progress as Label
@onready var _note := $Root/Window/Interior/Rows/Details/Lines/Bottom/Note as Label
@onready var _hint := $Root/Window/Interior/Rows/Details/Lines/Bottom/Hint as Label
@onready var _companion := $Root/Window/Interior/Rows/Buttons/Companion as Button
@onready var _tests := $Root/Window/Interior/Rows/Buttons/Tests as HBoxContainer
@onready var _stay := $Root/Window/Interior/Rows/Buttons/Stay as Button


func _ready() -> void:
	super._ready()
	if settings == null:
		push_warning("TimeMapWindow: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = TimeMapSettings.new()
	_stay.pressed.connect(back)
	_companion.pressed.connect(_on_companion_pressed)
	EventBus.travel_window_requested.connect(_on_travel_window_requested)
	EventBus.menu_changed.connect(_on_menu_changed)
	EventBus.companion_choice_changed.connect(_on_companion_choice_changed)


# Links und rechts wandern am Strom entlang, hoch und runter zwischen Strom und Knöpfen.
func _input(event: InputEvent) -> void:
	if is_open() and not has_open_child() and _accepts_input():
		var vertical := _direction(event, [&"ui_up", &"move_up"], [&"ui_down", &"move_down"])
		if vertical != 0:
			get_viewport().set_input_as_handled()
			_move_row(vertical)
			return
	super._input(event)


func _before_open() -> void:
	_rebuild()


func _focus_first() -> void:
	if _can_focus(_frontier):
		_frontier.grab_focus()
		return
	super._focus_first()


func _on_travel_window_requested(who: int) -> void:
	if who != player_id or is_open() or _open_menus > 0:
		return
	var epochs := _epochs()
	if epochs != null and not epochs.epochs.is_empty():
		open()


func _on_menu_changed(id: int, now_open: bool) -> void:
	if id == player_id:
		_open_menus = maxi(_open_menus + (1 if now_open else -1), 0)


func _rebuild() -> void:
	for node: Node in _stations + _names + _tests.get_children():
		node.get_parent().remove_child(node)
		node.queue_free()
	_stations.clear()
	_names.clear()
	_frontier = null
	_last_station = null
	var state := _game_state()
	var epochs := _epochs()
	var previous: EpochInfo = null
	var reached := 0.0
	var infos: Array[EpochInfo] = []
	for info in epochs.epochs:
		if info != null:
			infos.append(info)
	for index in infos.size():
		var info := infos[index]
		var at := Vector2(_map.custom_minimum_size.x * (index + 0.5) / infos.size(), 0.0)
		at.y = settings.stream_y(at.x)
		var is_open_now: bool = state.call("is_level_open", info.level_id)
		var is_done: bool = state.call("is_level_completed", info.level_id)
		var station := _add_station(info, at.round(), is_open_now, is_done)
		station.set_meta("after", previous.title_after if previous != null else "")
		if is_open_now:
			reached = at.x
			if not is_done and _frontier == null:
				_frontier = station
		previous = info
	# Bis zur neuesten offenen Epoche leuchtet der Strom.
	_bright.size = Vector2(reached, _map.custom_minimum_size.y)
	if _frontier == null and not _stations.is_empty():
		_frontier = _stations[-1]
	_build_tests(epochs)
	_show_companion()
	_hook_controls()


func _add_station(info: EpochInfo, at: Vector2, is_open_now: bool, is_done: bool) -> Button:
	var button := Button.new()
	button.name = "Station_" + info.level_id
	button.position = at - STATION_SIZE * 0.5
	button.size = STATION_SIZE
	button.set_meta("epoch", info)
	button.set_meta("is_open", is_open_now)
	button.set_meta("is_done", is_done)
	var plain := StyleBoxTexture.new()
	plain.texture = frame_open if is_open_now else frame_locked
	var chosen := StyleBoxTexture.new()
	chosen.texture = frame_chosen
	for state_name: StringName in [&"normal", &"disabled", &"pressed"]:
		button.add_theme_stylebox_override(state_name, plain)
	for state_name: StringName in [&"hover", &"hover_pressed", &"focus"]:
		button.add_theme_stylebox_override(state_name, chosen)
	if info.icon != null:
		var picture := TextureRect.new()
		picture.name = "Icon"
		picture.texture = info.icon
		picture.size = STATION_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.modulate = Color.WHITE if is_open_now else settings.locked_color
		button.add_child(picture)
	if is_done and check_icon != null:
		var check := TextureRect.new()
		check.name = CHECK_NAME
		check.texture = check_icon
		check.position = STATION_SIZE - Vector2(13, 12)
		check.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(check)
	button.pressed.connect(_on_station_pressed.bind(button))
	button.focus_entered.connect(_show_details.bind(button))
	_map.add_child(button)
	_stations.append(button)
	var label := Label.new()
	label.text = info.title
	label.theme_type_variation = &"MenuInfo"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(NAME_WIDTH, 12)
	label.position = Vector2(at.x - NAME_WIDTH * 0.5, at.y + STATION_SIZE.y * 0.5 + 2.0).round()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not is_open_now:
		label.modulate = settings.locked_color
	_map.add_child(label)
	_names.append(label)
	return button


func _move_row(step: int) -> void:
	var on_stream := _stations.has(get_viewport().gui_get_focus_owner())
	if on_stream and step > 0:
		for button: Control in [_companion, _stay]:
			if _can_focus(button):
				button.grab_focus()
				return
	elif not on_stream and step < 0 and _can_focus(_last_station):
		_last_station.grab_focus()


# Was zur gewählten Station unten steht.
func _show_details(station: Button) -> void:
	_last_station = station
	var info := station.get_meta("epoch") as EpochInfo
	var is_open_now: bool = station.get_meta("is_open")
	var is_done: bool = station.get_meta("is_done")
	_title.text = info.title
	_status.text = settings.completed_text if is_done else (settings.open_text if is_open_now else settings.locked_text)
	if not is_open_now:
		_progress.text = ""
		var after := String(station.get_meta("after"))
		_note.text = settings.locked_reason % after if settings.locked_reason.contains("%s") else settings.locked_reason
		_hint.text = ""
		return
	_hint.text = settings.travel_hint if _can_travel() else settings.no_travel_hint
	var progress := MissionProgress.read(info.level_id, settings.missions_of(info.level_id), _game_state())
	if not is_done:
		# Abgebrochene Reisen zählen nicht: Was dort wartet, sagt die Karte noch nicht.
		_progress.text = ""
		_note.text = settings.new_text
		return
	_progress.text = settings.required_text % [progress.required_done, progress.required_all]
	if progress.side_all > 0:
		_progress.text += "   " + settings.side_text % [progress.side_done, progress.side_all]
	if progress.has_open_secret():
		_note.text = settings.secret_open_text
	else:
		_note.text = settings.all_done_text if progress.is_complete() else settings.unfinished_text


func _on_station_pressed(station: Button) -> void:
	if not is_open() or has_open_child() or not station.get_meta("is_open") or not _can_travel():
		return
	_travel_to((station.get_meta("epoch") as EpochInfo).level_id)


func _travel_to(level_id: String) -> void:
	if not is_open() or not _can_travel():
		return
	close()
	EventBus.travel_requested.emit(player_id, level_id)


# Gereist wird nur, wenn kein Lauf läuft - das weiß GameState, entscheiden tut der SceneManager.
func _can_travel() -> bool:
	var state := _game_state()
	return state == null or not bool(state.call("has_run"))


func _build_tests(epochs: EpochSettings) -> void:
	_tests.visible = false
	if not OS.is_debug_build() or not _can_travel():
		return
	for level_id in epochs.test_levels:
		var info := travel.find(level_id) if travel != null else null
		if info == null:
			continue
		var button := Button.new()
		button.name = "Test_" + level_id
		button.text = info.title if not info.title.is_empty() else level_id
		button.pressed.connect(_travel_to.bind(level_id))
		_tests.add_child(button)
		_tests.visible = true


# Der Knopf mit dem Begleiter - nur, wenn sich schon einer angeschlossen hat.
func _show_companion() -> void:
	var state := _game_state()
	var known: PackedStringArray = state.call("get_companions") if state != null else PackedStringArray()
	_companion.visible = not known.is_empty()
	if known.is_empty():
		return
	var info: CompanionInfo = state.call("get_companion_info", state.call("get_companion_of", player_id))
	_companion.text = settings.companion_text % (info.title if info != null else String(state.call("get_nobody_text")))


# Der nächste in der Reihe: alle, die sich angeschlossen haben, dann niemand.
func _on_companion_pressed() -> void:
	var state := _game_state()
	if state == null:
		return
	var choices: PackedStringArray = state.call("get_companions")
	choices.append("")
	var index := choices.find(String(state.call("get_companion_of", player_id)))
	EventBus.companion_choice_requested.emit(player_id, StringName(choices[(index + 1) % choices.size()]))


func _on_companion_choice_changed(_who: int, _companion_id: StringName) -> void:
	if is_open():
		_show_companion()


func _epochs() -> EpochSettings:
	var state := _game_state()
	return state.call("get_epochs") if state != null else null


func _game_state() -> Node:
	return get_node_or_null("/root/GameState")
