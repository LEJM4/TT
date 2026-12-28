class_name MissMark
extends Node2D
## MissMark - zeigt im Wettwerfen kurz in Rot, was ein Fehlwurf gekostet hat: "-1" (27.12.2026).
##
## Kind des ThrowingContest und hört auf dessen Signal penalized. Die Zahl steht dort, wo der
## Wurf zu Ende war, höchstens aber am Rand von bounds - so liegt sie immer im Bild und nie
## unter der Punktetafel.
## Nur Anzeige, sie entscheidet nichts.
##
## Abschalten: Knoten löschen - der Punkt ist trotzdem weg.

## Schrift der Zahl. Leer: die Standardschrift von Godot.
@export var font: Font
## Farbe der Zahl.
@export var color := Color(1.0, 0.27, 0.22)
## Farbe des Rands um die Zahl.
@export var outline_color := Color(0.08, 0.1, 0.1)
## In diesem Rechteck beginnt sie, vom Wettkampf aus in Pixeln.
@export var bounds := Rect2(-100.0, -66.0, 200.0, 46.0)
## So weit steigt sie auf, in Pixeln.
@export_range(0.0, 40.0, 1.0) var rise_distance := 10.0
## So lange steht sie da, in Sekunden.
@export_range(0.1, 5.0, 0.1) var duration := 0.9


func _ready() -> void:
	var contest := get_parent() as ThrowingContest
	if contest != null:
		contest.penalized.connect(_show)


func _show(points: int, at: Vector2) -> void:
	var label := Label.new()
	label.text = "-%d" % points
	# Nachts so hell wie am Tag.
	var plain := CanvasItemMaterial.new()
	plain.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	label.material = plain
	if font != null:
		label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", outline_color)
	label.add_theme_constant_override("outline_size", 2)
	add_child(label)
	label.reset_size()
	label.position = to_local(at).clamp(bounds.position, bounds.end) - label.size * 0.5
	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - rise_distance, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, duration * 0.3).set_delay(duration * 0.7)
	tween.chain().tween_callback(label.queue_free)
