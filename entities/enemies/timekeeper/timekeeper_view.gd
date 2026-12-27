class_name TimekeeperView
extends Node2D
## TimekeeperView - zeigt den Taktgeber (L4c): sein Gehäuse, den Taktstock und die offene Tür.
##
## Im Kampf richtet er sich nach den Zuständen: Er hebt bei Tick den Taktstock, schlägt bei Tack
## zu, und im Stun hängt seine Tür offen. In den Szenen dazwischen sagt die Regie mit act(pose),
## was er tut; act() ohne Pose lässt ihn wieder von selbst leben. Die Zeiger in seinem Gesicht
## sind seine Augenbrauen.
## Aus dem Dach über seinem Gesicht kommt der Kuckuck: call_cuckoo(true) lässt ihn heraus.
## Alles nur fürs Auge.
##
## Abschalten: Knoten löschen - er kämpft unsichtbar.

enum Pose { AUTO, IDLE, RAISE, STRIKE, OPEN, STAGGER, WORRY, WIND, SAD, HAPPY }

## Bilder im Blatt je Pose: der Reihe nach, dann von vorn.
const FRAMES := {
	Pose.IDLE: [0, 1, 2, 1],
	Pose.RAISE: [3],
	Pose.STRIKE: [4],
	Pose.OPEN: [5, 6],
	Pose.STAGGER: [8],
	Pose.WORRY: [9],
	Pose.WIND: [10, 11],
	Pose.SAD: [12],
	Pose.HAPPY: [13, 14],
}
## Bild, wenn ihn bei offener Tür ein Treffer erwischt.
const HIT_FRAME := 7
const HIT_TIME := 0.12
## So lange bleibt der Taktstock nach dem Schlag unten, in Sekunden.
const STRIKE_TIME := 0.28
## Zittertakt, je Sekunde.
const SHAKE_RATE := 26.0

## Bilder je Sekunde: im Gehen des Pendels, beim Schwindel, beim Aufziehen, beim Freuen.
@export var idle_rate := 2.4
@export var act_rate := 5.0
## Bilder des Kuckucks: zu, offen, draußen, spricht.
@export var cuckoo_rate := 6.0

## Was er gerade zeigt.
var pose := Pose.IDLE

var _wanted := Pose.AUTO
var _clock := 0.0
var _strike_left := 0.0
var _hit_left := 0.0
var _is_ticking := false
var _cuckoo_out := false
var _cuckoo_clock := 0.0
var _owner: Timekeeper

@onready var _body := get_node_or_null("Body") as Sprite2D
@onready var _cuckoo := get_node_or_null("Cuckoo") as Sprite2D


func _ready() -> void:
	_owner = get_parent() as Timekeeper
	if _owner == null:
		return
	_owner.ticked.connect(func(_fields: PackedInt32Array) -> void: _is_ticking = true)
	_owner.tacked.connect(func() -> void:
		_is_ticking = false
		_strike_left = STRIKE_TIME)
	_owner.hurt.connect(func(_amount: float) -> void: _hit_left = HIT_TIME)
	_show()


func _process(delta: float) -> void:
	_clock += delta
	_strike_left -= delta
	_hit_left -= delta
	_show()
	_show_cuckoo(delta)


## Zeigt diese Haltung, bis eine andere kommt; ohne Angabe lebt er wieder von selbst.
func act(new_pose := Pose.AUTO) -> void:
	if new_pose != _wanted:
		_clock = 0.0
	_wanted = new_pose


## Lässt den Kuckuck aus dem Dach - oder schickt ihn wieder hinein.
func call_cuckoo(is_out: bool) -> void:
	_cuckoo_out = is_out


## Ist er ganz draußen?
func is_cuckoo_out() -> bool:
	return _cuckoo_clock >= 2.0


func _pick_pose() -> Pose:
	if _wanted != Pose.AUTO:
		return _wanted
	if _owner == null or not _owner.is_awake():
		_is_ticking = false
		return Pose.IDLE
	if _owner.is_open():
		_is_ticking = false
		return Pose.OPEN
	if _is_ticking:
		return Pose.RAISE
	if _strike_left > 0.0:
		return Pose.STRIKE
	return Pose.IDLE


func _show() -> void:
	if _body == null:
		return
	pose = _pick_pose()
	var list: Array = FRAMES.get(pose, [0])
	var rate := idle_rate if pose == Pose.IDLE else act_rate
	_body.frame = HIT_FRAME if pose == Pose.OPEN and _hit_left > 0.0 else int(list[int(_clock * rate) % list.size()])
	var shakes := pose == Pose.OPEN and _owner != null and _owner.still_left() <= _owner.values().shake_time
	_body.position.x = (0.5 if int(_clock * SHAKE_RATE) % 2 == 0 else -0.5) if shakes else 0.0


# Das Dach klappt auf, er kommt heraus und plappert.
func _show_cuckoo(delta: float) -> void:
	if _cuckoo == null:
		return
	_cuckoo_clock = clampf(_cuckoo_clock + delta * cuckoo_rate * (1.0 if _cuckoo_out else -1.0), 0.0, 2.0)
	_cuckoo.visible = _cuckoo_clock > 0.0
	_cuckoo.frame = mini(int(_cuckoo_clock), 1) if _cuckoo_clock < 2.0 else 2 + int(_clock * cuckoo_rate * 0.6) % 2
