class_name HangingLoad
extends Node2D
## HangingLoad - etwas, das an einem Seil hängt und herunterfällt, sobald es reißt (L2c).
##
## Ort: am Boden oder auf dem Wasser, genau unter der Last. Das Kind "Hanging" zeigt sie in der
## Luft, das Kind "Landed", was danach dort steht oder schwimmt. fall() lässt sie fallen: Im Wasser
## spritzt es (splash), an Land kracht es (crash), und man hört es. Schwimmt sie (floats), treibt
## sie noch um drift weiter und wiegt sich auf den Wellen. settle() stellt sie gleich hin.
## Ein Kind Landed/Interactable reagiert erst auf E, wenn sie unten ist; ein Kind Landed/Body ist
## erst dann fest.
##
## Abschalten: Knoten löschen - am Seil hängt nichts.

## Sie ist unten.
signal landed

## Am Boden gezeichnet, sonst nach der Tiefe wie alles andere.
const SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.26)
const SHADOW_FLATNESS := 0.4

## So hoch hängt sie, in Pixeln.
@export_range(0.0, 200.0, 0.5) var height := 5.0
## Wo das Seil sie hält, von ihrem Ort aus, wenn sie am Boden stünde.
@export var grip := Vector2(0.0, -23.0)
## So schnell fällt sie, in Pixeln pro Sekunde im Quadrat.
@export_range(10.0, 3000.0, 10.0) var gravity := 260.0
## Schwimmt sie danach?
@export var floats := true
## So weit treibt sie noch, in Pixeln.
@export var drift := Vector2(8.0, 4.0)
## So lange braucht sie dafür, in Sekunden.
@export_range(0.1, 10.0, 0.1) var drift_time := 1.8
## Halbe Breite des Schattens, in Pixeln.
@export_range(0.0, 60.0, 0.5) var shadow_radius := 14.0
## So weit ist der Aufschlag zu hören, in Kacheln.
@export_range(0.0, 60.0, 0.5) var impact_tiles := 9.0
## Effekt im Wasser. Leer: keiner.
@export var splash: EffectData
## Hier überall spritzt es, von ihrem Ort aus.
@export var splash_spots: PackedVector2Array = [Vector2.ZERO]
## Effekt an Land. Leer: keiner.
@export var crash: EffectData

## So weit schaukelt sie gerade zur Seite, in Pixeln - setzt das Seil.
var sway := 0.0
## Ist sie unten?
var is_down := false

var _fall_speed := 0.0
var _height := 0.0
var _is_falling := false
var _clock := 0.0
var _drift_left := 0.0

@onready var _hanging := get_node_or_null("Hanging") as Node2D
@onready var _landed := get_node_or_null("Landed") as Node2D


func _ready() -> void:
	_height = height
	_show()


func _process(delta: float) -> void:
	_clock += delta
	if is_down:
		_float(delta)
		return
	if _is_falling:
		_fall_speed += gravity * delta
		_height -= _fall_speed * delta
		if _height <= 0.0:
			_land()
			return
	if _hanging != null:
		_hanging.position = Vector2(roundf(sway * 2.0) * 0.5, -_height)
	queue_redraw()


## Der Griff in der Welt - dort endet das Seil.
func get_grip() -> Vector2:
	return global_position + grip + Vector2(sway, -_height)


## Lässt sie fallen.
func fall() -> void:
	if not is_down:
		_is_falling = true


## Stellt sie gleich nach unten, ohne Fall und Lärm - nach dem Laden.
func settle() -> void:
	is_down = true
	_is_falling = false
	_height = 0.0
	position += drift
	_show()


func _land() -> void:
	is_down = true
	_is_falling = false
	_height = 0.0
	_drift_left = drift_time
	_clock = 0.0
	_show()
	if floats:
		for spot in splash_spots:
			OneShotEffect.spawn(splash, global_position + spot, get_parent())
	else:
		OneShotEffect.spawn(crash, global_position, get_parent())
	EventBus.noise_made.emit(global_position, ViewSettings.tiles(impact_tiles), self)
	landed.emit()


# Im Wasser treibt sie noch ein Stück und wiegt sich dann auf den Wellen.
func _float(delta: float) -> void:
	if _drift_left > 0.0:
		var step := minf(delta, _drift_left)
		position += drift / drift_time * step
		_drift_left -= step
	if floats and _landed != null:
		var dip := 5.0 * exp(-_clock * 2.2) * cos(_clock * 9.0)
		_landed.position.y = roundf((sin(_clock * 1.9) * 0.6 + dip) * 2.0) * 0.5


func _show() -> void:
	if _hanging != null:
		_hanging.visible = not is_down
	if _landed != null:
		_landed.visible = is_down
	var hand := get_node_or_null("Landed/Interactable") as Interactable
	if hand != null:
		hand.enabled = is_down
	var body := get_node_or_null("Landed/Body/CollisionShape2D") as CollisionShape2D
	if body != null:
		body.set_deferred("disabled", not is_down)
	queue_redraw()


# Der Schatten zeigt, wo sie landet.
func _draw() -> void:
	if is_down:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, SHADOW_FLATNESS))
	draw_circle(Vector2.ZERO, shadow_radius, SHADOW_COLOR)
	draw_set_transform_matrix(Transform2D.IDENTITY)
