class_name BeeSwarm
extends Node2D
## BeeSwarm - ein wütender Bienenschwarm: verfolgt eine Figur, sticht und verfliegt (T3).
##
## Erscheint, wenn ein Bienenstock zerstört wird - bestellt über enemy_requested, gebaut
## vom EnemySpawner. Er quillt kurz aus dem Stock und fliegt dann zu der Figur, von der
## der letzte Treffer kam - laut "attack_direction" aus apply_setup(), sonst zur
## nächsten. Ist sie weiter weg als lose_tiles - etwa, weil sie aus der Ferne geworfen
## hat -, fliegt er im Anflug mit approach_speed, schneller, als sie geht. Ist sie ihm
## einmal so nah, hat er sie erreicht und verfolgt sie mit speed - schneller, als sie
## geht, langsamer, als sie sprintet, und träge im Wenden: Sprinten und der Dash helfen.
## Er fliegt über alles hinweg, ohne Kollision, und sticht: Sein Kind Hitbox trifft jede
## Figur höchstens einmal je sting_interval, ein Viertel Herz je Stich. Nach chase_time
## verfliegt er: Die Bienen schwärmen aus und verblassen, dann ist er weg. Früher, wenn
## die Figur nach dem Erreichen lose_time lang weiter als lose_tiles weg ist, wenn sie
## unsichtbar ist und wenn sie stirbt.
## Treffen lässt er sich nicht - ein Schwarm hat keine Trefferzone.
## Seine Bienen malt sein Kind "BeeLayer" auf Ebene 20, seinen Schatten malt er selbst
## am Boden (Ebene -4). Die Werte stehen in data/enemies/bee_swarm.tres; in der
## Debug-Anzeige steht die Zeile "Schwarm", solange es ihn gibt.
## Ziel, Weg und Ende entscheidet er selbst - im Online-Spiel beim Gastgeber.
##
## Abschalten: swarm_scene am Bienenstock leeren oder den EnemySpawner löschen - dann
## kommt kein Schwarm.

## Der Schwarm verfliegt - gleich ist er weg.
signal dispersing

## Pixel je Kachel.
const TILE := 16.0
## Gruppe der Spielfiguren.
const PLAYERS_GROUP := "players"
## Gruppe unsichtbarer Figuren.
const INVISIBLE_GROUP := "invisible"
## So oft schreibt er seine Zeile in die Debug-Anzeige, in Sekunden.
const REPORT_INTERVAL := 0.25

## Werte des Schwarms.
@export var stats: BeeSwarmStats

## Die Figur, die er verfolgt.
var target: Node2D
## War sie ihm schon einmal näher als lose_tiles? Erst dann kann er sie durch Abstand
## verlieren.
var has_reached := false
## Verfliegt er gerade?
var is_dispersing := false

var _look: BeeSettings
var _velocity := Vector2.ZERO
var _age := 0.0
var _lost := 0.0
var _fade := 0.0
var _clock := 0.0
var _report_wait := 0.0
var _bees: Array[Vector4] = []
var _attack_direction := Vector2.ZERO

@onready var _hitbox := get_node_or_null("Hitbox") as Hitbox
@onready var _layer := get_node_or_null("BeeLayer") as CanvasItem


func _ready() -> void:
	if stats == null:
		push_warning("BeeSwarm: keine Werte (stats) - der Schwarm verschwindet.")
		queue_free()
		return
	_look = stats.look
	if _look == null:
		_look = BeeSettings.new()
	# Je Biene: Abstand zur Mitte (Anteil), Drehtempo, Startwinkel, Takt der Flügel.
	for _i in stats.bee_count:
		var turn := randf_range(2.0, 4.5)
		if randf() < 0.5:
			turn = -turn
		_bees.append(Vector4(randf_range(0.35, 1.0), turn, randf() * TAU, randf() * 10.0))
	target = _pick_target()
	if _hitbox != null:
		_hitbox.damage = stats.sting_damage
		_hitbox.hit_interval = stats.sting_interval
	if _layer != null:
		_layer.draw.connect(_draw_bees)
	_report()


## Angaben vom EnemySpawner, vor dem Einhängen: "attack_direction" - die Richtung des
## letzten Treffers am Stock, vom Angreifer zum Stock. Er fliegt dann zu der Figur, die
## in der Gegenrichtung steht.
func apply_setup(setup: Dictionary) -> void:
	var direction: Variant = setup.get("attack_direction", Vector2.ZERO)
	if direction is Vector2:
		_attack_direction = (direction as Vector2).normalized()


func _exit_tree() -> void:
	if stats != null and not stats.debug_name.is_empty():
		EventBus.debug_value_changed.emit(stats.debug_name, "")


func _physics_process(delta: float) -> void:
	_clock += delta
	_redraw()
	if is_dispersing:
		_fade = minf(_fade + delta / maxf(stats.disperse_time, 0.05), 1.0)
		_velocity = _velocity.move_toward(Vector2.ZERO, stats.acceleration * 0.5 * delta)
		global_position += _velocity * delta
		if _fade >= 1.0:
			queue_free()
		return
	_age += delta
	_report_wait -= delta
	if _report_wait <= 0.0:
		_report()
	if not _is_valid(target):
		target = _nearest_player()
		has_reached = false
		if target == null:
			disperse()
			return
	# Schon beim Ausquellen: Wer da nah ist, gilt als erreicht - wie nach einem Hieb.
	var to_target := target.global_position - global_position
	if not has_reached and to_target.length() <= stats.lose_tiles * TILE:
		has_reached = true
	if _age < stats.start_delay:
		return
	if _hitbox != null and not _hitbox.is_active:
		_hitbox.activate()
	if _age >= stats.start_delay + stats.chase_time:
		disperse()
		return
	var too_far := has_reached and to_target.length() > stats.lose_tiles * TILE
	if too_far or target.is_in_group(INVISIBLE_GROUP):
		_lost += delta
		if _lost >= stats.lose_time:
			disperse()
			return
	else:
		_lost = 0.0
	var wanted := Vector2.ZERO
	if to_target.length() > 1.0:
		wanted = to_target.normalized() * (stats.speed if has_reached else stats.approach_speed)
	_velocity = _velocity.move_toward(wanted, stats.acceleration * delta)
	global_position += _velocity * delta


## So viele Sekunden jagt er noch.
func get_time_left() -> float:
	if stats == null:
		return 0.0
	return maxf(stats.start_delay + stats.chase_time - _age, 0.0)


## Der Schwarm gibt auf: Die Bienen schwärmen aus, verblassen, dann ist er weg.
func disperse() -> void:
	if is_dispersing:
		return
	is_dispersing = true
	if _hitbox != null:
		_hitbox.deactivate()
	_report()
	dispersing.emit()


func _is_valid(node: Node2D) -> bool:
	return node != null and is_instance_valid(node) and node.is_inside_tree() and node.get("is_dead") != true


## Die Figur, von der der letzte Treffer kam: die in der Gegenrichtung des Treffers, am
## besten in einer Linie; ohne Richtung die nächste.
func _pick_target() -> Node2D:
	if _attack_direction == Vector2.ZERO:
		return _nearest_player()
	var best: Node2D = null
	var best_score := -INF
	for node in get_tree().get_nodes_in_group(PLAYERS_GROUP):
		var player := node as Node2D
		if not _is_valid(player):
			continue
		var away := player.global_position - global_position
		var score := 1.0
		if away.length() > 0.5:
			score = away.normalized().dot(-_attack_direction)
		if score > best_score:
			best_score = score
			best = player
	return best


func _nearest_player() -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group(PLAYERS_GROUP):
		var player := node as Node2D
		if not _is_valid(player):
			continue
		var distance := player.global_position.distance_squared_to(global_position)
		if distance < best_distance:
			best_distance = distance
			best = player
	return best


func _report() -> void:
	_report_wait = REPORT_INTERVAL
	if stats == null or stats.debug_name.is_empty():
		return
	var text := "verfliegt"
	if not is_dispersing:
		if _age < stats.start_delay:
			text = "quillt aus dem Stock"
		elif not has_reached:
			text = "fliegt an · noch %d s" % ceili(get_time_left())
		else:
			text = "verfolgt · noch %d s" % ceili(get_time_left())
	EventBus.debug_value_changed.emit(stats.debug_name, text)


func _redraw() -> void:
	queue_redraw()
	if _layer != null:
		_layer.queue_redraw()


## Wie weit die Bienen gerade um die Mitte schwirren: Beim Ausquellen wachsen sie
## auf, beim Verfliegen schwärmen sie aus.
func _spread_now() -> float:
	var grow := 1.0
	if stats.start_delay > 0.0:
		grow = clampf(_age / stats.start_delay, 0.2, 1.0)
	return stats.spread * grow * (1.0 + _fade * 3.0)


func _draw() -> void:
	if stats == null:
		return
	var alpha := 1.0 - _fade
	var half := maxi(int(roundf(_spread_now() * 0.6)), 1)
	var color := Color(_look.shadow_color, _look.shadow_color.a * 0.8 * alpha)
	draw_rect(Rect2(Vector2(-half, 0.0), Vector2(half * 2 + 1, 1.0)), color)
	draw_rect(Rect2(Vector2(-half + 1, -1.0), Vector2(half * 2 - 1, 1.0)), Color(color, color.a * 0.6))


func _draw_bees() -> void:
	if stats == null:
		return
	var alpha := 1.0 - _fade
	var reach := _spread_now()
	var lift := stats.hover_height
	for bee in _bees:
		var angle := bee.z + _clock * bee.y
		var offset := Vector2(cos(angle), sin(angle * 1.3) * 0.6) * reach * bee.x
		var bob := 1.5 * sin(_clock * 7.0 + bee.z)
		var at := offset - Vector2(0.0, lift + bob)
		_look.draw_bee(_layer, at, _look.frame_at(_clock + bee.w), alpha, _velocity.x < 0.0)
