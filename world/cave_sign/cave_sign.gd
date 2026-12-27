class_name CaveSign
extends SignPost
## CaveSign - ein Zeichen an der Höhlenwand: E zeigt, was es darstellt (L1a).
##
## Ein Schild (SignPost), das an die Wand gemalt ist: E (Kind Interactable)
## beginnt das Gespräch dialog über das Kind TalkAction - eine Zeile, die das
## Zeichen beschreibt, etwa "Pilze unter einer mächtigen Eiche.", mit dem Sprecher
## "Höhlenwand". Seit A4c zeigt es dazu eine Malerei (painting) auf einer Felsplatte;
## ohne Bild bleibt es ein farbiger Fleck, und nur der Text beschreibt es.
## Ist das Gespräch vorbei, gilt das Zeichen als gedeutet: Beim ersten Mal meldet
## es read_event (EventBus.mission_event), etwa "cave_sign_read" - die Mission
## "Löse das Rätsel an der Höhlenwand" zählt drei davon. Jedes Zeichen zählt nur
## einmal, auch wenn man es noch einmal liest.
## Ob es gedeutet ist, merkt sich sein Kind "Persistent" im Spielstand.
## Es liegt auf keiner Kollisions-Ebene - die Wand dahinter hält die Figuren.
##
## Abschalten: Knoten löschen - das Zeichen ist nicht da und zählt nicht.

## Es wurde zum ersten Mal gedeutet - das merkt sich Persistent.
signal read_changed

## Ereignis für Missionen beim ersten Deuten. Leer: Es zählt für keine Mission.
@export var read_event: StringName = &"cave_sign_read"
## Bild der Malerei (A4c), etwa assets/test_art/cave/cave_sign_1.png. Leer: Platzhalter.
@export var painting: Texture2D
## Bildpunkte der Malerei je Pixel der Welt: 2 für die Zwischenbilder, 10 für eigene
## Bilder im Maßstab von assets/nature/.
@export_range(1, 20) var painting_density := 2

## Ist es schon gedeutet?
var is_read := false


func _ready() -> void:
	super()
	if _talk != null:
		_talk.talk_finished.connect(_on_read)
	_show_painting()


## Zustand für den Spielstand: gedeutet oder nicht.
func get_saved_state() -> Dictionary:
	if not is_read:
		return {}
	return {"read": true}


## Stellt den Zustand aus dem Spielstand her - ohne Meldung.
func apply_saved_state(data: Dictionary) -> void:
	is_read = data.get("read") == true


# Zeigt die Malerei (Kind "Painting") statt des Platzhalters.
func _show_painting() -> void:
	var view := get_node_or_null("Painting") as CanvasItem
	if view == null:
		return
	view.visible = painting != null
	if painting == null:
		return
	var image := view.get_node_or_null("Image") as Sprite2D
	if image != null:
		image.texture = painting
		image.scale = Vector2.ONE / float(maxi(painting_density, 1))
	var placeholder := get_node_or_null("PlaceholderView") as CanvasItem
	if placeholder != null:
		placeholder.visible = false


func _on_read(_player_id: int, _completed: bool) -> void:
	if is_read:
		return
	is_read = true
	read_changed.emit()
	if read_event != &"":
		EventBus.mission_event.emit(read_event, 1)
