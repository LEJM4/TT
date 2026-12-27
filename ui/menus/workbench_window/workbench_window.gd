extends MenuScreen
## WorkbenchWindow - das Fenster der Werkbank (Z2): links die eigenen Sachen, rechts die
## gewählte - wie sie jetzt ist, wie sie danach wäre und was das kostet.
##
## Es geht auf, wenn eine Werkbank es für die eigene Figur bestellt
## (EventBus.workbench_window_requested) - nur, wenn sonst kein Fenster dieser Figur offen
## ist. Esc oder "Fertig" schließen es.
## Bedienen: Klick oder Pfeile wählen, E, Enter, Doppelklick oder der Knopf verbessern um
## eine Stufe. Was besser wird, steht rechts grün. Zu sehen ist alles, was sich verbessern
## lässt: Angelegtes, Inventar und die Lagerkiste daneben; von dort zählt auch das Material
## mit (Purse).
## Das Fenster entscheidet nichts: Es bittet die Werkbank (EventBus.upgrade_requested) und
## sieht am Baustein Upgrades der Figur, ob es geklappt hat.
## Im Online-Spiel hat jeder Spieler sein Fenster (player_id).
##
## Abschalten: Knoten löschen - E an der Werkbank tut dann nichts.

## So lange nach dem Öffnen zählt noch kein Tastendruck, in Sekunden.
@export var quiet_time := 0.25
@export_group("Texte")
## Hinweis unten links, solange nichts anderes dort steht.
@export var hint_text := "E oder Doppelklick: verbessern"
## Wenn die Figur nichts hat, was sich verbessern lässt.
@export var empty_text := "Du hast nichts, was sich verbessern lässt."
## Wenn die gewählte Sache schon auf der letzten Stufe ist.
@export var finished_text := "Besser geht es nicht."
## Wenn Münzen oder Material fehlen.
@export var lacking_text := "Dafür fehlt dir noch etwas."
## Nach dem Verbessern; eins nach dem anderen. %s ist der neue Name.
@export var done_texts: PackedStringArray = ["Klonk! %s ist fertig."]
## Unter den Kosten: So viele hat man davon.
@export var stock_text := "da: %d"
@export_group("Bild")
## Stern einer Stufe, die noch aussteht.
@export var star_open: Texture2D
## Stern einer Stufe, die geschafft ist.
@export var star_done: Texture2D
## Ein Wert, der besser wird.
@export var better_color := Color(0.62, 0.95, 0.45)
## Ein Wert, der bleibt, wie er ist.
@export var same_color := Color(1, 1, 1)

var _bench: Workbench
var _owner_figure: Node
var _upgrades: Upgrades
var _things: Array[ItemData] = []
var _open_menus := 0
var _quiet_left := 0.0
var _message := ""
var _praise := 0

@onready var _grid := $Root/Window/Interior/Rows/Sides/Things as ItemGrid
@onready var _name := $Root/Window/Interior/Rows/Sides/Details/Head/Name as Label
@onready var _stars := $Root/Window/Interior/Rows/Sides/Details/Head/Stars as HBoxContainer
@onready var _now := $Root/Window/Interior/Rows/Sides/Details/Cards/Now/Rows/Values as GridContainer
@onready var _then_card := $Root/Window/Interior/Rows/Sides/Details/Cards/Then as Control
@onready var _then := $Root/Window/Interior/Rows/Sides/Details/Cards/Then/Rows/Values as GridContainer
@onready var _flash := $Root/Window/Interior/Rows/Sides/Details/Cards/Now/Flash as CanvasItem
@onready var _arrow := $Root/Window/Interior/Rows/Sides/Details/Cards/Arrow as CanvasItem
@onready var _cost := $Root/Window/Interior/Rows/Sides/Details/Price/Cost as ItemGrid
@onready var _improve := $Root/Window/Interior/Rows/Sides/Details/Price/Improve as Button
@onready var _hint := $Root/Window/Interior/Rows/Bottom/Hint as Label
@onready var _done := $Root/Window/Interior/Rows/Bottom/Done as Button


func _ready() -> void:
	super._ready()
	_flash.modulate.a = 0.0
	_improve.pressed.connect(_improve_chosen)
	_done.pressed.connect(back)
	_grid.activated.connect(_improve_chosen.unbind(1))
	_grid.chosen_changed.connect(_on_chosen)
	EventBus.workbench_window_requested.connect(_on_workbench_window_requested)
	EventBus.menu_changed.connect(_on_menu_changed)


func _process(delta: float) -> void:
	_quiet_left = maxf(_quiet_left - delta, 0.0)


func _input(event: InputEvent) -> void:
	if not is_open() or has_open_child() or not _accepts_input():
		return
	if _pressed(event, &"interact"):
		# E gilt immer, gleich, worüber die Maus gerade steht.
		get_viewport().set_input_as_handled()
		_improve_chosen()
		return
	if not _grid.has_focus():
		# Vom Knopf mit Pfeil links oder hoch zurück zu den Sachen.
		var up_or_left := _direction(event, [&"ui_left", &"move_left", &"ui_up", &"move_up"], [])
		if up_or_left != 0 and not _things.is_empty():
			get_viewport().set_input_as_handled()
			_grid.grab_focus()
			return
		super._input(event)
		return
	if _pressed(event, &"ui_accept"):
		get_viewport().set_input_as_handled()
		_improve_chosen()
		return
	var step := Vector2i(
		_direction(event, [&"ui_left", &"move_left"], [&"ui_right", &"move_right"]),
		_direction(event, [&"ui_up", &"move_up"], [&"ui_down", &"move_down"])
	)
	if step == Vector2i.ZERO:
		super._input(event)
		return
	get_viewport().set_input_as_handled()
	if _grid.step(step):
		return
	if step.x > 0 and not _improve.disabled:
		_improve.grab_focus()
	elif step.y > 0:
		_done.grab_focus()


func close() -> void:
	if is_instance_valid(_upgrades) and _upgrades.changed.is_connected(_on_upgraded):
		_upgrades.changed.disconnect(_on_upgraded)
	super.close()


func _before_open() -> void:
	_quiet_left = quiet_time
	_message = ""
	_grid.chosen = 0
	_upgrades.changed.connect(_on_upgraded)
	_refresh()


func _focus_first() -> void:
	if _things.is_empty():
		_done.grab_focus()
	else:
		_grid.grab_focus()


func _on_workbench_window_requested(who: int, bench_id: StringName) -> void:
	if who != player_id or is_open() or _open_menus > 0:
		return
	_bench = _find_bench(bench_id)
	_owner_figure = _find_player()
	_upgrades = Upgrades.of(_owner_figure)
	if _bench == null or _upgrades == null:
		return
	open()


func _on_menu_changed(id: int, now_open: bool) -> void:
	if id == player_id:
		_open_menus = maxi(_open_menus + (1 if now_open else -1), 0)


# Bittet die Werkbank; ob es geklappt hat, meldet der Baustein Upgrades.
func _improve_chosen() -> void:
	var item := _chosen_thing()
	if item == null or _quiet_left > 0.0:
		return
	var before := _upgrades.get_level(item)
	EventBus.upgrade_requested.emit(player_id, _bench.bench_id, item)
	if _upgrades.get_level(item) == before:
		_message = finished_text if _upgrades.get_next_step(item) == null else lacking_text
		_refresh()


func _on_upgraded(item: ItemData, _level: int) -> void:
	if not is_open() or item == null:
		return
	_message = done_texts[_praise % done_texts.size()] if not done_texts.is_empty() else ""
	if _message.contains("%s"):
		_message = _message % _upgrades.improve(item).display_name
	_praise += 1
	_refresh()
	# Links blitzt es kurz auf: Aus "danach" ist "jetzt" geworden.
	_flash.modulate.a = 0.9
	var tween := _flash.create_tween()
	tween.tween_property(_flash, "modulate:a", 0.0, 0.35)


func _on_chosen(_index: int) -> void:
	_message = ""
	_show_details()


func _refresh() -> void:
	if not is_open():
		return
	_things = _bench.find_things(_owner_figure)
	var entries: Array[Dictionary] = []
	for item in _things:
		var level := _upgrades.get_level(item)
		entries.append({"item": item, "badge": "+%d" % level if level > 0 else ""})
	_grid.show_entries(entries)
	_show_details()


func _show_details() -> void:
	var item := _chosen_thing()
	var step := _upgrades.get_next_step(item) if item != null else null
	_name.text = _upgrades.improve(item).display_name if item != null else ""
	_show_stars(_upgrades.get_level(item), _upgrades.get_level_count(item))
	var now := ItemText.values(_upgrades.improve(item)) if item != null else ([] as Array[PackedStringArray])
	var then := ItemText.values(_upgrades.preview(item)) if step != null else ([] as Array[PackedStringArray])
	_show_values(_now, now, now)
	_show_values(_then, then, now)
	_then_card.visible = step != null
	_arrow.visible = step != null
	var costs: Array[Dictionary] = []
	if step != null:
		for part in step.cost:
			var here := Purse.count(_owner_figure, part.item)
			costs.append({
				"item": part.item,
				"count": str(part.amount),
				"caption": stock_text % here if stock_text.contains("%d") else stock_text,
				"lacking": here < part.amount,
			})
	_cost.show_entries(costs)
	_improve.disabled = step == null or not Purse.can_pay(_owner_figure, step.cost)
	_improve.visible = step != null
	if _improve.disabled and _improve.has_focus():
		_grid.grab_focus()
	if not _message.is_empty():
		_hint.text = _message
	elif _things.is_empty():
		_hint.text = empty_text
	elif step == null:
		_hint.text = finished_text
	else:
		_hint.text = hint_text


# Je Stufe ein Stern: golden, wenn sie geschafft ist.
func _show_stars(level: int, count: int) -> void:
	for index in _stars.get_child_count():
		var star := _stars.get_child(index) as TextureRect
		star.visible = index < count
		star.texture = star_done if index < level else star_open


# Zwei Spalten, Name und Zahl. Was anders ist als vorher, steht in Grün.
func _show_values(grid: GridContainer, values: Array[PackedStringArray], before: Array[PackedStringArray]) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	for value in values:
		var is_better := not before.has(value)
		for column in 2:
			var label := Label.new()
			label.text = value[column]
			if column == 0:
				label.theme_type_variation = &"MenuInfo"
				label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			else:
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				label.add_theme_color_override("font_color", better_color if is_better else same_color)
			grid.add_child(label)


func _chosen_thing() -> ItemData:
	if _grid.chosen < 0 or _grid.chosen >= _things.size():
		return null
	return _things[_grid.chosen]


func _find_bench(bench_id: StringName) -> Workbench:
	for node in get_tree().get_nodes_in_group(Workbench.GROUP):
		var bench := node as Workbench
		if bench != null and bench.bench_id == bench_id:
			return bench
	return null


func _find_player() -> Node:
	for node in get_tree().get_nodes_in_group("players"):
		if node.get("player_id") == player_id:
			return node
	return null
