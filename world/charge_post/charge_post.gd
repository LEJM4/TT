class_name ChargePost
extends StaticBody2D
## ChargePost - eine Ladesäule (L4a): E füllt die Energie sofort auf.
##
## Die Taste E zeigt sich nur, wenn jemand in der Nähe Energie braucht. Danach ist die Säule
## rest_time Sekunden lang leer; dann springt der Funke wieder zwischen ihren Kugeln.
## Ihr Bild (Kind "Picture") zeigt dazu die Bildfolgen "default" und "empty".
## Wie viel sie gibt, entscheidet nur charge() - die eine Stelle für den Mehrspieler.
##
## Abschalten: Knoten löschen - die Energie lädt sich weiter langsam von selbst auf.

## Sie hat diese Figur aufgeladen.
signal charged(actor: Node)
## Voll (is_on) oder leer.
signal state_changed(is_on: bool)

## So lange ist sie danach leer, in Sekunden.
@export_range(0.0, 120.0, 0.5) var rest_time := 6.0
## So heißt der Vorrat der Figur (Supply).
@export var supply_name := "Energy"
## So nah muss jemand sein, damit sie nachsieht, ob etwas fehlt, in Pixeln.
@export_range(16.0, 200.0, 1.0) var look_distance := 56.0

## Ist sie voll?
var is_on := true

var _rest := 0.0

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _picture := get_node_or_null("Picture") as AnimatedSprite2D


func _ready() -> void:
	if _picture != null:
		_picture.play()
	if _interactable != null:
		_interactable.enabled = false
		_interactable.interacted.connect(func(actor: Node) -> void: charge(actor))


func _physics_process(delta: float) -> void:
	if not is_on:
		_rest -= delta
		if _rest <= 0.0:
			_set_full(true)
	if _interactable != null:
		_interactable.enabled = is_on and _is_someone_short()


## So viel fehlt dieser Figur.
func missing_for(actor: Node) -> float:
	var supply := actor.get_node_or_null(supply_name) as Supply if actor != null else null
	return supply.get_maximum() - supply.current if supply != null else 0.0


## Lädt diese Figur auf; liefert, ob es ging.
func charge(actor: Node) -> bool:
	if not is_on or missing_for(actor) < 1.0:
		return false
	(actor.get_node(supply_name) as Supply).add(missing_for(actor))
	_rest = rest_time
	if rest_time > 0.0:
		_set_full(false)
	charged.emit(actor)
	return true


func _is_someone_short() -> bool:
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and global_position.distance_to(player.global_position) <= look_distance and missing_for(player) >= 1.0:
			return true
	return false


func _set_full(full: bool) -> void:
	is_on = full
	if _picture != null:
		_picture.play(&"default" if full else &"empty")
	state_changed.emit(is_on)
