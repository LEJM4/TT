extends "res://entities/enemies/states/route_state.gd"
## Post - Posten des Bronzewächters (L2b): Mit route geht er seine Runde wie jede Wache; ohne
## steht er still und blickt nach post_facing. Bemerkt er jemanden, folgt "Alert".


func physics_update(delta: float) -> void:
	super(delta)
	if enemy.get("route") == null and machine.current == self:
		enemy.face(enemy.get("post_facing"))
