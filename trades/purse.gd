class_name Purse
extends RefCounted
## Purse - bezahlt für eine Figur: aus ihrem Inventar und aus der Lagerkiste daneben (Z2).
##
## Laden und Werkbank der Zeitkapsel fragen hier, was da ist, und lassen hier bezahlen - so
## muss niemand seine Bronze erst aus der Kiste holen. Es zählen alle Lagerkisten im selben
## Level mit helps_to_pay. Bezahlt wird zuerst aus dem Inventar.
## Ein Händler unterwegs, etwa im Dorf (Trader), nimmt nur, was man dabeihat.


## So viele davon hat die Figur, mit denen in der Kiste.
static func count(figure: Node, item: ItemData) -> int:
	var total := 0
	var bag := _bag_of(figure)
	if bag != null:
		total += bag.count(item)
	for chest in _chests_near(figure):
		total += chest.get_content().count(item)
	return total


## Reicht es für alles auf dieser Liste?
static func can_pay(figure: Node, cost: Array[ItemStack]) -> bool:
	for part in cost:
		if part != null and part.item != null and count(figure, part.item) < part.amount:
			return false
	return true


## Bezahlt alles auf der Liste oder gar nichts. Liefert, ob es gereicht hat.
static func pay(figure: Node, cost: Array[ItemStack]) -> bool:
	if not can_pay(figure, cost):
		return false
	var bag := _bag_of(figure)
	for part in cost:
		if part == null or part.item == null:
			continue
		var left := part.amount
		if bag != null:
			var from_bag := mini(left, bag.count(part.item))
			if from_bag > 0 and bag.remove(part.item, from_bag):
				left -= from_bag
		for chest in _chests_near(figure):
			left -= chest.take(part.item, left)
	return true


static func _bag_of(figure: Node) -> Inventory:
	if not is_instance_valid(figure):
		return null
	return figure.get_node_or_null("Inventory") as Inventory


static func _chests_near(figure: Node) -> Array[StorageChest]:
	var result: Array[StorageChest] = []
	if not is_instance_valid(figure) or not figure.is_inside_tree():
		return result
	for node in figure.get_tree().get_nodes_in_group(StorageChest.GROUP):
		var chest := node as StorageChest
		if chest != null and chest.helps_to_pay and chest.get_content() != null:
			result.append(chest)
	return result
