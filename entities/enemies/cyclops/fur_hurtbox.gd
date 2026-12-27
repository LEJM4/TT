class_name FurHurtbox
extends Hurtbox
## FurHurtbox - die Trefferzone des Zyklopen (L2c): Am dicken Fell prallt alles ab.
##
## cover sagt, was gerade gilt: CLOSED - nichts kommt durch; OPEN - er hat das Auge aufgerissen,
## jeder Treffer wirkt; BACK - er hat sich weggedreht, nur Treffer von hinten wirken.
## Was abprallt, meldet hit_blocked; das Geschoss endet trotzdem und fällt zu Boden.
## Gesetzt wird cover von seinen Zuständen.
##
## Abschalten: das Skript hurtbox.gd einsetzen - er ist jederzeit verwundbar.

enum Cover { CLOSED, OPEN, BACK }

## Ab so vielen Grad neben der Blickrichtung gilt es als Rücken.
@export_range(0.0, 180.0, 1.0) var back_angle := 80.0

## Was gerade durchkommt.
var cover := Cover.CLOSED


func receive_hit(damage: float, direction: Vector2 = Vector2.ZERO, push := Vector2.ZERO, push_time := 0.0) -> bool:
	if cover == Cover.CLOSED or (cover == Cover.BACK and not is_from_behind(direction)):
		block_hit(direction)
		# Angekommen ist es, nur ohne Wirkung - sonst flöge das Geschoss durch ihn hindurch.
		return true
	return super(damage, direction, push, push_time)


## Kommt ein Treffer mit dieser Richtung - vom Angreifer zu ihm - von hinten?
func is_from_behind(direction: Vector2) -> bool:
	var facing: Variant = get_parent().get("facing")
	if not facing is Vector2 or direction == Vector2.ZERO:
		return false
	return absf((facing as Vector2).angle_to(-direction)) >= deg_to_rad(back_angle)
