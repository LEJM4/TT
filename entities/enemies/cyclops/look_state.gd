extends CyclopsState
## Look - er schaut, ob er getroffen hat (L2c): Das Auge ist weit offen, und jeder Treffer wirkt.
##
## Sein Blick folgt dem Brocken; nach dem Aufschlag schaut er noch look_time Sekunden. Läutet
## jetzt eine Glocke, dreht er sich weg (Turned).

var _left := 0.0
var _boulder: Boulder
var _target := Vector2.ZERO


func enter(_previous: StringName, data: Dictionary) -> void:
	_boulder = data.get("boulder") as Boulder
	var target: Variant = data.get("target")
	_target = target if target is Vector2 else cyclops.global_position + Vector2(0.0, 40.0)
	_left = float(cyclops.now(cyclops.values().look_time, 1.0))
	cover(FurHurtbox.Cover.OPEN)
	cyclops.health_factor(1.0)
	cyclops.looked.emit()


func exit() -> void:
	cover(FurHurtbox.Cover.CLOSED)
	_boulder = null


func physics_update(delta: float) -> void:
	cyclops.stop()
	if is_instance_valid(_boulder) and _boulder.is_flying():
		look_to(_boulder.global_position)
		return
	look_to(_target)
	_left -= delta
	if _left <= 0.0:
		machine.transition_to(&"Listen")
