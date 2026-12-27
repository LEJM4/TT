class_name CyclopsFight
extends Node2D
## CyclopsFight - der Kampf gegen den Zyklopen (L2c), von „Wer da?“ bis zur Freundschaft.
##
## Er führt Regie; kämpfen tut der Zyklop selbst (cyclops). Kommt eine Spielfigur ins Feld
## "Approach", spricht er sie an (greet_dialog), ein Felsbrocken versperrt den Rückweg (Kind
## "Blocker"), und es geht los:
##   Ist er genug gekitzelt, ist ihm schwindlig. E setzt ihm die Brille auf (glasses aus dem
##   Inventar), er staunt (fit_dialogs), schüttelt sie ab, und sie fliegt irgendwohin auf den Platz.
##   Man hebt sie auf, und die nächste Runde beginnt - er wirft schneller und stampft auf.
##   In der letzten Runde bleibt sie sitzen: Er sieht zum ersten Mal richtig (see_dialog), sieht die
##   Schiffe (ships_dialog) und entschuldigt sich (home_dialog). Dann meldet die Regie done_event
##   an die Missionen und macht den Weg frei.
## Danach ist er ein Freund: E an ihm, friend_dialog mit einer Zeile, deren Aktion throw_home heißt -
## und er wirft einen zu destination (Kind "ThrowRide").
## Wer im Kampf stirbt, versucht es noch einmal: Gewonnene Runden bleiben gewonnen, und statt der
## ganzen Begrüßung sagt er nur again_dialog.
## Im Kampf zeigt die Kamera den ganzen Platz und folgt der Figur nur ein Stück.
## Plätze sind Marker2D unter "Spots":
##   Center   Mitte des Platzes, dorthin blickt die Kamera im Kampf
##   LookSea  hierhin blickt sie, wenn er die Schiffe sieht
##   Cave     vor dem Kampf wartet er hier und kommt dann heraus; fehlt er, steht er an seinem Platz
##   LookCave hierhin blickt die Kamera bei der Begrüßung
## Wer gewinnt und wann es weitergeht, entscheidet nur dieser Knoten - auch später im Mehrspieler:
## Mitkämpfen können alle, die Brille setzt ihm auf, wer sie hat.
## Ort: der Platz des Zyklopen, zu dem die Figur im Gespräch blickt.
## Werte: data/world/cyclops_fight.tres.
##
## Abschalten: Knoten löschen - der Zyklop ruht, und das Level hat kein Ende.

## Der nächste Teil beginnt.
signal step_changed(step: Step)
## Getroffen, eine Runde weiter oder Freunde - das merkt sich Persistent.
signal state_changed
## Er hat die Brille auf und behält sie.
signal befriended

enum Step { WAITING, GREETING, COMING, FIGHT, FITTING, TALKING, SHAKING, SEEING, SHIPS, HOME, DONE, THROWING }

## Anzeigenamen, in der Reihenfolge von Step.
const STEP_NAMES: Array[String] = ["wartet", "wer da?", "kommt heraus", "Kampf", "durch das Glas", "staunt", "schüttelt sie ab", "sieht", "sieht Schiffe", "bittet um Verzeihung", "Freunde", "wirft"]
## Die Aktion der Gesprächszeile, mit der er einen in die Stadt wirft.
const THROW_ACTION := &"throw_home"
## So hoch über seinen Füßen blickt die Kamera, wenn er spricht, in Pixeln.
const LOOK_HEIGHT := 12.0

## Werte-Datei.
@export var settings: CyclopsFightSettings
## Der Zyklop.
@export var cyclops: Cyclops
## So heißt er in der Anzeige.
@export var boss_name := "Zyklop"
## Die Brille: der Gegenstand, den man ihm aufsetzt.
@export var glasses: ItemData
## Die Brille im Flug (Boulder).
@export var flying_glasses_scene: PackedScene
## Der Felsbrocken, der den Rückweg versperrt, im Flug (Boulder).
@export var blocking_boulder_scene: PackedScene
## Dorthin wirft er einen danach. Leer: Er wirft niemanden.
@export var destination: Node2D
## Dieses Ereignis meldet die Regie am Ende an die Missionen.
@export var done_event: StringName = &"cyclops_sees"

@export_group("Gespräche")
@export var greet_dialog: DialogData
## Beim nächsten Versuch, statt der Begrüßung.
@export var again_dialog: DialogData
## Was er sagt, wenn er sie auf- und gleich wieder absetzt, je Runde eins.
@export var fit_dialogs: Array[DialogData] = []
@export var see_dialog: DialogData
@export var ships_dialog: DialogData
@export var home_dialog: DialogData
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
var _has_thrown_off := false
var _watched: Array[int] = []

@onready var _approach := get_node_or_null("Approach") as Area2D
@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _blocker := get_node_or_null("Blocker/CollisionShape2D") as CollisionShape2D
@onready var _rock := get_node_or_null("Blocker/Rock") as CanvasItem
@onready var _ride := get_node_or_null("ThrowRide") as ThrowRide


func _ready() -> void:
	if settings == null:
		push_warning("CyclopsFight: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = CyclopsFightSettings.new()
	_block(false)
	if _rock != null:
		_rock.visible = false
	if cyclops == null:
		push_warning("CyclopsFight: kein Zyklop gewählt - hier geschieht nichts.")
		set_physics_process(false)
		return
	cyclops.round_changed.connect(_report_boss)
	cyclops.got_dizzy.connect(_on_got_dizzy)
	_wait_in_cave.call_deferred()
	var hand := _hand()
	if hand != null:
		hand.enabled = false
		hand.interacted.connect(_on_interacted)
	if _approach != null:
		_approach.body_entered.connect(_on_approached)
	if _talk != null:
		_talk.talk_finished.connect(_on_talk_finished)
		_talk.action_chosen.connect(_on_action_chosen)
	if _ride != null:
		_ride.launched.connect(func(_who: Node2D) -> void: _act(CyclopsView.Pose.THROW, CyclopsView.Face.GLASS_HAPPY))
		_ride.landed.connect(func(_who: Node2D) -> void: _begin(Step.DONE))
	_report.call_deferred()


func _physics_process(delta: float) -> void:
	_wait -= delta
	match step:
		Step.COMING:
			_come_out()
		Step.FIGHT:
			_watch_arena(delta)
		Step.FITTING:
			if _wait <= 0.0:
				_begin(Step.TALKING)
				_say(fit_dialogs[mini(round_index, fit_dialogs.size() - 1)] if not fit_dialogs.is_empty() else null)
		Step.SHAKING:
			if not _has_thrown_off and _wait <= settings.shake_time * 0.45:
				_throw_off()
			if _wait <= 0.0:
				_next_round()
		Step.SEEING:
			if _wait <= 0.0 and _wait + delta > 0.0:
				_say(see_dialog)
	_guide_camera()


## Läuft der Kampf gerade - von der Begrüßung bis zur Freundschaft?
func is_running() -> bool:
	return step != Step.WAITING and step != Step.DONE and step != Step.THROWING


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
	if data.get("done") != true:
		return
	is_done = true
	_befriend.call_deferred(true)


# --- Begrüßung -------------------------------------------------------------------------------------
func _on_approached(body: Node2D) -> void:
	if step != Step.WAITING or is_done or not body.is_in_group(&"players") or body.get("is_dead") == true:
		return
	_player = body
	_block(true)
	cyclops.face_point(body.global_position)
	cyclops.gaze = body.global_position
	_begin(Step.GREETING)
	_say(again_dialog if has_met and again_dialog != null else greet_dialog)


# Ein Gespräch ist zu Ende, oder es gab keins: weiter mit dem nächsten Teil.
func _on_talk_finished(_player_id: int, _completed: bool) -> void:
	match step:
		Step.GREETING:
			if not has_met:
				has_met = true
				state_changed.emit()
			_close_way()
			_begin(Step.COMING, settings.walk_out_time)
		Step.TALKING:
			_has_thrown_off = false
			var view := _view()
			if view != null:
				view.act()
				view.shake()
			_begin(Step.SHAKING, settings.shake_time)
		Step.SEEING:
			_begin(Step.SHIPS)
			_say(ships_dialog)
		Step.SHIPS:
			_begin(Step.HOME)
			_say(home_dialog)
		Step.HOME:
			_finish()


# Vor dem Kampf wartet er in seiner Höhle.
func _wait_in_cave() -> void:
	if not is_done and step == Step.WAITING and get_node_or_null("Spots/Cave") != null:
		cyclops.global_position = _spot("Cave")


# Er kommt heraus zu seinem Platz; derweil fliegt der Brocken, der den Rückweg versperrt.
func _come_out() -> void:
	var share := clampf(1.0 - _wait / maxf(settings.walk_out_time, 0.01), 0.0, 1.0)
	var start := _spot("Cave") if get_node_or_null("Spots/Cave") != null else cyclops.home
	cyclops.global_position = start.lerp(cyclops.home, share)
	cyclops.gaze = _player.global_position if is_instance_valid(_player) else cyclops.home
	if share < 1.0:
		_act(CyclopsView.Pose.WALK, CyclopsView.Face.SQUINT)
		return
	var view := _view()
	if view != null:
		view.act()
	_fight()


# --- Kampf -------------------------------------------------------------------------------------------
func _fight() -> void:
	_empty = 0.0
	_begin(Step.FIGHT)
	cyclops.begin_round(round_index)


# Ist niemand mehr auf dem Platz, hört er auf - etwa nach einem Freiflug mit Einfg.
func _watch_arena(delta: float) -> void:
	_empty = 0.0 if not _players().is_empty() else _empty + delta
	if _empty < settings.empty_time:
		return
	_open_way()
	cyclops.rest()
	_begin(Step.WAITING)
	cyclops.global_position = cyclops.home
	_wait_in_cave()


func _on_got_dizzy() -> void:
	if step != Step.FIGHT:
		return
	for player in _players():
		EventBus.contest_called.emit(int(player.get("player_id")), "Jetzt die Brille! (E)" if _has_glasses(player) else "Schnell, die Brille holen!")


func _on_interacted(actor: Node) -> void:
	var player := actor as Node2D
	if player == null:
		return
	if step == Step.DONE:
		_player = player
		if _talk != null and friend_dialog != null:
			_talk.talk(player, friend_dialog)
		return
	if step != Step.FIGHT:
		return
	var inventory := player.get_node_or_null("Inventory") as Inventory
	if glasses != null and (inventory == null or not inventory.remove(glasses, 1)):
		EventBus.contest_called.emit(int(player.get("player_id")), "Wo ist die Brille?")
		return
	_player = player
	_put_on()


# Er hat sie auf. In der letzten Runde bleibt sie sitzen.
func _put_on() -> void:
	# Was eben noch gerufen wurde, soll die Brille nicht verdecken.
	for player in _players():
		EventBus.contest_called.emit(int(player.get("player_id")), "")
	cyclops.rest()
	cyclops.gaze = _player.global_position
	var view := _view()
	if view != null:
		view.wear_glass = true
		view.act(CyclopsView.Pose.SIT, CyclopsView.Face.GLASS)
	if round_index + 1 >= settings.rounds:
		_begin(Step.SEEING, settings.see_pause)
	else:
		_begin(Step.FITTING, settings.fit_pause)


# Die Brille fliegt in hohem Bogen auf den Platz und liegt dort, bis sie jemand aufhebt.
func _throw_off() -> void:
	_has_thrown_off = true
	var view := _view()
	if view != null:
		view.wear_glass = false
	if glasses == null:
		return
	var goal := _free_spot()
	var flight := flying_glasses_scene.instantiate() as Boulder if flying_glasses_scene != null else null
	if flight == null:
		EventBus.loot_requested.emit(glasses, 1, goal)
		return
	cyclops.get_parent().add_child(flight)
	flight.landed.connect(func(at: Vector2) -> void: EventBus.loot_requested.emit(glasses, 1, at))
	flight.launch(cyclops.global_position, goal)


func _next_round() -> void:
	round_index = mini(round_index + 1, settings.rounds - 1)
	state_changed.emit()
	var view := _view()
	if view != null:
		view.act()
	_fight()


func _free_spot() -> Vector2:
	var area := cyclops.territory
	if not is_instance_valid(area):
		return cyclops.global_position + Vector2(0.0, settings.glasses_distance.x)
	var best := area.center()
	for _try in 30:
		var point := area.random_point(cyclops.global_position, settings.glasses_distance.y)
		var gap := point.distance_to(cyclops.global_position)
		if gap < settings.glasses_distance.x or point.y < cyclops.global_position.y - 10.0:
			continue
		# Am liebsten nicht gleich neben der Figur: Ein paar Schritte sollen es sein.
		if not is_instance_valid(_player) or point.distance_to(_player.global_position) > 30.0:
			return point
		best = point
	return best


# --- Das Ende ------------------------------------------------------------------------------------------
func _finish() -> void:
	is_done = true
	_open_way()
	_befriend(false)
	if done_event != &"":
		EventBus.mission_event.emit(done_event, 1)
	state_changed.emit()
	befriended.emit()


func _befriend(at_home: bool) -> void:
	cyclops.rest()
	if at_home:
		cyclops.global_position = cyclops.home
	cyclops.facing = Vector2.DOWN
	cyclops.gaze = cyclops.global_position + Vector2(0.0, 60.0)
	_begin(Step.DONE)


func _on_action_chosen(action: StringName, _player_id: int) -> void:
	if action != THROW_ACTION or step != Step.DONE or destination == null or not is_instance_valid(_player):
		return
	if _ride != null:
		_ride.global_position = cyclops.global_position
	if _ride == null or not _ride.start(_player, destination.global_position):
		EventBus.teleport_requested.emit(int(_player.get("player_id")), destination.global_position)
		return
	_begin(Step.THROWING)
	_act(CyclopsView.Pose.LIFT, CyclopsView.Face.GLASS_HAPPY)


# --- Der Weg zurück ---------------------------------------------------------------------------------------
# Sein erster Brocken gilt dem Rückweg: Er fliegt über die Figur hinweg und bleibt liegen.
func _close_way() -> void:
	_block(true)
	if _rock == null or _rock.visible:
		return
	var place := (_rock as Node2D).global_position
	var boulder := blocking_boulder_scene.instantiate() as Boulder if blocking_boulder_scene != null else null
	if boulder == null:
		_rock.visible = true
		return
	cyclops.get_parent().add_child(boulder)
	boulder.landed.connect(func(_at: Vector2) -> void: _rock.visible = not is_done and is_running())
	boulder.launch(cyclops.global_position, place)


func _open_way() -> void:
	_block(false)
	if _rock != null:
		_rock.visible = false


func _block(blocked: bool) -> void:
	if _blocker != null:
		_blocker.set_deferred("disabled", not blocked)


# --- Hilfen --------------------------------------------------------------------------------------------------
func _begin(new_step: Step, wait := 0.0) -> void:
	step = new_step
	_wait = wait
	var hand := _hand()
	if step == Step.DONE:
		var view := _view()
		if view != null:
			view.wear_glass = true
			view.act()
	if hand != null and step != Step.FIGHT:
		# Im Kampf entscheidet der Zyklop: Nur wenn ihm schwindlig ist, lässt er jemanden heran.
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


func _hand() -> Interactable:
	return cyclops.get_node_or_null("Interactable") as Interactable if cyclops != null else null


func _view() -> CyclopsView:
	return cyclops.get_node_or_null("View") as CyclopsView if cyclops != null else null


func _act(pose: CyclopsView.Pose, face: CyclopsView.Face) -> void:
	var view := _view()
	if view != null:
		view.act(pose, face)


func _has_glasses(player: Node) -> bool:
	var inventory := player.get_node_or_null("Inventory") as Inventory
	return glasses == null or (inventory != null and inventory.has(glasses))


# Alle lebenden Spielfiguren auf dem Platz.
func _players() -> Array[Node2D]:
	var list: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and player.get("is_dead") != true and (cyclops == null or cyclops.is_in_territory(player.global_position)):
			list.append(player)
	return list


# Die Kamera: im Kampf der ganze Platz, im Gespräch der Zyklop, einmal das Meer.
func _guide_camera() -> void:
	var now: Array[int] = []
	if is_running() or (step == Step.THROWING and _ride != null and _ride.phase <= ThrowRide.Phase.RISING):
		for player in _players():
			var id := int(player.get("player_id"))
			now.append(id)
			EventBus.camera_focus_changed.emit(id, _camera_point(player), true)
	for id in _watched:
		if not now.has(id):
			EventBus.camera_focus_changed.emit(id, Vector2.ZERO, false)
	_watched = now


func _camera_point(player: Node2D) -> Vector2:
	match step:
		Step.FIGHT, Step.SHAKING:
			var center := _spot("Center")
			return center + (player.global_position - center) * settings.camera_share
		Step.SHIPS:
			return _spot("LookSea")
		Step.THROWING:
			return cyclops.global_position - Vector2(0.0, 40.0)
		Step.GREETING:
			if get_node_or_null("Spots/LookCave") != null:
				return _spot("LookCave")
		Step.COMING:
			return _spot("Center")
	return cyclops.global_position.lerp(player.global_position, 0.35) - Vector2(0.0, LOOK_HEIGHT)


func _spot(spot_name: String) -> Vector2:
	var marker := get_node_or_null("Spots/" + spot_name) as Node2D
	return marker.global_position if marker != null else global_position


# Name, Balken und Runden für alle auf dem Platz.
func _report_boss() -> void:
	if cyclops == null or cyclops.health == null:
		return
	var is_on := step in [Step.FIGHT, Step.FITTING, Step.SHAKING]
	var health := cyclops.health
	for node in get_tree().get_nodes_in_group(&"players"):
		EventBus.boss_changed.emit(int(node.get("player_id")), boss_name, health.current / maxf(health.get_maximum(), 1.0), round_index, settings.rounds, is_on)


func _report() -> void:
	EventBus.debug_value_changed.emit(String(name), STEP_NAMES[step] + (" · Runde %d" % (round_index + 1) if is_running() else ""))
