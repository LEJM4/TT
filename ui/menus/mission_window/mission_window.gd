extends MenuScreen
## MissionWindow - das Fenster auf M mit allen Missionen des Levels (Nachbesserung
## von L1a; vorher die zweite Seite des Fensters mit Karte und Missionen aus M20b -
## die Karte ist auf Wunsch des Nutzers ganz entfallen).
##
## M öffnet es, wenn sonst kein Fenster der Figur offen ist - kein Gespräch, kein
## Inventar, keine Pause - und kein Szenenwechsel läuft; M oder Esc schließt es.
## Oben rechts der Name des Levels, den die Reisedaten nennen. Darunter alle
## angenommenen Missionen, wie der MissionTracker sie meldet (mission_list_changed):
## Pflicht zuerst, erfüllte zuletzt und blass, je Titel, Art und Stand, Beschreibung
## und Ziele mit Fortschritt wie "Äste 1/2". Geheime Nebenmissionen (seit dem
## 19.12.2026) stehen erst darin, wenn sie erfüllt sind, als Art "Geheim". W, S,
## die Pfeiltasten hoch und runter und das Mausrad blättern.
## Wie beim Inventar läuft die Welt weiter, nur die eigene Figur bleibt stehen
## (menu_changed); im Mehrspieler hat jeder Spieler sein Fenster (player_id).
## Das Fenster entscheidet nichts. Werte in data/ui/mission_window.tres
## (MissionWindowSettings).
##
## Abschalten: Knoten aus dem Level löschen - M tut dann nichts.

## Stände, wie der MissionTracker sie meldet, und wie das Fenster sie nennt.
const STATE_TEXTS := {"active": "läuft", "ready": "bereit zur Abgabe", "done": "erfüllt"}
## Stand einer erfüllten Mission.
const DONE := "done"
## Text, wenn das Level keine Missionen hat.
const TEXT_NO_TRACKER := "Hier gibt es keine Missionen."
## Text, wenn noch keine Mission angenommen ist.
const TEXT_NONE_ACCEPTED := "Noch keine Mission angenommen."

## Werte des Fensters.
@export var settings: MissionWindowSettings
## Reisedaten - für den Namen des Levels.
@export var travel: TravelSettings
## Kästchen für ein erfülltes Ziel.
@export var checked_icon: Texture2D
## Kästchen für ein offenes Ziel.
@export var unchecked_icon: Texture2D

var _open_menus := 0
var _level_id := ""
var _mission_entries: Array = []
var _has_missions := false

@onready var _place := $Root/Window/Interior/Rows/Top/Place as Label
@onready var _page := $Root/Window/Interior/Rows/Page as ScrollContainer
@onready var _missions := $Root/Window/Interior/Rows/Page/Missions as VBoxContainer


func _ready() -> void:
	super._ready()
	if settings == null:
		push_warning("MissionWindow: Keine Werte (MissionWindowSettings) - es gelten die Standardwerte.")
		settings = MissionWindowSettings.new()
	EventBus.menu_changed.connect(_on_menu_changed)
	EventBus.mission_list_changed.connect(_on_mission_list_changed)
	_level_id = _find_level_id()


func _unhandled_input(event: InputEvent) -> void:
	if is_open() or not _pressed(event, &"mission_window") or not _can_open():
		return
	get_viewport().set_input_as_handled()
	open()


func _input(event: InputEvent) -> void:
	if not is_open() or has_open_child() or not _accepts_input():
		return
	if _pressed(event, &"mission_window") or _pressed(event, &"pause") or _pressed(event, &"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()
		return
	if _pressed(event, &"inventory") or _pressed(event, &"ui_focus_next") or _pressed(event, &"ui_focus_prev"):
		# Tab öffnet sonst das Inventar - nicht, solange dieses Fenster offen ist.
		get_viewport().set_input_as_handled()
		return
	var vertical := _direction(event, [&"ui_up", &"move_up"], [&"ui_down", &"move_down"])
	if vertical != 0:
		get_viewport().set_input_as_handled()
		_page.scroll_vertical += vertical * settings.scroll_step


## Kann das Fenster jetzt aufgehen? Nicht über einem anderen Fenster der Figur,
## nicht bei angehaltenem Spiel und nicht während eines Szenenwechsels.
func can_open() -> bool:
	return _can_open()


func _before_open() -> void:
	if _level_id.is_empty():
		_level_id = _find_level_id()
	_place.text = _level_title()
	_rebuild_missions()


func _can_open() -> bool:
	if get_tree().paused:
		return false
	if _other_menus() > 0:
		return false
	var manager := get_node_or_null("/root/SceneManager")
	return manager == null or not manager.call("is_changing")


# Offene Fenster der eigenen Figur, ohne dieses: Gespräch, Inventar, Pause ...
func _other_menus() -> int:
	return _open_menus - (1 if is_open() else 0)


func _on_menu_changed(id: int, now_open: bool) -> void:
	if id != player_id:
		return
	_open_menus = maxi(_open_menus + (1 if now_open else -1), 0)


func _on_mission_list_changed(_level_id_of_list: String, entries: Array) -> void:
	_has_missions = true
	_mission_entries = entries.duplicate(true)
	if is_open():
		_rebuild_missions()


func _level_title() -> String:
	var scene := get_tree().current_scene
	if travel != null:
		if scene != null and travel.is_capsule_scene(scene.scene_file_path):
			return travel.capsule_title
		var info := travel.find(_level_id)
		if info != null and not info.title.is_empty():
			return info.title
	return _level_id


# Kennung des Levels, zu dem das Fenster gehört: level_id der Level-Szene, sonst
# ihr Dateiname. Kam das Fenster erst im Spiel dazu, gilt die laufende Szene.
func _find_level_id() -> String:
	var root: Node = self
	while root.owner != null:
		root = root.owner
	if root == self:
		root = get_tree().current_scene
	if root == null:
		return ""
	var id: Variant = root.get("level_id")
	if id is String and not (id as String).is_empty():
		return id
	return root.scene_file_path.get_file().get_basename()


func _rebuild_missions() -> void:
	for child in _missions.get_children():
		_missions.remove_child(child)
		child.queue_free()
	_page.scroll_vertical = 0
	if not _has_missions:
		_add_info(TEXT_NO_TRACKER)
		return
	var accepted: Array = []
	for index in _mission_entries.size():
		var entry: Variant = _mission_entries[index]
		if not entry is Dictionary:
			continue
		var state := String((entry as Dictionary).get("state", ""))
		# Eine geheime Mission erst, wenn sie erfüllt ist.
		if state.is_empty() or ((entry as Dictionary).get("hidden") == true and state != DONE):
			continue
		accepted.append([entry, index])
	if accepted.is_empty():
		_add_info(TEXT_NONE_ACCEPTED)
		return
	accepted.sort_custom(_comes_first)
	for pair: Array in accepted:
		_add_mission(pair[0])


# Pflicht vor Neben, Offenes vor Erfülltem, sonst die Reihenfolge der Missionen-Datei.
func _comes_first(a: Array, b: Array) -> bool:
	var entry_a: Dictionary = a[0]
	var entry_b: Dictionary = b[0]
	var required_a: bool = entry_a.get("required") == true
	var required_b: bool = entry_b.get("required") == true
	if required_a != required_b:
		return required_a
	var done_a: bool = String(entry_a.get("state", "")) == DONE
	var done_b: bool = String(entry_b.get("state", "")) == DONE
	if done_a != done_b:
		return done_b
	return int(a[1]) < int(b[1])


func _add_info(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"MenuInfo"
	_missions.add_child(label)


func _add_mission(entry: Dictionary) -> void:
	var required: bool = entry.get("required") == true
	var state := String(entry.get("state", ""))
	var block := VBoxContainer.new()
	block.add_theme_constant_override("separation", 1)
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if state == DONE:
		block.modulate = Color(1.0, 1.0, 1.0, settings.done_alpha)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := Label.new()
	title.text = String(entry.get("title", ""))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if required:
		title.theme_type_variation = &"MenuHeading"
	head.add_child(title)
	var kind := Label.new()
	var kind_name := "Pflicht" if required else ("Geheim" if entry.get("hidden") == true else "Neben")
	kind.text = "%s - %s" % [kind_name, STATE_TEXTS.get(state, state)]
	kind.theme_type_variation = &"MenuInfo"
	head.add_child(kind)
	block.add_child(head)
	var description := String(entry.get("description", ""))
	if not description.is_empty():
		var text := Label.new()
		text.text = description
		text.theme_type_variation = &"MenuInfo"
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		block.add_child(text)
	var objectives: Variant = entry.get("objectives")
	if objectives is Array:
		for objective: Variant in objectives:
			if objective is Dictionary:
				block.add_child(_objective_row(objective))
	_missions.add_child(block)


func _objective_row(objective: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 3)
	var box := TextureRect.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.texture = checked_icon if objective.get("done") == true else unchecked_icon
	box.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	row.add_child(box)
	var text := Label.new()
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.text = "%s %d/%d" % [String(objective.get("text", "")), int(objective.get("current", 0)), int(objective.get("count", 0))]
	row.add_child(text)
	return row
