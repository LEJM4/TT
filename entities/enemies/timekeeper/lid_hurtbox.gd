class_name LidHurtbox
extends Hurtbox
## LidHurtbox - die Trefferzone des Taktgebers (L4c): Nur bei offener Tür wirken Treffer.
##
## is_open setzen seine Zustände. Ist sie zu, prallt alles ab (hit_blocked); ein Geschoss endet
## trotzdem und fällt zu Boden.
##
## Abschalten: das Skript hurtbox.gd einsetzen - er ist jederzeit verwundbar.

## Steht die Tür offen?
var is_open := false


func receive_hit(damage: float, direction: Vector2 = Vector2.ZERO, push := Vector2.ZERO, push_time := 0.0) -> bool:
	if not is_open:
		block_hit(direction)
		# Angekommen ist es, nur ohne Wirkung - sonst flöge das Geschoss durch ihn hindurch.
		return true
	return super(damage, direction, push, push_time)
