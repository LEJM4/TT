class_name ExtraNpc
extends Node2D
## ExtraNpc - Grundlage aller Statisten (seit T4).
##
## Statisten sind NPCs, die die Welt nur beleben: Sie gehen ihre Wege, lassen sich
## nicht ansprechen, nicht angreifen und vom Spieler nicht beeinflussen, haben keine
## Kollision und entscheiden nichts. Jeder Rechner lässt seine Statisten selbst laufen;
## der Spielstand merkt sich nichts von ihnen. Die ersten Statisten sind die Ameisen
## (AntColony). Ein neuer Statist erbt diese Klasse und liegt in einem eigenen Ordner
## unter entities/npcs/extras/.
## Jeder Statist steht in der Gruppe "extras". Hat er ein Kind "DayGate"
## (DayPhaseGate, nur Bescheid sagen), ist er nur zu dessen Tageszeiten aktiv:
## is_active() fragt das ab, bei jedem Wechsel ruft er _on_active_changed(). Ohne
## DayGate ist er immer aktiv.
##
## Abschalten: Knoten löschen - die Welt läuft ohne ihn weiter.

## Die Gruppe aller Statisten.
const GROUP := &"extras"

var _active := true

@onready var _gate := get_node_or_null("DayGate") as DayPhaseGate


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	if _gate != null:
		_active = _gate.is_active()
		_gate.active_changed.connect(_set_active)


## Ist der Statist gerade aktiv - laut DayGate, ohne DayGate immer?
func is_active() -> bool:
	return _active


## Für Erben: Die Tageszeit hat gewechselt, jetzt aktiv oder nicht.
func _on_active_changed(_now_active: bool) -> void:
	pass


func _set_active(now_active: bool) -> void:
	_active = now_active
	_on_active_changed(now_active)
