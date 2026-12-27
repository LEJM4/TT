class_name Puppet
extends ExtraNpc
## Puppet - eine Figur, die nur tut, was man ihr sagt (L3b): für kurze Szenen und als
## Zuschauer.
##
## Eine Szene wie der Hinterhalt in der Wachstube (world/ambush/) lässt sie mit walk_to()
## gehen, mit look() schauen und mit hop() hüpfen; ist sie da, sendet sie arrived. Ohne
## Auftrag steht sie an ihrem Platz und schaut nach start_facing - so auch als Zuschauer
## vor der Bühne. Wie jeder Statist hat sie keine Kollision, lässt sich nicht ansprechen
## und entscheidet nichts.
##
## Abschalten: Knoten löschen.

## Sie ist dort, wohin walk_to() sie geschickt hat.
signal arrived

## Aussehen; leer: das aus der Szene.
@export var skin: CharacterSkin
## Blickrichtung zu Beginn.
@export var start_facing := Vector2.DOWN
## So oft hüpft sie von selbst, etwa als begeisterter Zuschauer: alle so viele Sekunden.
## 0: nie.
@export_range(0.0, 20.0, 0.1) var hop_every := 0.0

## Blickrichtung - CharacterView liest sie.
var facing := Vector2.DOWN

var _goal := Vector2.ZERO
var _speed := 0.0
var _walking := false
var _hop_left := 0.0
var _jump: Tween

@onready var _view := get_node_or_null("CharacterView") as CharacterView


func _ready() -> void:
	super()
	if skin != null and _view != null:
		_view.set_skin(skin)
	look(start_facing)
	# Nicht alle zugleich.
	_hop_left = randf_range(0.2, 1.0) * hop_every


func _physics_process(delta: float) -> void:
	if hop_every > 0.0:
		_hop_left -= delta
		if _hop_left <= 0.0:
			_hop_left = hop_every * randf_range(0.7, 1.3)
			hop()
	if not _walking:
		return
	look(_goal - global_position)
	global_position = global_position.move_toward(_goal, _speed * delta)
	if global_position.distance_to(_goal) < 0.5:
		_walking = false
		arrived.emit()


## Geht geradewegs zu diesem Punkt.
func walk_to(point: Vector2, speed: float) -> void:
	_goal = point
	_speed = maxf(speed, 1.0)
	_walking = true


## Ist sie gerade unterwegs?
func is_walking() -> bool:
	return _walking


## Bleibt stehen.
func stand() -> void:
	_walking = false


## Schaut in diese Richtung.
func look(direction: Vector2) -> void:
	if direction.length() > 0.5:
		facing = direction.normalized()


## Hüpft einmal auf der Stelle, so hoch in Pixeln.
func hop(height := 4.0, time := 0.28) -> void:
	if _view == null:
		return
	if _jump != null and _jump.is_valid():
		_jump.kill()
	_view.position.y = 0.0
	_jump = create_tween()
	_jump.tween_property(_view, "position:y", -height, time * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_jump.tween_property(_view, "position:y", 0.0, time * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
