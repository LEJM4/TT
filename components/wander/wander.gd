class_name Wander
extends Node
## Wander - lässt seine Figur von selbst gehen (N2): Statisten, später auch NPCs,
## mit denen man spricht.
##
## Hängt als Kind "Wander" an einer Figur ohne Physik, die er selbst verschiebt
## (ein Node2D) - etwa dem Statisten Wanderer. Die Figur geht
##   - von Wegpunkt zu Wegpunkt: route ist ein Knoten, seine Kinder (Marker2D) sind
##     die Wegpunkte in ihrer Reihenfolge. Mit back_and_forth geht sie hin und
##     zurück, sonst im Kreis. Wegpunkte setzt und verschiebt man im Editor wie jeden
##     Knoten. Sie beginnt beim nächsten.
##   - ohne route im Umkreis: zu zufälligen Punkten in area (einem Revier, Territory)
##     oder im Kreis roam_radius um ihren Startpunkt. Ohne alles bleibt sie stehen.
## An jedem Punkt bleibt sie zwischen pause_min und pause_max Sekunden stehen und
## schaut sich um. Den Weg um Hindernisse findet ihr Geschwister "Navigator" (N1);
## Ziele in Wasser oder Felsen rückt er auf den nächsten Punkt, den man erreicht.
## Ohne Navigator geht sie geradewegs - auch durch Wände, sie hat keine Kollision.
## Steht eine Spielfigur oder ein Begleiter vor ihr im Weg, wartet sie und schaut sie
## an; ist der Weg nach block_wait noch zu, kehrt sie um.
## Nacht: Hat die Figur ein Geschwister "DayGate" (DayPhaseGate, nur Bescheid
## sagen), geht sie, sobald es nicht mehr aktiv ist, zu sleep_spot und bleibt dort,
## mit Blick zu sleep_look_at, etwa zum Lagerfeuer. Wird es wieder aktiv, geht sie
## weiter. Beginnt das Level in der Nacht, steht sie gleich dort. Ohne sleep_spot
## bleibt sie nachts stehen, wo sie ist.
## Blickrichtung: Hat die Figur den Wert "facing", setzt er ihn; ihr CharacterView
## zeigt dann Richtung und Laufbilder.
## enabled aus hält die Figur an, wo sie ist - etwa später für ein Gespräch -; an
## geht sie weiter.
## Er verschiebt nur seine Figur und entscheidet sonst nichts. Jeder Rechner lässt
## seine Figuren selbst gehen; der Spielstand merkt sich nichts davon.
## Werte: data/npcs/wander.tres (WanderSettings).
##
## Abschalten: Knoten löschen - die Figur steht still.

## Die Figur ist an einem Wegpunkt oder Punkt im Umkreis angekommen.
signal arrived(point: Vector2)

## Zustände, wie state sie nennt.
const WALK := &"walk"
const PAUSE := &"pause"
const WAIT := &"wait"
const TO_SLEEP := &"to_sleep"
const SLEEP := &"sleep"
## Ab so wenigen Pixeln ist ein Punkt erreicht.
const ARRIVE_DISTANCE := 0.5
## Blickrichtungen beim Umschauen.
const LOOKS: Array[Vector2] = [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.UP]
## So oft wird höchstens gewürfelt, um einen Punkt im Umkreis zu finden.
const ROAM_TRIES := 16
## Ein Punkt im Umkreis, der so weit im Hindernis liegt, zählt nicht, in Pixeln.
const ROAM_SNAP := 2.0
## Kleinster Schritt in einem Revier ohne Umkreis, in Pixeln.
const AREA_MIN_STEP := 24.0

## Werte-Datei: Tempo, Pausen, Umschauen, Warten.
@export var settings: WanderSettings
## Knoten mit den Wegpunkten als Kindern (Marker2D), in ihrer Reihenfolge. Leer: Umkreis.
@export var route: Node2D
## Hin und zurück (an), sonst im Kreis vom letzten wieder zum ersten Wegpunkt.
@export var back_and_forth := true
## Ohne route: streift in diesem Revier. Geht vor roam_radius.
@export var area: Territory
## Ohne route und area: streift so weit um ihren Startpunkt, in Pixeln. 0: steht.
@export var roam_radius := 0.0
## Schlafplatz für die Nacht. Leer: Sie bleibt nachts stehen, wo sie ist.
@export var sleep_spot: Node2D
## Dorthin blickt sie am Schlafplatz, etwa zum Lagerfeuer. Leer: nach unten.
@export var sleep_look_at: Node2D
## Geht die Figur? Aus: Sie bleibt stehen, wo sie ist.
@export var enabled := true

## Was die Figur gerade tut: "walk", "pause", "wait", "to_sleep" oder "sleep".
var state: StringName = PAUSE
## Wohin sie gerade geht.
var target := Vector2.ZERO

var _body: Node2D
var _navigator: Navigator
var _gate: DayPhaseGate
var _has_facing := false
var _home := Vector2.ZERO
var _index := -1
var _step := 1
var _timer := 0.0
var _look_timer := 0.0
# Richtung, in die sie geht - danach fragt auch das Warten.
var _direction := Vector2.DOWN
# Richtung, in die sie schaut.
var _facing := Vector2.DOWN
var _before_wait: StringName = WALK
var _started := false


func _ready() -> void:
	if settings == null:
		push_warning("Wander %s: keine Werte-Datei gesetzt, nutze Standardwerte." % get_path())
		settings = WanderSettings.new()
	_body = get_parent() as Node2D
	if _body == null:
		push_warning("Wander %s: Die Figur ist kein Node2D - sie geht nicht." % get_path())
		set_physics_process(false)
		return
	_navigator = _body.get_node_or_null("Navigator") as Navigator
	_gate = _body.get_node_or_null("DayGate") as DayPhaseGate
	_has_facing = _body.get("facing") is Vector2
	# Erst wenn die Figur sich eingerichtet hat - ein Statist setzt Weg und
	# Schlafplatz in seinem eigenen _ready.
	_start.call_deferred()


func _physics_process(delta: float) -> void:
	if not _started or not enabled:
		return
	match state:
		WALK, TO_SLEEP:
			_walk(delta)
		PAUSE:
			_pause_step(delta)
		WAIT:
			_wait_step(delta)


## Ist die Figur gerade nachts an ihrem Schlafplatz oder auf dem Weg dorthin?
func is_resting() -> bool:
	return state == SLEEP or state == TO_SLEEP or (state == WAIT and _before_wait == TO_SLEEP)


## Die Wegpunkte von route in der Welt, in ihrer Reihenfolge.
func get_route_points() -> PackedVector2Array:
	var points := PackedVector2Array()
	if route == null:
		return points
	for child in route.get_children():
		var marker := child as Node2D
		if marker != null:
			points.append(marker.global_position)
	return points


## Ihr Startpunkt - die Mitte des Umkreises.
func get_home() -> Vector2:
	return _home


func _start() -> void:
	if _started or not is_inside_tree():
		return
	_started = true
	_home = _body.global_position
	if _gate != null:
		_gate.active_changed.connect(_on_gate_changed)
		if not _gate.is_active():
			# Nachts beginnt sie gleich am Schlafplatz - wie die Ameisen im Bau.
			if sleep_spot != null:
				_body.global_position = sleep_spot.global_position
			_go_to_sleep_state()
			return
	_begin_pause()


func _begin_pause() -> void:
	state = PAUSE
	_timer = randf_range(settings.pause_min, maxf(settings.pause_min, settings.pause_max))
	_look_timer = settings.look_interval


func _pause_step(delta: float) -> void:
	_timer -= delta
	_look_timer -= delta
	if _look_timer <= 0.0:
		_look_timer = settings.look_interval
		_look_around()
	if _timer <= 0.0:
		_walk_to(_next_target(), WALK)


func _wait_step(delta: float) -> void:
	var blocker := _blocker(_direction)
	if blocker == null:
		state = _before_wait
		return
	_face(blocker.global_position - _body.global_position)
	_timer -= delta
	if _timer > 0.0:
		return
	if _before_wait == TO_SLEEP:
		# Zum Schlafplatz will sie trotzdem: Sie wartet, bis der Weg frei ist.
		_timer = settings.block_wait
		return
	_walk_to(_turn_around(), WALK)


func _walk(delta: float) -> void:
	var here := _body.global_position
	if here.distance_to(target) <= ARRIVE_DISTANCE:
		_arrive()
		return
	var point := target
	if _navigator != null and _navigator.enabled:
		point = _navigator.next_point(target)
		if _navigator.has_area() and _navigator.is_navigation_finished():
			# Näher heran führt kein Weg.
			_arrive()
			return
	var to := point - here
	var length := to.length()
	if length < 0.001:
		return
	_direction = to / length
	if _blocker(_direction) != null:
		_before_wait = state
		_timer = settings.block_wait
		state = WAIT
		return
	_face(_direction)
	_body.global_position = here + _direction * minf(settings.speed * delta, length)


func _arrive() -> void:
	if state == TO_SLEEP:
		_go_to_sleep_state()
		return
	arrived.emit(_body.global_position)
	_begin_pause()


func _walk_to(point: Vector2, new_state: StringName) -> void:
	target = _reachable(point)
	if _navigator != null:
		_navigator.reset()
	state = new_state


func _go_to_sleep_state() -> void:
	state = SLEEP
	if sleep_look_at != null:
		_face(sleep_look_at.global_position - _body.global_position)
	else:
		_face(Vector2.DOWN)


func _on_gate_changed(now_active: bool) -> void:
	if not _started:
		return
	if now_active:
		if is_resting():
			# Vom Schlafplatz aus geht es zum nächsten Wegpunkt.
			_index = -1
			_begin_pause()
		return
	if sleep_spot == null:
		_go_to_sleep_state()
		return
	_walk_to(sleep_spot.global_position, TO_SLEEP)


# Das nächste Ziel: der nächste Wegpunkt, sonst ein Punkt im Umkreis.
func _next_target() -> Vector2:
	var points := get_route_points()
	if points.is_empty():
		return _roam_point()
	if _index < 0:
		_index = _nearest_index(points)
	else:
		_index = _advance(_index, points.size())
	return points[_index]


# Im Weg: zurück zum vorigen Wegpunkt, im Umkreis ein anderer Punkt.
func _turn_around() -> Vector2:
	var points := get_route_points()
	if points.is_empty():
		return _roam_point()
	if _index < 0:
		_index = _nearest_index(points)
		return points[_index]
	if back_and_forth:
		_step = -_step
		_index = _advance(_index, points.size())
	else:
		_index = posmod(_index - 1, points.size())
	return points[_index]


func _advance(index: int, count: int) -> int:
	if count <= 1:
		return 0
	if not back_and_forth:
		return (index + 1) % count
	if index + _step < 0 or index + _step >= count:
		_step = -_step
	return index + _step


func _nearest_index(points: PackedVector2Array) -> int:
	var here := _body.global_position
	var best := 0
	for i in points.size():
		if here.distance_squared_to(points[i]) < here.distance_squared_to(points[best]):
			best = i
	return best


# Ein zufälliger Punkt im Revier oder Umkreis, den man erreicht und der nicht zu nah liegt.
func _roam_point() -> Vector2:
	var here := _body.global_position
	if area == null and roam_radius <= 0.0:
		return here
	var min_step := AREA_MIN_STEP if area != null else roam_radius * settings.roam_min_share
	for _try in ROAM_TRIES:
		var point := Vector2.ZERO
		if area != null:
			point = area.random_point()
		else:
			point = _home + Vector2.from_angle(randf() * TAU) * roam_radius * sqrt(randf())
		var reachable := _reachable(point)
		if reachable.distance_to(point) > ROAM_SNAP:
			continue
		if reachable.distance_to(here) < min_step:
			continue
		return reachable
	return here


# Ein Ziel, das man erreicht: mit Fläche der nächste Punkt darauf.
func _reachable(point: Vector2) -> Vector2:
	if _navigator == null:
		return point
	return _navigator.closest_point(point)


# Steht eine Spielfigur oder ein Begleiter vor ihr, in Richtung direction?
func _blocker(direction: Vector2) -> Node2D:
	var here := _body.global_position
	for group: StringName in [&"players", &"companions"]:
		for node in get_tree().get_nodes_in_group(group):
			var other := node as Node2D
			if other == null or other == _body or not other.is_visible_in_tree():
				continue
			var offset := other.global_position - here
			var along := offset.dot(direction)
			if along <= 0.0 or along > settings.block_distance:
				continue
			if absf(offset.cross(direction)) <= settings.block_width:
				return other
	return null


func _look_around() -> void:
	var choices: Array[Vector2] = []
	for look in LOOKS:
		if look.dot(_facing) < 0.9:
			choices.append(look)
	_face(choices.pick_random())


# Nur der Blick - die Richtung des Gehens bleibt.
func _face(direction: Vector2) -> void:
	if direction.length_squared() < 0.0001:
		return
	_facing = direction.normalized()
	if _has_facing:
		_body.set("facing", _facing)
