class_name BeeColony
extends Node2D
## BeeColony - die Bienen eines Stocks: am Tag zu den Blumen und zurück (T3).
##
## Hängt als Kind am Bienenstock (Beehive), seine Mitte ist der Boden vor dem Stock.
## Beim Erscheinen würfelt er drei bis fünf Bienen. Ist sein Kind "DayGate"
## (DayPhaseGate mit Morgen und Tag, nur Bescheid sagen) aktiv, fliegt jede Biene nach
## einer Pause im Stock zu einer Blume im Umkreis (Gruppe "flowers", Baustein Flower),
## sammelt dort ein paar Sekunden Nektar und fliegt zurück - am Morgen nach und nach.
## Am Abend kehren alle heim, nachts bleiben sie im Stock. Ohne Blumen schwirren sie
## um den Stock. Sie fliegen über allem, ohne Kollision: Die Bienen malt sein Kind
## "BeeLayer" auf Ebene 20, ihre Schatten malt er selbst am Boden (Ebene -4).
## Rein fürs Auge: Jeder Rechner lässt seine Bienen selbst fliegen, sie entscheiden
## nichts. Die Werte stehen in data/animals/bees.tres (BeeSettings).
## Wird der Stock zerstört, verschwinden die Bienen (scatter) - sie sind der Schwarm.
##
## Abschalten: Knoten löschen - der Stock hat keine Bienen. Ohne DayGate fliegen sie
## immer, auch nachts.

## Im Stock.
const HOME := 0
## Auf dem Weg zur Blume.
const OUT := 1
## An der Blume, beim Nektar.
const NECTAR := 2
## Auf dem Rückweg.
const BACK := 3
## Pixel je Kachel.
const TILE := 16.0

## Werte und Aussehen der Bienen.
@export var settings: BeeSettings
## So hoch über dem Boden liegt das Flugloch, in Pixeln.
@export_range(0.0, 24.0, 0.5) var entrance_height := 6.0

var _bees: Array[Bee] = []
var _active := true
var _scattered := false
var _clock := 0.0

@onready var _gate := get_node_or_null("DayGate") as DayPhaseGate
@onready var _layer := get_node_or_null("BeeLayer") as CanvasItem


## Eine Biene: wo sie am Boden ist, wie hoch sie fliegt, wohin sie will.
class Bee:
	var state := 0
	var timer := 0.0
	var ground := Vector2.ZERO
	var height := 0.0
	var from := Vector2.ZERO
	var to := Vector2.ZERO
	var from_height := 0.0
	var to_height := 0.0
	var progress := 0.0
	var duration := 1.0
	var phase := 0.0
	var flower: Node2D


func _ready() -> void:
	if settings == null:
		push_warning("BeeColony: keine Werte (settings) - der Stock hat keine Bienen.")
		set_process(false)
		return
	for _i in settings.roll_count():
		var bee := Bee.new()
		bee.timer = settings.roll_time(0.0, settings.rest_time_max)
		bee.height = entrance_height
		bee.phase = randf() * TAU
		_bees.append(bee)
	if _gate != null:
		_active = _gate.is_active()
		_gate.active_changed.connect(_on_active_changed)
	if _layer != null:
		_layer.draw.connect(_draw_bees)


func _process(delta: float) -> void:
	if _scattered:
		return
	_clock += delta
	for bee in _bees:
		_step(bee, delta)
	queue_redraw()
	if _layer != null:
		_layer.queue_redraw()


## So viele Bienen hat der Stock.
func get_bee_count() -> int:
	return _bees.size()


## So viele Bienen sind gerade draußen.
func count_outside() -> int:
	var count := 0
	for bee in _bees:
		if bee.state != HOME:
			count += 1
	return count


## So viele Bienen sammeln gerade an einer Blume Nektar.
func count_at_flowers() -> int:
	var count := 0
	for bee in _bees:
		if bee.state == NECTAR and bee.flower != null:
			count += 1
	return count


## Dürfen die Bienen gerade ausfliegen - am Morgen und am Tag?
func is_active() -> bool:
	return _active and not _scattered


## Die Bienen verschwinden - der Stock ist zerstört, sie sind jetzt der Schwarm.
func scatter() -> void:
	_scattered = true
	visible = false
	set_process(false)


func _on_active_changed(is_active_now: bool) -> void:
	_active = is_active_now


func _step(bee: Bee, delta: float) -> void:
	match bee.state:
		HOME:
			if not _active:
				return
			bee.timer -= delta
			if bee.timer <= 0.0:
				_fly_out(bee)
		OUT:
			if not _active:
				_fly_back(bee)
			elif _advance(bee, delta):
				bee.state = NECTAR
				bee.timer = settings.roll_time(settings.nectar_time_min, settings.nectar_time_max)
		NECTAR:
			bee.timer -= delta
			# An der Blume schwebt sie ein wenig hin und her.
			bee.ground = bee.to + Vector2(sin(_clock * 2.3 + bee.phase), cos(_clock * 1.7 + bee.phase) * 0.5)
			bee.height = bee.to_height + 0.5 * sin(_clock * 5.0 + bee.phase)
			if bee.timer <= 0.0 or not _active:
				_fly_back(bee)
		BACK:
			if _advance(bee, delta):
				bee.state = HOME
				bee.ground = Vector2.ZERO
				bee.flower = null
				bee.timer = settings.roll_time(settings.rest_time_min, settings.rest_time_max)


func _fly_out(bee: Bee) -> void:
	var flower := _pick_flower(bee)
	bee.flower = flower
	if flower != null:
		var nectar_height := 3.0
		var as_flower := flower as Flower
		if as_flower != null:
			nectar_height = as_flower.nectar_height
		_start_flight(bee, Vector2.ZERO, entrance_height, to_local(flower.global_position), nectar_height)
	else:
		var reach := maxf(settings.wander_tiles, 0.5) * TILE
		var spot := Vector2.RIGHT.rotated(randf() * TAU) * randf_range(0.4, 1.0) * reach
		_start_flight(bee, Vector2.ZERO, entrance_height, spot, settings.fly_height)
	bee.state = OUT


func _fly_back(bee: Bee) -> void:
	_start_flight(bee, bee.ground, bee.height, Vector2.ZERO, entrance_height)
	bee.state = BACK


func _start_flight(bee: Bee, from: Vector2, from_height: float, to: Vector2, to_height: float) -> void:
	bee.from = from
	bee.to = to
	bee.from_height = from_height
	bee.to_height = to_height
	bee.progress = 0.0
	bee.duration = maxf(from.distance_to(to) / maxf(settings.flight_speed, 1.0), 0.3)


## Fliegt ein Stück weiter; liefert true, wenn die Biene angekommen ist.
func _advance(bee: Bee, delta: float) -> bool:
	bee.progress = minf(bee.progress + delta / bee.duration, 1.0)
	var t := bee.progress
	var line := bee.to - bee.from
	var side := Vector2.ZERO
	if line.length() > 0.01:
		side = line.orthogonal().normalized()
	var sway := sin(t * PI * 3.0 + bee.phase) * settings.wobble * sin(t * PI)
	bee.ground = bee.from.lerp(bee.to, t) + side * sway
	var climb := maxf(settings.fly_height - maxf(bee.from_height, bee.to_height), 0.0)
	bee.height = lerpf(bee.from_height, bee.to_height, t) + climb * sin(t * PI) + 0.5 * sin(_clock * 6.0 + bee.phase)
	return bee.progress >= 1.0


## Sucht eine Blume im Umkreis - wenn es geht, eine andere als beim letzten Mal.
func _pick_flower(bee: Bee) -> Node2D:
	var reach := settings.flower_tiles * TILE
	var choices: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group(Flower.GROUP):
		var flower := node as Node2D
		if flower == null or not flower.is_visible_in_tree():
			continue
		if flower.global_position.distance_to(global_position) <= reach:
			choices.append(flower)
	if choices.is_empty():
		return null
	if choices.size() > 1 and bee.flower != null:
		choices.erase(bee.flower)
	return choices[randi() % choices.size()]


func _draw() -> void:
	if settings == null or _scattered:
		return
	for bee in _bees:
		if bee.state != HOME:
			settings.draw_shadow(self, bee.ground)


func _draw_bees() -> void:
	if settings == null or _scattered:
		return
	for bee in _bees:
		if bee.state == HOME:
			continue
		var heading_left := bee.to.x < bee.from.x
		settings.draw_bee(_layer, bee.ground - Vector2(0.0, bee.height), settings.frame_at(_clock + bee.phase), 1.0, heading_left)
