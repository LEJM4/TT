class_name StillCue
extends Node
## StillCue - merkt, wenn mehrere Dinge zugleich stillstehen (L4a).
##
## In watched stehen Dinge mit dem Baustein Stunnable: Maschinen, Roboter, ein Kran. Hält der Stun
## sie alle zugleich an, ist er an (is_on) und meldet all_still; bewegt sich eins wieder, geht er
## aus. Mit latch bleibt er an - so klemmt am Fabriktor ein Stapel Zeitungen die Schranke fest.
## Sein Kind SwitchCue öffnet damit eine Tür (Door), ein MissionCue meldet es einer Mission.
## Wie viele gerade stehen, sagt count_changed - für Lampen und Anzeigen.
## Mit latch und einem Kind "Persistent" merkt sich der Spielstand, dass er an ist.
## Ob es geschafft ist, entscheidet nur er - auch später im Mehrspieler: Zwei Figuren dürfen sich
## die Arbeit teilen.
##
## Abschalten: Knoten löschen - Stillstand öffnet nichts mehr.

## An oder aus - das hört der SwitchCue.
signal state_changed(is_on: bool)
## Jetzt stehen alle zugleich still.
signal all_still
## So viele stehen gerade still, von so vielen.
signal count_changed(still: int, total: int)

## Diese Dinge müssen zugleich stillstehen: sie selbst oder ihr Kind "Stunnable".
@export var watched: Array[NodePath] = []
## Bleibt er an, sobald es einmal geschafft ist?
@export var latch := false

## Stehen alle still - oder ist es mit latch schon einmal geschafft?
var is_on := false

var _targets: Array[Stunnable] = []
var _count := 0


func _ready() -> void:
	for path in watched:
		var target := _find_stunnable(get_node_or_null(path))
		if target == null:
			push_warning("StillCue %s: \"%s\" fehlt oder hat keinen Stunnable." % [name, path])
			continue
		_targets.append(target)
		target.stunned.connect(func(_seconds: float) -> void: _refresh())
		target.recovered.connect(_refresh)
		target.tree_exited.connect(_on_target_gone.bind(target))
	if _targets.is_empty():
		push_warning("StillCue %s: Es gibt nichts anzuhalten." % name)


## So viele stehen gerade still.
func get_still_count() -> int:
	return _count


## So viele müssen es sein.
func get_total() -> int:
	return _targets.size()


## Zustand für den Spielstand: nur mit latch.
func get_saved_state() -> Dictionary:
	return {"on": true} if latch and is_on else {}


func apply_saved_state(data: Dictionary) -> void:
	if latch and data.get("on") == true and not is_on:
		is_on = true
		state_changed.emit(true)


func _refresh() -> void:
	var still := 0
	for target in _targets:
		if target.is_stunned():
			still += 1
	if still != _count:
		_count = still
		count_changed.emit(_count, _targets.size())
	var now := not _targets.is_empty() and still == _targets.size()
	if now and not is_on:
		is_on = true
		state_changed.emit(true)
		all_still.emit()
	elif not now and is_on and not latch:
		is_on = false
		state_changed.emit(false)


# Ein Ding ist verschwunden: Es zählt nicht mehr mit. Nachgesehen wird erst danach - verschwindet
# gerade das ganze Level, ist nichts geschafft.
func _on_target_gone(target: Stunnable) -> void:
	_targets.erase(target)
	_refresh_if_here.call_deferred()


func _refresh_if_here() -> void:
	if is_inside_tree():
		_refresh()


func _find_stunnable(node: Node) -> Stunnable:
	if node == null or node is Stunnable:
		return node as Stunnable
	return node.get_node_or_null("Stunnable") as Stunnable
