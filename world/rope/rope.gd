class_name Rope
extends Node2D
## Rope - ein Seil, an dem etwas hängt (L2c), etwa das Boot des Händlers am Kran.
##
## Ein Treffer mit mindestens cut_damage schneidet es durch: Ein Kunai schafft das, ein Shuriken
## lässt es nur schaukeln. Dann fällt die Last (cargo, eine HangingLoad), und ein kurzes Stück
## Seil baumelt weiter. Das Seil meldet cut und state_changed - ein Kind MissionCue sagt es
## einer Mission, ein SwitchCue einer Tür, und Persistent merkt es sich.
## Ort: oben, wo es befestigt ist. Es reicht bis zum Griff der Last.
## Ob es reißt, entscheidet nur strike() - auch später im Mehrspieler.
##
## Abschalten: Knoten löschen - die Last hängt von allein.

## Etwas hat das Seil getroffen, ohne es zu schneiden.
signal struck(damage: float)
## Es ist durch.
signal cut
## Für SwitchCue und Persistent: is_on heißt durchgeschnitten.
signal state_changed(is_on: bool)

## So stark dämpft die Luft das Schaukeln, pro Sekunde.
const DAMPING := 1.1
## So schnell schaukelt es, in Schwingungen pro Sekunde.
const SWING_RATE := 0.9
## Länge des Rests nach dem Schnitt, in Pixeln.
const STUB := 7.0

## Was daran hängt.
@export var cargo: HangingLoad
## So stark muss ein Treffer sein, damit es reißt. Shuriken 6, Kunai 15.
@export_range(0.0, 200.0, 1.0) var cut_damage := 10.0
## So weit schlägt es nach einem Treffer aus, in Pixeln am unteren Ende.
@export_range(0.0, 60.0, 0.5) var swing := 5.0
## Ein Stück Seil, senkrecht aneinandergesetzt; 2 Bildpunkte je Pixel der Welt.
@export var picture: Texture2D

## Ist es durch?
var is_on := false

var _amount := 0.0
var _clock := 0.0


func _ready() -> void:
	if cargo == null:
		push_warning("Rope %s: es hängt nichts daran." % name)
		return
	_fit_hurtbox.call_deferred()


func _process(delta: float) -> void:
	_clock += delta
	_amount = move_toward(_amount * exp(-DAMPING * delta), 0.0, 0.05 * delta)
	if cargo != null and not is_on:
		cargo.sway = get_sway()
	queue_redraw()


## Ein Treffer; liefert, ob er etwas bewirkt hat.
func strike(damage: float, direction: Vector2) -> bool:
	if is_on:
		return false
	if damage >= cut_damage:
		_cut()
		return true
	_amount = swing
	_clock = 0.0 if direction.x >= 0.0 else 0.5 / SWING_RATE
	struck.emit(damage)
	return true


## So weit ist das untere Ende gerade ausgelenkt, in Pixeln.
func get_sway() -> float:
	return sin(_clock * TAU * SWING_RATE) * _amount


## Zustand für den Spielstand.
func get_saved_state() -> Dictionary:
	return {"cut": true} if is_on else {}


## Stellt ihn her - ohne Fall und Platschen.
func apply_saved_state(data: Dictionary) -> void:
	if data.get("cut") != true:
		return
	is_on = true
	_close_hurtbox()
	if cargo != null:
		cargo.settle()
	state_changed.emit(true)


func _cut() -> void:
	is_on = true
	_amount = 2.5
	_clock = 0.0
	_close_hurtbox()
	if cargo != null:
		cargo.fall()
	cut.emit()
	state_changed.emit(true)


# Zu treffen ist es auf ganzer Länge, vom Arm bis zum Griff der Last.
func _fit_hurtbox() -> void:
	var shape := get_node_or_null("Hurtbox/CollisionShape2D") as CollisionShape2D
	if shape == null or is_on:
		return
	var length := maxf(cargo.get_grip().y - global_position.y, 6.0)
	var box := RectangleShape2D.new()
	box.size = Vector2(9.0, length)
	shape.shape = box
	(get_node("Hurtbox") as Node2D).position = Vector2(0.0, length * 0.5)


func _close_hurtbox() -> void:
	var hurtbox := get_node_or_null("Hurtbox") as Hurtbox
	if hurtbox != null:
		hurtbox.set_deferred("monitorable", false)


func _draw() -> void:
	var end := Vector2(get_sway() * 0.6, STUB)
	if not is_on:
		end = cargo.get_grip() - global_position if cargo != null else Vector2(0.0, 24.0)
	var length := end.length()
	if picture == null or length < 1.0:
		return
	var size := picture.get_size() * 0.5
	draw_set_transform(Vector2.ZERO, end.angle() - PI * 0.5, Vector2.ONE)
	var done := 0.0
	while done < length:
		var part := minf(size.y, length - done)
		draw_texture_rect_region(picture, Rect2(-size.x * 0.5, done, size.x, part), Rect2(0.0, 0.0, picture.get_width(), part * 2.0))
		done += part
	draw_set_transform_matrix(Transform2D.IDENTITY)
