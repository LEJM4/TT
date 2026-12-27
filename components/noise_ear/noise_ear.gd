class_name NoiseEar
extends Node2D
## NoiseEar - Ohren für laute Geräusche (L2b): Glocken, Aufschläge, Explosionen.
##
## Hängt als Kind an einem Gegner. Ist ein Geräusch (EventBus.noise_made) bis hierher zu hören
## und liegt es in seinem Revier (Enemy.territory), meldet er heard mit dem Ort - und der
## Gegner geht in den Zustand state_name seines Zustandsautomaten, etwa "Investigate"
## (investigate_state.gd), sofern er gerade in einem Zustand aus listening_states ist: Wer
## jemanden verfolgt, lässt sich nicht ablenken.
## Schritte hört er nicht - dafür ist Perception da. Leises überhört er (min_tiles), sonst
## drehte er sich nach jedem Wurfstern um, der von hinten heransurrt.
##
## Abschalten: Knoten löschen - er lässt sich nicht mehr ablenken.

## Er hat etwas gehört, am Ort at.
signal heard(at: Vector2)

## In diesen Zustand geht er dann, mit {"point": Ort}.
@export var state_name: StringName = &"Investigate"
## Nur in diesen Zuständen horcht er auf.
@export var listening_states: Array[StringName] = [&"Patrol", &"Return", &"Search", &"Investigate"]
## Leiser als so viele Kacheln: Das überhört er. Ein Wurfstern surrt 1,75 weit.
@export_range(0.0, 20.0, 0.25) var min_tiles := 3.0
## So gut hört er: Faktor auf die Reichweite des Geräuschs.
@export_range(0.0, 4.0, 0.05) var sharpness := 1.0

var _enemy: Enemy


func _ready() -> void:
	_enemy = get_parent() as Enemy
	if _enemy == null:
		push_warning("NoiseEar %s: hängt an keinem Gegner." % name)
		return
	EventBus.noise_made.connect(_on_noise_made)


func _on_noise_made(origin: Vector2, reach: float, maker: Node) -> void:
	if maker == _enemy or _enemy.is_dead or _enemy.is_stunned() or reach < ViewSettings.tiles(min_tiles):
		return
	if _enemy.global_position.distance_to(origin) > reach * sharpness or not _enemy.is_in_territory(origin):
		return
	heard.emit(origin)
	if _enemy.brain != null and _enemy.brain.current_name in listening_states:
		_enemy.brain.transition_to(state_name, {"point": origin})
