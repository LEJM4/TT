class_name TimekeeperFight
extends Node2D
## TimekeeperFight - der Kampf gegen den Taktgeber (L4c), von „TICK!“ bis zur Mäusefamilie.
##
## Er führt Regie; kämpfen tut der Taktgeber selbst (timekeeper). Betritt eine Spielfigur das
## Zifferblatt (dial), schließt sich das Gitter hinter ihr (gate_channel), er schimpft (greet_dialog),
## zieht sich auf, und es geht los:
##   Ist er abgelaufen, rückt die Uhr vor (times). Dabei piepst es im größten Zahnrad (gear): Eine
##   Maus schaut heraus, und er erschrickt. Dann zieht er sich wieder auf - er schlägt schneller.
##   Nach der letzten Runde ist es sechs. Erst dann darf der Kuckuck aus seinem Dach, und der kann
##   endlich erklären, was der Taktgeber mit Tick und Tack niemandem sagen konnte
##   (cuckoo_dialog). Die Mäuse kommen heraus (family), bedanken sich (thanks_dialog), und die Regie
##   meldet done_event an die Missionen.
## Danach ist er ein Freund: E an ihm, friend_dialog.
## Wer im Kampf stirbt, versucht es noch einmal: Gewonnene Runden bleiben gewonnen, und statt der
## Begrüßung kommt nur again_dialog.
## Im Kampf zeigt die Kamera das Zifferblatt und folgt der Figur nur ein Stück.
## Plätze sind Marker2D unter "Spots": LookGear - hierhin blickt sie, wenn es piepst; LookFamily -
## hierhin, wenn die Mäuse kommen; GearDoor - ihre Haustür; Line1, Line2 und so weiter - dort
## stellen sie sich auf.
## Wer gewinnt und wann es weitergeht, entscheidet nur dieser Knoten - auch später im Mehrspieler:
## Mitkämpfen können alle.
## Werte: data/world/timekeeper_fight.tres.
##
## Abschalten: Knoten löschen - der Taktgeber ruht, und das Level hat kein Ende.

## Der nächste Teil beginnt.
signal step_changed(step: Step)
## Getroffen, eine Runde weiter oder Freunde - das merkt sich Persistent.
signal state_changed
## Er hat verstanden, dass ihm niemand etwas will.
signal befriended

enum Step { WAITING, GREETING, WINDING, FIGHT, SLOWING, LISTENING, STRIKING, HATCHING, CUCKOO, FAMILY, THANKS, DONE }

## Anzeigenamen, in der Reihenfolge von Step.
const STEP_NAMES: Array[String] = ["wartet", "schimpft", "zieht sich auf", "Kampf", "läuft ab", "es piepst", "schlägt sechs", "der Kuckuck kommt", "der Kuckuck erklärt", "die Mäuse kommen", "die Mäuse danken", "Freunde"]
## Bilder des größten Zahnrads: Alles wie immer, eine Maus schaut heraus, die Tür ist offen, leer.
const GEAR_QUIET := 0
const GEAR_PEEK := 1
const GEAR_OPEN := 2
const GEAR_EMPTY := 3

## Werte-Datei.
@export var settings: TimekeeperFightSettings
## Der Taktgeber.
@export var timekeeper: Timekeeper
## So heißt er in der Anzeige.
@export var boss_name := "Taktgeber"
## Das größte Zahnrad mit der Wohnung der Mäuse, vier Bilder.
@export var gear: Sprite2D
## Die Mäusefamilie.
@export var family: MouseFamily
## Das Gitter am Rand des Zifferblatts hört auf diesen Kanal: an heißt offen.
@export var gate_channel: StringName = &"timekeeper_gate"
## Dieses Ereignis meldet die Regie am Ende an die Missionen.
@export var done_event: StringName = &"timekeeper_done"
## Klang im Bild, wenn es schlägt: der Ring und das Wort daneben.
@export var gong: EffectData
@export var gong_word: EffectData
## Ausruf über dem größten Zahnrad, wenn es piepst.
@export var squeak: EffectData

@export_group("Gespräche")
@export var greet_dialog: DialogData
## Beim nächsten Versuch, statt der Begrüßung.
@export var again_dialog: DialogData
@export var cuckoo_dialog: DialogData
@export var thanks_dialog: DialogData
@export var friend_dialog: DialogData

var step := Step.WAITING
## Die Runde, ab 0 gezählt.
var round_index := 0
## Kennt er die Figur schon?
var has_met := false
## Sind sie Freunde?
var is_done := false

var _player: Node2D
var _wait := 0.0
var _empty := 0.0
var _gongs_left := 0
var _watched: Array[int] = []

@onready var _talk := get_node_or_null("TalkAction") as TalkAction


func _ready() -> void:
	if settings == null:
		push_warning("TimekeeperFight: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = TimekeeperFightSettings.new()
	if timekeeper == null or timekeeper.dial == null:
		push_warning("TimekeeperFight: kein Taktgeber oder kein Zifferblatt gewählt - hier geschieht nichts.")
		set_physics_process(false)
		return
	timekeeper.round_changed.connect(_report_boss)
	timekeeper.ran_down.connect(_on_ran_down)
	var hand := _hand()
	if hand != null:
		hand.enabled = false
		hand.interacted.connect(_on_interacted)
	if _talk != null:
		_talk.talk_finished.connect(_on_talk_finished)
	if family != null:
		family.lined_up.connect(_on_lined_up)
	_set_gear(GEAR_QUIET)
	_open_gate.call_deferred(true)
	_set_clock.call_deferred(settings.start_time)
	_report.call_deferred()


func _physics_process(delta: float) -> void:
	if timekeeper == null or timekeeper.dial == null:
		# Mitten im Kampf verloren gegangen: Niemand soll eingesperrt bleiben.
		_let_go()
		set_physics_process(false)
		return
	_wait -= delta
	match step:
		Step.WAITING:
			_look_for_visitor()
		Step.WINDING:
			if _wait <= 0.0:
				_fight()
		Step.FIGHT:
			_watch_arena(delta)
		Step.SLOWING:
			if _wait <= 0.0:
				_listen()
		Step.LISTENING:
			if _wait <= 0.0:
				_wind_up()
		Step.STRIKING:
			if _wait <= 0.0:
				_strike()
		Step.HATCHING:
			if _wait <= 0.0:
				_begin(Step.CUCKOO)
				_say(cuckoo_dialog)
	_guide_camera()


func _exit_tree() -> void:
	if is_running():
		_let_go()


## Läuft der Kampf gerade - von der Begrüßung bis zur Freundschaft?
func is_running() -> bool:
	return step != Step.WAITING and step != Step.DONE


## Zeigt ein Tipp noch hierher?
func is_hint_target() -> bool:
	return not is_done


## Zustand für den Spielstand: getroffen, Runde, Freunde.
func get_saved_state() -> Dictionary:
	if not has_met and not is_done:
		return {}
	return {"met": has_met, "round": round_index, "done": is_done}


## Stellt den Zustand aus dem Spielstand her.
func apply_saved_state(data: Dictionary) -> void:
	has_met = data.get("met") == true
	var saved: Variant = data.get("round")
	round_index = clampi(int(saved), 0, settings.rounds - 1) if saved is int or saved is float else 0
	is_done = data.get("done") == true
	_settle.call_deferred()


# Nach dem Laden: die Uhr auf die Zeit, die schon erreicht ist.
func _settle() -> void:
	if timekeeper == null:
		return
	if is_done:
		_befriend()
	_set_clock(_time_after(settings.rounds - 1) if is_done else _time_after(round_index - 1))


# --- Begrüßung -------------------------------------------------------------------------------------

func _look_for_visitor() -> void:
	if is_done:
		return
	for player in _players(settings.enter_share):
		_player = player
		_open_gate(false)
		timekeeper.face_point(player.global_position)
		_begin(Step.GREETING)
		_say(again_dialog if has_met and again_dialog != null else greet_dialog)
		return


# Ein Gespräch ist zu Ende, oder es gab keins: weiter mit dem nächsten Teil.
func _on_talk_finished(_player_id: int, _completed: bool) -> void:
	match step:
		Step.GREETING:
			if not has_met:
				has_met = true
				state_changed.emit()
			_wind_up()
		Step.CUCKOO:
			_call_family()
		Step.THANKS:
			_finish()


# --- Kampf -------------------------------------------------------------------------------------------

func _wind_up() -> void:
	_set_gear(GEAR_QUIET)
	_act(TimekeeperView.Pose.WIND)
	_begin(Step.WINDING, settings.wind_time)


func _fight() -> void:
	_empty = 0.0
	_act(TimekeeperView.Pose.AUTO)
	_begin(Step.FIGHT)
	timekeeper.begin_round(round_index)


# Ist niemand mehr auf dem Zifferblatt, hört er auf.
func _watch_arena(delta: float) -> void:
	_empty = 0.0 if not _players(1.15).is_empty() else _empty + delta
	if _empty < settings.empty_time:
		return
	timekeeper.rest()
	_set_clock(_time_after(round_index - 1))
	_open_gate(true)
	_begin(Step.WAITING)


# Er ist abgelaufen: Die Uhr rückt vor.
func _on_ran_down() -> void:
	if step != Step.FIGHT:
		return
	var time := _time_after(round_index)
	_act(TimekeeperView.Pose.STAGGER)
	_turn_clock(time, settings.slow_time * 0.85)
	_call("%d:%02d" % [time.x, time.y])
	if round_index + 1 >= settings.rounds:
		_gongs_left = settings.gongs
		_begin(Step.STRIKING, settings.slow_time)
		return
	round_index += 1
	state_changed.emit()
	_begin(Step.SLOWING, settings.slow_time)


# Im größten Zahnrad piepst es.
func _listen() -> void:
	_set_gear(GEAR_PEEK)
	_act(TimekeeperView.Pose.WORRY)
	if gear != null and squeak != null:
		OneShotEffect.spawn(squeak, _spot("GearDoor") + Vector2(-14.0, -46.0), get_tree().current_scene)
	_begin(Step.LISTENING, settings.listen_time)


# --- Das Ende ------------------------------------------------------------------------------------------

# Es schlägt; danach schlüpft der Kuckuck heraus.
func _strike() -> void:
	if _gongs_left > 0:
		_gongs_left -= 1
		_call("")
		_act(TimekeeperView.Pose.WORRY)
		if gong != null:
			OneShotEffect.spawn(gong, timekeeper.global_position, get_tree().current_scene)
		if gong_word != null:
			OneShotEffect.spawn(gong_word, timekeeper.global_position + Vector2(-48.0 if _gongs_left % 2 == 0 else 48.0, -34.0), get_tree().current_scene)
		_begin(Step.STRIKING, settings.gong_time)
		return
	_call("")
	_act(TimekeeperView.Pose.SAD)
	var view := _view()
	if view != null:
		view.call_cuckoo(true)
	_begin(Step.HATCHING, settings.cuckoo_time)


func _call_family() -> void:
	_set_gear(GEAR_OPEN)
	_begin(Step.FAMILY)
	var places: Array[Vector2] = []
	for index in range(1, 20):
		var marker := get_node_or_null("Spots/Line%d" % index) as Node2D
		if marker == null:
			break
		places.append(marker.global_position)
	if family == null or places.is_empty():
		_on_lined_up()
		return
	family.line_up(_spot("GearDoor"), places)


func _on_lined_up() -> void:
	if step != Step.FAMILY:
		return
	_act(TimekeeperView.Pose.HAPPY)
	_begin(Step.THANKS)
	_say(thanks_dialog)


func _finish() -> void:
	is_done = true
	_befriend()
	if family != null and is_instance_valid(_player):
		family.follow(_player)
	if done_event != &"":
		EventBus.mission_event.emit(done_event, 1)
	state_changed.emit()
	befriended.emit()


func _befriend() -> void:
	timekeeper.rest()
	_set_gear(GEAR_EMPTY)
	_act(TimekeeperView.Pose.HAPPY)
	var view := _view()
	if view != null:
		view.call_cuckoo(true)
	_open_gate(true)
	_begin(Step.DONE)


func _on_interacted(actor: Node) -> void:
	var player := actor as Node2D
	if player == null or step != Step.DONE or _talk == null or friend_dialog == null:
		return
	_player = player
	_talk.talk(player, friend_dialog)


# Bricht ab: Gitter auf, Kamera und Anzeige frei.
func _let_go() -> void:
	_open_gate(true)
	step = Step.WAITING
	for id in _watched:
		EventBus.camera_focus_changed.emit(id, Vector2.ZERO, false)
	_watched.clear()
	for node in get_tree().get_nodes_in_group(&"players"):
		EventBus.boss_changed.emit(int(node.get("player_id")), boss_name, 0.0, round_index, settings.rounds, false)


# --- Uhr und Gitter ---------------------------------------------------------------------------------------

# Die Zeit, wenn so viele Runden geschafft sind, ab 0 gezählt; -1: die Zeit am Anfang.
func _time_after(index: int) -> Vector2i:
	if index < 0 or settings.times.is_empty():
		return settings.start_time
	return settings.times[mini(index, settings.times.size() - 1)]


func _turn_clock(time: Vector2i, seconds: float) -> void:
	timekeeper.stop_hands()
	if timekeeper.minute_hand != null:
		timekeeper.minute_hand.turn_to(time.y / 60.0 * 12.0, seconds, 1)
	if timekeeper.hour_hand != null:
		timekeeper.hour_hand.turn_to(fposmod(time.x + time.y / 60.0, 12.0), seconds)


func _set_clock(time: Vector2i) -> void:
	_turn_clock(time, 0.02)


func _open_gate(is_open: bool) -> void:
	if gate_channel != &"":
		EventBus.switch_changed.emit(gate_channel, get_instance_id(), is_open)


# --- Hilfen --------------------------------------------------------------------------------------------------

func _begin(new_step: Step, wait := 0.0) -> void:
	step = new_step
	_wait = wait
	var hand := _hand()
	if hand != null:
		hand.enabled = step == Step.DONE
	_report_boss()
	step_changed.emit(step)
	_report()


# Führt das Gespräch mit der Figur; ohne geht es gleich weiter.
func _say(dialog: DialogData) -> void:
	if _talk != null and dialog != null and is_instance_valid(_player):
		_talk.talk(_player, dialog)
		if _talk.is_talking():
			return
	_on_talk_finished(0, true)


# Große Schrift in der Mitte für alle, die mitkämpfen.
func _call(text: String) -> void:
	for player in _players(1.3):
		EventBus.contest_called.emit(int(player.get("player_id")), text)


func _hand() -> Interactable:
	return timekeeper.get_node_or_null("Interactable") as Interactable if timekeeper != null else null


func _view() -> TimekeeperView:
	return timekeeper.get_node_or_null("View") as TimekeeperView if timekeeper != null else null


func _act(pose: TimekeeperView.Pose) -> void:
	var view := _view()
	if view != null:
		view.act(pose)


func _set_gear(frame: int) -> void:
	if gear != null and is_instance_valid(gear) and frame < gear.hframes * gear.vframes:
		gear.frame = frame


# Alle lebenden Spielfiguren auf dem Zifferblatt, bis zu diesem Teil des Radius.
func _players(share: float) -> Array[Node2D]:
	var list: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and player.get("is_dead") != true and timekeeper.dial.to_plane(player.global_position + Pit.FEET).length() <= share:
			list.append(player)
	return list


# Die Kamera: im Kampf das Zifferblatt, sonst, wo gerade etwas geschieht.
func _guide_camera() -> void:
	var now: Array[int] = []
	if is_running():
		for player in _players(1.3):
			var id := int(player.get("player_id"))
			now.append(id)
			EventBus.camera_focus_changed.emit(id, _camera_point(player), true)
	for id in _watched:
		if not now.has(id):
			EventBus.camera_focus_changed.emit(id, Vector2.ZERO, false)
	_watched = now


func _camera_point(player: Node2D) -> Vector2:
	match step:
		Step.LISTENING:
			return _spot("LookGear")
		Step.FAMILY, Step.THANKS:
			return _spot("LookFamily")
		Step.HATCHING, Step.CUCKOO:
			return timekeeper.global_position - Vector2(0.0, 26.0)
		Step.GREETING:
			return timekeeper.global_position.lerp(player.global_position, 0.3) - Vector2(0.0, 12.0)
	var center := timekeeper.dial.global_position
	if step == Step.SLOWING or step == Step.STRIKING:
		# Oben im Bild steht die Uhrzeit; er rückt darunter.
		center.y -= settings.call_shift
	return center + (player.global_position - timekeeper.dial.global_position) * settings.camera_share


func _spot(spot_name: String) -> Vector2:
	var marker := get_node_or_null("Spots/" + spot_name) as Node2D
	return marker.global_position if marker != null else timekeeper.global_position


# Name, Balken und Runden für alle.
func _report_boss() -> void:
	if timekeeper == null or timekeeper.health == null:
		return
	var is_on := step in [Step.WINDING, Step.FIGHT, Step.SLOWING, Step.LISTENING, Step.STRIKING]
	var health := timekeeper.health
	var share := health.current / maxf(health.get_maximum(), 1.0) if step == Step.FIGHT else 0.0 if step in [Step.SLOWING, Step.STRIKING] else 1.0
	for node in get_tree().get_nodes_in_group(&"players"):
		EventBus.boss_changed.emit(int(node.get("player_id")), boss_name, share, round_index, settings.rounds, is_on)


func _report() -> void:
	EventBus.debug_value_changed.emit(String(name), STEP_NAMES[step] + (" · Runde %d" % (round_index + 1) if is_running() else ""))
