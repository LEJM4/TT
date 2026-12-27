class_name TurnBack
extends Node
## TurnBack - nach dem Gespräch dreht sich ein NPC wieder dorthin, wo er vorher hinsah (L4b).
##
## Hängt als Kind an einem NPC (Npc). Ist das Gespräch vorbei, wartet er delay Sekunden und
## setzt dann seine Blickrichtung auf start_facing - so schaufelt Fritzis Mama weiter, statt
## einem nachzuschauen. Beginnt vorher ein neues Gespräch, lässt er es.
## Rein fürs Auge - er entscheidet nichts.
##
## Abschalten: Knoten löschen - der NPC schaut weiter dorthin, wo jemand stand.

## So lange wartet er nach dem Gespräch, in Sekunden.
@export_range(0.0, 10.0, 0.1) var delay := 0.8

var _wait := -1.0

@onready var _npc := get_parent() as Npc


func _ready() -> void:
	if _npc == null:
		push_warning("TurnBack: Das Elternteil ist kein NPC.")
		set_physics_process(false)
		return
	_npc.talk_started.connect(func(_partner: Node2D) -> void: _wait = -1.0)
	_npc.talk_finished.connect(func(_completed: bool) -> void: _wait = delay)


func _physics_process(delta: float) -> void:
	if _wait < 0.0:
		return
	_wait -= delta
	if _wait < 0.0 and _npc.start_facing != Vector2.ZERO:
		_npc.facing = _npc.start_facing.normalized()
