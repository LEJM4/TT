class_name SheepPen
extends Node2D
## SheepPen - der Pferch, in den die Schafe gehören (L2a).
##
## Zaun, Gatter und eine Fläche (Kind Area), auf der die Schafe daheim grasen. Das Gatter ist
## eine Tür (Door) auf dem Kanal gate_channel; auf geht es, sobald das Kind Condition
## (MissionCondition) es sagt - etwa wenn der Hirte die Mission vergeben hat - und wieder zu,
## wenn alle da sind (sheep_count).
## Er zählt nur, wer daheim ist; ob ein Schaf hineinläuft, entscheidet das Schaf.
## Der Spielstand merkt sich nichts von ihm: Offen folgt aus der Mission, und jedes Schaf merkt
## sich selbst, dass es daheim ist.
##
## Abschalten: Knoten löschen - die Schafe haben dann kein Ziel mehr.

## Ein Schaf ist angekommen; count sind jetzt daheim.
signal sheep_arrived(count: int)

## Kanal der Tür, die das Gatter ist.
@export var gate_channel: StringName = &"sheep_pen"
## So viele gehören hinein. Sind alle da, geht das Gatter zu.
@export_range(1, 50) var sheep_count := 5

var _home: Array[Node] = []

@onready var _condition := get_node_or_null("Condition") as MissionCondition
@onready var _entrance := get_node_or_null("Entrance") as Node2D
@onready var _area := get_node_or_null("Area") as Territory


func _ready() -> void:
	if _condition != null:
		_condition.met_changed.connect(func(_is_met: bool) -> void: _update_gate())
	# Erst wenn das Gatter zuhört.
	_update_gate.call_deferred()


## Ist das Gatter offen?
func is_open() -> bool:
	return (_condition == null or _condition.is_met) and _home.size() < sheep_count


## Hier geht es hinein, in Weltkoordinaten: ein Punkt vor dem Gatter.
func get_entrance() -> Vector2:
	return _entrance.global_position if _entrance != null else global_position


## Irgendein Platz im Pferch, in Weltkoordinaten.
func random_place() -> Vector2:
	return _area.random_point() if _area != null else global_position


## Ein Schaf meldet sich: Es ist da.
func welcome(sheep: Node) -> void:
	if _home.has(sheep):
		return
	_home.append(sheep)
	sheep_arrived.emit(_home.size())
	_update_gate()


## So viele sind daheim.
func get_home_count() -> int:
	return _home.size()


func _update_gate() -> void:
	EventBus.switch_changed.emit(gate_channel, get_instance_id(), is_open())
