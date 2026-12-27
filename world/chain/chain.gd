class_name Chain
extends Node2D
## Chain - eine Kette, die zwischen zwei Dingen hängt (L3c): vom Pfeiler zur Drachenmutter.
##
## Nur fürs Auge. Sie hängt von from (plus from_offset) nach to (plus to_offset) durch, um
## sag Pixel. Meldet from, dass es zerbrochen ist (Signal state_changed mit an), reisst sie:
## Sie fällt und verblasst. Schon beim Laden zerbrochen, ist sie gleich weg.
## Ort: egal - für das Davor und Dahinter zählt ihr Knoten, am besten knapp unter from.
##
## Abschalten: Knoten löschen.

## So kurz nach dem Betreten reisst sie ohne Bewegung, in Sekunden.
const QUIET_TIME := 0.5

## Bild eines Stücks Kette, nahtlos aneinander.
@export var texture: Texture2D
## Hier beginnt sie.
@export var from: Node2D
@export var from_offset := Vector2.ZERO
## Hier endet sie.
@export var to: Node2D
@export var to_offset := Vector2.ZERO
## So weit hängt sie in der Mitte durch, in Pixeln.
@export_range(0.0, 80.0, 1.0) var sag := 10.0
## So lang ist ein Stück im Spiel, in Pixeln.
@export_range(2.0, 32.0, 0.5) var piece_length := 8.0
## So weit fällt sie, wenn sie reisst, in Pixeln.
@export_range(0.0, 100.0, 1.0) var fall := 26.0
## So lange dauert das, in Sekunden.
@export_range(0.05, 5.0, 0.05) var fall_time := 0.5

var _age := 0.0
var _drop := 0.0
var _is_broken := false
# Wo ihre Enden zuletzt waren - nur wenn sich etwas bewegt, malt sie neu.
var _ends := PackedVector2Array()


func _ready() -> void:
	if from == null or to == null:
		push_warning("Chain %s: Anfang oder Ende fehlt - sie bleibt unsichtbar." % name)
		visible = false
		return
	if from.has_signal("state_changed"):
		from.connect("state_changed", _on_state_changed)
	if from.get("is_on") == true:
		visible = false


func _process(delta: float) -> void:
	_age += delta
	if not visible or not is_instance_valid(from) or not is_instance_valid(to):
		return
	var ends := PackedVector2Array([from.global_position, to.global_position])
	if _is_broken or ends != _ends:
		_ends = ends
		queue_redraw()


## Sie reisst.
func snap() -> void:
	if _is_broken:
		return
	_is_broken = true
	if _age < QUIET_TIME:
		visible = false
		return
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "_drop", fall, fall_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "modulate:a", 0.0, fall_time)
	tween.chain().tween_callback(hide)


func _on_state_changed(is_on: bool) -> void:
	if is_on:
		snap()


func _draw() -> void:
	if texture == null or not is_instance_valid(from) or not is_instance_valid(to):
		return
	var start := to_local(from.global_position + from_offset)
	var end := to_local(to.global_position + to_offset)
	# In kleinen Schritten den Bogen entlang; alle piece_length Pixel ein Stück.
	var steps := maxi(ceili(start.distance_to(end) / 2.0), 2)
	var last := start
	var left := 0.0
	for step in range(1, steps + 1):
		var share := float(step) / steps
		var point := start.lerp(end, share) + Vector2(0.0, 4.0 * sag * share * (1.0 - share) + _drop)
		left -= last.distance_to(point)
		if left <= 0.0:
			_draw_piece(last, point)
			left += piece_length
		last = point
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_piece(at: Vector2, toward: Vector2) -> void:
	var size := texture.get_size()
	var zoom := piece_length / maxf(size.x, 1.0)
	draw_set_transform(at, (toward - at).angle(), Vector2(zoom, zoom))
	draw_texture(texture, Vector2(0.0, -size.y * 0.5))
