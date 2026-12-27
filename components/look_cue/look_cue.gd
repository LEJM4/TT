class_name LookCue
extends Node
## LookCue - lenkt den Blick, während jemand spricht (L2a).
##
## Hängt als Kind an einem Sprecher, etwa der Erfinderin. Zeigt das Dialogfenster eine seiner
## Zeilen (lines, die Namen der Gesprächszeilen), blickt die Kamera dieses Spielers auf target -
## etwa zur Insel des Zyklopen -, und er meldet looked. Bei der nächsten anderen Zeile oder wenn
## das Gespräch endet, blickt sie zurück zur Figur.
## Die Zeilen selbst bleiben Text; wohin geblickt wird, steht nur hier im Level.
##
## Abschalten: Knoten löschen - die Kamera bleibt bei der Figur.

## Der Blick geht jetzt zum Ziel.
signal looked(player_id: int)

## Bei diesen Zeilen blickt die Kamera zum Ziel, etwa "look".
@export var lines: Array[StringName] = []
## Dorthin.
@export var target: Node2D

# Wer gerade zum Ziel blickt: Spielernummer -> true.
var _looking := {}


func _ready() -> void:
	EventBus.dialog_line_shown.connect(_on_line_shown)
	EventBus.dialog_finished.connect(func(player_id: int, _source_id: int, _completed: bool) -> void: _look_back(player_id))


func _exit_tree() -> void:
	for player_id: int in _looking.keys():
		_look_back(player_id)


func _on_line_shown(player_id: int, source_id: int, line: Resource) -> void:
	var dialog_line := line as DialogLine
	if dialog_line == null or target == null or get_parent() == null or source_id != get_parent().get_instance_id():
		return
	if not lines.has(dialog_line.id):
		_look_back(player_id)
		return
	if _looking.has(player_id):
		return
	_looking[player_id] = true
	EventBus.camera_focus_changed.emit(player_id, target.global_position, true)
	looked.emit(player_id)


func _look_back(player_id: int) -> void:
	if not _looking.erase(player_id):
		return
	EventBus.camera_focus_changed.emit(player_id, Vector2.ZERO, false)
