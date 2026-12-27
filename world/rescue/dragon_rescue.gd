class_name DragonRescue
extends Node2D
## DragonRescue - die Rettung der Drachenmutter in der Schatzkammer (L3c), von Anfang bis Ende.
##
## Steht im Raum neben der angeketteten Mutter (dragon). Kommt eine Spielfigur ins Feld
## "Approach", geht die Tür zu, und es beginnt:
##   Die Mutter bittet um Hilfe (plead_dialog).
##   Der Babydrache fliegt herein und findet seine Mama (reunion_dialog).
##   Der Hauptmann stürmt herein (captain_dialog) und wird zum Gegner (captain_scene,
##   bestellt über EventBus.enemy_requested).
##   Gekämpft wird, bis alle Kettenpfeiler (posts) zerbrochen sind: mit dem Schwert oder
##   schneller, indem man den Hauptmann dagegen stürmen lässt. Ist er schon besiegt, bleibt
##   Zeit genug für das Schwert - es gibt keine Sackgasse.
##   Dann ist sie frei und brüllt, der Hauptmann flieht (leave_event), und sie dankt
##   (thanks_dialog). Danach meldet er done_event an die Missionen.
## Von da an fliegt sie einen auf Wunsch zu destination: E an ihr, ride_dialog mit einer
## Zeile, deren Aktion fly_home heisst. Geht man zu Fuss, ist sie schon vorausgeflogen.
## Wer im Kampf stirbt, versucht es noch einmal: Zerbrochene Pfeiler bleiben zerbrochen, und
## statt der ganzen Vorgeschichte sagt die Mutter nur again_dialog.
## Mutter, Babydrache (Kind Kid) und Hauptmann (Kind CaptainPuppet) sind bis zum Kampf
## Statisten. Ihre Plätze sind Marker2D unter "Spots":
##   Door         in der Tür            KidSeat  neben der Mutter
##   CaptainStop  hier hält der Hauptmann an
##   LookMother   hierhin blickt die Kamera, wenn die Mutter spricht
##   LookDoor     und hierhin, wenn der Hauptmann kommt
## Was geschieht, entscheidet nur er - auch später im Mehrspieler.
## Werte: data/world/dragon_rescue.tres.
##
## Abschalten: Knoten löschen - die Mutter bleibt angekettet, und das Level hat kein Ende.

## Der nächste Teil beginnt.
signal step_changed(step: Step)
## Getroffen, gerettet oder davongeflogen - das merkt sich Persistent.
signal state_changed

enum Step { WAITING, PLEADING, KID_COMING, REUNION, CAPTAIN_COMING, CAPTAIN_TALK, FIGHT, BREAKING, ROARING, THANKS, DONE, FLYING, GONE }

## Anzeigenamen, in der Reihenfolge von Step.
const STEP_NAMES: Array[String] = ["wartet", "bittet um Hilfe", "der Kleine kommt", "Mama!", "der Hauptmann kommt", "der Hauptmann droht", "Kampf", "die Ketten springen", "sie brüllt", "sie dankt", "gerettet", "hebt ab", "ist im Dorf"]
## Die Aktion der Gesprächszeile, mit der sie losfliegt.
const FLY_ACTION := &"fly_home"
## Wohin die Kamera in diesen Teilen blickt: ein Platz unter "Spots". In allen übrigen folgt
## sie der Figur.
const LOOKS := {
	Step.PLEADING: "LookMother", Step.KID_COMING: "LookMother", Step.REUNION: "LookMother",
	Step.CAPTAIN_COMING: "LookDoor", Step.CAPTAIN_TALK: "LookDoor",
	Step.BREAKING: "LookMother", Step.ROARING: "LookMother", Step.THANKS: "LookMother",
	Step.FLYING: "LookMother",
}

## Werte-Datei.
@export var settings: RescueSettings
## Die angekettete Mutter.
@export var dragon: MotherDragon
## Die Pfeiler, an denen sie hängt (Destructible).
@export var posts: Array[Node2D] = []
## Dorthin fliegt sie einen danach.
@export var destination: Node2D

@export_group("Gespräche")
@export var plead_dialog: DialogData
@export var reunion_dialog: DialogData
@export var captain_dialog: DialogData
## Beim nächsten Versuch, statt der drei davor.
@export var again_dialog: DialogData
@export var thanks_dialog: DialogData
@export var ride_dialog: DialogData

@export_group("Kampf")
## Der Gegner, der aus dem Hauptmann wird.
@export var captain_scene: PackedScene
## Bei diesem Ereignis gibt er auf und flieht.
@export var leave_event: StringName = &"mother_dragon_free"
## Dieses Ereignis meldet er am Ende an die Missionen.
@export var done_event: StringName = &"dragon_freed"

var step := Step.WAITING
## Ist sie gerettet?
var is_done := false
## Ist sie schon davongeflogen?
var has_left := false
## Kennt sie die Figur schon - ist die Vorgeschichte erzählt?
var has_met := false

var _player: Node2D
var _wait := 0.0

@onready var _approach := get_node_or_null("Approach") as Area2D
@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _blocker := get_node_or_null("Blocker/CollisionShape2D") as CollisionShape2D
@onready var _kid := get_node_or_null("Kid") as Puppet
@onready var _captain := get_node_or_null("CaptainPuppet") as Puppet


func _ready() -> void:
	if settings == null:
		push_warning("DragonRescue: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = RescueSettings.new()
	for puppet: Puppet in [_kid, _captain]:
		if puppet != null:
			puppet.visible = false
	_block(false)
	_protect_posts(true)
	if _approach != null:
		_approach.body_entered.connect(_on_approached)
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)
		_interactable.enabled = false
	if _talk != null:
		_talk.talk_finished.connect(_on_talk_finished)
		_talk.action_chosen.connect(_on_action_chosen)
	_report.call_deferred()


func _physics_process(delta: float) -> void:
	_wait -= delta
	match step:
		Step.KID_COMING:
			if _kid == null or not _kid.is_walking():
				if _kid != null:
					_kid.look(Vector2.UP)
					_kid.hop_every = 0.9
				_begin(Step.REUNION)
				_say(reunion_dialog)
		Step.CAPTAIN_COMING:
			if _captain == null or not _captain.is_walking():
				_turn(_captain, _player)
				if has_met:
					_fight()
				else:
					has_met = true
					state_changed.emit()
					_begin(Step.CAPTAIN_TALK)
					_say(captain_dialog)
		Step.FIGHT:
			if get_posts_left() == 0:
				_begin(Step.BREAKING, settings.break_pause)
		Step.BREAKING:
			if _wait <= 0.0:
				_free_dragon()
		Step.ROARING:
			if _wait <= 0.0:
				_begin(Step.THANKS)
				_say(thanks_dialog)
		Step.DONE:
			if not _is_anyone_near():
				_leave()
		Step.FLYING:
			if _wait <= 0.0:
				_drop_off()


## So viele Pfeiler halten noch.
func get_posts_left() -> int:
	var left := 0
	for post in posts:
		# Einer ohne Leben könnte nie zerbrechen - er zählt nicht.
		if is_instance_valid(post) and post.get("is_on") != true and post.has_node("Health"):
			left += 1
	return left


## Zustand für den Spielstand: getroffen, gerettet, davongeflogen.
func get_saved_state() -> Dictionary:
	if not has_met and not is_done:
		return {}
	return {"met": has_met, "done": is_done, "left": has_left}


## Stellt den Zustand aus dem Spielstand her.
func apply_saved_state(data: Dictionary) -> void:
	has_met = data.get("met") == true
	if data.get("done") != true:
		if has_met:
			_place(_kid, "KidSeat")
		return
	is_done = true
	if dragon != null:
		dragon.set_free(true)
	if data.get("left") == true:
		_leave()
		return
	_place(_kid, "KidSeat")
	if _kid != null:
		_kid.hop_every = 1.6
	_begin(Step.DONE)


# --- Gespräche und Auftritte -----------------------------------------------------------------------
func _on_approached(body: Node2D) -> void:
	if step != Step.WAITING or not body.is_in_group(&"players") or body.get("is_dead") == true:
		return
	_player = body
	_block(true)
	if has_met:
		_begin(Step.REUNION)
		_say(again_dialog)
		return
	_begin(Step.PLEADING)
	_say(plead_dialog)


# Ein Gespräch ist zu Ende, oder es gab keins: weiter mit dem nächsten Teil.
func _on_talk_finished(_player_id: int, _completed: bool) -> void:
	match step:
		Step.PLEADING:
			_place(_kid, "Door")
			_walk(_kid, "KidSeat", settings.kid_speed)
			_begin(Step.KID_COMING)
		Step.REUNION:
			if get_posts_left() == 0:
				# Schon beim letzten Versuch alles zerbrochen: Der Hauptmann kommt zu spät.
				_begin(Step.BREAKING, settings.break_pause)
				return
			_place(_captain, "Door")
			_walk(_captain, "CaptainStop", settings.captain_speed)
			_begin(Step.CAPTAIN_COMING)
		Step.CAPTAIN_TALK:
			_fight()
		Step.THANKS:
			_finish()


func _on_interacted(actor: Node) -> void:
	if step != Step.DONE or not actor is Node2D:
		return
	_player = actor as Node2D
	if _talk != null and ride_dialog != null:
		_talk.talk(actor, ride_dialog)


func _on_action_chosen(action: StringName, _player_id: int) -> void:
	if action != FLY_ACTION or step != Step.DONE:
		return
	_begin(Step.FLYING, settings.flight_time)
	if dragon != null:
		dragon.take_off(settings.flight_time + 0.6)


# --- Kampf und Befreiung ------------------------------------------------------------------------------
func _fight() -> void:
	_protect_posts(false)
	_begin(Step.FIGHT)
	if _captain == null:
		return
	_captain.visible = false
	if captain_scene == null or EventBus.enemy_requested.get_connections().is_empty():
		push_warning("DragonRescue: Es kommt kein Gegner - der Kampf fällt aus, die Pfeiler bleiben.")
		return
	var setup := {"exit": _spot("Door"), "leave_event": leave_event}
	if is_instance_valid(_player):
		setup["player_id"] = int(_player.get("player_id"))
	EventBus.enemy_requested.emit(captain_scene, _captain.global_position, setup)


# Vor dem Kampf nehmen die Pfeiler keinen Schaden - sonst wäre sie frei, bevor sie gefragt hat.
func _protect_posts(is_safe: bool) -> void:
	for post in posts:
		var health := post.get_node_or_null("Health") as Health if is_instance_valid(post) else null
		if health != null:
			health.damage_factor = 0.0 if is_safe else 1.0


func _free_dragon() -> void:
	if dragon != null:
		dragon.set_free()
		dragon.roar(settings.roar_time)
	if leave_event != &"":
		EventBus.mission_event.emit(leave_event, 1)
	_begin(Step.ROARING, settings.roar_time + settings.calm_time)


func _finish() -> void:
	is_done = true
	if _kid != null:
		_kid.hop_every = 1.6
	_begin(Step.DONE)
	if done_event != &"":
		EventBus.mission_event.emit(done_event, 1)
	state_changed.emit()


# --- Heimflug --------------------------------------------------------------------------------------------
func _drop_off() -> void:
	_begin(Step.DONE)
	if destination == null or not is_instance_valid(_player) or EventBus.teleport_requested.get_connections().is_empty():
		push_warning("DragonRescue: kein Ziel für den Heimflug gesetzt - sie landet wieder.")
		if dragon != null:
			dragon.land()
		return
	# Erst wenn das Bild dunkel ist, ist sie weg; das prüft der Zustand DONE über den Abstand.
	if _interactable != null:
		_interactable.enabled = false
	EventBus.teleport_requested.emit(int(_player.get("player_id")), destination.global_position)


# Mutter und Kind sind im Dorf; hier ist niemand mehr.
func _leave() -> void:
	var is_new := not has_left
	has_left = true
	for node: Node2D in [dragon, _kid]:
		if node != null:
			node.visible = false
			node.process_mode = Node.PROCESS_MODE_DISABLED
	if dragon != null:
		dragon.set_deferred("collision_layer", 0)
	_begin(Step.GONE)
	if is_new:
		state_changed.emit()


func _is_anyone_near() -> bool:
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and global_position.distance_to(player.global_position) < settings.leave_distance:
			return true
	return false


# --- Hilfen ------------------------------------------------------------------------------------------------
func _begin(new_step: Step, wait := 0.0) -> void:
	step = new_step
	_wait = wait
	if _interactable != null:
		_interactable.enabled = step == Step.DONE
	if step == Step.DONE or step == Step.GONE:
		_block(false)
	_guide_camera()
	step_changed.emit(step)
	_report()


# Führt das Gespräch mit der Figur; ohne geht es gleich weiter.
func _say(dialog: DialogData) -> void:
	if _talk != null and dialog != null and is_instance_valid(_player):
		_talk.talk(_player, dialog)
		if _talk.is_talking():
			return
	_on_talk_finished(0, true)


# Die Kamera der Figur zeigt, worum es gerade geht.
func _guide_camera() -> void:
	if not is_instance_valid(_player):
		return
	var look: String = LOOKS.get(step, "")
	var has_look := not look.is_empty() and has_node("Spots/" + look)
	EventBus.camera_focus_changed.emit(int(_player.get("player_id")), _spot(look) if has_look else Vector2.ZERO, has_look)


func _spot(spot_name: String) -> Vector2:
	var marker := get_node_or_null("Spots/" + spot_name) as Node2D
	if marker == null:
		push_warning("DragonRescue: Der Platz Spots/%s fehlt." % spot_name)
		return global_position
	return marker.global_position


func _place(puppet: Puppet, spot_name: String) -> void:
	if puppet != null:
		puppet.global_position = _spot(spot_name)
		puppet.visible = true


func _walk(puppet: Puppet, spot_name: String, speed: float) -> void:
	if puppet != null:
		puppet.walk_to(_spot(spot_name), speed)


func _turn(puppet: Puppet, toward: Node2D) -> void:
	if puppet != null and is_instance_valid(toward):
		puppet.look(toward.global_position - puppet.global_position)


func _block(blocked: bool) -> void:
	if _blocker != null:
		_blocker.set_deferred("disabled", not blocked)


func _report() -> void:
	EventBus.debug_value_changed.emit(String(name), STEP_NAMES[step])
