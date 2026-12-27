class_name Gatekeeper
extends Npc
## Gatekeeper - ein Wächter, der nur durchlässt, wer passt (L3c): die Wache am Thronsaal.
##
## Er erbt alles vom Npc und wählt sein Gespräch danach, wer ihn anspricht:
##   weder Kleider noch Gegenstand   dialog          - so geht es nicht
##   Gegenstand, falsch angezogen    costume_dialog  - nur Diener dürfen hinein
##   richtig angezogen, ohne ihn     item_dialog     - und wo ist das Essen?
##   beides                          pass_dialog     - danach geht das Tor auf
##   das Tor ist schon offen         open_dialog
## costume_id ist die Kennung der Verkleidung (CostumeData), item der Gegenstand, den man
## dabeihaben muss; er behält ihn nicht. Leer heißt: egal. Fehlt ein Gespräch, sagt er dialog.
## Das Tor ist eine Tür (Door) auf dem Kanal channel; er meldet ihn als an, und es bleibt
## offen - auch nach dem Laden, das merkt sich sein Kind "Persistent".
## Wen er durchlässt, entscheidet nur er - auch später im Mehrspieler.
##
## Abschalten: Knoten löschen - das Tor bleibt zu.

## Er hat das Tor geöffnet; visitor ist die Figur, die er durchlässt.
signal opened(visitor: Node2D)

## Kanal des Tors.
@export var channel: StringName = &""
## So muss man verkleidet sein, etwa "servant". Leer: egal.
@export var costume_id: StringName = &""
## Das muss man dabeihaben. Leer: nichts.
@export var item: ItemData

@export_group("Gespräche")
## Richtig angezogen und alles dabei: Er lässt einen durch.
@export var pass_dialog: DialogData
## Alles dabei, aber falsch angezogen.
@export var costume_dialog: DialogData
## Richtig angezogen, aber mit leeren Händen.
@export var item_dialog: DialogData
## Das Tor ist schon offen.
@export var open_dialog: DialogData

## Ist das Tor offen?
var is_open := false

var _visitor: Node2D
var _lets_pass := false


func _ready() -> void:
	super()
	talk_finished.connect(_on_talk_over)


## Das Gespräch, das er mit dieser Figur führen würde, oder null.
func current_dialog() -> DialogData:
	var chosen: DialogData = null
	if is_open:
		chosen = open_dialog
	elif is_instance_valid(_visitor):
		var is_dressed := costume_id == &"" or Disguise.is_dressed_as(_visitor, costume_id)
		var has_item := _carries_item(_visitor)
		if is_dressed and has_item:
			chosen = pass_dialog
		elif has_item:
			chosen = costume_dialog
		elif is_dressed:
			chosen = item_dialog
	return chosen if chosen != null else super()


## Alle Gespräche, die er führen kann - für den Spielstand.
func get_dialogs() -> Array[DialogData]:
	var result: Array[DialogData] = super()
	for source in [pass_dialog, costume_dialog, item_dialog, open_dialog]:
		var talk := source as DialogData
		if talk != null and not result.has(talk):
			result.append(talk)
	return result


## Darf diese Figur hinein?
func may_pass(visitor: Node2D) -> bool:
	if is_open:
		return true
	return (costume_id == &"" or Disguise.is_dressed_as(visitor, costume_id)) and _carries_item(visitor)


## Öffnet das Tor - für immer.
func open(visitor: Node2D = null) -> void:
	if is_open:
		return
	is_open = true
	is_done = true
	_refresh_bubble()
	_announce()
	opened.emit(visitor)
	progress_changed.emit()


## Zustand für den Spielstand: wie jeder NPC, dazu das offene Tor.
func get_saved_state() -> Dictionary:
	var state := super()
	if is_open:
		state["open"] = true
	return state


## Stellt den Zustand aus dem Spielstand her.
func apply_saved_state(data: Dictionary) -> void:
	super(data)
	is_open = data.get("open") == true
	if is_open:
		# Erst wenn das Tor bereit ist und zuhört.
		_announce.call_deferred()


func _on_interacted(actor: Node) -> void:
	_visitor = actor as Node2D
	_lets_pass = _visitor != null and not is_open and may_pass(_visitor)
	super(actor)


func _on_talk_over(completed: bool) -> void:
	var visitor := _visitor
	_visitor = null
	if completed and _lets_pass:
		open(visitor)
	_lets_pass = false


func _carries_item(visitor: Node2D) -> bool:
	if item == null:
		return true
	var inventory := visitor.get_node_or_null("Inventory") as Inventory
	return inventory != null and inventory.count(item) > 0


func _announce() -> void:
	if channel != &"":
		EventBus.switch_changed.emit(channel, get_instance_id(), true)
