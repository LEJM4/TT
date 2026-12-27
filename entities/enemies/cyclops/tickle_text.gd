extends Node2D
## TickleText - der Zyklop kichert (L2c): Bei jedem Treffer, der wirkt, steht kurz ein Lachen über ihm.
##
## Statt einer Schadenszahl - denn weh tut es ihm nicht. Zählt ein Treffer doppelt, lacht er lauter.
##
## Abschalten: Knoten löschen - er lacht nur noch leise.

## Schrift der Laute.
@export var font: Font
## Was er lacht, der Reihe nach.
@export var words: PackedStringArray = ["Hi!", "Hihi!", "Haha!", "Hoho!", "Das kitzelt!"]
## Was er lacht, wenn es doppelt zählt.
@export var strong_words: PackedStringArray = ["HAHAHA!", "HUHU! Wer ist da?"]
## Farbe der Schrift.
@export var color := Color(1.0, 0.95, 0.78)
## Farbe, wenn es doppelt zählt.
@export var strong_color := Color(1.0, 0.72, 0.3)
## So weit steigt sie auf, in Pixeln.
@export var rise_distance := 16.0
## So lange steht sie da, in Sekunden.
@export var duration := 0.8

var _next := 0
var _next_strong := 0


func _ready() -> void:
	var cyclops := get_parent() as Cyclops
	if cyclops != null:
		cyclops.tickled.connect(_on_tickled.bind(cyclops))


func _on_tickled(_amount: float, cyclops: Cyclops) -> void:
	var strong := cyclops.health != null and cyclops.health.damage_factor > 1.0
	var list := strong_words if strong else words
	if list.is_empty() or get_tree().current_scene == null:
		return
	var index := _next_strong if strong else _next
	if strong:
		_next_strong += 1
	else:
		_next += 1
	var label := Label.new()
	label.text = list[index % list.size()]
	label.z_index = 100
	label.material = _unshaded()
	if font != null:
		label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_color_override("font_color", strong_color if strong else color)
	label.add_theme_color_override("font_outline_color", Color(0.08, 0.1, 0.1))
	label.add_theme_constant_override("outline_size", 2)
	get_tree().current_scene.add_child(label)
	label.reset_size()
	label.global_position = global_position + Vector2(-label.size.x * 0.5 + (index % 3 - 1) * 9.0, 0.0)
	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - rise_distance, duration)
	tween.tween_property(label, "modulate:a", 0.0, duration * 0.4).set_delay(duration * 0.6)
	tween.chain().tween_callback(label.queue_free)


func _unshaded() -> CanvasItemMaterial:
	var plain := CanvasItemMaterial.new()
	plain.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return plain
