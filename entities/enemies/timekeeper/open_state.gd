extends TimekeeperState
## Open - ein Stun hat ihn erwischt (L4c): Alles steht still, und seine Tür ist aufgesprungen.
##
## Jetzt zählen Treffer. Ist der Stun vorbei, fällt sie zu und schubst weg, wer noch davorsteht -
## das entscheidet der Taktgeber, sobald sein Stunnable sich erholt.


func enter(_previous: StringName, _data: Dictionary) -> void:
	set_lid(true)
	timekeeper.stop()
	timekeeper.hold_hands(true)
	if timekeeper.dial != null:
		timekeeper.dial.cancel()
	timekeeper.opened.emit()


func exit() -> void:
	set_lid(false)


func physics_update(_delta: float) -> void:
	timekeeper.stop()


## Zittert er schon, weil die Tür gleich zufällt?
func is_closing() -> bool:
	return timekeeper.still_left() <= timekeeper.values().shake_time
