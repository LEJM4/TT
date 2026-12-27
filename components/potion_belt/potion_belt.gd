class_name PotionBelt
extends Node
## PotionBelt - lässt seine Figur Tränke trinken (Z2).
##
## Benutzung: die Szene potion_belt.tscn als Kind mit dem Namen "PotionBelt" an eine Figur
## hängen, die auch die Kinder "Inventory" und "Health" hat. Q trinkt den ersten Trank
## (PotionData) aus dem Inventar: Er ist weg, und die Herzen füllen sich in heal_time
## Sekunden. Ist das Leben voll, bleibt die Flasche zu - es geht also keine verloren.
## Warum es nicht ging, sagt refused: "none" (kein Trank da), "full" (Leben voll) oder
## "busy" (noch in der Pause); das HUD lässt den Platz dann rot aufblitzen.
## Trinken kostet keine Zeit: Laufen, Hieb und Wurf gehen weiter.
## Den Wunsch liest er aus der Absichten-Quelle der Figur (IntentSource) - so geht es auch
## für einen Mitspieler. Werte: data/player/potion_belt.tres.
##
## Abschalten: Knoten löschen - Q bewirkt nichts.

## Die Figur hat getrunken; amount ist das Leben, das zurückkommt.
signal drunk(potion: PotionData, amount: float)
## Sie wollte trinken, aber es ging nicht: "none", "full" oder "busy".
signal refused(reason: StringName)

## Unter diesem Namen hängt er an der Figur.
const NODE_NAME := "PotionBelt"
## Die Aktion, deren Taste der Hinweis nennt.
const ACTION := "use_potion"

## Werte-Datei.
@export var settings: PotionSettings
## Name der Absichten-Quelle an der Figur.
@export var intent_name := "PlayerInput"

var _pause_left := 0.0
# Leben, das noch zurückkommt, und wie schnell.
var _healing_left := 0.0
var _healing_rate := 0.0

@onready var _inventory := get_parent().get_node_or_null("Inventory") as Inventory
@onready var _health := get_parent().get_node_or_null("Health") as Health


func _ready() -> void:
	if settings == null:
		push_warning("PotionBelt: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = PotionSettings.new()
	if _inventory != null:
		_inventory.item_added.connect(_on_item_added)


func _physics_process(delta: float) -> void:
	_pause_left = maxf(_pause_left - delta, 0.0)
	_heal_on(delta)
	var intent := get_parent().get_node_or_null(intent_name) as IntentSource
	if intent != null and intent.wants_potion:
		drink()


## Der Trank, der als Nächstes an der Reihe ist; null, wenn keiner da ist.
func get_potion() -> PotionData:
	if not is_instance_valid(_inventory):
		return null
	for item in _inventory.get_items():
		if item is PotionData:
			return item as PotionData
	return null


## So viele Tränke hat die Figur dabei, alle Sorten zusammen.
func get_count() -> int:
	var total := 0
	if is_instance_valid(_inventory):
		for item in _inventory.get_items():
			if item is PotionData:
				total += _inventory.count(item)
	return total


## Hatte die Figur schon einmal einen Trank? Danach zeigt das HUD den Platz.
func is_known() -> bool:
	if settings == null or settings.known_flag == &"":
		return true
	var state := get_node_or_null("/root/GameState")
	return state != null and state.call("has_flag", settings.known_flag)


## Trinkt einen Trank. Liefert, ob es ging.
func drink() -> bool:
	if not is_instance_valid(_health) or _health.is_dead:
		return false
	var potion := get_potion()
	if potion == null:
		refused.emit(&"none")
		return false
	if _pause_left > 0.0:
		refused.emit(&"busy")
		return false
	# Was noch vom letzten Schluck kommt, zählt schon mit.
	if _health.current + _healing_left >= _health.get_maximum() - 0.5:
		refused.emit(&"full")
		return false
	if not _inventory.remove(potion, 1):
		return false
	_pause_left = settings.pause
	_healing_left += potion.heal
	_healing_rate = _healing_left / maxf(settings.heal_time, 0.001)
	if settings.heal_time <= 0.0:
		_heal_on(1.0)
	if settings.effect != null:
		var body := get_parent() as Node2D
		if body != null:
			OneShotEffect.spawn(settings.effect, body.global_position + settings.effect_offset, body)
	drunk.emit(potion, potion.heal)
	return true


# Füllt die Herzen Stück für Stück.
func _heal_on(delta: float) -> void:
	if _healing_left <= 0.0:
		return
	if not is_instance_valid(_health) or _health.is_dead:
		_healing_left = 0.0
		return
	var part := minf(_healing_rate * delta, _healing_left)
	_healing_left -= part
	_health.heal(part)


# Beim allerersten Trank steht oben im Bild, mit welcher Taste man ihn trinkt.
func _on_item_added(item: ItemData, _amount: int) -> void:
	if not item is PotionData or settings.known_flag == &"":
		return
	if is_known():
		return
	EventBus.flag_requested.emit(settings.known_flag)
	if not settings.notice_kind.is_empty():
		EventBus.notice_requested.emit(settings.notice_kind, settings.notice_text % _key_name())


func _key_name() -> String:
	for event in InputMap.action_get_events(ACTION) if InputMap.has_action(ACTION) else []:
		var key := event as InputEventKey
		if key != null:
			return OS.get_keycode_string(key.physical_keycode if key.physical_keycode != 0 else key.keycode)
	return "Q"
