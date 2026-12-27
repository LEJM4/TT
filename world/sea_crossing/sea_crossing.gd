class_name SeaCrossing
extends Node2D
## SeaCrossing - die Überfahrt im Ruderboot (L2c), etwa von der Hafenstadt zur Zyklopeninsel.
##
## Das Boot steht, das Meer zieht vorbei (Kind "Sea"). begin(player) setzt die Figur an Bord
## (Kind "BoatSpot"), und es geht los: Nach ein paar ruhigen Sekunden schlagen Felsbrocken ein -
## der rote Kreis zeigt, wo -, und an den Plätzen unter "Spots" tauchen Tintenfische auf. Nach
## duration Sekunden ist Land in Sicht, und die Figur steht bei arrival an Land.
## Der Fährmann (Kind "Rower") rudert und ruft (shouts). Die Kamera bleibt beim Boot.
## Wer einmal drüben war, für den geht es danach nur noch mit einer kurzen Blende; ebenso
## zurück zu home mit begin(player, true).
## Stirbt die Figur, beginnt das Level am letzten Zeitanker neu, und die Fahrt auch.
## Tintenfische bestellt er beim EnemySpawner (EventBus.enemy_requested), Brocken wirft er selbst;
## wann und wohin, entscheidet nur dieser Knoten - auch später im Mehrspieler.
## Werte: data/world/sea_crossing.tres.
##
## Abschalten: Knoten löschen - der Fährmann bleibt am Steg.

## Die Fahrt beginnt: Die Figur ist an Bord.
signal set_sail(player: Node2D)
## Sie ist drüben. first heißt: zum ersten Mal.
signal arrived(player: Node2D, first: bool)
## Einmal geschafft - das merkt sich Persistent.
signal state_changed(is_on: bool)

enum Phase { IDLE, BOARDING, SAILING, LANDING, LEAVING }

## Anzeigenamen, in der Reihenfolge von Phase.
const PHASE_NAMES: Array[String] = ["wartet", "steigt ein", "unterwegs", "Land in Sicht", "steigt aus"]
## So weit unter der Mitte einer Figur sind ihre Füße, in Pixeln.
const FEET := Vector2(0.0, 5.0)
## So weit weg vom Boot ist jemand nicht mehr an Bord, in Pixeln.
const ON_BOARD := 120.0
## So lange wartet er höchstens auf den PlayerTeleporter, in Sekunden.
const PATIENCE := 4.0

## Werte-Datei.
@export var settings: SeaCrossingSettings
## Hier geht die Figur an Land.
@export var arrival: Node2D
## Hierhin geht es zurück.
@export var home: Node2D
## Dieses Ereignis meldet die Ankunft an die Missionen.
@export var arrival_event: StringName = &"island_reached"
## Der Felsbrocken (Boulder), der einschlägt.
@export var boulder_scene: PackedScene
## Der Tintenfisch (Octopus).
@export var octopus_scene: PackedScene
## Das Deck: Hier darf ein Brocken einschlagen, der trifft - Mitte und halbe Größe vom Boot aus.
@export var deck := Rect2(-38.0, -11.0, 74.0, 28.0)
## Von hier kommen die Brocken geflogen, vom Boot aus: außerhalb des Bildes.
@export var boulder_origin := Vector2(190.0, -60.0)

@export_group("Rufe")
## Was der Fährmann ruft: beim Ablegen, beim ersten Brocken, beim ersten Tintenfisch, in der
## Mitte, kurz vor dem Ende.
@export var shout_start := "Festhalten!"
@export var shout_boulder := "Kopf einziehen!"
@export var shout_octopus := "Tintenfische!"
@export var shout_half := "Halbe Strecke!"
@export var shout_land := "Land in Sicht!"

## Hat es schon jemand hinübergeschafft?
var is_on := false
var phase := Phase.IDLE

var _player: Node2D
var _clock := 0.0
var _boulder_wait := 0.0
var _waves_done := 0
var _boulders_thrown := 0
var _is_half := false
var _goes_back := false
var _kick := 0.0
var _swing := 0.0

@onready var _sea := get_node_or_null("Sea") as ScrollingSea
@onready var _spots := get_node_or_null("Spots") as Node2D
@onready var _boat_spot := get_node_or_null("BoatSpot") as Node2D
@onready var _foam := get_node_or_null("Foam") as Sprite2D
@onready var _oars := get_node_or_null("Oars") as Node2D


func _ready() -> void:
	if settings == null:
		push_warning("SeaCrossing: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = SeaCrossingSettings.new()
	if arrival == null:
		push_warning("SeaCrossing: kein Ziel gewählt - er legt nicht ab.")
	EventBus.player_teleported.connect(_on_player_teleported)
	_report.call_deferred()


func _physics_process(delta: float) -> void:
	if phase == Phase.IDLE:
		return
	if not is_instance_valid(_player):
		_stop()
		return
	_clock += delta
	_animate(delta)
	match phase:
		Phase.BOARDING, Phase.LEAVING:
			if _clock > PATIENCE:
				_stop()
		Phase.SAILING:
			_look()
			if _player.get("is_dead") == true:
				return
			if not is_on_board(_player):
				_stop()
				return
			_sail(delta)
		Phase.LANDING:
			_look()
			if _clock >= settings.landing_time:
				_set_phase(Phase.LEAVING)
				EventBus.teleport_requested.emit(_id(), arrival.global_position)


## Ist gerade jemand unterwegs?
func is_running() -> bool:
	return phase != Phase.IDLE


## Ist diese Figur an Bord?
func is_on_board(player: Node2D) -> bool:
	return player.global_position.distance_to(global_position) <= ON_BOARD


## So viel der Fahrt ist geschafft, 0 bis 1.
func get_progress() -> float:
	if phase == Phase.LANDING or phase == Phase.LEAVING:
		return 1.0
	return clampf(_clock / maxf(settings.duration, 1.0), 0.0, 1.0) if phase == Phase.SAILING else 0.0


## Bringt die Figur hinüber, mit goes_back zurück. Liefert, ob es losgeht.
func begin(player: Node2D, goes_back := false) -> bool:
	var goal := home if goes_back else arrival
	if is_running() or player == null or goal == null:
		return false
	_player = player
	_goes_back = goes_back
	# Die Überfahrt gibt es nur einmal; danach reicht eine Blende.
	if goes_back or is_on or _boat_spot == null:
		_set_phase(Phase.LEAVING)
		EventBus.teleport_requested.emit(_id(), goal.global_position)
		return true
	_set_phase(Phase.BOARDING)
	EventBus.teleport_requested.emit(_id(), _boat_spot.global_position)
	return true


## Zustand für den Spielstand.
func get_saved_state() -> Dictionary:
	return {"done": true} if is_on else {}


## Stellt ihn her.
func apply_saved_state(data: Dictionary) -> void:
	is_on = data.get("done") == true
	_report()


# --- Unterwegs ---------------------------------------------------------------------------------------
func _on_player_teleported(player_id: int, _point: Vector2) -> void:
	if not is_instance_valid(_player) or player_id != _id():
		return
	match phase:
		Phase.BOARDING:
			_cast_off()
		Phase.LEAVING:
			_land()


func _cast_off() -> void:
	_waves_done = 0
	_boulders_thrown = 0
	_is_half = false
	_boulder_wait = settings.calm_time
	_set_phase(Phase.SAILING)
	if _sea != null:
		_sea.speed = Vector2(-settings.speed, 0.0)
	_shout(shout_start)
	set_sail.emit(_player)


func _sail(delta: float) -> void:
	if _waves_done < settings.octopus_times.size() and _clock >= settings.octopus_times[_waves_done]:
		_send_octopuses(settings.octopus_counts[mini(_waves_done, settings.octopus_counts.size() - 1)] if not settings.octopus_counts.is_empty() else 1)
		_waves_done += 1
	_boulder_wait -= delta
	if _boulder_wait <= 0.0:
		_boulder_wait = lerpf(settings.boulder_pause.x, settings.boulder_pause.y, get_progress())
		_throw_boulder()
	if not _is_half and _clock >= settings.duration * 0.5:
		_is_half = true
		_shout(shout_half)
	if _clock >= settings.duration:
		_set_phase(Phase.LANDING)
		_shout(shout_land)
		for octopus in _octopuses():
			octopus.leave()


# Drüben: Jetzt erst zählt die Fahrt als geschafft.
func _land() -> void:
	var player := _player
	var was_back := _goes_back
	var first := not is_on and not was_back
	_stop()
	if was_back:
		return
	if first:
		is_on = true
		state_changed.emit(true)
	arrived.emit(player, first)
	if arrival_event != &"":
		EventBus.mission_event.emit(arrival_event, 1)


func _stop() -> void:
	var had_player := is_instance_valid(_player)
	if had_player:
		EventBus.camera_focus_changed.emit(_id(), Vector2.ZERO, false)
	_player = null
	for octopus in _octopuses():
		octopus.queue_free()
	if _sea != null:
		_sea.speed = Vector2.ZERO
	_set_phase(Phase.IDLE)


# --- Brocken und Tintenfische ----------------------------------------------------------------------------
func _throw_boulder() -> void:
	var boulder := boulder_scene.instantiate() as Boulder if boulder_scene != null else null
	if boulder == null:
		return
	if _boulders_thrown == 0:
		_shout(shout_boulder)
	_boulders_thrown += 1
	add_child(boulder)
	boulder.landed.connect(func(_at: Vector2) -> void: _kick = settings.kick)
	boulder.launch(global_position + boulder_origin, _pick_target())


# Mal zielt er auf die Figur, mal platscht es daneben. Der erste geht immer daneben - zum Üben.
func _pick_target() -> Vector2:
	var feet := _player.global_position + FEET - global_position
	if _boulders_thrown > 1 and randf() < settings.deck_share:
		var goal := feet + Vector2.from_angle(randf() * TAU) * randf() * settings.spread
		return global_position + goal.clamp(deck.position, deck.end)
	# Daneben: über oder unter dem Boot, aber im Bild.
	var side := 1.0 if randf() < 0.5 else -1.0
	return global_position + Vector2(randf_range(-60.0, 70.0), side * randf_range(44.0, 56.0) + 4.0)


func _send_octopuses(count: int) -> void:
	if octopus_scene == null or _spots == null:
		return
	if _waves_done == 0:
		_shout(shout_octopus)
	for index in count:
		EventBus.enemy_requested.emit(octopus_scene, global_position + Vector2(0.0, -300.0), {"spots": _spots, "runs": settings.octopus_runs, "first_wait": 0.9 * index})


# Alle, die gerade an den Plätzen dieses Boots auftauchen.
func _octopuses() -> Array[Octopus]:
	var list: Array[Octopus] = []
	for node in get_tree().get_nodes_in_group(Octopus.GROUP):
		var octopus := node as Octopus
		if octopus != null and _spots != null and octopus.spots == _spots and not octopus.is_queued_for_deletion():
			list.append(octopus)
	return list


# --- Fürs Auge ----------------------------------------------------------------------------------------------
func _look() -> void:
	var sway := Vector2(sin(_swing * 0.9) * 0.6, sin(_swing * 1.4)) * settings.sway
	var shake := Vector2(0.0, sin(_swing * 34.0)) * _kick
	EventBus.camera_focus_changed.emit(_id(), global_position + sway + shake, true)


func _animate(delta: float) -> void:
	_swing += delta
	_kick = move_toward(_kick, 0.0, 14.0 * delta)
	var is_moving := phase == Phase.SAILING or phase == Phase.LANDING
	if _foam != null:
		_foam.visible = is_moving
		_foam.frame = int(_swing * 7.0) % maxi(_foam.hframes, 1)
	if _oars != null and is_moving:
		# Durchziehen geht schneller als Vorholen.
		var stroke := fmod(_swing * 0.75, 1.0)
		var angle := lerpf(-0.42, 0.5, smoothstep(0.0, 0.42, stroke)) if stroke < 0.42 else lerpf(0.5, -0.42, smoothstep(0.42, 1.0, stroke))
		for index in _oars.get_child_count():
			var oar := _oars.get_child(index) as Node2D
			if oar != null:
				oar.rotation = float(oar.get_meta(&"rest", oar.rotation)) + angle * (1.0 if index % 2 == 0 else -1.0)


func _shout(text: String) -> void:
	if not text.is_empty():
		EventBus.contest_called.emit(_id(), text)


func _id() -> int:
	return int(_player.get("player_id")) if is_instance_valid(_player) else 0


func _set_phase(new_phase: Phase) -> void:
	phase = new_phase
	_clock = 0.0
	if _oars != null:
		for child in _oars.get_children():
			if not child.has_meta(&"rest"):
				child.set_meta(&"rest", (child as Node2D).rotation)
	_report()


func _report() -> void:
	EventBus.debug_value_changed.emit(String(name), PHASE_NAMES[phase] + (" · schon drüben gewesen" if is_on else ""))
