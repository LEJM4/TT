class_name GuardAmbush
extends Node2D
## GuardAmbush - der Hinterhalt in der Wachstube (L3b): Plan, Schritte, Fass, Drache, Kampf.
##
## Steht in einem geschlossenen Raum, am Tisch mit dem Burgplan. E liest den Plan
## (plan_dialog); danach kommen Schritte näher, die Tür ist versperrt, und die Figur hat
## hide_time Sekunden, um in barrel zu schlüpfen, ein Fass mit einem Versteck (HideSpot).
##   Versteckt: Zwei Wachen kommen herein und schauen sich um (search_dialog). Sie sind
##   schon fast wieder draußen, da setzt sich der Babydrache auf das Fass und kichert
##   (dragon_dialog). Die Wachen laufen hin, das Fass zerbricht (found_dialog).
##   Nicht versteckt: Sie sehen die Figur sofort (caught_dialog).
## Dann wird gekämpft: Aus den Wachen werden zwei Gegner (guard_scene, bestellt über
## EventBus.enemy_requested). Sind beide besiegt - sie melden defeat_event -, geht die Tür
## auf, und die Figur bekommt plan_item. Das merkt sich der Spielstand; stirbt sie vorher,
## beginnt beim nächsten Mal alles von vorn.
## Die Wachen und der Drache sind bis zum Kampf Statisten (Puppet, Kinder GuardA, GuardB,
## Dragon). Ihre Plätze sind Marker2D unter "Spots":
##   Door  in der Tür           LookA, LookB  hier schauen sie sich um
##   DragonStart  Fenster       BesideA, BesideB  neben dem Fass
##   DragonSeat   auf dem Fass
## Die Tür ist eine gewöhnliche Tür (Door) auf dem Kanal door_channel; damit niemand
## hinausschlüpft, während die Wachen hereinkommen, versperrt sie zusätzlich "Blocker".
## Was geschieht, entscheidet nur er - auch später im Mehrspieler.
## Werte: data/world/guard_ambush.tres.
##
## Abschalten: Knoten löschen - der Raum ist dann einfach ein Raum, ohne Burgplan.

## Der nächste Teil beginnt.
signal step_changed(step: Step)
## Überstanden - das merkt sich Persistent.
signal state_changed

enum Step { CALM, READING, HIDING, COMING, SEARCHING, LEAVING, DRAGON, LAUGHING, RUSHING, SHAKING, FOUND, FIGHT, DONE }

## Anzeigenamen, in der Reihenfolge von Step.
const STEP_NAMES: Array[String] = ["ruhig", "Plan lesen", "verstecken!", "Wachen kommen", "Wachen suchen", "Wachen gehen", "Drache kommt", "Drache kichert", "Wachen am Fass", "Fass wackelt", "entdeckt", "Kampf", "überstanden"]

## Werte-Datei.
@export var settings: AmbushSettings
## Das Fass, in dem man sich verstecken kann: ein Ding mit einem Kind "HideSpot".
@export var barrel: Node2D
## Splitter, wenn es zerbricht.
@export var debris: DebrisData
## Zeichen über dem Drachen, wenn er kichert.
@export var giggle_effect: EffectData
## Zeichen über den Wachen, wenn sie ihn hören.
@export var wonder_effect: EffectData
## Kanal der Tür.
@export var door_channel: StringName = &""

@export_group("Gespräche")
@export var plan_dialog: DialogData
@export var search_dialog: DialogData
@export var dragon_dialog: DialogData
@export var found_dialog: DialogData
@export var caught_dialog: DialogData

@export_group("Kampf")
## Der Gegner, der aus jeder Wache wird.
@export var guard_scene: PackedScene
## Das Ereignis, das jeder von ihnen meldet, wenn er besiegt ist (MissionCue).
@export var defeat_event: StringName = &"castle_guard_defeated"
## Das bekommt die Figur danach.
@export var plan_item: ItemData
## Dieses Ereignis meldet er dann an die Missionen.
@export var done_event: StringName = &"castle_plan_taken"

var step := Step.CALM
## Ist er überstanden?
var is_done := false

var _player: Node2D
var _wait := 0.0
var _look := 0.0
var _second := 0.0
var _enemies_left := 0
var _shown := -1
var _barrel_rest := 0.0
var _is_broken := false

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _blocker := get_node_or_null("Blocker/CollisionShape2D") as CollisionShape2D
@onready var _plan := get_node_or_null("Plan") as CanvasItem
@onready var _guard_a := get_node_or_null("GuardA") as Puppet
@onready var _guard_b := get_node_or_null("GuardB") as Puppet
@onready var _dragon := get_node_or_null("Dragon") as Puppet


func _ready() -> void:
	if settings == null:
		push_warning("GuardAmbush %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = AmbushSettings.new()
	for puppet in _puppets():
		puppet.visible = false
	_block(false)
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)
	if _talk != null:
		_talk.talk_finished.connect(_on_talk_finished)
	EventBus.mission_event.connect(_on_mission_event)
	_set_door.call_deferred(true)
	_report.call_deferred()


func _physics_process(delta: float) -> void:
	_wait -= delta
	match step:
		Step.HIDING:
			_hiding()
		Step.COMING:
			_coming(delta)
		Step.SEARCHING:
			_look_around(delta)
		Step.LEAVING:
			if _wait <= 0.0:
				_send_dragon()
		Step.DRAGON:
			if _dragon == null or not _dragon.is_walking():
				_laugh()
		Step.LAUGHING:
			if _wait <= 0.0:
				_wait = INF
				_say(dragon_dialog)
		Step.RUSHING:
			if not _is_walking(_guard_a) and not _is_walking(_guard_b):
				_turn(_guard_a, barrel)
				_turn(_guard_b, barrel)
				_begin(Step.SHAKING, settings.shake_time)
		Step.SHAKING:
			_shake()


## Zustand für den Spielstand (M16).
func get_saved_state() -> Dictionary:
	return {"done": true, "broken": _is_broken} if is_done else {}


## Stellt den Zustand aus dem Spielstand her (M16).
func apply_saved_state(data: Dictionary) -> void:
	if data.get("done") != true:
		return
	is_done = true
	if data.get("broken") == true:
		_remove_barrel()
	_clear_away()
	_begin(Step.DONE)


func _on_interacted(actor: Node) -> void:
	if step != Step.CALM or not actor is Node2D:
		return
	_player = actor as Node2D
	_begin(Step.READING)
	_say(plan_dialog)


# Ein Gespräch ist zu Ende, oder es gab keins: weiter mit dem nächsten Teil.
func _on_talk_finished(_player_id: int, _completed: bool) -> void:
	match step:
		Step.READING:
			_block(true)
			_set_door(false)
			_shown = -1
			_begin(Step.HIDING, settings.hide_time)
		Step.SEARCHING:
			_walk(_guard_a, "Door", settings.walk_speed)
			_walk(_guard_b, "Door", settings.walk_speed)
			_begin(Step.LEAVING, settings.leave_time)
		Step.LAUGHING:
			_walk(_guard_a, "BesideA", settings.rush_speed)
			_walk(_guard_b, "BesideB", settings.rush_speed)
			_begin(Step.RUSHING)
		Step.FOUND:
			_fight()


# --- Verstecken ---------------------------------------------------------------------------

func _hiding() -> void:
	var spot := _hide_spot()
	if _is_hidden():
		if not spot.locked:
			spot.locked = true
			_show_time(0.0)
			_wait = settings.quiet_time
	else:
		_show_time(_wait)
	if _wait <= 0.0:
		_show_time(0.0)
		_come_in()


func _is_hidden() -> bool:
	var spot := _hide_spot()
	return spot != null and spot.is_occupied()


func _hide_spot() -> HideSpot:
	return barrel.get_node_or_null("HideSpot") as HideSpot if is_instance_valid(barrel) else null


func _show_time(left: float) -> void:
	var quarter := ceili(left * 4.0)
	if quarter == _shown or not is_instance_valid(_player):
		return
	_shown = quarter
	EventBus.challenge_changed.emit(int(_player.get("player_id")), "Versteck dich!", 0, 1 if left > 0.0 else 0, left)


# --- Die Wachen ------------------------------------------------------------------------------

func _come_in() -> void:
	var spot := _hide_spot()
	if spot != null and not _is_hidden():
		spot.open = false
	_set_door(true)
	_second = settings.second_guard_delay
	_place(_guard_a, "Door")
	_walk(_guard_a, "LookA", settings.walk_speed)
	_begin(Step.COMING)


func _coming(delta: float) -> void:
	if _second > 0.0:
		_second -= delta
		if _second > 0.0:
			return
		_place(_guard_b, "Door")
		_walk(_guard_b, "LookB", settings.walk_speed)
	if _is_walking(_guard_a) or _is_walking(_guard_b):
		return
	_set_door(false)
	if _is_hidden():
		_look = settings.look_time
		_begin(Step.SEARCHING)
		_say(search_dialog)
		return
	for guard in [_guard_a, _guard_b]:
		_turn(guard as Puppet, _player)
	_begin(Step.FOUND)
	_say(caught_dialog)


func _look_around(delta: float) -> void:
	_look -= delta
	if _look > 0.0:
		return
	_look = settings.look_time * randf_range(0.7, 1.3)
	for guard: Puppet in [_guard_a, _guard_b]:
		if guard != null:
			guard.look([Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN].pick_random())


# --- Der Drache --------------------------------------------------------------------------------

func _send_dragon() -> void:
	_place(_dragon, "DragonStart")
	_walk(_dragon, "DragonSeat", settings.dragon_speed)
	_begin(Step.DRAGON)


func _laugh() -> void:
	if _dragon != null:
		_dragon.look(Vector2.DOWN)
		_dragon.hop_every = 0.35
		_show_sign(giggle_effect, _dragon)
	for guard: Puppet in [_guard_a, _guard_b]:
		if guard != null:
			guard.stand()
			_turn(guard, barrel)
			_show_sign(wonder_effect, guard)
	_begin(Step.LAUGHING, settings.giggle_time)


# --- Das Fass --------------------------------------------------------------------------------------

func _shake() -> void:
	if is_instance_valid(barrel):
		var share := _wait / maxf(settings.shake_time, 0.01)
		barrel.rotation_degrees = _barrel_rest + sin(share * TAU * 4.0) * settings.shake_angle
	if _wait > 0.0:
		return
	if _dragon != null:
		_dragon.hop_every = 0.0
		_walk(_dragon, "DragonStart", settings.dragon_speed)
	_break_barrel()
	_begin(Step.FOUND)
	_say(found_dialog)


func _break_barrel() -> void:
	if not is_instance_valid(barrel):
		return
	barrel.rotation_degrees = _barrel_rest
	var spot := _hide_spot()
	if spot != null:
		spot.locked = false
		for player in spot.get_players():
			var hideable := player.get_node_or_null("Hideable") as Hideable
			if hideable != null:
				hideable.come_out(barrel.global_position)
	Debris.spawn(debris, barrel.global_position + Vector2(0.0, -8.0), barrel.get_parent())
	_remove_barrel()


func _remove_barrel() -> void:
	if not is_instance_valid(barrel):
		return
	_is_broken = true
	barrel.visible = false
	barrel.process_mode = Node.PROCESS_MODE_DISABLED
	var body := barrel as CollisionObject2D
	if body != null:
		body.set_deferred("collision_layer", 0)
	var spot := _hide_spot()
	if spot != null:
		spot.open = false


# --- Kampf und Ende ------------------------------------------------------------------------------------

func _fight() -> void:
	_enemies_left = 0
	_begin(Step.FIGHT)
	var may_spawn := guard_scene != null and not EventBus.enemy_requested.get_connections().is_empty()
	var setup := {"player_id": int(_player.get("player_id"))} if is_instance_valid(_player) else {}
	for guard: Puppet in [_guard_a, _guard_b]:
		if guard == null:
			continue
		guard.visible = false
		if may_spawn:
			_enemies_left += 1
			EventBus.enemy_requested.emit(guard_scene, guard.global_position, setup)
	if _enemies_left == 0:
		push_warning("GuardAmbush %s: Es kommen keine Gegner - der Kampf fällt aus." % name)
		_win()


func _on_mission_event(event: StringName, amount: int) -> void:
	if step != Step.FIGHT or event != defeat_event:
		return
	_enemies_left -= amount
	if _enemies_left <= 0:
		_win()


func _win() -> void:
	is_done = true
	_set_door(true)
	if plan_item != null and is_instance_valid(_player):
		EventBus.loot_granted.emit(plan_item, 1, _player.global_position, _player)
	if done_event != &"":
		EventBus.mission_event.emit(done_event, 1)
	_clear_away()
	_begin(Step.DONE)
	state_changed.emit()


func _clear_away() -> void:
	_block(false)
	for puppet in _puppets():
		puppet.visible = false
	if _plan != null:
		_plan.visible = false


# --- Hilfen ---------------------------------------------------------------------------------------------

func _begin(new_step: Step, wait := 0.0) -> void:
	step = new_step
	_wait = wait
	if _interactable != null:
		_interactable.enabled = step == Step.CALM
	step_changed.emit(step)
	_report()


# Führt das Gespräch mit der Figur; ohne geht es gleich weiter.
func _say(dialog: DialogData) -> void:
	if _talk != null and dialog != null and is_instance_valid(_player):
		_talk.talk(_player, dialog)
		if _talk.is_talking():
			return
	_on_talk_finished(0, true)


func _puppets() -> Array[Puppet]:
	var result: Array[Puppet] = []
	for puppet: Puppet in [_guard_a, _guard_b, _dragon]:
		if puppet != null:
			result.append(puppet)
	return result


func _spot(spot_name: String) -> Vector2:
	var marker := get_node_or_null("Spots/" + spot_name) as Node2D
	if marker == null:
		push_warning("GuardAmbush %s: Der Platz Spots/%s fehlt." % [name, spot_name])
		return global_position
	return marker.global_position


func _place(puppet: Puppet, spot_name: String) -> void:
	if puppet != null:
		puppet.global_position = _spot(spot_name)
		puppet.visible = true


func _walk(puppet: Puppet, spot_name: String, speed: float) -> void:
	if puppet != null:
		puppet.walk_to(_spot(spot_name), speed)


func _is_walking(puppet: Puppet) -> bool:
	return puppet != null and puppet.is_walking()


func _turn(puppet: Puppet, toward: Node2D) -> void:
	if puppet != null and is_instance_valid(toward):
		puppet.look(toward.global_position - puppet.global_position)


func _show_sign(effect: EffectData, puppet: Puppet) -> void:
	if effect != null:
		OneShotEffect.spawn(effect, puppet.global_position, puppet.get_parent())


func _block(blocked: bool) -> void:
	if _blocker != null:
		_blocker.set_deferred("disabled", not blocked)


func _set_door(open: bool) -> void:
	if door_channel != &"":
		EventBus.switch_changed.emit(door_channel, get_instance_id(), open)


func _report() -> void:
	EventBus.debug_value_changed.emit(String(name), STEP_NAMES[step])
