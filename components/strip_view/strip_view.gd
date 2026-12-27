@tool
class_name StripView
extends Sprite2D
## StripView - ein Bild, das sich in einer Reihe wiederholt (L4a): Gleise, Schotter.
##
## Das Bild muss links und rechts nahtlos sein. length sagt, wie lang die Reihe ist, in Pixeln der
## Welt; sie wächst von ihrem Ort nach rechts. Im Editor sieht man es sofort.
## Rein fürs Auge - er entscheidet nichts.
##
## Abschalten: Knoten löschen.

## Länge der Reihe, in Pixeln der Welt.
@export_range(1.0, 4000.0, 1.0) var length := 128.0:
	set(value):
		length = value
		_refresh()


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	if texture == null:
		return
	centered = false
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	region_enabled = true
	region_rect = Rect2(0.0, 0.0, length / maxf(scale.x, 0.01), texture.get_height())
