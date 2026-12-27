class_name TalkCue
extends TalkAction
## TalkCue - beginnt ein Gespräch, sobald an seinem Ding etwas geschieht (L4c).
##
## Hängt als Kind an einem Ding, das ein Signal kennt, das die Figur mitbringt, etwa received am
## Beet: Steckt sie die Eichel in die Erde, ruft der Bauer etwas herüber. signal_name sagt, welches
## Signal, dialog, welches Gespräch. Es ist auch das erste, das die Figur hört: Ist das Fenster
## gerade besetzt, fällt es aus.
##
## Abschalten: Knoten löschen - es bleibt still.

## Das Gespräch.
@export var dialog: DialogData
## Das Signal des Elternknotens; sein erster Wert ist die Figur.
@export var signal_name: StringName = &"received"
## So viele Sekunden später.
@export_range(0.0, 10.0, 0.1) var delay := 0.3


func _ready() -> void:
	super()
	var holder := get_parent()
	if dialog == null or holder == null or not holder.has_signal(signal_name):
		push_warning("TalkCue %s: Gespräch fehlt, oder das Elternding kennt das Signal %s nicht." % [name, signal_name])
		return
	holder.connect(signal_name, _on_signal)


func _on_signal(...values: Array) -> void:
	var actor: Node = values[0] as Node if not values.is_empty() and values[0] is Node else null
	if actor == null:
		return
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
	if is_inside_tree() and is_instance_valid(actor):
		talk(actor, dialog)
