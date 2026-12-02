class_name CaveSign
extends SignPost
## CaveSign - ein Zeichen an der Höhlenwand: E zeigt, was es darstellt (L1a).
##
## Ein Schild (SignPost), das an die Wand gemalt ist: E (Kind Interactable)
## beginnt das Gespräch dialog über das Kind TalkAction - eine Zeile, die das
## Zeichen beschreibt, etwa "Pilze unter einer mächtigen Eiche.", mit dem Sprecher
## "Höhlenwand". Bis es Bilder gibt, beschreibt der Text das Zeichen.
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

## Ist es schon gedeutet?
var is_read := false


func _ready() -> void:
	super()
	if _talk != null:
		_talk.talk_finished.connect(_on_read)


## Zustand für den Spielstand: gedeutet oder nicht.
func get_saved_state() -> Dictionary:
	if not is_read:
		return {}
	return {"read": true}


## Stellt den Zustand aus dem Spielstand her - ohne Meldung.
func apply_saved_state(data: Dictionary) -> void:
	is_read = data.get("read") == true


func _on_read(_player_id: int, _completed: bool) -> void:
	if is_read:
		return
	is_read = true
	read_changed.emit()
	if read_event != &"":
		EventBus.mission_event.emit(read_event, 1)
