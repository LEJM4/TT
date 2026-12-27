class_name SleepyEnemy
extends Enemy
## SleepyEnemy - ein Gegner, der zu bestimmten Tageszeiten schläft (L1c), etwa das
## Wildschwein in der Nacht.
##
## Wann er schläft, sagt sein Kind "SleepGate" - ein DayPhaseGate, das ihn nicht
## ausblendet und nicht anhält, sondern nur Bescheid sagt: phases sind die
## Tageszeiten, in denen er schläft, etwa "dusk" (Abend) und "night" (Nacht).
## Ist Schlafenszeit und streift er ruhig umher (Zustand "Patrol"), legt er sich hin:
## Zustand "Sleep" - er steht still, bemerkt niemanden, und über ihm steht "zZ"
## (Signale fell_asleep und woke_up, für die Sprechblase). Jagt er gerade, schläft er
## erst, wenn er wieder streift. Ist die Schlafenszeit vorbei, wacht er auf und streift.
## Ein Treffer weckt ihn: Er schaut sich um wie jeder Gegner - ahnungslos zählt der
## Treffer doppelt - und legt sich danach wieder hin, solange Schlafenszeit ist.
## Ohne SleepGate oder ohne Uhr ist er immer wach, wie ein gewöhnlicher Gegner.
## Mehrspieler: Die Uhr ist die des Gastgebers; ob er schläft, entscheidet er dort.
##
## Abschalten: SleepGate löschen - er schläft nie.

## Er ist eingeschlafen - für das "zZ" über dem Kopf.
signal fell_asleep
## Er ist aufgewacht - das "zZ" verschwindet.
signal woke_up

## Zustand, in dem er schläft.
const SLEEP_STATE := &"Sleep"
## Zustand, in dem er wach und ruhig ist - nur daraus schläft er ein.
const AWAKE_STATE := &"Patrol"

## Schläft er gerade?
var is_sleeping := false

# Ein Treffer weckt ihn gerade: Dann darf er sich umschauen.
var _waking := false

@onready var _sleep_gate := get_node_or_null("SleepGate") as DayPhaseGate


func _physics_process(delta: float) -> void:
	super(delta)
	if is_dead or brain == null or is_stunned():
		return
	var state := brain.current_name
	if state == AWAKE_STATE and wants_sleep():
		brain.transition_to(SLEEP_STATE)
	elif state == SLEEP_STATE and not wants_sleep():
		brain.transition_to(AWAKE_STATE)


## Ist gerade Schlafenszeit für ihn?
func wants_sleep() -> bool:
	return _sleep_gate != null and _sleep_gate.is_active()


## Im Schlaf tut er niemandem etwas (Z).
func is_threat() -> bool:
	return super() and not is_sleeping


## Im Schlaf bemerkt er niemanden - auch nicht im Augenblick, bevor er sich hinlegt.
func look_for_target(aware := false) -> Node2D:
	if is_sleeping and not _waking:
		return null
	if not aware and not _waking and wants_sleep() and brain != null and brain.current_name == AWAKE_STATE:
		return null
	return super(aware)


## Er legt sich hin - vom Zustand "Sleep".
func begin_sleep() -> void:
	if is_sleeping:
		return
	is_sleeping = true
	if perception != null:
		perception.visible = false
	fell_asleep.emit()


## Er wacht auf - vom Zustand "Sleep", wenn er ihn verlässt.
func end_sleep() -> void:
	if not is_sleeping:
		return
	is_sleeping = false
	if perception != null:
		perception.visible = true
	woke_up.emit()


# Ein Treffer weckt ihn: Er darf sich umschauen wie jeder Gegner.
func _on_hit_received(damage: float, direction: Vector2) -> void:
	_waking = is_sleeping
	super(damage, direction)
	_waking = false
