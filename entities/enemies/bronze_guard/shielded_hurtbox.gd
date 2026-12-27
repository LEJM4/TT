class_name ShieldedHurtbox
extends Hurtbox
## ShieldedHurtbox - eine Trefferzone hinter einem Schild (L2b).
##
## Treffer von vorn kommen nicht durch: Liegt der Angreifer höchstens cover_angle Grad neben
## der Blickrichtung der Figur (facing), geschieht nichts. Dass es klirrt, meldet der Schild
## selbst (Reflector). Von der Seite und von hinten wirkt jeder Treffer.
## Solange is_open an ist, deckt der Schild nichts ab - so, wenn der Wächter betäubt ist.
##
## Abschalten: das Skript hurtbox.gd einsetzen - er ist von allen Seiten verwundbar.

## So weit zu jeder Seite deckt der Schild, in Grad.
@export_range(0.0, 180.0, 1.0) var cover_angle := 65.0

## Ist die Deckung gerade offen?
var is_open := false


func receive_hit(damage: float, direction: Vector2 = Vector2.ZERO, push := Vector2.ZERO, push_time := 0.0) -> bool:
	if is_covered(direction):
		return false
	return super(damage, direction, push, push_time)


## Deckt der Schild gegen einen Treffer mit dieser Richtung - vom Angreifer zum Ziel?
func is_covered(direction: Vector2) -> bool:
	if is_open or direction == Vector2.ZERO:
		return false
	var facing: Variant = get_parent().get("facing")
	if not facing is Vector2:
		return false
	return absf((facing as Vector2).angle_to(-direction)) <= deg_to_rad(cover_angle)
