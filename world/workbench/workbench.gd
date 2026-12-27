class_name Workbench
extends StaticBody2D
## Workbench - die Werkbank (Z2): Hier werden Waffen, Rüstung, Anhänger und Geschosse besser.
##
## Am Anfang liegt ein Tuch darauf (is_covered). Das erste E zieht es weg und zeigt den
## Zettel note; danach öffnet E das Werkbankfenster (EventBus.workbench_window_requested).
## Was sich verbessern lässt, wie oft und wofür, steht in data/upgrades/.
## Gearbeitet wird nur hier: Das Fenster bittet mit EventBus.upgrade_requested, die Werkbank
## prüft, ob die Figur das Ding hat, lässt bezahlen - auch aus der Lagerkiste daneben
## (Purse) - und hebt die Stufe am Baustein Upgrades der Figur. Danach bittet sie ums
## Speichern.
## Steht in der Gruppe "workbenches". Mehrspieler: Jeder verbessert seine eigenen Sachen,
## auch zwei zugleich.
## Kinder fürs Bild: Open (die Werkbank mit ihrer Lampe, zu sehen ohne Tuch), Cloth (das Tuch
## mit den Animationen "covered" und "fall") und Note (der Zettel am Tuch).
##
## Abschalten: Knoten löschen - was schon besser ist, bleibt es.

## Das Tuch ist weg - das merkt sich Persistent.
signal uncovered
## Etwas ist besser geworden.
signal improved(item: ItemData, level: int, figure: Node)

## Gruppe aller Werkbänke.
const GROUP := &"workbenches"

## Kennung der Werkbank, etwa "capsule".
@export var bench_id: StringName = &"capsule"
## Liegt das Tuch noch darauf?
@export var is_covered := true
## Das liest man, wenn das Tuch fällt. Leer: Es geht gleich los.
@export var note: DialogData
## Effekt, wenn etwas besser wird. Leer: keiner.
@export var effect: EffectData
## Ort des Effekts, von der Werkbank aus in Pixeln.
@export var effect_offset := Vector2(0.0, -20.0)
## Anlass, unter dem sie speichert.
@export var save_reason := "Werkbank"

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _cloth := get_node_or_null("Cloth") as AnimatedSprite2D
@onready var _open := get_node_or_null("Open") as CanvasItem
@onready var _note_view := get_node_or_null("Note") as CanvasItem


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)
	if _talk != null:
		_talk.talk_finished.connect(_on_talk_finished)
	EventBus.upgrade_requested.connect(_on_upgrade_requested)
	_show_state()


## Alles, was diese Figur hier verbessern kann, jedes einmal: zuerst, was sie trägt, dann,
## was sie dabeihat, dann, was in der Lagerkiste daneben liegt. Auch was fertig ist.
func find_things(figure: Node) -> Array[ItemData]:
	var result: Array[ItemData] = []
	var upgrades := Upgrades.of(figure)
	if upgrades == null:
		return result
	var found: Array[ItemData] = []
	var worn := figure.get_node_or_null("Equipment") as Equipment
	if worn != null:
		for slot: int in EquipmentData.Slot.values():
			found.append(worn.get_item(slot))
	var bag := figure.get_node_or_null("Inventory") as Inventory
	if bag != null:
		found.append_array(bag.get_items())
	for node in get_tree().get_nodes_in_group(StorageChest.GROUP):
		var chest := node as StorageChest
		if chest != null and chest.helps_to_pay and chest.get_content() != null:
			found.append_array(chest.get_content().get_items())
	for item in found:
		if item == null or upgrades.get_level_count(item) == 0:
			continue
		if not result.any(func(other: ItemData) -> bool: return other.is_same_item(item)):
			result.append(item)
	return result


## Hebt dieses Ding um eine Stufe, wenn die Figur es hat und bezahlen kann. Liefert, ob es
## ging - die eine Stelle dafür.
func improve(figure: Node, item: ItemData) -> bool:
	var upgrades := Upgrades.of(figure)
	if upgrades == null or item == null:
		return false
	var step := upgrades.get_next_step(item)
	if step == null or not find_things(figure).any(func(thing: ItemData) -> bool: return thing.is_same_item(item)):
		return false
	if not Purse.pay(figure, step.cost):
		return false
	upgrades.raise(item)
	if effect != null:
		OneShotEffect.spawn(effect, global_position + effect_offset, get_parent())
	improved.emit(item, upgrades.get_level(item), figure)
	EventBus.save_requested.emit(save_reason)
	return true


## Zeigt der Bär hierher? Nur, solange noch niemand das Tuch weggezogen hat.
func is_hint_target() -> bool:
	return is_covered and is_visible_in_tree()


## Zieht das Tuch weg.
func uncover() -> void:
	if not is_covered:
		return
	is_covered = false
	_show_state()
	if _can_fall():
		# Von vorn: _show_state() hat schon das letzte Bild eingestellt.
		_cloth.stop()
		_cloth.play(&"fall")
	uncovered.emit()
	EventBus.save_requested.emit(save_reason)


## Zustand für den Spielstand: Ist das Tuch weg?
func get_saved_state() -> Dictionary:
	return {} if is_covered else {"uncovered": true}


## Stellt den Zustand aus dem Spielstand her, ohne Bewegung.
func apply_saved_state(data: Dictionary) -> void:
	is_covered = data.get("uncovered") != true
	_show_state()


func _on_interacted(actor: Node) -> void:
	var player_id: Variant = actor.get("player_id")
	if not player_id is int:
		return
	if is_covered:
		uncover()
		if _talk != null and note != null and _talk.talk(actor, note):
			return
	EventBus.workbench_window_requested.emit(player_id, bench_id)


# Der Zettel ist gelesen: Jetzt geht das Fenster auf - aber erst, wenn das Dialogfenster ganz
# zu ist, denn zwei Fenster zugleich gibt es nicht.
func _on_talk_finished(player_id: int, completed: bool) -> void:
	if completed:
		EventBus.workbench_window_requested.emit.call_deferred(player_id, bench_id)


func _on_upgrade_requested(player_id: int, id: StringName, item: Resource) -> void:
	if id != bench_id or not item is ItemData:
		return
	for node in get_tree().get_nodes_in_group("players"):
		if node.get("player_id") == player_id:
			improve(node, item as ItemData)
			return


# Tuch auf der Werkbank oder als Häufchen daneben, ohne Bewegung.
func _show_state() -> void:
	if _open != null:
		_open.visible = not is_covered
	if _note_view != null:
		_note_view.visible = is_covered and note != null
	if _cloth == null:
		return
	_cloth.visible = is_covered or _can_fall()
	if is_covered:
		_cloth.play(&"covered")
	elif _can_fall():
		_cloth.play(&"fall")
		_cloth.pause()
		_cloth.frame = _cloth.sprite_frames.get_frame_count(&"fall") - 1


func _can_fall() -> bool:
	return _cloth != null and _cloth.sprite_frames != null and _cloth.sprite_frames.has_animation(&"fall")
