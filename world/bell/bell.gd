class_name Bell
extends StaticBody2D
## Bell - eine Bronzeglocke (L2b): Trifft sie etwas, läutet sie, und das hört man weit.
##
## Jeder Treffer - Wurf, Hieb, Explosion - lässt sie schwingen (Kind Hurtbox). Sie meldet
## rung und macht ein lautes Geräusch (EventBus.noise_made): Wer Ohren hat, kommt nachsehen.
## Ein Schalter ist sie nebenbei: Nach dem Läuten ist sie an (is_on, Signal state_changed) und
## öffnet mit dem Kind SwitchCue ein Gitter (Door) auf dessen Kanal. Mit ring_time 0 bleibt
## sie an, und das merkt sich ihr Kind Persistent; sonst geht sie nach so vielen Sekunden
## wieder aus - so lange schwingt sie, immer schwächer, und schlägt alle toll_pause Sekunden
## noch einmal. Man sieht ihr an, wie viel Zeit bleibt, und wer nachsehen kommt, bleibt da.
## Sie gehört zur Gruppe "bounce_targets": Wer von Bronze abprallt und fast trifft, trifft.
## Ob sie läutet, entscheidet nur ring() - die eine Stelle für den Mehrspieler.
## Werte: data/world/bell*.tres.
##
## Abschalten: Knoten löschen - Gitter auf ihrem Kanal bleiben, wie sie sind.

## Sie schlägt: beim Treffer und danach immer wieder, solange sie auf Zeit an ist.
signal rung
## Sie ist an oder wieder aus - das melden SwitchCue und Persistent weiter.
signal state_changed(is_on: bool)

## Werte-Datei.
@export var settings: BellSettings

## Ist sie an? Ohne ring_time bleibt sie es für immer.
var is_on := false

var _time_left := 0.0
var _toll_left := 0.0
var _swing_left := 0.0
var _swing_time := 1.0
var _clock := 0.0

@onready var _body := get_node_or_null("Body") as Node2D
@onready var _hurtbox := get_node_or_null("Hurtbox") as Hurtbox
@onready var _health := get_node_or_null("Health") as Health


func _ready() -> void:
	if settings == null:
		push_warning("Bell %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = BellSettings.new()
	if _hurtbox != null:
		_hurtbox.add_to_group(Reflector.TARGET_GROUP)
		_hurtbox.hit_received.connect(func(_damage: float, _direction: Vector2) -> void: ring())


func _physics_process(delta: float) -> void:
	_swing(delta)
	if not is_on or settings.ring_time <= 0.0:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		is_on = false
		state_changed.emit(false)
		return
	_toll_left -= delta
	if settings.toll_pause > 0.0 and _toll_left <= 0.0:
		_toll()


## Lässt sie läuten.
func ring() -> void:
	if _health != null:
		# Sie geht nie kaputt.
		_health.reset.call_deferred()
	_time_left = settings.ring_time
	_swing_time = maxf(settings.ring_time, settings.swing_time)
	_swing_left = _swing_time
	_clock = 0.0
	_toll()
	if not is_on:
		is_on = true
		state_changed.emit(true)


# Ein Schlag: weithin zu hören.
func _toll() -> void:
	_toll_left = settings.toll_pause
	EventBus.noise_made.emit(global_position, ViewSettings.tiles(settings.noise_tiles), self)
	rung.emit()


## So lange bleibt sie noch an, in Sekunden; ohne ring_time 0.
func time_left() -> float:
	return maxf(_time_left, 0.0) if is_on else 0.0


## Zeigt ein Tipp noch dorthin? Nur, solange sie nicht an ist.
func is_hint_target() -> bool:
	return not is_on


func get_saved_state() -> Dictionary:
	return {"on": true} if is_on and settings.ring_time <= 0.0 else {}


func apply_saved_state(data: Dictionary) -> void:
	if data.get("on") == true and settings.ring_time <= 0.0:
		is_on = true
		state_changed.emit(true)


# Sie schwingt erst weit, dann immer weniger.
func _swing(delta: float) -> void:
	if _body == null or _swing_left <= 0.0:
		return
	_swing_left = maxf(_swing_left - delta, 0.0)
	_clock += delta
	var strength := _swing_left / _swing_time
	_body.rotation_degrees = sin(_clock * settings.swing_speed) * settings.swing_angle * strength
