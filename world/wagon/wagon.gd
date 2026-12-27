class_name Wagon
extends StaticBody2D
## Wagon - ein Wagen, der eine versteckte Figur mitnimmt (L3a): der Wagen der Dorfmagd.
##
## Er steht an seinem Platz. Erfüllt sein Kind "Condition" (MissionCondition) seine
## Bedingung, ist er beladen, und die Figur kann sich mit E darin verstecken (Kind
## HideSpot). Bleibt sie drin, fährt er nach board_time los: von Wegpunkt zu Wegpunkt der
## route, einem Knoten mit Marker2D als Kindern. Am Wegpunkt stop_index hält er für das
## Gespräch stop_dialog - die Wache am Tor -, danach meldet er seinen Kanal gate_channel
## als an, und das Tor auf diesem Kanal geht auf. Am letzten Wegpunkt steigen alle bei
## destination aus, über den PlayerTeleporter wie bei einem Durchgang.
## Danach steht er wieder leer an seinem Platz, das Tor geht zu, und man kann noch einmal
## mitfahren. Unterwegs kommt niemand heraus, und er selbst hält niemanden auf.
## driver ist der NPC, dem er gehört: Er verschwindet für die Fahrt und geht als Bild neben
## dem Esel her (Kind Driver).
## Im Mehrspieler fährt er mit allen, die drin sitzen; wann er losfährt und ankommt,
## entscheidet er allein.
## Werte: data/world/wagon.tres.
##
## Abschalten: Knoten löschen. Ohne route fährt er nicht los, dann ist er nur ein Versteck.

## Die Fahrt beginnt.
signal departed
## Er ist am Ziel, die Mitfahrer steigen aus.
signal arrived

enum Trip { WAITING, BOARDING, DRIVING, TALKING, GATE, ARRIVING }
## Anzeigenamen der Zustände, in der Reihenfolge von Trip.
const TRIP_NAMES: Array[String] = ["wartet", "gleich geht es los", "fährt", "wird kontrolliert", "das Tor geht auf", "ist da"]
## Ab so wenigen Pixeln ist ein Wegpunkt erreicht.
const ARRIVE_DISTANCE := 0.5

## Werte-Datei.
@export var settings: WagonSettings
## Knoten mit den Wegpunkten (Marker2D) als Kindern, in ihrer Reihenfolge.
@export var route: Node2D
## An diesem Wegpunkt hält er für das Gespräch, 0 ist der erste; -1: nirgends.
@export_range(-1, 20, 1) var stop_index := 0
## Das Gespräch an diesem Halt. Leer: Er hält nur kurz.
@export var stop_dialog: DialogData
## Kanal des Tors, das sich danach öffnet. Leer: keins.
@export var gate_channel: StringName = &""
## Hier steigen die Mitfahrer aus.
@export var destination: Node2D
## Der NPC, dem der Wagen gehört. Leer: niemand geht mit.
@export var driver: Node2D

var trip := Trip.WAITING

var _home := Vector2.ZERO
var _layer := 0
var _points := PackedVector2Array()
var _next := 0
var _wait := 0.0
var _clock := 0.0

@onready var _spot := get_node_or_null("HideSpot") as HideSpot
@onready var _condition := get_node_or_null("Condition") as MissionCondition
@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _body := get_node_or_null("Body") as Node2D
@onready var _empty := get_node_or_null("Body/Empty") as CanvasItem
@onready var _loaded := get_node_or_null("Body/Loaded") as CanvasItem
@onready var _driver_view := get_node_or_null("Driver") as CanvasItem


func _ready() -> void:
	if settings == null:
		push_warning("Wagon %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = WagonSettings.new()
	_home = global_position
	_layer = collision_layer
	if _condition != null:
		_condition.met_changed.connect(_on_met_changed)
	if _spot != null:
		_spot.entered.connect(_on_entered)
		_spot.left.connect(_on_left)
	if _talk != null:
		_talk.talk_finished.connect(_on_talk_finished)
	if _driver_view != null:
		_driver_view.visible = false
	_load(is_ready_to_go())
	_report.call_deferred()


func _physics_process(delta: float) -> void:
	match trip:
		Trip.BOARDING:
			_wait -= delta
			if _wait <= 0.0:
				_depart()
		Trip.DRIVING, Trip.ARRIVING:
			_drive(delta)
		Trip.GATE:
			_wait -= delta
			if _wait <= 0.0:
				_set_trip(Trip.DRIVING)


## Nimmt er jemanden mit? Ohne Bedingung immer.
func is_ready_to_go() -> bool:
	return _condition == null or _condition.is_met


func _on_met_changed(_is_met: bool) -> void:
	if trip == Trip.WAITING:
		_load(is_ready_to_go())


func _on_entered(_player: Node2D) -> void:
	if trip != Trip.WAITING or _read_route().is_empty():
		return
	_wait = settings.board_time
	_set_trip(Trip.BOARDING)


func _on_left(_player: Node2D) -> void:
	if _spot.is_occupied():
		return
	if trip == Trip.BOARDING:
		_set_trip(Trip.WAITING)
	elif trip != Trip.WAITING:
		_go_home()


func _depart() -> void:
	_points = _read_route()
	_next = 0
	_spot.locked = true
	collision_layer = 0
	if driver != null:
		driver.visible = false
		driver.process_mode = Node.PROCESS_MODE_DISABLED
		if _driver_view != null:
			_driver_view.visible = true
	_set_trip(Trip.DRIVING)
	departed.emit()


func _drive(delta: float) -> void:
	if _next >= _points.size():
		if trip == Trip.DRIVING:
			_arrive()
		return
	global_position = global_position.move_toward(_points[_next], settings.speed * delta)
	_clock += delta
	if _body != null:
		_body.position.y = -absf(sin(_clock * PI * settings.bump_rate)) * settings.bump_height
	var left := global_position.distance_to(_points[_next])
	if trip == Trip.DRIVING and _next == _points.size() - 1 and left <= settings.fade_distance:
		# Kurz vor dem Ziel wird es dunkel - das letzte Stück rollt er dabei noch.
		_arrive()
	if left > ARRIVE_DISTANCE:
		return
	_next += 1
	if _next - 1 == stop_index:
		_halt()


func _halt() -> void:
	var players := _spot.get_players()
	if stop_dialog != null and _talk != null and not players.is_empty() and _talk.talk(players[0], stop_dialog):
		_set_trip(Trip.TALKING)
	else:
		_open_gate()


func _on_talk_finished(_player_id: int, _completed: bool) -> void:
	if trip == Trip.TALKING:
		_open_gate()


func _open_gate() -> void:
	if gate_channel != &"":
		EventBus.switch_changed.emit(gate_channel, get_instance_id(), true)
	_wait = settings.gate_time
	_set_trip(Trip.GATE)


# Am Ziel: Alle Mitfahrer steigen bei destination aus.
func _arrive() -> void:
	_set_trip(Trip.ARRIVING)
	arrived.emit()
	var goal := destination.global_position if destination != null else global_position
	for player in _spot.get_players():
		if destination != null and not EventBus.teleport_requested.get_connections().is_empty():
			EventBus.teleport_requested.emit(int(player.get("player_id")), goal)
			continue
		var hideable := player.get_node_or_null("Hideable") as Hideable
		if hideable != null:
			hideable.come_out(goal)


# Zurück an seinen Platz; das Tor geht wieder zu.
func _go_home() -> void:
	global_position = _home
	collision_layer = _layer
	if _body != null:
		_body.position.y = 0.0
	if gate_channel != &"":
		EventBus.switch_changed.emit(gate_channel, get_instance_id(), false)
	if _driver_view != null:
		_driver_view.visible = false
	if is_instance_valid(driver):
		driver.visible = true
		driver.process_mode = Node.PROCESS_MODE_INHERIT
	_spot.locked = false
	_set_trip(Trip.WAITING)
	_load(is_ready_to_go())


func _read_route() -> PackedVector2Array:
	var points := PackedVector2Array()
	if route == null:
		return points
	for child in route.get_children():
		var marker := child as Node2D
		if marker != null:
			points.append(marker.global_position)
	return points


func _load(full: bool) -> void:
	if _empty != null:
		_empty.visible = not full
	if _loaded != null:
		_loaded.visible = full
	if _spot != null:
		_spot.open = full


func _set_trip(new_trip: Trip) -> void:
	trip = new_trip
	_report()


func _report() -> void:
	EventBus.debug_value_changed.emit(String(name), TRIP_NAMES[trip])
