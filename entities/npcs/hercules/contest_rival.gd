class_name ContestRival
extends Npc
## ContestRival - der Gegner im Wettwerfen (L2b): Herkules.
##
## Er erbt alles vom Npc. Eine Gesprächszeile mit der Wirkung action "contest_start" beginnt
## den Wettkampf (contest). Solange er läuft, lässt er sich nicht ansprechen, dreht sich zu
## den Scheiben und holt bei jedem Wurf aus. Führt er weit, gibt er an.
## Danach spricht er von selbst: won_dialog, wenn die Figur gewonnen hat - darin steht der
## Preis (reward, marks_done) -, sonst lost_dialog. Nach der ersten Niederlage lädt er mit
## again_dialog kürzer ein. Hat er seinen Preis schon hergegeben, spricht er repeat_dialog;
## von dort gibt es einen Wettkampf nur zum Spaß, mit eigenen Worten am Ende.
## Wer gewinnt, entscheidet der Wettkampf (ThrowingContest), nicht er.
##
## Abschalten: Knoten löschen - es gibt niemanden, gegen den man werfen könnte.

## So heißt die Wirkung einer Gesprächszeile, mit der der Wettkampf beginnt.
const START_ACTION := &"contest_start"
## So lange wartet er darauf, dass das Gespräch danach beginnt, in Sekunden.
const TALK_PATIENCE := 1.0
## So weit wirft er sich beim Wurf nach vorn, in Pixeln.
const LUNGE := 4.0

## Der Wettkampf, zu dem er gehört.
@export var contest: ThrowingContest
## Steht über seinem Kopf, wenn er angibt. Leer: nichts.
@export var boast_emote: EffectData
@export_group("Gespräche")
## Einladung, nachdem die Figur schon einmal verloren hat. Leer: wieder dialog.
@export var again_dialog: DialogData
## Die Figur hat gewonnen: Hier steht der Preis.
@export var won_dialog: DialogData
## Die Figur hat verloren.
@export var lost_dialog: DialogData
## Gewonnen, nur zum Spaß.
@export var fun_won_dialog: DialogData
## Verloren, nur zum Spaß.
@export var fun_lost_dialog: DialogData

var _next_dialog: DialogData
var _action: StringName = &""
var _contestant: Node2D
var _patience := 0.0
var _pose: Tween

@onready var _view := get_node_or_null("CharacterView") as Node2D


func _ready() -> void:
	super()
	if contest == null:
		push_warning("ContestRival %s: kein Wettkampf gewählt - er redet nur." % name)
		return
	contest.started.connect(_on_contest_started)
	contest.rival_threw.connect(_throw_pose)
	contest.cheated.connect(_throw_pose)
	contest.boasted.connect(_boast)
	contest.finished.connect(_on_contest_finished)
	contest.cancelled.connect(_on_contest_cancelled)


func _process(delta: float) -> void:
	# Ist das Dialogfenster gerade belegt, versucht er es nicht ewig.
	if _patience <= 0.0 or _next_dialog == null:
		return
	if is_talking():
		_patience = 0.0
		return
	_patience -= delta
	if _patience <= 0.0:
		_next_dialog = null


func current_dialog() -> DialogData:
	if _next_dialog != null:
		return _next_dialog
	if not is_done and again_dialog != null and contest != null and contest.losses > 0:
		return again_dialog
	return super()


func get_dialogs() -> Array[DialogData]:
	var result: Array[DialogData] = super()
	for source in [again_dialog, won_dialog, lost_dialog, fun_won_dialog, fun_lost_dialog]:
		var talk := source as DialogData
		if talk != null and not result.has(talk):
			result.append(talk)
	return result


func _on_interacted(actor: Node) -> void:
	if contest != null and contest.is_running():
		return
	super(actor)


func _on_dialog_started(player_id: int, source_id: int) -> void:
	super(player_id, source_id)
	if source_id == get_instance_id():
		_action = &""


func _on_dialog_line_shown(player_id: int, source_id: int, line: Resource) -> void:
	super(player_id, source_id, line)
	if source_id != get_instance_id():
		return
	var dialog_line := line as DialogLine
	_action = dialog_line.action if dialog_line != null else &""


func _on_dialog_finished(player_id: int, source_id: int, completed: bool) -> void:
	var partner := _partner
	super(player_id, source_id, completed)
	if source_id != get_instance_id():
		return
	_next_dialog = null
	if completed and _action == START_ACTION and contest != null:
		contest.start(partner)


func _on_contest_started(player: Node2D) -> void:
	_contestant = player
	_set_reachable(false)
	facing = Vector2.UP


func _on_contest_finished(has_won: bool) -> void:
	_set_reachable(true)
	var talk := won_dialog if has_won else lost_dialog
	if is_done:
		talk = fun_won_dialog if has_won else fun_lost_dialog
	if talk == null or not is_instance_valid(_contestant):
		return
	facing = (_contestant.global_position - global_position).normalized()
	_next_dialog = talk
	_patience = TALK_PATIENCE
	super._on_interacted(_contestant)


func _on_contest_cancelled() -> void:
	_set_reachable(true)
	facing = start_facing
	_refresh_bubble()


func _set_reachable(reachable: bool) -> void:
	if _interactable != null:
		_interactable.enabled = reachable
	if _bubble != null and not reachable:
		_bubble.visible = false


# Er wirft sich kurz nach vorn, dorthin.
func _throw_pose(at: Vector2) -> void:
	facing = (at - global_position).normalized()
	_move_view([[facing * LUNGE, 0.06], [Vector2.ZERO, 0.18]])


# Er dreht sich zum Publikum und lässt die Muskeln spielen.
func _boast() -> void:
	facing = Vector2.DOWN
	if boast_emote != null:
		OneShotEffect.spawn(boast_emote, global_position, self)
	_move_view([[Vector2(-2.0, -3.0), 0.12], [Vector2.ZERO, 0.12], [Vector2(2.0, -3.0), 0.12], [Vector2.ZERO, 0.12], [Vector2(0.0, -5.0), 0.14], [Vector2.ZERO, 0.14]])


func _move_view(steps: Array) -> void:
	if _view == null:
		return
	if _pose != null and _pose.is_valid():
		_pose.kill()
	_pose = create_tween()
	for step: Array in steps:
		_pose.tween_property(_view, "position", step[0], step[1])
