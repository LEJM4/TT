class_name TimeLock
extends Node2D
## TimeLock - ein Zeitschloss (L4b): Es geht auf, wenn sein Zeiger auf der richtigen Zahl steht.
##
## Sein Zeiger läuft und läuft. Der Stun hält ihn an (Kind "Stunnable"): Steht er dann auf der Zahl
## aus den Werten - in der Fabrik ist es immer die Sechs -, schnappt das Schloss auf und bleibt auf
## (is_on). Sonst läuft er nach dem Stun weiter, jedes Mal ein wenig langsamer. Die Lampe (Kind
## "Lamp") leuchtet grün, solange er richtig steht.
## Sein Kind SwitchCue öffnet damit eine Tür (Door), ein MissionCue meldet es einer Mission; dass es
## auf ist, merkt sich sein Kind "Persistent".
## Ob es aufgeht, entscheidet nur dieses Schloss - auch später im Mehrspieler.
## Werte: data/world/time_lock_door.tres.
##
## Abschalten: Knoten löschen - die Tür auf seinem Kanal bleibt zu, bis ihr Kanal leer ist.

## Auf (is_on) oder zu - das hört der SwitchCue.
signal state_changed(is_on: bool)
## Der Zeiger steht richtig: Es ist auf.
signal solved
## Daneben, um so viele Stunden.
signal missed(hours_off: float)

## Stunden auf dem Zifferblatt.
const HOURS := 12.0

## Werte-Datei.
@export var settings: TimeLockSettings
## Dort steht der Zeiger am Anfang.
@export_range(0.0, 12.0, 0.5) var start_hour := 0.0

## Ist es auf?
var is_on := false
## So oft ging es schon daneben.
var misses := 0

# Wo der Zeiger steht, in Stunden.
var _hour := 0.0
var _turn_time := 5.0

@onready var _hand := get_node_or_null("Face/Hand") as Node2D
@onready var _lamp := get_node_or_null("Lamp") as Sprite2D
@onready var _stunnable := get_node_or_null("Stunnable") as Stunnable


func _ready() -> void:
	if settings == null:
		push_warning("TimeLock %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = TimeLockSettings.new()
	_hour = fposmod(start_hour, HOURS)
	_turn_time = settings.turn_time
	if _stunnable != null:
		_stunnable.stunned.connect(_on_stunned)
	else:
		push_warning("TimeLock %s: Das Kind Stunnable fehlt - es geht nie auf." % name)
	_show()


func _physics_process(delta: float) -> void:
	if is_on or (_stunnable != null and _stunnable.is_stunned()):
		return
	_hour = fposmod(_hour + HOURS * delta / maxf(_turn_time, 0.1), HOURS)
	_show()


## Wo der Zeiger gerade steht, in Stunden.
func get_hour() -> float:
	return _hour


## So viele Stunden fehlen bis zur richtigen Zahl; negativ: Er ist schon vorbei.
func hours_to_goal() -> float:
	return wrapf(settings.goal_hour - _hour, -HOURS * 0.5, HOURS * 0.5)


## Steht der Zeiger gerade richtig?
func is_right() -> bool:
	return absf(hours_to_goal()) <= settings.tolerance


## Zustand für den Spielstand: ob es auf ist.
func get_saved_state() -> Dictionary:
	return {"open": true} if is_on else {}


func apply_saved_state(data: Dictionary) -> void:
	if data.get("open") == true and not is_on:
		_open()


func _on_stunned(_seconds: float) -> void:
	if is_on:
		return
	if is_right():
		_open()
		solved.emit()
		return
	misses += 1
	_turn_time = minf(_turn_time * settings.easier_factor, maxf(settings.slowest_turn, settings.turn_time))
	missed.emit(hours_to_goal())


func _open() -> void:
	is_on = true
	_hour = settings.goal_hour
	_show()
	state_changed.emit(true)


func _show() -> void:
	if _hand != null:
		_hand.rotation = _hour / HOURS * TAU
	if _lamp != null:
		# Bild 0 rot, 1 grün.
		_lamp.frame = 1 if is_on or is_right() else 0
