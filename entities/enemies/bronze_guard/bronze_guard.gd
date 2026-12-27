class_name BronzeGuard
extends Enemy
## BronzeGuard - ein Wächter aus Bronze (L2b): vorn ein Schild, hinten eine Lücke.
##
## Er geht seine Runde (route: ein Knoten mit Marker2D als Kindern) oder steht auf seinem
## Posten und blickt nach post_facing. Vor sich trägt er einen blanken Schild (Kind Shield,
## ein Reflector): Von vorn prallt alles ab, Wurfsterne fliegen zurück. Verwundbar ist er
## von der Seite und von hinten (ShieldedHurtbox) - und betäubt rundum, denn dann sinkt der
## Schild. Nach jedem Stoß steht er kurz still: Wer um ihn herumläuft, trifft.
## Lärm lenkt ihn ab (NoiseEar): Er geht nachsehen und kommt danach auf seinen Posten zurück.
## Sein Kind "Condition" (MissionCondition): Ist sie erfüllt - etwa das Auge der Eule geholt -,
## bleibt er stehen, wo er ist, und rührt sich nicht mehr (Zustand Halt).
## Werte: data/enemies/bronze_guard*.tres.
##
## Abschalten: Knoten löschen.

## Er steht still: Sein Dienst ist zu Ende.
signal halted

## Knoten mit den Wegpunkten (Marker2D). Leer: Er steht auf seinem Posten.
@export var route: Node2D
## Nach dem letzten Wegpunkt beim ersten weiter? Aus: hin und zurück.
@export var loop_route := true
## Dorthin blickt er auf seinem Posten.
@export var post_facing := Vector2.DOWN
## So weit vor sich trägt er den Schild, in Pixeln.
@export_range(0.0, 24.0, 0.5) var shield_distance := 9.0

@onready var _shield := get_node_or_null("Shield") as Reflector
@onready var _covered := get_node_or_null("Hurtbox") as ShieldedHurtbox
@onready var _condition := get_node_or_null("Condition") as MissionCondition


func _ready() -> void:
	super()
	face(post_facing)
	_hold_shield()
	if _condition != null and _condition.mission_id != &"":
		_condition.met_changed.connect(func(_is_met: bool) -> void: _check_duty())
		_check_duty.call_deferred()


func _physics_process(delta: float) -> void:
	super(delta)
	_hold_shield()


## Wer still steht, tut niemandem mehr etwas.
func is_threat() -> bool:
	return super() and not is_halted()


## Ist sein Dienst zu Ende?
func is_halted() -> bool:
	return brain != null and brain.current_name == &"Halt"


## Trägt er den Schild gerade vor sich?
func is_covered() -> bool:
	return not is_dead and not is_stunned() and not is_halted()


# Der Schild zeigt immer dorthin, wohin er blickt.
func _hold_shield() -> void:
	var covered := is_covered()
	if _covered != null:
		_covered.is_open = not covered
	if _shield == null:
		return
	_shield.position = facing * shield_distance
	_shield.rotation = facing.angle()
	if _shield.monitorable != covered:
		_shield.set_deferred("monitorable", covered)


func _check_duty() -> void:
	if _condition == null or not _condition.is_met or is_dead or is_halted() or brain == null:
		return
	brain.transition_to(&"Halt")
	halted.emit()
