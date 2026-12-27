class_name Disguise
extends Node
## Disguise - lässt seine Figur sich verkleiden (L3b).
##
## Hängt als Kind "Disguise" an der Spielfigur. Hat sie Verkleidungen im Inventar
## (CostumeData), zieht die Taste V die nächste an und nach der letzten wieder die
## eigenen Kleider. Verkleidet trägt die Figur den Skin der Verkleidung und steht in der
## Gruppe "costume_<Kennung>", etwa "costume_child". Wer darauf hereinfällt, fragt
## Disguise.is_dressed_as(figur, "child") - die Wachen der Burg über Perception.fooled_by,
## das Kind mit der Mütze, die Gespräche der Leute.
## Wer zuschlägt, wirft, eine Fähigkeit einsetzt oder getroffen wird, fliegt auf: Die
## Verkleidung ist sofort weg. Im Versteck zieht sich niemand um. Der Spielstand merkt
## sich nur die Kleider im Inventar, nicht, ob sie angezogen sind.
## Bekommt die Figur eine Verkleidung, sagt ein Hinweis oben im Bild, mit welcher Taste es geht.
## Die Wünsche liest er aus der Absichten-Quelle der Figur (IntentSource) - so geht es auch
## für einen Mitspieler. Werte: data/player/disguise.tres.
##
## Abschalten: Knoten löschen - V bewirkt nichts.

## Die Figur hat sich umgezogen; null: Sie trägt wieder ihre eigenen Kleider.
signal changed(costume: CostumeData)

## Anfang der Gruppen, in denen Verkleidete stehen.
const GROUP_PREFIX := "costume_"
## Die Aktion, deren Taste der Hinweis nennt.
const ACTION := "disguise"

## Werte-Datei.
@export var settings: DisguiseSettings
## Name der Absichten-Quelle an der Figur.
@export var intent_name := "PlayerInput"

## Was sie gerade trägt; null: ihre eigenen Kleider.
var costume: CostumeData

var _own_skin: CharacterSkin
var _pause := 0.0
var _body: Node2D

@onready var _view := get_parent().get_node_or_null("CharacterView") as CharacterView
@onready var _inventory := get_parent().get_node_or_null("Inventory") as Inventory


func _ready() -> void:
	if settings == null:
		push_warning("Disguise: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = DisguiseSettings.new()
	_body = get_parent() as Node2D
	if _inventory != null:
		_inventory.item_added.connect(_on_item_added)
		_inventory.item_removed.connect(_on_item_removed)
	_listen("MeleeAttack", "attack_started")
	_listen("RangedAttack", "shot_fired")
	_listen("Health", "damaged")
	# Auch eine Fähigkeit verrät sie, aber erst, wenn sie wirklich wirkt.
	var abilities := get_parent().get_node_or_null("Abilities")
	for ability in abilities.get_children() if abilities != null else []:
		if ability.has_signal("activated"):
			ability.connect("activated", _on_exposed)


func _physics_process(delta: float) -> void:
	_pause = maxf(_pause - delta, 0.0)
	var intent := get_parent().get_node_or_null(intent_name) as IntentSource
	if intent == null:
		return
	if intent.wants_disguise:
		next()


## Alle Verkleidungen, die die Figur dabeihat.
func get_costumes() -> Array[CostumeData]:
	var result: Array[CostumeData] = []
	if _inventory == null:
		return result
	for item in _inventory.get_items():
		if item is CostumeData:
			result.append(item as CostumeData)
	return result


## Zieht die nächste Verkleidung an - nach der letzten wieder die eigenen Kleider.
## Liefert, ob sich etwas geändert hat.
func next() -> bool:
	if not _can_change():
		return false
	var costumes := get_costumes()
	var index := costumes.find(costume) + 1
	if index >= costumes.size():
		return take_off()
	return put_on(costumes[index])


## Zieht diese Verkleidung an; liefert, ob es ging.
func put_on(new_costume: CostumeData) -> bool:
	if new_costume == null or new_costume == costume or not _can_change():
		return false
	if new_costume.skin == null or _view == null:
		push_warning("Disguise: %s hat keinen Skin, oder der Figur fehlt CharacterView." % new_costume.display_name)
		return false
	if costume == null:
		_own_skin = _view.skin
	_leave_group()
	costume = new_costume
	_body.add_to_group(group_of(costume.costume_id))
	_change_to(costume.skin)
	return true


## Zieht die Verkleidung aus; liefert, ob sie eine trug.
func take_off() -> bool:
	if costume == null:
		return false
	_leave_group()
	costume = null
	_change_to(_own_skin)
	return true


## Name der Gruppe für diese Verkleidung.
static func group_of(costume_id: StringName) -> StringName:
	return StringName(GROUP_PREFIX + String(costume_id))


## Ist diese Figur gerade so verkleidet?
static func is_dressed_as(figure: Node, costume_id: StringName) -> bool:
	return figure != null and figure.is_in_group(group_of(costume_id))


## Trägt diese Figur gerade irgendeine Verkleidung?
static func is_disguised(figure: Node) -> bool:
	var disguise := figure.get_node_or_null("Disguise") as Disguise if figure != null else null
	return disguise != null and disguise.costume != null


func _can_change() -> bool:
	return _pause <= 0.0 and _body.get("is_dead") != true and not _body.is_in_group(Hideable.GROUP)


func _change_to(skin: CharacterSkin) -> void:
	_pause = settings.pause
	if _view != null:
		_view.set_skin(skin)
	if settings.effect != null:
		OneShotEffect.spawn(settings.effect, _body.global_position + settings.effect_offset, _body.get_parent())
	changed.emit(costume)


func _leave_group() -> void:
	if costume != null:
		_body.remove_from_group(group_of(costume.costume_id))


# Hört auf ein Signal eines Geschwisters, das die Verkleidung auffliegen lässt.
func _listen(sibling: String, signal_name: String) -> void:
	var node := get_parent().get_node_or_null(sibling)
	if node == null or not node.has_signal(signal_name):
		return
	node.connect(signal_name, _on_exposed.unbind(1))


func _on_exposed() -> void:
	take_off()


func _on_item_added(item: ItemData, _amount: int) -> void:
	if not item is CostumeData or settings.notice_kind.is_empty():
		return
	var key := "V"
	for event in InputMap.action_get_events(ACTION) if InputMap.has_action(ACTION) else []:
		if event is InputEventKey:
			var pressed := event as InputEventKey
			key = OS.get_keycode_string(pressed.physical_keycode if pressed.physical_keycode != 0 else pressed.keycode)
			break
	EventBus.notice_requested.emit(settings.notice_kind, settings.notice_text % [item.display_name, key])


func _on_item_removed(item: ItemData, _amount: int) -> void:
	if item == costume and costume != null and _inventory.count(costume) == 0:
		take_off()
