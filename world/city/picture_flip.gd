extends Sprite2D
## PictureFlip - blättert ein Bild mit mehreren Feldern langsam durch (L4c): die Mäuse in den
## Fenstern der Straßenbahn.
##
## Die Felder liegen im Blatt nebeneinander (hframes). Rein fürs Auge.
##
## Abschalten: Knoten löschen.

## So lange steht ein Bild, in Sekunden: mindestens und höchstens.
@export var hold := Vector2(1.2, 3.2)

var _left := 1.0


func _process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	_left = randf_range(hold.x, hold.y)
	frame = (frame + 1) % maxi(hframes * vframes, 1)
