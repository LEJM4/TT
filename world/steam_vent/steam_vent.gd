class_name SteamVent
extends Node2D
## SteamVent - eine Düse, aus der heisser Dampf zischt (L4b).
##
## Ihr Ort ist die Öffnung; von dort geht der Strahl in ihre Richtung (direction). Sie arbeitet
## im Takt: Ruhe, dann zischt es leise und kleine Wölkchen kommen, dann schiesst der Dampf
## heraus. Wer darin steht, nimmt Schaden und wird zu der Seite gestossen, von der er kam - zu
## früh loslaufen lohnt sich nicht. Mehrere Düsen hintereinander gehen mit start_offset wie eine
## Welle.
## Ist rest_time in den Werten 0, zischt es ohne Pause: Da kommt man nur mit dem Stun vorbei.
## Der hält das Ventil an (Kind "Stunnable"): Was stillsteht, tut nichts. Danach zischt sie erst
## wieder leise, bevor es heiss wird.
## Der Schaden läuft wie bei jeder Waffe über Hitbox, Hurtbox und Health.
## Werte: data/world/steam_vent.tres.
##
## Abschalten: Knoten löschen - dort ist nur noch Luft.

## Dampf kommt (is_on) oder nicht.
signal state_changed(is_on: bool)
## Er hat jemanden erwischt.
signal scalded(actor: Node)

enum Phase { REST, WARN, BLOW, STILL }
enum Heading { RIGHT, LEFT, UP, DOWN }

const VECTORS: Array[Vector2] = [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]
## Zittertakt des Ventils, je Sekunde.
const SHAKE_RATE := 30.0
## So lange verweht der Strahl am Ende, in Sekunden.
const FADE_TIME := 0.18

## Werte-Datei.
@export var settings: SteamVentSettings
## Dorthin geht der Strahl.
@export var direction := Heading.DOWN
## So viele Sekunden ist sie dem Takt voraus - für Düsen, die nacheinander zischen.
@export_range(0.0, 20.0, 0.05) var start_offset := 0.0

## Was sie gerade tut.
var phase := Phase.REST
## Kommt gerade heisser Dampf?
var is_on := false

var _clock := 0.0

@onready var _turn := get_node_or_null("Turn") as Node2D
@onready var _jet := get_node_or_null("Turn/Jet") as AnimatedSprite2D
@onready var _puff := get_node_or_null("Turn/Puff") as AnimatedSprite2D
@onready var _hitbox := get_node_or_null("Turn/Hitbox") as Hitbox
@onready var _valve := get_node_or_null("Valve") as Node2D
@onready var _stunnable := get_node_or_null("Stunnable") as Stunnable
@onready var _valve_home := _valve.position if _valve != null else Vector2.ZERO


func _ready() -> void:
	if settings == null:
		push_warning("SteamVent %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = SteamVentSettings.new()
	# Alles unter "Turn" ist nach unten gemalt und dreht sich mit.
	if _turn != null:
		_turn.rotation = VECTORS[direction].angle() - PI * 0.5
	if _hitbox != null:
		_hitbox.damage = settings.damage
		_hitbox.hit_interval = settings.hit_interval
		_hitbox.hit_landed.connect(_on_hit_landed)
	if _stunnable != null:
		_stunnable.stunned.connect(func(_seconds: float) -> void: _enter(Phase.STILL))
		_stunnable.recovered.connect(func() -> void: _enter(Phase.WARN))
	if _jet != null:
		_jet.modulate.a = 0.0
		_jet.play()
	if _puff != null:
		_puff.play()
	_begin()


func _physics_process(delta: float) -> void:
	_clock += delta
	match phase:
		Phase.REST:
			if _clock >= settings.rest_time:
				_enter(Phase.WARN)
		Phase.WARN:
			if _clock >= settings.warn_time:
				_enter(Phase.BLOW)
		Phase.BLOW:
			# Ohne Ruhe hört es nie auf.
			if settings.rest_time > 0.0 and _clock >= settings.blow_time:
				_enter(Phase.REST)


func _process(delta: float) -> void:
	if _jet != null:
		_jet.modulate.a = move_toward(_jet.modulate.a, 1.0 if is_on else 0.0, delta / FADE_TIME)
		_jet.visible = _jet.modulate.a > 0.01
	if _puff != null:
		_puff.visible = phase == Phase.WARN
	if _valve != null:
		var shakes := phase == Phase.WARN or phase == Phase.BLOW
		_valve.position = _valve_home + (Vector2(0.5 if int(_clock * SHAKE_RATE) % 2 == 0 else -0.5, 0.0) if shakes else Vector2.ZERO)


## So lange dauert ein ganzer Durchgang, in Sekunden.
func get_cycle_time() -> float:
	return settings.rest_time + settings.warn_time + settings.blow_time


## So lange ist noch Ruhe, in Sekunden; 0: Es zischt schon oder gleich. Für Prüfungen.
func get_rest_left() -> float:
	return maxf(settings.rest_time - _clock, 0.0) if phase == Phase.REST else 0.0


# Der Takt beim Start: start_offset sagt, wie weit er schon ist.
func _begin() -> void:
	if settings.rest_time <= 0.0:
		_enter(Phase.BLOW)
		return
	var place := fposmod(start_offset, get_cycle_time())
	if place < settings.rest_time:
		_enter(Phase.REST)
	elif place < settings.rest_time + settings.warn_time:
		place -= settings.rest_time
		_enter(Phase.WARN)
	else:
		place -= settings.rest_time + settings.warn_time
		_enter(Phase.BLOW)
	_clock = place


func _enter(next: Phase) -> void:
	phase = next
	_clock = 0.0
	var blows := phase == Phase.BLOW
	if _hitbox != null:
		if blows:
			_hitbox.activate()
		else:
			_hitbox.deactivate()
	if blows != is_on:
		is_on = blows
		state_changed.emit(is_on)


func _on_hit_landed(hurtbox: Hurtbox) -> void:
	var actor := hurtbox.get_parent() as Node2D
	if actor == null:
		return
	var knockback := actor.get_node_or_null("Knockback") as Knockback
	if knockback != null and settings.push_distance > 0.0:
		# Quer zum Strahl, zu der Seite, auf der er steht.
		var forward := VECTORS[direction]
		var side := Vector2(-forward.y, forward.x)
		var off := (actor.global_position - global_position).dot(side)
		knockback.push(side * (settings.push_distance if off >= 0.0 else -settings.push_distance), settings.push_time)
	scalded.emit(actor)
