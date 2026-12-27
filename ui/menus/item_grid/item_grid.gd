class_name ItemGrid
extends Control
## ItemGrid - Zellen mit Gegenständen für ein Fenster (Z2): Symbol, Anzahl, Zeile darunter
## und die Auswahl. Laden und Werkbank benutzen es.
##
## Das Fenster füllt es mit show_entries(). Ein Eintrag ist ein Dictionary:
##   item          der Gegenstand (ItemData)
##   count         Text unten rechts in der Zelle, etwa "10"; fehlt er, steht dort nichts
##   badge         Text oben rechts in der Zelle, etwa "+1"
##   caption       Text unter der Zelle, etwa der Preis
##   caption_icon  kleines Bild davor, etwa die Münze
##   lacking       wahr: Der Text unter der Zelle ist rot - es reicht nicht
##   faded         wahr: Das Symbol ist blass
## Gewählt wird mit einem Klick oder, über step(), mit den Pfeilen; Doppelklick meldet
## activated. Anders als im Lagerfenster wählt die Maus nicht schon beim Darüberfahren - auf
## dem Weg zum Knopf soll die Auswahl stehen bleiben.
## Es zeigt nur und entscheidet nichts.
##
## Abschalten: gehört zu seinem Fenster; ohne das Fenster gibt es auch das Raster nicht.

## Eine andere Zelle ist gewählt.
signal chosen_changed(index: int)
## Doppelklick auf eine Zelle.
signal activated(index: int)

## Kantenlänge einer Zelle in Pixeln.
const CELL_SIZE := 26
## Bis zu dieser Größe in Pixeln zeigt eine Zelle statt des Symbols das feine Bild, das doppelt
## so groß ist - sonst wären Münze und Trank kaum zu erkennen.
const SMALL_ICON := 11

## Zellen je Zeile.
@export_range(1, 20) var columns := 5
## Abstand von Zelle zu Zelle, in Pixeln.
@export var cell_step := Vector2i(28, 28)
## Mindestens so viele Zellen sind zu sehen, auch leere.
@export_range(0, 99) var least_cells := 0
## Lässt sich etwas wählen? Aus: Es ist nur eine Anzeige, etwa für die Kosten.
@export var selectable := true
## Farbe der Zeile darunter.
@export var caption_color := Color(0.97, 0.93, 0.85)
## Dieselbe Zeile, wenn es nicht reicht.
@export var lacking_color := Color(1.0, 0.5, 0.42)
## Farbe des Texts oben rechts in der Zelle.
@export var badge_color := Color(1.0, 0.84, 0.35)

## Nummer der gewählten Zelle; -1: keine.
var chosen := -1

var _entries: Array[Dictionary] = []
var _cells: Array[Panel] = []


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL if selectable else Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP if selectable else Control.MOUSE_FILTER_IGNORE
	focus_entered.connect(_show_focus)
	focus_exited.connect(_show_focus)


## Zeigt diese Einträge. Die Auswahl bleibt auf ihrem Platz, soweit es ihn noch gibt.
func show_entries(entries: Array[Dictionary]) -> void:
	_entries = entries
	var count := maxi(entries.size(), least_cells)
	while _cells.size() > count:
		var last: Panel = _cells.pop_back()
		remove_child(last)
		last.queue_free()
	while _cells.size() < count:
		_cells.append(_make_cell(_cells.size()))
	for index in _cells.size():
		_fill(_cells[index], entries[index] if index < entries.size() else {})
	var shown_columns := mini(columns, count)
	var rows := ceili(count / float(columns))
	custom_minimum_size = Vector2(maxi(shown_columns - 1, 0), maxi(rows - 1, 0)) * Vector2(cell_step) + Vector2(CELL_SIZE, maxi(CELL_SIZE, cell_step.y - 2))
	if entries.is_empty():
		chosen = -1
	elif selectable:
		chosen = clampi(chosen, 0, entries.size() - 1)
	_show_focus()


## Wählt eine Zelle mit Inhalt.
func choose(index: int) -> void:
	if not selectable or index < 0 or index >= _entries.size() or index == chosen:
		return
	chosen = index
	_show_focus()
	chosen_changed.emit(index)


## Die Auswahl wandert um eine Zelle in diese Richtung. Liefert false am Rand - dann geht
## das Fenster woanders weiter.
func step(direction: Vector2i) -> bool:
	if chosen < 0:
		return false
	var column := chosen % columns + direction.x
	var target := chosen + direction.x + direction.y * columns
	if column < 0 or column >= columns or target < 0 or target >= _entries.size():
		return false
	choose(target)
	return true


## Fläche einer Zelle, vom Raster aus gesehen - etwa für einen Effekt darauf.
func get_cell_rect(index: int) -> Rect2:
	if index < 0 or index >= _cells.size():
		return Rect2()
	return Rect2(_cells[index].position, _cells[index].size)


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	var index := _cell_at(click.position)
	if index < 0 or index >= _entries.size():
		return
	accept_event()
	grab_focus()
	choose(index)
	if click.double_click:
		activated.emit(index)


func _cell_at(point: Vector2) -> int:
	for index in _cells.size():
		# Die Zeile darunter gehört dazu: Ein Klick auf den Preis wählt auch.
		if Rect2(_cells[index].position, Vector2(CELL_SIZE, cell_step.y)).has_point(point):
			return index
	return -1


# Eine Zelle wie im Inventar: Hintergrund, Symbol, Anzahl, Rahmen, wenn gewählt.
func _make_cell(index: int) -> Panel:
	var cell := Panel.new()
	cell.name = "Cell%d" % index
	cell.theme_type_variation = &"InventoryCell"
	cell.position = Vector2(index % columns * cell_step.x, floori(index / float(columns)) * cell_step.y)
	cell.size = Vector2(CELL_SIZE, CELL_SIZE)
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.size = cell.size
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(icon)
	cell.add_child(_make_label("Count", Vector2(0.0, CELL_SIZE - 13), Vector2(CELL_SIZE - 2, 12)))
	var badge := _make_label("Badge", Vector2(0.0, 0.0), Vector2(CELL_SIZE - 2, 12))
	badge.add_theme_color_override("font_color", badge_color)
	cell.add_child(badge)
	var focus := Panel.new()
	focus.name = "Focus"
	focus.theme_type_variation = &"InventoryFocus"
	focus.position = Vector2(-2.0, -2.0)
	focus.size = cell.size + Vector2(4.0, 4.0)
	focus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus.visible = false
	cell.add_child(focus)
	var below := HBoxContainer.new()
	below.name = "Below"
	below.alignment = BoxContainer.ALIGNMENT_CENTER
	below.add_theme_constant_override("separation", 2)
	below.position = Vector2(CELL_SIZE * 0.5 - cell_step.x * 0.5, CELL_SIZE + 1.0)
	below.size = Vector2(cell_step.x, 12.0)
	below.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var small := TextureRect.new()
	small.name = "Icon"
	small.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	small.mouse_filter = Control.MOUSE_FILTER_IGNORE
	below.add_child(small)
	var caption := Label.new()
	caption.name = "Caption"
	caption.theme_type_variation = &"CountLabel"
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	below.add_child(caption)
	cell.add_child(below)
	add_child(cell)
	return cell


func _make_label(label_name: String, at: Vector2, area: Vector2) -> Label:
	var label := Label.new()
	label.name = label_name
	label.theme_type_variation = &"CountLabel"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.position = at
	label.size = area
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _fill(cell: Panel, entry: Dictionary) -> void:
	var item := entry.get("item") as ItemData
	var icon := cell.get_node("Icon") as TextureRect
	icon.texture = _picture_of(item)
	icon.modulate.a = 0.4 if entry.get("faded", false) else 1.0
	(cell.get_node("Count") as Label).text = str(entry.get("count", ""))
	(cell.get_node("Badge") as Label).text = str(entry.get("badge", ""))
	var small := cell.get_node("Below/Icon") as TextureRect
	small.texture = entry.get("caption_icon") as Texture2D
	small.visible = small.texture != null
	var caption := cell.get_node("Below/Caption") as Label
	caption.text = str(entry.get("caption", ""))
	caption.add_theme_color_override("font_color", lacking_color if entry.get("lacking", false) else caption_color)


func _picture_of(item: ItemData) -> Texture2D:
	if item == null:
		return null
	if item.icon != null and item.world_image != null and maxi(item.icon.get_width(), item.icon.get_height()) <= SMALL_ICON:
		return item.world_image
	return item.icon


# Der Rahmen steht um die gewählte Zelle; ist gerade ein Knopf an der Reihe, blasser.
func _show_focus() -> void:
	for index in _cells.size():
		var focus := _cells[index].get_node("Focus") as CanvasItem
		focus.visible = selectable and index == chosen
		focus.modulate.a = 1.0 if has_focus() else 0.55
