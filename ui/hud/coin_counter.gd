extends Control
## CoinCounter - so viele Münzen hat eine Spielfigur dabei (L3a).
##
## Kinder: Icon (TextureRect) und Count (Label). Zählt den Gegenstand item im Inventar der
## Figur und hört auf dessen Meldung changed; hat sie keine, ist die Anzeige weg. Das HUD
## ruft bind(). Für eine andere Währung die Szene doppeln und item ändern.
##
## Abschalten: den Knoten aus hud.tscn löschen.

## Was gezählt wird, etwa data/items/coin.tres.
@export var item: ItemData

var _inventory: Inventory

@onready var _icon := get_node_or_null("Icon") as TextureRect
@onready var _count := get_node_or_null("Count") as Label


func _ready() -> void:
	visible = false
	if item == null:
		push_warning("CoinCounter: kein Gegenstand gesetzt - es gibt nichts zu zählen.")
		return
	if _icon != null:
		_icon.texture = item.world_image if item.world_image != null else item.icon


## Zählt bei dieser Figur; null blendet die Anzeige aus.
func bind(player: Node) -> void:
	if is_instance_valid(_inventory) and _inventory.changed.is_connected(_refresh):
		_inventory.changed.disconnect(_refresh)
	_inventory = player.get_node_or_null("Inventory") as Inventory if player != null else null
	if _inventory != null:
		_inventory.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var amount := _inventory.count(item) if _inventory != null and item != null else 0
	visible = amount > 0
	if _count != null:
		_count.text = str(amount)
