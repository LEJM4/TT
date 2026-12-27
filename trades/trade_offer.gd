class_name TradeOffer
extends Resource
## TradeOffer - Bauplan eines Angebots (L3a): was ein Händler gibt und was er dafür will.
##
## Fertige Angebote liegen in data/trades/, etwa fish.tres: ein Fisch für fünf Münzen.
## Den Preis nennt der Händler selbst in seinem Gespräch - ändert sich hier die Zahl,
## gehört sie auch dort geändert. Ausführen kann es nur ein Trader (entities/npcs/).

## Was die Figur bekommt.
@export var goods: ItemData
## Wie viel davon.
@export_range(1, 999, 1) var amount := 1
## Womit sie bezahlt, meist Münzen.
@export var payment: ItemData
## Wie viel davon.
@export_range(1, 999, 1) var price := 1


## Kann die Figur mit diesem Inventar bezahlen?
func can_pay(inventory: Inventory) -> bool:
	return inventory != null and payment != null and inventory.has(payment, price)


## Prüft das Angebot; eine leere Liste heißt: alles in Ordnung.
func check() -> PackedStringArray:
	var problems := PackedStringArray()
	if goods == null:
		problems.append("Es fehlt, was die Figur bekommt.")
	if payment == null:
		problems.append("Es fehlt, womit sie bezahlt.")
	return problems
