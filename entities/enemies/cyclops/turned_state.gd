extends CyclopsState
## Turned - eine Glocke hat ihn abgelenkt (L2c): Er dreht sich zu ihr und sieht nach.
##
## Von vorn prallt alles ab, aber sein Rücken ist frei: Treffer dort zählen doppelt, wie bei jedem
## Gegner, der einen nicht bemerkt hat. Nach turn_hits Treffern merkt er, dass ihn jemand foppt,
## und dreht sich um; sonst nach turn_time Sekunden.

var _left := 0.0
var _hits_left := 0
var _point := Vector2.ZERO


func enter(_previous: StringName, data: Dictionary) -> void:
	var point: Variant = data.get("point")
	_point = point if point is Vector2 else cyclops.global_position + Vector2.RIGHT * 40.0
	_left = cyclops.values().turn_time
	_hits_left = cyclops.values().turn_hits
	cover(FurHurtbox.Cover.BACK)
	cyclops.health_factor(cyclops.values().surprise_factor)
	look_to(_point)
	cyclops.search_started.emit()
	if not cyclops.tickled.is_connected(_on_tickled):
		cyclops.tickled.connect(_on_tickled)


func exit() -> void:
	cover(FurHurtbox.Cover.CLOSED)
	cyclops.health_factor(1.0)
	if cyclops.tickled.is_connected(_on_tickled):
		cyclops.tickled.disconnect(_on_tickled)


func physics_update(delta: float) -> void:
	cyclops.stop()
	look_to(_point)
	_left -= delta
	if _left <= 0.0:
		machine.transition_to(&"Listen")


func _on_tickled(_amount: float) -> void:
	_hits_left -= 1
	if _hits_left > 0:
		return
	# Wer war das? Jetzt weiß er ungefähr, wo man steht.
	var player := cyclops.nearest_player()
	if player != null:
		cyclops.remember_noise(player.global_position + Cyclops.FEET)
	_leave.call_deferred()


# Erst nach dem Treffer: Der könnte ihm auch den Rest gegeben haben.
func _leave() -> void:
	if machine.current == self:
		cyclops.alerted.emit()
		machine.transition_to(&"Listen")
