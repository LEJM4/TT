class_name Deposit
extends StaticBody2D
## Deposit - eine Stelle, an der die Spielfigur etwas abgibt: das Kühlsystem der
## Zeitkapsel nimmt Wasser (M21).
##
## E (Kind Interactable) gibt ab: Trägt die Figur item, nimmt die Stelle davon,
## was ihr noch fehlt, bis needed erreicht ist - aus dem Inventar der Figur, die E
## drückt. Je Stück meldet sie received; ein Kind MissionCue macht daraus ein
## Ereignis für Missionen, etwa "coolant_water". Trägt die Figur nichts davon,
## wackelt sie kurz, und über ihr erscheint das Symbol des Gegenstands (Kind
## "NeedHint") - wie an einer verschlossenen Truhe. Ist sie voll, zeigt PropView
## das Bild "an", und E wirkt nicht mehr.
## Was sie schon hat, merkt sich ihr Kind "Persistent" im Spielstand: Tod und
## Beenden behalten es, ein Abbruch der Reise leert sie wieder.
## Ob sie etwas nimmt, entscheidet nur give() - die eine Stelle für den Mehrspieler.
## Fertig daneben: cooling_system.tscn, das Kühlsystem der Zeitkapsel.
## Sie liegt als fester Körper auf "world": Figuren und Geschosse halten an ihr.
##
## Abschalten: Knoten löschen - dort lässt sich nichts abgeben.

## Voll oder nicht; is_on heißt voll (für PropView).
signal state_changed(is_on: bool)
## Ein Stück ist angekommen; actor ist die Figur, die es gebracht hat.
signal received(actor: Node)
## Jemand wollte abgeben, hatte aber nichts davon dabei.
signal refused(actor: Node)

## Der Gegenstand, den die Stelle nimmt.
@export var item: ItemData
## So viele Stück braucht sie, bis sie voll ist.
@export_range(1, 999) var needed := 1
## So weit wackelt sie, wenn die Figur nichts dabeihat, in Pixeln.
@export var shake_distance := 2.0
## So lange wackelt sie, in Sekunden.
@export var shake_time := 0.3
## So lange steht das Symbol über ihr, in Sekunden.
@export var hint_time := 1.0

## Ist sie voll? Unter diesem Namen liest PropView den Zustand.
var is_on := false
## So viele Stück hat sie schon.
var amount := 0

var _shake: Tween
var _hint_timer: Tween

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _view := get_node_or_null("PropView") as Node2D
@onready var _hint := get_node_or_null("NeedHint") as Sprite2D


func _ready() -> void:
	if item == null:
		push_warning("Deposit %s: kein Gegenstand gesetzt - sie nimmt nichts." % name)
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)
	if _hint != null:
		_hint.visible = false
		if item != null:
			_hint.texture = item.icon
	_update()
	state_changed.emit(is_on)


## So viele Stück fehlen noch.
func get_missing() -> int:
	return maxi(needed - amount, 0)


## Nimmt von actor, was noch fehlt. Liefert, wie viele Stück es waren; 0, wenn die
## Figur nichts davon trägt oder die Stelle schon voll ist.
func give(actor: Node) -> int:
	if is_on or item == null:
		return 0
	var inventory := _inventory_of(actor)
	var have := inventory.count(item) if inventory != null else 0
	var taken := mini(have, get_missing())
	if taken <= 0 or not inventory.remove(item, taken):
		refused.emit(actor)
		_show_missing()
		return 0
	amount += taken
	_update()
	for _piece in taken:
		received.emit(actor)
	if is_on:
		state_changed.emit(true)
	return taken


## Zustand für den Spielstand: wie viel sie schon hat. Leer, solange sie leer ist.
func get_saved_state() -> Dictionary:
	if amount <= 0:
		return {}
	return {"amount": amount}


## Stellt den Zustand aus dem Spielstand her - ohne Ereignisse für Missionen.
func apply_saved_state(data: Dictionary) -> void:
	var saved: Variant = data.get("amount")
	if not (saved is int or saved is float):
		return
	amount = clampi(int(saved), 0, needed)
	var was_on := is_on
	_update()
	if was_on != is_on:
		state_changed.emit(is_on)


func _on_interacted(actor: Node) -> void:
	give(actor)


func _inventory_of(actor: Node) -> Inventory:
	if actor == null:
		return null
	return actor.get_node_or_null("Inventory") as Inventory


func _update() -> void:
	is_on = amount >= needed
	if _interactable != null:
		_interactable.enabled = not is_on


# Rein fürs Auge: kurz wackeln und zeigen, was fehlt.
func _show_missing() -> void:
	if _view != null:
		if _shake != null and _shake.is_valid():
			_shake.kill()
		_view.position.x = 0.0
		_shake = create_tween()
		var step := maxf(shake_time, 0.04) / 4.0
		for target in [shake_distance, -shake_distance, shake_distance * 0.5, 0.0]:
			_shake.tween_property(_view, "position:x", target, step)
	if _hint != null and _hint.texture != null:
		if _hint_timer != null and _hint_timer.is_valid():
			_hint_timer.kill()
		_hint.visible = true
		_hint_timer = create_tween()
		_hint_timer.tween_interval(maxf(hint_time, 0.05))
		_hint_timer.tween_callback(_hint.hide)
