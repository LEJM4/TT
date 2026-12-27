class_name ShopOffer
extends TradeOffer
## ShopOffer - ein Angebot im Laden (Z2): Ware und Preis wie bei jedem TradeOffer, dazu, ab
## wann es das gibt und was der Händler dazu sagt.
##
## Teil eines ShopStock, etwa data/trades/capsule_shop.tres.

## Eigene Kennung, englisch und klein - daran merkt sich der Laden, was verkauft ist.
@export var id: StringName = &""
## Erst, wenn dieses Level abgeschlossen ist, etwa "middle_ages". Leer: immer.
@export var after_level := ""
## Gibt es das nur ein einziges Mal?
@export var only_once := false
## Das sagt der Händler dazu.
@export_multiline var line := ""


## Was es kostet, als Liste für Purse.
func get_cost() -> Array[ItemStack]:
	var stack := ItemStack.new()
	stack.item = payment
	stack.amount = price
	return [stack]


func check() -> PackedStringArray:
	var problems := super()
	if id == &"":
		problems.append("Es fehlt die Kennung.")
	return problems
