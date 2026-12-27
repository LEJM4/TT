class_name King
extends StaticBody2D
## King - der dicke König auf seinem Thron (L3c): Er will essen, schläft ein, und neben ihm
## liegt der Schlüssel zur Schatzkammer.
##
## Der Ablauf:
##   hungrig      E am Tisch: Nur wer als Diener verkleidet ist (costume_id) und dish dabeihat,
##                darf servieren. Er nimmt das Gericht (Signal served) und isst.
##   satt         Er schläft ein. Sein Kind "Napper" spielt Ochs am Berg: Ab und zu regt er
##                sich und öffnet kurz die Augen. Wer sich dann im Gebiet watch_area bewegt oder
##                keine Dienerkleider trägt, wird ertappt - sein Kind "Catcher" setzt ihn bei
##                release_spot ab. Es gibt keinen Schaden und beliebig viele Versuche.
##   Schlüssel    E am Schlüssel neben dem Thron (Kind Key): Die Figur bekommt key_item
##                (Signal key_taken). Danach schläft er tief, und nichts weckt ihn mehr.
## Beides merkt sich der Spielstand (Kind Persistent). Was geschieht, entscheidet nur er -
## auch später im Mehrspieler.
## Benutzung: king.tscn in den Thronsaal ziehen, watch_area (ein Territory) und release_spot
## (ein Marker2D) wählen. Ort: Mitte der Tafel, unten.
## Werte: data/npcs/king.tres, sein Schlaf in data/npcs/king_nap.tres.
##
## Abschalten: Knoten löschen - der Thron ist leer, und den Schlüssel gibt es nicht.

## Er hat das Gericht bekommen; actor ist, wer es gebracht hat.
signal served(actor: Node2D)
## Jemand hat den Schlüssel genommen.
signal key_taken(actor: Node2D)
## Etwas, das sich der Spielstand merkt, hat sich geändert.
signal progress_changed

enum Phase { HUNGRY, EATING, NAPPING, DEEP }

## Bilder im Blatt, je Zustand.
const HUNGRY_FRAMES: Array[int] = [0, 1]
const EAT_FRAMES: Array[int] = [2, 3]
const SLEEP_FRAMES: Array[int] = [4, 5]
const STIR_FRAME := 6
const AWAKE_FRAME := 7
## Weiter weg spricht er niemanden mehr an, in Pixeln.
const TALK_DISTANCE := 260.0

## Werte-Datei.
@export var settings: KingSettings
## Das Gericht, auf das er wartet.
@export var dish: ItemData
## Nur wer so verkleidet ist, darf an seinen Tisch.
@export var costume_id: StringName = &"servant"
## Das liegt neben dem Thron.
@export var key_item: ItemData
## Hier merkt er im Halbschlaf, wer sich bewegt.
@export var watch_area: Territory
## Dorthin bringt man, wen er ertappt.
@export var release_spot: Node2D

@export_group("Gespräche")
## Ein Fremder steht vor ihm.
@export var stranger_dialog: DialogData
## Ein Diener, aber ohne Essen.
@export var hungry_dialog: DialogData
## Ein Diener mit dem Gericht.
@export var serve_dialog: DialogData
## Er ist satt und schläft gleich ein.
@export var full_dialog: DialogData
## E am Tisch, solange er schläft.
@export var asleep_dialog: DialogData

var phase := Phase.HUNGRY
## Ist der Schlüssel schon weg?
var is_key_taken := false

var _guest: Node2D
var _wait := 0.0
var _clock := 0.0
var _is_serving := false
var _is_full_talk := false

@onready var _view := get_node_or_null("View") as Sprite2D
@onready var _bowl := get_node_or_null("Bowl") as CanvasItem
@onready var _key := get_node_or_null("Key") as CanvasItem
@onready var _key_reach := get_node_or_null("KeyReach") as Interactable
@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _talk := get_node_or_null("TalkAction") as TalkAction
@onready var _napper := get_node_or_null("Napper") as Napper
@onready var _catcher := get_node_or_null("Catcher") as Catcher


func _ready() -> void:
	if settings == null:
		push_warning("King: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = KingSettings.new()
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)
	if _key_reach != null:
		_key_reach.interacted.connect(_on_key_reached)
	if _talk != null:
		_talk.talk_finished.connect(_on_talk_finished)
	if _napper != null:
		_napper.costume_id = costume_id
		_napper.area = watch_area
		_napper.spotted.connect(_on_spotted)
	if _catcher != null:
		_catcher.release_spot = release_spot
		_catcher.released.connect(func(_victim: Node2D) -> void: _doze_off())
	_show()


func _process(delta: float) -> void:
	_clock += delta
	if phase == Phase.EATING and _wait > 0.0:
		_wait -= delta
		if _wait <= 0.0:
			_finish_meal()
	if _view != null:
		_view.frame = _frame()


## Zustand für den Spielstand: bedient, Schlüssel weg.
func get_saved_state() -> Dictionary:
	if phase == Phase.HUNGRY:
		return {}
	return {"served": true, "key": is_key_taken}


## Stellt den Zustand aus dem Spielstand her. Wer mitten im Essen gespeichert hat, findet
## ihn schlafend vor.
func apply_saved_state(data: Dictionary) -> void:
	if data.get("served") != true:
		return
	is_key_taken = data.get("key") == true
	phase = Phase.DEEP if is_key_taken else Phase.NAPPING
	_doze_off()
	_show()


## Schläft er gerade so tief, dass ihn nichts weckt?
func is_deep_asleep() -> bool:
	return phase == Phase.DEEP


# --- Essen ---------------------------------------------------------------------------------------
func _on_interacted(actor: Node) -> void:
	if not actor is Node2D or phase == Phase.EATING or _guest != null:
		return
	_guest = actor as Node2D
	_is_serving = false
	if phase != Phase.HUNGRY:
		_say(asleep_dialog)
	elif costume_id != &"" and not Disguise.is_dressed_as(actor, costume_id):
		_say(stranger_dialog)
	elif not _has_dish(actor):
		_say(hungry_dialog)
	else:
		_is_serving = true
		_say(serve_dialog)


func _on_talk_finished(_player_id: int, _completed: bool) -> void:
	var guest := _guest
	_guest = null
	if _is_full_talk:
		_is_full_talk = false
		phase = Phase.DEEP if is_key_taken else Phase.NAPPING
		_doze_off()
		_show()
	elif _is_serving:
		_is_serving = false
		_take_dish(guest)


# Nimmt der Figur das Gericht ab - die eine Stelle, an der das geschieht.
func _take_dish(guest: Node2D) -> void:
	if phase != Phase.HUNGRY or not is_instance_valid(guest):
		return
	var inventory := guest.get_node_or_null("Inventory") as Inventory
	if dish != null and (inventory == null or not inventory.remove(dish, 1)):
		return
	phase = Phase.EATING
	_wait = maxf(settings.eat_time, 0.01)
	_show()
	# Ab hier gilt er als bedient, auch wenn jetzt gespeichert wird.
	served.emit(guest)
	progress_changed.emit()


func _finish_meal() -> void:
	_is_full_talk = true
	_guest = _nearest_player()
	_say(full_dialog)


# --- Schlafen und Schlüssel ------------------------------------------------------------------------
func _doze_off() -> void:
	if _napper == null:
		return
	if phase == Phase.DEEP:
		_napper.stop(true)
	elif phase == Phase.NAPPING:
		_napper.start()


func _on_spotted(player: Node2D) -> void:
	# Packt ihn niemand - etwa mitten in einem Gespräch -, schläft er einfach weiter.
	if _catcher == null or not _catcher.catch(player):
		_doze_off()


func _on_key_reached(actor: Node) -> void:
	if phase != Phase.NAPPING or is_key_taken or not actor is Node2D:
		return
	if _napper != null and _napper.is_awake():
		# Nach dem Schlüssel greifen heisst sich bewegen - und er schaut gerade.
		_napper.stop(false)
		_on_spotted(actor as Node2D)
		return
	is_key_taken = true
	phase = Phase.DEEP
	_doze_off()
	_show()
	if key_item != null:
		EventBus.loot_granted.emit(key_item, 1, (actor as Node2D).global_position, actor)
	key_taken.emit(actor as Node2D)
	progress_changed.emit()


# --- Hilfen und Bild ----------------------------------------------------------------------------------
# Führt das Gespräch; ohne geht es gleich weiter.
func _say(dialog: DialogData) -> void:
	if _talk != null and dialog != null and is_instance_valid(_guest):
		_talk.talk(_guest, dialog)
		if _talk.is_talking():
			return
	_on_talk_finished(0, true)


func _has_dish(actor: Node) -> bool:
	if dish == null:
		return true
	var inventory := actor.get_node_or_null("Inventory") as Inventory
	return inventory != null and inventory.count(dish) > 0


func _nearest_player() -> Node2D:
	var best: Node2D = null
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and (best == null or global_position.distance_squared_to(player.global_position) < global_position.distance_squared_to(best.global_position)):
			best = player
	if best != null and global_position.distance_to(best.global_position) > TALK_DISTANCE:
		return null
	return best


func _show() -> void:
	if _bowl != null:
		_bowl.visible = phase == Phase.EATING
	if _key != null:
		_key.visible = not is_key_taken
	if _key_reach != null:
		_key_reach.enabled = phase == Phase.NAPPING and not is_key_taken
	if _interactable != null:
		_interactable.enabled = phase != Phase.EATING


func _frame() -> int:
	match phase:
		Phase.HUNGRY:
			return _cycle(HUNGRY_FRAMES, settings.hungry_rate)
		Phase.EATING:
			return _cycle(EAT_FRAMES, settings.eat_rate)
	if _napper != null and phase == Phase.NAPPING:
		if _napper.mode == Napper.Mode.STIRRING:
			return STIR_FRAME
		if _napper.mode == Napper.Mode.AWAKE or _napper.mode == Napper.Mode.OFF:
			return AWAKE_FRAME
	return _cycle(SLEEP_FRAMES, settings.sleep_rate)


func _cycle(frames: Array[int], rate: float) -> int:
	return frames[int(_clock * rate) % frames.size()]
