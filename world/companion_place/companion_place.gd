class_name CompanionPlace
extends Node2D
## CompanionPlace - der Platz eines Begleiters in der Zeitkapsel (Z): das Kissen des
## Bären, der Korb des Wolfs.
##
## Hier ruht der Begleiter companion_id, wenn ihn niemand mitnimmt. E wechselt: Ruht er
## hier, kommt er mit der Figur mit, und wer bisher bei ihr war, geht an seinen eigenen
## Platz. Ist er schon bei ihr, schickt E ihn hierher - dann geht sie allein.
## Hat er sich noch nicht angeschlossen, ist der Platz leer; E zeigt dann empty_dialog über
## das Kind TalkAction - ohne es tut E nichts, und die Taste zeigt sich nicht.
## Er entscheidet nichts: Er bittet mit EventBus.companion_choice_requested, wählen tut
## GameState, gehen lässt sie der CompanionSpawner des Levels.
## Benutzung: companion_place.tscn ins Level setzen, companion_id wählen, dazu ein Bild; wo
## genau der Begleiter liegt, sagt das Kind RestPoint. Je Begleiter ein Platz im Level.
## Steht in der Gruppe "companion_places".
## Mehrspieler: Jede Figur nimmt einen mit; holt eine den Begleiter einer anderen, geht die
## danach allein.
##
## Abschalten: Knoten löschen - wer hier ruhen würde, ist in der Zeitkapsel nicht zu sehen;
## wählen lässt er sich noch auf der Zeitkarte.

## Gruppe aller Plätze.
const GROUP := &"companion_places"

## Kennung des Begleiters aus data/companions/companions.tres, etwa "bear".
@export var companion_id: StringName = &"bear"
## Das zeigt E, solange er sich noch nicht angeschlossen hat, meist eine Zeile. Leer: nichts.
@export var empty_dialog: DialogData

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _rest := get_node_or_null("RestPoint") as Node2D


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	if companion_id == &"":
		push_warning("CompanionPlace %s: kein Begleiter gewählt - der Platz bleibt leer." % name)
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)


func _physics_process(_delta: float) -> void:
	if _interactable == null:
		return
	var talking := _talk != null and _talk.is_talking()
	_interactable.enabled = not talking and (is_known() or (_talk != null and empty_dialog != null))


## Hier liegt der Begleiter, als Ort in der Welt.
func get_rest_point() -> Vector2:
	return _rest.global_position if _rest != null else global_position


## Hat er sich schon angeschlossen?
func is_known() -> bool:
	var state := _game_state()
	return state != null and bool(state.call("has_companion", companion_id))


func _on_interacted(actor: Node) -> void:
	var player_id: Variant = actor.get("player_id") if actor != null else null
	if not player_id is int:
		return
	if not is_known():
		if _talk != null and empty_dialog != null:
			_talk.talk(actor, empty_dialog)
		return
	var state := _game_state()
	var ids: Array[int] = [int(player_id)]
	var party: Dictionary = state.call("get_party", ids)
	var wanted := companion_id
	if party.has(String(companion_id)):
		# Er ist bei ihr und soll hier bleiben. Hat sie einen anderen gewählt, behält sie den.
		var chosen: StringName = state.call("get_companion_of", int(player_id))
		wanted = &"" if chosen == companion_id else chosen
	EventBus.companion_choice_requested.emit(int(player_id), wanted)


func _game_state() -> Node:
	return get_node_or_null("/root/GameState")
