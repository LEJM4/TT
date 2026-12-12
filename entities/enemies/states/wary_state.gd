extends EnemyState
## Wary - Wachsam (C1, nach dem Test): für Gegner, die nicht verfolgen, sondern erst
## angreifen, wenn man ihnen zu nahe kommt - etwa das Wildschwein.
##
## Er hat eine Figur bemerkt: Er bleibt stehen, blickt zu ihr, und über ihm steht ein
## "?" (Signale noticed und calmed, für die Sprechblase), solange er wachsam ist.
## Kommt sie ihm so nahe, dass sein Angriff sie trifft - beim Wildschwein reach_tiles
## des Ansturms -, und ist der Angriff bereit, erscheint das "!" (Signal alerted am
## Gegner) und "Attack" folgt. Verliert er sie länger als lose_time - zu weit weg,
## hinter einem Fels, aus seinem Revier -, wird er wieder ruhig: "Patrol".
## Ein Gegnertyp ist so wachsam, wenn sein Zustand "Alert" dieses Skript bekommt - so
## in charge_enemy.tscn. Nach dem Angriff führt dort "Chase" (settle_state.gd) zurück
## nach "Patrol".

## Er ist wachsam geworden - für das "?" über dem Kopf.
signal noticed
## Er ist nicht mehr wachsam - das "?" verschwindet.
signal calmed

## Zustand, in den er zurückkehrt, wenn er die Figur verliert.
const CALM_STATE := &"Patrol"

var _lost_time := 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	enemy.set_aware(true)
	enemy.stop()
	_lost_time = 0.0
	if enemy.is_valid_target(enemy.target):
		var seen: Node2D = enemy.target
		enemy.face_point(seen.global_position)
		enemy.last_known_position = seen.global_position
	noticed.emit()


func exit() -> void:
	calmed.emit()


func physics_update(delta: float) -> void:
	enemy.stop()
	var nearest := enemy.look_for_target(true)
	if nearest != null:
		enemy.target = nearest
	if not enemy.is_valid_target(enemy.target):
		# Unsichtbar, tot oder weg: Er wird sofort wieder ruhig.
		machine.transition_to(CALM_STATE)
		return
	var watched: Node2D = enemy.target
	if not enemy.can_track(watched):
		_lost_time += delta
		if _lost_time >= enemy.stats.lose_time:
			machine.transition_to(CALM_STATE)
		return
	_lost_time = 0.0
	enemy.last_known_position = watched.global_position
	enemy.face_point(watched.global_position)
	var ready_attack := enemy.choose_attack(watched)
	if ready_attack != null:
		enemy.alerted.emit()
		machine.transition_to(&"Attack", {"attack": ready_attack})
