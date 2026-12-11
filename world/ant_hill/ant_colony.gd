class_name AntColony
extends Node2D
## AntColony - die Ameisen eines Haufens: am Tag über die Ameisenstraße und zurück (T4).
##
## Hängt als Kind am Ameisenhaufen (AntHill). Beim Erscheinen würfelt er sechs bis
## zwölf Ameisen. Ist sein Kind "DayGate" (DayPhaseGate mit Morgen und Tag, nur
## Bescheid sagen) aktiv, verlassen sie nacheinander den Bau - mit kleinen Abständen,
## so laufen sie als Kolonne - und laufen die Linie in trail bis zum letzten Punkt, holen
## dort einen Krümel, kehren um und tragen ihn heim; nach einer kurzen Rast geht es
## wieder los. Hin- und Rückweg liegen ein Pixel neben der Linie, sie schlängeln sich ein
## wenig. Ohne Linie laufen sie zu einem Punkt in der Nähe. Am Abend laufen alle heim,
## nachts bleiben sie im Bau. Beginnt er am Tag - etwa nach Laden oder Tod -, sind sie
## schon unterwegs.
## Aufscheuchen: Kommt eine Figur, die sich bewegt (Gruppen und Tempo in den Werten),
## einer Ameise zu nahe, stiebt sie davon, bleibt kurz stehen und findet nach ein, zwei
## Sekunden zur Straße zurück. Über eine Figur, die still steht, laufen sie hinweg.
## Flach am Boden, unter allen Figuren (Ebene -4), ohne Kollision, nicht angreifbar.
## Rein fürs Auge: Jeder Rechner lässt seine Ameisen selbst laufen, sie entscheiden
## nichts. Die Werte stehen in data/animals/ants.tres (AntSettings).
##
## Abschalten: Knoten löschen - ein Haufen ohne Ameisen. Ohne DayGate laufen sie immer,
## auch nachts.

## Im Bau.
const HOME := 0
## Auf der Straße, hin oder zurück.
const WALK := 1
## Am Ende der Straße, beim Krümel.
const PICKUP := 2
## Aufgescheucht, auf der Flucht.
const FLEE := 3
## Nach der Flucht, still.
const CALM := 4
## Auf dem Weg zurück zur Straße.
const BACK_TO_TRAIL := 5
## Kürzere Stücke der Linie werden übersprungen, in Pixeln.
const MIN_SEGMENT := 2.0
## So viele Sekunden laufen die Ameisen beim Erscheinen am Tag im Voraus.
const WARM_UP_SECONDS := 40.0
## In diesen Schritten, in Sekunden.
const WARM_UP_STEP := 0.1
## Am Eingang und am Ende laufen sie auf so vielen Pixeln zur Linie zusammen.
const MERGE_DISTANCE := 6.0
## So schnell wechselt eine Ameise auf die andere Seite der Linie, in Pixeln je Sekunde.
const LANE_CHANGE_SPEED := 4.0

## Werte und Aussehen der Ameisen.
@export var settings: AntSettings
## Die Ameisenstraße; der Haufen selbst ist diese Linie. Leer: zu einem Punkt in der Nähe.
@export var trail: Line2D
## Der Eingang des Baus, vom Haufen aus, in Pixeln: Hier kommen sie heraus.
@export var entrance := Vector2(0.0, -6.0)

var _ants: Array[Ant] = []
var _active := true
var _points := PackedVector2Array()
var _lengths := PackedFloat32Array()
var _total := 0.0
var _departure := 0.0
var _clock := 0.0
## Figuren, die sich gerade bewegen: ihr Ort, vom Haufen aus.
var _movers := PackedVector2Array()
## Wo jede Figur im letzten Schritt stand - Kennung des Knotens -> Ort in der Welt.
var _last_seen := {}

@onready var _gate := get_node_or_null("DayGate") as DayPhaseGate


## Eine Ameise: wo sie ist, wohin sie läuft, ob sie einen Krümel trägt.
class Ant:
	var state := 0
	var timer := 0.0
	## Weg vom Eingang auf der Linie, in Pixeln.
	var distance := 0.0
	## 1 hinaus, -1 heim.
	var direction := 1
	var carrying := false
	var speed := 12.0
	## Abstand zur Linie, gleitet zur Seite ihrer Richtung.
	var side := 0.0
	var phase := 0.0
	var spot := Vector2.ZERO
	var heading := Vector2.RIGHT
	var flight := Vector2.ZERO


func _ready() -> void:
	if settings == null:
		push_warning("AntColony: keine Werte (settings) - der Haufen hat keine Ameisen.")
		set_physics_process(false)
		return
	_build_path()
	for _i in settings.roll_count():
		var ant := Ant.new()
		ant.speed = settings.roll_speed()
		ant.phase = randf() * TAU
		ant.timer = settings.roll_time(settings.rest_time_min, settings.rest_time_max)
		ant.spot = entrance
		_ants.append(ant)
	if _gate != null:
		_active = _gate.is_active()
		_gate.active_changed.connect(_on_active_changed)
	if _active:
		_warm_up()
	queue_redraw()


func _physics_process(delta: float) -> void:
	_clock += delta
	_track_movers(delta)
	_advance_all(delta, true)
	queue_redraw()


## So viele Ameisen hat der Haufen.
func get_ant_count() -> int:
	return _ants.size()


## So viele Ameisen sind gerade draußen.
func count_outside() -> int:
	return _count_in([WALK, PICKUP, FLEE, CALM, BACK_TO_TRAIL])


## So viele laufen gerade auf der Straße oder holen am Ende ihren Krümel.
func count_on_trail() -> int:
	return _count_in([WALK, PICKUP])


## So viele sind gerade aufgescheucht - auf der Flucht, still oder auf dem Weg zurück.
func count_scattered() -> int:
	return _count_in([FLEE, CALM, BACK_TO_TRAIL])


## So viele tragen gerade einen Krümel heim.
func count_carrying() -> int:
	var count := 0
	for ant in _ants:
		if ant.state != HOME and ant.carrying:
			count += 1
	return count


## Die Länge der Straße vom Eingang bis zum Ende, in Pixeln.
func get_trail_length() -> float:
	return _total


## Die Punkte der Straße in der Welt, vom Eingang bis zum Ende.
func get_trail_points() -> PackedVector2Array:
	var result := PackedVector2Array()
	for point in _points:
		result.append(to_global(point))
	return result


## Die Orte der Ameisen draußen, in der Welt.
func get_ant_positions() -> PackedVector2Array:
	var result := PackedVector2Array()
	for ant in _ants:
		if ant.state != HOME:
			result.append(to_global(ant.spot))
	return result


## Dürfen die Ameisen gerade hinaus - am Morgen und am Tag?
func is_active() -> bool:
	return _active


func _on_active_changed(is_active_now: bool) -> void:
	_active = is_active_now
	if _active:
		# Am Morgen geht die erste sofort los, die anderen nach und nach.
		_departure = 0.0


func _count_in(states: Array) -> int:
	var count := 0
	for ant in _ants:
		if states.has(ant.state):
			count += 1
	return count


# Baut die Straße: vom Eingang über die Punkte der Linie, in eigenen Koordinaten.
func _build_path() -> void:
	_points = PackedVector2Array([entrance])
	if trail != null:
		for index in trail.get_point_count():
			var point := to_local(trail.to_global(trail.get_point_position(index)))
			if point.distance_to(_points[_points.size() - 1]) >= MIN_SEGMENT:
				_points.append(point)
	if _points.size() < 2:
		var away := Vector2.RIGHT.rotated(randf() * TAU) * settings.fallback_tiles * 16.0
		_points.append(entrance + away)
	_lengths = PackedFloat32Array([0.0])
	for index in range(1, _points.size()):
		_lengths.append(_lengths[index - 1] + _points[index - 1].distance_to(_points[index]))
	_total = _lengths[_lengths.size() - 1]


# Am Tag erschienen: Die Ameisen laufen schon eine Weile, ohne Figuren.
func _warm_up() -> void:
	_departure = 0.0
	var steps := int(WARM_UP_SECONDS / WARM_UP_STEP)
	for _i in steps:
		_advance_all(WARM_UP_STEP, false)


# Merkt sich, welche Figuren sich gerade bewegen und wo sie sind.
func _track_movers(delta: float) -> void:
	_movers.clear()
	var seen := {}
	for group in settings.scare_groups:
		for node in get_tree().get_nodes_in_group(group):
			var body := node as Node2D
			if body == null or not body.is_inside_tree():
				continue
			var id := body.get_instance_id()
			var now := body.global_position
			if _last_seen.has(id) and delta > 0.0:
				var before: Vector2 = _last_seen[id]
				if now.distance_to(before) / delta >= settings.scare_speed:
					_movers.append(to_local(now))
			seen[id] = now
	_last_seen = seen


func _advance_all(delta: float, may_scare: bool) -> void:
	if _active:
		_departure -= delta
		if _departure <= 0.0:
			var ready_ant := _next_to_leave()
			if ready_ant != null:
				_leave(ready_ant)
				_departure = settings.roll_time(settings.departure_gap_min, settings.departure_gap_max)
	for ant in _ants:
		if may_scare and _scare(ant):
			continue
		_step(ant, delta)


# Die Ameise im Bau, die am längsten gerastet hat; null, wenn keine bereit ist.
func _next_to_leave() -> Ant:
	var best: Ant = null
	for ant in _ants:
		if ant.state == HOME and ant.timer <= 0.0 and (best == null or ant.timer < best.timer):
			best = ant
	return best


func _leave(ant: Ant) -> void:
	ant.state = WALK
	ant.distance = 0.0
	ant.direction = 1
	ant.carrying = false
	ant.side = 0.0
	ant.spot = entrance


func _step(ant: Ant, delta: float) -> void:
	match ant.state:
		HOME:
			ant.timer -= delta
		WALK:
			if not _active and ant.direction > 0:
				ant.direction = -1
			ant.distance += ant.speed * delta * ant.direction
			if ant.direction > 0 and ant.distance >= _total:
				ant.distance = _total
				ant.state = PICKUP
				ant.timer = settings.roll_time(settings.pickup_time_min, settings.pickup_time_max)
			elif ant.direction < 0 and ant.distance <= 0.0:
				_arrive_home(ant)
				return
			_follow_trail(ant, delta)
		PICKUP:
			ant.timer -= delta
			if ant.timer <= 0.0 or not _active:
				ant.carrying = true
				ant.direction = -1
				ant.state = WALK
			_follow_trail(ant, delta)
		FLEE:
			ant.timer -= delta
			ant.spot += ant.flight * delta
			if ant.timer <= 0.0:
				ant.state = CALM
				ant.timer = settings.roll_time(settings.calm_time_min, settings.calm_time_max)
		CALM:
			ant.timer -= delta
			if ant.timer <= 0.0:
				ant.state = BACK_TO_TRAIL
		BACK_TO_TRAIL:
			if not _active and ant.direction > 0:
				ant.direction = -1
			var target := _trail_spot(ant.distance, ant.side, ant.phase)
			var way := target - ant.spot
			var reach := ant.speed * settings.return_speed_factor * delta
			if way.length() <= reach:
				ant.spot = target
				ant.state = WALK
			else:
				ant.spot += way.normalized() * reach
				ant.heading = way


func _arrive_home(ant: Ant) -> void:
	ant.state = HOME
	ant.distance = 0.0
	ant.direction = 1
	ant.carrying = false
	ant.spot = entrance
	ant.timer = settings.roll_time(settings.rest_time_min, settings.rest_time_max)


# Auf der Straße: Ort und Blick aus dem Weg, die Seite gleitet zur Richtung.
func _follow_trail(ant: Ant, delta: float) -> void:
	ant.side = move_toward(ant.side, settings.lane_offset * ant.direction, LANE_CHANGE_SPEED * delta)
	ant.spot = _trail_spot(ant.distance, ant.side, ant.phase)
	ant.heading = _tangent_at(ant.distance) * ant.direction


# Der Ort auf der Straße bei distance, mit Seite und Schlängeln; am Eingang und am Ende
# laufen alle auf der Linie zusammen.
func _trail_spot(distance: float, side: float, phase: float) -> Vector2:
	var tangent := _tangent_at(distance)
	var normal := tangent.orthogonal()
	var sway := sin(distance / settings.wiggle_length * TAU + phase) * settings.wiggle
	var merge := clampf(minf(distance, _total - distance) / MERGE_DISTANCE, 0.0, 1.0)
	return _point_at(distance) + normal * (side + sway) * merge


func _segment_at(distance: float) -> int:
	for index in range(1, _lengths.size()):
		if distance <= _lengths[index]:
			return index
	return _lengths.size() - 1


func _point_at(distance: float) -> Vector2:
	var index := _segment_at(distance)
	var start := _lengths[index - 1]
	var length := _lengths[index] - start
	if length <= 0.0:
		return _points[index]
	return _points[index - 1].lerp(_points[index], clampf((distance - start) / length, 0.0, 1.0))


func _tangent_at(distance: float) -> Vector2:
	var index := _segment_at(distance)
	var line := _points[index] - _points[index - 1]
	return line.normalized() if line.length_squared() > 0.0 else Vector2.RIGHT


# Kommt eine Figur, die sich bewegt, zu nahe, stiebt die Ameise davon.
func _scare(ant: Ant) -> bool:
	if ant.state == HOME or ant.state == FLEE or _movers.is_empty():
		return false
	var radius := settings.scare_radius()
	for mover in _movers:
		var away := ant.spot - mover
		if away.length() > radius:
			continue
		if away.length_squared() < 0.01:
			away = Vector2.RIGHT.rotated(randf() * TAU)
		var flight := away.normalized().rotated(randf_range(-0.6, 0.6))
		ant.flight = flight * settings.flee_speed * randf_range(0.8, 1.2)
		ant.heading = flight
		ant.state = FLEE
		ant.timer = settings.roll_time(settings.flee_time_min, settings.flee_time_max)
		return true
	return false


func _draw() -> void:
	if settings == null:
		return
	for ant in _ants:
		if ant.state == HOME:
			continue
		var frame := settings.frame_at(_clock + ant.phase)
		if ant.state == PICKUP or ant.state == CALM:
			frame = 0
		settings.draw_ant(self, ant.spot, ant.heading, ant.carrying, frame)
