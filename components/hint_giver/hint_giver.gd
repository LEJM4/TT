class_name HintGiver
extends Node2D
## HintGiver - lässt einen Begleiter Tipps geben (L1d), etwa den Bären.
##
## Benutzung: die Szene hint_giver.tscn als Kind an einen Begleiter hängen und im
## Inspektor Sprecher und Werte wählen. Welcher Tipp gerade weiterhilft, weiß der
## HintGuide des Levels; hier wird nur gefragt und erzählt.
## Gibt es etwas Neues (EventBus.hint_state_changed), erscheint über dem Begleiter
## die Sprechblase TalkBubble, und E neben ihm fragt ihn. Ohne Sprechblase geht das
## auch, wenn die Spielfigur ihn ansieht - so steht die Taste E nicht dauernd im
## Bild, nur weil er ihr folgt. Alles andere mit E geht immer vor: Sein Interactable
## hat focus_priority -1.
## Die Antwort (hint_given) zeigt das Dialogfenster über das Kind TalkAction; der
## Begleiter blickt dabei in die Richtung des Ziels: Er bekommt sie als
## look_direction, wenn er diesen Wert hat (Companion). Während er jemanden
## begrüßt, schweigt er, ebenso, solange er an seinem Platz ruht (Z).
## Wer etwas anderes weiß als der HintGuide, erbt dieses Skript und füllt _listen() - so
## der Wolf mit DangerSense (Z).
## Er entscheidet nichts und merkt sich nichts; im Online-Spiel fragt jede Figur
## auf ihrem eigenen Rechner.
##
## Kinder und was ohne sie passiert:
##   Interactable  Taste E       - ohne: Man kann ihn nicht fragen, keine Sprechblase.
##   TalkAction    Dialogfenster - ohne: ebenso.
##   TalkBubble    Sprechblase   - ohne: Neues sieht man ihm nicht an.
##
## Abschalten: Knoten löschen - der Begleiter folgt nur. Ohne HintGuide im Level
## bleibt er stumm.

## Er hat der Spielfigur einen Tipp erzählt.
signal hint_told(player_id: int)

## Wer im Dialogfenster spricht: Name und Porträt.
@export var speaker: DialogSpeaker
## Werte-Datei mit Abstand und Blick.
@export var settings: HintGiverSettings

# Je Spielfigur: Gibt es Tipps, und ist der wichtigste neu?
var _has_hint := {}
var _has_new := {}
# Die Figur, die gerade fragt, und die Richtung, in die er beim Erzählen blickt.
var _asking: Node
var _direction := Vector2.ZERO

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _bubble := get_node_or_null("TalkBubble") as CanvasItem


func _ready() -> void:
	if settings == null:
		push_warning("HintGiver an %s: keine Werte-Datei gesetzt, nutze Standardwerte." % _holder_name())
		settings = HintGiverSettings.new()
	if _bubble != null:
		_bubble.visible = false
	if _interactable != null:
		_interactable.enabled = false
		_interactable.interacted.connect(_on_interacted)
	if _talk != null:
		_talk.talk_started.connect(_on_talk_started)
		_talk.talk_finished.connect(_on_talk_finished)
	_listen()


## Woher er weiß, was es zu erzählen gibt: vom HintGuide des Levels. Erbende Bausteine
## fragen woanders (Z).
func _listen() -> void:
	EventBus.hint_state_changed.connect(_on_hint_state_changed)
	EventBus.hint_given.connect(_on_hint_given)
	# Er kommt meist erst später ins Level und hat die letzte Meldung verpasst.
	EventBus.hint_state_requested.emit()


func _physics_process(_delta: float) -> void:
	var silent := _is_silent()
	if _bubble != null:
		_bubble.visible = not silent and _interactable != null and _has_new.values().has(true)
	if _interactable != null:
		_interactable.enabled = not silent and _can_be_asked()


# Schweigt er gerade - weil er spricht, jemanden begrüßt oder ruht?
func _is_silent() -> bool:
	if _talk == null or _talk.is_talking():
		return true
	var holder := get_parent()
	if holder == null:
		return false
	for reason: StringName in [&"is_greeting", &"is_resting"]:
		if holder.has_method(reason) and bool(holder.call(reason)):
			return true
	return false


# Steht eine Spielfigur bei ihm, die ihn fragen kann?
func _can_be_asked() -> bool:
	for node in get_tree().get_nodes_in_group("players"):
		var player := node as Node2D
		if player == null or not _has_hint.get(player.get("player_id"), false):
			continue
		var to_me := global_position - player.global_position
		if to_me.length() > settings.ask_distance:
			continue
		if _has_new.get(player.get("player_id"), false) or _looks_at_me(player, to_me):
			return true
	return false


# Sieht die Figur ihn an? Steht sie auf ihm, zählt das auch.
func _looks_at_me(player: Node2D, to_me: Vector2) -> bool:
	var facing: Variant = player.get("facing")
	if not facing is Vector2 or to_me.length() < 1.0:
		return true
	return absf((facing as Vector2).angle_to(to_me)) <= deg_to_rad(settings.look_angle)


func _on_hint_state_changed(player_id: int, has_hint: bool, is_new: bool) -> void:
	_has_hint[player_id] = has_hint
	_has_new[player_id] = is_new


func _on_interacted(actor: Node) -> void:
	var player_id: Variant = actor.get("player_id") if actor != null else null
	if not player_id is int:
		return
	_asking = actor
	EventBus.hint_requested.emit(int(player_id), get_instance_id())


func _on_hint_given(_player_id: int, source_id: int, text: String, direction: Vector2) -> void:
	if source_id != get_instance_id() or _talk == null or not is_instance_valid(_asking):
		return
	var line := DialogLine.new()
	line.text = text
	var lines: Array[DialogLine] = [line]
	var dialog := DialogData.new()
	dialog.speaker = speaker
	dialog.lines = lines
	_direction = direction
	_talk.talk(_asking, dialog)


func _on_talk_started(player_id: int) -> void:
	_point(_direction)
	hint_told.emit(player_id)


func _on_talk_finished(_player_id: int, _completed: bool) -> void:
	_asking = null
	if settings.look_time <= 0.0:
		_point(Vector2.ZERO)
		return
	get_tree().create_timer(settings.look_time, false).timeout.connect(_on_look_time_over)


func _on_look_time_over() -> void:
	# Fragt inzwischen wieder jemand, gilt schon die neue Richtung.
	if _talk != null and not _talk.is_talking():
		_point(Vector2.ZERO)


# Lässt den Begleiter in eine Richtung blicken; ZERO: wieder zu seiner Figur.
func _point(direction: Vector2) -> void:
	var holder := get_parent()
	if holder != null and "look_direction" in holder:
		holder.set("look_direction", direction.normalized())


func _holder_name() -> String:
	var holder := get_parent()
	return String(holder.name) if holder != null else String(name)
