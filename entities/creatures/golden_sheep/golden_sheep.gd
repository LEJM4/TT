class_name GoldenSheep
extends Wanderer
## GoldenSheep - das goldene Schaf auf der Zyklopeninsel (L2c), ein Geheimnis.
##
## Es geht seiner Wege wie jeder Statist (Wanderer), lässt sich aber mit E ansprechen. Wer needs
## dabeihat, die Schere, darf es scheren: Dafür bekommt er gives, das Goldene Vlies. Danach ist es
## geschoren (shorn_skin). Ohne Schere sagt es nur, was ihm fehlt.
## Geschoren wird genau hier und nur einmal - auch später im Mehrspieler. Persistent merkt es sich.
## Ein Kind MissionCue auf state_changed sagt es den Missionen.
##
## Abschalten: Knoten löschen.

## Es ist geschoren.
signal state_changed(is_on: bool)

## Damit wird es geschoren; es behält sie.
@export var needs: ItemData
## Das gibt es dafür.
@export var gives: ItemData
## So sieht es danach aus.
@export var shorn_skin: CharacterSkin
## Effekt beim Scheren. Leer: keiner.
@export var glint: EffectData
@export_group("Gespräche")
## Ohne Schere.
@export var plain_dialog: DialogData
## Mit Schere: Ist es zu Ende, wird geschoren.
@export var ready_dialog: DialogData
## Danach.
@export var done_dialog: DialogData

## Ist es geschoren?
var is_on := false

var _customer: Node2D

@onready var _talk := get_node_or_null("TalkAction") as TalkAction


func _ready() -> void:
	super()
	var hand := get_node_or_null("Interactable") as Interactable
	if hand != null:
		hand.interacted.connect(_on_interacted)
	if _talk != null:
		_talk.talk_finished.connect(_on_talk_finished)


## Hat diese Figur, was es braucht?
func can_shear(actor: Node) -> bool:
	var inventory := actor.get_node_or_null("Inventory") as Inventory if actor != null else null
	return not is_on and inventory != null and needs != null and inventory.has(needs)


## Schert es; liefert, ob es ging.
func shear(actor: Node2D) -> bool:
	if not can_shear(actor):
		return false
	(actor.get_node("Inventory") as Inventory).remove(needs, 1)
	is_on = true
	_show()
	OneShotEffect.spawn(glint, global_position, get_parent())
	if gives != null:
		EventBus.loot_granted.emit(gives, 1, global_position, actor)
	state_changed.emit(true)
	return true


## Zustand für den Spielstand.
func get_saved_state() -> Dictionary:
	return {"shorn": true} if is_on else {}


## Stellt ihn her.
func apply_saved_state(data: Dictionary) -> void:
	is_on = data.get("shorn") == true
	_show()


func _on_interacted(actor: Node) -> void:
	_customer = actor as Node2D
	if _customer == null or _talk == null:
		return
	facing = (_customer.global_position - global_position).normalized()
	_talk.talk(_customer, done_dialog if is_on else ready_dialog if can_shear(_customer) else plain_dialog)


func _on_talk_finished(_player_id: int, completed: bool) -> void:
	if completed and is_instance_valid(_customer):
		shear(_customer)


func _show() -> void:
	if is_on and shorn_skin != null and _view != null:
		_view.set_skin(shorn_skin)
