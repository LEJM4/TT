class_name Trader
extends Npc
## Trader - ein NPC, der etwas verkauft (L3a), etwa der Fischhändler im Dorf.
##
## Gekauft wird im Gespräch, ein eigenes Fenster braucht es nicht: Wer genug dabei hat,
## hört offer_dialog, sonst broke_dialog. Zeigt offer_dialog eine Zeile mit der Wirkung
## action "trade", wechseln Ware und Bezahlung den Besitzer - in diesem Augenblick und
## nur hier, auch später im Mehrspieler. Was er gibt und was es kostet, steht in offer
## (TradeOffer, data/trades/).
## Ein neuer Händler: npc.tscn erben, dieses Skript, Angebot und Gespräche setzen -
## Muster: entities/npcs/village/fishmonger.tscn. dialog und repeat_dialog bleiben leer.
##
## Abschalten: Knoten löschen.

## Etwas ist verkauft.
signal sold(offer: TradeOffer, buyer: Node2D)

## So heißt die Wirkung einer Gesprächszeile, die den Handel ausführt.
const TRADE_ACTION := &"trade"

## Was er verkauft und was es kostet.
@export var offer: TradeOffer
## Gespräch, wenn die Figur bezahlen kann.
@export var offer_dialog: DialogData
## Gespräch, wenn sie nicht genug dabei hat.
@export var broke_dialog: DialogData

var _customer: Node


func _ready() -> void:
	if offer == null:
		push_warning("Trader %s: kein Angebot gesetzt - er verkauft nichts." % name)
	else:
		for problem in offer.check():
			push_warning("Trader %s: %s" % [name, problem])
	super()


func current_dialog() -> DialogData:
	var can_buy := offer != null and offer.can_pay(_inventory_of(_customer))
	if can_buy and offer_dialog != null:
		return offer_dialog
	return broke_dialog if broke_dialog != null else super()


func get_dialogs() -> Array[DialogData]:
	var result: Array[DialogData] = super()
	for source in [offer_dialog, broke_dialog]:
		var talk := source as DialogData
		if talk != null and not result.has(talk):
			result.append(talk)
	return result


## Verkauft einmal an diese Figur; liefert, ob es ging.
func sell_to(buyer: Node2D) -> bool:
	var inventory := _inventory_of(buyer)
	if offer == null or not offer.can_pay(inventory):
		return false
	if not inventory.remove(offer.payment, offer.price):
		return false
	EventBus.loot_granted.emit(offer.goods, offer.amount, buyer.global_position, buyer)
	sold.emit(offer, buyer)
	return true


func _on_interacted(actor: Node) -> void:
	_customer = actor
	super(actor)


func _on_dialog_line_shown(player_id: int, source_id: int, line: Resource) -> void:
	super(player_id, source_id, line)
	if source_id != get_instance_id():
		return
	var dialog_line := line as DialogLine
	if dialog_line != null and dialog_line.action == TRADE_ACTION:
		if not sell_to(_partner):
			push_warning("Trader %s: Der Handel kam nicht zustande." % name)


func _inventory_of(actor: Node) -> Inventory:
	if not is_instance_valid(actor):
		return null
	return actor.get_node_or_null("Inventory") as Inventory
