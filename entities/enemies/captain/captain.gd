class_name Captain
extends CastleGuard
## Captain - der Hauptmann der Wache (L3c): der grosse Kampf in der Schatzkammer.
##
## Er kämpft wie ein Stier: Er hält Abstand, holt Schwung und stürmt los (Attacks/Charge,
## sein erster Angriff). Weicht man aus, rennt er ins Leere; prallt er gegen einen
## Kettenpfeiler, zerbricht der (Kind "Rammer"), und er ist benommen. Wer ihm zu nahe
## kommt, bekommt das Schwert zu spüren, wie bei jeder Wache.
## Bestellt wird er über EventBus.enemy_requested mit den Angaben
##   player_id    gegen wen es geht
##   exit         dorthin flieht er, ein Ort in der Welt
##   leave_event  hört er dieses Ereignis (EventBus.mission_event), gibt er auf und flieht
## Besiegt meldet er captain_defeated (MissionCue).
## Werte: data/enemies/captain*.tres.
##
## Abschalten: Knoten löschen.

## Er hat aufgegeben und läuft davon.
signal gave_up

## So nah am Ausgang ist er weg, in Pixeln.
const EXIT_DISTANCE := 6.0

## So schnell flieht er, in Pixeln pro Sekunde.
@export_range(20.0, 400.0, 1.0) var flee_speed := 135.0

var is_fleeing := false

var _exit := Vector2.ZERO
var _leave_event: StringName = &""


func _ready() -> void:
	super()
	EventBus.mission_event.connect(_on_mission_event)


## Angaben aus der Bestellung: {"player_id": 1, "exit": Ort, "leave_event": Ereignis}.
func apply_setup(setup: Dictionary) -> void:
	super(setup)
	var exit: Variant = setup.get("exit")
	_exit = exit if exit is Vector2 else Vector2.ZERO
	var event: Variant = setup.get("leave_event")
	_leave_event = StringName(event) if event is StringName or event is String else &""


func _physics_process(delta: float) -> void:
	if not is_fleeing:
		super(delta)
		return
	var way := _exit - global_position
	if way.length() <= maxf(EXIT_DISTANCE, flee_speed * delta):
		_remove()
		return
	face(way.normalized())
	velocity = way.normalized() * flee_speed
	move_and_slide()


## Gibt auf und läuft zum Ausgang - durch alles hindurch, damit er nirgends hängen bleibt.
func give_up() -> void:
	if is_dead or is_fleeing:
		return
	is_fleeing = true
	if brain != null:
		# Ohne ihn brechen seine Angriffe von selbst ab.
		brain.process_mode = Node.PROCESS_MODE_DISABLED
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	if _hurtbox != null:
		_hurtbox.set_deferred("monitorable", false)
	gave_up.emit()


func _on_mission_event(event: StringName, _amount: int) -> void:
	if _leave_event != &"" and event == _leave_event:
		give_up()
