class_name FlagGate
extends Node
## FlagGate - ein Ding ist nur da, wenn ein Merker gesetzt ist (L4c).
##
## Hängt als Kind "FlagGate" an einem Ding oder einer Figur, etwa an der uralten Eiche in der
## Industriestadt: Sie steht erst dort, wenn der Bauer fünfhundert Jahre früher eine Eichel
## gepflanzt hat. show_when_set aus: Bis dahin ist es da, danach weg - so verschwindet das leere
## Beet. Weg heißt wie beim LevelGate: nicht zu sehen, ohne Körper, ohne E, und nichts daran läuft.
## Merker setzt ein FlagMark oder das Ding selbst; der Spielstand merkt sich hier nichts.
##
## Abschalten: Knoten löschen - das Ding ist immer da.

## Das Ding ist erschienen oder verschwunden.
signal changed(is_there: bool)

## Der Merker, etwa "acorn_planted".
@export var flag: StringName = &""
## Da, sobald der Merker gesetzt ist? Aus: bis dahin.
@export var show_when_set := true

var _is_there := true

@onready var _holder := get_parent() as Node2D


func _ready() -> void:
	# Läuft weiter, auch wenn das Ding gerade abgeschaltet ist.
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _holder == null or flag == &"":
		push_warning("FlagGate %s: Elternknoten oder Merker fehlt - das Ding bleibt da." % name)
		return
	EventBus.flag_changed.connect(_refresh.unbind(1))
	EventBus.level_run_changed.connect(_refresh.unbind(2))
	# Erst wenn das Ding selbst bereit ist.
	_refresh.call_deferred()


## Ist das Ding gerade da?
func is_there() -> bool:
	return _is_there


func _refresh() -> void:
	var state := get_node_or_null("/root/GameState")
	var is_set: bool = state != null and state.call("has_flag", flag)
	_is_there = is_set == show_when_set
	_holder.visible = _is_there
	_holder.process_mode = Node.PROCESS_MODE_INHERIT if _is_there else Node.PROCESS_MODE_DISABLED
	changed.emit(_is_there)
