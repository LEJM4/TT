extends CyclopsState
## Rest - er ruht (L2c): vor dem Kampf, solange gesprochen wird, und danach, wenn er Freunde
## gefunden hat. Er tut nichts, und nichts tut ihm etwas. Geweckt wird er mit begin_round().


func enter(_previous: StringName, _data: Dictionary) -> void:
	cover(FurHurtbox.Cover.CLOSED)
	cyclops.stop()


func physics_update(_delta: float) -> void:
	cyclops.stop()
