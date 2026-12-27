extends Node2D
## TickText - „TICK“ und „TACK“ stehen kurz über dem Taktgeber (L4c), im Takt seiner Schläge.
##
## Mehr sagt er im Kampf nicht: Mehr kann er nicht sagen.
##
## Abschalten: Knoten löschen - er schlägt stumm.

## Schrift der Laute.
@export var font: Font
@export var tick_word := "TICK"
@export var tack_word := "TACK"
## Was er sagt, wenn seine Tür aufspringt.
@export var open_word := "TOCK?"
@export var tick_color := Color(1.0, 0.86, 0.42)
@export var tack_color := Color(1.0, 0.45, 0.32)
@export var open_color := Color(0.6, 0.92, 1.0)
## So weit steigen sie auf, in Pixeln.
@export var rise_distance := 12.0
## So lange stehen sie da, in Sekunden.
@export var duration := 0.7


func _ready() -> void:
	var timekeeper := get_parent() as Timekeeper
	if timekeeper == null:
		return
	timekeeper.ticked.connect(func(_fields: PackedInt32Array) -> void: _say(tick_word, tick_color, -9.0))
	timekeeper.tacked.connect(func() -> void: _say(tack_word, tack_color, 9.0))
	timekeeper.opened.connect(func() -> void: _say(open_word, open_color, 0.0))


func _say(word: String, color: Color, aside: float) -> void:
	if word.is_empty() or get_tree().current_scene == null:
		return
	var label := Label.new()
	label.text = word
	label.z_index = 100
	var plain := CanvasItemMaterial.new()
	plain.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	label.material = plain
	if font != null:
		label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.08, 0.1, 0.1))
	label.add_theme_constant_override("outline_size", 2)
	get_tree().current_scene.add_child(label)
	label.reset_size()
	label.global_position = global_position + Vector2(-label.size.x * 0.5 + aside, 0.0)
	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - rise_distance, duration)
	tween.tween_property(label, "modulate:a", 0.0, duration * 0.4).set_delay(duration * 0.6)
	tween.chain().tween_callback(label.queue_free)
