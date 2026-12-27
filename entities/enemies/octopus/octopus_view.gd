extends Node2D
## OctopusView - zeigt den Tintenfisch im Wasser (L2c): Blasen, Auftauchen, Wellenring, Zielen.
##
## Er liest nur zu: Phase und Blickrichtung kommen vom Octopus, seinem Elternknoten. Unter der
## Wasserlinie ist er abgeschnitten; beim Zielen bläht er sich auf.
## Blatt: vier Spalten - unten, oben, links, rechts -, vier Zeilen Bewegung.
##
## Abschalten: Knoten löschen - er spuckt unsichtbar.

const CELL := Vector2(32, 32)
## Spalten für unten, oben, links, rechts.
const COLUMNS := {Vector2.DOWN: 0, Vector2.UP: 1, Vector2.LEFT: 2, Vector2.RIGHT: 3}
## So viele Bildpunkte bleiben immer unter Wasser.
const UNDER := 7.0
const RIPPLE_CELL := Vector2(72, 32)
const RIPPLE_FRAMES := 6
const BUBBLE_CELL := Vector2(40, 28)
const BUBBLE_FRAMES := 4

@export var sheet: Texture2D
@export var ripple_sheet: Texture2D
@export var bubble_sheet: Texture2D

var _clock := 0.0
var _octopus: Octopus


func _ready() -> void:
	_octopus = get_parent() as Octopus
	if _octopus == null:
		push_warning("OctopusView: hängt an keinem Tintenfisch.")
		set_process(false)
		return
	_clock = randf() * 3.0


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func _draw() -> void:
	if _octopus == null or _octopus.is_dead:
		return
	if _octopus.phase == Octopus.Phase.BUBBLES and bubble_sheet != null:
		_draw_cell(bubble_sheet, BUBBLE_CELL, int(_clock * 8.0) % BUBBLE_FRAMES, Vector2(0.0, -2.0))
		return
	var rise := _octopus.get_rise()
	if rise <= 0.0 or sheet == null:
		return
	if ripple_sheet != null:
		_draw_cell(ripple_sheet, RIPPLE_CELL, int(_clock * 5.0) % RIPPLE_FRAMES, Vector2(0.0, 1.0))
	var row := int(_clock * 5.0) % 4
	var column: int = COLUMNS[_side()]
	var shown := roundf((CELL.y - UNDER) * rise)
	# Beim Zielen holt er Luft: breiter und höher, bis er spuckt.
	var swell := 1.0 + 0.22 * _octopus.get_aim()
	var bob := roundf(sin(_clock * 3.0)) * 0.5
	var size := Vector2(CELL.x * swell, shown * swell) * 0.5
	draw_texture_rect_region(sheet, Rect2(Vector2(-size.x * 0.5, 3.0 + bob - size.y), size), Rect2(Vector2(CELL.x * column, CELL.y * row), Vector2(CELL.x, shown)))


func _draw_cell(picture: Texture2D, cell: Vector2, frame: int, at: Vector2) -> void:
	draw_texture_rect_region(picture, Rect2(at - cell * 0.25, cell * 0.5), Rect2(Vector2(cell.x * frame, 0.0), cell))


func _side() -> Vector2:
	var way := _octopus.facing
	if absf(way.x) > absf(way.y):
		return Vector2.LEFT if way.x < 0.0 else Vector2.RIGHT
	return Vector2.UP if way.y < 0.0 else Vector2.DOWN
