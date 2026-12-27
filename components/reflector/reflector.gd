class_name Reflector
extends Hurtbox
## Reflector - blanke Bronze (L2b): Von hier prallen Wurfsterne ab.
##
## Eine Trefferzone wie jede andere, nur nimmt sie nichts an - und was abprallen kann
## (RangedStats.bounces), fliegt weiter, statt zu enden: gespiegelt an der blanken Seite. Die
## zeigt dorthin, wohin der Knoten gedreht ist; ohne Drehung nach rechts. Von hinten und von
## der Kante prallt nichts ab.
## Zielhilfe: Liegt fast genau in der neuen Richtung ein Ding der Gruppe "bounce_targets" -
## eine Glocke, der nächste Schild -, fliegt das Geschoss genau dorthin (aim_help). Mit
## is_target gehört er selbst zur Gruppe; am Schild eines Gegners ist das aus.
## Wohin es geht, rechnet nur redirect() aus; die Vorschau (BouncePreview) fragt dasselbe.
## So sitzt er am Bronzeschild (world/bronze_shield) und am Schild des Bronzewächters.
##
## Abschalten: Knoten löschen - Geschosse enden an dem, was dahinter ist.

## Ein Geschoss ist hier abgeprallt, am Ort at.
signal bounced(at: Vector2)

## Zu dieser Gruppe gehören die Ziele der Zielhilfe.
const TARGET_GROUP := &"bounce_targets"
## So flach darf ein Geschoss höchstens auftreffen: Kosinus zur blanken Seite.
const MIN_FRONT := 0.12

## So viele Grad neben der gespiegelten Richtung hilft er noch beim Zielen. 0: gar nicht.
@export_range(0.0, 45.0, 0.5) var aim_help := 13.0
## So weit reicht die Zielhilfe, in Pixeln.
@export_range(0.0, 400.0, 1.0) var aim_reach := 200.0
## Ist er selbst ein Ziel der Zielhilfe?
@export var is_target := true
## Wände, die der Zielhilfe im Weg stehen: Ebene 1 "world".
@export_flags_2d_physics var wall_mask := 1


func _ready() -> void:
	super()
	if is_target:
		add_to_group(TARGET_GROUP)


## Dorthin zeigt die blanke Seite.
func normal() -> Vector2:
	return Vector2.from_angle(global_rotation)


## Trifft ein Geschoss mit dieser Flugrichtung die blanke Seite?
func is_front(direction: Vector2) -> bool:
	return -direction.normalized().dot(normal()) >= MIN_FRONT


## Der Punkt, an dem ein Geschoss, das bei from ist, die Fläche trifft - unabhängig davon, in
## welchem Bild es bemerkt wird.
func touch_point(from: Vector2, direction: Vector2) -> Vector2:
	var facing_way := direction.dot(normal())
	if is_zero_approx(facing_way):
		return from
	return from + direction * ((global_position - from).dot(normal()) / facing_way)


## Dorthin fliegt ein Geschoss weiter, das bei at mit dieser Richtung auftrifft.
func redirect(at: Vector2, direction: Vector2) -> Vector2:
	var mirrored := direction.normalized().bounce(normal())
	var best := mirrored
	var best_angle := deg_to_rad(aim_help)
	if best_angle <= 0.0:
		return best
	for node in get_tree().get_nodes_in_group(TARGET_GROUP):
		var other := node as Node2D
		if other == null or other == self:
			continue
		var way := other.global_position - at
		if way.length() < 8.0 or way.length() > aim_reach or way.dot(normal()) <= 0.0:
			continue
		# Von hinten nützt ein Schild nichts.
		if other is Reflector and not (other as Reflector).is_front(way):
			continue
		var angle := absf(mirrored.angle_to(way))
		if angle < best_angle and _is_clear(at + normal(), other.global_position):
			best = way.normalized()
			best_angle = angle
	return best


## Meldet, dass hier etwas abgeprallt ist - für Funken und Klang.
func report_bounce(at: Vector2) -> void:
	bounced.emit(at)


func _is_clear(from: Vector2, to: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(from, to, wall_mask)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()
