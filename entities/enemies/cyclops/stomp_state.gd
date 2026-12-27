extends CyclopsState
## Stomp - jemand ist ihm zu nahe gekommen (L2c): Er hebt ein Bein und stampft auf.
##
## Dabei läuft eine Welle über den Boden (Kind "Shockwave" des Zyklopen). Danach steht er kurz und
## horcht wieder.

var is_down := false

var _left := 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	is_down = false
	_left = cyclops.values().stomp_windup
	cover(FurHurtbox.Cover.CLOSED)
	cyclops.stomp_started.emit()
	var player := cyclops.nearest_player()
	if player != null:
		look_to(player.global_position)


func physics_update(delta: float) -> void:
	cyclops.stop()
	_left -= delta
	if _left > 0.0:
		return
	if is_down:
		machine.transition_to(&"Listen")
		return
	is_down = true
	_left = cyclops.values().stomp_rest
	var wave := cyclops.get_node_or_null("Shockwave") as Shockwave
	if wave != null:
		wave.burst()
