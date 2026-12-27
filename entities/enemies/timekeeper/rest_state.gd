extends TimekeeperState
## Rest - er ruht (L4c): vor dem Kampf, solange gesprochen wird, zwischen den Runden und danach.
## Die Felder sind dunkel, die Zeiger stehen. Geweckt wird er mit begin_round().


func enter(_previous: StringName, _data: Dictionary) -> void:
	set_lid(false)
	timekeeper.stop()
	timekeeper.stop_hands()
	if timekeeper.dial != null:
		timekeeper.dial.cancel()


func physics_update(_delta: float) -> void:
	timekeeper.stop()
