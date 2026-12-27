class_name GiftTrader
extends Trader
## GiftTrader - ein Händler, der erst etwas verschenkt und danach etwas verkauft (L2c): der
## Schmied im Dorf.
##
## Solange er etwas Neues zu sagen hat, spricht er dialog wie jeder NPC - darin steckt das
## Geschenk. Ist er erledigt, bietet er seine Ware an wie jeder Händler (offer_dialog,
## broke_dialog). Mit sells_once verkauft er sie nur einmal und spricht danach repeat_dialog.
##
## Abschalten: das Skript npc.gd einsetzen - er verschenkt nur noch.

## Verkauft er seine Ware nur einmal?
@export var sells_once := true

## Ist sie verkauft?
var is_sold_out := false


func _ready() -> void:
	super()
	sold.connect(_on_sold)


func current_dialog() -> DialogData:
	if not is_done:
		return dialog
	if is_sold_out:
		return repeat_dialog
	return super()


func get_saved_state() -> Dictionary:
	var data := super()
	if is_sold_out:
		data["sold_out"] = true
	return data


func apply_saved_state(data: Dictionary) -> void:
	is_sold_out = data.get("sold_out") == true
	super(data)


func _on_sold(_offer: TradeOffer, _buyer: Node2D) -> void:
	if not sells_once:
		return
	is_sold_out = true
	progress_changed.emit()
