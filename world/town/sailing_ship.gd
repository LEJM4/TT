extends Node2D
## SailingShip - ein Schiff, das hin und her segelt (L2c), nur Kulisse.
##
## Es fährt von seinem Ort um way hinaus, wartet, wendet und kommt zurück. Beim Wenden wechselt es
## das Bild (Kinder "Right" und "Left"), und es wiegt sich leicht auf den Wellen.
## Jeder Rechner lässt seine Schiffe selbst segeln.
##
## Abschalten: Knoten löschen.

## So weit fährt es hinaus, in Pixeln.
@export var way := Vector2(-600.0, 0.0)
## So schnell, in Pixeln pro Sekunde.
@export_range(1.0, 200.0, 1.0) var speed := 22.0
## So lange wartet es an jedem Ende, in Sekunden.
@export_range(0.0, 60.0, 0.5) var pause := 4.0

var _start := Vector2.ZERO
var _share := 0.0
var _outward := true
var _wait := 0.0
var _clock := 0.0

@onready var _right := get_node_or_null("Right") as Node2D
@onready var _left := get_node_or_null("Left") as Node2D


func _ready() -> void:
	_start = position
	_turn()


func _process(delta: float) -> void:
	_clock += delta
	_wait -= delta
	if _wait <= 0.0:
		_share = clampf(_share + speed * delta / maxf(way.length(), 1.0) * (1.0 if _outward else -1.0), 0.0, 1.0)
		if _share >= 1.0 or _share <= 0.0:
			_outward = _share <= 0.0
			_wait = pause
			_turn()
	position = _start + way * _share + Vector2(0.0, roundf(sin(_clock * 1.6)) * 0.5)


func _turn() -> void:
	var goes_right := (way.x > 0.0) == _outward
	if _right != null:
		_right.visible = goes_right
	if _left != null:
		_left.visible = not goes_right
