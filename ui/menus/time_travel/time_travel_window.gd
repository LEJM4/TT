extends MenuScreen
## TimeTravelWindow - das Zeitreise-Fenster in der Zeitkapsel (M21): alle Epochen
## in der Reihenfolge der Reise, darunter im Debug-Build die Testlevel.
##
## Seit Z nur noch der Rückfall: Im LevelFrame steht vor ihm die Zeitkarte
## (TimeMapWindow). Sie geht zuerst auf, und weil dann schon ein Fenster offen ist,
## bleibt dieses hier zu. Ist sie gelöscht, geht wieder dieses auf.
##
## Es geht auf, wenn die eigene Figur am Kristall E drückt
## (EventBus.travel_window_requested mit ihrer player_id) - nur, wenn sonst kein
## Fenster dieser Figur offen ist. Je Epoche eine Zeile mit Name und Stand:
## "abgeschlossen", "offen" oder grau "erst nach der Steinzeit". Eine offene Zeile
## meldet travel_requested und schliesst das Fenster; reisen tut der SceneManager.
## "Hierbleiben" und Esc schliessen es. Gewählt ist beim Öffnen die erste Epoche,
## die offen und noch nicht abgeschlossen ist.
## Das Fenster entscheidet nichts: Die Epochen und was offen ist, sagt GameState
## (get_epochs, is_level_open, is_level_completed), die Namen der Testlevel stehen
## in data/world/travel.tres. Ohne GameState oder ohne Epochen-Datei stehen alle
## Level aus travel.tres offen da, wie vor M21.
## Im Online-Spiel hat jeder Spieler sein Fenster (player_id); gereist wird gemeinsam.
##
## Abschalten: Knoten aus dem LevelFrame löschen - am Kristall gilt wieder das Gespräch.

## Grösse einer Zeile in Pixeln.
const ROW_SIZE := Vector2(236, 18)

## Die Reisedaten: Namen der Testlevel, ohne Epochen alle Level.
@export var travel: TravelSettings
## Stand einer abgeschlossenen Epoche.
@export var completed_text := "abgeschlossen"
## Stand einer offenen Epoche, die noch nicht abgeschlossen ist.
@export var open_text := "offen"
## Stand einer gesperrten Epoche; %s ist der Name der vorigen mit Artikel, etwa "der Steinzeit".
@export var locked_text := "erst nach %s"
## Farbe einer gesperrten Zeile.
@export var locked_color := Color(0.6, 0.6, 0.6, 1)

var _open_menus := 0
var _frontier: Button

@onready var _epoch_rows := $Root/Window/Interior/Rows/Epochs as VBoxContainer
@onready var _test_title := $Root/Window/Interior/Rows/TestTitle as Label
@onready var _test_rows := $Root/Window/Interior/Rows/Tests as VBoxContainer
@onready var _stay := $Root/Window/Interior/Rows/Stay as Button


func _ready() -> void:
	super._ready()
	_stay.pressed.connect(back)
	EventBus.travel_window_requested.connect(_on_travel_window_requested)
	EventBus.menu_changed.connect(_on_menu_changed)


func _before_open() -> void:
	_rebuild()


# Gewählt ist die erste Epoche, die offen und noch nicht abgeschlossen ist.
func _focus_first() -> void:
	if _can_focus(_frontier):
		_frontier.grab_focus()
		return
	super._focus_first()


func _rebuild() -> void:
	for holder in [_epoch_rows, _test_rows]:
		for child in (holder as Node).get_children():
			(holder as Node).remove_child(child)
			child.queue_free()
	_frontier = null
	var state := _game_state()
	var epochs: EpochSettings = state.call("get_epochs") if state != null else null
	if epochs == null:
		_build_without_epochs()
	else:
		_build_epochs(epochs, state)
		_build_tests(epochs)
	_test_title.visible = _test_rows.get_child_count() > 0
	_test_rows.visible = _test_title.visible
	_hook_controls()


func _build_epochs(epochs: EpochSettings, state: Node) -> void:
	var previous: EpochInfo = null
	for info in epochs.epochs:
		if info == null:
			continue
		var reachable: bool = state.call("is_level_open", info.level_id)
		var done: bool = state.call("is_level_completed", info.level_id)
		var status := completed_text if done else open_text
		if not reachable:
			var after := previous.title_after if previous != null else ""
			status = locked_text % after if locked_text.contains("%s") else locked_text
		var row := _make_row(info.level_id, info.title, status, reachable)
		_epoch_rows.add_child(row)
		if reachable and not done and _frontier == null:
			_frontier = row
		previous = info


func _build_tests(epochs: EpochSettings) -> void:
	if not OS.is_debug_build():
		return
	for level_id in epochs.test_levels:
		var info := travel.find(level_id) if travel != null else null
		if info == null:
			continue
		_test_rows.add_child(_make_row(level_id, _title_of(info), "", true))


# Ohne Epochen: alle Level der Reisedaten, alle offen - wie vor M21.
func _build_without_epochs() -> void:
	if travel == null:
		return
	for info in travel.levels:
		if info != null and not info.id.is_empty():
			_epoch_rows.add_child(_make_row(info.id, _title_of(info), "", true))


func _make_row(level_id: String, title: String, status: String, can_travel: bool) -> Button:
	var button := Button.new()
	button.name = "Row_" + level_id
	button.theme_type_variation = &"SlotButton"
	button.custom_minimum_size = ROW_SIZE
	button.set_meta("level_id", level_id)
	_add_label(button, title, &"MenuHeading", false)
	if not status.is_empty():
		_add_label(button, status, &"MenuInfo", true)
	if can_travel:
		button.pressed.connect(_on_row_pressed.bind(level_id))
	else:
		# Gesperrt: grau, mit dem Rahmen einer normalen Zeile; Tastatur und Klick wirken nicht.
		button.disabled = true
		var look := _root.theme
		if look != null and look.has_stylebox(&"normal", &"SlotButton"):
			button.add_theme_stylebox_override(&"disabled", look.get_stylebox(&"normal", &"SlotButton"))
		button.modulate = locked_color
	return button


func _add_label(button: Button, text: String, variation: StringName, right: bool) -> void:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.position = Vector2(6, 3)
	label.size = Vector2(ROW_SIZE.x - 12, 12)
	if right:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	button.add_child(label)


func _title_of(info: LevelInfo) -> String:
	return info.title if not info.title.is_empty() else info.id


func _on_row_pressed(level_id: String) -> void:
	if not is_open() or has_open_child():
		return
	close()
	EventBus.travel_requested.emit(player_id, level_id)


func _on_travel_window_requested(who: int) -> void:
	if who != player_id or is_open() or _open_menus > 0:
		return
	open()


func _on_menu_changed(id: int, now_open: bool) -> void:
	if id != player_id:
		return
	_open_menus = maxi(_open_menus + (1 if now_open else -1), 0)


func _game_state() -> Node:
	return get_node_or_null("/root/GameState")
