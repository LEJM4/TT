class_name CompanionOffer
extends Node2D
## CompanionOffer - ein Tier oder eine Figur im Level möchte ein Begleiter werden (Z), etwa
## der Wolf, sobald sein Fluch gebrochen ist.
##
## Benutzung: die Szene companion_offer.tscn als Kind an das Tier hängen und im Inspektor
## wählen: companion_id - ein Eintrag in data/companions/companions.tres -, das Gespräch
## dialog und mit ready_method eine Methode des Tiers, die sagt, ob es schon zutraulich ist.
## Dann steht über ihm die Sprechblase, und E führt das Gespräch (Kind TalkAction). Endet es
## mit der Aktion "join" (DialogLine.action), bittet der Baustein GameState, dass sich der
## Begleiter anschließt (EventBus.companion_join_requested) - er erscheint genau hier, und
## das Tier im Level verschwindet, denn es ist ja dasselbe. Mit einer anderen Antwort
## geschieht nichts; es wartet weiter.
## Hat sich der Begleiter schon angeschlossen, ist das Tier vom Betreten des Levels an weg.
## Er entscheidet nichts: Ob sich jemand anschließt, sagt nur GameState.
##
## Kinder und was ohne sie passiert:
##   Interactable  Taste E       - ohne: Es lässt sich nicht ansprechen.
##   TalkAction    Dialogfenster - ohne: E bittet gleich, ohne Gespräch.
##   TalkBubble    Sprechblase   - ohne: Man sieht dem Tier nicht an, dass es etwas will.
##
## Abschalten: Knoten löschen - das Tier bleibt, was es ist, und niemand schließt sich an.

## Aktion der Gesprächszeile, nach der sich das Tier anschließt.
const JOIN_ACTION := &"join"

## Kennung des Begleiters aus data/companions/companions.tres, etwa "wolf".
@export var companion_id: StringName = &""
## Das Gespräch, wenn man es anspricht.
@export var dialog: DialogData
## Methode des Elternknotens, die true liefert, sobald er bereit ist, etwa "is_tame".
## Leer: von Anfang an.
@export var ready_method: StringName = &""

var _holder: Node2D
var _gone := false

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _bubble := get_node_or_null("TalkBubble") as CanvasItem


func _ready() -> void:
	_holder = get_parent() as Node2D
	if _holder == null or companion_id == &"":
		push_warning("CompanionOffer %s: Eltern oder Begleiter fehlt - niemand schließt sich an." % name)
		set_physics_process(false)
		return
	if ready_method != &"" and not _holder.has_method(ready_method):
		push_warning("CompanionOffer: %s kennt die Methode \"%s\" nicht." % [_holder.name, ready_method])
	EventBus.companion_joined.connect(_on_companion_joined)
	if _interactable != null:
		_interactable.enabled = false
		_interactable.interacted.connect(_on_interacted)
	if _talk != null:
		_talk.action_chosen.connect(_on_action_chosen)
	if _bubble != null:
		_bubble.visible = false
	if _has_joined():
		_leave.call_deferred()


func _physics_process(_delta: float) -> void:
	var open := not _gone and is_willing() and not (_talk != null and _talk.is_talking())
	if _interactable != null:
		_interactable.enabled = open
	if _bubble != null:
		_bubble.visible = open


## Möchte es sich gerade anschließen?
func is_willing() -> bool:
	if ready_method == &"" or not _holder.has_method(ready_method):
		return ready_method == &""
	return bool(_holder.call(ready_method))


func _on_interacted(actor: Node) -> void:
	if _talk != null and dialog != null:
		_talk.talk(actor, dialog)
		return
	var player_id: Variant = actor.get("player_id") if actor != null else null
	if player_id is int:
		_join(int(player_id))


func _on_action_chosen(action: StringName, player_id: int) -> void:
	if action == JOIN_ACTION:
		_join(player_id)


func _join(player_id: int) -> void:
	if _gone:
		return
	EventBus.companion_join_requested.emit(player_id, companion_id, _holder.global_position)
	if _game_state() == null:
		# Ohne Spielstand antwortet niemand; der CompanionSpawner hat ihn gleich gebracht.
		_leave()


func _on_companion_joined(_player_id: int, who: StringName, _position: Vector2) -> void:
	if who == companion_id:
		_leave()


# Das Tier im Level verschwindet - es ist jetzt der Begleiter.
func _leave() -> void:
	if _gone or not is_instance_valid(_holder):
		return
	_gone = true
	EventBus.debug_value_changed.emit(String(_holder.name), "")
	_holder.queue_free()


func _has_joined() -> bool:
	var state := _game_state()
	return state != null and bool(state.call("has_companion", companion_id))


func _game_state() -> Node:
	return get_node_or_null("/root/GameState")
