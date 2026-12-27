class_name CastleGuard
extends Enemy
## CastleGuard - eine Wache, die kämpft (L3b): so kommen die zwei aus der Wachstube.
##
## Ein Nahkämpfer wie der Höhlenmensch, nur mit Schwert. Wird er bestellt (EnemySpawner)
## und nennt die Bestellung eine player_id, weiß er von Anfang an, gegen wen es geht, und
## greift gleich an. Besiegt meldet er castle_guard_defeated (MissionCue).
## Werte: data/enemies/castle_guard*.tres.
##
## Abschalten: Knoten löschen.

var _wanted_id := 0


func _ready() -> void:
	super()
	if _wanted_id == 0 or brain == null:
		return
	for node in get_tree().get_nodes_in_group("players"):
		if node.get("player_id") == _wanted_id:
			target = node as Node2D
			_attack_at_once.call_deferred()
			return


## Angaben aus der Bestellung: {"player_id": 1}.
func apply_setup(setup: Dictionary) -> void:
	var id: Variant = setup.get("player_id")
	_wanted_id = int(id) if id is int else 0


func _attack_at_once() -> void:
	if is_valid_target(target):
		brain.transition_to(&"Alert")
