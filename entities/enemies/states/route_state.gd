extends EnemyState
## Zustand "Patrol" für Wachen (L3b): geht von Wegpunkt zu Wegpunkt.
##
## Die Wegpunkte sind die Marker2D unter route, in ihrer Reihenfolge; nach dem letzten geht
## es beim ersten weiter - oder zurück, wenn loop_route aus ist. An jedem bleibt sie
## patrol_wait stehen und sieht sich dabei nach links und rechts um. Ohne route steht sie.
## Bemerkt sie jemanden, folgt "Alert".

## So weit dreht sie den Kopf beim Umsehen, in Grad.
const LOOK_ANGLE := 60.0

var _next := 0
var _step := 1
var _wait_left := 0.0
var _way := Vector2.DOWN


func enter(_previous: StringName, _data: Dictionary) -> void:
	enemy.set_aware(false)
	enemy.target = null
	_wait_left = 0.0


func physics_update(delta: float) -> void:
	var found := enemy.look_for_target()
	if found != null:
		enemy.target = found
		machine.transition_to(&"Alert")
		return
	var points := _points()
	if points.is_empty():
		enemy.stop()
		return
	if _wait_left > 0.0:
		_wait_left -= delta
		enemy.stop()
		_look_around()
		return
	_next = clampi(_next, 0, points.size() - 1)
	if enemy.move_to(points[_next], enemy.stats.patrol_speed):
		_advance(points.size())
		_way = enemy.facing
		_wait_left = enemy.stats.patrol_wait


func _points() -> PackedVector2Array:
	var result := PackedVector2Array()
	var route := enemy.get("route") as Node2D
	if route == null:
		return result
	for child in route.get_children():
		if child is Marker2D:
			result.append((child as Marker2D).global_position)
	return result


func _advance(count: int) -> void:
	if count < 2:
		return
	if enemy.get("loop_route") == true:
		_next = (_next + 1) % count
		return
	if _next + _step < 0 or _next + _step >= count:
		_step = -_step
	_next += _step


# Erst zur einen Seite, dann zur anderen.
func _look_around() -> void:
	var share := 1.0 - _wait_left / maxf(enemy.stats.patrol_wait, 0.01)
	var angle := 0.0
	if share > 0.2 and share < 0.55:
		angle = -LOOK_ANGLE
	elif share >= 0.55 and share < 0.9:
		angle = LOOK_ANGLE
	enemy.face(_way.rotated(deg_to_rad(angle)))
