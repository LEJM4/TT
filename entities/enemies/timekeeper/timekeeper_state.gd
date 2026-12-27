class_name TimekeeperState
extends EnemyState
## TimekeeperState - Grundlage der Zustände des Taktgebers (L4c): kennt ihn und seine Werte.

var timekeeper: Timekeeper


func _ready() -> void:
	super()
	timekeeper = owner as Timekeeper
	if timekeeper == null:
		push_warning("TimekeeperState: '%s' gehört zu keinem Taktgeber." % name)


## Tür auf oder zu.
func set_lid(is_open: bool) -> void:
	if timekeeper.lid != null:
		timekeeper.lid.is_open = is_open
