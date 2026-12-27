class_name Press
extends Node2D
## Press - eine Presse, die im Takt stampft (L4b): Was darunter liegt, wird platt.
##
## Ihr Ort ist die Mitte der Fläche, die sie trifft (area_size). Sie hängt oben, zittert kurz, fällt,
## bleibt einen Moment unten und fährt wieder hoch; ihr Schatten am Boden wird dabei grösser.
## Im Augenblick des Aufschlags nimmt Schaden, wer mit der Trefferzone darunter ist, und fliegt zur
## nächsten Seite hinaus - auch ein Roboter. Danach ist sie unten so fest wie eine Wand, sobald
## niemand mehr darunter ist.
## Der Stun hält sie an, wo sie gerade ist (Kind "Stunnable"): Hängt sie oben, geht man drunter
## durch. Kurz bevor sie weiterläuft, zittert sie.
## Mit damage 0 in den Werten ist sie ein Stempel: Sie tut nicht weh, meldet aber caught - ein Kind
## SendBack schickt die Figur dann als Retoure zurück.
## Mehrere hintereinander gehen mit start_offset nacheinander. Wen sie trifft, entscheidet nur sie -
## auch später im Mehrspieler. Werte: data/world/press.tres.
##
## Abschalten: Knoten löschen - dort stampft nichts mehr.

## Sie ist unten (is_on) oder nicht.
signal state_changed(is_on: bool)
## Sie ist gerade aufgeschlagen.
signal struck
## Sie hat diese Figur oder diesen Gegner erwischt.
signal caught(actor: Node)

enum Phase { UP, WARN, FALL, DOWN, LIFT }

## Zittertakt, je Sekunde.
const SHAKE_RATE := 28.0
## So lange vor dem Weiterlaufen zittert sie nach einem Stun, in Sekunden.
const WAKE_SHAKE := 0.7
## So lange ist sie beim Aufschlag scharf, in Sekunden.
const SHARP_TIME := 0.06

## Werte-Datei.
@export var settings: PressSettings
## So viele Sekunden ist sie dem Takt voraus.
@export_range(0.0, 20.0, 0.05) var start_offset := 0.0
## Die Fläche, die sie trifft, in Pixeln.
@export var area_size := Vector2(36.0, 26.0)

## Was sie gerade tut.
var phase := Phase.UP
## Ist sie unten?
var is_on := false

var _clock := 0.0
var _sharp := 0.0
var _wants_solid := false
# 1: ganz oben, 0: unten.
var _lift := 1.0

@onready var _plate := get_node_or_null("Plate") as Node2D
@onready var _shadow := get_node_or_null("Shadow") as CanvasItem
@onready var _lamp := get_node_or_null("Lamp") as Sprite2D
@onready var _hitbox := get_node_or_null("Hitbox") as Hitbox
@onready var _enemy_hitbox := get_node_or_null("EnemyHitbox") as Hitbox
@onready var _block := get_node_or_null("Block/CollisionShape2D") as CollisionShape2D
@onready var _under := get_node_or_null("Under") as Area2D
@onready var _stunnable := get_node_or_null("Stunnable") as Stunnable


func _ready() -> void:
	if settings == null:
		push_warning("Press %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = PressSettings.new()
	for box: Hitbox in [_hitbox, _enemy_hitbox]:
		if box == null:
			continue
		box.damage = settings.damage if box == _hitbox else settings.enemy_damage
		box.hit_landed.connect(_on_hit_landed)
	_set_solid(false)
	_begin()
	_show()


func _physics_process(delta: float) -> void:
	if _sharp > 0.0:
		_sharp -= delta
		if _sharp <= 0.0:
			_disarm()
	if _wants_solid and _is_free():
		_wants_solid = false
		_set_solid(true)
	if is_still():
		return
	_clock += delta
	match phase:
		Phase.UP:
			if _clock >= settings.up_time:
				_enter(Phase.WARN)
		Phase.WARN:
			if _clock >= settings.warn_time:
				_enter(Phase.FALL)
		Phase.FALL:
			var share := clampf(_clock / settings.fall_time, 0.0, 1.0)
			_lift = 1.0 - share * share
			if share >= 1.0:
				_strike()
		Phase.DOWN:
			if _clock >= settings.down_time:
				_enter(Phase.LIFT)
		Phase.LIFT:
			_lift = clampf(_clock / settings.lift_time, 0.0, 1.0)
			if _lift >= 1.0:
				_enter(Phase.UP)


func _process(_delta: float) -> void:
	_show()


## Hält der Stun sie gerade an?
func is_still() -> bool:
	return _stunnable != null and _stunnable.is_stunned()


## So lange dauert ein ganzer Durchgang, in Sekunden.
func get_cycle_time() -> float:
	return settings.up_time + settings.warn_time + settings.fall_time + settings.down_time + settings.lift_time


## So lange dauert es noch bis zum nächsten Aufschlag, in Sekunden, ohne den Stun. Für Prüfungen.
func get_time_to_strike() -> float:
	var wait := _stunnable.get_time_left() if _stunnable != null else 0.0
	match phase:
		Phase.UP:
			return wait + settings.up_time - _clock + settings.warn_time + settings.fall_time
		Phase.WARN:
			return wait + settings.warn_time - _clock + settings.fall_time
		Phase.FALL:
			return wait + settings.fall_time - _clock
		Phase.DOWN:
			return wait + settings.down_time - _clock + settings.lift_time + settings.up_time + settings.warn_time + settings.fall_time
	return wait + settings.lift_time - _clock + settings.up_time + settings.warn_time + settings.fall_time


## Liegt dieser Punkt der Welt unter ihr?
func covers(point: Vector2) -> bool:
	return Rect2(global_position - area_size * 0.5, area_size).has_point(point)


func _begin() -> void:
	var place := fposmod(start_offset, get_cycle_time())
	if place < settings.up_time:
		phase = Phase.UP
		_clock = place
	elif place < settings.up_time + settings.warn_time:
		phase = Phase.WARN
		_clock = place - settings.up_time
	else:
		# Mitten im Schlag beginnt sie nicht: Sie fährt gerade hoch.
		phase = Phase.LIFT
		_clock = clampf(place - (get_cycle_time() - settings.lift_time), 0.0, settings.lift_time)
		_lift = _clock / settings.lift_time


func _enter(next: Phase) -> void:
	phase = next
	_clock = 0.0
	if phase == Phase.LIFT:
		_wants_solid = false
		_set_solid(false)
		is_on = false
		state_changed.emit(false)


func _strike() -> void:
	_lift = 0.0
	_enter(Phase.DOWN)
	is_on = true
	_sharp = SHARP_TIME
	for box: Hitbox in [_hitbox, _enemy_hitbox]:
		if box != null and box.damage > 0.0:
			box.activate()
	if settings.damage <= 0.0:
		_catch_players()
	# Fest wird sie erst, wenn niemand mehr darunter ist.
	_wants_solid = true
	if settings.noise_tiles > 0.0:
		EventBus.noise_made.emit(global_position, ViewSettings.tiles(settings.noise_tiles), self)
	struck.emit()
	state_changed.emit(true)


func _disarm() -> void:
	for box: Hitbox in [_hitbox, _enemy_hitbox]:
		if box != null:
			box.deactivate()


# Ein Stempel tut niemandem weh: Er meldet Figuren und bedruckt Pakete.
func _catch_players() -> void:
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and player.get("is_dead") != true and covers(player.global_position):
			caught.emit(player)
	if _under == null:
		return
	for body in _under.get_overlapping_bodies():
		if body.has_method("stamp"):
			body.call("stamp")


func _on_hit_landed(hurtbox: Hurtbox) -> void:
	var actor := hurtbox.get_parent() as Node2D
	if actor == null:
		return
	var knockback := actor.get_node_or_null("Knockback") as Knockback
	if knockback != null:
		knockback.push(_way_out(actor.global_position), settings.push_time)
	caught.emit(actor)


# Der kürzeste Weg hinaus: zur linken oder rechten Seite, ein Stück über den Rand.
func _way_out(point: Vector2) -> Vector2:
	var off := point.x - global_position.x
	var goal := area_size.x * 0.5 + settings.push_margin
	return Vector2((goal if off >= 0.0 else -goal) - off, 0.0)


func _is_free() -> bool:
	return _under == null or not _under.has_overlapping_bodies()


func _set_solid(solid: bool) -> void:
	if _block != null:
		_block.set_deferred("disabled", not solid)


func _show() -> void:
	var still := is_still()
	var shakes := phase == Phase.WARN and not still
	if still and _stunnable.get_time_left() <= WAKE_SHAKE:
		shakes = true
	if _plate != null:
		var jitter := (0.5 if int(Time.get_ticks_msec() * 0.001 * SHAKE_RATE) % 2 == 0 else -0.5) if shakes else 0.0
		_plate.position = Vector2(jitter, -settings.height * _lift)
	if _shadow != null:
		_shadow.modulate.a = lerpf(1.0, 0.35, _lift)
	if _lamp != null:
		# Bild 0 grün, 1 rot, 2 aus.
		_lamp.frame = 2 if still else 0 if phase == Phase.UP or phase == Phase.LIFT else 1
