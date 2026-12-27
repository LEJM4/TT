class_name TagKid
extends Npc
## TagKid - ein Kind, das Fangen spielt (L3b): das Kind mit der Mütze des Dorfnarren.
##
## Es rennt in seinem Spielfeld (area, ein Territory) umher. Kommt eine Figur nah heran,
## bleibt es stehen und lässt sich ansprechen. Mitspielen darf nur, wer verkleidet ist wie
## costume_id; alle anderen neckt es (tease_dialog) und rennt davon. Wer richtig verkleidet
## ist, hört invite_dialog; eine Zeile mit der Wirkung action "tag_start" beginnt das Spiel.
## Dann rennt es davon, immer dorthin, wo viel Platz zur Figur ist. Nach run_time ist es
## kurz außer Puste. Wer es catches-mal berührt, bevor die Zeit um ist, gewinnt: won_dialog,
## darin die Belohnung (reward) und marks_done. Sonst lost_dialog, und man darf noch einmal.
## Fliegt die Verkleidung mitten im Spiel auf, ist es sofort vorbei (exposed_dialog).
## Zeit und Stand meldet es dem HUD über EventBus.challenge_changed. Wer gewonnen hat,
## entscheidet nur es selbst - auch später im Mehrspieler.
## Ist es erledigt, trägt es done_skin und spielt weiter; dann sagt es repeat_dialog.
## Den Weg um Hindernisse findet sein Kind "Navigator" (N1). Es hält niemanden auf.
## Werte: data/npcs/tag_kid.tres.
##
## Abschalten: Knoten löschen - es gibt niemanden zu fangen.

## Das Spiel beginnt.
signal tag_started(player: Node2D)
## Das Kind ist berührt worden, zum count-ten Mal.
signal tagged(count: int)
## Das Spiel ist vorbei.
signal tag_finished(won: bool)
## Es ist außer Puste - für das Zeichen über dem Kopf.
signal got_tired

enum Mode { PLAY, WATCH, TALK, HEAD_START, RUN }

## Anzeigenamen der Zustände, in der Reihenfolge von Mode.
const MODE_NAMES: Array[String] = ["spielt", "schaut", "spricht", "läuft los", "rennt weg"]
## So heißt die Wirkung einer Gesprächszeile, mit der das Spiel beginnt.
const START_ACTION := &"tag_start"
## So viele Ziele vergleicht es beim Weglaufen.
const CHOICES := 24
## So viel Abstand hält sein Weg möglichst zur Figur, in Pixeln.
const DETOUR := 44.0
## So weit rennt es mindestens, wenn es jemanden geneckt hat, in Pixeln.
const TEASE_WAY := 90.0
## Ab so wenigen Pixeln ist ein Ziel erreicht.
const ARRIVE_DISTANCE := 3.0
## So lange wartet es darauf, dass das Gespräch nach dem Spiel beginnt, in Sekunden.
const TALK_PATIENCE := 0.5

## Werte-Datei.
@export var settings: TagSettings
## Das Spielfeld. Leer: Es bleibt stehen.
@export var area: Territory
## Mitspielen darf nur, wer so verkleidet ist. Leer: jeder.
@export var costume_id: StringName = &"child"
## Name des Spiels in der Anzeige.
@export var game_title := "Fangen"
## So sieht es aus, wenn es erledigt ist, etwa ohne die Mütze. Leer: wie vorher.
@export var done_skin: CharacterSkin

@export_group("Gespräche")
## Für alle, die nicht mitspielen dürfen.
@export var tease_dialog: DialogData
## Die Einladung; eine Zeile darin hat die Wirkung "tag_start".
@export var invite_dialog: DialogData
## Gewonnen.
@export var won_dialog: DialogData
## Verloren.
@export var lost_dialog: DialogData
## Die Verkleidung ist mitten im Spiel aufgeflogen.
@export var exposed_dialog: DialogData

var mode := Mode.PLAY
## So oft ist es in diesem Spiel schon berührt worden.
var count := 0

var _visitor: Node2D
var _rival: Node2D
var _next_dialog: DialogData
var _action: StringName = &""
var _goal := Vector2.ZERO
var _pause := 0.0
var _time_left := 0.0
var _breath := 0.0
var _tired := false
var _safe := 0.0
var _decide := 0.0
var _patience := 0.0
var _shown_second := -1
# Es hat gerade jemanden geneckt und rennt davon.
var _teasing := false

@onready var _view := get_node_or_null("CharacterView") as CharacterView
@onready var _navigator := get_node_or_null("Navigator") as Navigator


func _ready() -> void:
	if settings == null:
		push_warning("TagKid %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = TagSettings.new()
	if area == null:
		push_warning("TagKid %s: kein Spielfeld gesetzt - es bleibt stehen." % name)
	# Es läuft umher: Fest wäre es nur im Weg, auch für die Wege der anderen.
	collision_layer = 0
	_goal = global_position
	super()
	EventBus.player_teleported.connect(_on_player_teleported)
	_dress()


func _exit_tree() -> void:
	if is_playing():
		_clear_display()


func _physics_process(delta: float) -> void:
	match mode:
		Mode.PLAY:
			_play(delta)
		Mode.WATCH:
			_watch()
		Mode.TALK:
			_wait_for_talk(delta)
		Mode.HEAD_START, Mode.RUN:
			_run(delta)


## Läuft gerade ein Spiel?
func is_playing() -> bool:
	return mode == Mode.HEAD_START or mode == Mode.RUN


## Ist es gerade außer Puste?
func is_tired() -> bool:
	return _tired


## Darf diese Figur mitspielen?
func may_play(figure: Node) -> bool:
	return costume_id == &"" or Disguise.is_dressed_as(figure, costume_id)


## Beginnt das Spiel mit dieser Figur; liefert, ob es ging.
func start_game(player: Node2D) -> bool:
	if is_playing() or is_done or area == null or not is_instance_valid(player):
		return false
	_rival = player
	_teasing = false
	count = 0
	_time_left = settings.time_limit
	_breath = settings.run_time
	_tired = false
	_safe = settings.head_start
	_decide = 0.0
	_shown_second = -1
	_set_reachable(false)
	_set_mode(Mode.HEAD_START)
	tag_started.emit(player)
	return true


func current_dialog() -> DialogData:
	if _next_dialog != null:
		return _next_dialog
	if is_done:
		return super()
	if _visitor == null or not may_play(_visitor):
		return tease_dialog if tease_dialog != null else super()
	return invite_dialog if invite_dialog != null else super()


func get_dialogs() -> Array[DialogData]:
	var result: Array[DialogData] = super()
	for source in [tease_dialog, invite_dialog, won_dialog, lost_dialog, exposed_dialog]:
		var talk := source as DialogData
		if talk != null and not result.has(talk):
			result.append(talk)
	return result


func has_news() -> bool:
	return not is_done and not is_playing()


func apply_saved_state(data: Dictionary) -> void:
	super(data)
	_dress()


func _on_interacted(actor: Node) -> void:
	if is_playing():
		return
	_visitor = actor as Node2D
	super(actor)


func _on_dialog_started(player_id: int, source_id: int) -> void:
	super(player_id, source_id)
	if source_id == get_instance_id():
		_action = &""
		_patience = 0.0
		_set_mode(Mode.TALK)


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
	_visitor = null
	_dress()
	_set_mode(Mode.PLAY)
	_pause = settings.play_pause
	if completed and _action == START_ACTION and may_play(partner):
		start_game(partner)
	elif not is_done and area != null and is_instance_valid(partner) and not may_play(partner):
		_teasing = true
		_goal = _escape_point(partner.global_position, TEASE_WAY)


# --- Für sich spielen -------------------------------------------------------------------

func _play(delta: float) -> void:
	if _teasing:
		_set_reachable(false)
		_teasing = not _go(_goal, settings.run_speed, delta)
		return
	if _nearest_player(settings.notice_distance) != null:
		_set_mode(Mode.WATCH)
		return
	if _pause > 0.0:
		_pause -= delta
		_set_reachable(true)
		return
	if area == null:
		return
	_set_reachable(false)
	if _go(_goal, settings.play_speed, delta):
		_goal = _reachable(area.random_point())
		_pause = settings.play_pause * randf_range(0.2, 1.0)


func _watch() -> void:
	_set_reachable(true)
	var figure := _nearest_player(settings.notice_distance * 1.4)
	if figure == null:
		_set_mode(Mode.PLAY)
		return
	_look(figure.global_position - global_position)


func _nearest_player(distance: float) -> Node2D:
	var best: Node2D = null
	for node in get_tree().get_nodes_in_group("players"):
		var figure := node as Node2D
		if figure == null or Perception.is_out_of_sight(figure) or figure.get("is_dead") == true:
			continue
		var gap := figure.global_position.distance_to(global_position)
		if gap <= distance:
			best = figure
			distance = gap
	return best


# --- Das Spiel --------------------------------------------------------------------------

func _run(delta: float) -> void:
	if not is_instance_valid(_rival) or _rival.get("is_dead") == true:
		_finish(false, null)
		return
	if not may_play(_rival):
		_finish(false, exposed_dialog)
		return
	_time_left -= delta
	_safe = maxf(_safe - delta, 0.0)
	if mode == Mode.HEAD_START and _safe <= 0.0:
		_set_mode(Mode.RUN)
	_show_time()
	if _time_left <= 0.0:
		_finish(false, lost_dialog)
		return
	if _safe <= 0.0 and _rival.global_position.distance_to(global_position) <= settings.catch_distance:
		_get_tagged()
		return
	if _safe <= 0.0:
		_catch_breath(delta)
	_decide -= delta
	if _decide <= 0.0 or global_position.distance_to(_goal) <= ARRIVE_DISTANCE:
		_decide = settings.decide_time
		_goal = _escape_point(_rival.global_position)
	_go(_goal, _speed(), delta)


# Erst saust es davon, dann rennt es, außer Puste schleppt es sich weiter.
func _speed() -> float:
	if _safe > 0.0:
		return settings.burst_speed
	return settings.tired_speed if _tired else settings.run_speed


func _get_tagged() -> void:
	count += 1
	_shown_second = -1
	_show_time()
	tagged.emit(count)
	if count >= settings.catches:
		_finish(true, won_dialog)
		return
	_safe = settings.safe_time
	_breath = settings.run_time
	_tired = false
	_decide = 0.0


# Rennt, bis die Puste weg ist, dann kurz langsam, dann wieder schnell.
func _catch_breath(delta: float) -> void:
	_breath -= delta
	if _breath > 0.0:
		return
	_tired = not _tired
	_breath = settings.tired_time if _tired else settings.run_time
	if _tired:
		got_tired.emit()


# Das Ziel mit dem meisten Platz zur Figur - ohne an ihr vorbei zu müssen.
func _escape_point(danger: Vector2, min_way := ViewSettings.TILE_SIZE) -> Vector2:
	var here := global_position
	var away := (here - danger).normalized()
	var best := here
	var best_score := -INF
	for _index in CHOICES:
		var point := _reachable(area.random_point())
		var way := point - here
		if way.length() < min_way:
			continue
		var score := point.distance_to(danger) - way.length() * 0.2
		score += way.normalized().dot(away) * 40.0
		# Führt der Weg dicht an der Figur vorbei?
		var gap := Geometry2D.get_closest_point_to_segment(danger, here + way.normalized() * 8.0, point).distance_to(danger)
		score -= maxf(DETOUR - gap, 0.0) * 5.0
		if score > best_score:
			best = point
			best_score = score
	return best


func _finish(won: bool, talk: DialogData) -> void:
	_clear_display()
	_tired = false
	var player := _rival
	_rival = null
	_set_reachable(true)
	_set_mode(Mode.PLAY)
	_pause = settings.play_pause
	tag_finished.emit(won)
	if talk == null or not is_instance_valid(player):
		return
	# Es dreht sich um und spricht; das Fenster öffnet sich von selbst.
	_look(player.global_position - global_position)
	_next_dialog = talk
	_patience = TALK_PATIENCE
	_set_mode(Mode.TALK)
	super._on_interacted(player)


# Ist das Dialogfenster gerade belegt, versucht es das nicht ewig.
func _wait_for_talk(delta: float) -> void:
	if is_talking() or _patience <= 0.0:
		return
	_patience -= delta
	if _patience <= 0.0:
		_set_mode(Mode.PLAY)


func _show_time() -> void:
	var second := ceili(_time_left * 4.0)
	if second == _shown_second:
		return
	_shown_second = second
	EventBus.challenge_changed.emit(int(_rival.get("player_id")), game_title, count, settings.catches, maxf(_time_left, 0.0))


func _clear_display() -> void:
	if is_instance_valid(_rival):
		EventBus.challenge_changed.emit(int(_rival.get("player_id")), game_title, 0, 0, 0.0)


# Wer woandershin versetzt wird, etwa durch eine Tür, spielt nicht mehr mit.
func _on_player_teleported(player_id: int, _point: Vector2) -> void:
	if is_playing() and is_instance_valid(_rival) and _rival.get("player_id") == player_id:
		_finish(false, null)


# --- Hilfen -----------------------------------------------------------------------------

func _go(goal: Vector2, speed: float, delta: float) -> bool:
	var here := global_position
	if here.distance_to(goal) <= ARRIVE_DISTANCE:
		return true
	var next := _navigator.next_point(goal) if _navigator != null else goal
	if _navigator != null and _navigator.has_area() and _navigator.is_navigation_finished():
		return true
	_look(next - here)
	global_position = here.move_toward(next, speed * delta)
	return false


func _reachable(point: Vector2) -> Vector2:
	return _navigator.closest_point(point) if _navigator != null else point


func _look(direction: Vector2) -> void:
	if direction.length() > 0.5:
		facing = direction.normalized()


# Ansprechen kann man es nur, wenn es steht.
func _set_reachable(reachable: bool) -> void:
	if _interactable != null and not is_talking():
		_interactable.enabled = reachable


func _dress() -> void:
	if is_done and done_skin != null and _view != null and _view.skin != done_skin:
		_view.set_skin(done_skin)


func _set_mode(new_mode: Mode) -> void:
	if mode == new_mode:
		return
	mode = new_mode
	_refresh_bubble()
	EventBus.debug_value_changed.emit(String(name), MODE_NAMES[mode])
