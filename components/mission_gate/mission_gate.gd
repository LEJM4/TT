class_name MissionGate
extends Node
## MissionGate - ein Ding ist nur da, wenn eine Mission so weit ist (L3b).
##
## Hängt als Kind "MissionGate" an einem Ding oder einer Figur; sein Kind "Condition"
## (MissionCondition) sagt, wann. show_when_met an: Ab da ist das Ding da, vorher nicht -
## etwa der Dorfnarr auf der Bühne. Aus: Ab da ist es weg - etwa derselbe Narr in seiner
## Hütte. Weg heißt: nicht zu sehen, ohne Körper, ohne E, und nichts daran läuft.
## Mit effect verschwindet oder erscheint es in einer kleinen Wolke; beim Laden des Levels
## nicht. Mit wait_for_talk wartet es, bis kein Gespräch mehr läuft, mit delay noch etwas länger.
## Der Spielstand merkt sich nichts davon: Es folgt aus der Mission.
##
## Abschalten: Knoten löschen - das Ding ist immer da.

## Das Ding ist erschienen oder verschwunden.
signal changed(is_there: bool)

## So kurz nach dem Betreten des Levels gilt es ohne Effekt, in Sekunden.
const QUIET_TIME := 1.0

## Da, sobald die Bedingung erfüllt ist? Aus: bis dahin.
@export var show_when_met := true
## Effekt beim Erscheinen und Verschwinden. Leer: keiner.
@export var effect: EffectData
## Ort des Effekts, vom Ding aus in Pixeln.
@export var effect_offset := Vector2(0.0, -4.0)
## Erst wechseln, wenn kein Gespräch mehr läuft?
@export var wait_for_talk := true
## So viele Sekunden später als die Mission; beim Betreten des Levels gleich.
@export_range(0.0, 30.0, 0.1) var delay := 0.0

var _holder: Node2D
var _age := 0.0
var _talks := 0
var _delay_left := 0.0
var _is_there := true
var _wanted := true

@onready var _condition := get_node_or_null("Condition") as MissionCondition


func _ready() -> void:
	# Läuft weiter, auch wenn das Ding gerade abgeschaltet ist.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_holder = get_parent() as Node2D
	if _holder == null or _condition == null:
		push_warning("MissionGate %s: Eltern oder Bedingung fehlt - das Ding bleibt da." % name)
		set_process(false)
		return
	EventBus.dialog_started.connect(func(_player_id: int, _source_id: int) -> void: _talks += 1)
	EventBus.dialog_finished.connect(func(_player_id: int, _source_id: int, _done: bool) -> void: _talks = maxi(_talks - 1, 0))
	_condition.met_changed.connect(_on_met_changed)
	_wanted = _condition.is_met == show_when_met
	# Erst wenn das Ding selbst bereit ist.
	_apply.call_deferred(_wanted)


func _process(delta: float) -> void:
	_age += delta
	_delay_left = maxf(_delay_left - delta, 0.0)
	if _wanted == _is_there or _delay_left > 0.0 or (wait_for_talk and _talks > 0):
		return
	if effect != null and _age > QUIET_TIME:
		OneShotEffect.spawn(effect, _holder.global_position + effect_offset, _holder.get_parent())
	_apply(_wanted)


## Ist das Ding gerade da?
func is_there() -> bool:
	return _is_there


func _on_met_changed(is_met: bool) -> void:
	_wanted = is_met == show_when_met
	_delay_left = delay if _age > QUIET_TIME else 0.0


func _apply(there: bool) -> void:
	_is_there = there
	_holder.visible = there
	_holder.process_mode = Node.PROCESS_MODE_INHERIT if there else Node.PROCESS_MODE_DISABLED
	changed.emit(there)
