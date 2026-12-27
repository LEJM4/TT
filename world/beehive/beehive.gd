class_name Beehive
extends Harvestable
## Beehive - der Bienenstock: Honig mit E, Bienen am Tag, zerstörbar mit jeder Waffe (T3).
##
## Ernten wie seit L1a (Harvestable): E gibt einmal Honig, die Bienen bleiben
## friedlich - die Mission "Proviant" braucht ihn. Sein Kind BeeColony lässt am
## Morgen und am Tag drei bis fünf Bienen zu den Blumen in der Nähe fliegen.
## Zerstören geht mit jeder Waffe - Schwert, Steine, Wurfwaffen, Dynamit -, in der
## Steinzeit also erst bei einer späteren Reise; welche Arten von Treffern zählen, steht
## an der Hurtbox (accepted_kinds). Fällt das Leben (Kind Health, Werte in
## data/destructibles/beehive_health.tres) auf 0, ist der Stock zerstört: Er meldet
## destroyed - darauf hören die Splitter (Debris), die Beute Bienenwabe und Honig
## (HiveLoot, data/loot/beehive_destroyed.tres) und das Ereignis "beehive_destroyed"
## für Missionen (MissionCue) -, die Bienen verschwinden, E gibt nichts mehr, und er
## bestellt über den EventBus seinen Schwarm (enemy_requested mit swarm_scene) - mit
## der Richtung des letzten Treffers, damit der Schwarm zum Angreifer fliegt, auch wenn
## der aus der Ferne geworfen hat. Der Rest des Stocks bleibt stehen und hält weiter
## auf; sein Bild (Kind "Image", A4c) wird dunkel, ohne Bild der Platzhalter.
## Geerntet und zerstört merkt sich sein Kind Persistent im Spielstand: Nach Tod,
## Neustart und Laden ist er weiter leer oder zerstört - ohne Beute, Splitter und
## Schwarm. Ein Abbruch der Reise stellt ihn wieder her.
## Ob er zerstört ist, entscheidet nur _break() - die eine Stelle für den Mehrspieler.
##
## Abschalten: Knoten löschen - kein Stock, keine Bienen. Ohne Health oder Hurtbox lässt
## er sich nicht zerstören, ohne swarm_scene kommt kein Schwarm.

## Der Stock wurde gerade zerstört - nicht, wenn ein zerstörter Stock geladen wird.
signal destroyed
## Geerntet oder zerstört: Darauf hört Persistent und merkt sich den Stand.
signal hive_changed

## Szene des Schwarms, der beim Zerstören erscheint; leer: kein Schwarm.
@export var swarm_scene: PackedScene
## Dort erscheint der Schwarm, vom Stock aus, in Pixeln - am Flugloch.
@export var swarm_offset := Vector2(0.0, -6.0)
## Farbe des Platzhalters, wenn der Stock zerstört ist.
@export var broken_color := Color(0.4, 0.28, 0.14, 1.0)
## Tönung des Bilds (Kind "Image", A4c), wenn der Stock zerstört ist.
@export var broken_tint := Color(0.5, 0.42, 0.4, 1.0)

## Ist der Stock zerstört?
var is_destroyed := false

var _hit_direction := Vector2.ZERO

@onready var _health := get_node_or_null("Health") as Health
@onready var _hurtbox := get_node_or_null("Hurtbox") as Hurtbox
@onready var _colony := get_node_or_null("BeeColony") as BeeColony
@onready var _placeholder := get_node_or_null("PlaceholderView") as CanvasItem
@onready var _image := get_node_or_null("Image") as CanvasItem


func _ready() -> void:
	super()
	# Mit Bild (A4c) braucht es den Platzhalter nicht.
	if _image != null and _placeholder != null:
		_placeholder.visible = false
	harvested.connect(_on_harvested)
	if _health != null:
		_health.died.connect(_on_died)
	if _hurtbox != null:
		_hurtbox.hit_received.connect(_on_hit_received)


## Lässt er sich gerade ernten? Ein zerstörter Stock gibt keinen Honig mehr.
func can_harvest() -> bool:
	return not is_destroyed and super()


## Zustand für den Spielstand: wie oft geerntet und ob zerstört.
func get_saved_state() -> Dictionary:
	var data := super()
	if is_destroyed:
		data["destroyed"] = true
	return data


## Stellt den Zustand aus dem Spielstand her - ohne Beute, Splitter und Schwarm.
func apply_saved_state(data: Dictionary) -> void:
	super(data)
	if data.get("destroyed") == true:
		_break(false)


func _on_harvested(_actor: Node) -> void:
	hive_changed.emit()


func _on_hit_received(_damage: float, direction: Vector2) -> void:
	_hit_direction = direction


func _on_died() -> void:
	_break(true)


## Bestellt den Schwarm. Verzögert gerufen: Der Tod kommt in Health vor der Meldung des
## Treffers, so kennt der Stock hier schon die Richtung des letzten.
func _request_swarm() -> void:
	if swarm_scene == null:
		return
	var setup := {"attack_direction": _hit_direction}
	EventBus.enemy_requested.emit(swarm_scene, global_position + swarm_offset, setup)


func _break(fresh: bool) -> void:
	if is_destroyed:
		return
	is_destroyed = true
	# Verzögert: Der Tod kann mitten in einer Abfrage der Physik eintreten.
	if _hurtbox != null:
		_hurtbox.set_deferred("monitorable", false)
	if _interactable != null:
		_interactable.enabled = false
	if is_on:
		is_on = false
		state_changed.emit(false)
	if _placeholder != null:
		_placeholder.set("color", broken_color)
		_placeholder.queue_redraw()
	if _image != null:
		_image.modulate = broken_tint
	if _colony != null:
		_colony.scatter()
	if not fresh:
		return
	destroyed.emit()
	_request_swarm.call_deferred()
	hive_changed.emit()
