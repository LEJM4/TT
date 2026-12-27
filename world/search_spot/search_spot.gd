class_name SearchSpot
extends Node2D
## SearchSpot - eine Stelle, die man mit E durchsucht (L3c): Schrank, Topf, Mehlsack.
##
## Sie liegt unsichtbar auf einem Möbel. E durchsucht es: Liegt dort item, sagt sie
## found_dialog, und die Figur bekommt es ins Inventar; sonst sagt sie empty_dialog, etwa
## einen kleinen Witz. Mit only_without gibt sie nur etwas, solange die Figur keins davon
## hat - dafür immer wieder: So kommt niemand in eine Sackgasse, dem es der Drache stiehlt.
## Ohne only_without gibt sie es genau einmal, das merkt sich der Spielstand (Kind
## Persistent).
## Hat sie ein Kind "Condition" (MissionCondition), liegt dort nur etwas, bis die Bedingung
## erfüllt ist - etwa solange der Koch das Gewürz noch sucht.
## Was gefunden wird, entscheidet nur sie - auch später im Mehrspieler.
##
## Abschalten: Knoten löschen - das Möbel ist nur noch ein Möbel.

## Jemand hat hier etwas gefunden.
signal found(item: ItemData, finder: Node2D)
## Jemand hat gesucht, aber es war nichts da.
signal searched_in_vain(finder: Node2D)

## Das liegt hier. Leer: nie etwas.
@export var item: ItemData
## So viele Stück.
@export_range(1, 99, 1) var amount := 1
## Nur, solange die Figur keins davon hat - dafür immer wieder. Aus: genau einmal.
@export var only_without := true
## Das sagt sie, wenn hier etwas liegt.
@export var found_dialog: DialogData
## Das sagt sie, wenn hier nichts liegt.
@export var empty_dialog: DialogData

## Ist sie leer geräumt? Nur ohne only_without.
var is_empty := false

var _finder: Node2D
var _is_find := false

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _condition := get_node_or_null("Condition") as MissionCondition


func _ready() -> void:
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)
	if _talk != null:
		_talk.talk_finished.connect(_on_talk_finished)


## Findet diese Figur hier gerade etwas?
func has_something_for(finder: Node) -> bool:
	if item == null or is_empty or (_condition != null and _condition.mission_id != &"" and _condition.is_met):
		return false
	if not only_without:
		return true
	var inventory := finder.get_node_or_null("Inventory") as Inventory if finder != null else null
	return inventory != null and inventory.count(item) == 0


## Zustand für den Spielstand: leer geräumt.
func get_saved_state() -> Dictionary:
	return {"empty": true} if is_empty else {}


## Stellt den Zustand aus dem Spielstand her.
func apply_saved_state(data: Dictionary) -> void:
	is_empty = data.get("empty") == true


func _on_interacted(actor: Node) -> void:
	if _finder != null or not actor is Node2D:
		return
	_finder = actor as Node2D
	_is_find = has_something_for(actor)
	var dialog := found_dialog if _is_find else empty_dialog
	if _talk != null and dialog != null:
		_talk.talk(actor, dialog)
	# Ohne Gespräch, oder ist das Fenster gerade belegt: dann ohne Worte.
	if _talk == null or not _talk.is_talking():
		_finish()


func _on_talk_finished(_player_id: int, _completed: bool) -> void:
	_finish()


func _finish() -> void:
	var finder := _finder
	_finder = null
	if not is_instance_valid(finder):
		return
	if not _is_find:
		searched_in_vain.emit(finder)
		return
	if not only_without:
		is_empty = true
	EventBus.loot_granted.emit(item, amount, finder.global_position, finder)
	found.emit(item, finder)
