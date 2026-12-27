class_name SendBack
extends Node
## SendBack - schickt eine Figur an eine andere Stelle im Level zurück (L4b): die Retoure.
##
## Hängt als Kind an einem Ding, das meldet, wen es erwischt hat: ein Stempel (Press, Signal
## caught) oder ein Feld (Area2D, Signal body_entered) - welches Signal, sagt signal_name. Dann
## bittet er darum, die Figur nach target zu versetzen (teleport_requested). Ist sie gerade erst
## irgendwo angekommen, nimmt der PlayerTeleporter keine Bitte an; darum fragt er nach, bis es
## klappt. Erst dann steht oben in der Mitte der Hinweis. Schaden macht er nicht. Jede Figur geht
## für sich. Wer im Admin-Modus ist, bleibt, wo er ist (27.12.2026).
##
## Abschalten: Knoten löschen - es geschieht nichts mehr.

## Er hat diese Figur zurückgeschickt; sie ist da.
signal sent(actor: Node)

## So oft fragt er nach, in Sekunden.
const RETRY_TIME := 0.15
## So lange versucht er es, in Sekunden.
const GIVE_UP_TIME := 3.0

## Dorthin geht es.
@export var target: NodePath
## Auf dieses Signal hört er am Elternknoten; es nennt die Figur.
@export var signal_name: StringName = &"caught"
## Der Hinweis oben in der Mitte: klein und gross. Leer: keiner.
@export var notice_kind := "Retoure"
@export var notice_title := "Annahme verweigert"

# Wer gerade auf dem Weg ist: player_id -> verbleibende Zeit.
var _waiting := {}
var _clock := 0.0


func _ready() -> void:
	EventBus.player_teleported.connect(_on_player_teleported)
	var holder := get_parent()
	if holder == null or not holder.has_signal(signal_name):
		push_warning("SendBack %s: \"%s\" hat kein Signal %s." % [name, holder.name if holder != null else &"?", signal_name])
		return
	holder.connect(signal_name, send)


func _physics_process(delta: float) -> void:
	if _waiting.is_empty():
		return
	_clock -= delta
	var asks := _clock <= 0.0
	if asks:
		_clock = RETRY_TIME
	for player_id: int in _waiting.keys():
		_waiting[player_id] = float(_waiting[player_id]) - delta
		if float(_waiting[player_id]) <= 0.0 or _find_player(player_id) == null:
			_waiting.erase(player_id)
		elif asks:
			_ask(player_id)


## Schickt diese Figur zurück, wenn es eine Spielfigur ist.
func send(actor: Node) -> void:
	if actor == null or not actor.is_in_group(&"players") or not actor.get("player_id") is int:
		return
	if actor.is_in_group(&"admins"):
		return
	if get_node_or_null(target) as Node2D == null:
		push_warning("SendBack %s: Das Ziel fehlt." % name)
		return
	var player_id := int(actor.get("player_id"))
	if _waiting.has(player_id):
		return
	_waiting[player_id] = GIVE_UP_TIME
	_clock = RETRY_TIME
	_ask(player_id)


func _ask(player_id: int) -> void:
	var place := get_node_or_null(target) as Node2D
	if place != null:
		EventBus.teleport_requested.emit(player_id, place.global_position)


func _on_player_teleported(player_id: int, _place: Vector2) -> void:
	if not _waiting.has(player_id):
		return
	_waiting.erase(player_id)
	if not notice_title.is_empty():
		EventBus.notice_requested.emit(notice_kind, notice_title)
	sent.emit(_find_player(player_id))


func _find_player(player_id: int) -> Node:
	for node in get_tree().get_nodes_in_group(&"players"):
		if node.get("player_id") == player_id:
			return node
	return null
