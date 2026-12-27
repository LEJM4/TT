class_name GreatOak
extends StaticBody2D
## GreatOak - die große Eiche aus dem Rätsel der Steinzeit (L1a).
##
## Wer vor ihr steht - unten vor dem Stamm, im Kind FrontZone - und E drückt
## (Kind Interactable), klopft an. Von der Seite wirkt E nicht, die Taste E zeigt
## sich dort auch nicht.
## Solange ihr Kind Condition (MissionCondition) nicht erfüllt ist - in der
## Steinzeit: Die Figur war noch nicht in der Höhle -, reagiert sie nicht: kein E.
## Mit einem idle_dialog zeigt E solange nur dieses Gespräch über das Kind
## TalkAction; in der Szene ist keins gesetzt.
## Danach zählt jedes E. Beim knocks_needed-ten Mal - seit der Nachbesserung von
## L1a beim ersten - erwacht sie: Viele Blätter fallen (LeavesMany), die Figur
## steht still, und nach awaken_delay Sekunden meldet sie solved_event
## (EventBus.mission_event) und bittet GameState, dass sich companion_id
## anschließt - der Bär erscheint hinter ihr (Kind AppearPoint), läuft zur Figur
## und begrüßt sie (Companion). Mit knocks_needed über 1 rascheln vorher bei jedem
## E ein paar Blätter (LeavesFew). Danach wirkt E an ihr nicht mehr.
## Ob sie erwacht ist, merkt sich ihr Kind "Persistent" im Spielstand; wie oft
## schon geklopft wurde, nicht. Ob sich der Begleiter anschließt, entscheidet nur
## GameState.
## Das Bild ist seit A4b das Original assets/nature/trees/oak_big.png (Kind Image),
## 1 Pixel der Welt sind 10 Bildpunkte. Beim Rascheln neigt es sich um seinen Fuß, die
## Wurzeln bleiben stehen. Steht jemand hinter ihr, wird sie durchsichtig (Kind
## SeeThrough). Der Stamm liegt als fester Körper auf "world".
##
## Abschalten: Knoten löschen - das Rätsel lässt sich nicht lösen; der Bär kommt nicht.

## Jemand hat angeklopft; count ist die Zahl der Klopfer seit dem Laden.
signal knocked(count: int)
## Sie ist erwacht - der Begleiter ist gerufen.
signal awakened
## Sie ist erwacht - das merkt sich Persistent.
signal progress_changed

## So oft muss man E drücken, bis sie erwacht - seit der Nachbesserung von L1a einmal.
@export_range(1, 9) var knocks_needed := 1
## Das Gespräch, solange die Bedingung nicht erfüllt ist, meist eine Zeile. Leer:
## Bis dahin reagiert sie gar nicht - kein E.
@export var idle_dialog: DialogData
## Kennung des Begleiters, der erscheint, aus data/companions/companions.tres.
@export var companion_id: StringName = &"bear"
## Ereignis für Missionen, wenn sie erwacht. Leer: keins.
@export var solved_event: StringName = &"cave_riddle_solved"
## So viele Sekunden fallen die Blätter, bevor der Begleiter erscheint.
@export_range(0.0, 5.0, 0.1) var awaken_delay := 1.2
## So hoch ist sie, in Pixeln - danach richtet sich, wie weit sie sich beim Rascheln neigt.
@export var height := 78.0

## Ist sie erwacht?
var is_awake := false
## So oft wurde seit dem Laden angeklopft.
var knocks := 0

var _awakening := false
var _locked_id := 0
var _shake: Tween

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _front := get_node_or_null("FrontZone") as Area2D
@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _condition := get_node_or_null("Condition") as MissionCondition
@onready var _image := get_node_or_null("Image") as Node2D
@onready var _leaves_few := get_node_or_null("LeavesFew") as CPUParticles2D
@onready var _leaves_many := get_node_or_null("LeavesMany") as CPUParticles2D
@onready var _appear := get_node_or_null("AppearPoint") as Node2D


func _ready() -> void:
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)
	if _condition != null:
		_condition.met_changed.connect(_on_condition_changed)
	_report()


func _exit_tree() -> void:
	_unlock()


func _physics_process(_delta: float) -> void:
	if _interactable == null:
		return
	var usable := not is_awake and not _awakening and not _is_talking() and _anyone_in_front() \
			and (idle_dialog != null or is_listening())
	if _interactable.enabled != usable:
		_interactable.enabled = usable


## Reagiert sie aufs Klopfen - ist die Bedingung erfüllt?
func is_listening() -> bool:
	return _condition == null or _condition.is_met


## Steht actor vor ihr - unten vor dem Stamm?
func is_in_front(actor: Node) -> bool:
	if _front == null:
		return true
	var body := actor as Node2D
	return body != null and _front.overlaps_body(body)


## Zustand für den Spielstand: erwacht oder nicht.
func get_saved_state() -> Dictionary:
	if not is_awake:
		return {}
	return {"awake": true}


## Stellt den Zustand aus dem Spielstand her - ohne Blätter und ohne Begleiter.
func apply_saved_state(data: Dictionary) -> void:
	is_awake = data.get("awake") == true
	_report()


func _on_interacted(actor: Node) -> void:
	if is_awake or _awakening or not is_in_front(actor):
		return
	if not is_listening():
		if _talk != null and idle_dialog != null:
			_talk.talk(actor, idle_dialog)
		return
	knocks += 1
	knocked.emit(knocks)
	_report()
	if knocks < knocks_needed:
		_rustle(_leaves_few, 2.0, 0.3)
		return
	_awaken(actor)


func _awaken(actor: Node) -> void:
	_awakening = true
	var player_id: Variant = actor.get("player_id")
	if player_id is int:
		# Die Figur steht still, solange die Blätter fallen.
		_locked_id = int(player_id)
		EventBus.menu_changed.emit(_locked_id, true)
	_rustle(_leaves_many, 4.0, 0.6)
	get_tree().create_timer(awaken_delay, false).timeout.connect(_on_awaken_delay_over.bind(int(player_id) if player_id is int else 1))


func _on_awaken_delay_over(player_id: int) -> void:
	if not is_inside_tree():
		return
	is_awake = true
	progress_changed.emit()
	awakened.emit()
	if solved_event != &"":
		EventBus.mission_event.emit(solved_event, 1)
	if companion_id != &"":
		var at := _appear.global_position if _appear != null else global_position
		# Erst bitten, dann loslassen: Der Begleiter hält die Figur an, solange er zu ihr läuft.
		EventBus.companion_join_requested.emit(player_id, companion_id, at)
	_awakening = false
	_unlock()
	_report()


func _unlock() -> void:
	if _locked_id == 0:
		return
	var player_id := _locked_id
	_locked_id = 0
	EventBus.menu_changed.emit(player_id, false)


# Blätter fallen und der Baum schwankt: strength Pixel am Wipfel, duration Sekunden.
func _rustle(leaves: CPUParticles2D, strength: float, duration: float) -> void:
	if leaves != null:
		leaves.restart()
	if _image == null:
		return
	if _shake != null and _shake.is_valid():
		_shake.kill()
	_image.skew = 0.0
	_shake = create_tween()
	var lean := atan(strength / maxf(height, 1.0))
	var step := duration / 4.0
	_shake.tween_property(_image, "skew", lean, step)
	_shake.tween_property(_image, "skew", -lean, step)
	_shake.tween_property(_image, "skew", lean * 0.5, step)
	_shake.tween_property(_image, "skew", 0.0, step)


func _on_condition_changed(_is_met: bool) -> void:
	_report()


func _anyone_in_front() -> bool:
	if _front == null:
		return true
	for body in _front.get_overlapping_bodies():
		if body.is_in_group("players"):
			return true
	return false


func _is_talking() -> bool:
	return _talk != null and _talk.is_talking()


# Debug-Zeile "Eiche", etwa "lauscht · 1/2" oder "erwacht".
func _report() -> void:
	var text := "schläft"
	if is_awake:
		text = "erwacht"
	elif is_listening():
		text = "lauscht · %d/%d" % [knocks, knocks_needed]
	EventBus.debug_value_changed.emit("Eiche", text)
