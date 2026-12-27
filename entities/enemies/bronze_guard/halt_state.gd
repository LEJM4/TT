extends EnemyState
## Halt - der Dienst des Bronzewächters ist zu Ende (L2b): Er steht, wo er ist, und bemerkt
## niemanden mehr. Er ist wieder ein Standbild - kein Treffer kann ihm etwas anhaben. Aus
## diesem Zustand führt nichts heraus.


func enter(_previous: StringName, _data: Dictionary) -> void:
	enemy.set_aware(true)
	enemy.target = null
	enemy.stop()
	if enemy.health != null:
		enemy.health.damage_factor = 0.0


func physics_update(_delta: float) -> void:
	enemy.stop()
