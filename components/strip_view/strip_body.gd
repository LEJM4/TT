@tool
class_name StripBody
extends StaticBody2D
## StripBody - ein Zaun oder eine Mauer, so lang man will (L4a).
##
## Ort ist das linke Ende der Unterkante; length sagt, wie weit er nach rechts reicht. Danach
## richten sich sein Bild (Kind "Image", ein StripView), sein fester Fuß (CollisionShape2D) und,
## wenn es ihn gibt, der SeeThrough dahinter. Im Editor sieht man es sofort.
##
## Abschalten: Knoten löschen - der Weg ist frei.

## Länge, in Pixeln der Welt. Am schönsten sind Vielfache der Breite eines Stücks.
@export_range(8.0, 4000.0, 8.0) var length := 128.0:
	set(value):
		length = value
		if is_node_ready():
			_refresh()


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	var image := get_node_or_null("Image") as StripView
	if image != null:
		image.length = length
	_stretch(get_node_or_null("CollisionShape2D") as CollisionShape2D)
	_stretch(get_node_or_null("SeeThrough/CollisionShape2D") as CollisionShape2D)


# Jeder Zaun bekommt seine eigene Form: Die aus der Szene teilen sich alle.
func _stretch(shape: CollisionShape2D) -> void:
	if shape == null or not shape.shape is RectangleShape2D:
		return
	var own := RectangleShape2D.new()
	own.size = Vector2(length, (shape.shape as RectangleShape2D).size.y)
	shape.shape = own
	shape.position.x = length * 0.5
