extends EnemyState
## Calm - der Wolf am Tag (T2): friedlich.
##
## Er streift langsam im Revier umher - zu einem Punkt höchstens wander_tiles entfernt,
## wartet ein paar Sekunden, dann weiter. Kommt ihm eine Spielfigur näher als
## keep_away_tiles, weicht er aus: weg von ihr, im Revier und um Wände herum, mit
## evade_speed; ab calm_tiles streift er wieder. Sitzt er in einer Ecke fest, bleibt
## er stehen und blickt sie an. Er bemerkt niemanden, greift nie an und ist nicht zu
## treffen - das regelt der Wolf selbst. Ohne Revier streift er um seinen Startpunkt.
## Ist sein Fluch gebrochen (Z), weicht er nicht mehr aus: Kommt eine Spielfigur näher als
## calm_tiles, bleibt er stehen und sieht sie an - so lässt er sich ansprechen.
## Werte in WolfSettings (data/enemies/wolf.tres). Der Anzeigename zeigt, was er tut:
## "Friedlich", "Ausweichen" oder "Zutraulich".

enum Mode { WANDER, EVADE, TAME }

## Anzeigenamen der Arten, in der Reihenfolge von Mode.
const MODE_NAMES: Array[String] = ["Friedlich", "Ausweichen", "Zutraulich"]
## Richtungen, die er beim Ausweichen probiert, in Grad zur Richtung weg von der Figur.
const EVADE_ANGLES: Array[float] = [0.0, 35.0, -35.0, 70.0, -70.0, 105.0, -105.0, 140.0, -140.0]
## So weit schaut er beim Ausweichen voraus, in Pixeln.
const LOOK_AHEAD := 20.0
## So viel länger als nötig darf der Weg zu einem Punkt dauern, in Sekunden.
const WALK_SLACK := 1.5

var _wolf: Wolf
var _mode := Mode.WANDER
var _point := Vector2.ZERO
var _has_point := false
var _wait_left := 0.0
var _walk_left := 0.0


func _ready() -> void:
	super()
	_wolf = enemy as Wolf
	if _wolf == null:
		push_warning("Calm: '%s' gehört zu keinem Wolf." % name)


func enter(_previous: StringName, _data: Dictionary) -> void:
	enemy.set_aware(false)
	enemy.target = null
	_has_point = false
	_wait_left = randf_range(0.3, 1.0)
	_set_mode(Mode.WANDER)


func physics_update(delta: float) -> void:
	if _wolf == null:
		enemy.stop()
		return
	var settings := _wolf.settings
	var threat := _nearest_player()
	if threat != null:
		var distance := enemy.global_position.distance_to(threat.global_position)
		var keep := ViewSettings.tiles(settings.keep_away_tiles)
		var calm := ViewSettings.tiles(maxf(settings.calm_tiles, settings.keep_away_tiles))
		if _wolf.is_tame():
			if distance < calm:
				_set_mode(Mode.TAME)
				enemy.stop()
				enemy.face_point(threat.global_position)
				return
		elif distance < keep or (_mode == Mode.EVADE and distance < calm):
			_set_mode(Mode.EVADE)
			_evade(threat)
			return
	if _mode != Mode.WANDER:
		_set_mode(Mode.WANDER)
		_has_point = false
		_wait_left = settings.wander_wait_min
	_wander(delta)


## Anzeigename: was er gerade tut.
func get_display_name() -> String:
	return MODE_NAMES[_mode]


# Streifen: zu einem Punkt, warten, zum nächsten.
func _wander(delta: float) -> void:
	var settings := _wolf.settings
	if _wait_left > 0.0:
		_wait_left -= delta
		enemy.stop()
		return
	if not _has_point:
		_point = _pick_point()
		_has_point = true
		_walk_left = enemy.global_position.distance_to(_point) / maxf(settings.wander_speed, 1.0) + WALK_SLACK
	_walk_left -= delta
	if enemy.move_to(_point, settings.wander_speed) or _walk_left <= 0.0:
		_has_point = false
		_wait_left = randf_range(settings.wander_wait_min, maxf(settings.wander_wait_max, settings.wander_wait_min))
		enemy.stop()


# Ausweichen: die erste Richtung weg von der Figur, die im Revier bleibt und frei ist.
func _evade(threat: Node2D) -> void:
	var away := enemy.global_position - threat.global_position
	if away.length_squared() < 0.01:
		away = -enemy.facing
	var base := away.normalized()
	for angle in EVADE_ANGLES:
		var direction := base.rotated(deg_to_rad(angle))
		var probe := enemy.global_position + direction * LOOK_AHEAD
		if _may_go(probe) and enemy.has_line_of_sight_to(probe):
			enemy.move_to(probe, _wolf.settings.evade_speed)
			return
	# Eingekeilt: stehen bleiben und hinsehen.
	enemy.stop()
	enemy.face_point(threat.global_position)


# Mit Revier: nur hinein. Ohne Revier: nicht weiter als doppelt so weit vom Start, wie er streift.
func _may_go(point: Vector2) -> bool:
	if enemy.territory != null:
		return enemy.territory.contains(point)
	return point.distance_to(enemy.home) <= ViewSettings.tiles(_wolf.settings.wander_tiles) * 2.0


func _pick_point() -> Vector2:
	var reach := ViewSettings.tiles(_wolf.settings.wander_tiles)
	if enemy.territory != null:
		return enemy.territory.random_point(enemy.global_position, reach)
	return enemy.home + Vector2.from_angle(randf() * TAU) * randf() * reach


# Die nächste Spielfigur, die da ist - sichtbar und nicht tot.
func _nearest_player() -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group(Perception.PLAYER_GROUP):
		if not enemy.is_valid_target(node):
			continue
		var player := node as Node2D
		var distance := enemy.global_position.distance_to(player.global_position)
		if distance < best_distance:
			best = player
			best_distance = distance
	return best


func _set_mode(mode: Mode) -> void:
	if mode == _mode:
		return
	_mode = mode
	enemy.report_state()
