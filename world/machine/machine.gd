class_name Machine
extends StaticBody2D
## Machine - eine Maschine, die läuft, bis der Stun sie anhält (L4a).
##
## Ihr Bild (Kind "Picture", ein AnimatedSprite2D) bewegt sich, solange sie läuft. Trifft sie der
## Stun (Kind "Stunnable"), bleibt es stehen, und is_on ist aus; für Maschinen dauert das drei
## Sekunden statt zwei (time_factor am Stunnable). Kurz bevor sie wieder anläuft, zittert sie -
## so sieht man, dass die Zeit knapp wird.
## Was stillsteht, tut nichts: Wer Schaden macht oder etwas festhält, fragt is_on oder hört auf
## state_changed. Mehrere Maschinen zugleich prüft ein StillCue.
##
## Abschalten: Knoten löschen.

## Sie läuft (is_on) oder steht.
signal state_changed(is_on: bool)

## Zittertakt vor dem Anlaufen, je Sekunde.
const SHAKE_RATE := 26.0

## So lange vorher zittert sie, in Sekunden.
@export_range(0.0, 3.0, 0.05) var warn_time := 0.7
## So weit, in Pixeln.
@export_range(0.0, 3.0, 0.25) var warn_shake := 0.5
## Läuft jede ein wenig anders los, damit gleiche Maschinen nicht im Gleichschritt gehen?
@export var random_start := true

## Läuft sie gerade?
var is_on := true

var _clock := 0.0
var _home := Vector2.ZERO

@onready var _picture := get_node_or_null("Picture") as AnimatedSprite2D
@onready var _stunnable := get_node_or_null("Stunnable") as Stunnable


func _ready() -> void:
	if _picture != null:
		_home = _picture.position
		_picture.play()
		if random_start and _picture.sprite_frames != null:
			_picture.frame = randi() % maxi(_picture.sprite_frames.get_frame_count(_picture.animation), 1)
	if _stunnable != null:
		_stunnable.stunned.connect(func(_seconds: float) -> void: _set_running(false))
		_stunnable.recovered.connect(func() -> void: _set_running(true))


func _process(delta: float) -> void:
	if is_on or _picture == null or _stunnable == null:
		return
	if _stunnable.get_time_left() > warn_time:
		return
	_clock += delta
	_picture.position = _home + Vector2(warn_shake if int(_clock * SHAKE_RATE) % 2 == 0 else -warn_shake, 0.0)


func _set_running(running: bool) -> void:
	if is_on == running:
		return
	is_on = running
	if _picture != null:
		_picture.position = _home
		if running:
			_picture.play()
		else:
			_picture.pause()
	state_changed.emit(is_on)
