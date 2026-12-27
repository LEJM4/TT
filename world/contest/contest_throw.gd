class_name ContestThrow
extends Sprite2D
## ContestThrow - der Wurf des Gegners im Wettwerfen (L2b): fliegt auf eine Scheibe zu.
##
## Nur ein Bild: Er trifft nichts von selbst. Ist er da, meldet er arrived, und der Leiter des
## Wettkampfs (ThrowingContest) entscheidet, ob es ein Treffer war. Erzeugt mit launch().

## Er ist angekommen.
signal arrived

## Zeichenebene: über Krügen und Scheiben.
const FLIGHT_Z_INDEX := 20
## So schnell dreht er sich, in Grad je Sekunde.
const SPIN := 720.0

var _from := Vector2.ZERO
var _target: Node2D
var _aside := Vector2.ZERO
var _time := 0.2
var _clock := 0.0


## Wirft ihn von from auf target zu, um aside daneben; in seconds Sekunden ist er da.
func launch(from: Vector2, target: Node2D, aside: Vector2, seconds: float) -> void:
	_from = from
	_target = target
	_aside = aside
	_time = maxf(seconds, 0.05)
	global_position = from
	z_index = FLIGHT_Z_INDEX


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_target):
		queue_free()
		return
	_clock += delta
	rotation_degrees += SPIN * delta
	global_position = _from.lerp(_target.global_position + _aside, minf(_clock / _time, 1.0))
	if _clock >= _time:
		set_physics_process(false)
		arrived.emit()
		queue_free()
