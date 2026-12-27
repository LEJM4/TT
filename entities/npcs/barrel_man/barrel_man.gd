class_name BarrelMan
extends QuestGiver
## BarrelMan - der Philosoph, der in einem Fass wohnt (L2a).
##
## Er erbt alles vom Auftraggeber (QuestGiver). Sein Bild ist das Fass: Kommt jemand näher als
## peek_distance oder spricht er gerade, schaut sein Kopf heraus (Kind Peeking), sonst ist es
## leer und dunkel (Kind Hiding). Seine drei Rätsel stehen als Antworten im Gespräch: Eine
## falsche beendet es, die letzte richtige gibt die Belohnung - und die meldet sein MissionCue.
##
## Abschalten: Knoten löschen.

## So nah muss jemand sein, damit er herausschaut, in Pixeln.
@export_range(0.0, 200.0, 1.0) var peek_distance := 60.0
## Etwas weiter weg darf man sein, bis er wieder verschwindet - sonst flackert er am Rand.
@export_range(0.0, 60.0, 1.0) var hide_margin := 14.0

var _is_peeking := false

@onready var _peeking := get_node_or_null("Peeking") as Node2D
@onready var _hiding := get_node_or_null("Hiding") as Node2D


func _ready() -> void:
	super()
	_show_head(false)


func _physics_process(_delta: float) -> void:
	var reach := peek_distance + (hide_margin if _is_peeking else 0.0)
	var wanted := is_talking()
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and global_position.distance_to(player.global_position) <= reach:
			wanted = true
	if wanted != _is_peeking:
		_show_head(wanted)


## Schaut er gerade heraus?
func is_peeking() -> bool:
	return _is_peeking


func _show_head(is_visible_now: bool) -> void:
	_is_peeking = is_visible_now
	if _peeking != null:
		_peeking.visible = is_visible_now
	if _hiding != null:
		_hiding.visible = not is_visible_now
