class_name FlagMark
extends Node
## FlagMark - setzt einen Merker fürs ganze Spiel, sobald an seinem Ding etwas geschieht (L4c).
##
## Hängt als Kind an einem Ding, das ein Signal kennt: signal_name sagt, welches, flag, welcher
## Merker (flag_requested, abgelegt in GameState). So merkt sich das Spiel über alle Epochen, dass
## der Gärtner von seinem Baum erzählt hat (talk_finished) und dass der Bauer eine Eichel in der
## Erde hat (state_changed). Bringt das Signal als erstes ein Ja oder Nein mit, zählt nur Ja.
## Das Gegenstück ist FlagGate: Es zeigt ein Ding, sobald ein Merker gesetzt ist.
##
## Abschalten: Knoten löschen - es wird nichts mehr gemerkt.

## Er hat um den Merker gebeten.
signal marked(flag: StringName)

## Der Merker, etwa "acorn_planted".
@export var flag: StringName = &""
## Das Signal des Elternknotens.
@export var signal_name: StringName = &"state_changed"


func _ready() -> void:
	var holder := get_parent()
	if flag == &"" or holder == null or not holder.has_signal(signal_name):
		push_warning("FlagMark %s: Merker fehlt, oder das Elternding kennt das Signal %s nicht." % [name, signal_name])
		return
	holder.connect(signal_name, _on_signal)


# Bringt das Signal Werte mit, zählt nur der erste, und nur, wenn er ein Ja oder Nein ist.
func _on_signal(...values: Array) -> void:
	if not values.is_empty() and values[0] is bool and not values[0]:
		return
	EventBus.flag_requested.emit(flag)
	marked.emit(flag)
