class_name BoulderStrike
extends Node2D
## BoulderStrike - der Aufschlag eines Felsbrockens tut weh, und man sieht vorher, wo (L2c).
##
## Hängt als Kind an einem Boulder. Sobald der losfliegt, liegt am Ziel ein roter Kreis, der sich
## füllt. Ist er voll, schlägt der Brocken ein: Wer dann mit den Füßen darin steht, nimmt
## Schaden und wird weggestoßen (Kind "Hitbox"). Danach verschwindet der Kreis.
## Der Schaden läuft wie bei jeder Waffe über Hitbox, Hurtbox und Health - auch später im
## Mehrspieler.
## Werte: data/world/boulder_strike.tres.
##
## Abschalten: Knoten löschen - der Brocken ist wieder nur Kulisse.

## Zeichenebene des Kreises: flach auf dem Boden.
const RING_Z_INDEX := -4
## So breit ist der Kreis im Bild, in Pixeln der Welt von der Mitte aus - danach richtet sich die Größe.
const PICTURE_RADIUS := 15.5
## Die halbe Breite der Trefferzone einer Figur: Um so viel ist die Hitbox kleiner als der Kreis.
const BODY_HALF := 5.0

## Werte-Datei.
@export var settings: BoulderStrikeSettings
## Die Bilder des Kreises, nebeneinander: Er füllt sich.
@export var ring_sheet: Texture2D
@export_range(1, 32) var ring_frames := 8

var _boulder: Boulder
var _flight := 1.0
var _clock := 0.0
# So lange trifft er noch; unter 0: noch nicht aufgeschlagen.
var _strike_left := -1.0

@onready var _hitbox := get_node_or_null("Hitbox") as Hitbox
@onready var _shape := get_node_or_null("Hitbox/CollisionShape2D") as CollisionShape2D


func _ready() -> void:
	if settings == null:
		push_warning("BoulderStrike: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = BoulderStrikeSettings.new()
	# Der Kreis bleibt am Ziel liegen, während der Brocken fliegt.
	top_level = true
	z_as_relative = false
	z_index = RING_Z_INDEX
	visible = false
	_build_hitbox()
	_boulder = get_parent() as Boulder
	if _boulder == null:
		push_warning("BoulderStrike %s: hängt an keinem Felsbrocken." % name)
		return
	_boulder.launched.connect(_on_launched)
	_boulder.landed.connect(_on_landed)


func _physics_process(delta: float) -> void:
	if not visible and _strike_left < 0.0:
		return
	_clock += delta
	if _strike_left < 0.0:
		queue_redraw()
		return
	_strike_left -= delta
	if _strike_left <= 0.0:
		queue_free()


func _on_launched(_from: Vector2, to: Vector2) -> void:
	global_position = to
	_flight = maxf(_boulder.settings.flight_time, 0.05) if _boulder.settings != null else 1.0
	_clock = 0.0
	visible = true
	queue_redraw()


# Der Brocken verschwindet gleich, der Aufschlag bleibt noch einen Augenblick.
func _on_landed(_at: Vector2) -> void:
	visible = false
	_strike_left = settings.strike_time
	var there := global_position
	reparent(_boulder.get_parent(), false)
	global_position = there
	if _hitbox != null:
		_hitbox.activate()


# Eine flache Fläche, so groß wie der Kreis ohne die halbe Breite einer Figur. Sie liegt so hoch
# wie die Körpermitte: Es zählt, wo die Füße stehen.
func _build_hitbox() -> void:
	if _hitbox == null or _shape == null:
		return
	_hitbox.damage = settings.damage
	_hitbox.knockback = settings.knockback
	_hitbox.knockback_time = settings.knockback_time
	var half := Vector2(maxf(settings.radius - BODY_HALF, 1.0), maxf(settings.radius * settings.flatness - BODY_HALF, 1.0))
	var points := PackedVector2Array()
	for index in 12:
		points.append(Vector2.from_angle(TAU * index / 12.0) * half)
	var shape := ConvexPolygonShape2D.new()
	shape.points = points
	_shape.shape = shape
	_shape.position = Vector2(0.0, -BODY_HALF)


func _draw() -> void:
	if ring_sheet == null or _strike_left >= 0.0:
		return
	var progress := clampf(_clock / _flight, 0.0, 1.0)
	var cell := Vector2(ring_sheet.get_width() / float(ring_frames), ring_sheet.get_height())
	var frame := mini(int(progress * ring_frames), ring_frames - 1)
	var size := cell * 0.5 * settings.radius / PICTURE_RADIUS
	draw_texture_rect_region(ring_sheet, Rect2(-size * 0.5, size), Rect2(Vector2(cell.x * frame, 0.0), cell))
