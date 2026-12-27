class_name ParcelLine
extends Node2D
## ParcelLine - legt immer neue Pakete auf ein Förderband (L4b).
##
## Ihr Ort ist die Klappe, aus der sie kommen. Alle paar Sekunden legt sie ein Paket (parcel_scene)
## dorthin, solange nicht zu viele unterwegs sind und die Stelle frei ist. Bei end - einem Marker an
## der Klappe am anderen Ende - verschwinden sie wieder. Ohne end bleiben sie: So kreisen sie auf
## dem Ring in der Packhalle.
## Steht das Band dort still (belt), kommt nichts nach.
## Pakete erzeugt nur sie; später im Mehrspieler tut das der Gastgeber.
## Werte: data/world/parcel_line.tres.
##
## Abschalten: Knoten löschen - die Bänder laufen leer.

## Ein Paket liegt auf dem Band.
signal placed(parcel: Parcel)

## So nah am Ende verschwindet ein Paket, in Pixeln.
const END_REACH := 8.0
## So viel Platz braucht ein neues Paket, in Pixeln.
const FREE_SPACE := 18.0

## Werte-Datei.
@export var settings: ParcelLineSettings
## Szene eines Pakets.
@export var parcel_scene: PackedScene
## Hier verschwinden sie. Leer: nie.
@export var end: NodePath
## Das Band, auf das sie legt. Steht es, wartet sie. Leer: Sie wartet nie.
@export var belt: NodePath

var _wait := 0.0
var _count := 0
var _parcels: Array[Parcel] = []
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	if settings == null:
		push_warning("ParcelLine %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = ParcelLineSettings.new()
	if parcel_scene == null:
		push_warning("ParcelLine %s: keine Szene für die Pakete gesetzt." % name)
		set_physics_process(false)
		return
	# Jedes Mal dieselbe Reihe: So sieht das Band für alle gleich aus.
	_random.seed = hash(String(name))
	_fill.call_deferred()


func _physics_process(delta: float) -> void:
	_collect()
	var track := get_node_or_null(belt) as ConveyorBelt if not belt.is_empty() else null
	if track != null and not track.is_on:
		return
	_wait -= delta
	if _wait > 0.0 or _parcels.size() >= settings.limit or not _is_free():
		return
	_wait = settings.interval
	_place(Vector2.ZERO)


## So viele Pakete sind gerade unterwegs.
func get_parcel_count() -> int:
	return _parcels.size()


# Als liefe sie schon eine Weile: Die ersten Pakete liegen weiter vorn auf dem Band.
func _fill() -> void:
	var track := get_node_or_null(belt) as ConveyorBelt if not belt.is_empty() else null
	if track == null or settings.head_start <= 0.0:
		return
	var forward := ConveyorBelt.VECTORS[track.direction]
	var age := settings.head_start
	while age >= 0.0 and _parcels.size() < settings.limit:
		var way := track.settings.speed * age
		if way > 0.0 and way < track.length - FREE_SPACE:
			_place(forward * way)
		age -= settings.interval
	_wait = settings.interval


func _place(offset: Vector2) -> void:
	var parcel := parcel_scene.instantiate() as Parcel
	if parcel == null:
		return
	parcel.kind = _random.randi_range(0, settings.kinds - 1)
	_count += 1
	parcel.name = "Parcel%d" % _count
	add_child(parcel)
	var side := _random.randf_range(-settings.spread, settings.spread)
	var track := get_node_or_null(belt) as ConveyorBelt if not belt.is_empty() else null
	var across := Vector2.DOWN if track == null or track.direction <= ConveyorBelt.Heading.LEFT else Vector2.RIGHT
	parcel.global_position = global_position + offset + across * side
	_parcels.append(parcel)
	parcel.tree_exited.connect(func() -> void: _parcels.erase(parcel))
	if settings.fade_time > 0.0 and offset == Vector2.ZERO:
		parcel.modulate.a = 0.0
		parcel.create_tween().tween_property(parcel, "modulate:a", 1.0, settings.fade_time)
	placed.emit(parcel)


# Was am Ende ankommt, verschwindet hinter der Klappe.
func _collect() -> void:
	var goal := get_node_or_null(end) as Node2D if not end.is_empty() else null
	if goal == null:
		return
	for parcel in _parcels.duplicate():
		if not is_instance_valid(parcel) or parcel.is_queued_for_deletion():
			continue
		if parcel.global_position.distance_to(goal.global_position) > END_REACH + settings.spread:
			continue
		_parcels.erase(parcel)
		var fade: Tween = parcel.create_tween()
		fade.tween_property(parcel, "modulate:a", 0.0, maxf(settings.fade_time, 0.01))
		fade.tween_callback(parcel.queue_free)


func _is_free() -> bool:
	for parcel in _parcels:
		if is_instance_valid(parcel) and parcel.global_position.distance_to(global_position) < FREE_SPACE:
			return false
	return true
