class_name Harvestable
extends StaticBody2D
## Harvestable - etwas, das E erntet: ein Beerenbusch, eine Quelle (M21).
##
## E (Kind Interactable) erntet: Das Ding meldet harvested, und sein Kind
## LootDropper gibt die Beute aus data/loot/ - etwa zwei Beeren. Seit dem
## 05.12.2026 kommt sie direkt ins Inventar der Figur, die E gedrückt hat
## (give_to_actor); was nicht passt, springt wie jede Beute heraus.
## uses sagt, wie oft das geht; danach ist es leer: PropView zeigt das Bild "aus" -
## am Busch fehlen die Beeren -, und E wirkt nicht mehr. Mit uses 0 geht es immer
## wieder, etwa an einer Quelle. Zwischen zwei Ernten liegt cooldown; die Zeit
## steht mit der Welt still.
## Wie oft schon geerntet wurde, merkt sich sein Kind "Persistent" im Spielstand:
## Tod und Beenden behalten das, ein Abbruch der Reise lässt alles nachwachsen.
## Ob geerntet wird, entscheidet nur harvest() - die eine Stelle für den Mehrspieler.
## Fertige Dinge liegen daneben: berry_bush.tscn und water_spring.tscn.
## Es liegt als fester Körper auf "world": Figuren und Geschosse halten daran.
##
## Abschalten: Knoten löschen - dort gibt es nichts zu ernten.

## Voll oder leer; is_on heißt: Es gibt noch etwas zu ernten (für PropView).
signal state_changed(is_on: bool)
## Es wurde geerntet; actor ist die Figur, die E gedrückt hat.
signal harvested(actor: Node)

## So oft lässt es sich ernten; 0: immer wieder.
@export_range(0, 99) var uses := 1
## Pause zwischen zwei Ernten, in Sekunden.
@export_range(0.0, 10.0, 0.05) var cooldown := 0.5

## Gibt es noch etwas zu ernten? Unter diesem Namen liest PropView den Zustand.
var is_on := true
## So oft wurde schon geerntet.
var harvest_count := 0

var _wait := 0.0

@onready var _interactable := get_node_or_null("Interactable") as Interactable


func _ready() -> void:
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)
	_update()
	state_changed.emit(is_on)


func _process(delta: float) -> void:
	if _wait > 0.0:
		_wait = maxf(_wait - delta, 0.0)


## Lässt es sich gerade ernten - nicht leer und nicht in der Pause nach einer Ernte?
func can_harvest() -> bool:
	return is_on and _wait <= 0.0


## Erntet für actor, wenn es gerade geht. Liefert, ob geerntet wurde.
func harvest(actor: Node = null) -> bool:
	if not can_harvest():
		return false
	harvest_count += 1
	_wait = maxf(cooldown, 0.0)
	var was_on := is_on
	_update()
	if was_on != is_on:
		state_changed.emit(is_on)
	harvested.emit(actor)
	return true


## Zustand für den Spielstand: wie oft schon geerntet wurde. Leer, solange nichts
## geerntet ist oder es unerschöpflich ist (uses 0).
func get_saved_state() -> Dictionary:
	if harvest_count <= 0 or uses <= 0:
		return {}
	return {"harvested": harvest_count}


## Stellt den Zustand aus dem Spielstand her - ohne Beute.
func apply_saved_state(data: Dictionary) -> void:
	var saved: Variant = data.get("harvested")
	if not (saved is int or saved is float) or uses <= 0:
		return
	harvest_count = maxi(int(saved), 0)
	var was_on := is_on
	_update()
	if was_on != is_on:
		state_changed.emit(is_on)


func _on_interacted(actor: Node) -> void:
	harvest(actor)


func _update() -> void:
	is_on = uses <= 0 or harvest_count < uses
	if _interactable != null:
		_interactable.enabled = is_on
