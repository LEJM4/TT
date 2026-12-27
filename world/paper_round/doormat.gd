class_name Doormat
extends Node2D
## Doormat - eine Fußmatte vor einer Haustür, auf die eine Zeitung gehört (L4a).
##
## Solange eine Runde läuft (PaperRound) und hier noch keine liegt, hüpft über ihr eine kleine
## Zeitung (Kind "Marker"): Hierhin! takes() sagt, ob ein Wurf, der an einer Stelle endet, zu
## dieser Tür gehört - auf der Matte oder an der Tür dahinter. Ob er zählt, entscheidet die Runde.
## Ort: Mitte der Matte.
##
## Abschalten: Knoten löschen - eine Tür weniger.

## Hier liegt jetzt eine Zeitung (is_on) oder keine mehr.
signal state_changed(is_on: bool)

## So groß ist die Fläche, auf der eine Zeitung zählt, in Pixeln.
@export var catch_size := Vector2(28.0, 26.0)
## Um so viel liegt ihre Mitte über der Matte: Sie reicht bis an die Tür.
@export var catch_offset := Vector2(0.0, -6.0)

## Liegt hier eine Zeitung?
var is_on := false
## Wartet hier gerade jemand auf seine Zeitung?
var is_wanted := false

var _clock := 0.0
var _marker_home := Vector2.ZERO

@onready var _picture := get_node_or_null("Picture") as Sprite2D
@onready var _marker := get_node_or_null("Marker") as Node2D


func _ready() -> void:
	if _marker != null:
		_marker_home = _marker.position
	_clock = randf() * TAU
	_show()


func _process(delta: float) -> void:
	if _marker == null or not _marker.visible:
		return
	_clock += delta * 5.0
	_marker.position = _marker_home + Vector2(0.0, -absf(sin(_clock)) * 4.0)


## Gehört ein Wurf, der dort endet, zu dieser Tür?
func takes(point: Vector2) -> bool:
	return Rect2(global_position + catch_offset - catch_size * 0.5, catch_size).has_point(point)


## Wartet hier jemand (true) - oder ist die Runde vorbei?
func set_wanted(wanted: bool) -> void:
	is_wanted = wanted
	_show()


## Legt eine Zeitung hin oder nimmt sie weg.
func set_delivered(delivered: bool) -> void:
	if is_on == delivered:
		return
	is_on = delivered
	_show()
	state_changed.emit(is_on)


func _show() -> void:
	if _picture != null:
		_picture.frame = 1 if is_on else 0
	if _marker != null:
		_marker.visible = is_wanted and not is_on
