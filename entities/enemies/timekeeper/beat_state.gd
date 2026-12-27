extends TimekeeperState
## Beat - er schlägt den Takt (L4c): Tick, die Felder leuchten; Tack, es schlägt ein.
##
## Dazwischen macht er eine Pause. Was er schlägt, geht der Reihe nach durch das Stück der Runde
## (tunes). Ist es zu Ende, laufen die Zeiger ab der zweiten Runde andersherum.

enum Phase { PAUSE, TICK }

var phase := Phase.PAUSE

var _left := 0.0
var _index := 0
var _way := 1


func enter(previous: StringName, data: Dictionary) -> void:
	set_lid(false)
	timekeeper.hold_hands(false)
	if previous != &"Open":
		_index = 0
		_way = 1
	timekeeper.sweep_hands(_way)
	if data.get("slam") == true:
		timekeeper.slam()
		timekeeper.closed.emit()
	_pause()


func physics_update(delta: float) -> void:
	timekeeper.stop()
	_left -= delta
	if _left > 0.0:
		return
	if phase == Phase.TICK:
		timekeeper.tacked.emit()
		_pause()
	else:
		_tick()


func _pause() -> void:
	phase = Phase.PAUSE
	_left = float(timekeeper.now(timekeeper.values().pause_time, 0.8))


func _tick() -> void:
	var tune: PackedStringArray = timekeeper.now(timekeeper.values().tunes, PackedStringArray(["aim"]))
	if tune.is_empty():
		tune = PackedStringArray(["aim"])
	if _index > 0 and _index % tune.size() == 0 and timekeeper.round_index + 1 >= timekeeper.values().hand_turns_from:
		_way = -_way
		timekeeper.sweep_hands(_way)
	var now := tune[_index % tune.size()]
	var warn := float(timekeeper.now(timekeeper.values().tick_time, 1.2))
	if now == "half":
		warn += timekeeper.values().half_extra
	var fields := PackedInt32Array()
	var last := 0.0
	for pick in timekeeper.pick_fields(now):
		if timekeeper.dial != null:
			timekeeper.dial.light(int(pick.x), warn, pick.y)
		fields.append(int(pick.x))
		last = maxf(last, pick.y)
	_index += 1
	phase = Phase.TICK
	_left = warn + last
	timekeeper.ticked.emit(fields)
