extends CyclopsState
## Hurl - er wirft (L2c): Er stemmt einen Brocken hoch und schleudert ihn dorthin, wo es laut war.
##
## Das Ziel steht fest, sobald er ihn hochhebt; der rote Kreis erscheint mit dem Wurf. Wirft er in
## dieser Runde mehrmals, hebt er gleich den nächsten. Danach reißt er das Auge auf (Look).

enum Phase { LIFT, THROW }

## So lange dauert der Schwung, in Sekunden.
const SWING_TIME := 0.32

var phase := Phase.LIFT

var _left := 0.0
var _throws_left := 1
var _target := Vector2.ZERO
var _boulder: Boulder


func enter(_previous: StringName, _data: Dictionary) -> void:
	_throws_left = maxi(int(cyclops.now(cyclops.values().throws, 1)), 1)
	cover(FurHurtbox.Cover.CLOSED)
	_lift()


func physics_update(delta: float) -> void:
	cyclops.stop()
	_left -= delta
	if _left > 0.0:
		return
	if phase == Phase.LIFT:
		_boulder = cyclops.hurl(_target)
		phase = Phase.THROW
		_left = SWING_TIME
		_throws_left -= 1
		return
	if _throws_left > 0:
		_lift()
		return
	machine.transition_to(&"Look", {"boulder": _boulder, "target": _target})


func _lift() -> void:
	phase = Phase.LIFT
	_left = float(cyclops.now(cyclops.values().lift_time, 0.8))
	_target = cyclops.pick_target()
	cyclops.forget_noise()
	look_to(_target)
