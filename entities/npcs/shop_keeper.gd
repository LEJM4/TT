class_name ShopKeeper
extends Npc
## ShopKeeper - ein Händler mit einem Ladenfenster (Z2), so der in der Luke der Zeitkapsel.
##
## Beim ersten Mal spricht er sein Gespräch dialog wie jeder NPC, danach öffnet E gleich
## das Fenster (EventBus.shop_window_requested). Was er verkauft, steht in stock; manches
## gibt es erst nach einer Epoche, manches nur einmal. Hat er etwas Besonderes, das noch
## niemand gesehen hat, steht die Sprechblase über ihm.
## Verkauft wird nur hier: Das Fenster bittet mit EventBus.purchase_requested, er prüft,
## nimmt die Bezahlung - auch aus der Lagerkiste daneben (Purse) -, legt die Ware ins
## Inventar und meldet mit answered, wie es ausging. Nichts geht verloren: Passt die Ware
## nicht hinein, verkauft er nicht. Danach bittet er ums Speichern.
## Steht in der Gruppe "shops". Mehrspieler: Jeder hat sein eigenes Fenster; was es nur
## einmal gibt, bekommt, wer zuerst fragt.
##
## Abschalten: Knoten löschen.

## Ein Kauf ist entschieden: "sold", "too_poor", "no_room", "limit" oder "gone".
signal answered(player_id: int, offer: ShopOffer, answer: StringName)

## Gruppe aller Läden.
const GROUP := &"shops"

## Kennung des Ladens, etwa "capsule".
@export var shop_id: StringName = &"capsule"
## Was er verkauft.
@export var stock: ShopStock
## Zeigt er alles, auch was es erst nach einer Epoche gäbe? Für die Testkammer.
@export var shows_everything := false
## Anlass, unter dem er speichert.
@export var save_reason := "Laden"

# Kennungen: was es nur einmal gab und weg ist, und was schon jemand gesehen hat.
var _sold := {}
var _seen := {}
# Wer gerade das erste Gespräch führt - danach geht sein Fenster auf.
var _guest := 0


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	if stock == null:
		push_warning("ShopKeeper %s: kein Vorrat gesetzt - er verkauft nichts." % name)
	else:
		for problem in stock.check():
			push_warning("ShopKeeper %s: %s" % [name, problem])
	super()
	talk_finished.connect(_on_talk_finished)
	EventBus.purchase_requested.connect(_on_purchase_requested)
	EventBus.level_run_changed.connect(_refresh_bubble.unbind(2))


## Alles, was es gerade zu kaufen gibt.
func get_offers() -> Array[ShopOffer]:
	var result: Array[ShopOffer] = []
	if stock == null:
		return result
	for offer in stock.offers:
		if offer != null and offer.check().is_empty() and is_on_sale(offer):
			result.append(offer)
	return result


## Gibt es dieses Angebot gerade?
func is_on_sale(offer: ShopOffer) -> bool:
	if offer == null or _sold.has(offer.id):
		return false
	return shows_everything or offer.after_level.is_empty() or _is_level_done(offer.after_level)


## Hat er etwas Besonderes, das noch niemand gesehen hat?
func has_new_offer() -> bool:
	return get_offers().any(is_new)


## Ist dieses Angebot etwas Besonderes, das noch niemand gesehen hat?
func is_new(offer: ShopOffer) -> bool:
	return offer.only_once and not _seen.has(offer.id)


## Jemand hat sich alles angesehen - das Fenster sagt es beim Öffnen.
func mark_seen() -> void:
	if not has_new_offer():
		return
	for offer in get_offers():
		if offer.only_once:
			_seen[offer.id] = true
	_refresh_bubble()
	progress_changed.emit()


func has_news() -> bool:
	return super() or (is_done and has_new_offer())


## Zeigt der Bär hierher? Nur, solange der Händler etwas Neues hat.
func is_hint_target() -> bool:
	return has_news() and is_visible_in_tree()


## Verkauft einmal an diese Figur und sagt, wie es ausging - die eine Stelle dafür.
func sell_to(buyer: Node, offer: ShopOffer) -> StringName:
	var bag := buyer.get_node_or_null("Inventory") as Inventory if is_instance_valid(buyer) else null
	if bag == null or not is_on_sale(offer):
		return &"gone"
	if bag.get_space(offer.goods) < offer.amount:
		return &"limit" if _is_at_limit(bag, offer) else &"no_room"
	if not Purse.pay(buyer, offer.get_cost()):
		return &"too_poor"
	bag.add(offer.goods, offer.amount)
	if offer.only_once:
		_sold[offer.id] = true
		progress_changed.emit()
	EventBus.save_requested.emit(save_reason)
	return &"sold"


func get_saved_state() -> Dictionary:
	var data := super()
	if not _sold.is_empty():
		data["sold"] = _sold.keys()
	if not _seen.is_empty():
		data["seen"] = _seen.keys()
	return data


func apply_saved_state(data: Dictionary) -> void:
	_sold = _marks(data.get("sold"))
	_seen = _marks(data.get("seen"))
	super(data)


func _on_interacted(actor: Node) -> void:
	var player_id: Variant = actor.get("player_id")
	if not player_id is int:
		return
	var can_talk := dialog != null and not EventBus.dialog_requested.get_connections().is_empty()
	var can_sell := not EventBus.shop_window_requested.get_connections().is_empty()
	if can_sell and (is_done or not can_talk):
		EventBus.shop_window_requested.emit(player_id, shop_id)
		return
	# Das erste Gespräch - oder ohne Ladenfenster jedes: Dann bleibt ihm nur das Reden.
	if can_sell:
		_guest = player_id
	super(actor)


# Nach dem ersten Gespräch geht der Laden auf - aber erst, wenn das Dialogfenster ganz zu ist,
# denn zwei Fenster zugleich gibt es nicht.
func _on_talk_finished(completed: bool) -> void:
	var guest := _guest
	_guest = 0
	if completed and guest > 0:
		EventBus.shop_window_requested.emit.call_deferred(guest, shop_id)


func _on_purchase_requested(player_id: int, id: StringName, offer: Resource) -> void:
	if id != shop_id or not offer is ShopOffer:
		return
	answered.emit(player_id, offer, sell_to(_find_player(player_id), offer as ShopOffer))


# Liegt es nur daran, dass man davon nicht mehr tragen darf?
func _is_at_limit(bag: Inventory, offer: ShopOffer) -> bool:
	var limit := offer.goods.carry_limit
	return limit > 0 and bag.count(offer.goods) + offer.amount > limit


func _is_level_done(level_id: String) -> bool:
	var state := get_node_or_null("/root/GameState")
	return state != null and state.call("is_level_completed", level_id)


# Liste aus dem Spielstand als Merkzettel: Kennung -> true.
func _marks(data: Variant) -> Dictionary:
	var result := {}
	if data is Array:
		for id: Variant in data:
			result[StringName(str(id))] = true
	return result
