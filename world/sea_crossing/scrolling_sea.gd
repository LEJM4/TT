class_name ScrollingSea
extends Node2D
## ScrollingSea - ein Meer, das vorbeizieht (L2c): So fährt ein Boot, ohne sich zu bewegen.
##
## Er malt zwei kachelbare Bilder über die Fläche area: das Wasser (sea) und Schaumstreifen
## (streaks), die etwas schneller ziehen. speed sagt, wie schnell und wohin; SeaCrossing setzt
## es, sobald das Boot ablegt.
##
## Abschalten: Knoten löschen - unter dem Boot ist es dann leer.

## Das Wasser; 2 Bildpunkte je Pixel der Welt.
@export var sea: Texture2D
## Schaumstreifen darüber. Leer: keine.
@export var streaks: Texture2D
## Fläche, die es bedeckt, von diesem Knoten aus.
@export var area := Rect2(-260.0, -180.0, 520.0, 360.0)
## So schnell zieht es, in Pixeln der Welt pro Sekunde. Minus x: nach links, das Boot fährt nach rechts.
@export var speed := Vector2.ZERO
## So viel schneller ziehen die Streifen.
@export_range(0.0, 5.0, 0.05) var streak_factor := 1.35

var _way := Vector2.ZERO
var _streak_way := Vector2.ZERO


func _ready() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED


func _process(delta: float) -> void:
	if speed == Vector2.ZERO:
		return
	_way += speed * delta
	_streak_way += speed * streak_factor * delta
	queue_redraw()


func _draw() -> void:
	if sea != null:
		draw_texture_rect_region(sea, area, Rect2(-(_way * 2.0).round(), area.size * 2.0))
	if streaks != null:
		draw_texture_rect_region(streaks, area, Rect2(-(_streak_way * 2.0).round(), area.size * 2.0))
