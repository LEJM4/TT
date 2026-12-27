class_name KickAway
extends Node2D
## KickAway - was ihm vor die Füße fällt, kickt er weg (L2c): So liegt nichts unter dem Zyklopen.
##
## Hängt als Kind an einer Figur, an ihren Füßen. Alle pause Sekunden sieht er nach, ob im Oval
## reach ein Gegenstand am Boden liegt (Pickup), und lässt ihn auf einen freien Platz springen,
## distance Pixel entfernt, in dieselbe Richtung. Hat die Figur ein Revier (territory), bleibt er
## darin. Hat sie is_threat(), kickt sie nur, solange das gilt: Wer ruht oder benommen dasitzt,
## lässt alles liegen.
## Für die Spieler heißt das: Wurfsterne, die abprallen, lassen sich gefahrlos aufheben.
##
## Abschalten: Knoten löschen - es bleibt liegen, wo es hinfällt.

## Er hat etwas weggekickt.
signal kicked(pickup: Pickup)

## So viele Richtungen probiert er.
const TRIES := 10

## Halbe Breite und Höhe des Ovals, in Pixeln.
@export var reach := Vector2(38.0, 24.0)
## So weit fliegt es, von seinen Füßen aus, mindestens und höchstens, in Pixeln.
@export var distance := Vector2(56.0, 74.0)
## So oft sieht er nach, in Sekunden.
@export_range(0.05, 5.0, 0.05) var pause := 0.3
## Hier liegen Gegenstände: Ebene 7 "pickup".
@export_flags_2d_physics var pickup_mask := 64
## Auf diesen Ebenen darf nichts landen.
@export_flags_2d_physics var blocking_mask := 133

var _wait := 0.0


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = pause
	var holder := get_parent()
	if holder.has_method("is_threat") and holder.call("is_threat") != true:
		return
	var circle := CircleShape2D.new()
	circle.radius = maxf(reach.x, reach.y)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, global_position)
	query.collision_mask = pickup_mask
	query.collide_with_areas = true
	query.collide_with_bodies = false
	for hit in get_world_2d().direct_space_state.intersect_shape(query, 16):
		var pickup := hit["collider"] as Pickup
		if pickup != null and pickup.can_collect() and _is_close(pickup.global_position):
			_kick(pickup)


func _is_close(point: Vector2) -> bool:
	return ((point - global_position) / reach).length() <= 1.0


func _kick(pickup: Pickup) -> void:
	var way := pickup.global_position - global_position
	var angle := way.angle() if way.length() > 4.0 else randf_range(0.2, PI - 0.2)
	for attempt in TRIES:
		var turned := angle + randf_range(-0.3, 0.3) + attempt * 0.35 * (1.0 if attempt % 2 == 0 else -1.0)
		var spot := global_position + Vector2.from_angle(turned) * randf_range(distance.x, distance.y)
		if not _is_free(spot):
			continue
		pickup.drop(pickup.global_position, spot)
		kicked.emit(pickup)
		return


func _is_free(spot: Vector2) -> bool:
	var area: Variant = get_parent().get("territory")
	if is_instance_valid(area) and area is Territory and not (area as Territory).contains(spot):
		return false
	var query := PhysicsPointQueryParameters2D.new()
	query.position = spot
	query.collision_mask = blocking_mask
	query.collide_with_areas = false
	return get_world_2d().direct_space_state.intersect_point(query, 1).is_empty()
