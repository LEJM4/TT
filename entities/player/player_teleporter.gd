class_name PlayerTeleporter
extends Node
## PlayerTeleporter - versetzt Spielfiguren an einen anderen Ort im selben Level
## (A4), etwa durch einen Durchgang in eine Höhle.
##
## Hört auf EventBus.teleport_requested(player_id, target): Das Bild blendet aus,
## die Figur mit dieser Nummer steht danach am Ziel, dann blendet es wieder ein.
## Solange steht die Figur still - er meldet menu_changed wie ein offenes Fenster -,
## und Esc öffnet kein Pausenmenü. Steht sie am Ziel, meldet er player_teleported:
## Ihre Kamera springt mit, statt hinüberzugleiten. Danach nimmt er für diese Figur
## lock_time Sekunden lang keinen neuen Wunsch an - so geht es an einem Durchgang
## nicht hin und her. Während eines Szenenwechsels versetzt er niemanden.
## Die Überblendung liegt auf einer eigenen Bildebene (Kind Cover, 115: über dem
## Fadenkreuz, unter dem Szenenwechsel) und hängt nicht an der Pause; ihre Dauer
## kommt aus den Reisedaten (fade_time), wie beim Szenenwechsel.
## Er entscheidet nichts über die Welt: Er setzt nur den Ort der Figur, jede Figur
## für sich. Im Online-Spiel bittet später der Gastgeber darum.
##
## Abschalten: Knoten löschen - Durchgänge führen dann nirgends hin.

## Gruppe der Spielfiguren.
const PLAYERS_GROUP := &"players"
## Dauer der Überblendung ohne Reisedaten, in Sekunden.
const DEFAULT_FADE_TIME := 0.25
## Pause zwischen Versetzen und Einblenden, damit Raum und Kamera den neuen Ort kennen.
const SETTLE_TIME := 0.05

## Reisedaten mit der Dauer der Überblendung (fade_time), dieselben wie beim Szenenwechsel.
@export var travel: TravelSettings
## So viele Sekunden nach der Ankunft nimmt er für dieselbe Figur keinen neuen Wunsch an.
@export_range(0.0, 3.0, 0.05) var lock_time := 0.5

# Figuren, die gerade versetzt werden oder noch gesperrt sind: player_id -> true.
var _busy := {}
# So viele Überblendungen laufen gerade.
var _fading := 0

@onready var _cover := get_node_or_null("Cover/Black") as ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _cover != null:
		_cover.color.a = 0.0
	EventBus.teleport_requested.connect(_on_teleport_requested)


func _input(event: InputEvent) -> void:
	# Während der Überblendung öffnet Esc kein Pausenmenü.
	if _fading > 0 and event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()


## Wird diese Figur gerade versetzt, oder ist sie noch gesperrt?
func is_busy(player_id: int) -> bool:
	return _busy.has(player_id)


func _on_teleport_requested(player_id: int, target: Vector2) -> void:
	if _busy.has(player_id) or _find_player(player_id) == null:
		return
	var manager := get_node_or_null("/root/SceneManager")
	if manager != null and manager.call("is_changing"):
		return
	_busy[player_id] = true
	_fading += 1
	EventBus.menu_changed.emit(player_id, true)
	var time := _fade_time()
	# Die Abfolge hängt an diesem Knoten: Fällt er mit der Szene weg, endet sie still.
	var tween := create_tween()
	if _cover != null and time > 0.0:
		tween.tween_property(_cover, "color:a", 1.0, time)
	tween.tween_callback(_place.bind(player_id, target))
	tween.tween_interval(SETTLE_TIME)
	if _cover != null and time > 0.0:
		tween.tween_property(_cover, "color:a", 0.0, time)
	tween.tween_callback(_arrived.bind(player_id))
	if lock_time > 0.0:
		tween.tween_interval(lock_time)
	tween.tween_callback(_unlock.bind(player_id))


# Setzt die Figur ans Ziel - die eine Stelle, an der ein Durchgang sie bewegt.
func _place(player_id: int, target: Vector2) -> void:
	var player := _find_player(player_id)
	if player == null:
		return
	player.global_position = target
	var body := player as CharacterBody2D
	if body != null:
		body.velocity = Vector2.ZERO
	EventBus.player_teleported.emit(player_id, target)


func _arrived(player_id: int) -> void:
	_fading = maxi(_fading - 1, 0)
	EventBus.menu_changed.emit(player_id, false)


func _unlock(player_id: int) -> void:
	_busy.erase(player_id)


func _fade_time() -> float:
	if travel == null:
		return DEFAULT_FADE_TIME
	return maxf(travel.fade_time, 0.0)


func _find_player(player_id: int) -> Node2D:
	for node in get_tree().get_nodes_in_group(PLAYERS_GROUP):
		if node.get("player_id") == player_id:
			return node as Node2D
	return null
