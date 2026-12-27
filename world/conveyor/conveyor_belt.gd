@tool
class_name ConveyorBelt
extends Node2D
## ConveyorBelt - ein Förderband: Es trägt alles, was darauf steht, auch dich (L4b).
##
## Sein Ort ist die Mitte der Kante, an der es beginnt; von dort läuft es length Pixel weit in
## seine Richtung (direction). Es ist immer 32 Pixel breit. Getragen werden Figuren, Gegner,
## Begleiter, Pakete und Beute am Boden: Wessen Mitte über dem Band ist, den schiebt es jeden
## Schritt ein Stück weiter, zusätzlich zu dem, was er selbst läuft. An Wänden und Geländern
## rutscht er entlang.
##
## Bänder aneinander: Endet eins an der Seite eines anderen, übernimmt das andere. Gehört das Feld
## an der Ecke zum Anfang des zweiten, schiebt es einen dort zur Mitte (settings), damit niemand
## am Geländer hängen bleibt.
##
## Geländer: Links und rechts steht eins, niedrig genug zum Hinüberwerfen (Ebene enemy). Lücken
## sagen gaps_back und gaps_front, je als (von, bis) in Pixeln, gemessen vom linken oder oberen
## Ende - egal, wohin das Band läuft. back ist die hintere Seite, beim senkrechten Band die linke.
##
## Anhalten: motor ist ein Ding, das läuft (is_on, state_changed), etwa machine_motor.tscn. Hält
## der Stun es an, steht auch das Band. Mit channel hört es auf Schalter wie eine Tür: Je nach
## switch_effect läuft es dann andersherum oder überhaupt erst.
## Ob und wohin es trägt, entscheidet nur es selbst - die eine Stelle für den Mehrspieler.
## Im Editor sieht man es sofort. Werte: data/world/conveyor.tres.
##
## Abschalten: Knoten löschen - dort ist dann nur noch Boden.

## Es läuft (is_on) oder steht.
signal state_changed(is_on: bool)

enum Heading { RIGHT, LEFT, UP, DOWN }
## Was ein Schalter auf dem Kanal bewirkt: andere Richtung, oder das Band läuft nur, solange er an ist.
enum SwitchEffect { REVERSE, RUN }

## Breite aller Bänder, in Pixeln.
const WIDTH := 32.0
## So dick ist ein Geländer, in Pixeln.
const RAIL_SIZE := 4.0
## Ebenen, die es trägt: Figuren, Gegner und Pakete, Begleiter - und Beute.
const BODY_MASK := 2 | 4 | 256
const PICKUP_MASK := 64
## Ebene der Geländer: enemy - man läuft nicht hindurch, Würfe fliegen darüber.
const RAIL_LAYER := 4
const VECTORS: Array[Vector2] = [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]
## Zeichenebenen: das Gummi ganz unten, darauf der Rahmen.
const SURFACE_Z_INDEX := -7
const FRAME_Z_INDEX := -6

## Werte-Datei: Tempo.
@export var settings: ConveyorSettings
## Dorthin läuft es.
@export var direction := Heading.RIGHT:
	set(value):
		direction = value
		_rebuild()
## So lang ist es, in Pixeln.
@export_range(16.0, 2000.0, 1.0) var length := 128.0:
	set(value):
		length = value
		_rebuild()

@export_group("Geländer")
## Hat es Geländer?
@export var has_rails := true:
	set(value):
		has_rails = value
		_rebuild()
## Lücken hinten - beim senkrechten Band links -, je (von, bis) vom linken oder oberen Ende aus.
@export var gaps_back: Array[Vector2] = []:
	set(value):
		gaps_back = value
		_rebuild()
## Lücken vorn - beim senkrechten Band rechts.
@export var gaps_front: Array[Vector2] = []:
	set(value):
		gaps_front = value
		_rebuild()

## Steht auch quer über dem Anfang ein Geländer? So an den Ecken eines Rings.
@export var closed_start := false:
	set(value):
		closed_start = value
		_rebuild()

@export_group("Antrieb")
## Der Motor: Steht er still, steht das Band. Leer: Es läuft immer.
@export var motor: NodePath
## Kanal eines Schalters, etwa eines Hebels. Leer: keiner.
@export var channel: StringName = &""
## Was der Schalter bewirkt.
@export var switch_effect := SwitchEffect.REVERSE

@export_group("Bild")
## Das Gummi, waagerecht nach rechts; es wiederholt sich.
@export var rubber: Texture2D
## Das Gummi, senkrecht nach unten.
@export var rubber_upright: Texture2D
## Der Rahmen links und rechts vom Gummi, waagerecht und senkrecht.
@export var frame: Texture2D
@export var frame_upright: Texture2D
## Das Geländer, waagerecht und senkrecht.
@export var rail: Texture2D
@export var rail_upright: Texture2D

## Läuft es gerade?
var is_on := true

var _speed := 0.0
var _scroll := 0.0
var _switches := {}
var _motor: Node
var _surface: Sprite2D
var _parts: Array[Node] = []

@onready var _area := get_node_or_null("Area") as Area2D


func _ready() -> void:
	_rebuild()
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	if settings == null:
		push_warning("ConveyorBelt %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = ConveyorSettings.new()
	if channel != &"":
		EventBus.switch_changed.connect(_on_switch_changed)
	_motor = get_node_or_null(motor) if not motor.is_empty() else null
	if _motor != null and _motor.has_signal("state_changed"):
		_motor.connect("state_changed", func(_running: bool) -> void: _refresh())
		_motor.tree_exited.connect(_on_motor_gone)
	is_on = _should_run()
	_speed = _wanted_speed()


func _physics_process(delta: float) -> void:
	_speed = move_toward(_speed, _wanted_speed(), settings.acceleration * delta)
	if is_zero_approx(_speed):
		return
	_scroll = fposmod(_scroll + _speed * delta, 1024.0)
	_show_scroll()
	if _area == null:
		return
	for body in _area.get_overlapping_bodies():
		var walker := body as CharacterBody2D
		if walker != null and carries(walker.global_position):
			_carry(walker, get_push(walker.global_position) * delta)
	for area in _area.get_overlapping_areas():
		var pickup := area as Pickup
		if pickup != null and carries(pickup.global_position):
			pickup.global_position += get_push(pickup.global_position) * delta


## Liegt dieser Punkt der Welt auf dem Band?
func carries(point: Vector2) -> bool:
	return get_bounds().has_point(point)


## Die Fläche des Bands in der Welt.
func get_bounds() -> Rect2:
	var box := _local_bounds()
	return Rect2(global_position + box.position, box.size)


## So schnell und dorthin schiebt es an diesem Punkt gerade, in Pixeln je Sekunde.
func get_push(point: Vector2) -> Vector2:
	var forward := VECTORS[direction]
	var push := forward * _speed
	var place := point - global_position
	var along := place.dot(forward)
	# Der Anfang ist dort, wo es herkommt - läuft es andersherum, also am anderen Ende.
	var gone := along if _speed >= 0.0 else length - along
	if gone < settings.centering_length and settings.centering_length > 0.0:
		var side := Vector2(-forward.y, forward.x)
		var off := place.dot(side)
		if absf(off) > settings.centering_width:
			push -= side * signf(off) * settings.centering_speed * minf(absf(_speed) / maxf(settings.speed, 1.0), 1.0)
	return push


func _carry(body: CharacterBody2D, motion: Vector2) -> void:
	# Wer gerade verschwindet oder ruht, lässt sich nicht schieben.
	if body.get("is_dead") == true or body.is_queued_for_deletion() or not body.can_process():
		return
	var hit := body.move_and_collide(motion)
	if hit != null:
		body.move_and_collide(hit.get_remainder().slide(hit.get_normal()))


func _should_run() -> bool:
	if is_instance_valid(_motor) and _motor.get("is_on") == false:
		return false
	return switch_effect != SwitchEffect.RUN or channel == &"" or not _switches.is_empty()


func _wanted_speed() -> float:
	if not is_on:
		return 0.0
	var turned := switch_effect == SwitchEffect.REVERSE and not _switches.is_empty()
	return -settings.speed if turned else settings.speed


func _refresh() -> void:
	var now := _should_run()
	if now == is_on:
		return
	is_on = now
	state_changed.emit(is_on)


func _on_switch_changed(which: StringName, switch_id: int, switch_on: bool) -> void:
	if which != channel:
		return
	if switch_on:
		_switches[switch_id] = true
	else:
		_switches.erase(switch_id)
	_refresh()


func _on_motor_gone() -> void:
	_motor = null
	if is_inside_tree():
		_refresh()


# --- Bild und Geländer --------------------------------------------------------------------------

func _is_flat() -> bool:
	return direction == Heading.RIGHT or direction == Heading.LEFT


# Die Fläche vom Ort des Bands aus.
func _local_bounds() -> Rect2:
	match direction:
		Heading.LEFT:
			return Rect2(-length, -WIDTH * 0.5, length, WIDTH)
		Heading.UP:
			return Rect2(-WIDTH * 0.5, -length, WIDTH, length)
		Heading.DOWN:
			return Rect2(-WIDTH * 0.5, 0.0, WIDTH, length)
	return Rect2(0.0, -WIDTH * 0.5, length, WIDTH)


func _rebuild() -> void:
	if not is_node_ready():
		return
	for part in _parts:
		if is_instance_valid(part):
			part.queue_free()
	_parts.clear()
	var box := _local_bounds()
	var flat := _is_flat()
	_surface = _strip(rubber if flat else rubber_upright, box, SURFACE_Z_INDEX)
	if _surface != null:
		_surface.flip_h = direction == Heading.LEFT
		_surface.flip_v = direction == Heading.UP
	_strip(frame if flat else frame_upright, box, FRAME_Z_INDEX)
	if has_rails:
		_build_rails(box, true, gaps_back)
		_build_rails(box, false, gaps_front)
	if closed_start:
		_close_start(box)
	_fit_area(box)
	_show_scroll()


# Ein Bild, das sich über die ganze Fläche wiederholt.
func _strip(texture: Texture2D, box: Rect2, layer: int) -> Sprite2D:
	if texture == null:
		return null
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.centered = false
	sprite.scale = Vector2(0.5, 0.5)
	sprite.region_enabled = true
	sprite.region_rect = Rect2(Vector2.ZERO, box.size * 2.0)
	sprite.position = box.position
	sprite.z_index = layer
	_keep(sprite)
	return sprite


func _build_rails(box: Rect2, back: bool, gaps: Array[Vector2]) -> void:
	var flat := _is_flat()
	var from := 0.0
	var sorted: Array[Vector2] = gaps.duplicate()
	sorted.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	sorted.append(Vector2(length, length))
	for gap in sorted:
		if gap.x - from >= 1.0:
			_rail_piece(box, back, from, minf(gap.x, length), flat)
		from = maxf(from, gap.y)


func _rail_piece(box: Rect2, back: bool, from: float, to: float, flat: bool) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = RAIL_LAYER
	body.collision_mask = 0
	var shape := RectangleShape2D.new()
	var holder := CollisionShape2D.new()
	holder.shape = shape
	body.add_child(holder)
	var texture := rail if flat else rail_upright
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.centered = false
	sprite.scale = Vector2(0.5, 0.5)
	sprite.region_enabled = true
	if flat:
		# Ort ist die Unterkante des Geländers, damit es vor oder hinter der Figur steht.
		body.position = Vector2(box.position.x + from, box.position.y if back else box.end.y + RAIL_SIZE)
		shape.size = Vector2(to - from, RAIL_SIZE)
		holder.position = Vector2((to - from) * 0.5, -RAIL_SIZE * 0.5)
		if texture != null:
			sprite.region_rect = Rect2(0.0, 0.0, (to - from) * 2.0, texture.get_height())
			sprite.position = Vector2(0.0, -texture.get_height() * 0.5)
	else:
		body.position = Vector2(box.position.x - RAIL_SIZE if back else box.end.x, box.position.y + from)
		shape.size = Vector2(RAIL_SIZE, to - from)
		holder.position = shape.size * 0.5
		sprite.z_index = FRAME_Z_INDEX
		if texture != null:
			sprite.region_rect = Rect2(0.0, 0.0, texture.get_width(), (to - from) * 2.0)
			sprite.position = Vector2((RAIL_SIZE - texture.get_width() * 0.5) * 0.5, 0.0)
	body.add_child(sprite)
	_keep(body)


# Ein Geländer quer über dem Anfang - gebaut wie eins, das neben einem anderen Band steht.
func _close_start(box: Rect2) -> void:
	var across := Rect2(box.position, Vector2(WIDTH, WIDTH))
	if direction == Heading.LEFT:
		across.position.x = box.end.x - WIDTH
	elif direction == Heading.UP:
		across.position.y = box.end.y - WIDTH
	var back := direction == Heading.RIGHT or direction == Heading.DOWN
	_rail_piece(across, back, 0.0, WIDTH, not _is_flat())


# Teile, die es selbst baut, gehören nicht zur Szene: Der Editor speichert sie nicht.
func _keep(part: Node) -> void:
	add_child(part, false, Node.INTERNAL_MODE_FRONT)
	_parts.append(part)


func _fit_area(box: Rect2) -> void:
	var holder := get_node_or_null("Area/CollisionShape2D") as CollisionShape2D
	if holder == null or Engine.is_editor_hint():
		return
	var own := RectangleShape2D.new()
	own.size = box.size
	holder.shape = own
	holder.position = box.get_center()


func _show_scroll() -> void:
	if _surface == null or not is_instance_valid(_surface):
		return
	# Gespiegelt läuft das Bild von selbst in die andere Richtung.
	var shift := -_scroll * 2.0
	var region := _surface.region_rect
	region.position = Vector2(shift, 0.0) if _is_flat() else Vector2(0.0, shift)
	_surface.region_rect = region
