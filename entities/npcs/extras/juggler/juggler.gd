class_name Juggler
extends Node2D
## Juggler - drei Bälle, die über einer Figur im Bogen fliegen (L3b): der Dorfnarr jongliert.
##
## Als Kind an eine Figur hängen; sein Ort liegt zwischen ihren Händen. Nur fürs Auge: Er
## entscheidet nichts und hält mit der Welt an. Spricht die Figur gerade (is_talking), hält
## er die Bälle fest.
##
## Abschalten: Knoten löschen - die Figur steht einfach da.

## Blatt mit den Bällen nebeneinander.
@export var texture: Texture2D
## So viele Bälle stehen darauf.
@export_range(1, 8, 1) var ball_count := 3
## Bildpunkte je Pixel der Welt.
@export_range(1, 20) var pixel_density := 2
## Abstand der Hände, in Pixeln.
@export_range(0.0, 60.0, 0.5) var width := 18.0
## So hoch fliegen die Bälle, in Pixeln.
@export_range(0.0, 80.0, 0.5) var height := 26.0
## So lange fliegt ein Ball von einer Hand zur anderen, in Sekunden.
@export_range(0.1, 5.0, 0.05) var flight_time := 0.75

var _clock := 0.0


func _process(delta: float) -> void:
	if texture == null or not is_visible_in_tree():
		return
	var holder := get_parent()
	if holder != null and holder.has_method("is_talking") and holder.call("is_talking") == true:
		return
	_clock += delta
	queue_redraw()


func _draw() -> void:
	if texture == null:
		return
	var cell := Vector2(texture.get_size()) / Vector2(ball_count, 1.0)
	var size := cell / float(maxi(pixel_density, 1))
	for index in ball_count:
		# Hin und zurück, jeder Ball ein Stück versetzt.
		var turn := fposmod(_clock / flight_time + 2.0 * index / ball_count, 2.0)
		var share := turn if turn < 1.0 else 2.0 - turn
		var arc := sin(fposmod(turn, 1.0) * PI) * (height if turn < 1.0 else height * 0.72)
		var point := Vector2(lerpf(-0.5, 0.5, share) * width, -arc)
		var region := Rect2(Vector2(cell.x * index, 0.0), cell)
		draw_texture_rect_region(texture, Rect2((point - size * 0.5).round(), size), region)
