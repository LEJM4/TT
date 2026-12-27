class_name NightLight
extends PointLight2D
## NightLight - ein Licht, das mit der Dunkelheit angeht (T1).
##
## Benutzung: night_light.tscn als Kind an ein Ding hängen - Zeitkapsel, Lagerfeuer,
## Spielfigur - und im Inspektor Farbe (color), Reichweite (texture_scale: 1 ist ein
## Kreis mit 64 Pixeln Radius) und volle Stärke (full_energy) wählen. Am Tag ist es
## aus, am Abend geht es langsam an, nachts leuchtet es voll, am Morgen geht es aus -
## nach der Dunkelheit aus EventBus.day_time_changed. Drinnen (RoomAmbient) leuchtet
## es so stark, wie es dort dunkel ist - in der Höhle immer. Ohne Uhr ist Tag: Es
## bleibt aus, außer drinnen. flicker lässt es flackern wie ein Feuer.
## Es hellt nur die Welt auf; Anzeigen mit dem Material "Unshaded" und die Bildebenen
## von HUD und Fenstern bleiben, wie sie sind. Wenige Lichter je Bild halten das
## Spiel schnell. Rein fürs Auge - es entscheidet nichts.
##
## Abschalten: Knoten löschen.

## Stärke bei voller Dunkelheit.
@export_range(0.0, 4.0, 0.05) var full_energy := 1.0
## Flackern wie bei einem Feuer: 0 ruhig, 0,15 deutlich.
@export_range(0.0, 0.5, 0.01) var flicker := 0.0

var _outside_darkness := 0.0
var _time := 0.0
# Reichweite ohne Zuschlag, so wie sie in der Szene steht; kleiner 0: noch nicht gemerkt.
var _own_scale := -1.0


func _enter_tree() -> void:
	# Schon hier: Die Ausrüstung kann vor dem Licht bereit sein und einen Zuschlag setzen.
	if _own_scale < 0.0:
		_own_scale = texture_scale


func _ready() -> void:
	# Mehrere Feuer flackern nicht im Gleichtakt.
	_time = randf() * 10.0
	EventBus.day_time_changed.connect(_on_day_time_changed)
	EventBus.day_time_requested.emit()
	_update()


func _process(delta: float) -> void:
	_time += delta
	_update()


## Wie dunkel es gerade an diesem Licht ist: drinnen die Dunkelheit des Raums,
## draußen die der Uhr.
func get_darkness() -> float:
	var ambient := RoomAmbient.find_at(get_tree(), global_position)
	if ambient != null:
		return ambient.darkness
	return _outside_darkness


## Lässt das Licht weiter reichen, etwa mit einer Laterne als Anhänger (L2a): 0,5 heißt um
## die Hälfte weiter, 0 wie in der Szene.
func set_reach_bonus(share: float) -> void:
	texture_scale = _own_scale * (1.0 + maxf(share, 0.0))


func _on_day_time_changed(_seconds: float, _phase: StringName, darkness: float) -> void:
	_outside_darkness = darkness


func _update() -> void:
	var strength := full_energy * get_darkness()
	if flicker > 0.0 and strength > 0.0:
		strength *= 1.0 + flicker * 0.5 * (sin(_time * 7.3) + sin(_time * 12.1 + 1.7))
	energy = maxf(strength, 0.0)
	enabled = energy > 0.001
