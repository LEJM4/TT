extends EnemyState
## Settle - Beruhigen (C1, nach dem Test): für Gegner, die nicht verfolgen. Nach einem
## Angriff oder einer Betäubung wird er wieder ruhig und kehrt im nächsten Schritt zu
## seinem gewohnten Ablauf zurück - "Patrol", beim Wildschwein das Grasen.
## Sieht er die Figur dort noch, bemerkt er sie neu und wird wachsam (wary_state.gd).
## Ein Gegnertyp nutzt es, wenn sein Zustand "Chase" dieses Skript bekommt - so in
## charge_enemy.tscn: Nach dem Angriff ("Attack") und nach einer Betäubung führt der
## Weg über "Chase" hierher.

## Zustand, in den er zurückkehrt.
const CALM_STATE := &"Patrol"


func enter(_previous: StringName, _data: Dictionary) -> void:
	enemy.stop()
	enemy.set_aware(false)
	enemy.target = null


func physics_update(_delta: float) -> void:
	enemy.stop()
	machine.transition_to(CALM_STATE)
