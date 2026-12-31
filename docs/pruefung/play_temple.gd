extends "res://docs/pruefung/play_harbor.gd"
## Spielt Stadion und Tempel der Antike mit echten Tasten durch (L2b): Ausrufer, Wettwerfen gegen
## Herkules, Priesterin, die drei Räume des Tempels - bis die Brille fertig ist. Weiter geht es in
## play_cyclops.gd.
## Geworfen wird wie von einem Menschen: mit Bedenkzeit und Zielfehler.
## Angaben: ganz - vorher auch die Pflichtmissionen davor (L2a), sonst werden sie übersprungen.
##          tempel - erst der Tempel, dann das Stadion.
## Szene: levels/antiquity/antiquity.tscn

## Bedenkzeit vor einem Wurf in Sekunden, Zielfehler in Pixeln, Vorhalten als Anteil.
var think := 0.62
var error := 8.5
var lead := 0.7

var _contest: ThrowingContest
var _hall: Node2D
var _speeds := {}
var _places := {}
var _finished := -1


func run() -> void:
	_contest = find("ArenaInside").get_node("Contest") as ThrowingContest
	_hall = find("TempleInside") as Node2D
	_contest.finished.connect(func(won: bool) -> void: _finished = 1 if won else 0)
	var args := OS.get_cmdline_user_args()
	if args.has("ganz"):
		EventBus.noise_made.connect(func(origin: Vector2, _reach: float, maker: Node) -> void:
			if maker is Boulder: _landed.append(origin))
		avoid_enemies = true
		await _landing()
		find("DayNightClock").call("skip_to_next_phase")
		await _gears()
		await _targets()
		await _suspicion()
	else:
		await _skip()
	avoid_enemies = true
	if args.has("tempel"):
		await _temple()
		ok(_state("glasses").is_empty(), "ohne den Reif beginnt die Brille noch nicht")
		await _stadium()
	else:
		await _stadium()
		ok(_state("glasses").is_empty(), "ohne den Kristall beginnt die Brille noch nicht")
		await _temple()
	await _glasses()
	await _leave()


# Alles bis zum Verdacht, ohne zu suchen und zu werfen.
func _skip() -> void:
	var frames := 0
	while not bool(find("DialogWindow").call("is_open")) and frames < 900:
		await wait(1)
		frames += 1
	await finish_talk([1])
	find("DayNightClock").call("skip_to_next_phase")
	(player.get_node("Inventory") as Inventory).add(load("res://data/items/gear.tres"), 6)
	await wait(5)
	EventBus.mission_hand_in_requested.emit(1, &"gears")
	await wait(5)
	EventBus.mission_event.emit(&"target_hit", 3)
	EventBus.mission_event.emit(&"suspicion_heard", 1)
	EventBus.unlock_requested.emit(1, &"melee")
	await wait(20)
	ok(_state("contest") == "active" and _state("owl_eye") == "active" and count(AMMO) == 10, "übersprungen bis zum Verdacht, Shuriken %d" % count(AMMO))


# --- Stadion ------------------------------------------------------------------------------------------------

func _stadium() -> void:
	await jump(Vector2(1000, 400))
	await walk(_place("Crier") + Vector2(0, 17), "zum Ausrufer", 4.0, true)
	var lines := await chat()
	ok(lines.size() == 3, "er ruft: %s" % str(lines))
	await walk(Vector2(1056, 295), "vor das Tor")      # hinter dem Platz, an dem Herkules bis eben stand
	await _push(Vector2.UP, 40)
	var arena := find("ArenaInside") as Node2D
	ok(player.global_position.distance_to(arena.global_position + Vector2(160, 184)) < 30.0, "im Stadion bei %s" % str((player.global_position - arena.global_position).round()))
	var hercules := arena.get_node("Hercules") as ContestRival
	await walk(hercules.global_position + Vector2(0, 17), "zu Herkules")
	await face(Vector2.UP)
	lines = await chat([1])
	ok(lines[-1] == &"go" and _contest.is_running(), "er lädt ein: %s" % str(lines))
	for attempt in 6:
		_finished = -1
		await _throw_contest()
		var score := "%d:%d" % [_contest.own_points, _contest.rival_points]
		while _finished < 0:
			await wait(1)
		await wait(20)
		ok(hercules.is_talking(), "danach spricht er von selbst")
		lines = await finish_talk()
		print("%6.1f s  Versuch %d: %s %s %s" % [seconds(), attempt + 1, score, "gewonnen" if _finished == 1 else "verloren", str(lines)])
		if _finished == 1:
			break
		await wait(20)
		await walk(hercules.global_position + Vector2(0, 17), "noch einmal zu ihm")
		await face(Vector2.UP)
		lines = await chat([1])
		ok(lines == [&"again", &"go"], "er lädt wieder ein: %s" % str(lines))
	ok(_state("contest") == "done" and count("bronze_ring") == 1 and count("kunai") == 10, "Reif %d, Kunai %d" % [count("bronze_ring"), count("kunai")])
	ok(count(AMMO) >= 10, "danach wieder %d Shuriken" % count(AMMO))
	await wait(30)
	await walk(hercules.global_position + Vector2(0, 17), "noch einmal zu ihm")
	await face(Vector2.UP)
	lines = await chat([2])
	ok(lines == [&"master", &"later"], "danach: %s" % str(lines))
	await walk(arena.global_position + Vector2(160, 188), "zum Tor")
	await _push(Vector2.DOWN, 40)
	ok(player.global_position.distance_to(Vector2(1056, 300)) < 20.0, "wieder draußen bei %s" % str(player.global_position.round()))


# Einmal werfen, bis es vorbei ist - wie ein Mensch.
func _throw_contest() -> void:
	while _contest.phase in [ThrowingContest.Phase.PLACING, ThrowingContest.Phase.COUNTDOWN]:
		await _tick()
	while _contest.phase in [ThrowingContest.Phase.RUNNING, ThrowingContest.Phase.DECIDER]:
		if count(AMMO) == 0:
			await _refill()
			continue
		var target := _choose()
		if target == null:
			await _tick()
			continue
		for frame in int(think * randf_range(0.75, 1.3) * 60.0):
			await _tick()
		if target.is_down or not _contest.is_running():
			continue
		var point := target.global_position + Vector2(0, -14)
		point += (_speeds.get(target, Vector2.ZERO) as Vector2) * player.global_position.distance_to(point) / 200.0 * lead
		await _shoot(point + Vector2(randfn(0.0, error), randfn(0.0, error * 0.4)))


func _refill() -> void:
	var spot := _contest.basket.global_position + Vector2(14, 0)
	for frame in 200:
		if player.global_position.distance_to(spot) < 6.0 or not _contest.is_running():
			break
		steer((spot - player.global_position).normalized())
		await _tick()
	steer(Vector2.ZERO)
	for frame in 10:
		await _tick()
	await tap("interact")
	for frame in 6:
		await _tick()


func _choose() -> ThrowTarget:
	var golden := _contest.get_node("Golden") as ThrowTarget
	if golden.visible and not golden.is_down:
		return golden
	var best: ThrowTarget = null
	var gap := INF
	for node in _contest.get_node("Targets").get_children():
		var target := node as ThrowTarget
		var distance := absf(target.global_position.x - player.global_position.x) + randf() * 60.0
		if not target.is_down and distance < gap:
			gap = distance
			best = target
	return best


func _shoot(point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = get_viewport().get_final_transform() * (get_viewport().get_canvas_transform() * point)
	event.global_position = event.position
	Input.warp_mouse(event.position)
	event.relative = Vector2(40, 0)
	event.screen_relative = Vector2(40, 0)
	Input.parse_input_event(event)
	await _tick()
	await _tick()
	Input.action_press("attack_secondary")
	await _tick()
	await _tick()
	Input.action_release("attack_secondary")


# Ein Bild weiter; merkt sich, wie schnell die Scheiben fahren.
func _tick() -> void:
	for node in _contest.get_node("Targets").get_children() + [_contest.get_node("Golden")]:
		var target := node as ThrowTarget
		if _places.has(target):
			_speeds[target] = (target.global_position - (_places[target] as Vector2)) * 60.0
		_places[target] = target.global_position
	await get_tree().physics_frame


# --- Tempel -------------------------------------------------------------------------------------------------

func _temple() -> void:
	await jump(Vector2(640, 330))
	await walk(_place("Priestess") + Vector2(0, 17), "die Treppe hinauf zur Priesterin", 4.0, true)
	ok((find("Temple") as Node2D).visible and not (find("TempleOpen") as Node2D).visible, "der Tempel ist noch zu")
	await face(Vector2.UP)
	var lines := await chat()
	ok(lines.size() == 6 and lines[-1] == &"open", "sie erzählt: %s" % str(lines))
	await wait(20)
	ok((find("TempleOpen") as Node2D).visible and not (find("Temple") as Node2D).visible, "jetzt ist die Tür offen")
	lines = await chat()
	ok(lines[0] == &"bells", "danach: %s" % str(lines))
	await walk(Vector2(608, 156), "vor die Tür")
	await _push(Vector2.UP, 60)
	ok(_here().distance_to(Vector2(144, 590)) < 24.0, "in der Vorhalle bei %s" % str(_here()))
	await _hall_of_shields()
	await _hall_of_guards()
	await _owl_chamber()
	await walk(_hall.global_position + Vector2(144, 116), "aus der Nische", 5.0)
	await walk(_hall.global_position + Vector2(144, 600), "den ganzen Weg zurück", 5.0, true, 60.0)
	await _push(Vector2.DOWN, 40)
	ok(player.global_position.distance_to(Vector2(608, 152)) < 20.0, "wieder draußen bei %s" % str(player.global_position.round()))
	await walk(_place("Priestess") + Vector2(0, 17), "zur Priesterin")
	await face(Vector2.UP)
	lines = await chat()
	ok(lines[0] == &"still", "sie freut sich: %s" % str(lines))


func _hall_of_shields() -> void:
	var left := _hall.get_node("Hall/BellLeft") as Bell
	var right := _hall.get_node("Hall/BellRight") as Bell
	var front := _hall.get_node("Hall/BarsFront") as Door
	var back := _hall.get_node("Hall/BarsBack") as Door
	ok(not front.is_on and not back.is_on, "beide Gitter sind zu")
	await walk(_at(144, 520), "auf die Bronzeplatte")
	await _ring(left, "Hall/ShieldLeft")
	ok(front.is_on and not back.is_on, "das vordere Gitter ist offen")
	await _ring(right, "Hall/ShieldTop")
	ok(front.is_on and back.is_on, "beide Gitter sind offen")


func _hall_of_guards() -> void:
	var guard := _hall.get_node("GuardHall/Guard") as BronzeGuard
	await walk(_at(144, 404), "in die Halle der Wächter")
	ok(guard.brain.current_name == &"Patrol", "der Wächter steht auf seinem Posten")
	await _throw((_hall.get_node("GuardHall/NoiseBell/Hurtbox") as Node2D).global_position)
	await walk(_at(228, 404), "nach rechts")
	await walk(_at(234, 416), "zur Truhe", 5.0)
	await face(Vector2.RIGHT)
	await tap("interact")
	await wait(20)
	ok(count("bronze") == 2, "in der Truhe: Bronze %d" % count("bronze"))
	var frames := 0
	while guard.brain.current_name != &"Patrol" and frames < 1200:
		await wait(1)
		frames += 1
	ok(guard.global_position.distance_to(guard.home) < 6.0, "der Wächter ist zurück nach %.1f s" % (frames / 60.0))
	await walk(_at(228, 404), "von der Truhe weg")
	await _throw((_hall.get_node("GuardHall/NoiseBell/Hurtbox") as Node2D).global_position)
	await wait(50)
	ok(guard.brain.current_name == &"Investigate", "noch einmal geläutet: Er geht nachsehen")
	await walk(_at(240, 320), "rechts hinauf", 5.0)
	await walk(_at(144, 262), "in den Durchgang", 5.0)
	ok(guard.brain.current_name != &"Chase", "er hat nichts gemerkt, Leben %d" % _life())


func _owl_chamber() -> void:
	var bell := _hall.get_node("OwlChamber/Bell") as Bell
	var bars := _hall.get_node("OwlChamber/Bars") as Door
	var guards: Array[BronzeGuard] = [_hall.get_node("OwlChamber/GuardLeft"), _hall.get_node("OwlChamber/GuardRight")]
	await walk(_at(144, 188), "hinter die Mauer")
	ok(guards[0].brain.current_name == &"Patrol" and guards[1].brain.current_name == &"Patrol", "die Wächter sehen einen dort nicht")
	await _ring(bell, "OwlChamber/Shield")
	ok(bars.is_on, "das Gitter vor der Eule ist offen, noch %.1f s" % bell.time_left())
	await wait(70)
	ok(guards[0].brain.current_name == &"Investigate" and guards[1].brain.current_name == &"Investigate", "beide gehen nachsehen")
	await walk(_at(78, 184), "links um die Mauer", 5.0)
	await walk(_at(78, 116), "hinauf", 5.0)
	await walk(_at(140, 100), "vor die Nische", 5.0)
	await walk(_at(144, 74), "zur Eule", 4.0)
	await face(Vector2.UP)
	await tap("interact")
	await wait(30)
	ok(count("owl_crystal") == 1 and _state("owl_eye") == "done", "das Auge der Eule, Leben %d" % _life())
	ok(guards[0].is_halted() and guards[1].is_halted(), "die Wächter stehen still")
	await wait(800)
	ok(not bell.is_on and bars.is_on, "die Glocke ist verklungen, das Gitter bleibt trotzdem offen")


# Über einen Schild auf eine Glocke; mehrere Versuche wie ein Mensch.
func _ring(bell: Bell, shield: String) -> void:
	var spot := (_hall.get_node(shield + "/Reflector") as Node2D).global_position
	var throws := 0
	while not bell.is_on and throws < 5:
		await _throw(spot)
		await wait(40)
		throws += 1
	ok(bell.is_on, "%s läutet nach %d Würfen über %s" % [bell.name, throws, shield])


# --- Die Brille ---------------------------------------------------------------------------------------------

func _glasses() -> void:
	ok(_state("glasses") == "ready", "Reif und Kristall: Die Brille wartet auf die Abgabe")
	ok(_place("Inventor").distance_to(_place("InventorWorkshop")) < 4.0, "die Erfinderin steht an ihrer Werkstatt: %s" % str(_place("Inventor").round()))
	await walk(_place("Inventor") + Vector2(0, 17), "zur Erfinderin", 4.0, true, 60.0)
	await face(Vector2.UP)
	var coins := count("coin")
	var lines := await chat([1])
	ok(_state("glasses") == "done" and count("bronze_ring") == 0 and count("owl_crystal") == 0, "abgegeben: %s" % str(lines))
	ok(count("coin") == coins + 10 and count("cyclops_glasses") == 1, "Lohn: %d Münzen und die Brille" % (count("coin") - coins))
	ok(_state("boat") == "active" and not bool(find("MissionTracker").call("are_required_done")), "danach geht es zum Händler: Ein Boot am Seil")
	await wait(20)
	lines = await chat()
	ok(lines[0] == &"trader", "danach: %s" % str(lines))


# --- Hilfen -------------------------------------------------------------------------------------------------

func _push(direction: Vector2, frames: int) -> void:
	for frame in frames:
		steer(direction)
		await wait(1)
	steer(Vector2.ZERO)
	await wait(80)


func _at(x: float, y: float) -> Vector2:
	return _hall.global_position + Vector2(x, y)


func _here() -> Vector2:
	return (player.global_position - _hall.global_position).round()


func _life() -> int:
	return roundi((player.get_node("Health") as Health).current)
