class_name RunUp
extends SpotMover
## RunUp - ein NPC kommt angelaufen, wenn man das Level zum ersten Mal betritt (L2a).
##
## Hängt als Kind "RunUp" an einem NPC, etwa der Erfinderin am Strand. Im Level steht der NPC
## dort, wo er ankommen soll. Kennt man ihn noch nicht - ist das Kind "Condition"
## (MissionCondition) noch nicht erfüllt -, beginnt er bei start, läuft nach delay Sekunden los
## und bleibt an seinem Platz stehen. Ist dort jemand in der Nähe, spricht er ihn gleich an.
## Sonst bleibt alles, wie es ist: Er steht an seinem Platz.
## Den Weg findet wie beim SpotMover das Geschwister "Navigator"; spot braucht er nicht.
## Werte: data/npcs/run_up.tres (SpotMoverSettings).
##
## Abschalten: Knoten löschen - der NPC steht von Anfang an da und wartet.

## Nach so vielen Schritten der Physik steht fest, ob die Bedingung erfüllt ist: Die erste
## Liste der Missionen kommt gleich nach dem Betreten.
const KNOWN_AFTER := 3

## Hier beginnt er.
@export var start: Node2D
## So lange nach dem Betreten läuft er los, in Sekunden.
@export_range(0.0, 20.0, 0.1) var delay := 1.4
## Ist er da und jemand so nah, spricht er ihn an, in Pixeln. 0: nie.
@export_range(0.0, 400.0, 1.0) var talk_distance := 72.0

var _steps := 0
var _home: Marker2D


func _ready() -> void:
	if settings == null:
		push_warning("RunUp: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = SpotMoverSettings.new()
	_body = get_parent() as Node2D
	if _body == null or start == null:
		push_warning("RunUp %s: Figur oder Startpunkt fehlt - sie bleibt stehen." % get_path())
		set_physics_process(false)
		return
	arrived.connect(_on_arrived)


func _physics_process(delta: float) -> void:
	_steps += 1
	if _steps < KNOWN_AFTER:
		return
	if _steps == KNOWN_AFTER:
		if _condition != null and _condition.is_met:
			set_physics_process(false)
			return
		_prepare()
	_age += delta
	if _age < delay:
		return
	if not _walking:
		_begin_walk()
	_walk(delta)


# Merkt sich den Platz im Level und stellt die Figur an den Startpunkt.
func _prepare() -> void:
	_home = Marker2D.new()
	add_child(_home)
	_home.global_position = _body.global_position
	spot = _home
	_body.global_position = start.global_position
	_look(_home.global_position - start.global_position)


func _on_arrived() -> void:
	set_physics_process(false)
	var interactable := _body.get_node_or_null("Interactable") as Interactable
	if interactable == null or talk_distance <= 0.0:
		return
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and player.get("is_dead") != true and _body.global_position.distance_to(player.global_position) <= talk_distance:
			interactable.interact(player)
			return
