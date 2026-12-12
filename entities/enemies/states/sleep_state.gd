extends EnemyState
## Sleep - Schlafen (L1c): Er steht still, bemerkt niemanden, über ihm steht "zZ".
##
## Gesteuert von SleepyEnemy: Er schläft ein, wenn Schlafenszeit ist und er ruhig
## streift (Zustand "Patrol"), und wacht auf, wenn sie vorbei ist - dann streift er
## wieder - oder wenn ihn ein Treffer weckt - dann schaut er sich um wie jeder Gegner.
## Für Gegner ohne SleepyEnemy ist es nur ein Stillstehen.


func enter(_previous: StringName, _data: Dictionary) -> void:
	enemy.stop()
	enemy.set_aware(false)
	enemy.target = null
	var sleeper := enemy as SleepyEnemy
	if sleeper != null:
		sleeper.begin_sleep()


func exit() -> void:
	var sleeper := enemy as SleepyEnemy
	if sleeper != null:
		sleeper.end_sleep()


func physics_update(_delta: float) -> void:
	enemy.stop()
