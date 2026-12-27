class_name SwitchCue
extends Node
## SwitchCue - macht aus einem Ding einen Schalter (L3c): meldet seinen Zustand auf einem Kanal.
##
## Hängt als Kind an einem Ding mit dem Signal state_changed(is_on) und dem Wert is_on,
## etwa an einer Abgabestelle (Deposit): Nimmt sie einen Schlüssel, ist sie voll, und die
## Tür (Door) auf dem Kanal channel geht auf - so das Schloss der Schatzkammer. invert
## dreht es um. Nach dem Laden meldet er den Stand von selbst noch einmal.
## Heißen Signal und Wert anders, stehen sie in signal_name und value_name (27.12.2026): An einer
## MissionCondition öffnet er mit met_changed und is_met eine Tür, sobald eine Mission erfüllt ist.
##
## Abschalten: Knoten löschen - die Tür auf dem Kanal hört nichts mehr davon.

## Der Kanal, den er meldet.
@export var channel: StringName = &""
## An, solange das Ding aus ist?
@export var invert := false
## Das Signal, mit dem das Ding eine Änderung meldet.
@export var signal_name: StringName = &"state_changed"
## Der Wert, der sagt, ob es an ist.
@export var value_name: StringName = &"is_on"

var _holder: Node


func _ready() -> void:
	_holder = get_parent()
	if channel == &"" or _holder == null or not _holder.has_signal(signal_name):
		push_warning("SwitchCue: Kanal fehlt, oder \"%s\" hat kein Signal %s." % [_holder.name if _holder != null else &"?", signal_name])
		return
	_holder.connect(signal_name, _on_state_changed)
	# Erst wenn alle bereit sind und zuhören.
	_announce.call_deferred()


func _on_state_changed(_is_on: bool) -> void:
	_announce()


func _announce() -> void:
	if is_inside_tree():
		EventBus.switch_changed.emit(channel, get_instance_id(), (_holder.get(value_name) == true) != invert)
