extends Node2D
## TimeSpace - der Zeitraum, durch den die Kapsel fliegt (Z): hinter dem Raum zieht langsam
## Nebel vorbei, Sterne fliegen von der Mitte nach außen.
##
## Benutzung: time_space.tscn in die Mitte des Raums setzen. Das Bild im Kind "Nebula" lässt
## sich kacheln; es wandert um drift Pixel je Sekunde. Die Sterne malt das Skript selbst.
## Liegt ganz unten (z_index -30) und leuchtet von selbst - es wird mit dem Raum nicht dunkler.
## Rein fürs Auge.
##
## Abschalten: Knoten löschen - um die Kapsel ist es dann einfarbig.

## Lücke zwischen zwei Bildern der Sterne in Sekunden - langsamer reicht, das spart Zeit.
const STEP := 1.0 / 30.0

## So weit fliegen die Sterne von der Mitte weg, in Pixeln.
@export var radius := 340.0
## So viele Sterne sind unterwegs.
@export_range(0, 400) var star_count := 110
## So viele Sekunden braucht ein Stern von innen nach außen.
@export var flight_time := 14.0
## So wandert der Nebel, in Pixeln je Sekunde.
@export var drift := Vector2(-3.0, 1.5)
## Farben der Sterne.
@export var colors := PackedColorArray([
	Color(0.55, 0.62, 0.9), Color(0.75, 0.85, 1.0), Color(0.45, 0.85, 0.95), Color(0.66, 0.5, 0.92),
])

var _time := 0.0
var _left := 0.0
# Je Stern: Winkel, Beginn seines Flugs (0 bis 1) und Farbe.
var _angles := PackedFloat32Array()
var _starts := PackedFloat32Array()

@onready var _nebula := get_node_or_null("Nebula") as Sprite2D


func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7
	for i in star_count:
		_angles.append(random.randf() * TAU)
		_starts.append(random.randf())


func _process(delta: float) -> void:
	_time += delta
	_left -= delta
	if _left > 0.0:
		return
	_left = STEP
	if _nebula != null:
		_nebula.region_rect.position = (drift * _time / _nebula.scale).round()
	queue_redraw()


func _draw() -> void:
	if colors.is_empty() or flight_time <= 0.0:
		return
	for i in _angles.size():
		var way := fposmod(_starts[i] + _time / flight_time, 1.0)
		var direction := Vector2.from_angle(_angles[i])
		# Weit draußen sind sie schneller und länger - so entsteht Tiefe.
		var at := (direction * radius * way * way * 2.0).round() * 0.5
		var length := 1.0 + 5.0 * way
		var color := colors[i % colors.size()]
		color.a = clampf(way * 3.0, 0.0, 0.9)
		draw_line(at, at + (direction * length * 2.0).round() * 0.5, color, 1.0)
