extends Node
## IdolLight - das Licht im Auge der steinernen Eule (L2b): Es geht aus, wenn der Kristall weg ist.
##
## Hängt neben dem Licht (light_name) an einem Ding mit state_changed(is_on) und is_on, hier
## der Eule (Chest).
##
## Abschalten: Knoten löschen - es leuchtet weiter.

## Name des Lichts daneben.
@export var light_name := "EyeLight"


func _ready() -> void:
	var holder := get_parent()
	var light := holder.get_node_or_null(light_name) as CanvasItem
	if light == null or not holder.has_signal("state_changed"):
		return
	holder.connect("state_changed", func(is_on: bool) -> void: light.visible = not is_on)
	light.visible = holder.get("is_on") != true
