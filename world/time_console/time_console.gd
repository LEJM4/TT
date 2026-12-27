class_name TimeConsole
extends StaticBody2D
## TimeConsole - die Zeitsteuerung in der Zeitkapsel: Hier wählt die Spielfigur
## das Ziel der Reise (M18).
##
## Seit M21 öffnet E (Kind Interactable) das Zeitreise-Fenster der Figur
## (EventBus.travel_window_requested): alle Epochen, offen oder gesperrt; gewählt
## und gereist wird dort. Hört kein Fenster zu, führt die Zeitsteuerung wie vor
## M21 das Gespräch dialog (Kind TalkAction): "Wohin soll die Reise gehen?" mit
## bis zu drei Antworten. Die Zeile, nach der das Gespräch endet, nennt mit ihrer
## Aktion (DialogLine.action) das Ziel - die Kennung eines Levels aus
## data/world/travel.tres, etwa "test_field". Dann meldet die Zeitsteuerung
## travel_requested; reisen tut der SceneManager - seit M21 nur in ein offenes
## Level. Ohne Aktion - "Hierbleiben" - oder mit Esc geschieht nichts.
## Ein neues Ziel im Gespräch: eine Antwort und eine Zeile mit seiner Kennung als
## Aktion in data/dialogs/time_console.tres. Seit Z geht bei travel_window_requested
## zuerst die Zeitkarte auf (ui/menus/time_map/). In der Zeitkapsel steht der Kristall auf
## einem Pult: world/capsule/capsule_console.tscn erbt diese Szene.
## Das Bild zeigt PropView mit data/skins/time_console.tres - den Kristall.
## Ihr Körper liegt auf "world": Figuren und Geschosse halten an ihr.
##
## Abschalten: Knoten löschen - aus der Zeitkapsel geht es nur noch mit F4 hinaus.
## Ohne das Zeitreise-Fenster im LevelFrame gilt wieder das Gespräch.

## Gespräch an der Zeitsteuerung: Frage nach dem Ziel, je Ziel eine Zeile mit Aktion.
@export var dialog: DialogData

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _talk := get_node_or_null("TalkAction") as TalkAction


func _ready() -> void:
	if dialog == null:
		push_warning("TimeConsole %s: kein Gespräch gesetzt - E bewirkt nichts." % name)
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)
	if _talk != null:
		_talk.talk_started.connect(_on_talk_started)
		_talk.talk_finished.connect(_on_talk_finished)
		_talk.action_chosen.connect(_on_action_chosen)


func _on_interacted(actor: Node) -> void:
	# Seit M21: das Zeitreise-Fenster der Figur, wenn eins zuhört.
	var player_id: Variant = actor.get("player_id") if actor != null else null
	if player_id is int and not EventBus.travel_window_requested.get_connections().is_empty():
		EventBus.travel_window_requested.emit(int(player_id))
		return
	if dialog == null:
		return
	if _talk == null:
		push_warning("TimeConsole %s: Das Kind TalkAction fehlt - E bewirkt nichts." % name)
		return
	_talk.talk(actor, dialog)


func _on_talk_started(_player_id: int) -> void:
	if _interactable != null:
		_interactable.enabled = false


func _on_talk_finished(_player_id: int, _completed: bool) -> void:
	if _interactable != null:
		_interactable.enabled = true


func _on_action_chosen(action: StringName, player_id: int) -> void:
	if get_node_or_null("/root/SceneManager") == null:
		push_warning("TimeConsole %s: Kein SceneManager - die Reise fällt aus." % name)
	EventBus.travel_requested.emit(player_id, String(action))
