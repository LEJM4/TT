extends MenuScreen
## StorageWindow - das Fenster der Lagerkiste (Z): links, was die Figur dabeihat, rechts, was
## in der Kiste liegt.
##
## Es geht auf, wenn die eigene Figur an einer Lagerkiste E drückt
## (EventBus.storage_window_requested mit ihrer player_id) - nur, wenn sonst kein Fenster
## dieser Figur offen ist. Esc oder "Fertig" schließen es.
## Bedienen: Doppelklick, E, Enter oder Leertaste legen den ganzen Stapel auf die andere
## Seite, die rechte Maustaste nur ein Stück. Mit Pfeilen oder WASD wandert die Auswahl über
## beide Seiten, Tab springt hinüber. "Alles ablegen" räumt das Inventar in die Kiste;
## Angelegtes bleibt an der Figur.
## Unten stehen Name, Art und Werte; bei Ausrüstung dazu, was gerade angelegt ist - so lässt
## sich vergleichen. Was an der Werkbank besser wurde, steht mit seiner Stufe da (Z2).
## Anlegen geht im Inventar auf Tab.
## Das Fenster entscheidet nichts: Es bittet die Kiste (EventBus.storage_move_requested).
## Im Online-Spiel hat jeder Spieler sein Fenster (player_id); was ein anderer bewegt, sieht
## er sofort.
##
## Abschalten: Knoten löschen - E an der Lagerkiste tut dann nichts.

## Kantenlänge einer Zelle in Pixeln.
const CELL_SIZE := 26
## Abstand von Zelle zu Zelle, in Pixeln.
const CELL_STEP := 28
## Die beiden Seiten.
enum Side { BAG, CHEST }

## Plätze je Zeile im Inventar der Figur.
@export_range(1, 20) var bag_columns := 5
## Plätze je Zeile in der Kiste.
@export_range(1, 20) var chest_columns := 9
## Hinweis, solange nichts gewählt ist oder nichts schiefging.
@export var hint_text := "Doppelklick oder E: umlegen - Rechtsklick: eins"
## Wenn im Inventar kein Platz mehr ist.
@export var bag_full_text := "Kein Platz im Inventar"
## Wenn die Figur davon nicht mehr tragen darf (Z2); %d ist, wie viele es höchstens sind.
@export var limit_text := "Mehr als %d davon trägst du nicht"
## Wenn in der Kiste kein Platz mehr ist.
@export var chest_full_text := "Die Kiste ist voll"
## Vor dem, was gerade angelegt ist; %s ist Name und Werte.
@export var worn_text := "Angelegt: %s"

var _storage_id: StringName = &""
var _open_menus := 0
var _contents: Array[Inventory] = [null, null]
# Inhalt der Plätze beider Seiten, gelesen bei jeder Änderung.
var _slots: Array[Array] = [[], []]
var _player: Node
var _equipment: Equipment
var _cells: Array[Array] = [[], []]
var _message := ""

@onready var _grids: Array[Control] = [
	$Root/Window/Interior/Rows/Sides/Bag/Grid as Control,
	$Root/Window/Interior/Rows/Sides/Chest/Grid as Control,
]
@onready var _counts: Array[Label] = [
	$Root/Window/Interior/Rows/Sides/Bag/Top/Count as Label,
	$Root/Window/Interior/Rows/Sides/Chest/Top/Count as Label,
]
@onready var _info_name := $Root/Window/Interior/Rows/InfoName as Label
@onready var _info_text := $Root/Window/Interior/Rows/InfoText as Label
@onready var _info_worn := $Root/Window/Interior/Rows/InfoWorn as Label
@onready var _hint := $Root/Window/Interior/Rows/Bottom/Hint as Label
@onready var _all := $Root/Window/Interior/Rows/Bottom/All as Button
@onready var _done := $Root/Window/Interior/Rows/Bottom/Done as Button


func _ready() -> void:
	super._ready()
	_all.pressed.connect(_on_all_pressed)
	_done.pressed.connect(back)
	EventBus.storage_window_requested.connect(_on_storage_window_requested)
	EventBus.menu_changed.connect(_on_menu_changed)


func _input(event: InputEvent) -> void:
	if not is_open() or has_open_child() or not _accepts_input():
		return
	var cell := _focused_cell()
	if cell == Vector2i(-1, -1):
		super._input(event)
		return
	if _pressed(event, &"interact") or _pressed(event, &"ui_accept"):
		get_viewport().set_input_as_handled()
		_move(cell.x, cell.y, _count_at(cell.x, cell.y))
		return
	var step := _step(event)
	if step == Vector2i.ZERO:
		super._input(event)
		return
	get_viewport().set_input_as_handled()
	_move_selection(cell.x, cell.y, step)


func close() -> void:
	for content in _contents:
		if is_instance_valid(content) and content.changed.is_connected(_refresh):
			content.changed.disconnect(_refresh)
	super.close()


func _before_open() -> void:
	_message = ""
	for side: int in Side.values():
		_build_cells(side)
		_contents[side].changed.connect(_refresh)
	_refresh()


# Gewählt ist der erste belegte Platz der Figur, sonst der erste in der Kiste.
func _focus_first() -> void:
	for side: int in Side.values():
		for index in _cells[side].size():
			if _item_at(side, index) != null:
				(_cells[side][index] as Control).grab_focus()
				return
	super._focus_first()


func _on_storage_window_requested(who: int, storage_id: StringName) -> void:
	if who != player_id or is_open() or _open_menus > 0:
		return
	var chest := _find_chest(storage_id)
	var player := _find_player()
	if chest == null or player == null:
		return
	_contents[Side.BAG] = player.get_node_or_null("Inventory") as Inventory
	_contents[Side.CHEST] = chest.get_content()
	_player = player
	_equipment = player.get_node_or_null("Equipment") as Equipment
	if _contents.has(null):
		return
	_storage_id = storage_id
	open()


func _on_menu_changed(id: int, now_open: bool) -> void:
	if id == player_id:
		_open_menus = maxi(_open_menus + (1 if now_open else -1), 0)


func _on_all_pressed() -> void:
	var bag := _contents[Side.BAG]
	_message = ""
	for item in bag.get_items():
		EventBus.storage_move_requested.emit(player_id, _storage_id, item, bag.count(item), true)
	if bag.get_used_slots() > 0:
		_message = chest_full_text
	_refresh()


# Bittet die Kiste, so viele von diesem Platz auf die andere Seite zu legen.
func _move(side: int, index: int, amount: int) -> void:
	var item := _item_at(side, index)
	if item == null or amount <= 0:
		return
	var before := _contents[side].count(item)
	_message = ""
	EventBus.storage_move_requested.emit(player_id, _storage_id, item, amount, side == Side.BAG)
	if _contents[side].count(item) == before:
		_message = chest_full_text if side == Side.BAG else _bag_refusal(item)
	_refresh()


# Warum etwas nicht mehr ins Inventar passt: kein Platz, oder die Figur trägt schon genug davon.
func _bag_refusal(item: ItemData) -> String:
	if item.carry_limit > 0 and _contents[Side.BAG].count(item) >= item.carry_limit and limit_text.contains("%d"):
		return limit_text % item.carry_limit
	return bag_full_text


func _build_cells(side: int) -> void:
	if not _cells[side].is_empty() and _cells[side].size() == _contents[side].get_slot_count():
		return
	for cell: Control in _cells[side]:
		_grids[side].remove_child(cell)
		cell.queue_free()
	_cells[side].clear()
	var columns := _columns(side)
	var count := _contents[side].get_slot_count()
	for index in count:
		var at := Vector2(index % columns, floori(index / float(columns))) * CELL_STEP
		_cells[side].append(_make_cell(side, index, at))
	var rows := ceili(count / float(columns))
	_grids[side].custom_minimum_size = Vector2(columns, rows) * CELL_STEP - Vector2(CELL_STEP - CELL_SIZE, CELL_STEP - CELL_SIZE)


# Eine Zelle wie im Inventar: Hintergrund, Symbol, Anzahl, Rahmen, wenn gewählt.
func _make_cell(side: int, index: int, at: Vector2) -> Panel:
	var cell := Panel.new()
	cell.name = "Cell%d" % index
	cell.theme_type_variation = &"InventoryCell"
	cell.position = at
	cell.size = Vector2(CELL_SIZE, CELL_SIZE)
	cell.focus_mode = Control.FOCUS_ALL
	cell.set_meta("cell", Vector2i(side, index))
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.size = cell.size
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(icon)
	var count := Label.new()
	count.name = "Count"
	count.theme_type_variation = &"CountLabel"
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.position = Vector2(0.0, CELL_SIZE - 13)
	count.size = Vector2(CELL_SIZE - 2, 12)
	count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(count)
	var focus := Panel.new()
	focus.name = "Focus"
	focus.theme_type_variation = &"InventoryFocus"
	focus.position = Vector2(-2.0, -2.0)
	focus.size = cell.size + Vector2(4.0, 4.0)
	focus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus.visible = false
	cell.add_child(focus)
	cell.gui_input.connect(_on_cell_input.bind(side, index))
	cell.focus_entered.connect(_on_cell_focused)
	cell.focus_exited.connect(_show_info)
	_grids[side].add_child(cell)
	return cell


func _on_cell_input(event: InputEvent, side: int, index: int) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed:
		return
	if click.button_index == MOUSE_BUTTON_LEFT and click.double_click:
		_move(side, index, _count_at(side, index))
	elif click.button_index == MOUSE_BUTTON_RIGHT:
		_move(side, index, 1)


func _on_cell_focused() -> void:
	_message = ""
	_show_info()


func _refresh() -> void:
	if not is_open():
		return
	for side: int in Side.values():
		_slots[side] = _contents[side].get_slots()
		for index in _cells[side].size():
			var cell := _cells[side][index] as Control
			var item := _item_at(side, index)
			var count := _count_at(side, index)
			(cell.get_node("Icon") as TextureRect).texture = item.icon if item != null else null
			(cell.get_node("Count") as Label).text = str(count) if count > 1 else ""
		_counts[side].text = "%d/%d" % [_contents[side].get_used_slots(), _contents[side].get_slot_count()]
	_show_info()


func _show_info() -> void:
	var chosen := _focused_cell()
	for side: int in Side.values():
		for index in _cells[side].size():
			((_cells[side][index] as Control).get_node("Focus") as CanvasItem).visible = chosen == Vector2i(side, index)
	var item := Upgrades.shown(_player, _item_at(chosen.x, chosen.y))
	_info_name.text = item.display_name if item != null else ""
	_info_text.text = ItemText.describe(item)
	_info_worn.text = _worn_like(item)
	_hint.text = _message if not _message.is_empty() else hint_text


# Bei Ausrüstung: was auf diesem Platz gerade angelegt ist, zum Vergleichen.
func _worn_like(item: ItemData) -> String:
	var gear := item as EquipmentData
	if gear == null or _equipment == null:
		return ""
	var worn := Upgrades.shown(_player, _equipment.get_item(gear.slot)) as EquipmentData
	if worn == null:
		return worn_text % "nichts"
	var values := worn.describe()
	return worn_text % (worn.display_name if values.is_empty() else "%s - %s" % [worn.display_name, values])


# Wohin die Auswahl mit den Pfeilen, WASD oder Tab wandert.
func _step(event: InputEvent) -> Vector2i:
	if _pressed(event, &"inventory") or _pressed(event, &"ui_focus_next") or _pressed(event, &"ui_focus_prev"):
		return Vector2i(100, 0)
	return Vector2i(
		_direction(event, [&"ui_left", &"move_left"], [&"ui_right", &"move_right"]),
		_direction(event, [&"ui_up", &"move_up"], [&"ui_down", &"move_down"])
	)


func _move_selection(side: int, index: int, step: Vector2i) -> void:
	var columns := _columns(side)
	var column := index % columns
	var row := floori(index / float(columns))
	var other := Side.CHEST if side == Side.BAG else Side.BAG
	if absi(step.x) > 1:
		_focus_cell(other, 0 if other == Side.CHEST else _columns(other) - 1, row)
	elif step.x < 0 and column == 0:
		if side == Side.CHEST:
			_focus_cell(other, _columns(other) - 1, row)
	elif step.x > 0 and (column == columns - 1 or index == _cells[side].size() - 1):
		if side == Side.BAG:
			_focus_cell(other, 0, row)
	elif step.y > 0 and index + columns >= _cells[side].size():
		(_all if side == Side.BAG else _done).grab_focus()
	else:
		_focus_cell(side, column + step.x, row + step.y)


func _focus_cell(side: int, column: int, row: int) -> void:
	var columns := _columns(side)
	var last := floori((_cells[side].size() - 1) / float(columns))
	var index := clampi(row, 0, last) * columns + clampi(column, 0, columns - 1)
	if index < _cells[side].size():
		(_cells[side][index] as Control).grab_focus()


# Die gewählte Zelle als (Seite, Platz); (-1, -1), wenn keine gewählt ist.
func _focused_cell() -> Vector2i:
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null or not focused.has_meta("cell") or not _root.is_ancestor_of(focused):
		return Vector2i(-1, -1)
	return focused.get_meta("cell")


func _columns(side: int) -> int:
	return bag_columns if side == Side.BAG else chest_columns


func _item_at(side: int, index: int) -> ItemData:
	if side < 0 or index < 0 or index >= _slots[side].size():
		return null
	return (_slots[side][index] as Dictionary)["item"] as ItemData


func _count_at(side: int, index: int) -> int:
	if _item_at(side, index) == null:
		return 0
	return int((_slots[side][index] as Dictionary)["count"])


func _find_chest(storage_id: StringName) -> StorageChest:
	for node in get_tree().get_nodes_in_group(StorageChest.GROUP):
		var chest := node as StorageChest
		if chest != null and chest.storage_id == storage_id:
			return chest
	return null


func _find_player() -> Node:
	for node in get_tree().get_nodes_in_group("players"):
		if node.get("player_id") == player_id:
			return node
	return null
