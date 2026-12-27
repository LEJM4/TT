class_name ThrowRide
extends Node2D
## ThrowRide - jemand fliegt in hohem Bogen an einen anderen Ort (L2c): So wirft einen der Zyklop
## in die Stadt zurück.
##
## start(player, destination) hebt die Figur hoch, dorthin, wo dieser Knoten steht: Sie selbst ist
## so lange unsichtbar und nimmt keine Eingaben an, zu sehen ist ihr Abbild (Kind "Figure", eine
## Puppet mit ihrem Aussehen). Nach hold_time fliegt es davon (launched), das Bild wird dunkel, und
## der PlayerTeleporter versetzt die Figur. Am Ziel fällt das Abbild vom Himmel, es staubt, und
## die Figur steht wieder da (landed). Sie nimmt dabei keinen Schaden.
## Im Mehrspieler fliegt nur, wer geworfen wird; versetzt wird er wie bei einem Durchgang.
## Werte: data/world/throw_ride.tres.
##
## Abschalten: Knoten löschen - wer geworfen werden will, wird nur versetzt.

## Die Figur hat die Hände des Werfers verlassen.
signal launched(player: Node2D)
## Sie ist angekommen und steht wieder.
signal landed(player: Node2D)

enum Phase { IDLE, HELD, RISING, AWAY, FALLING, LYING }

## So lange wartet er höchstens auf den PlayerTeleporter, in Sekunden.
const AWAY_LIMIT := 3.0
const SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.3)

## Werte-Datei.
@export var settings: ThrowRideSettings
## Effekt beim Aufkommen. Leer: keiner.
@export var dust: EffectData

var phase := Phase.IDLE

var _player: Node2D
var _player_id := 0
var _goal := Vector2.ZERO
var _origin := Vector2.ZERO
var _side := 1.0
var _clock := 0.0

@onready var _figure := get_node_or_null("Figure") as Puppet


func _ready() -> void:
	if settings == null:
		push_warning("ThrowRide: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = ThrowRideSettings.new()
	if _figure != null:
		_figure.visible = false
	EventBus.player_teleported.connect(_on_player_teleported)


func _physics_process(delta: float) -> void:
	if phase == Phase.IDLE:
		return
	if not is_instance_valid(_player):
		_stop()
		return
	_clock += delta
	match phase:
		Phase.HELD:
			_place(_origin, settings.hold_height)
			if _clock >= settings.hold_time:
				_set_phase(Phase.RISING)
				launched.emit(_player)
		Phase.RISING:
			var share := clampf(_clock / settings.rise_time, 0.0, 1.0)
			_place(_origin + Vector2(_side * settings.rise_distance * share, 0.0), settings.hold_height + settings.rise_height * ease(share, 0.75))
			_spin(delta)
			if share >= 1.0:
				_set_phase(Phase.AWAY)
				EventBus.teleport_requested.emit(_player_id, _goal)
		Phase.AWAY:
			if _clock >= AWAY_LIMIT:
				# Niemand hat sie versetzt: Dann steht sie eben wieder hier.
				push_warning("ThrowRide: Der PlayerTeleporter hat niemanden versetzt.")
				_stop()
		Phase.FALLING:
			var share := clampf((_clock - settings.fall_delay) / settings.fall_time, 0.0, 1.0)
			_place(_goal, settings.fall_height * (1.0 - share * share))
			_spin(delta)
			if share >= 1.0:
				_crash()
		Phase.LYING:
			if _clock >= settings.lie_time:
				_stop()


## Fliegt gerade jemand?
func is_flying() -> bool:
	return phase != Phase.IDLE


## Hebt diese Figur hoch und wirft sie zum Ort destination; liefert, ob es ging.
func start(player: Node2D, destination: Vector2) -> bool:
	if is_flying() or not is_instance_valid(player):
		return false
	_player = player
	var id: Variant = player.get("player_id")
	_player_id = int(id) if id is int else 0
	_goal = destination
	_origin = global_position
	_side = 1.0 if destination.x > global_position.x else -1.0
	_dress()
	_player.visible = false
	EventBus.menu_changed.emit(_player_id, true)
	_set_phase(Phase.HELD)
	return true


# Das Abbild trägt, was die Figur trägt.
func _dress() -> void:
	if _figure == null:
		return
	var view := _player.get_node_or_null("CharacterView") as CharacterView
	var own := _figure.get_node_or_null("CharacterView") as CharacterView
	if view != null and own != null and view.skin != null:
		own.set_skin(view.skin)
	var shadow := _figure.get_node_or_null("CharacterView/Shadow") as CanvasItem
	if shadow != null:
		shadow.visible = false
	_figure.rotation = 0.0
	_figure.visible = true


func _place(ground: Vector2, height: float) -> void:
	global_position = ground
	if _figure != null:
		_figure.position = Vector2(0.0, -height)
	queue_redraw()


func _spin(delta: float) -> void:
	if _figure != null:
		_figure.rotation += TAU * settings.spin * delta * _side


func _on_player_teleported(player_id: int, point: Vector2) -> void:
	if phase != Phase.AWAY or player_id != _player_id:
		return
	_goal = point
	_set_phase(Phase.FALLING)
	_place(_goal, settings.fall_height)


func _crash() -> void:
	_set_phase(Phase.LYING)
	_place(_goal, 0.0)
	if _figure != null:
		_figure.rotation = PI * 0.5
	OneShotEffect.spawn(dust, _goal + Vector2(0.0, 4.0), get_parent())
	EventBus.noise_made.emit(_goal, ViewSettings.tiles(6.0), self)


func _stop() -> void:
	var player := _player
	_set_phase(Phase.IDLE)
	if _figure != null:
		_figure.visible = false
		_figure.rotation = 0.0
	global_position = _origin
	_player = null
	EventBus.menu_changed.emit(_player_id, false)
	if is_instance_valid(player):
		player.visible = true
		landed.emit(player)


func _set_phase(new_phase: Phase) -> void:
	phase = new_phase
	_clock = 0.0
	queue_redraw()


# Der Schatten am Boden: je höher, desto kleiner.
func _draw() -> void:
	if phase == Phase.IDLE or phase == Phase.AWAY or _figure == null:
		return
	var height := -_figure.position.y
	var share := 1.0 - 0.65 * clampf(height / 160.0, 0.0, 1.0)
	draw_set_transform(Vector2(0.0, 5.0), 0.0, Vector2(1.0, 0.42))
	draw_circle(Vector2.ZERO, 8.0 * share, SHADOW_COLOR)
	draw_set_transform_matrix(Transform2D.IDENTITY)
