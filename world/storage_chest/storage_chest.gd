class_name StorageChest
extends StaticBody2D
## StorageChest - die Lagerkiste (Z): ablegen, was man nicht mitnehmen will, und wieder holen.
##
## Sie steht in der Zeitkapsel. E öffnet das Lagerfenster der Figur
## (EventBus.storage_window_requested); solange jemand hineinsieht, ist der Deckel offen
## (is_on, für PropView). Was darin liegt, steht im Kind "Inventory" - derselbe Baustein wie
## an der Spielfigur, mit eigener Werte-Datei für die Zahl der Plätze.
## Hinein und heraus geht etwas nur hier: Das Fenster bittet mit
## EventBus.storage_move_requested, die Kiste nimmt so viel, wie auf der anderen Seite Platz
## hat. Nichts geht dabei verloren.
## Ihr Inhalt gehört zum Spielstand, nicht zum Level: Er liegt unter storage_id in GameState
## (get_storage, set_storage). Zwei Kisten mit derselben Kennung zeigen denselben Inhalt.
## Hat jemand etwas bewegt, speichert sie, wenn ihr Deckel zugeht.
## Bezahlt eine Figur im selben Level an Werkbank oder Laden, zählt mit, was in der Kiste
## liegt (Z2): Purse nimmt es mit take() heraus.
## Steht in der Gruppe "storages". Mehrspieler: Sie gehört allen; wer zuerst zugreift,
## bekommt es.
##
## Abschalten: Knoten löschen - der Inhalt bleibt im Spielstand liegen, bis sie wieder da ist.

## Der Deckel ist auf- oder zugegangen; is_on heißt offen (für PropView).
signal state_changed(is_on: bool)
## Jemand hat etwas hineingelegt (into_storage) oder herausgeholt.
signal moved(item: ItemData, amount: int, into_storage: bool)

## Gruppe aller Lagerkisten.
const GROUP := &"storages"
## Name des Inventars an einer Spielfigur.
const BAG_NAME := "Inventory"

## Kennung ihres Inhalts im Spielstand, etwa "capsule".
@export var storage_id: StringName = &"capsule"
## Anlass, unter dem sie speichert.
@export var save_reason := "Lagerkiste"
## Zählt ihr Inhalt mit, wenn eine Figur in ihrer Nähe bezahlt (Z2)?
@export var helps_to_pay := true

## Ist der Deckel offen? Unter diesem Namen liest PropView den Zustand.
var is_on := false

# Wer E gedrückt hat und wessen Fenster gerade offen ist: Nummer der Figur -> true.
var _asking := {}
var _looking := {}
var _touched := false

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _content := get_node_or_null("Inventory") as Inventory


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	if _content == null:
		push_warning("StorageChest %s: Das Kind Inventory fehlt - es passt nichts hinein." % name)
		return
	var state := _game_state()
	if state != null:
		_content.apply_saved_state(state.call("get_storage", storage_id))
	_content.changed.connect(_store)
	EventBus.storage_move_requested.connect(_on_move_requested)
	EventBus.menu_changed.connect(_on_menu_changed)
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)


## Das Inventar der Kiste - zum Anzeigen. Ändern tut es nur die Kiste selbst.
func get_content() -> Inventory:
	return _content if is_instance_valid(_content) else null


## Nimmt so viele heraus, um damit zu bezahlen (Z2, Purse). Liefert, wie viele es waren.
func take(item: ItemData, amount: int) -> int:
	if get_content() == null or item == null:
		return 0
	var taken := mini(amount, _content.count(item))
	if taken <= 0 or not _content.remove(item, taken):
		return 0
	moved.emit(item, taken, false)
	return taken


func _on_interacted(actor: Node) -> void:
	var player_id: Variant = actor.get("player_id") if actor != null else null
	if not player_id is int:
		return
	# Geht ein Fenster auf, meldet es sich sofort mit menu_changed.
	_asking[player_id] = true
	EventBus.storage_window_requested.emit(int(player_id), storage_id)
	_asking.erase(player_id)


func _on_menu_changed(player_id: int, is_open: bool) -> void:
	if is_open and _asking.has(player_id):
		_looking[player_id] = true
	elif not is_open and _looking.has(player_id):
		_looking.erase(player_id)
		if _touched:
			_touched = false
			EventBus.save_requested.emit(save_reason)
	else:
		return
	if is_on != not _looking.is_empty():
		is_on = not is_on
		state_changed.emit(is_on)


# Die eine Stelle, die etwas bewegt: nur so viel, wie drüben Platz hat.
func _on_move_requested(player_id: int, id: StringName, item: Resource, amount: int, into_storage: bool) -> void:
	var thing := item as ItemData
	if id != storage_id or thing == null or amount <= 0:
		return
	var bag := _bag_of(player_id)
	if bag == null:
		return
	var from := bag if into_storage else _content
	var to := _content if into_storage else bag
	var wanted := mini(amount, from.count(thing))
	if wanted <= 0:
		return
	var done := wanted - to.add(thing, wanted)
	if done <= 0:
		return
	from.remove(thing, done)
	_touched = true
	moved.emit(thing, done, into_storage)


func _store() -> void:
	var state := _game_state()
	if state != null:
		state.call("set_storage", storage_id, _content.get_saved_state())


func _bag_of(player_id: int) -> Inventory:
	for node in get_tree().get_nodes_in_group("players"):
		if node.get("player_id") == player_id:
			return node.get_node_or_null(BAG_NAME) as Inventory
	return null


func _game_state() -> Node:
	return get_node_or_null("/root/GameState")
