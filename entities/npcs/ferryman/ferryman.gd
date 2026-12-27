class_name Ferryman
extends StagedNpc
## Ferryman - der Fährmann (L2c): der Händler der Hafenstadt, der einen zur Insel rudert.
##
## Er erbt alles vom NPC mit Stufen. Endet ein Gespräch mit einer Zeile, deren Wirkung action
## "ferry_start" heißt, legt er ab (crossing.begin). Mit goes_back rudert er zurück - so steht er
## auch auf der Insel am Boot.
## Wer E am Boot drückt (boat_hand), spricht damit ihn an.
## Fahren tut die Überfahrt (SeaCrossing), nicht er.
##
## Abschalten: Knoten löschen - niemand rudert.

## So heißt die Wirkung einer Gesprächszeile, mit der er ablegt.
const START_ACTION := &"ferry_start"

## Die Überfahrt.
@export var crossing: SeaCrossing
## Rudert er zurück in die Stadt?
@export var goes_back := false
## E am Boot: das Interactable dort. Leer: Nur er selbst lässt sich ansprechen.
@export var boat_hand: Interactable

var _action: StringName = &""


func _ready() -> void:
	super()
	if crossing == null:
		push_warning("Ferryman %s: keine Überfahrt gewählt - er redet nur." % name)
	if boat_hand != null:
		boat_hand.interacted.connect(_on_boat_used)


# Das Boot ruft ihn - sofern er nicht gerade selbst unterwegs ist.
func _on_boat_used(actor: Node) -> void:
	if _interactable == null or _interactable.enabled:
		_on_interacted(actor)


func _on_dialog_started(player_id: int, source_id: int) -> void:
	super(player_id, source_id)
	if source_id == get_instance_id():
		_action = &""


func _on_dialog_line_shown(player_id: int, source_id: int, line: Resource) -> void:
	super(player_id, source_id, line)
	if source_id != get_instance_id():
		return
	var dialog_line := line as DialogLine
	_action = dialog_line.action if dialog_line != null else &""


func _on_dialog_finished(player_id: int, source_id: int, completed: bool) -> void:
	var partner := _partner
	super(player_id, source_id, completed)
	if source_id == get_instance_id() and completed and _action == START_ACTION and crossing != null:
		crossing.begin(partner, goes_back)
