class_name ThrowTarget
extends StaticBody2D
## ThrowTarget - eine Zielscheibe (L2a): Ein Geschoss kippt sie um.
##
## Trifft ein Geschoss ihre Fläche (Kind Hurtbox, nur Geschosse), kippt sie nach hinten und
## meldet struck; nach up_after Sekunden steht sie wieder. Der erste Treffer meldet außerdem
## counted - darauf hört ihr MissionCue, so zählt jede Scheibe einmal - und die Scheibe zeigt
## ab dann das Bild hit_texture. Das merkt sich ihr Kind Persistent.
## Mit travel fährt sie zwischen ihrem Ort und einem zweiten hin und her, eine Fahrt dauert
## travel_time Sekunden; umgekippt bleibt sie stehen. Eine fahrende Scheibe hält niemanden auf.
## Ihr Körper liegt wie bei Zerstörbarem auf der Ebene "enemy": Geschosse treffen die Fläche,
## statt am Fuß zu enden wie an einer Wand.
## Ob sie getroffen ist, entscheidet nur sie - auch später im Mehrspieler.
##
## Abschalten: Knoten löschen.

## Sie wurde getroffen und kippt um.
signal struck
## Der erste Treffer.
signal counted
## Das merkt sich Persistent.
signal progress_changed

## So schmal ist sie umgekippt, als Anteil ihrer Höhe.
const DOWN_SCALE := 0.18

## Bild, sobald sie einmal getroffen ist. Leer: Sie bleibt, wie sie ist.
@export var hit_texture: Texture2D
## So lange liegt sie, in Sekunden. 0: Sie bleibt liegen.
@export_range(0.0, 60.0, 0.1) var up_after := 2.0
## Dorthin fährt sie, von ihrem Ort aus in Pixeln. Null: Sie steht.
@export var travel := Vector2.ZERO
## So lange dauert eine Fahrt, in Sekunden.
@export_range(0.2, 20.0, 0.1) var travel_time := 2.2

## Liegt sie gerade?
var is_down := false
## Hat sie schon gezählt?
var is_counted := false

var _home := Vector2.ZERO
var _clock := 0.0
var _down_left := 0.0
var _tilt: Tween

@onready var _disc := get_node_or_null("Disc") as Sprite2D
@onready var _hurtbox := get_node_or_null("Hurtbox") as Hurtbox
@onready var _health := get_node_or_null("Health") as Health


func _ready() -> void:
	_home = position
	if _hurtbox != null:
		_hurtbox.hit_received.connect(func(_damage: float, _direction: Vector2) -> void: knock_down())
	if travel != Vector2.ZERO:
		collision_layer = 0


func _physics_process(delta: float) -> void:
	if is_down:
		if up_after > 0.0:
			_down_left -= delta
			if _down_left <= 0.0:
				stand_up()
		return
	if travel == Vector2.ZERO:
		return
	# Sanft anfahren und bremsen: ein Kosinus über Hin- und Rückweg.
	_clock += delta
	position = _home + travel * (0.5 - 0.5 * cos(_clock / travel_time * PI))


## Kippt sie um, wie bei einem Treffer.
func knock_down() -> void:
	if _health != null:
		# Sie geht nie kaputt.
		_health.reset.call_deferred()
	if is_down:
		return
	is_down = true
	_down_left = up_after
	if _hurtbox != null:
		_hurtbox.set_deferred("monitorable", false)
	_swing(DOWN_SCALE, 0.12)
	struck.emit()
	if is_counted:
		return
	is_counted = true
	_show_hit()
	counted.emit()
	progress_changed.emit()


## Stellt sie wieder auf.
func stand_up() -> void:
	if not is_down:
		return
	is_down = false
	if _hurtbox != null:
		_hurtbox.set_deferred("monitorable", true)
	_swing(1.0, 0.25)


## Zeigt ein Tipp noch dorthin? Nur, bis sie einmal getroffen ist.
func is_hint_target() -> bool:
	return not is_counted


func get_saved_state() -> Dictionary:
	return {"counted": true} if is_counted else {}


func apply_saved_state(data: Dictionary) -> void:
	if data.get("counted") == true:
		is_counted = true
		_show_hit()


func _show_hit() -> void:
	if _disc != null and hit_texture != null:
		_disc.texture = hit_texture


func _swing(height: float, time: float) -> void:
	if _disc == null:
		return
	if _tilt != null and _tilt.is_valid():
		_tilt.kill()
	var width := _disc.scale.x
	_tilt = create_tween()
	_tilt.tween_property(_disc, "scale", Vector2(width, width * height), time).set_trans(Tween.TRANS_QUAD)
