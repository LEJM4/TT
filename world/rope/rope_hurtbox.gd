class_name RopeHurtbox
extends Hurtbox
## RopeHurtbox - die Trefferzone eines Seils (L2c): Sie reicht jeden Treffer an das Seil weiter.
##
## Leben hat ein Seil keins; ob es reißt, entscheidet Rope an der Stärke des Treffers.
##
## Abschalten: Knoten löschen - das Seil ist nicht zu treffen.


func receive_hit(damage: float, direction: Vector2 = Vector2.ZERO, _push := Vector2.ZERO, _push_time := 0.0) -> bool:
	var rope := get_parent() as Rope
	if rope == null or not rope.strike(damage, direction):
		return false
	hit_received.emit(damage, direction)
	return true
