class_name ClockHand
extends Node2D
## ClockHand - ein Uhrzeiger, der flach über das Zifferblatt am Boden fegt (L4c).
##
## Sein Ort ist die Mitte des Zifferblatts, um die er sich dreht. sweep(turn_time) lässt ihn
## kreisen - eine Runde in so vielen Sekunden, unter null gegen den Uhrzeigersinn -, halt() stehen
## bleiben, turn_to(hour, seconds) auf eine Stunde rücken; ist er da, meldet er arrived.
## held hält ihn fest, solange es wahr ist - so der Stun am Taktgeber; solange tut er niemandem etwas.
## Wer ihm nicht ausweicht, nimmt etwas Schaden und wird mitgeschubst; mit dem Dash kommt man
## hindurch. Wen er trifft, sagt seine Hitbox - auch später im Mehrspieler.
## Schräg von oben gesehen läuft seine Spitze auf einem Oval (flatness, wie das Zifferblatt).
## Werte: data/world/clock_hand.tres.
##
## Abschalten: Knoten löschen - dort fegt nichts.

## Er steht auf der Stunde, auf die turn_to() ihn geschickt hat.
signal arrived

const HOURS := 12.0
## So viel höher als die Füße liegt die Trefferzone einer Figur, in Pixeln.
const BODY_UP := 5.0

## Werte-Datei.
@export var settings: ClockHandSettings
## So lang ist er, von der Mitte aus, in Pixeln.
@export_range(4.0, 400.0, 1.0) var length := 104.0
## So weit außen beginnt er zu treffen, in Pixeln.
@export_range(0.0, 200.0, 1.0) var start := 18.0
## Halbe Breite der Trefferzone, in Pixeln.
@export_range(0.5, 40.0, 0.5) var half_width := 3.5
## Höhe durch Breite des Zifferblatts.
@export_range(0.1, 1.0, 0.005) var flatness := 0.716
## Dort steht er am Anfang, in Stunden.
@export_range(0.0, 12.0, 0.01) var hour := 0.0

## Hält ihn gerade jemand fest?
var held := false:
	set(value):
		held = value
		if held:
			_speed = 0.0
			_arm(false)

# Runden je Sekunde: wie schnell er läuft und wie schnell er laufen soll.
var _speed := 0.0
var _wanted := 0.0
# Unterwegs zu einer Stunde: Weg in Stunden, ganze und verstrichene Zeit.
var _goal_from := 0.0
var _goal_way := 0.0
var _goal_time := 0.0
var _goal_clock := -1.0

var _pictures: Array[Node2D] = []
@onready var _hitbox := get_node_or_null("Hitbox") as Hitbox
@onready var _shape := get_node_or_null("Hitbox/CollisionShape2D") as CollisionShape2D


func _ready() -> void:
	if settings == null:
		push_warning("ClockHand %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = ClockHandSettings.new()
	for path: String in ["Shadow", "Plane"]:
		var plane := get_node_or_null(path) as Node2D
		if plane == null:
			continue
		plane.scale = Vector2(1.0, flatness)
		if path == "Plane":
			plane.position.y = -settings.height
		if plane.get_child_count() > 0 and plane.get_child(0) is Node2D:
			_pictures.append(plane.get_child(0) as Node2D)
	if _hitbox != null and _shape != null:
		_hitbox.damage = settings.damage
		_hitbox.hit_interval = settings.hit_pause
		_hitbox.knockback = settings.push
		_hitbox.knockback_time = settings.push_time
		_shape.shape = ConvexPolygonShape2D.new()
	_show()


func _physics_process(delta: float) -> void:
	if _goal_clock >= 0.0:
		_go_to_goal(delta)
		return
	if held:
		return
	_speed = move_toward(_speed, _wanted, settings.acceleration * delta)
	if is_zero_approx(_speed):
		_arm(false)
		return
	hour = fposmod(hour + _speed * HOURS * delta, HOURS)
	# Beim Anlaufen tut er noch niemandem etwas: Wer daneben steht, kann ausweichen.
	_arm(absf(_speed) >= absf(_wanted) * 0.5 and absf(_wanted) > 0.0)
	_show()


## Kreist: eine Runde in so vielen Sekunden, unter null gegen den Uhrzeigersinn.
func sweep(turn_time: float) -> void:
	_goal_clock = -1.0
	_wanted = 1.0 / turn_time if absf(turn_time) > 0.05 else 0.0


## Bleibt stehen.
func halt() -> void:
	_goal_clock = -1.0
	_wanted = 0.0
	_speed = 0.0
	_arm(false)


## Rückt im Uhrzeigersinn auf diese Stunde; turns ganze Runden kommen dazu. Dabei trifft er niemanden.
func turn_to(goal: float, seconds: float, turns := 0) -> void:
	halt()
	_goal_from = hour
	_goal_way = fposmod(goal - hour, HOURS) + turns * HOURS
	_goal_time = maxf(seconds, 0.01)
	_goal_clock = 0.0


## So schnell läuft er gerade, in Runden je Sekunde; im Uhrzeigersinn über null.
func get_speed() -> float:
	return _speed


## Fegt er gerade?
func is_sweeping() -> bool:
	return not is_zero_approx(_speed)


## Die Richtung, in die er zeigt, in der Welt.
func get_direction() -> Vector2:
	var angle := hour / HOURS * TAU - PI * 0.5
	return Vector2(cos(angle), sin(angle) * flatness)


func _go_to_goal(delta: float) -> void:
	_goal_clock += delta
	var share := clampf(_goal_clock / _goal_time, 0.0, 1.0)
	hour = fposmod(_goal_from + _goal_way * smoothstep(0.0, 1.0, share), HOURS)
	_show()
	if share >= 1.0:
		_goal_clock = -1.0
		arrived.emit()


func _arm(is_sharp: bool) -> void:
	if _hitbox == null or _hitbox.is_active == is_sharp:
		return
	if is_sharp:
		_hitbox.activate()
	else:
		_hitbox.deactivate()


func _show() -> void:
	var angle := hour / HOURS * TAU
	for picture in _pictures:
		picture.rotation = angle
	if _shape == null or not _shape.shape is ConvexPolygonShape2D:
		return
	# Ein schmales Rechteck, gedreht und flachgedrückt, auf Höhe der Körpermitte.
	var along := Vector2.from_angle(angle - PI * 0.5)
	var side := along.orthogonal() * half_width
	var points := PackedVector2Array()
	for corner: Vector2 in [along * start + side, along * length + side, along * length - side, along * start - side]:
		points.append(Vector2(corner.x, corner.y * flatness - BODY_UP))
	(_shape.shape as ConvexPolygonShape2D).points = points
	if _hitbox != null:
		_hitbox.push_direction = Vector2(-along.y, along.x * flatness) * (1.0 if _speed >= 0.0 else -1.0)
