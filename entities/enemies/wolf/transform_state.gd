extends EnemyState
## Transform - die Verwandlung des Wolfs (T2): zum Werwolf oder zurück.
##
## Er steht still, ist nicht zu treffen und nicht zu betäuben. Sein Bild wechselt
## immer schneller zwischen beiden Gestalten - transform_flickers Mal -, in der
## zweiten Hälfte zittert er (transform_shake). Nach transform_time Sekunden
## (WolfSettings) gilt die neue Gestalt, die Staubwolke steigt auf (Signal
## transformed des Wolfs), und es geht weiter: als Werwolf mit "Patrol" - Streifen -,
## als Wolf mit "Calm". Den Ton des Heulens bringt A3.
## data["to_beast"]: true - er wird zum Werwolf; false - zurück zum Wolf.
## Gestartet vom Wolf selbst, wenn die Tageszeit wechselt oder der Fluch bricht.

## Zittertakt: so oft je Sekunde springt das Bild hin und her.
const SHAKE_RATE := 24.0

var _wolf: Wolf
var _to_beast := false
var _time := 0.0
var _duration := 1.5


func _ready() -> void:
	super()
	_wolf = enemy as Wolf
	if _wolf == null:
		push_warning("Transform: '%s' gehört zu keinem Wolf." % name)


func enter(_previous: StringName, data: Dictionary) -> void:
	enemy.stop()
	_time = 0.0
	_to_beast = data.get("to_beast", false) == true
	if _wolf == null:
		return
	_duration = maxf(_wolf.settings.transform_time, 0.0)
	_wolf.begin_transformation(_to_beast)


func physics_update(delta: float) -> void:
	enemy.stop()
	if _wolf == null:
		return
	_time += delta
	var progress := 1.0
	if _duration > 0.0:
		progress = clampf(_time / _duration, 0.0, 1.0)
	if progress >= 1.0:
		_wolf.finish_transformation(_to_beast)
		return
	# Immer schneller hin und her: Die Zahl der Wechsel wächst mit dem Quadrat der Zeit.
	var flips := int(progress * progress * float(_wolf.settings.transform_flickers))
	_wolf.show_form(_to_beast if flips % 2 == 1 else not _to_beast)
	var shake := 0.0
	if progress >= 0.5 and _wolf.settings.transform_shake > 0.0:
		shake = _wolf.settings.transform_shake
		if int(_time * SHAKE_RATE) % 2 == 1:
			shake = -shake
	_wolf.shake_view(shake)
