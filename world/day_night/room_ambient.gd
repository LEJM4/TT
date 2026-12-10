class_name RoomAmbient
extends Node
## RoomAmbient - ein Raum drinnen, mit fester Helligkeit (T1).
##
## Benutzung: room_ambient.tscn als Kind an einen Raum (Room) hängen, etwa an die
## Höhle der Steinzeit. Dann richtet sich dort nichts nach der Tageszeit: Ist die
## eigene Figur in diesem Raum, hat die Welt die feste Farbe color (DayNightView), und
## Lichter darin leuchten so stark, wie darkness sagt (NightLight) - in der Höhle
## immer, auch der Schein um die Figur. Räume ohne RoomAmbient liegen draußen.
## Die Sicht der Gegner richtet sich weiter nach der Uhr.
## Steht in der Gruppe "room_ambients".
##
## Abschalten: Knoten löschen - der Raum liegt wieder draußen.

## Gruppe aller RoomAmbient.
const GROUP := &"room_ambients"

## Farbe der Welt in diesem Raum; Weiß lässt sie, wie sie ist.
@export var color := Color(0.66, 0.62, 0.74)
## So dunkel ist es hier für die Lichter: 0 - sie bleiben aus, 1 - sie leuchten voll.
@export_range(0.0, 1.0, 0.05) var darkness := 1.0


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	if get_room() == null:
		push_warning("RoomAmbient: hängt nicht an einem Raum (Room) und wirkt nirgends.")


## Der Raum, zu dem er gehört - sein Elternknoten; null, wenn der kein Raum ist.
func get_room() -> Room:
	return get_parent() as Room


## Liegt dieser Punkt der Welt in seinem Raum?
func contains(point: Vector2) -> bool:
	var room := get_room()
	return room != null and room.contains(point)


## Der RoomAmbient, in dessen Raum dieser Punkt liegt, oder null - draußen.
static func find_at(tree: SceneTree, point: Vector2) -> RoomAmbient:
	for node in tree.get_nodes_in_group(GROUP):
		var ambient := node as RoomAmbient
		if ambient != null and ambient.contains(point):
			return ambient
	return null
