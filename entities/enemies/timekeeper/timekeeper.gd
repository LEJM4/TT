class_name Timekeeper
extends Enemy
## Timekeeper - der Taktgeber (L4c): ein Roboter aus einer Standuhr, der im Takt kämpft.
##
## Er steht in der Mitte des großen Zifferblatts (dial). Bei „Tick“ lässt er Felder aufleuchten,
## bei „Tack“ schlägt es dort ein; dazu fegt der Minutenzeiger im Kreis, in der letzten Runde auch
## der Stundenzeiger. Was er der Reihe nach schlägt, steht in den Werten (tunes).
## An seinem Gehäuse prallt alles ab. Trifft ihn ein Stun (Kind "Stunnable"), steht alles still:
## Er, die Zeiger und die Felder. Dann springt seine Tür auf, und Treffer zählen, bis sie wieder
## zufällt - wer dann noch zu nahe steht, wird weggeschubst.
## Weh tut ihm nichts, er bleibt nur stehen: Ist sein Leben auf null, meldet er ran_down. Was dann
## geschieht, entscheidet die Regie (TimekeeperFight).
## Gekämpft wird in Runden: begin_round() stellt ihn auf eine Runde ein und zieht ihn auf, rest()
## lässt ihn ruhen.
## Sein Verhalten liegt wie bei jedem Gegner in Zuständen unter "Brain": Rest, Beat, Open. Wie er
## aussieht, zeigt sein Kind "View" (TimekeeperView).
## Welche Felder aufleuchten, entscheidet nur er - auch später im Mehrspieler: Er zielt auf jede
## Figur, und neben jeder bleibt ein Feld frei.
## Werte: data/enemies/timekeeper.tres, timekeeper_health.tres.
##
## Abschalten: Knoten löschen.

## Tick: Diese Felder leuchten auf.
@warning_ignore("unused_signal")
signal ticked(fields: PackedInt32Array)
## Tack: Es schlägt ein.
@warning_ignore("unused_signal")
signal tacked
## Seine Tür ist aufgesprungen - jetzt zählen Treffer.
@warning_ignore("unused_signal")
signal opened
## Sie ist wieder zu.
@warning_ignore("unused_signal")
signal closed
## Ein Treffer hat gewirkt.
signal hurt(amount: float)
## Er ist abgelaufen: Diese Runde ist geschafft.
signal ran_down
## Leben oder Runde haben sich geändert - für die Anzeige.
signal round_changed

## Das Zifferblatt am Boden.
@export var dial: ClockDial
## Der große Zeiger.
@export var minute_hand: ClockHand
## Der kleine Zeiger.
@export var hour_hand: ClockHand

## Die Runde, ab 0 gezählt.
var round_index := 0

var _values: TimekeeperSettings
var _is_even := false

@onready var lid := get_node_or_null("Hurtbox") as LidHurtbox


func _ready() -> void:
	_values = stats as TimekeeperSettings
	if _values == null:
		push_warning("Timekeeper: keine Werte-Datei gesetzt, nutze Standardwerte.")
		_values = TimekeeperSettings.new()
		stats = _values
	super()
	if health != null:
		health.damage_factor = 1.0
		health.changed.connect(func(_current: float, _maximum: float) -> void: round_changed.emit())
	if dial == null:
		push_warning("Timekeeper: kein Zifferblatt gewählt - er schlägt nirgends ein.")


## Kämpft er gerade - oder ruht er?
func is_awake() -> bool:
	return brain != null and brain.current_name != &"Rest" and brain.current_name != &""


## Ruhend oder befreundet tut er niemandem etwas.
func is_threat() -> bool:
	return is_awake() and brain.current_name != &"Open"


## Steht seine Tür offen?
func is_open() -> bool:
	return brain != null and brain.current_name == &"Open"


## Die Werte dieser Datei.
func values() -> TimekeeperSettings:
	return _values


## Der Eintrag einer Liste aus den Werten für die laufende Runde.
func now(list: Array, fallback: Variant) -> Variant:
	return TimekeeperSettings.at(list, round_index, fallback)


## Beginnt die Runde mit dieser Nummer, ab 0 gezählt: volles Leben, und er schlägt den Takt.
func begin_round(index: int) -> void:
	round_index = maxi(index, 0)
	if health != null:
		health.set_bonus_maximum(float(now(_values.extra_health, 0.0)))
		health.reset()
	round_changed.emit()
	if brain != null:
		# Wer ihn schon vorher erwischt hat, dem steht die Tür gleich offen.
		brain.transition_to(&"Open" if is_stunned() else &"Beat")


## Ruht: Er tut nichts und nimmt nichts an, etwa solange gesprochen wird.
func rest() -> void:
	if brain != null:
		brain.transition_to(&"Rest")


# --- Takt -----------------------------------------------------------------------------------------

## Die Felder für dieses Stück, je Feld: x ist das Feld, y wie viele Sekunden später es aufleuchtet.
func pick_fields(tune: String) -> Array[Vector2]:
	var list: Array[Vector2] = []
	var here := player_fields()
	match tune:
		"other":
			_is_even = not _is_even
			for field in range(0 if _is_even else 1, ClockDial.FIELDS, 2):
				list.append(Vector2(field, 0.0))
		"half":
			var first := (here[0] if not here.is_empty() else randi() % ClockDial.FIELDS) - randi_range(1, 4)
			for step in 6:
				list.append(Vector2(posmod(first + step, ClockDial.FIELDS), 0.0))
		"round":
			var way := 1 if minute_hand == null or minute_hand.get_speed() >= 0.0 else -1
			var start := here[0] if not here.is_empty() else randi() % ClockDial.FIELDS
			for step in _values.round_fields:
				list.append(Vector2(posmod(start + way * step, ClockDial.FIELDS), step * _values.round_step))
		_:
			for field in _aimed(here):
				list.append(Vector2(field, 0.0))
	return list


## In diesen Feldern steht gerade jemand.
func player_fields() -> Array[int]:
	var list: Array[int] = []
	if dial == null:
		return list
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player == null or not is_valid_target(player):
			continue
		var field := dial.field_at(player.global_position + Pit.FEET)
		if field >= 0 and not list.has(field):
			list.append(field)
	return list


# Dorthin, wo jemand steht, und noch einige - aber neben jedem bleibt mindestens ein Feld frei.
func _aimed(here: Array[int]) -> Array[int]:
	var list := here.duplicate()
	var free: Array[int] = []
	for field in here:
		var side := 1 if randf() < 0.5 else -1
		if here.has(posmod(field + side, ClockDial.FIELDS)):
			side = -side
		free.append(posmod(field + side, ClockDial.FIELDS))
	var rest_fields: Array[int] = []
	for field in ClockDial.FIELDS:
		if not list.has(field) and not free.has(field):
			rest_fields.append(field)
	rest_fields.shuffle()
	while list.size() < int(now(_values.fields, 3)) and not rest_fields.is_empty():
		list.append(rest_fields.pop_back())
	return list


## Lässt die Zeiger fegen; way 1 ist im Uhrzeigersinn.
func sweep_hands(way: int) -> void:
	if minute_hand != null:
		minute_hand.sweep(float(now(_values.hand_turn, 9.0)) * way)
	if hour_hand != null:
		hour_hand.sweep(-_values.hour_hand_turn * way if round_index + 1 >= _values.hour_hand_from else 0.0)


## Hält die Zeiger fest, solange er stillsteht.
func hold_hands(is_held: bool) -> void:
	for hand in _hands():
		hand.held = is_held


## Beide Zeiger bleiben stehen.
func stop_hands() -> void:
	for hand in _hands():
		hand.held = false
		hand.halt()


# Beide Zeiger, soweit sie da sind.
func _hands() -> Array[ClockHand]:
	var list: Array[ClockHand] = []
	if is_instance_valid(minute_hand):
		list.append(minute_hand)
	if is_instance_valid(hour_hand):
		list.append(hour_hand)
	return list


## So lange steht er noch still, in Sekunden.
func still_left() -> float:
	return _stunnable.get_time_left() if _stunnable != null else 0.0


## Schubst alle weg, die zu nahe an seiner Tür stehen.
func slam() -> void:
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player == null or not is_valid_target(player):
			continue
		var off := player.global_position - global_position
		if off.length() > _values.slam_distance:
			continue
		var knockback := player.get_node_or_null("Knockback") as Knockback
		if knockback != null:
			knockback.push((off if off.length() > 1.0 else Vector2.DOWN).normalized() * _values.slam_push, _values.slam_time)


# --- Treffer und Stun -----------------------------------------------------------------------------

func _on_hit_received(damage: float, _direction: Vector2) -> void:
	hurt.emit(damage)


# Er stirbt nicht: Er ist abgelaufen.
func _on_died() -> void:
	stop()
	rest()
	ran_down.emit()


func _on_stunned(_seconds: float) -> void:
	if brain != null and brain.current_name == &"Beat":
		brain.transition_to(&"Open")


func _on_recovered() -> void:
	if is_open():
		brain.transition_to(&"Beat", {"slam": true})


## Kurz für die Debug-Anzeige: Zustand, Runde, Leben.
func _report() -> void:
	var text := _state_text + " · Runde %d" % (round_index + 1)
	if not _life_text.is_empty():
		text += " · Leben " + _life_text
	EventBus.debug_value_changed.emit(String(name), text)
