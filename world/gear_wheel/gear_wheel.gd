@tool
class_name GearWheel
extends Node2D
## GearWheel - ein großes Zahnrad, das flach liegt und sich dreht (L4c): Es trägt alles, was darauf
## steht, im Kreis mit.
##
## Sein Ort ist seine Mitte, radius sein Radius ohne die Zähne. Man läuft darauf wie auf festem
## Boden, nur dreht der sich. Über einem Abgrund (Pit) trägt es bis zum Rand; wer daneben tritt,
## fällt. Schräg von oben gesehen ist es ein Oval (FLATNESS).
##
## Ineinandergreifen: driver ist das Rad davor. Es dreht andersherum, und die Zähne laufen gleich
## schnell - kleine Räder drehen sich also schneller. Alle Räder einer Reihe hängen zusammen: Hält
## der Stun eins an (Kind "Stunnable"), stehen alle.
## Wohin es dreht, sagt clockwise beim ersten Rad einer Reihe. Ob und wohin es trägt, entscheidet
## nur es selbst - die eine Stelle für den Mehrspieler.
## Bild: ein Blatt mit frames Bildern in columns Spalten; zusammen drehen sie das Rad um
## picture_turn Grad weiter, dann sieht es wieder aus wie am Anfang.
## Werte: data/world/gear_wheel.tres.
##
## Abschalten: Knoten löschen - dort trägt nichts mehr; über einem Abgrund fällt man.

## Es dreht sich (is_on) oder steht.
signal state_changed(is_on: bool)

## So flach liegt es im Bild: Höhe durch Breite.
const FLATNESS := 0.72
## Zeichenebene: auf dem Boden, unter allem, was darauf steht.
const PICTURE_Z_INDEX := -7

## Werte-Datei.
@export var settings: GearWheelSettings
## Radius ohne die Zähne, in Pixeln.
@export_range(8.0, 400.0, 1.0) var radius := 48.0:
	set(value):
		radius = value
		_fit()
## Dreht es im Uhrzeigersinn? Gilt nur ohne driver.
@export var clockwise := true
## Das Rad, das es antreibt. Leer: Es läuft von selbst.
@export var driver: NodePath
## So weit ist es am Anfang gedreht, in Grad - damit die Zähne ineinandergreifen.
@export_range(-180.0, 180.0, 0.5) var start_angle := 0.0:
	set(value):
		start_angle = value
		_angle = deg_to_rad(value)
		_show()
@export_group("Bild")
@export var sheet: Texture2D:
	set(value):
		sheet = value
		_fit()
@export_range(1, 120) var frames := 30
@export_range(1, 60) var columns := 10
## So weit dreht sich das Rad über alle Bilder, in Grad.
@export_range(1.0, 360.0, 0.5) var picture_turn := 60.0
## Die Mitte des Rads im Bild, in Bildpunkten von links oben.
@export var picture_center := Vector2(120.0, 88.0)

## Dreht es sich gerade?
var is_on := true

var _angle := 0.0
# Runden je Sekunde, im Uhrzeigersinn über null.
var _speed := 0.0

@onready var _area := get_node_or_null("Area") as Area2D
@onready var _picture := get_node_or_null("Picture") as Sprite2D
@onready var _stunnable := get_node_or_null("Stunnable") as Stunnable


func _ready() -> void:
	_angle = deg_to_rad(start_angle)
	_fit()
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	if settings == null:
		push_warning("GearWheel %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = GearWheelSettings.new()
	add_to_group(Pit.BRIDGES)
	_check_driver.call_deferred()
	_speed = _wanted_speed()


func _physics_process(delta: float) -> void:
	var is_still := is_train_still()
	# Ein Blitz hält sofort an, danach läuft es langsam wieder an.
	_speed = 0.0 if is_still else move_toward(_speed, _wanted_speed(), settings.acceleration * delta)
	if is_on == is_still:
		is_on = not is_still
		state_changed.emit(is_on)
	if is_zero_approx(_speed):
		return
	var step := _speed * TAU * delta
	_angle = wrapf(_angle + step, -PI, PI)
	_show()
	if _area == null:
		return
	for body in _area.get_overlapping_bodies():
		var walker := body as CharacterBody2D
		if walker != null and carries(walker.global_position + Pit.FEET):
			_carry(walker, step)


## Trägt es an diesem Ort der Welt?
func carries(point: Vector2) -> bool:
	var margin := settings.rim if settings != null else 0.0
	return to_plane(point).length() <= radius + margin


## Der Ort auf dem Rad, von oben gesehen und von der Mitte aus.
func to_plane(point: Vector2) -> Vector2:
	var off := point - global_position
	return Vector2(off.x, off.y / FLATNESS)


## Das Gegenstück: der Ort in der Welt.
func from_plane(place: Vector2) -> Vector2:
	return global_position + Vector2(place.x, place.y * FLATNESS)


## So schnell dreht es sich gerade, in Grad je Sekunde; im Uhrzeigersinn über null.
func get_turn_speed() -> float:
	return _speed * 360.0


## Hält gerade ein Stun die ganze Reihe an?
func is_train_still() -> bool:
	var first := _first()
	for node in get_tree().get_nodes_in_group(Pit.BRIDGES):
		var wheel := node as GearWheel
		if wheel != null and wheel._is_stunned() and wheel._first() == first:
			return true
	return false


func _is_stunned() -> bool:
	return is_instance_valid(_stunnable) and _stunnable.is_stunned()


func _carry(body: CharacterBody2D, step: float) -> void:
	if body.get("is_dead") == true or body.is_queued_for_deletion() or not body.can_process():
		return
	var feet := body.global_position + Pit.FEET
	var motion := from_plane(to_plane(feet).rotated(step)) - feet
	var hit := body.move_and_collide(motion)
	if hit != null:
		body.move_and_collide(hit.get_remainder().slide(hit.get_normal()))


func _check_driver() -> void:
	if not driver.is_empty() and _driver_wheel() == null:
		push_warning("GearWheel %s: Das Rad davor (%s) fehlt - es läuft allein." % [name, driver])


# Das Rad, das die Reihe antreibt.
func _first() -> GearWheel:
	var wheel := self
	for _step in 32:
		var before := wheel._driver_wheel()
		if before == null:
			break
		wheel = before
	return wheel


func _driver_wheel() -> GearWheel:
	return get_node_or_null(driver) as GearWheel if not driver.is_empty() else null


# Runden je Sekunde: Der Rand läuft überall gleich schnell, jedes Rad dreht gegen das davor.
func _wanted_speed() -> float:
	var turn := 1.0 / maxf(settings.turn_time, 0.1) * settings.reference_radius / maxf(radius, 1.0)
	var wheel := self
	var turned := false
	for _step in 32:
		var before := wheel._driver_wheel()
		if before == null:
			break
		wheel = before
		turned = not turned
	return turn if wheel.clockwise != turned else -turn


# --- Bild und Fläche ------------------------------------------------------------------------------
func _fit() -> void:
	if not is_node_ready():
		return
	var holder := get_node_or_null("Area/CollisionShape2D") as CollisionShape2D
	if holder != null:
		var points := PackedVector2Array()
		for index in 16:
			points.append(Vector2.from_angle(TAU * index / 16.0) * (radius + 8.0) * Vector2(1.0, FLATNESS))
		var shape := ConvexPolygonShape2D.new()
		shape.points = points
		holder.shape = shape
	if _picture != null:
		_picture.texture = sheet
		_picture.centered = false
		_picture.region_enabled = true
		_picture.z_index = PICTURE_Z_INDEX
		_picture.offset = -picture_center
	_show()


func _show() -> void:
	if _picture == null or sheet == null:
		return
	var period := deg_to_rad(maxf(picture_turn, 1.0))
	var index := int(fposmod(_angle, period) / period * frames) % maxi(frames, 1)
	var cell := Vector2(sheet.get_width() / float(maxi(columns, 1)), sheet.get_height() / float(ceili(frames / float(maxi(columns, 1)))))
	_picture.region_rect = Rect2(Vector2(index % columns, floori(index / float(columns))) * cell, cell)
