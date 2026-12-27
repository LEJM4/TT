class_name Catcher
extends Node2D
## Catcher - packt eine Figur und bringt sie woandershin, statt sie zu verletzen (L3b).
##
## Hängt als Kind "Catcher" an einer Wache; ihr Angriffs-Modul (EnemyCatchAttack) ruft
## catch(), sobald sie nah genug ist. Dann sagt die Wache dialog, und danach steht die
## Figur bei release_spot, versetzt wie bei einem Durchgang (EventBus.teleport_requested).
## Schaden gibt es keinen. Figuren im Gespräch oder in einem Menü lässt er in Ruhe, ebenso eine im
## Admin-Modus (27.12.2026).
## Wer gepackt wird, entscheidet nur er - auch später im Mehrspieler.
##
## Abschalten: Knoten löschen - die Wache läuft hinterher, tut aber nichts.

## Er hat eine Figur gepackt.
signal caught(victim: Node2D)
## Er hat sie abgesetzt.
signal released(victim: Node2D)

## Das sagt er dabei. Leer: Er bringt sie wortlos weg.
@export var dialog: DialogData
## Dort setzt er die Figur ab. Leer: Sie bleibt, wo sie ist.
@export var release_spot: Node2D
## So nah muss er heran, in Pixeln von Mitte zu Mitte.
@export_range(8.0, 48.0, 1.0) var reach := 17.0
## So lange packt er danach niemanden, in Sekunden.
@export_range(0.0, 20.0, 0.5) var pause := 2.0

var _victim: Node2D
var _left := 0.0
# Offene Menüs und Gespräche je Spieler.
var _menus := {}

@onready var _talk := get_node_or_null("TalkAction") as TalkAction


func _ready() -> void:
	EventBus.menu_changed.connect(_on_menu_changed)
	if _talk != null:
		_talk.talk_finished.connect(func(_player_id: int, _completed: bool) -> void: _release())


func _physics_process(delta: float) -> void:
	_left = maxf(_left - delta, 0.0)


## Hält er gerade jemanden fest?
func is_busy() -> bool:
	return _victim != null


## Kann er gerade jemanden packen?
func can_catch() -> bool:
	return not is_busy() and _left <= 0.0


## Packt diese Figur; liefert, ob es ging.
func catch(victim: Node2D) -> bool:
	if not can_catch() or not is_instance_valid(victim) or victim.is_in_group(Hideable.GROUP) or victim.is_in_group(&"admins"):
		return false
	var player_id: Variant = victim.get("player_id")
	if not player_id is int or int(_menus.get(player_id, 0)) > 0:
		return false
	_victim = victim
	caught.emit(victim)
	if _talk != null and dialog != null:
		_talk.talk(victim, dialog)
	# Ohne Gespräch, oder ist das Fenster gerade belegt: dann ohne Worte.
	if _talk == null or not _talk.is_talking():
		_release()
	return true


func _release() -> void:
	var victim := _victim
	_victim = null
	_left = pause
	if not is_instance_valid(victim):
		return
	if release_spot != null:
		EventBus.teleport_requested.emit(int(victim.get("player_id")), release_spot.global_position)
	released.emit(victim)


func _on_menu_changed(player_id: int, is_open: bool) -> void:
	_menus[player_id] = maxi(int(_menus.get(player_id, 0)) + (1 if is_open else -1), 0)
