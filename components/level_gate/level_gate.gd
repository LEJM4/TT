class_name LevelGate
extends Node
## LevelGate - ein Ding ist nur da, wenn ein Level abgeschlossen ist (Z2).
##
## Hängt als Kind "LevelGate" an einem Ding oder einer Figur, etwa am Händler in der
## Zeitkapsel: Er zieht erst nach der Antike ein. show_when_done aus: Bis dahin ist es da,
## danach weg - so verschwindet die geschlossene Luke. Weg heißt wie beim MissionGate: nicht
## zu sehen, ohne Körper, ohne E, und nichts daran läuft.
## Der Spielstand merkt sich nichts davon: Es folgt aus den abgeschlossenen Leveln.
##
## Abschalten: Knoten löschen - das Ding ist immer da.

## Das Ding ist erschienen oder verschwunden.
signal changed(is_there: bool)

## Kennung des Levels, etwa "antiquity".
@export var level_id := ""
## Da, sobald das Level abgeschlossen ist? Aus: bis dahin.
@export var show_when_done := true

var _is_there := true

@onready var _holder := get_parent() as Node2D


func _ready() -> void:
	# Läuft weiter, auch wenn das Ding gerade abgeschaltet ist.
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _holder == null or level_id.is_empty():
		push_warning("LevelGate %s: Elternknoten oder Level fehlt - das Ding bleibt da." % name)
		return
	EventBus.level_run_changed.connect(_refresh.unbind(2))
	# Erst wenn das Ding selbst bereit ist.
	_refresh.call_deferred()


## Ist das Ding gerade da?
func is_there() -> bool:
	return _is_there


func _refresh() -> void:
	var state := get_node_or_null("/root/GameState")
	var is_done: bool = state != null and state.call("is_level_completed", level_id)
	_is_there = is_done == show_when_done
	_holder.visible = _is_there
	_holder.process_mode = Node.PROCESS_MODE_INHERIT if _is_there else Node.PROCESS_MODE_DISABLED
	changed.emit(_is_there)
