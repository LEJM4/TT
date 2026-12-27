class_name BoulderThrower
extends Node2D
## BoulderThrower - jemand wirft Felsbrocken (L2a): der Zyklop auf seiner Insel, aus der Ferne.
##
## Alle pause_min bis pause_max Sekunden fliegt ein Brocken von hier in das Gebiet zone, etwa
## in die Hafeneinfahrt. Beim Betreten des Levels saust nach greeting_delay Sekunden der erste
## nach greeting - über die Köpfe der Neuankömmlinge hinweg, aber nur, wenn dort jemand ist.
## throw_at() wirft sofort, etwa für eine kurze Szene. Ist das Kind "Condition"
## (MissionCondition) erfüllt, hört er auf zu werfen.
## Wer wirft, zeigt das Kind "Figure" (AnimatedSprite2D) mit den Animationen "idle" und
## "throw": Erst holt er aus (windup), dann fliegt der Brocken.
## Die Brocken sind Kulisse und verletzen niemanden; jeder Rechner lässt sie selbst fliegen.
##
## Abschalten: Knoten löschen - es ist Ruhe.

## Er hat geworfen: Der Brocken landet bei target.
signal thrown(target: Vector2)

## Der Brocken (Boulder).
@export var boulder_scene: PackedScene
## Hierhin wirft er. Leer: nur auf Zuruf.
@export var zone: Territory
## Kürzeste Pause zwischen zwei Würfen, in Sekunden.
@export_range(0.5, 120.0, 0.5) var pause_min := 8.0
## Längste Pause, in Sekunden.
@export_range(0.5, 120.0, 0.5) var pause_max := 16.0
## So lange holt er aus, in Sekunden.
@export_range(0.0, 5.0, 0.05) var windup := 0.35
## Ziel des ersten Wurfs beim Betreten des Levels. Leer: keiner.
@export var greeting: Node2D
## So lange nach dem Betreten kommt er, in Sekunden.
@export_range(0.0, 20.0, 0.1) var greeting_delay := 1.0
## So nah muss dafür jemand am Weg des Brockens sein, in Pixeln.
@export_range(16.0, 2000.0, 1.0) var greeting_distance := 200.0

@export_group("Kurze Szene")
## Blickt jemand über diesen LookCue hierher, wirft er für ihn einen Brocken. Leer: nie.
@export var show_cue: LookCue
## Dorthin fliegt er dann - knapp daneben. Leer: irgendwohin im Gebiet zone.
@export var show_target: Node2D
## So lange nach dem Blick, in Sekunden: Die Kamera muss erst ankommen.
@export_range(0.0, 5.0, 0.1) var show_delay := 0.9

var _wait := 0.0
var _greeting_left := -1.0
var _show_left := -1.0
# Er holt gerade aus: noch so lange, und dorthin.
var _windup_left := -1.0
var _target := Vector2.ZERO

@onready var _condition := get_node_or_null("Condition") as MissionCondition
@onready var _figure := get_node_or_null("Figure") as AnimatedSprite2D


func _ready() -> void:
	_wait = randf_range(pause_min, maxf(pause_min, pause_max))
	if greeting != null:
		_greeting_left = greeting_delay
	if show_cue != null:
		show_cue.looked.connect(func(_player_id: int) -> void: _show_left = show_delay)
	if _figure != null:
		_figure.animation_finished.connect(func() -> void: _figure.play(&"idle"))


func _physics_process(delta: float) -> void:
	if _windup_left >= 0.0:
		_windup_left -= delta
		if _windup_left < 0.0:
			_launch()
		return
	if not is_throwing():
		return
	if _show_left >= 0.0:
		_show_left -= delta
		if _show_left < 0.0:
			throw_at(show_target.global_position if show_target != null else _somewhere())
	if _greeting_left >= 0.0:
		_greeting_left -= delta
		if _greeting_left < 0.0 and _is_someone_near(greeting.global_position):
			throw_at(greeting.global_position)
	if zone == null:
		return
	_wait -= delta
	if _wait <= 0.0:
		throw_at(_somewhere())


## Wirft er noch - oder ist seine Bedingung erfüllt?
func is_throwing() -> bool:
	return _condition == null or not _condition.is_met


## Wirft einen Brocken nach target, sobald er ausgeholt hat. Danach gilt wieder die Pause.
func throw_at(target: Vector2) -> void:
	_wait = randf_range(pause_min, maxf(pause_min, pause_max))
	_target = target
	_windup_left = windup
	if _figure != null:
		_figure.play(&"throw")


func _launch() -> void:
	_windup_left = -1.0
	if boulder_scene == null:
		return
	var boulder := boulder_scene.instantiate() as Boulder
	if boulder == null:
		push_warning("BoulderThrower: Die Wurzel der Szene ist kein Boulder.")
		return
	add_child(boulder)
	boulder.launch(global_position, _target)
	thrown.emit(_target)


func _somewhere() -> Vector2:
	return zone.random_point() if zone != null else global_position


func _is_someone_near(point: Vector2) -> bool:
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player == null:
			continue
		var closest := Geometry2D.get_closest_point_to_segment(player.global_position, global_position, point)
		if closest.distance_to(player.global_position) <= greeting_distance:
			return true
	return false
