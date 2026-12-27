@tool
class_name ClockDial
extends Node2D
## ClockDial - ein großes Zifferblatt am Boden (L4c): zwölf Felder, die aufleuchten und einschlagen.
##
## Sein Ort ist die Mitte. Feld 0 ist die Zwölf, 1 die Eins und so weiter im Uhrzeigersinn; jedes
## reicht wie ein Stück Torte von innen bis an den Rand (radius).
## light(field, warn_time) lässt eins aufleuchten: Vom Rand her füllt es sich mit Licht, und ist
## es voll, schlägt es dort ein - auch mehrere zugleich oder nacheinander (delay). Wer mit den Füßen
## darin steht, nimmt Schaden. cancel() löscht alles, etwa wenn der Taktgeber stillsteht.
## Wen es trifft, sagen seine zwölf Hitboxen; der Schaden läuft wie bei jeder Waffe über Hurtbox
## und Health - auch später im Mehrspieler.
## Bild: lit_picture ist das ganze Blatt, hell erleuchtet; gezeigt werden davon nur die Felder, die
## gerade leuchten. Das dunkle Blatt liegt als Bild darunter.
## Werte: data/world/clock_dial.tres.
##
## Abschalten: Knoten löschen - es leuchtet nichts mehr und schlägt nirgends ein.

## Dieses Feld leuchtet jetzt auf.
signal lit(field: int)
## In diesem Feld hat es eingeschlagen.
signal struck(field: int)

const FIELDS := 12
## Zeichenebene: flach auf dem Boden.
const LIGHT_Z_INDEX := -6
## So viel höher als die Füße liegt die Trefferzone einer Figur, in Pixeln.
const BODY_UP := 5.0

## Werte-Datei.
@export var settings: ClockDialSettings
## Halbe Breite und halbe Höhe, in Pixeln.
@export var radius := Vector2(116.0, 83.0):
	set(value):
		radius = value
		queue_redraw()
## So weit innen beginnen die Felder, als Teil des Radius.
@export_range(0.0, 0.9, 0.01) var inner := 0.16
## Das ganze Blatt, hell erleuchtet; seine Mitte ist die Mitte des Bilds.
@export var lit_picture: Texture2D
## So viele Bildpunkte sind 1 Pixel der Welt.
@export_range(1, 8) var pixel_density := 2
## Baustein für die zwölf Trefferzonen.
@export var hitbox_scene: PackedScene
## Effekt beim Einschlag, in der Mitte des Felds. Leer: keiner.
@export var strike_effect: EffectData

# Je Feld: Sekunden bis zum Einschlag (unter null: nichts), die ganze Warnzeit, das Nachleuchten.
var _left: Array[float] = []
var _warn: Array[float] = []
var _flash: Array[float] = []
var _sharp: Array[float] = []
var _boxes: Array[Hitbox] = []


func _ready() -> void:
	for _index in FIELDS:
		_left.append(-1.0)
		_warn.append(1.0)
		_flash.append(0.0)
		_sharp.append(0.0)
	z_index = LIGHT_Z_INDEX
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	if settings == null:
		push_warning("ClockDial %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = ClockDialSettings.new()
	_build_hitboxes()


func _physics_process(delta: float) -> void:
	var changes := false
	for field in FIELDS:
		if _sharp[field] > 0.0:
			_sharp[field] -= delta
			if _sharp[field] <= 0.0 and field < _boxes.size():
				_boxes[field].deactivate()
		if _flash[field] > 0.0:
			_flash[field] -= delta
			changes = true
		if _left[field] < 0.0:
			continue
		var was_waiting := _left[field] > _warn[field]
		_left[field] -= delta
		changes = true
		if was_waiting and _left[field] <= _warn[field]:
			lit.emit(field)
		if _left[field] <= 0.0:
			_strike(field)
	if changes:
		queue_redraw()


## Lässt ein Feld aufleuchten; nach warn_time Sekunden schlägt es dort ein. Mit delay beginnt das später.
func light(field: int, warn_time: float, delay := 0.0) -> void:
	field = posmod(field, FIELDS)
	if _left[field] >= 0.0:
		return
	_warn[field] = maxf(warn_time, 0.05)
	_left[field] = _warn[field] + maxf(delay, 0.0)
	if delay <= 0.0:
		lit.emit(field)
	queue_redraw()


## Löscht alle Felder: Es schlägt nirgends ein, und was gerade einschlägt, tut nicht mehr weh.
func cancel() -> void:
	for field in FIELDS:
		_left[field] = -1.0
		if _sharp[field] > 0.0 and field < _boxes.size():
			_sharp[field] = 0.0
			_boxes[field].deactivate()
	queue_redraw()


## Leuchtet dieses Feld gerade - schlägt es dort also gleich ein?
func is_lit(field: int) -> bool:
	field = posmod(field, FIELDS)
	return _left[field] >= 0.0 and _left[field] <= _warn[field]


## So lange dauert es dort noch bis zum Einschlag; INF: Es ist keiner unterwegs.
func time_to_strike(field: int) -> float:
	field = posmod(field, FIELDS)
	return _left[field] if _left[field] >= 0.0 else INF


## Ist noch ein Einschlag unterwegs?
func is_busy() -> bool:
	return _left.any(func(left: float) -> bool: return left >= 0.0)


## Der Ort auf dem Blatt, von oben gesehen: Der Rand hat die Länge 1.
func to_plane(point: Vector2) -> Vector2:
	return (point - global_position) / radius


## In welchem Feld liegt dieser Ort der Welt? -1: neben dem Blatt.
func field_at(point: Vector2) -> int:
	var place := to_plane(point)
	if place.length() > 1.0 or place.length() < 0.01:
		return -1
	return posmod(roundi((place.angle() + PI * 0.5) / TAU * FIELDS), FIELDS)


## Ein Ort in diesem Feld; share ist, wie weit außen, 0 bis 1.
func place_in(field: int, share := 0.62) -> Vector2:
	return global_position + _on_rim(float(field), share)


func _on_rim(hour: float, share: float) -> Vector2:
	return Vector2.from_angle(hour / FIELDS * TAU - PI * 0.5) * radius * share


func _strike(field: int) -> void:
	_left[field] = -1.0
	_flash[field] = settings.flash_time
	_sharp[field] = settings.strike_time
	if field < _boxes.size():
		var out := _on_rim(float(field), 1.0)
		_boxes[field].push_direction = out.normalized()
		_boxes[field].activate()
	if strike_effect != null:
		OneShotEffect.spawn(strike_effect, place_in(field), get_tree().current_scene)
	struck.emit(field)


# Die Fläche eines Felds als Vieleck, von der Mitte des Blatts aus.
func _wedge(field: int, from: float, to: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for step in 7:
		points.append(_on_rim(field - 0.5 + step / 6.0, to))
	for step in 4:
		points.append(_on_rim(field + 0.5 - step / 3.0, from))
	return points


func _build_hitboxes() -> void:
	if hitbox_scene == null:
		push_warning("ClockDial %s: keine Hitbox gewählt - es leuchtet nur." % name)
		return
	for field in FIELDS:
		var box := hitbox_scene.instantiate() as Hitbox
		if box == null:
			return
		box.name = "Field%d" % field
		box.collision_mask = 8
		box.kind = Hitbox.Kind.EXPLOSION
		box.damage = settings.damage
		box.knockback = settings.push
		box.knockback_time = settings.push_time
		var small := Geometry2D.offset_polygon(_wedge(field, inner, 1.0), -settings.edge)
		var holder := CollisionShape2D.new()
		var shape := ConvexPolygonShape2D.new()
		# Innen ist ein Feld leicht gewölbt; die Hülle macht daraus ein gerades Stück.
		shape.set_point_cloud(small[0] if not small.is_empty() else _wedge(field, inner, 1.0))
		holder.shape = shape
		holder.position = Vector2(0.0, -BODY_UP)
		box.add_child(holder)
		add_child(box)
		_boxes.append(box)


func _draw() -> void:
	if Engine.is_editor_hint():
		for field in FIELDS:
			var line := _wedge(field, inner, 1.0)
			line.append(line[0])
			draw_polyline(line, Color(1.0, 0.7, 0.3, 0.6), 1.0)
		return
	for field in FIELDS:
		if is_lit(field):
			var share := 1.0 - clampf(_left[field] / _warn[field], 0.0, 1.0)
			draw_colored_polygon(_wedge(field, inner, 1.0), settings.warn_color)
			_paint(_wedge(field, lerpf(1.0, inner, share), 1.0), 1.0)
		if _flash[field] > 0.0:
			var glow := clampf(_flash[field] / maxf(settings.flash_time, 0.01), 0.0, 1.0)
			_paint(_wedge(field, inner, 1.0), glow)
			draw_colored_polygon(_wedge(field, inner, 1.0), Color(1.0, 0.98, 0.86, 0.75 * glow))


func _paint(points: PackedVector2Array, glow: float) -> void:
	# Ein Streifen ohne Breite lässt sich nicht malen.
	if points[0].distance_to(points[points.size() - 1]) < 0.5:
		return
	if lit_picture == null:
		draw_colored_polygon(points, Color(1.0, 0.72, 0.28, 0.6 * glow))
		return
	var size := lit_picture.get_size() / pixel_density
	var places := PackedVector2Array()
	for point in points:
		places.append(point / size + Vector2(0.5, 0.5))
	draw_colored_polygon(points, Color(1.0, 1.0, 1.0, glow), places, lit_picture)
