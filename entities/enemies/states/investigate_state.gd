extends EnemyState
## Investigate - Nachsehen (L2b): Er hat etwas gehört und geht hin.
##
## Bestellt vom Baustein NoiseEar mit data["point"], dem Ort des Geräuschs. Er bleibt kurz
## stehen und dreht sich hin - über ihm das "?" (Signal search_started) -, geht dann so nah
## heran, wie er kommt, und sieht sich dort search_time Sekunden um. Danach folgt "Return".
## Hört er unterwegs etwas Neues, geht er dorthin, ohne noch einmal zu zögern. Bemerkt er
## eine Figur, folgt "Alert". Er gilt dabei als ahnungslos: Treffer zählen als Überraschung.

## So nah am Geräusch reicht ihm, in Pixeln.
const NEAR_ENOUGH := 27.0
## Kommt er so lange nicht näher, ist er da, in Sekunden.
const STUCK_TIME := 0.5

var _point := Vector2.ZERO
var _goal := Vector2.ZERO
var _hesitate := 0.0
var _look_left := 0.0
var _looking := false
var _best := INF
var _stuck := 0.0
var _turns := 0


func enter(previous: StringName, data: Dictionary) -> void:
	enemy.set_aware(false)
	enemy.target = null
	var point: Variant = data.get("point")
	_point = point if point is Vector2 else enemy.global_position
	enemy.last_known_position = _point
	var navigator := enemy.get_node_or_null("Navigator") as Navigator
	_goal = navigator.closest_point(_point) if navigator != null else _point
	_looking = false
	_best = INF
	_stuck = 0.0
	if previous != machine.current_name or previous == &"":
		_hesitate = enemy.stats.alert_time
		enemy.search_started.emit()
	enemy.face_point(_point)


func physics_update(delta: float) -> void:
	var found := enemy.look_for_target()
	if found != null:
		enemy.target = found
		machine.transition_to(&"Alert")
		return
	if _hesitate > 0.0:
		_hesitate -= delta
		enemy.stop()
		return
	if _looking:
		_look_around(delta)
		return
	var gap := enemy.global_position.distance_to(_goal)
	_stuck = 0.0 if gap < _best - 0.5 else _stuck + delta
	_best = minf(_best, gap)
	if enemy.global_position.distance_to(_point) <= NEAR_ENOUGH or _stuck >= STUCK_TIME or enemy.move_to(_goal, enemy.stats.search_speed):
		_looking = true
		_look_left = enemy.stats.search_time
		_turns = 0
		enemy.stop()
		enemy.face_point(_point)


# Erst zum Geräusch, dann nach links und rechts.
func _look_around(delta: float) -> void:
	enemy.stop()
	_look_left -= delta
	if _look_left <= 0.0:
		machine.transition_to(&"Return")
		return
	var turns := int((enemy.stats.search_time - _look_left) / maxf(enemy.stats.look_interval, 0.1))
	if turns != _turns:
		_turns = turns
		var side := 50.0 if turns % 2 == 1 else -50.0
		enemy.face((_point - enemy.global_position).rotated(deg_to_rad(side)))
