extends "res://docs/pruefung/check_base.gd"
## Spielt die Fabrik einmal mit echten Tasten durch (L4b): Packhalle mit vier Bändern, Kohle,
## Kesselhaus mit Dampf und Fritzis Mama, Presswerk mit Wachrobotern, Büro, Tresor, zurück zur
## Zeitkapsel. Was davor geschieht, spielt play_city.gd; hier ist es erledigt.
## Angaben:
##   ganz    dazu Retoure mit den Fundsachen, alle Truhen, Fritzis Brot und die Abkürzung
##   ohne    ohne Stun durch Pressen und Dampf im Takt, wo es geht
##   sterben im Kesselhaus und im Presswerk einmal sterben, danach geht es weiter
##   mensch  mit Pausen, wie jemand, der erst schaut
## Szene: levels/industrial_age/industrial_age.tscn

const LEVEL := "industrial_age"

var _hits := 0
var _last := 0.0


func run() -> void:
	avoid_enemies = true
	find("DayNightClock").call("skip_to_next_phase")
	await _prepare()
	_watch_life()
	await _enter()
	await _belt_one()
	await _belt_two()
	await _belt_three()
	await _belt_four()
	if _room() != "boiler_house":
		ok(false, "nicht im Kesselhaus - der Rest entfällt")
		return
	await _boiler_house()
	await _yard()
	await _press_hall()
	if _room() != "office":
		ok(false, "nicht im Büro - der Rest entfällt")
		return
	await _office()
	await _way_out()
	await _capsule_waits()


func _has(word: String) -> bool:
	return OS.get_cmdline_user_args().has(word)


func _state(mission: String) -> String:
	return String(GameState.get_mission_state(LEVEL, mission).get("state", ""))


func _place(node_name: String) -> Vector2:
	return (find(node_name) as Node2D).global_position


func _hall(path: String) -> Node2D:
	return level.get_node(path) as Node2D


func _room() -> String:
	for node in get_tree().get_nodes_in_group("rooms"):
		if (node as Room).contains(player.global_position):
			return (node as Room).room_id
	return ""


func _life() -> float:
	return (player.get_node("Health") as Health).current


func _heal() -> void:
	(player.get_node("Health") as Health).heal(1000.0)


func _watch_life() -> void:
	var health := player.get_node("Health") as Health
	_last = health.current
	health.changed.connect(func(current: float, _maximum: float) -> void:
		if current < _last:
			_hits += 1
		_last = current)


func _look_around() -> void:
	if _has("mensch"):
		await wait(randi_range(30, 90))


# Ohne Wegsuche geradeaus auf einen Punkt zu, höchstens frames lang; auf Bändern nötig. Steht
# etwas im Weg, geht es ein Stück seitlich daran vorbei, erst links, dann rechts.
func _go(point: Vector2, near := 3.0, frames := 300) -> bool:
	var last := player.global_position
	var around := 0
	var side := 1.0
	for i in frames:
		if player.global_position.distance_to(point) <= near:
			break
		var direction := (point - player.global_position).normalized()
		if i % 12 == 11:
			if around <= 0 and player.global_position.distance_to(last) < 4.0:
				around = 22
				side = -side
			last = player.global_position
		steer(direction.orthogonal() * side if around > 0 else direction)
		around -= 1
		await wait(1)
	steer(Vector2.ZERO)
	return player.global_position.distance_to(point) <= near + 1.0


# Eine Richtung halten, bis es so weit ist - oder frames um sind. Steht ein Paket im Weg und
# fährt mit, geht es eben schräg daran vorbei, wie bei einem Menschen: aside sagt, wohin.
func _push(direction: Vector2, done: Callable, frames := 240, aside := Vector2.ZERO) -> void:
	var stuck := 0
	var around := 0
	var last := player.global_position
	for i in frames:
		if bool(done.call()):
			break
		if aside != Vector2.ZERO and direction != Vector2.ZERO:
			stuck = stuck + 1 if (player.global_position - last).dot(direction) < 0.3 else 0
			if stuck > 6:
				around = 26
				stuck = 0
		last = player.global_position
		steer((direction + aside).normalized() if around > 0 else direction)
		around -= 1
		await wait(1)
	steer(Vector2.ZERO)


func _glove_ready() -> void:
	var stun := player.find_child("Stun", true, false) as Ability
	var energy := player.get_node("Energy") as Supply
	for i in 1800:
		if stun.is_ready() and energy.current >= stun.stats.cost:
			return
		await wait(1)


func _stun() -> void:
	await _glove_ready()
	await tap("ability_3")
	await wait(4)


# Durch eine Tür: erst vor die Mitte, dann geradeaus, bis die Figur woanders ist.
func _through(direction: Vector2, room: String, middle: float) -> void:
	for i in 200:
		var off := middle - player.global_position.x
		steer(Vector2(signf(off), 0.0) if absf(off) > 3.0 and i < 40 else direction)
		await wait(1)
		if _room() == room:
			break
	steer(Vector2.ZERO)
	await wait(50)
	ok(_room() == room, "durch die Tür: %s, bei %s" % [_room(), str((player.global_position - _room_at()).round())])


func _room_at() -> Vector2:
	for node in get_tree().get_nodes_in_group("rooms"):
		if (node as Room).contains(player.global_position):
			return (node as Node2D).global_position
	return Vector2.ZERO


func _wait_for_talk(limit := 600) -> Array[StringName]:
	var window := find("DialogWindow")
	for i in limit:
		if bool(window.call("is_open")):
			return await finish_talk()
		await wait(1)
	return []


func _open_chest(path: String, coins: int) -> void:
	var chest := _hall(path)
	var before := count("coin")
	await _go(chest.global_position + Vector2(0, 15), 3.0, 240)
	await face(Vector2.UP)
	await tap("interact")
	await wait(50)
	await gather(chest.global_position, 40.0)
	ok(count("coin") - before == coins, "Truhe %s: %d Münzen" % [path, count("coin") - before])


# --- Davor ------------------------------------------------------------------------------------
func _prepare() -> void:
	var bag := player.get_node("Inventory") as Inventory
	for unlock: StringName in [&"ranged", &"dash", &"melee"]:
		EventBus.unlock_requested.emit(1, unlock)
	bag.add(load("res://data/items/iron_sword.tres"), 1)
	(player.get_node("Equipment") as Equipment).equip(load("res://data/items/iron_sword.tres"))
	EventBus.mission_event.emit(&"fritzi_met", 1)
	await wait(5)
	EventBus.mission_event.emit(&"funke_met", 1)
	bag.add(load("res://data/items/copper_coil.tres"), 6)
	await wait(5)
	EventBus.mission_hand_in_requested.emit(1, &"copper")
	await wait(5)
	EventBus.mission_event.emit(&"yard_still", 1)
	ok(not (find("PackingDoor") as Door).is_on, "vor der Schranke ist auch die Packhalle zu")
	await jump((_place("PorterLeft") + _place("PorterRight")) * 0.5 + Vector2(0, 8))
	await _stun()
	await _wait_for_talk()
	ok((find("GateBarrier") as Door).is_on and (find("PackingDoor") as Door).is_on, "Schranke auf, Hallentor auf")
	ok(not (find("BoilerDoor") as Door).is_on, "das Kesselhaus ist noch zu")


func _enter() -> void:
	await walk(Vector2(816, 306), "in den Fabrikhof", 5.0, true)
	var lines := await _wait_for_talk(900)
	ok(lines == [&"hall", &"mama", &"band", &"stay"] and _state("find_mother") == "active", "Fritzi kommt nach: %s" % str(lines))
	await walk(_place("BoilerDoor") + Vector2(0, 14), "zum Kesselhaus", 4.0, true)
	steer(Vector2.UP)
	await wait(40)
	steer(Vector2.ZERO)
	ok(_room() == "factory_town", "dort kommt man noch nicht hinein")
	await walk(_place("SignBoiler") + Vector2(0, 16), "zum Schild", 4.0)
	await face(Vector2.UP)
	lines = await chat()
	ok(lines == [&"door"], "Schild am Kesselhaus: %s" % str(lines))
	await walk(_place("PackingDoor") + Vector2(0, 14), "zur Packhalle", 3.0, true)
	await _through(Vector2.UP, "packing_hall", _place("PackingDoor").x)
	ok(player.get_tree().get_nodes_in_group("companions").all(func(n: Node) -> bool: return not (n as Node2D).visible or (n as Node2D).global_position.x < 1400.0), "Begleiter warten draussen")
	lines = await _wait_for_talk()
	ok(lines == [&"time", &"stranger", &"stamp"], "die Durchsage kommt von selbst: %s" % str(lines))


# --- Packhalle --------------------------------------------------------------------------------
func _belt_one() -> void:
	var hall := _hall("PackingHall").global_position
	if _has("ganz"):
		# Zu lange stehen bleiben: Retoure.
		await _go(hall + Vector2(262, 398), 3.0)
		await _push(Vector2.UP, func() -> bool: return player.global_position.y < hall.y + 372.0, 240, Vector2.RIGHT)
		var frames := 0
		while player.global_position.distance_to(_place("ReturnsSpot")) > 30.0 and frames < 600:
			await wait(1)
			frames += 1
		ok(frames < 600, "zu lange auf Band 1: Retoure nach %.1f s" % (frames / 60.0))
		await wait(20)
		# Vom Rückgabeband nach oben zu den Fundsachen.
		await _push(Vector2.ZERO, func() -> bool: return player.global_position.x > hall.x + 116.0, 300)
		steer(Vector2.UP)
		await wait(40)
		steer(Vector2.ZERO)
		ok(player.global_position.y < hall.y + 430.0, "bei den Fundsachen: %s" % str((player.global_position - hall).round()))
		await _open_chest("PackingHall/LostAndFound/Chest", 10)
		await _go(hall + Vector2(128, 424), 3.0)
		steer(Vector2.DOWN)
		await wait(20)
		steer(Vector2.ZERO)
		await wait(80)
		ok(player.global_position.x > hall.x + 176.0, "das Band bringt einen zurück in die Halle")
	await _look_around()
	await _cross_belt_one(hall)
	ok(player.global_position.y < hall.y + 350.0, "über Band 1 in die Mitte: %s" % str((player.global_position - hall).round()))
	await _go(_place("Packer") + Vector2(-17, 0), 3.0)
	await face(Vector2.RIGHT)
	var lines := await chat()
	ok(lines.size() == 4, "der Packer: %s" % str(lines))
	lines = await chat()
	ok(lines == [&"nap"], "noch einmal: %s" % str(lines))


func _belt_two() -> void:
	var hall := _hall("PackingHall").global_position
	var belt := _hall("PackingHall/BeltTwo/Belt") as ConveyorBelt
	await _go(hall + Vector2(168, 336), 4.0, 400)
	await _go(hall + Vector2(72, 340), 3.0)
	Input.action_press("sprint")
	steer(Vector2.UP)
	await wait(90)
	steer(Vector2.ZERO)
	Input.action_release("sprint")
	await wait(60)
	ok(player.global_position.y > hall.y + 270.0, "gegen Band 2 kommt niemand an")
	for attempt in 3:
		await _go(hall + Vector2(72, 340), 3.0)
		await _stun()
		if not belt.is_on:
			break
	ok(not belt.is_on, "der Motor steht, das Band auch")
	steer(Vector2.UP)
	for i in 180:
		await wait(1)
		if player.global_position.y < hall.y + 146.0:
			break
	steer(Vector2.ZERO)
	ok(player.global_position.y < hall.y + 150.0, "zu Fuss hinauf: y = %.0f" % (player.global_position.y - hall.y))


func _belt_three() -> void:
	var hall := _hall("PackingHall").global_position
	var stamp := _hall("PackingHall/BeltThree/Stamp") as Press
	await _look_around()
	if _has("ganz"):
		# Einmal oben herum zur Insel mit der Truhe.
		await _go(hall + Vector2(188, 132), 3.0, 400)
		await _ride_round(hall, stamp)
		await _push(Vector2.ZERO, func() -> bool: return player.global_position.y < hall.y + 80.0 and player.global_position.x < hall.x + 296.0, 600)
		steer(Vector2.DOWN)
		await wait(30)
		steer(Vector2.ZERO)
		ok(player.global_position.y > hall.y + 86.0 and player.global_position.y < hall.y + 180.0, "auf der Insel: %s" % str((player.global_position - hall).round()))
		await _open_chest("PackingHall/BeltThree/Chest", 10)
		await _go(hall + Vector2(286, 96), 3.0)
		# Fährt gerade ein Paket vorbei, versucht man es noch einmal.
		await _push(Vector2.UP, func() -> bool: return player.global_position.y < hall.y + 70.0, 300)
		await _pass_stamp(hall, stamp)
	else:
		await _go(hall + Vector2(188, 132), 3.0, 400)
		await _ride_round(hall, stamp)
	await _push(Vector2.ZERO, func() -> bool: return player.global_position.y < hall.y + 138.0 and player.global_position.x > hall.x + 340.0, 600)
	steer(Vector2.RIGHT)
	await wait(40)
	steer(Vector2.ZERO)
	ok(player.global_position.x > hall.x + 380.0, "von Band 3 herunter: %s" % str((player.global_position - hall).round()))


func _ride_round(hall: Vector2, stamp: Press) -> void:
	await _glove_ready()
	steer(Vector2.RIGHT)
	await wait(24)
	steer(Vector2.ZERO)
	await _pass_stamp(hall, stamp)


# Auf dem unteren Band den Stempel anhalten - oder ihn mit Gegenlaufen abpassen.
func _pass_stamp(hall: Vector2, stamp: Press) -> void:
	for i in 900:
		if player.global_position.y > hall.y + 190.0 and player.global_position.x > hall.x + 232.0:
			break
		await wait(1)
	if _has("ohne"):
		# Dagegenlaufen, bis er wieder hochgeht, dann im Sprint darunter durch.
		for i in 600:
			if stamp.phase == Press.Phase.LIFT:
				break
			steer(Vector2.LEFT if player.global_position.x > hall.x + 240.0 else Vector2.ZERO)
			await wait(1)
		Input.action_press("sprint")
		steer(Vector2.RIGHT)
		await wait(30)
		steer(Vector2.ZERO)
		Input.action_release("sprint")
	else:
		# Erst stunnen, wenn er oben ist.
		for i in 600:
			if stamp.phase == Press.Phase.UP:
				break
			steer(Vector2.LEFT if player.global_position.x > hall.x + 240.0 else Vector2.ZERO)
			await wait(1)
		steer(Vector2.ZERO)
		await tap("ability_3")
	for i in 300:
		if player.global_position.x > hall.x + 330.0:
			break
		await wait(1)
	ok(player.global_position.x > hall.x + 320.0, "unter dem Stempel durch: %s" % str((player.global_position - hall).round()))


func _belt_four() -> void:
	var hall := _hall("PackingHall").global_position
	await _look_around()
	await _go(hall + Vector2(424, 136), 3.0, 300)
	await _push(Vector2.RIGHT, func() -> bool: return player.global_position.x > hall.x + 446.0, 240, Vector2.UP)
	for i in 420:
		if _room() == "boiler_house":
			break
		await wait(1)
	await wait(50)
	ok(_room() == "boiler_house", "mit der Kohle ins Kesselhaus: %s, %d Treffer bis hier" % [str((player.global_position - _room_at()).round()), _hits])


# --- Kesselhaus ---------------------------------------------------------------------------------
func _boiler_house() -> void:
	var house := _hall("BoilerHouse").global_position
	if _has("sterben"):
		await _die("BoilerHouse")
	_hits = 0
	await _steam(house)
	if _has("ganz") and not _has("ohne"):
		await _nook(house)
	await _go(house + Vector2(120, 284), 4.0, 600)
	await _go(house + Vector2(236, 272), 4.0, 400)
	await _go(_place("Mother") + Vector2(0, 17), 3.0, 200)
	await face(Vector2.UP)
	var mother := find("Mother") as Npc
	ok(mother.facing.y < -0.9, "Mama schaufelt nach oben")
	var lines := await chat()
	await wait(30)
	ok(lines.size() == 5 and _state("find_mother") == "done" and count("punch_card") == 1 and count("sandwich") == 1, "Fritzis Mama: %s, Karte und Brot dabei" % str(lines))
	ok(_state("director") == "active" and _state("lunch") == "ready", "jetzt der Direktor (%s) und das Brot (%s)" % [_state("director"), _state("lunch")])
	await wait(70)
	ok(mother.facing.y < -0.9, "danach schaufelt sie weiter")
	lines = await chat()
	ok(lines == [&"lever", &"press"], "sie erklärt den Hebel: %s" % str(lines))
	var lever := _hall("BoilerHouse/YardDoor/Lever")
	await _go(house + Vector2(236, 300), 4.0)
	await _go(lever.global_position + Vector2(0, -15), 3.0, 300)
	await face(Vector2.DOWN)
	await tap("interact")
	await wait(30)
	ok((find("BoilerDoor") as Door).is_on and (_hall("BoilerHouse/YardDoor/Gate") as Door).is_on, "der Hebel öffnet Gitter und Hoftor")
	await _go(house + Vector2(148, 322), 3.0)
	await _through(Vector2.DOWN, "factory_town", house.x + 148.0)


func _steam(house: Vector2) -> void:
	for index in 3:
		var vent := _hall("BoilerHouse/SteamWalk/Vent%d" % (index + 1)) as SteamVent
		await _go(vent.global_position + Vector2(24, 30), 3.0, 300)
		await _look_around()
		await _past(vent, vent.global_position + Vector2(-24, 30))
	ok(_hits == 0, "an drei Düsen vorbei ohne Treffer")
	var post := _hall("BoilerHouse/SteamWalk/ChargePost")
	(player.get_node("Energy") as Supply).spend(40.0)
	await _go(post.global_position + Vector2(0, 14), 3.0)
	await face(Vector2.UP)
	await tap("interact")
	await wait(6)
	ok((player.get_node("Energy") as Supply).current >= 99.0, "die Säule lädt auf")
	var steady := _hall("BoilerHouse/SteamWalk/VentSteady") as SteamVent
	await _stun()
	ok(not steady.is_on, "die letzte Düse steht")
	await _go(steady.global_position + Vector2(-34, 34), 4.0, 120)
	ok(_hits == 0 and player.global_position.x < house.x + 84.0, "auch an der letzten vorbei, %d Treffer" % _hits)


func _nook(house: Vector2) -> void:
	var steady := _hall("BoilerHouse/Nook/VentSteady") as SteamVent
	var second := _hall("BoilerHouse/Nook/Vent") as SteamVent
	await _go(house + Vector2(60, 180), 5.0, 300)
	await _go(house + Vector2(120, 300), 5.0, 400)
	await _go(house + Vector2(288, 304), 3.0, 400)
	await _stun()
	ok(not steady.is_on, "ein Blitz hält die Düse vor der Nische an")
	await _go(house + Vector2(333, 304), 3.0, 120)
	await _past(second, house + Vector2(368, 318))
	await _open_chest("BoilerHouse/Nook/Chest", 10)
	await _go(house + Vector2(367, 318), 3.0, 120)
	await _past(second, house + Vector2(333, 304))
	await _stun()
	await _go(house + Vector2(288, 304), 3.0, 120)
	ok(player.global_position.x < house.x + 300.0 and _hits == 0, "und wieder heraus, %d Treffer" % _hits)


# Warten, bis die Düse Pause macht, dann vorbei.
func _past(vent: SteamVent, goal: Vector2) -> void:
	for i in 600:
		if vent.phase != SteamVent.Phase.REST:
			break
		await wait(1)
	for i in 600:
		if vent.phase == SteamVent.Phase.REST:
			break
		await wait(1)
	await wait(6)
	await _go(goal, 3.0, 70)


func _die(room: String) -> void:
	var before := count("coin")
	(player.get_node("Health") as Health).apply_damage(1000.0)
	await wait(60 * 5)
	refresh()
	_watch_life()
	ok(is_instance_valid(player) and count("coin") == before, "gestorben in %s und erwacht in %s bei %s" % [room, _room(), str(player.global_position.round())])
	if _room() == "factory_town" and room == "BoilerHouse":
		# Der letzte Anker lag draussen: den ganzen Weg noch einmal.
		await walk(_place("PackingDoor") + Vector2(0, 14), "wieder zur Packhalle", 3.0, true)
		await _through(Vector2.UP, "packing_hall", _place("PackingDoor").x)
		await wait(60)
		await finish_talk()
	if _room() == "packing_hall" and room == "BoilerHouse":
		await _cross_belt_one(_hall("PackingHall").global_position)
		await _belt_two()
		await _belt_three()
		await _belt_four()


# Vorn aufsteigen, mitfahren, hinten hinunter. Steht ein Paket im Weg, eben kurz drücken.
func _cross_belt_one(hall: Vector2) -> void:
	for attempt in 3:
		await _go(hall + Vector2(250, 400), 3.0)
		await _push(Vector2.UP, func() -> bool: return player.global_position.y < hall.y + 370.0, 120, Vector2.RIGHT)
		await _push(Vector2.ZERO, func() -> bool: return player.global_position.x > hall.x + 314.0)
		await _push(Vector2.UP, func() -> bool: return player.global_position.y < hall.y + 336.0, 60, Vector2.LEFT)
		if player.global_position.y < hall.y + 345.0:
			return
		# Verpasst: Dann geht es als Retoure von vorn los.
		await _push(Vector2.ZERO, func() -> bool: return player.global_position.x > hall.x + 186.0 and player.global_position.y > hall.y + 430.0, 600)


# --- Hof ------------------------------------------------------------------------------------------
func _yard() -> void:
	if _has("ganz"):
		await walk(_place("Fritzi") + Vector2(0, 17), "zu Fritzi", 4.0, true)
		var coins := count("coin")
		var lines := await chat([1])
		await wait(20)
		ok(_state("lunch") == "done" and count("sandwich") == 0 and count("coin") - coins == 8, "das Brot ist da, Zeitungsgeld %d: %s" % [count("coin") - coins, str(lines)])
		lines = await chat()
		ok(lines == [&"boss", &"press"], "danach: %s" % str(lines))
	await walk(_place("PackingDoor") + Vector2(0, 14), "wieder zur Packhalle", 3.0, true)
	await _through(Vector2.UP, "packing_hall", _place("PackingDoor").x)
	await wait(30)
	ok(not bool(find("DialogWindow").call("is_open")), "die Durchsage kommt nur einmal")


# --- Presswerk ---------------------------------------------------------------------------------------
func _press_hall() -> void:
	var hall := _hall("PackingHall").global_position
	var door := _hall("PackingHall/PressDoor/Door") as Door
	var clock := _hall("PackingHall/PressDoor/TimeClock") as Deposit
	await _go(hall + Vector2(400, 430), 4.0, 400)
	await _go(clock.global_position + Vector2(0, 12), 3.0)
	await face(Vector2.UP)
	ok(not door.is_on, "das Rolltor ist zu")
	await tap("interact")
	await wait(50)
	ok(clock.is_on and door.is_on and count("punch_card") == 0, "gestempelt, das Rolltor geht auf")
	await _go(door.global_position + Vector2(0, 14), 3.0)
	await _through(Vector2.UP, "press_hall", door.global_position.x)
	var lines := await _wait_for_talk()
	ok(lines == [&"who", &"robots"], "der Direktor merkt es: %s" % str(lines))
	var press_hall := _hall("PressHall").global_position
	if _has("sterben"):
		await _die("PressHall")
		if _room() != "press_hall":
			await walk(_place("PackingDoor") + Vector2(0, 14), "wieder zur Packhalle", 3.0, true) if _room() == "factory_town" else await wait(1)
			if _room() == "factory_town":
				await _through(Vector2.UP, "packing_hall", _place("PackingDoor").x)
			await _go(hall + Vector2(400, 430), 4.0, 400)
			await _go(door.global_position + Vector2(0, 14), 3.0) if is_instance_valid(door) else await wait(1)
			door = _hall("PackingHall/PressDoor/Door") as Door
			ok(door.is_on, "das Rolltor ist noch offen")
			await _go(door.global_position + Vector2(0, 14), 3.0)
			await _through(Vector2.UP, "press_hall", door.global_position.x)
	_hits = 0
	for index in 3:
		var press := _hall("PressHall/PressWalk/Press%d" % (index + 1)) as Press
		await _go(press.global_position + Vector2(-35, 2), 2.0, 300)
		await _look_around()
		while press.phase != Press.Phase.LIFT:
			await wait(1)
		await wait(8)
		Input.action_press("sprint")
		await _go(press.global_position + Vector2(35, 2), 3.0, 120)
		Input.action_release("sprint")
	ok(_hits == 0, "an drei Pressen vorbei, %d Treffer" % _hits)
	await _robots(press_hall)
	await _belt_five(press_hall)
	await _time_lock(press_hall)


func _robots(at: Vector2) -> void:
	_heal()
	_hits = 0
	var before := _life()
	if _has("ganz"):
		for index: String in ["WatchRobotA", "WatchRobotB"]:
			var robot := _hall("PressHall/Yard/" + index) as Enemy
			var frames := 0
			while is_instance_valid(robot) and not robot.is_dead and frames < 60 * 40:
				var gap := robot.global_position.distance_to(player.global_position)
				if gap > 26.0:
					steer((robot.global_position - player.global_position).normalized())
					await wait(4)
					frames += 4
				else:
					steer(Vector2.ZERO)
					await strike(robot.global_position)
					frames += 27
			steer(Vector2.ZERO)
			ok(not is_instance_valid(robot) or robot.is_dead, "%s besiegt nach %.0f s, Leben %d" % [index, frames / 60.0, roundi(_life())])
			await wait(30)
			await gather(player.global_position, 60.0)
	else:
		Input.action_press("sprint")
		await _go(at + Vector2(368, 200), 4.0, 300)
		await _go(at + Vector2(420, 150), 6.0, 300)
		Input.action_release("sprint")
	ok(_life() > 0.0, "das Lager kostet %d Leben, %d Treffer" % [roundi(before - _life()), _hits])
	if _has("ganz"):
		await _go(at + Vector2(500, 146), 5.0, 400)
		await _go(at + Vector2(536, 128), 4.0, 200)
		await _go(at + Vector2(536, 74), 4.0, 200)
		await _go(at + Vector2(450, 80), 4.0, 300)
		await _open_chest("PressHall/BeltFive/Chest", 10)
		await _go(at + Vector2(536, 74), 4.0, 300)
		await _go(at + Vector2(536, 140), 4.0, 200)
	await _go(at + Vector2(490, 142), 3.0, 500)


func _belt_five(at: Vector2) -> void:
	_heal()
	_hits = 0
	steer(Vector2.UP)
	await wait(26)
	steer(Vector2.ZERO)
	for index in 3:
		var press := _hall("PressHall/BeltFive/Press%d" % (index + 1)) as Press
		# Bis kurz davor tragen lassen, dann gegen das Band laufen, bis sie wieder hochgeht.
		var frames := 0
		while player.global_position.x > press.global_position.x + 40.0 and frames < 900:
			await wait(1)
			frames += 1
		while press.phase != Press.Phase.LIFT and frames < 1800:
			steer(Vector2.RIGHT if player.global_position.x < press.global_position.x + 38.0 else Vector2.ZERO)
			await wait(1)
			frames += 1
		steer(Vector2.ZERO)
		await wait(4)
		Input.action_press("sprint")
		steer(Vector2.LEFT)
		await wait(30)
		steer(Vector2.ZERO)
		Input.action_release("sprint")
	for i in 300:
		if player.global_position.x < at.x + 134.0:
			break
		await wait(1)
	ok(player.global_position.x < at.x + 140.0 and _hits == 0, "auf Band 5 unter drei Pressen durch, %d Treffer: %s" % [_hits, str((player.global_position - at).round())])


func _time_lock(at: Vector2) -> void:
	var lock := _hall("PressHall/Anteroom/TimeLock") as TimeLock
	var door := _hall("PressHall/Anteroom/OfficeDoor") as Door
	await _go(at + Vector2(40, 74), 4.0)
	ok(not lock.is_on and not door.is_on, "das Zeitschloss am Büro ist zu")
	await _hit_six(lock)
	await wait(30)
	ok(lock.is_on and door.is_on and _state("director") == "active", "Punkt sechs: Die Tür geht auf")
	await _go(at + Vector2(96, 68), 3.0)
	await _through(Vector2.UP, "office", door.global_position.x)


# Ein Mensch drückt mit etwas Versatz; daneben heisst: noch einmal.
func _hit_six(lock: TimeLock) -> void:
	for attempt in 6:
		if lock.is_on:
			break
		await _glove_ready()
		while lock.is_right():
			await wait(1)
		while not lock.is_right():
			await wait(1)
		if _has("mensch"):
			await wait(randi_range(2, 16))
		await tap("ability_3")
		await wait(8)
	print("         Zeitschloss: %d Mal daneben" % lock.misses)


# --- Büro -----------------------------------------------------------------------------------------------
func _office() -> void:
	var office := _hall("Office").global_position
	var safe := _hall("Office/Safe") as Door
	var lock := _hall("Office/SafeLock") as TimeLock
	await _go(office + Vector2(80, 160), 4.0, 300)
	await _go(_place("Director") + Vector2(0, 17), 3.0)
	await face(Vector2.UP)
	var focus := [0]
	var count_focus := func(_id: int, _point: Vector2, is_on: bool) -> void: focus[0] += 1 if is_on else 0
	EventBus.camera_focus_changed.connect(count_focus)
	var lines := await chat()
	EventBus.camera_focus_changed.disconnect(count_focus)
	await wait(20)
	ok(lines.size() == 6 and _state("director") == "done" and _state("tower_key") == "active", "der Direktor: %s" % str(lines))
	ok(focus[0] == 1, "dabei blickt die Kamera zum Fenster")
	lines = await chat()
	ok(lines == [&"ticks", &"six", &"door"], "danach: %s" % str(lines))
	await _go(office + Vector2(150, 150), 5.0, 300)
	await _go(office + Vector2(208, 76), 4.0, 300)
	ok(not safe.is_on, "der Tresor ist zu")
	await _hit_six(lock)
	await wait(60)
	ok(lock.is_on and safe.is_on, "der Tresor ist offen")
	await _go(office + Vector2(222, 112), 4.0, 200)
	await gather(safe.global_position, 70.0)
	await wait(20)
	for node in level.find_children("*", "Pickup", true, false):
		if (node as Node2D).global_position.distance_to(office) < 400.0:
			print("         liegt noch da: %s bei %s, Figur bei %s" % [(node as Pickup).item.id, str(((node as Node2D).global_position - office).round()), str((player.global_position - office).round())])
	ok(count("tower_key") == 1 and _state("tower_key") == "done", "der Turmschlüssel ist da")
	await _go(office + Vector2(150, 150), 5.0, 300)
	await _go(office + Vector2(80, 160), 4.0, 300)
	await _go(_place("Director") + Vector2(0, 17), 3.0)
	await face(Vector2.UP)
	lines = await chat()
	ok(lines == [&"open", &"go"], "der Direktor staunt: %s" % str(lines))
	await _go(office + Vector2(152, 180), 3.0, 300)
	await _through(Vector2.DOWN, "press_hall", office.x + 152.0)


func _way_out() -> void:
	var at := _hall("PressHall").global_position
	var gate := _hall("PressHall/Anteroom/ShortcutGate") as Door
	var lever := _hall("PressHall/Anteroom/Lever")
	await _go(lever.global_position + Vector2(0, -15), 3.0, 300)
	await face(Vector2.DOWN)
	await tap("interact")
	await wait(20)
	ok(gate.is_on, "der Hebel öffnet die Abkürzung")
	await _go(at + Vector2(38, 116), 3.0)
	await _go(at + Vector2(36, 196), 3.0)
	await _go(at + Vector2(64, 206), 3.0)
	await _through(Vector2.DOWN, "packing_hall", at.x + 64.0)
	var hall := _hall("PackingHall").global_position
	await _go(hall + Vector2(430, 474), 4.0)
	await _go(hall + Vector2(264, 478), 4.0, 400)
	await _through(Vector2.DOWN, "factory_town", hall.x + 264.0)
	await walk(_place("Fritzi") + Vector2(0, 17), "zu Fritzi", 4.0, true)
	var lines := await chat()
	ok(lines == [&"key", &"squeak"] or lines == [&"found", &"bread", &"eat"], "Fritzi zum Schluss: %s" % str(lines))


# Die Zeitkapsel fragt nach: Der Uhrturm fehlt noch.
func _capsule_waits() -> void:
	await walk(_place("TimeCapsule") + Vector2(-16, 14), "zurück zur Zeitkapsel", 6.0, true, 60.0)
	await face(Vector2.UP)
	await tap("interact")
	await wait(20)
	var window := find("DialogWindow")
	var line := window.get("_line") as DialogLine
	ok(bool(window.call("is_open")) and line != null and line.text.contains("Pflichtmissionen") and not line.text.contains("Zurück"), "die Kapsel wartet noch auf den Uhrturm: %s" % (line.text if line != null else "-"))
	print("         gespielt %.0f s" % seconds())
