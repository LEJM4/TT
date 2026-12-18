class_name Companion
extends CharacterBody2D
## Companion - ein Begleiter, der einer Spielfigur folgt (L1a), etwa der Bär.
##
## Erzeugt wird er nur vom CompanionSpawner des Levels, nie von Hand ins Level
## gelegt: Wer sich angeschlossen hat, steht in GameState und erscheint in jedem
## Level und in der Zeitkapsel neben der Spielfigur, auch nach Tod und Laden.
## Er folgt seiner Figur (leader_id): Ist sie weiter als follow_distance weg, geht
## er los, näher als stop_distance bleibt er stehen und blickt zu ihr. Ist sie weit
## voraus, holt er im Laufschritt auf. Hängt er fest oder ist sie weiter als
## warp_distance weg, springt er neben sie - ebenso, wenn sie durch einen
## Durchgang geht (EventBus.player_teleported).
## Wegfindung (N1): Mit dem Kind Navigator geht er den Weg um Wände, Felsen und
## Wasser herum, zu ihr und zum Platz der Begrüßung. Springen muss er dann nur
## noch, wenn sie sehr weit weg ist oder kein Weg zu ihr führt.
## Beim ersten Erscheinen begrüßt er sie (greet): Er stellt sich greet_distance
## neben sie, auf ihre Höhe, und beide stehen sich gegenüber; dann zeigt das
## Dialogfenster das Gespräch greeting über das Kind TalkAction - die Figur blickt
## dabei zu ihm (TalkFacing). Solange er auf sie zuläuft, steht sie still
## (EventBus.menu_changed, wie bei einem offenen Fenster).
## Die Werte stehen in einer CompanionStats-Datei, etwa data/companions/bear.tres.
## Er liegt auf der Kollisions-Ebene 9 "companion": Niemand stößt an ihn, eine
## MissionArea kann ihn erkennen. Er selbst hält an "world" und "water" an.
## Steht in der Gruppe "companions". Im Online-Spiel folgt er seiner Figur; wer
## sich angeschlossen hat, entscheidet nur GameState.
## Debug-Zeile mit seinem Namen, etwa "Bär": "folgt S1" oder "begrüßt S1".
##
## Kinder und was ohne sie passiert:
##   PlaceholderView  Bild       - ohne: Er ist unsichtbar.
##   TalkAction       Begrüßung  - ohne: Er begrüßt nicht und folgt gleich.
##   Navigator        Wegfindung - ohne: Er geht geradewegs und springt, wenn er
##                    hängen bleibt, wie vor N1.
## Ein Bild aus einem Skin bekommt er später mit dem Baustein CharacterView als
## Kind (components/character_view/) - der liest facing und das Tempo.
##
## Abschalten: den CompanionSpawner aus dem LevelFrame löschen - dann erscheint
## kein Begleiter.

## Er hat seine Figur begrüßt und folgt ihr jetzt.
signal greeted(player_id: int)

## Was er gerade tut.
enum Mode { FOLLOW, GREET }

## Abstand des Richtungspunkts von der Mitte, in Pixeln - nur beim Platzhalter.
const FACING_DOT_DISTANCE := 9.0
## Kantenlänge des Richtungspunkts, in Pixeln.
const FACING_DOT_SIZE := 3.0
## Hierhin, von der Figur aus gemessen, setzt er sich beim Springen - der erste
## freie Platz gilt.
const SPOT_OFFSETS: Array[Vector2] = [
	Vector2(-20, 6), Vector2(20, 6), Vector2(0, 20), Vector2(0, -20),
	Vector2(-28, -12), Vector2(28, -12), Vector2(-36, 0), Vector2(36, 0),
]
## Langsamer als so viele Pixel pro Sekunde gilt er beim Gehen als festgehalten.
const STUCK_SPEED := 8.0
## So viele Sekunden wartet er nach der Bitte um das Gespräch auf das Dialogfenster.
const TALK_WAIT := 2.0
## So nah am Platz für die Begrüßung gilt er als angekommen, in Pixeln.
const GREET_ARRIVAL := 3.0

## Werte-Datei mit Tempo und Abständen.
@export var stats: CompanionStats
## Das Gespräch bei der Begrüßung, meist eine Zeile. Leer: keine Begrüßung.
@export var greeting: DialogData
## Name für die Debug-Zeile, etwa "Bär". Leer: der Name des Knotens.
@export var title := ""

## Kennung aus data/companions/companions.tres, etwa "bear" - setzt der CompanionSpawner.
var companion_id: StringName = &""
## Die Spielfigur, der er folgt.
var leader_id := 1
## Was er gerade tut.
var mode := Mode.FOLLOW
## Blickrichtung - ein CharacterView liest sie.
var facing := Vector2.DOWN

var _walking := false
var _stuck_time := 0.0
var _greet_time := 0.0
var _talk_pending := false
var _talking := false
var _locked_id := 0
var _last_report := ""

@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _navigator := get_node_or_null("Navigator") as Navigator


func _ready() -> void:
	if stats == null:
		push_warning("Companion %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		stats = CompanionStats.new()
	add_to_group("companions")
	EventBus.player_teleported.connect(_on_player_teleported)
	if _talk != null:
		_talk.talk_started.connect(_on_talk_started)
		_talk.talk_finished.connect(_on_talk_finished)


func _exit_tree() -> void:
	# Fällt er mitten in der Begrüßung weg, darf die Figur nicht stehen bleiben.
	_unlock_leader()


func _physics_process(delta: float) -> void:
	var leader := _leader()
	if leader == null:
		_brake(delta)
		move_and_slide()
		_report()
		return
	var to_leader := leader.global_position - global_position
	var distance := to_leader.length()
	if mode == Mode.GREET:
		_greet_step(leader, to_leader, distance, delta)
	else:
		_follow_step(leader, to_leader, distance, delta)
	move_and_slide()
	_turn(to_leader)
	_check_stuck(leader, delta)
	_report()


## Folgt ab jetzt der Spielfigur player_id.
func follow(player_id: int) -> void:
	leader_id = player_id
	mode = Mode.FOLLOW


## Läuft zur Spielfigur player_id und begrüßt sie; bis dahin steht sie still.
func greet(player_id: int) -> void:
	leader_id = player_id
	mode = Mode.GREET
	_greet_time = 0.0
	_talk_pending = false
	_talking = false
	_lock_leader()


## Setzt ihn auf den ersten freien Platz neben center.
func place_near(center: Vector2) -> void:
	global_position = find_free_spot(center)
	velocity = Vector2.ZERO
	_stuck_time = 0.0
	if _navigator != null:
		_navigator.reset()


## Der erste freie Platz neben center, an dem sein Körper nicht an "world" oder
## "water" stößt; findet sich keiner, center selbst.
func find_free_spot(center: Vector2) -> Vector2:
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null or shape_node.shape == null or not is_inside_tree():
		return center + SPOT_OFFSETS[0]
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape_node.shape
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	var space := get_world_2d().direct_space_state
	for offset in SPOT_OFFSETS:
		query.transform = Transform2D(0.0, center + offset + shape_node.position)
		if space.intersect_shape(query, 1).is_empty():
			return center + offset
	return center


## Begrüßt er gerade seine Figur?
func is_greeting() -> bool:
	return mode == Mode.GREET


func _draw() -> void:
	# Der Richtungspunkt gehört zum Platzhalter, wie bei der Spielfigur.
	var placeholder := get_node_or_null("PlaceholderView") as CanvasItem
	if placeholder == null or not placeholder.visible:
		return
	var half := FACING_DOT_SIZE * 0.5
	var corner := facing * FACING_DOT_DISTANCE - Vector2(half, half)
	draw_rect(Rect2(corner, Vector2(FACING_DOT_SIZE, FACING_DOT_SIZE)), Color.WHITE)


func _follow_step(leader: Node2D, to_leader: Vector2, distance: float, delta: float) -> void:
	if distance > stats.warp_distance:
		place_near(leader.global_position)
		_walking = false
		return
	if _walking and distance < stats.stop_distance:
		_walking = false
	elif not _walking and distance > stats.follow_distance:
		_walking = true
	if not _walking:
		_brake(delta)
		return
	var speed := stats.run_speed if distance > stats.run_distance else stats.walk_speed
	var way := _way_to(leader.global_position, to_leader)
	velocity = velocity.move_toward(way.normalized() * speed, stats.acceleration * delta)


func _greet_step(leader: Node2D, _to_leader: Vector2, distance: float, delta: float) -> void:
	if _talk_pending or _talking:
		_brake(delta)
		return
	_greet_time += delta
	# Er stellt sich seitlich neben die Figur, auf ihre Höhe - so stehen sich beide gegenüber.
	var to_spot := _greet_spot(leader) - global_position
	if to_spot.length() <= GREET_ARRIVAL:
		_begin_talk(leader)
		return
	if _greet_time > stats.greet_timeout:
		# Kommt er nicht hin, springt er neben die Figur und begrüßt sie dort.
		place_near(leader.global_position)
		_begin_talk(leader)
		return
	if distance <= stats.greet_distance + GREET_ARRIVAL and get_real_velocity().length() < STUCK_SPEED and _greet_time > 0.5:
		# Steht etwas im Weg, begrüßt er sie von dort, wo er ist.
		_begin_talk(leader)
		return
	var speed := minf(stats.walk_speed, to_spot.length() / maxf(delta, 0.001))
	var way := _way_to(_greet_spot(leader), to_spot)
	velocity = velocity.move_toward(way.normalized() * speed, stats.acceleration * delta)


# Der Platz für die Begrüßung: greet_distance links oder rechts neben der Figur -
# auf der Seite, von der er kommt.
func _greet_spot(leader: Node2D) -> Vector2:
	var side := -1.0 if global_position.x <= leader.global_position.x else 1.0
	return leader.global_position + Vector2(side * stats.greet_distance, 0.0)


func _begin_talk(leader: Node2D) -> void:
	velocity = Vector2.ZERO
	_turn(leader.global_position - global_position)
	if _talk == null or greeting == null or not _talk.talk(leader, greeting):
		_finish_greeting()
		return
	_talk_pending = true
	# Ist das Dialogfenster belegt, kommt keine Antwort - dann folgt er ohne Begrüßung.
	get_tree().create_timer(TALK_WAIT, false).timeout.connect(_on_talk_wait_over)


func _finish_greeting() -> void:
	_talk_pending = false
	_talking = false
	_unlock_leader()
	if mode != Mode.GREET:
		return
	mode = Mode.FOLLOW
	greeted.emit(leader_id)


func _on_talk_started(_player_id: int) -> void:
	_talk_pending = false
	_talking = true
	# Jetzt hält das Dialogfenster die Figur an.
	_unlock_leader()


func _on_talk_finished(_player_id: int, _completed: bool) -> void:
	_finish_greeting()


func _on_talk_wait_over() -> void:
	if _talk_pending and not _talking:
		_finish_greeting()


func _on_player_teleported(player_id: int, at: Vector2) -> void:
	var leader := _leader()
	if leader == null or leader.get("player_id") != player_id:
		return
	place_near(at)
	_walking = false


func _check_stuck(leader: Node2D, delta: float) -> void:
	if mode != Mode.FOLLOW or not _walking or get_real_velocity().length() > STUCK_SPEED:
		_stuck_time = 0.0
		return
	_stuck_time += delta
	if _stuck_time > stats.stuck_time:
		place_near(leader.global_position)
		_walking = false


# Richtung zum Ziel: mit Navigator der nächste Punkt des Weges, sonst geradewegs.
func _way_to(goal: Vector2, straight: Vector2) -> Vector2:
	if _navigator == null:
		return straight
	var way := _navigator.next_point(goal) - global_position
	if way.length() < 0.5:
		return straight
	return way


func _brake(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, stats.friction * delta)


# Blickt in Laufrichtung; im Stehen zur Figur.
func _turn(to_leader: Vector2) -> void:
	var look := velocity
	if look.length() < 5.0:
		look = to_leader
	if look.length() < 0.5:
		return
	var new_facing := look.normalized()
	if new_facing.is_equal_approx(facing):
		return
	facing = new_facing
	queue_redraw()


# Die Spielfigur mit leader_id; gibt es sie nicht, die mit der kleinsten Nummer.
func _leader() -> Node2D:
	var fallback: Node2D = null
	var fallback_id := 0
	for node in get_tree().get_nodes_in_group("players"):
		var id: Variant = node.get("player_id")
		if not id is int:
			continue
		if int(id) == leader_id:
			return node as Node2D
		if fallback == null or int(id) < fallback_id:
			fallback = node as Node2D
			fallback_id = int(id)
	return fallback


func _lock_leader() -> void:
	if _locked_id != 0:
		return
	_locked_id = leader_id
	EventBus.menu_changed.emit(_locked_id, true)


func _unlock_leader() -> void:
	if _locked_id == 0:
		return
	var player_id := _locked_id
	_locked_id = 0
	EventBus.menu_changed.emit(player_id, false)


func _report() -> void:
	var text := ("begrüßt S%d" % leader_id) if mode == Mode.GREET else ("folgt S%d" % leader_id)
	if text == _last_report:
		return
	_last_report = text
	EventBus.debug_value_changed.emit(title if not title.is_empty() else String(name), text)
