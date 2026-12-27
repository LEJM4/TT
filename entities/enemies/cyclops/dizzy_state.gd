extends CyclopsState
## Dizzy - ihm ist schwindlig (L2c): Er sitzt da, und alles dreht sich.
##
## Jetzt kann man ihm mit E etwas aufsetzen (Kind "Interactable" des Zyklopen). Tut es niemand,
## kommt er nach dizzy_time Sekunden wieder zu sich.

var _left := 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_left = cyclops.values().dizzy_time
	cover(FurHurtbox.Cover.CLOSED)
	cyclops.stop()
	_offer(true)


func exit() -> void:
	_offer(false)
	cyclops.dizzy_ended.emit()


func physics_update(delta: float) -> void:
	cyclops.stop()
	_left -= delta
	if _left <= 0.0:
		cyclops.recover()


## So lange sitzt er noch da, in Sekunden.
func time_left() -> float:
	return maxf(_left, 0.0)


func _offer(is_open: bool) -> void:
	var interactable := cyclops.get_node_or_null("Interactable") as Interactable
	if interactable != null:
		interactable.enabled = is_open
