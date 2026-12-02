class_name Passage
extends Area2D
## Passage - ein Durchgang an einen anderen Ort im selben Level, etwa vom Eingang
## einer Höhle in die Höhle und zurück (A4).
##
## Benutzung: die Szene passage.tscn ins Level ziehen, darunter eine CollisionShape2D
## legen - das Feld, das die Figur betritt, etwa der Eingang der Höhle - und bei
## target den Durchgang auf der anderen Seite wählen. Zwei Durchgänge zeigen
## aufeinander: der Eingang in der Lichtung auf den Ausgang in der Höhle und zurück.
## Betritt eine Spielfigur das Feld, bittet er über den EventBus darum, sie zu
## versetzen (teleport_requested). Das tut der PlayerTeleporter im LevelFrame, mit
## Überblendung. Jede Figur geht für sich - im Mehrspieler bleiben die anderen, wo
## sie sind.
## Ankommen: Ist target ein Durchgang, steht die Figur an dessen Ankunftspunkt -
## sein Ort plus arrival_offset, Standard 24 Pixel darunter. Der Punkt muss frei
## sein und außerhalb des Felds liegen: Liegt er im Feld, nimmt die Figur den
## Durchgang erst, wenn sie hinaus- und wieder hineingeht. Ist target ein anderer
## Knoten, etwa ein Marker2D, steht sie an dessen Ort.
## Bis eine Grafik den Eingang zeigt, malt der Platzhalter das Feld dunkel flach auf
## den Boden; show_placeholder schaltet ihn aus. Er entscheidet nichts über die Welt.
##
## Abschalten: Knoten löschen - der Weg ist zu. Der Durchgang auf der anderen Seite
## meldet dann, dass sein Ziel fehlt.

## Name des Platzhalters, der das Feld malt.
const PLACEHOLDER_NAME := "PlaceholderView"
## Gruppe der Spielfiguren.
const PLAYERS_GROUP := &"players"

## Ziel: der Durchgang auf der anderen Seite - oder ein anderer Knoten, etwa ein Marker2D.
@export var target: NodePath
## Wo eine Figur ankommt, die durch einen anderen Durchgang hierher kommt - vom Ort
## dieses Durchgangs aus, in Pixeln. Muss frei sein und außerhalb des Felds liegen.
@export var arrival_offset := Vector2(0.0, 24.0)
## Malt der Platzhalter das Feld dunkel auf den Boden? Aus, sobald eine Grafik den
## Eingang zeigt.
@export var show_placeholder := true


func _ready() -> void:
	var placeholder := get_node_or_null(PLACEHOLDER_NAME) as CanvasItem
	if placeholder != null:
		placeholder.visible = show_placeholder
	if target.is_empty():
		push_warning("Passage %s: kein Ziel gesetzt - der Durchgang führt nirgends hin." % name)
	body_entered.connect(_on_body_entered)


## Ort in der Welt, an dem eine Figur ankommt, die hierher versetzt wird.
func get_arrival_position() -> Vector2:
	return global_position + arrival_offset


## Ort in der Welt, an den dieser Durchgang führt; null, wenn das Ziel fehlt.
func get_target_position() -> Variant:
	if target.is_empty():
		return null
	var node := get_node_or_null(target)
	if node == null or node == self:
		return null
	if node.has_method("get_arrival_position"):
		return node.call("get_arrival_position")
	if node is Node2D:
		return (node as Node2D).global_position
	return null


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group(PLAYERS_GROUP):
		return
	var id: Variant = body.get("player_id")
	if not id is int:
		return
	var destination: Variant = get_target_position()
	if not destination is Vector2:
		push_warning("Passage %s: Das Ziel %s fehlt." % [name, target])
		return
	EventBus.teleport_requested.emit(int(id), destination as Vector2)
