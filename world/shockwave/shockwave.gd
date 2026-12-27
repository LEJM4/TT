class_name Shockwave
extends Node2D
## Shockwave - eine Welle, die ringsum über den Boden läuft (L2c): Der Zyklop stampft auf.
##
## burst() lässt sie los. Ihr Ring wächst von start_radius auf end_radius; über wen er läuft, der
## nimmt einmal Schaden und wird weggestoßen. Wer weit genug weg steht, dem geschieht nichts,
## und mit einem Dash kommt man hindurch - dabei ist man unverwundbar. Innerhalb des Rings ist
## man wieder sicher. Getroffen wird, wo die Füße stehen.
## Ob es weh tut, entscheiden Hurtbox und Health der Figur - auch später im Mehrspieler.
## Werte: data/world/stomp_wave.tres.
##
## Abschalten: Knoten löschen - es staubt nicht einmal.

## Sie ist losgelaufen.
signal started
## Sie ist verebbt.
signal finished

## So weit unter der Mitte einer Figur sind ihre Füße, in Pixeln.
const FEET := Vector2(0.0, 5.0)
## Zeichenebene: flach auf dem Boden.
const WAVE_Z_INDEX := -3

## Werte-Datei.
@export var settings: ShockwaveSettings
## Die Bilder der Welle, nebeneinander.
@export var sheet: Texture2D
@export_range(1, 32) var frames := 8

var _clock := -1.0
# Wen sie schon getroffen hat.
var _hit: Array[Node2D] = []


func _ready() -> void:
	if settings == null:
		push_warning("Shockwave: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = ShockwaveSettings.new()
	z_as_relative = false
	z_index = WAVE_Z_INDEX


func _physics_process(delta: float) -> void:
	if not is_running():
		return
	_clock += delta
	if _clock >= settings.time:
		_clock = -1.0
		queue_redraw()
		finished.emit()
		return
	_strike()
	queue_redraw()


## Läuft sie gerade?
func is_running() -> bool:
	return _clock >= 0.0


## Lässt sie von hier loslaufen.
func burst() -> void:
	_clock = 0.0
	_hit.clear()
	queue_redraw()
	started.emit()


## Halbe Breite des Rings gerade jetzt, in Pixeln.
func get_radius() -> float:
	return lerpf(settings.start_radius, settings.end_radius, clampf(_clock / maxf(settings.time, 0.01), 0.0, 1.0))


func _strike() -> void:
	var radius := get_radius()
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player == null or _hit.has(player):
			continue
		var way := player.global_position + FEET - global_position
		var distance := Vector2(way.x, way.y / settings.flatness).length()
		# Beim Loslaufen trifft sie auch, wer ganz nah steht.
		var inner := 0.0 if radius <= settings.start_radius + settings.band * 0.5 else radius - settings.band
		if distance > radius or distance < inner:
			continue
		var hurtbox := player.get_node_or_null("Hurtbox") as Hurtbox
		var direction := way.normalized() if way.length() > 0.5 else Vector2.DOWN
		if hurtbox != null and hurtbox.receive_hit(settings.damage, direction, direction * settings.knockback, settings.knockback_time):
			_hit.append(player)


func _draw() -> void:
	if sheet == null or not is_running():
		return
	var cell := Vector2(sheet.get_width() / float(frames), sheet.get_height())
	var frame := mini(int(_clock / maxf(settings.time, 0.01) * frames), frames - 1)
	# Im Bild ist der Ring am Ende 56 Pixel der Welt weit.
	var size := cell * 0.5 * settings.end_radius / 56.0
	draw_texture_rect_region(sheet, Rect2(-size * 0.5, size), Rect2(Vector2(cell.x * frame, 0.0), cell))
