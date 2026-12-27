extends CyclopsState
## Listen - er horcht (L2c): Das Auge ist zugekniffen, die Ohren sind offen.
##
## Hat er etwas gehört, tappt er ein paar Schritte darauf zu und schaut hin; weit entfernt er
## sich dabei nie von seinem Platz (roam). Danach wirft er (Hurl) - oder stampft auf (Stomp),
## wenn ihm jemand zu nahe gekommen ist.

var _left := 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_left = float(cyclops.now(cyclops.values().listen_time, 1.0))
	cover(FurHurtbox.Cover.CLOSED)
	cyclops.health_factor(1.0)
	cyclops.stop()


func physics_update(delta: float) -> void:
	_left -= delta
	if cyclops.has_noise():
		look_to(cyclops.last_noise())
		_shuffle(cyclops.last_noise())
	else:
		cyclops.stop()
	if _left > 0.0:
		return
	machine.transition_to(&"Stomp" if cyclops.is_crowded() else &"Hurl")


# Ein paar Schritte, aber nie weiter von seinem Platz weg als roam.
func _shuffle(toward: Vector2) -> void:
	var roam := cyclops.values().roam
	var goal := Vector2(clampf(toward.x, cyclops.home.x - roam.x, cyclops.home.x + roam.x), clampf(toward.y, cyclops.home.y - roam.y, cyclops.home.y + roam.y))
	if cyclops.global_position.distance_to(goal) < 3.0:
		cyclops.stop()
		return
	cyclops.velocity = (goal - cyclops.global_position).normalized() * cyclops.values().shuffle_speed
