class_name DayPhaseGate
extends Node
## DayPhaseGate - lässt ein Ding nur zu bestimmten Tageszeiten da sein (T1).
##
## Der Baustein für alles, was sich nach der Tageszeit richtet: Bienen fliegen am Tag,
## der Werwolf jagt nachts, ein Feuer brennt am Abend.
## Benutzung: day_phase_gate.tscn als Kind an das Ding hängen und im Inspektor die
## Tageszeiten wählen, in denen es da ist - phases mit "dawn" (Morgen), "day" (Tag),
## "dusk" (Abend) und "night" (Nacht). Zu den anderen Tageszeiten ist es unsichtbar und,
## mit stop_when_away, angehalten: Es bewegt sich nicht, Kollisionen und Bereiche sind
## aus (process_mode DISABLED). Wer mehr tun will, hört auf active_changed(is_active);
## beim Erscheinen sagt is_active() den Stand.
## Hört auf EventBus.day_time_changed und fragt beim Erscheinen mit
## day_time_requested. Ohne Uhr ist Tag. Im Online-Spiel kommt die Tageszeit vom
## Gastgeber über die Uhr - jeder Rechner schaltet seine Dinge selbst.
##
## Abschalten: Knoten löschen - das Ding ist immer da.

## Das Ding ist jetzt da (true) oder nicht mehr (false).
signal active_changed(is_active: bool)

## Tageszeiten, in denen das Ding da ist: "dawn", "day", "dusk", "night".
@export var phases: Array[StringName] = [&"day"]
## Außerhalb dieser Tageszeiten auch anhalten - keine Bewegung, keine Kollision.
## Aus: nur unsichtbar.
@export var stop_when_away := true

var _active := true
var _phase := &"day"
var _holder: Node
var _holder_mode := Node.PROCESS_MODE_INHERIT


func _ready() -> void:
	_holder = get_parent()
	if _holder != null:
		_holder_mode = _holder.process_mode
	EventBus.day_time_changed.connect(_on_day_time_changed)
	# Ohne Uhr ist Tag; antwortet sie, gilt sofort ihre Tageszeit.
	_apply(phases.has(_phase), true)
	EventBus.day_time_requested.emit()


## Ist das Ding gerade da?
func is_active() -> bool:
	return _active


func _on_day_time_changed(_seconds: float, phase: StringName, _darkness: float) -> void:
	if phase == _phase:
		return
	_phase = phase
	_apply(phases.has(phase))


func _apply(active: bool, initial := false) -> void:
	if active == _active and not initial:
		return
	_active = active
	if _holder == null:
		return
	if _holder is CanvasItem:
		(_holder as CanvasItem).visible = active
	if stop_when_away:
		_holder.process_mode = _holder_mode if active else Node.PROCESS_MODE_DISABLED
	if not initial:
		active_changed.emit(active)
