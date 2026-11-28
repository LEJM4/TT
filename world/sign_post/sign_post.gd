class_name SignPost
extends StaticBody2D
## SignPost - ein Schild: E zeigt seinen Text im Dialogfenster (M21).
##
## E (Kind Interactable) beginnt das Gespräch dialog über das Kind TalkAction -
## meist eine Zeile, etwa "Hier entsteht die Antike." mit dem Sprecher "Schild".
## Solange es läuft, wirkt E am Schild nicht. Den Text schreibt jedes Level selbst
## als Gespräch unter data/dialogs/, etwa sign_antiquity.tres.
## Das Bild zeigt PropView mit data/skins/sign_post.tres. Es liegt als fester
## Körper auf "world": Figuren und Geschosse halten daran.
##
## Abschalten: Knoten löschen - das Schild ist nicht da.

## Das Gespräch am Schild, meist eine Zeile Text.
@export var dialog: DialogData

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _talk := get_node_or_null("TalkAction") as TalkAction


func _ready() -> void:
	if dialog == null:
		push_warning("SignPost %s: kein Text gesetzt - E bewirkt nichts." % name)
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)
	if _talk != null:
		_talk.talk_started.connect(_on_talk_started)
		_talk.talk_finished.connect(_on_talk_finished)


func _on_interacted(actor: Node) -> void:
	if dialog == null:
		return
	if _talk == null:
		push_warning("SignPost %s: Das Kind TalkAction fehlt - E bewirkt nichts." % name)
		return
	_talk.talk(actor, dialog)


func _on_talk_started(_player_id: int) -> void:
	if _interactable != null:
		_interactable.enabled = false


func _on_talk_finished(_player_id: int, _completed: bool) -> void:
	if _interactable != null:
		_interactable.enabled = true
