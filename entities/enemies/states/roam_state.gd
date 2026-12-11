extends EnemyState
## Roam - Streifen im Revier (T2): Er geht zu einem zufälligen Punkt in seinem Revier
## (Enemy.territory), höchstens roam_tiles entfernt, wartet dort patrol_wait Sekunden
## und sucht sich den nächsten. Bemerkt er eine Figur, folgt "Alert" - mit Revier nur
## eine Figur darin. Ohne Revier steht er und wacht, wie "Patrol" ohne Strecke.
## Kommt er nicht an, weil etwas im Weg steht, sucht er sich nach kurzer Zeit einen
## anderen Punkt.
## Ein Gegner streift statt zu patrouillieren, wenn sein Zustand "Patrol" dieses
## Skript bekommt - so beim Werwolf: "Return" führt dann zurück ins Streifen.

## So weit liegt der nächste Punkt höchstens entfernt, in Kacheln.
@export var roam_tiles := 6.0
## So viel länger als nötig darf der Weg zum Punkt dauern, bevor er einen anderen nimmt, in Sekunden.
@export var walk_slack := 1.5

var _point := Vector2.ZERO
var _has_point := false
var _wait_left := 0.0
var _walk_left := 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	enemy.set_aware(false)
	enemy.target = null
	_has_point = false
	_wait_left = enemy.stats.patrol_wait * 0.5


func physics_update(delta: float) -> void:
	var found := enemy.look_for_target()
	if found != null:
		enemy.target = found
		machine.transition_to(&"Alert")
		return
	if enemy.territory == null:
		enemy.stop()
		return
	if _wait_left > 0.0:
		_wait_left -= delta
		enemy.stop()
		return
	if not _has_point:
		_point = enemy.territory.random_point(enemy.global_position, ViewSettings.tiles(roam_tiles))
		_has_point = true
		var speed := maxf(enemy.stats.patrol_speed, 1.0)
		_walk_left = enemy.global_position.distance_to(_point) / speed + walk_slack
	_walk_left -= delta
	if enemy.move_to(_point, enemy.stats.patrol_speed) or _walk_left <= 0.0:
		_has_point = false
		_wait_left = enemy.stats.patrol_wait
		enemy.stop()
