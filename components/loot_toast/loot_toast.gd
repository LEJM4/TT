class_name LootToast
extends Node2D
## LootToast - zeigt über der Figur kurz, was in ihr Inventar kam (05.12.2026).
##
## Benutzung: die Szene loot_toast.tscn als Kind an eine Figur hängen, die ein
## Kind "Collector" hat. Je Gegenstand eine Zeile: Symbol, Name und Menge, etwa
## "Wasser 1x" - für alles, was der Collector meldet (collected): Aufgesammeltes
## vom Boden ebenso wie Beute, die direkt kommt, etwa aus einer Truhe.
## Kommt derselbe Gegenstand nach, solange seine Zeile steht, zählt sie hoch und
## steht wieder von vorn. Eine neue Zeile erscheint unten, ältere rücken nach oben;
## mehr als max_rows Zeilen gibt es nicht, die älteste weicht.
## Passt etwas nicht mehr ins Inventar (rejected), steht dort rot "Inventar voll"
## mit dem Symbol des Gegenstands - oder "Mehr trägst du nicht", wenn die Figur davon schon
## genug hat, etwa drei Heiltränke (Z2).
## Der Baustein schaut nur zu und entscheidet nichts. Er zeichnet in der Welt,
## mit dem Maßstab aus den Werten - so steht er fest über der Figur.
## Die Werte stehen in data/ui/loot_toast.tres.
##
## Abschalten: Knoten löschen - Beute kommt weiter ins Inventar, nur ohne Einblendung.

## Werte-Datei mit Text, Zeiten und Lage.
@export var settings: LootToastSettings
## Schrift der Zeilen - die Pixel-Schrift des Pakets mit 3 Pixeln mehr Wortabstand
## (loot_toast_font.tres), wie im Dialog. Leer: die Standardschrift von Godot.
@export var font: Font

# Je Zeile: item, count, full (Inventar voll), age (Sekunden), y (jetziger Ort).
var _rows: Array[Dictionary] = []


func _ready() -> void:
	if settings == null:
		push_warning("LootToast: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = LootToastSettings.new()
	if font == null:
		font = ThemeDB.fallback_font
	position = settings.offset
	scale = Vector2.ONE * settings.world_scale
	var holder := get_parent()
	if holder == null:
		return
	var collector := holder.get_node_or_null("Collector") as Collector
	if collector == null:
		return
	collector.collected.connect(_on_collected)
	collector.rejected.connect(_on_rejected)


func _process(delta: float) -> void:
	if _rows.is_empty():
		return
	for row in _rows:
		row["age"] = float(row["age"]) + delta
	var last := _rows.size() - 1
	while last >= 0:
		if float(_rows[last]["age"]) >= settings.duration:
			_rows.remove_at(last)
		last -= 1
	for index in _rows.size():
		var row := _rows[index]
		var target := -index * settings.row_height
		row["y"] = move_toward(float(row["y"]), target, settings.slide_speed * delta)
	queue_redraw()


func _draw() -> void:
	for row in _rows:
		_draw_row(row)


## Wie viele Zeilen stehen gerade? Für Prüfungen und die Debug-Anzeige.
func get_row_count() -> int:
	return _rows.size()


## Der Text einer Zeile, von unten gezählt; leer, wenn es sie nicht gibt.
func get_row_text(index: int) -> String:
	if index < 0 or index >= _rows.size():
		return ""
	return _text_of(_rows[index])


func _on_collected(item: ItemData, amount: int) -> void:
	_add(item, amount, false)


func _on_rejected(item: ItemData) -> void:
	_add(item, 0, true)


# Zählt eine stehende Zeile hoch oder legt unten eine neue an.
func _add(item: ItemData, amount: int, full: bool) -> void:
	if item == null:
		return
	for row in _rows:
		if bool(row["full"]) == full and (row["item"] as ItemData).is_same_item(item):
			row["count"] = int(row["count"]) + amount
			row["age"] = 0.0
			queue_redraw()
			return
	_rows.push_front({"item": item, "count": amount, "full": full, "age": 0.0, "y": settings.row_height * 0.5})
	while _rows.size() > settings.max_rows:
		_rows.pop_back()
	queue_redraw()


func _text_of(row: Dictionary) -> String:
	var item := row["item"] as ItemData
	if bool(row["full"]):
		return settings.limit_text if _has_enough_of(item) else settings.full_text
	var item_name := item.display_name
	if item_name.is_empty():
		item_name = String(item.id)
	return settings.line_format.format({"name": item_name, "count": int(row["count"])})


# Trägt die Figur davon schon so viele, wie sie darf?
func _has_enough_of(item: ItemData) -> bool:
	var bag := get_parent().get_node_or_null("Inventory") as Inventory
	return item.carry_limit > 0 and bag != null and bag.count(item) >= item.carry_limit


func _alpha_of(row: Dictionary) -> float:
	var age := float(row["age"])
	var alpha := 1.0
	if settings.fade_in_time > 0.0 and age < settings.fade_in_time:
		alpha = age / settings.fade_in_time
	var fade_start := settings.duration - settings.fade_time
	if settings.fade_time > 0.0 and age > fade_start:
		alpha = minf(alpha, 1.0 - (age - fade_start) / settings.fade_time)
	return clampf(alpha, 0.0, 1.0)


func _draw_row(row: Dictionary) -> void:
	var alpha := _alpha_of(row)
	if alpha <= 0.0:
		return
	var text := _text_of(row)
	var item := row["item"] as ItemData
	var icon: Texture2D = item.icon
	var icon_width := 0.0
	if icon != null:
		icon_width = settings.icon_size + settings.icon_gap
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, settings.font_size)
	var left := roundf(-(icon_width + text_size.x) * 0.5)
	var bottom := roundf(float(row["y"]))
	var middle := bottom - settings.icon_size * 0.5
	if icon != null:
		var spot := Rect2(Vector2(left, bottom - settings.icon_size), Vector2.ONE * settings.icon_size)
		draw_texture_rect(icon, spot, false, Color(1.0, 1.0, 1.0, alpha))
	var height := font.get_height(settings.font_size)
	var baseline := roundf(middle - height * 0.5 + font.get_ascent(settings.font_size))
	var at := Vector2(left + icon_width, baseline)
	var color := settings.full_color if bool(row["full"]) else settings.text_color
	color.a *= alpha
	if settings.outline_size > 0:
		var outline := settings.outline_color
		outline.a *= alpha
		draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, settings.font_size, settings.outline_size, outline)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, settings.font_size, color)
