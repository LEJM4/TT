class_name Pendulum
extends Node2D
## Pendulum - ein schweres Pendel, das quer über einen Steg schwingt (L4c).
##
## Sein Ort ist die Mitte seines Wegs, am Boden. Es schwingt nach links und rechts; an den Enden
## ist es langsam und der Weg frei, in der Mitte ist es schnell. Wen es trifft, den schubst es in
## Schwungrichtung - über einem Abgrund also hinunter.
## Der Stun hält es an, wo es gerade ist (Kind "Stunnable"). Mit dem Dash kommt man hindurch.
## Mehrere hintereinander gehen mit start_share versetzt: 0,5 schwingt genau andersherum.
## Der Kopf (Kind "Bob") wandert über den Boden und trägt Bild, Stange und Hitbox: So steht er
## richtig vor oder hinter einer Figur.
## Wer durch es in einen Abgrund (Pit) fällt, steht danach wieder vor dem Pendel, nicht darunter:
## threatens() sagt, wo es hinreicht.
## Wen es trifft, entscheidet nur es - auch später im Mehrspieler.
## Werte: data/world/pendulum.tres.
##
## Abschalten: Knoten löschen - der Steg ist frei.

## Werte-Datei.
@export var settings: PendulumSettings
## So weit im Schwung beginnt es: 0 in der Mitte nach rechts, 0,25 ganz rechts, 0,5 in der Mitte nach links.
@export_range(0.0, 1.0, 0.01) var start_share := 0.0
## So weit vor und hinter seinem Weg ist es gefährlich, in Pixeln.
@export_range(0.0, 64.0, 1.0) var danger_depth := 18.0
## Farben der Stange: Rand, Licht, Schatten.
@export var rod_colors: PackedColorArray = [Color(0.08, 0.1, 0.1), Color(0.78, 0.6, 0.34), Color(0.5, 0.33, 0.2)]

var _clock := 0.0

@onready var _bob := get_node_or_null("Bob") as Node2D
@onready var _picture := get_node_or_null("Bob/Picture") as Node2D
@onready var _rod := get_node_or_null("Bob/Rod") as Node2D
@onready var _shadow := get_node_or_null("Bob/Shadow") as CanvasItem
@onready var _hitbox := get_node_or_null("Bob/Hitbox") as Hitbox
@onready var _stunnable := get_node_or_null("Bob/Stunnable") as Stunnable


func _ready() -> void:
	if settings == null:
		push_warning("Pendulum %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = PendulumSettings.new()
	add_to_group(Pit.DANGERS)
	_clock = start_share * settings.swing_time
	if _hitbox != null:
		_hitbox.damage = settings.damage
		_hitbox.knockback = settings.push
		_hitbox.knockback_time = settings.push_time
		_hitbox.activate()
	if _rod != null:
		_rod.draw.connect(_draw_rod)
	_place()


func _physics_process(delta: float) -> void:
	if is_still():
		return
	_clock = fposmod(_clock + delta, settings.swing_time)
	_place()


## Hält der Stun es gerade an?
func is_still() -> bool:
	return is_instance_valid(_stunnable) and _stunnable.is_stunned()


## Wo es gerade ist: von der Mitte aus, nach rechts über null, in Pixeln.
func get_offset() -> float:
	return offset_after(0.0)


## Wo es in so vielen Sekunden ist, wenn niemand es anhält.
func offset_after(seconds: float) -> float:
	return settings.reach * sin((_clock + seconds) / settings.swing_time * TAU)


## Dorthin schwingt es gerade: 1 nach rechts, -1 nach links.
func get_heading() -> float:
	return 1.0 if cos(_clock / settings.swing_time * TAU) >= 0.0 else -1.0


## Reicht es an diesen Ort heran?
func threatens(point: Vector2) -> bool:
	var off := point - global_position
	return absf(off.y) <= danger_depth and absf(off.x) <= settings.reach + danger_depth


# So hoch ist es über dem Boden: Am Ende des Schwungs hebt die Stange es an.
func _height(off: float) -> float:
	var lean := asin(clampf(off / maxf(settings.rod, 1.0), -0.95, 0.95))
	return settings.clearance + settings.rod * (1.0 - cos(lean))


func _place() -> void:
	if _bob == null:
		return
	var off := get_offset()
	_bob.position = Vector2(off, 0.0)
	var height := _height(off)
	if _picture != null:
		_picture.position = Vector2(0.0, -height)
	if _rod != null:
		_rod.position = Vector2(0.0, -height)
		_rod.queue_redraw()
	if _shadow != null:
		_shadow.modulate.a = lerpf(1.0, 0.45, clampf(height / 24.0, 0.0, 1.0))
	if _hitbox != null:
		_hitbox.push_direction = Vector2(get_heading(), 0.0)


# Die Stange vom Kopf hinauf zu ihrem Lager.
func _draw_rod() -> void:
	var off := get_offset()
	var top := Vector2(-off, -settings.rod * cos(asin(clampf(off / maxf(settings.rod, 1.0), -0.95, 0.95))))
	var side := top.orthogonal().normalized()
	_rod.draw_line(Vector2.ZERO, top, rod_colors[0], 4.0)
	_rod.draw_line(-side * 0.5, top - side * 0.5, rod_colors[1], 1.5)
	_rod.draw_line(side * 1.0, top + side * 1.0, rod_colors[2], 1.0)
