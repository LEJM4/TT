class_name Hoard
extends Area2D
## Hoard - ein Nest, in dem Beute liegt (L3a): das Nest des Babydrachen.
##
## Was der Dieb stiehlt, bringt er hierher (store) - so geht nie etwas endgültig verloren.
## Läuft eine Spielfigur hinein oder steht sie schon darin, bekommt sie alles, was darin liegt;
## was nicht ins Inventar passt, bleibt im Nest. start_loot liegt von Anfang an darin, etwa die
## Sense des Bauern.
## Zu sehen sind bis zu fünf Stücke übereinander.
## Was darin liegt, merkt sich der Spielstand (Kind Persistent).
## Im Mehrspieler bekommt es, wer zuerst da ist.
##
## Abschalten: Knoten löschen - der Dieb legt seine Beute dann vor sich auf den Boden.

## Der Inhalt hat sich geändert.
signal changed
## Eine Figur hat das Nest geleert.
signal emptied(player: Node2D)

## So liegen die Stücke im Nest, vom Ort aus in Pixeln.
const PLACES: Array[Vector2] = [Vector2(-6, -1), Vector2(6, -2), Vector2(0, 3), Vector2(-1, -5), Vector2(3, 1)]

## Was von Anfang an darin liegt.
@export var start_loot: LootTable

var _items: Array[ItemData] = []
var _counts: Array[int] = []
var _filled := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_fill.call_deferred()


## Legt etwas hinein.
func store(item: ItemData, amount: int) -> void:
	if item == null or amount <= 0:
		return
	_put(item, amount)
	queue_redraw()
	changed.emit()
	# Wer schon darin steht, läuft nicht mehr hinein und bekommt es gleich.
	if monitoring:
		for body in get_overlapping_bodies():
			_on_body_entered(body)


## So viel liegt davon im Nest.
func count(item: ItemData) -> int:
	for index in _items.size():
		if _items[index].is_same_item(item):
			return _counts[index]
	return 0


func is_empty() -> bool:
	return _items.is_empty()


## Gibt einer Spielfigur alles, was hineinpasst.
func give_all(player: Node2D) -> void:
	var collector := player.get_node_or_null("Collector") as Collector
	if collector == null or is_empty():
		return
	var rest_items: Array[ItemData] = []
	var rest_counts: Array[int] = []
	for index in _items.size():
		var left := collector.receive(_items[index], _counts[index])
		if left > 0:
			rest_items.append(_items[index])
			rest_counts.append(left)
	_items = rest_items
	_counts = rest_counts
	queue_redraw()
	changed.emit()
	if is_empty():
		emptied.emit(player)


func get_saved_state() -> Dictionary:
	var data := []
	for index in _items.size():
		data.append({"item": _items[index].resource_path, "count": _counts[index]})
	return {"filled": true, "items": data}


func apply_saved_state(data: Dictionary) -> void:
	if data.get("filled") != true:
		return
	_filled = true
	_items.clear()
	_counts.clear()
	var saved: Variant = data.get("items")
	if saved is Array:
		for entry: Variant in saved as Array:
			if not entry is Dictionary:
				continue
			var path: Variant = (entry as Dictionary).get("item")
			var amount: Variant = (entry as Dictionary).get("count")
			var item := ItemData.load_from_path(path if path is String else "")
			if item != null and (amount is int or amount is float):
				_put(item, int(amount))
	queue_redraw()


func _draw() -> void:
	for index in mini(_items.size(), PLACES.size()):
		var item := _items[index]
		var picture := item.world_image if item.world_image != null else item.icon
		if picture == null:
			continue
		var density := float(maxi(item.world_pixel_density, 1)) if item.world_image != null else 1.0
		var size := picture.get_size() / density
		draw_texture_rect(picture, Rect2(PLACES[index] - size * 0.5, size), false)


# Erst nach dem Spielstand: Was schon geholt wurde, kommt nicht wieder.
func _fill() -> void:
	if _filled:
		return
	_filled = true
	if start_loot == null:
		return
	for stack in start_loot.roll():
		_put(stack.item, stack.amount)
	queue_redraw()


func _put(item: ItemData, amount: int) -> void:
	if amount <= 0:
		return
	for index in _items.size():
		if _items[index].is_same_item(item):
			_counts[index] += amount
			return
	_items.append(item)
	_counts.append(amount)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"players"):
		give_all(body)
