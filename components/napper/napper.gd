class_name Napper
extends Node2D
## Napper - ein leichter Schläfer, der immer wieder kurz aufwacht (L3c): Ochs am Berg.
##
## Hängt als Kind "Napper" an einem Ding, etwa am König auf seinem Thron, und wechselt nach
## start() zwischen schlafen, sich regen - die Warnung - und wach sein. Ist er wach, sieht
## er in seinem Gebiet (area, ein Territory) jeden, der sich bewegt, und sendet spotted;
## wer stillsteht, fällt ihm nicht auf. Verlangt er Kleider (costume_id), sieht er jeden
## sofort, der sie nicht trägt. Lärm im Gebiet verkürzt seinen Schlaf - wer schleicht, macht
## keinen. Versteckte, unsichtbare und tote Figuren sieht er nicht.
## Was danach geschieht, entscheidet sein Ding. stop() beendet das Spiel: Er schläft tief.
## Er sieht nur - Schaden macht er keinen. Im Mehrspieler sieht er jede Figur für sich.
## Werte: eine Datei aus dem Bauplan NapperSettings, etwa data/npcs/king_nap.tres.
##
## Abschalten: Knoten löschen - es schläft niemand.

## Er schläft ein.
signal fell_asleep
## Er regt sich - gleich wacht er auf.
signal stirred
## Er ist wach und schaut.
signal woke_up
## Er hat jemanden ertappt.
signal spotted(player: Node2D)
## Er macht etwas anderes; für Bilder und Anzeigen.
signal mode_changed(mode: Mode)

enum Mode { OFF, SLEEPING, STIRRING, AWAKE, DEEP }
## Anzeigenamen, in der Reihenfolge von Mode.
const MODE_NAMES: Array[String] = ["wach und beschäftigt", "schläft", "regt sich", "schaut!", "schläft tief"]

## Werte-Datei.
@export var settings: NapperSettings
## Hier merkt er etwas. Leer: überall - besser ein Gebiet wählen.
@export var area: Territory
## Diese Verkleidung nimmt er hin, etwa "servant". Leer: jeden, der stillsteht.
@export var costume_id: StringName = &""

var mode := Mode.OFF

var _left := 0.0
# Wo jede Figur im letzten Schritt stand, je Spieler.
var _places := {}


func _ready() -> void:
	if settings == null:
		push_warning("Napper an %s: keine Werte-Datei gesetzt, nutze Standardwerte." % get_parent().name)
		settings = NapperSettings.new()


func _physics_process(delta: float) -> void:
	if mode == Mode.OFF or mode == Mode.DEEP:
		return
	var is_loud := false
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player == null:
			continue
		var speed := _speed_of(player, delta)
		if not _notices(player):
			continue
		if speed > settings.loud_speed and not _is_sneaking(player):
			is_loud = true
		if mode == Mode.AWAKE and _left < settings.awake_time - settings.react_time and _is_suspicious(player, speed):
			# Er bleibt wach, bis sein Ding entschieden hat - meist mit start().
			_set_mode(Mode.OFF)
			spotted.emit(player)
			return
	_left -= delta * (settings.noise_factor if is_loud and mode == Mode.SLEEPING else 1.0)
	if _left <= 0.0:
		_next()


## Er schläft ein, und das Spiel beginnt (von vorn).
func start() -> void:
	_fall_asleep()


## Er schläft tief und merkt nichts mehr (is_deep) - oder er ist beschäftigt.
func stop(is_deep := true) -> void:
	var was_asleep := mode == Mode.SLEEPING or mode == Mode.DEEP
	_set_mode(Mode.DEEP if is_deep else Mode.OFF)
	if is_deep and not was_asleep:
		fell_asleep.emit()


## Schaut er gerade?
func is_awake() -> bool:
	return mode == Mode.AWAKE


func _next() -> void:
	match mode:
		Mode.SLEEPING:
			_left = settings.stir_time
			_set_mode(Mode.STIRRING)
			stirred.emit()
		Mode.STIRRING:
			_left = settings.awake_time
			_set_mode(Mode.AWAKE)
			woke_up.emit()
		Mode.AWAKE:
			_fall_asleep()


func _fall_asleep() -> void:
	_left = randf_range(settings.sleep_min, maxf(settings.sleep_min, settings.sleep_max))
	_set_mode(Mode.SLEEPING)
	fell_asleep.emit()


# Wie schnell diese Figur gerade ist - an ihrem Weg gemessen, so zählt auch der Dash.
func _speed_of(player: Node2D, delta: float) -> float:
	var key := player.get_instance_id()
	var before: Vector2 = _places.get(key, player.global_position)
	_places[key] = player.global_position
	return before.distance_to(player.global_position) / maxf(delta, 0.0001)


# Kann er diese Figur überhaupt bemerken?
func _notices(player: Node2D) -> bool:
	if player.get("is_dead") == true or Perception.is_out_of_sight(player):
		return false
	return area == null or area.contains(player.global_position)


func _is_suspicious(player: Node2D, speed: float) -> bool:
	return speed > settings.still_speed or (costume_id != &"" and not Disguise.is_dressed_as(player, costume_id))


func _is_sneaking(player: Node2D) -> bool:
	return player.has_method("is_sneaking") and player.call("is_sneaking") == true


func _set_mode(new_mode: Mode) -> void:
	mode = new_mode
	mode_changed.emit(mode)
	EventBus.debug_value_changed.emit(String(get_parent().name), MODE_NAMES[mode])
