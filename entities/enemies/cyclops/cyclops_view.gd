class_name CyclopsView
extends Node2D
## CyclopsView - zeigt den Zyklopen aus Teilen (L2c): Körper, Gesicht, Pupille, dazu der Brocken in
## seinen Händen und später das Einglas.
##
## Er liest nur zu: Zustand und Blick kommen vom Zyklopen, seinem Elternknoten. Blickt der nach
## unten, zeigt er ihn von vorn, nach links und rechts von der Seite, nach oben von hinten - dort
## sieht man kein Auge. Die Pupille folgt seinem Blick (Cyclops.gaze).
## Bei jedem Treffer, der wirkt, lacht er kurz. Mit wear_glass trägt er die Brille; shake() lässt
## ihn den Kopf schütteln; act() zeigt für kurze Szenen eine Haltung und ein Gesicht.
## Blatt "body": oben von vorn, darunter von hinten, je 19 Haltungen. Blatt "face": oben von vorn,
## darunter von der Seite.
##
## Abschalten: Knoten löschen - er kämpft unsichtbar.

enum Pose { STAND, WALK, LIFT, THROW, SIT, LEG_UP, LEG_DOWN }
enum Face { SQUINT, SHUT, WIDE, LAUGH, SPIN_A, SPIN_B, GLASS, GLASS_HAPPY, ANGRY }
enum Seen { FRONT, LEFT, RIGHT, BACK }

## Erstes Bild und Zahl der Bilder je Haltung, in der Reihenfolge von Pose.
const FRAMES: Array[Vector2i] = [Vector2i(0, 5), Vector2i(5, 6), Vector2i(11, 2), Vector2i(13, 2), Vector2i(15, 2), Vector2i(17, 1), Vector2i(18, 1)]
## Bilder pro Sekunde je Haltung.
const RATES: Array[float] = [5.0, 9.0, 3.0, 8.0, 3.0, 1.0, 1.0]
## Mitte des Auges in jedem Körperbild, in Bildpunkten.
const EYES: Array[Vector2] = [Vector2(49, 54), Vector2(49, 54), Vector2(49, 56), Vector2(49, 56), Vector2(49, 56), Vector2(49, 54), Vector2(49, 49), Vector2(49, 48), Vector2(49, 54), Vector2(49, 49), Vector2(49, 48), Vector2(49, 54), Vector2(49, 56), Vector2(45, 43), Vector2(45, 43), Vector2(49, 62), Vector2(49, 64), Vector2(49, 49), Vector2(49, 60)]
const BODY_CELL := Vector2(100, 100)
const FACE_CELL := Vector2(80, 80)
## Mitte des Auges im Blatt der Gesichter.
const FACE_EYE := Vector2(40, 36)
const IRIS_CELL := Vector2(24, 24)
## Seine Füße im Körperbild.
const FEET := Vector2(49, 85)
## Von der Seite liegt das Auge so weit links, in Bildpunkten.
const SIDE_SHIFT := -15.0
## Das aufgerissene Auge sitzt so viel höher.
const WIDE_RISE := -4.0
const SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.26)

@export_group("Bilder")
@export var body_sheet: Texture2D
@export var face_sheet: Texture2D
## Pupille: links für das offene Auge, rechts für das hinter Glas; oben von vorn, unten von der Seite.
@export var iris_sheet: Texture2D
## Lichtstreifen auf dem Glas: oben von vorn, unten von der Seite.
@export var shine_sheet: Texture2D
@export var boulder_picture: Texture2D
@export_group("Bewegung")
## So lange lacht er nach einem Treffer, in Sekunden.
@export_range(0.0, 3.0, 0.05) var laugh_time := 0.32
## So lange schüttelt er den Kopf, in Sekunden.
@export_range(0.0, 3.0, 0.05) var shake_time := 0.9

## Trägt er die Brille?
var wear_glass := false

var _cyclops: Cyclops
var _clock := 0.0
var _laugh_left := 0.0
var _shake_left := 0.0
var _blink_wait := 2.0
# Haltung und Gesicht für eine kurze Szene; -1: wie es sein Zustand sagt.
var _act_pose := -1
var _act_face := -1
var _pose := Pose.STAND


func _ready() -> void:
	_cyclops = get_parent() as Cyclops
	if _cyclops == null:
		push_warning("CyclopsView: hängt an keinem Zyklopen.")
		set_process(false)
		return
	_cyclops.tickled.connect(func(_amount: float) -> void: _laugh_left = laugh_time)


func _process(delta: float) -> void:
	_clock += delta
	_laugh_left = maxf(_laugh_left - delta, 0.0)
	_shake_left = maxf(_shake_left - delta, 0.0)
	_blink_wait -= delta
	if _blink_wait < -0.14:
		_blink_wait = randf_range(1.6, 4.0)
	queue_redraw()


## Zeigt für eine kurze Szene diese Haltung und dieses Gesicht; -1: wieder wie von selbst.
func act(pose := -1, face := -1) -> void:
	_act_pose = pose
	_act_face = face


## Schüttelt den Kopf.
func shake() -> void:
	_shake_left = shake_time


func is_shaking() -> bool:
	return _shake_left > 0.0


func _draw() -> void:
	if _cyclops == null or body_sheet == null:
		return
	var pose := _pick_pose()
	if pose != _pose:
		_pose = pose
		_clock = 0.0
	var side := _pick_side()
	var frames := FRAMES[pose]
	var step := int(_clock * RATES[pose])
	# Gehen und Stehen laufen im Kreis, der Wurf bleibt auf dem letzten Bild.
	var frame := frames.x + (mini(step, frames.y - 1) if pose == Pose.THROW else step % frames.y)
	_draw_shadow()
	var mirror := side == Seen.RIGHT or (pose == Pose.THROW and _cyclops.facing.x > 0.0)
	var wobble := roundf(sin(_clock * 46.0)) if _laugh_left > 0.0 else 0.0
	if _shake_left > 0.0:
		wobble = roundf(sin(_clock * 30.0) * 2.0)
		mirror = fmod(_clock, 0.22) < 0.11
	draw_set_transform(Vector2(wobble, 0.0), 0.0, Vector2(-0.5 if mirror else 0.5, 0.5))
	draw_texture_rect_region(body_sheet, Rect2(-FEET, BODY_CELL), Rect2(Vector2(BODY_CELL.x * frame, BODY_CELL.y if side == Seen.BACK else 0.0), BODY_CELL))
	if side != Seen.BACK:
		_draw_face(frame, side, mirror)
	if pose == Pose.LIFT and boulder_picture != null and _act_pose < 0:
		var size := boulder_picture.get_size()
		draw_texture(boulder_picture, EYES[frame] - FEET + Vector2(-size.x * 0.5, -96.0))
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_face(frame: int, side: Seen, mirror: bool) -> void:
	var face := _pick_face()
	var row := 0.0 if side == Seen.FRONT and _shake_left <= 0.0 else 1.0
	var eye := EYES[frame] - FEET + Vector2(SIDE_SHIFT * row, 0.0)
	draw_texture_rect_region(face_sheet, Rect2(eye - FACE_EYE, FACE_CELL), Rect2(Vector2(FACE_CELL.x * face, FACE_CELL.y * row), FACE_CELL))
	if (face != Face.WIDE and face != Face.GLASS) or iris_sheet == null:
		return
	# Die Pupille wandert ein Stück in Blickrichtung.
	var way := _cyclops.gaze - _cyclops.global_position + Vector2(0.0, 20.0)
	way = way.normalized() * clampf(way.length() / 40.0, 0.0, 1.0)
	if mirror:
		way.x = -way.x
	var reach := Vector2(5.0 * (1.0 - 0.45 * row), 4.5)
	var rise := WIDE_RISE if face == Face.WIDE else 0.0
	var center := (eye + way * reach + Vector2(0.0, rise)).round()
	draw_texture_rect_region(iris_sheet, Rect2(center - IRIS_CELL * 0.5, IRIS_CELL), Rect2(Vector2(IRIS_CELL.x if face == Face.GLASS else 0.0, IRIS_CELL.y * row), IRIS_CELL))
	if face == Face.GLASS and shine_sheet != null:
		draw_texture_rect_region(shine_sheet, Rect2(eye - FACE_EYE, FACE_CELL), Rect2(Vector2(0.0, FACE_CELL.y * row), FACE_CELL))


# Schatten unter den Füßen, breiter als bei kleineren Leuten.
func _draw_shadow() -> void:
	draw_set_transform(Vector2(0.0, -1.0), 0.0, Vector2(1.0, 0.36))
	draw_circle(Vector2.ZERO, 20.0, SHADOW_COLOR)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _pick_pose() -> Pose:
	if _act_pose >= 0:
		return _act_pose as Pose
	var brain := _cyclops.brain
	match brain.current_name if brain != null else &"":
		&"Hurl":
			return Pose.LIFT if brain.current.get("phase") == 0 else Pose.THROW
		&"Dizzy":
			return Pose.SIT
		&"Stomp":
			return Pose.LEG_DOWN if brain.current.get("is_down") == true else Pose.LEG_UP
	return Pose.WALK if _cyclops.velocity.length() > 4.0 else Pose.STAND


func _pick_face() -> Face:
	if _act_face >= 0:
		return _act_face as Face
	if _shake_left > 0.0:
		return Face.GLASS if wear_glass else Face.ANGRY
	if wear_glass:
		return Face.GLASS_HAPPY if _blink_wait < 0.0 else Face.GLASS
	if _laugh_left > 0.0:
		return Face.LAUGH
	var brain := _cyclops.brain
	match brain.current_name if brain != null else &"":
		&"Look":
			return Face.WIDE
		&"Dizzy":
			return Face.SPIN_A if fmod(_clock, 0.4) < 0.2 else Face.SPIN_B
		&"Stomp":
			return Face.ANGRY
		&"Hurl":
			return Face.SQUINT if brain.current.get("phase") == 0 else Face.ANGRY
	return Face.SHUT if _blink_wait < 0.0 else Face.SQUINT


func _pick_side() -> Seen:
	if _pose == Pose.THROW or _pose == Pose.SIT or _act_pose >= 0:
		return Seen.FRONT
	var way := _cyclops.facing
	if absf(way.x) > absf(way.y) * 1.15:
		return Seen.LEFT if way.x < 0.0 else Seen.RIGHT
	return Seen.BACK if way.y < 0.0 else Seen.FRONT
