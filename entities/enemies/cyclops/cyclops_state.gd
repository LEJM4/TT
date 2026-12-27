class_name CyclopsState
extends EnemyState
## CyclopsState - Grundlage der Zustände des Zyklopen (L2c): kennt ihn und seine Werte.

var cyclops: Cyclops


func _ready() -> void:
	super()
	cyclops = owner as Cyclops
	if cyclops == null:
		push_warning("CyclopsState: '%s' gehört zu keinem Zyklopen." % name)


## Was sein Fell gerade durchlässt.
func cover(what: FurHurtbox.Cover) -> void:
	if cyclops.fur != null:
		cyclops.fur.cover = what


## Schaut zu einem Ort und dreht sich dorthin.
func look_to(point: Vector2) -> void:
	cyclops.gaze = point
	cyclops.face_point(point)
