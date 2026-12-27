class_name AmmoBasket
extends StaticBody2D
## AmmoBasket - ein Korb voller Wurfsterne (L2a): E füllt den Vorrat wieder auf.
##
## Er steht dort, wo man werfen muss. E gibt der Figur so viele ammo, bis sie fill_up_to davon
## hat - über den LootSpawner direkt ins Inventar. Leer wird er nie.
## Die Taste E zeigt sich nur, wenn jemand in der Nähe zu wenig hat und schon werfen darf
## (needed_unlock); wer genug hat, bekommt nichts.
## Wie viel er gibt, entscheidet nur fill() - die eine Stelle für den Mehrspieler.
##
## Abschalten: Knoten löschen - es bleibt, was man wieder aufhebt.

## Er hat der Figur actor so viele gegeben.
signal filled(amount: int, actor: Node)

## Was im Korb liegt.
@export var ammo: AmmoData
## Bis zu so vielen füllt er auf.
@export_range(1, 99) var fill_up_to := 10
## Erst mit dieser Freischaltung gibt er etwas. Leer: immer.
@export var needed_unlock: StringName = &"ranged"
## So nah muss jemand sein, damit er nachsieht, ob etwas fehlt, in Pixeln.
@export_range(16.0, 200.0, 1.0) var look_distance := 56.0

@onready var _interactable := get_node_or_null("Interactable") as Interactable


func _ready() -> void:
	if ammo == null:
		push_warning("AmmoBasket %s: kein Geschoss gewählt - der Korb ist leer." % name)
	if _interactable != null:
		_interactable.enabled = false
		_interactable.interacted.connect(func(actor: Node) -> void: fill(actor))


func _physics_process(_delta: float) -> void:
	if _interactable != null:
		_interactable.enabled = _is_someone_short()


## So viele fehlen dieser Figur; 0: Sie hat genug oder darf noch nicht werfen.
func missing_for(actor: Node) -> int:
	if ammo == null or actor == null:
		return 0
	var gate := actor.get_node_or_null("Unlocks") as UnlockGate
	if gate != null and not gate.is_unlocked(needed_unlock):
		return 0
	var inventory := actor.get_node_or_null("Inventory") as Inventory
	if inventory == null:
		return 0
	return maxi(fill_up_to - inventory.count(ammo), 0)


## Füllt den Vorrat dieser Figur auf. Liefert, wie viele sie bekommt.
func fill(actor: Node) -> int:
	var amount := missing_for(actor)
	if amount <= 0:
		return 0
	EventBus.loot_granted.emit(ammo, amount, global_position, actor)
	filled.emit(amount, actor)
	return amount


func _is_someone_short() -> bool:
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and global_position.distance_to(player.global_position) <= look_distance and missing_for(player) > 0:
			return true
	return false
