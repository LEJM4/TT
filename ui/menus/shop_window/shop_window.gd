extends MenuScreen
## ShopWindow - das Ladenfenster (Z2): oben die Waren mit ihren Preisen, unten spricht der
## Händler, im selben Kasten wie in jedem Gespräch.
##
## Es geht auf, wenn ein Laden es für die eigene Figur bestellt
## (EventBus.shop_window_requested) - nur, wenn sonst kein Fenster dieser Figur offen ist.
## Esc oder "Fertig" schließen es.
## Bedienen: Klick oder Pfeile wählen, E, Enter, Doppelklick oder der Knopf kaufen einmal.
## Rechts stehen Name, Art und Werte, bei Ausrüstung dazu, was gerade angelegt ist, und wie
## viele man davon schon hat. Zu jeder Ware sagt der Händler einen Satz.
## Die Münzen in der Lagerkiste daneben zählen mit (Purse).
## Das Fenster entscheidet nichts: Es bittet den Händler (EventBus.purchase_requested) und
## zeigt seine Antwort (ShopKeeper.answered).
## Im Online-Spiel hat jeder Spieler sein Fenster (player_id).
##
## Abschalten: Knoten löschen - der Händler spricht dann nur noch.

## So lange nach dem Öffnen zählt noch kein Tastendruck, in Sekunden. Sonst kauft, wer das
## Gespräch schnell weiterdrückt, aus Versehen etwas.
@export var quiet_time := 0.25
## Dasselbe, nachdem es etwas zum letzten Mal gab - ein anderes Angebot steht jetzt dort.
@export var quiet_time_after_special := 0.8
## Hinweis unten links.
@export var hint_text := "E oder Doppelklick: kaufen"
## Wie viele man schon hat; %d ist die Zahl.
@export var owned_text := "Du hast %d"
## Dasselbe, wenn es eine Grenze gibt.
@export var owned_limit_text := "Du hast %d von %d"
## Vor dem, was gerade angelegt ist; %s ist Name und Werte.
@export var worn_text := "Angelegt: %s"
## Steht dort, wenn auf dem Platz nichts angelegt ist.
@export var nothing_text := "nichts"

var _shop: ShopKeeper
var _customer: Node
var _bag: Inventory
var _offers: Array[ShopOffer] = []
var _open_menus := 0
var _quiet_left := 0.0
# Welche Begrüßung und welcher Dank als Nächstes dran sind.
var _greeting := 0
var _thank := 0

@onready var _grid := $Root/Window/Interior/Rows/Sides/Goods as ItemGrid
@onready var _coins := $Root/Window/Interior/Rows/Top/Coins as Label
@onready var _coin_icon := $Root/Window/Interior/Rows/Top/CoinIcon as TextureRect
@onready var _picture := $Root/Window/Interior/Rows/Sides/Details/Head/Cell/Picture as TextureRect
@onready var _name := $Root/Window/Interior/Rows/Sides/Details/Head/Texts/Name as Label
@onready var _owned := $Root/Window/Interior/Rows/Sides/Details/Head/Texts/Owned as Label
@onready var _text := $Root/Window/Interior/Rows/Sides/Details/Text as Label
@onready var _worn := $Root/Window/Interior/Rows/Sides/Details/Worn as Label
@onready var _buy := $Root/Window/Interior/Rows/Sides/Details/Buy as Button
@onready var _hint := $Root/Window/Interior/Rows/Bottom/Hint as Label
@onready var _done := $Root/Window/Interior/Rows/Bottom/Done as Button
@onready var _portrait := $Root/Talk/Portrait as TextureRect
@onready var _speaker := $Root/Talk/Name as Label
@onready var _speech := $Root/Talk/Text as Label


func _ready() -> void:
	super._ready()
	_hint.text = hint_text
	_buy.pressed.connect(_buy_chosen)
	_done.pressed.connect(back)
	_grid.activated.connect(_buy_chosen.unbind(1))
	_grid.chosen_changed.connect(_on_chosen)
	EventBus.shop_window_requested.connect(_on_shop_window_requested)
	EventBus.menu_changed.connect(_on_menu_changed)


func _process(delta: float) -> void:
	_quiet_left = maxf(_quiet_left - delta, 0.0)


func _input(event: InputEvent) -> void:
	if not is_open() or has_open_child() or not _accepts_input():
		return
	if _pressed(event, &"interact"):
		# E gilt immer, gleich, worüber die Maus gerade steht.
		get_viewport().set_input_as_handled()
		_buy_chosen()
		return
	if not _grid.has_focus():
		# Vom Knopf mit Pfeil links oder hoch zurück zu den Waren.
		var up_or_left := _direction(event, [&"ui_left", &"move_left", &"ui_up", &"move_up"], [])
		if up_or_left != 0 and not _offers.is_empty():
			get_viewport().set_input_as_handled()
			_grid.grab_focus()
			return
		super._input(event)
		return
	if _pressed(event, &"ui_accept"):
		get_viewport().set_input_as_handled()
		_buy_chosen()
		return
	var step := Vector2i(
		_direction(event, [&"ui_left", &"move_left"], [&"ui_right", &"move_right"]),
		_direction(event, [&"ui_up", &"move_up"], [&"ui_down", &"move_down"])
	)
	if step == Vector2i.ZERO:
		super._input(event)
		return
	get_viewport().set_input_as_handled()
	if _grid.step(step):
		return
	if step.x > 0 and not _buy.disabled:
		_buy.grab_focus()
	elif step.y > 0:
		_done.grab_focus()


func close() -> void:
	if is_instance_valid(_shop) and _shop.answered.is_connected(_on_answered):
		_shop.answered.disconnect(_on_answered)
	if is_instance_valid(_bag) and _bag.changed.is_connected(_refresh):
		_bag.changed.disconnect(_refresh)
	super.close()


func _before_open() -> void:
	_quiet_left = quiet_time
	var stock := _shop.stock
	_portrait.texture = stock.speaker.portrait if stock.speaker != null else null
	_speaker.text = stock.speaker.display_name if stock.speaker != null else ""
	_shop.answered.connect(_on_answered)
	_bag.changed.connect(_refresh)
	_grid.chosen = 0
	if _shop.has_new_offer() and not stock.news.is_empty():
		_speech.text = stock.news
		_grid.chosen = maxi(_first_new_offer(), 0)
	else:
		_speech.text = _next_of(stock.greetings, _greeting)
		_greeting += 1
	_shop.mark_seen()
	_refresh()


func _focus_first() -> void:
	if _offers.is_empty():
		_done.grab_focus()
	else:
		_grid.grab_focus()


func _on_shop_window_requested(who: int, shop_id: StringName) -> void:
	if who != player_id or is_open() or _open_menus > 0:
		return
	_shop = _find_shop(shop_id)
	_customer = _find_player()
	_bag = _customer.get_node_or_null("Inventory") as Inventory if _customer != null else null
	if _shop == null or _shop.stock == null or _bag == null:
		return
	open()


func _on_menu_changed(id: int, now_open: bool) -> void:
	if id == player_id:
		_open_menus = maxi(_open_menus + (1 if now_open else -1), 0)


# Bittet den Händler; was er antwortet, kommt mit _on_answered.
func _buy_chosen() -> void:
	var offer := _chosen_offer()
	if offer == null or _quiet_left > 0.0:
		return
	EventBus.purchase_requested.emit(player_id, _shop.shop_id, offer)


func _on_answered(who: int, offer: ShopOffer, answer: StringName) -> void:
	if who != player_id or not is_open():
		return
	var stock := _shop.stock
	match answer:
		&"sold":
			_speech.text = _next_of(stock.thanks, _thank)
			_thank += 1
			if offer.only_once:
				# Das nächste Angebot rückt nach: Ein zweiter schneller Druck kauft es nicht mit.
				_quiet_left = quiet_time_after_special
		&"too_poor":
			_speech.text = _with_number(stock.too_poor, offer.price - Purse.count(_customer, offer.payment))
		&"no_room":
			_speech.text = stock.no_room
		&"limit":
			_speech.text = _with_number(stock.limit_reached, offer.goods.carry_limit)
	_refresh()


func _on_chosen(index: int) -> void:
	if index >= 0 and index < _offers.size():
		_speech.text = _offers[index].line
	_show_details()


func _refresh() -> void:
	if not is_open():
		return
	_offers = _shop.get_offers()
	var entries: Array[Dictionary] = []
	for offer in _offers:
		var coin := offer.payment
		entries.append({
			"item": offer.goods,
			"count": str(offer.amount) if offer.amount > 1 else "",
			"caption": str(offer.price),
			"caption_icon": coin.icon,
			"lacking": Purse.count(_customer, coin) < offer.price,
		})
	_grid.show_entries(entries)
	if not _offers.is_empty():
		_coin_icon.texture = _offers[0].payment.icon
		_coins.text = str(Purse.count(_customer, _offers[0].payment))
	_show_details()


func _show_details() -> void:
	var offer := _chosen_offer()
	_buy.disabled = offer == null
	if offer == null:
		_picture.texture = null
		for label: Label in [_name, _owned, _text, _worn]:
			label.text = ""
		return
	var goods := Upgrades.shown(_customer, offer.goods)
	_picture.texture = goods.world_image if goods.world_image != null else goods.icon
	_name.text = goods.display_name if offer.amount == 1 else "%d %s" % [offer.amount, goods.display_name]
	_text.text = ItemText.describe(goods)
	_worn.text = _worn_like(goods)
	var limit := goods.carry_limit
	if limit > 0:
		_owned.text = owned_limit_text % [_bag.count(goods), limit]
	else:
		_owned.text = _with_number(owned_text, Purse.count(_customer, goods) + _count_worn(goods))


func _chosen_offer() -> ShopOffer:
	if _grid.chosen < 0 or _grid.chosen >= _offers.size():
		return null
	return _offers[_grid.chosen]


# Bei Ausrüstung: was auf diesem Platz gerade angelegt ist, zum Vergleichen.
func _worn_like(item: ItemData) -> String:
	var gear := item as EquipmentData
	var equipment := _customer.get_node_or_null("Equipment") as Equipment
	if gear == null or equipment == null:
		return ""
	var worn := Upgrades.shown(_customer, equipment.get_item(gear.slot)) as EquipmentData
	if worn == null:
		return worn_text % nothing_text
	var values := worn.describe()
	return worn_text % (worn.display_name if values.is_empty() else "%s - %s" % [worn.display_name, values])


func _count_worn(item: ItemData) -> int:
	var gear := item as EquipmentData
	var equipment := _customer.get_node_or_null("Equipment") as Equipment
	if gear == null or equipment == null:
		return 0
	return 1 if gear.is_same_item(equipment.get_item(gear.slot)) else 0


# Nummer des ersten Angebots, das noch niemand gesehen hat.
func _first_new_offer() -> int:
	return _shop.get_offers().find_custom(_shop.is_new)


func _next_of(texts: PackedStringArray, index: int) -> String:
	return texts[index % texts.size()] if not texts.is_empty() else ""


func _with_number(text: String, number: int) -> String:
	return text % number if text.contains("%d") else text


func _find_shop(shop_id: StringName) -> ShopKeeper:
	for node in get_tree().get_nodes_in_group(ShopKeeper.GROUP):
		var shop := node as ShopKeeper
		if shop != null and shop.shop_id == shop_id:
			return shop
	return null


func _find_player() -> Node:
	for node in get_tree().get_nodes_in_group("players"):
		if node.get("player_id") == player_id:
			return node
	return null
