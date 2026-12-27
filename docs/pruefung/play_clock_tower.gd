extends "res://docs/pruefung/play_factory.gd"
## Spielt den Uhrturm einmal mit echten Tasten durch (L4c): hinauf über Zahnräder und Pendel, der
## Kampf gegen den Taktgeber, mit den Mäusen zu Frau Funke, Feierabend, zurück zur Zeitkapsel. Was
## davor geschieht, spielen play_city.gd und play_factory.gd; hier ist es erledigt.
## In der Testkammer spielt es nur den Kampf auf dem Zifferblatt.
## Angaben:
##   ganz    dazu die Truhe auf der Insel, der Aufzug und die geheime Eiche
##   sterben in der zweiten Runde des Kampfs einmal sterben, danach geht es am Zeitanker weiter
##   langsam reagiert im Kampf spät, wie jemand, der es zum ersten Mal sieht
## Szene: levels/industrial_age/industrial_age.tscn oder levels/test_chamber/test_chamber.tscn

var _lost := 0.0
var _stuns := 0
var _dashes := 0
var _by_hand := 0
var _way_cost := 0.0


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	if find("ClockworkPractice") != null:
		await _practice()
		return
	avoid_enemies = true
	await _prepare()
	await _until_key()
	_watch_life()
	await _tower_door()
	await _climb()
	if _room() != "master_clock":
		ok(false, "nicht bei der Mutteruhr - der Rest entfällt")
		return
	await _top()
	if not (_hall("MasterClock/TimekeeperFight") as TimekeeperFight).is_done:
		return
	await _way_down()
	await _spark_yard()
	await _closing_time()
	await _afterwards()


func _watch_life() -> void:
	var health := player.get_node("Health") as Health
	_last = health.current
	health.changed.connect(func(current: float, _maximum: float) -> void:
		if current < _last:
			_hits += 1
			_lost += _last - current
			_by_hand += 1 if is_equal_approx(_last - current, 10.0) else 0
		_last = current)


func _equip() -> void:
	for unlock: StringName in [&"ranged", &"dash", &"melee", &"stun"]:
		EventBus.unlock_requested.emit(1, unlock)
	(player.get_node("Inventory") as Inventory).add(load("res://data/items/iron_sword.tres"), 1)
	(player.get_node("Equipment") as Equipment).equip(load("res://data/items/iron_sword.tres"))


# --- Davor ------------------------------------------------------------------------------------------------

# Vom Fabrikhof bis zum Turmschlüssel, nur gemeldet statt gespielt.
func _until_key() -> void:
	await walk(Vector2(816, 306), "in den Fabrikhof", 5.0, true)
	await _wait_for_talk(900)
	for event: StringName in [&"packing_entered", &"boiler_reached", &"mother_met", &"press_hall_open", &"office_open", &"director_met", &"safe_open"]:
		EventBus.mission_event.emit(event, 1)
		await wait(8)
	(player.get_node("Inventory") as Inventory).add(load("res://data/items/tower_key.tres"), 1)
	await wait(20)
	ok(_state("tower_key") == "done" and _state("clock_tower") == "active", "der Schlüssel ist da, der Uhrturm wartet (%s)" % _state("clock_tower"))
	ok(not _is_capsule_ready(), "die Kapsel fliegt noch nicht ab")
	(player.get_node("Energy") as Supply).add(200.0)


# Sind alle Pflichtmissionen erfüllt?
func _is_capsule_ready() -> bool:
	for mission: String in ["clock_tower", "mice"]:
		if _state(mission) != "done":
			return false
	return true


# --- Turm --------------------------------------------------------------------------------------------------
func _tower_door() -> void:
	var door := find("TowerDoor") as Door
	await walk(door.global_position + Vector2(0, 14), "zum Uhrturm", 3.0, true)
	steer(Vector2.UP)
	await wait(30)
	steer(Vector2.ZERO)
	ok(_room() == "factory_town" and not door.is_on, "die Turmtür ist zu")
	await _go(door.global_position + Vector2(0, 13), 2.0)
	await face(Vector2.UP)
	await tap("interact")
	await wait(50)
	ok(door.is_on and count("tower_key") == 0, "der Schlüssel passt, die Tür geht auf")
	await _through(Vector2.UP, "clock_tower", door.global_position.x)


# Auf einem Rad oder Boden auf einen Punkt zu; liefert, ob es ohne Sturz ging.
func _step_to(at: Vector2, point: Vector2, near := 4.0, frames := 420) -> bool:
	var before := _life()
	for i in frames:
		var way := at + point - (player.global_position + Pit.FEET)
		if way.length() <= near:
			break
		steer(way.normalized())
		await wait(1)
	steer(Vector2.ZERO)
	return _life() >= before and (at + point).distance_to(player.global_position + Pit.FEET) <= near + 2.0


# Vor einem Pendel warten, bis es gerade umkehrt und zurückkommt, dann durch.
func _past_pendulum(pendulum: Pendulum, at: Vector2, goal: Vector2) -> void:
	var gap := pendulum.settings.reach * 0.42
	for i in 600:
		if absf(pendulum.get_offset()) < gap * 0.5:
			break
		await wait(1)
	for i in 600:
		if absf(pendulum.get_offset()) >= gap:
			break
		await wait(1)
	await _step_to(at, goal, 3.0, 90)


func _climb() -> void:
	var at := _hall("ClockTower").global_position
	_hits = 0
	var start := seconds()
	await _look_around()
	if _has("ganz"):
		await _go(_place("SignTower") + Vector2(0, 16), 3.0)
		await face(Vector2.UP)
		var text := await chat()
		ok(text.size() == 2, "Schild am Eingang: %s" % str(text))
	ok(await _step_to(at, Vector2(168, 586)), "auf der Zunge vor dem grossen Rad")
	ok(await _step_to(at, Vector2(204, 550)) and await _step_to(at, Vector2(224, 546)), "das grosse Rad trägt hinüber")
	await _step_to(at, Vector2(253, 500))
	await _step_to(at, Vector2(253, 474))
	await _past_pendulum(_hall("ClockTower/Pendulums/PendulumA") as Pendulum, at, Vector2(253, 416))
	ok(_hits == 0 and player.global_position.y < at.y + 426.0, "am ersten Pendel vorbei, %d Treffer" % _hits)
	await _step_to(at, Vector2(290, 380))
	var post := _hall("ClockTower/ChargePost")
	(player.get_node("Energy") as Supply).spend(30.0)
	await _go(post.global_position + Vector2(0, 14), 3.0)
	await face(Vector2.UP)
	await tap("interact")
	await wait(8)
	ok((player.get_node("Energy") as Supply).current >= 99.0, "die Ladesäule lädt auf")
	await _step_to(at, Vector2(236, 370))
	ok(await _step_to(at, Vector2(196, 372)) and await _step_to(at, Vector2(142, 352)) and await _step_to(at, Vector2(92, 370)) and await _step_to(at, Vector2(44, 366)), "über die drei Räder")
	if _has("ganz"):
		await _island(at)
	await _step_to(at, Vector2(30, 340))
	await _step_to(at, Vector2(65, 318))
	await _step_to(at, Vector2(65, 297))
	await _past_pendulum(_hall("ClockTower/Pendulums/PendulumB") as Pendulum, at, Vector2(65, 243))
	await _past_pendulum(_hall("ClockTower/Pendulums/PendulumC") as Pendulum, at, Vector2(65, 186))
	await _step_to(at, Vector2(90, 150))
	ok(_hits == 0 and player.global_position.y < at.y + 172.0, "oben auf dem Absatz, %d Treffer, %.0f s für den Aufstieg" % [_hits, seconds() - start])
	if _has("ganz"):
		await _go(_place("Pigeon") + Vector2(0, 14), 3.0, 200)
		await face(Vector2.UP)
		var lines := await chat()
		ok(lines == [&"dots", &"coo"], "die Taube: %s" % str(lines))
		await _go(_place("TinySign") + Vector2(0, 13), 3.0, 300)
		await face(Vector2.UP)
		lines = await chat()
		ok(lines == [&"size", &"quiet"], "das winzige Schild: %s" % str(lines))
	var anchor := _hall("ClockTower/TimeAnchor")
	await _go(anchor.global_position + Vector2(0, 14), 3.0, 300)
	await face(Vector2.UP)
	await tap("interact")
	await wait(60)
	await _go(at + Vector2(168, 84), 3.0, 300)
	await _through(Vector2.UP, "master_clock", at.x + 168.0)


# Die Insel mit der Truhe: nur mit dem Dash.
func _island(at: Vector2) -> void:
	var before := _life()
	await _step_to(at, Vector2(40, 320))
	await _step_to(at, Vector2(72, 309), 2.0)
	await wait(30)
	steer(Vector2.RIGHT)
	await wait(1)
	await tap("dash")
	await wait(12)
	steer(Vector2.ZERO)
	await wait(10)
	ok(_life() == before and player.global_position.x > at.x + 118.0, "mit dem Dash auf die Insel: %s" % str((player.global_position - at).round()))
	var coins := count("coin")
	await _go(at + Vector2(142, 303), 2.0, 60)
	await face(Vector2.UP)
	await tap("interact")
	await wait(60)
	await gather(at + Vector2(142, 298), 40.0)
	ok(count("coin") - coins == 10 and _life() == before, "Truhe auf der Insel: %d Münzen" % (count("coin") - coins))
	await _step_to(at, Vector2(130, 308), 2.0, 120)
	await wait(60)
	steer(Vector2.LEFT)
	await wait(1)
	await tap("dash")
	await wait(12)
	steer(Vector2.ZERO)
	await wait(20)
	ok(_life() == before and player.global_position.x < at.x + 80.0, "und wieder zurück: %s" % str((player.global_position - at).round()))


func _top() -> void:
	var fight := _hall("MasterClock/TimekeeperFight") as TimekeeperFight
	ok(_state("clock_tower") == "active", "oben bei der Mutteruhr")
	await _go(_place("ClockDial") + Vector2(0, 118), 3.0, 200)
	if _has("sterben"):
		await _fight(fight, 1)
		ok(fight.round_index == 1, "die erste Runde ist gewonnen")
		(player.get_node("Health") as Health).apply_damage(1000.0)
		fight = await _back_up()
	# Verlieren kann jeder: Dann geht es am Zeitanker weiter, mit der Runde, in der man war.
	for attempt in 3:
		await _fight(fight, -1, attempt < 2)
		if fight.is_done or attempt == 2:
			break
		fight = await _back_up()
	await wait(30)
	if not fight.is_done:
		return
	ok(_state("clock_tower") == "done" and _state("mice") == "active" and count("pocket_watch") == 1, "Mission geschafft, Taschenuhr dabei, jetzt der Umzug (%s)" % _state("mice"))
	ok((find("MouseFamily") as MouseFamily).is_following(), "die Mäuse laufen hinterher")
	if _has("ganz"):
		await _go(fight.timekeeper.global_position + Vector2(0, 14), 3.0, 200)
		await face(Vector2.UP)
		var lines := await chat()
		ok(lines == [&"run", &"gear"], "der Kuckuck treibt an: %s" % str(lines))


# Nach dem Tod: am Zeitanker aufwachen und wieder hinauf, die Runden zählen weiter.
func _back_up() -> TimekeeperFight:
	var won := (_hall("MasterClock/TimekeeperFight") as TimekeeperFight).round_index
	await wait(60 * 5)
	refresh()
	_watch_life()
	var fight := _hall("MasterClock/TimekeeperFight") as TimekeeperFight
	var at := _hall("ClockTower").global_position
	var health := player.get_node("Health") as Health
	ok(_room() == "clock_tower" and fight.round_index == won and health.current >= health.get_maximum(), "gestorben und am Zeitanker vor der Treppe erwacht, weiter mit Runde %d" % (fight.round_index + 1))
	await _go(at + Vector2(168, 84), 3.0, 300)
	await _through(Vector2.UP, "master_clock", at.x + 168.0)
	await _go(_place("ClockDial") + Vector2(0, 118), 3.0, 200)
	return fight


func _way_down() -> void:
	var at := _hall("ClockTower").global_position
	var family := find("MouseFamily") as MouseFamily
	var dial := _place("ClockDial")
	await _go(dial + Vector2(0, 60), 4.0, 300)
	await _go(dial + Vector2(0, 118), 4.0, 300)
	await _through(Vector2.DOWN, "clock_tower", dial.x)
	await _go(at + Vector2(200, 110), 4.0, 300)
	ok(family.is_following(), "durch die Tür: noch %d Mäuse zu sehen, sie kommen einzeln nach" % family.count_visible())
	var lever := _hall("ClockTower/Lift/Lever")
	await _go(lever.global_position + Vector2(0, 16), 3.0, 300)
	await face(Vector2.UP)
	await tap("interact")
	await wait(30)
	ok((_hall("ClockTower/Lift/Top") as Door).is_on and (_hall("ClockTower/Lift/Bottom") as Door).is_on, "der Hebel öffnet beide Gitter")
	await _go(at + Vector2(294, 122), 3.0, 200)
	steer(Vector2.UP)
	for i in 90:
		await wait(1)
		if player.global_position.y > at.y + 500.0:
			break
	steer(Vector2.ZERO)
	await wait(50)
	ok(player.global_position.y > at.y + 600.0, "der Aufzug bringt einen nach unten: %s" % str((player.global_position - at).round()))
	await _go(at + Vector2(168, 690), 4.0, 300)
	await _through(Vector2.DOWN, "factory_town", at.x + 168.0)


func _spark_yard() -> void:
	var family := find("MouseFamily") as MouseFamily
	if _has("ganz"):
		await walk(_place("Fritzi") + Vector2(0, 17), "zu Fritzi", 4.0, true)
		var lines := await chat()
		if lines.size() > 0 and lines[0] == &"found":
			# Erst das Brot von Mama, falls es noch in der Tasche steckt.
			lines = await chat()
		ok(lines == [&"mice", &"tram"], "Fritzi staunt: %s" % str(lines))
	await walk(_place("SparkLady") + Vector2(0, 17), "zu Frau Funke", 4.0, true, 60.0)
	await wait(40)
	ok(family.count_visible() == 7, "alle %d Mäuse sind mitgekommen" % family.count_visible())
	await face(Vector2.UP)
	var said := await chat()
	ok(said == [&"guests", &"town", &"home", &"rule"], "Frau Funke: %s" % str(said))


# --- Feierabend ------------------------------------------------------------------------------------------------
func _closing_time() -> void:
	var family := find("MouseFamily") as MouseFamily
	var closing := find("ClosingTime") as ClosingTime
	for i in 600:
		if family.mode == MouseFamily.Mode.HIDDEN:
			break
		await wait(1)
	ok(family.mode == MouseFamily.Mode.HIDDEN, "alle Mäuse sind eingezogen")
	var steps: Array[String] = []
	var note := func(step: ClosingTime.Step) -> void: steps.append("%s %.0f s" % [ClosingTime.STEP_NAMES[step], seconds()])
	closing.step_changed.connect(note)
	var gongs := [0]
	var hear := func() -> void: gongs[0] += 1
	closing.struck.connect(hear)
	var start := seconds()
	for i in 60 * 40:
		if closing.step == ClosingTime.Step.DONE:
			break
		if i == 200:
			var here := player.global_position
			steer(Vector2.RIGHT)
			await wait(20)
			steer(Vector2.ZERO)
			ok(player.global_position.distance_to(here) < 0.5, "solange nimmt die Figur keine Eingaben an")
		await wait(1)
	closing.struck.disconnect(hear)
	closing.step_changed.disconnect(note)
	ok(closing.step == ClosingTime.Step.DONE and gongs[0] == 6, "sechs Schläge, die Szene dauert %.0f s: %s" % [seconds() - start, ", ".join(steps)])
	await wait(30)
	ok(_state("mice") == "done" and _is_capsule_ready(), "Feierabend: alle Pflichtmissionen sind erfüllt")
	steer(Vector2.RIGHT)
	var from := player.global_position
	await wait(20)
	steer(Vector2.ZERO)
	ok(player.global_position.distance_to(from) > 10.0, "danach gehört die Figur wieder dem Spieler")
	ok(find("Cast").get_child_count() == 0, "niemand aus der Szene bleibt übrig")


func _afterwards() -> void:
	var there := func(node_name: String) -> bool: return (find(node_name) as Node2D).is_visible_in_tree()
	ok(bool(there.call("MotherCity")) and bool(there.call("DirectorCity")) and bool(there.call("TimekeeperBench")) and bool(there.call("TramMice")), "Mama, der Direktor, der Taktgeber und die Mäuse sind in der Stadt")
	ok(not (level.get_node("BoilerHouse/Furnace/Mother") as Node2D).visible and not (level.get_node("Office/Director") as Node2D).visible and not (level.get_node("MasterClock/Timekeeper") as Node2D).visible, "in Fabrik und Turm steht keiner mehr von ihnen")
	ok(not (level.get_node("City/Factory/ChimneyA/ChimneySmoke") as Node2D).visible, "kein Schornstein raucht mehr")
	for node in get_tree().get_nodes_in_group(TownClock.GROUP):
		var clock := node as TownClock
		if clock.minutes < 1080.0 or clock.minutes > 1090.0:
			ok(false, "Uhr %s zeigt %.0f" % [clock.get_path(), clock.minutes])
	if _has("ganz"):
		for talk: Array in [["SparkLady", &"job"], ["TimekeeperBench", &"sit"], ["Detective", &"case"], ["Baker", &"out"], ["MotherCity", &"rest"], ["Fritzi", &"six"], ["DirectorCity", &"close"], ["Conductor", &"go"]]:
			var who := find(talk[0]) as Node2D
			await walk(who.global_position + Vector2(0, 17), "zu %s" % talk[0], 4.0, true, 60.0)
			await face(Vector2.UP)
			var lines := await chat()
			ok(not lines.is_empty() and lines[0] == talk[1], "%s: %s" % [talk[0], str(lines)])
	await walk(_place("TimeCapsule") + Vector2(-16, 14), "zurück zur Zeitkapsel", 6.0, true, 60.0)
	await face(Vector2.UP)
	await tap("interact")
	await wait(20)
	var window := find("DialogWindow")
	var line := window.get("_line") as DialogLine
	ok(bool(window.call("is_open")) and line != null and line.text.contains("Zurück"), "die Kapsel ist bereit: %s" % (line.text if line != null else "-"))
	print("         gespielt %.0f s" % seconds())


# --- Testkammer -----------------------------------------------------------------------------------------
func _practice() -> void:
	_equip()
	var hall := find("ClockworkPractice") as Node2D
	await jump(hall.global_position + Vector2(560, 380))
	_watch_life()
	var fight := hall.get_node("TimekeeperFight") as TimekeeperFight
	var family := find("MouseFamily") as MouseFamily
	await _fight(fight)
	ok(fight.is_done and family.is_following(), "Freunde, die Mäuse kommen mit")
	await walk(hall.global_position + Vector2(560, 380), "mit den Mäusen hinaus", 4.0)
	await wait(60)
	ok(family.count_visible() == 7, "%d Mäuse laufen mit" % family.count_visible())


# --- Kampf ------------------------------------------------------------------------------------------------

# Vom ersten Schritt auf das Zifferblatt, bis die Mäuse mitkommen - oder nur bis diese Runde, ab 0
# gezählt, beginnt. Mit `may_lose` ist eine Niederlage kein Fehler, sondern steht nur im Bericht.
func _fight(fight: TimekeeperFight, until := -1, may_lose := false) -> void:
	var timekeeper := fight.timekeeper
	var start := seconds()
	var lines: Array[String] = []
	var rounds: Array[String] = []
	var said := func(text: String) -> void: lines.append(text)
	_hits = 0
	_lost = 0.0
	_stuns = 0
	_dashes = 0
	_by_hand = 0
	steer(Vector2.UP)
	for i in 200:
		if fight.step != TimekeeperFight.Step.WAITING:
			break
		await wait(1)
	steer(Vector2.ZERO)
	var last_round := -1
	var began := seconds()
	for guard in 60 * 400:
		if fight.step == TimekeeperFight.Step.DONE or not is_instance_valid(player) or player.get("is_dead") == true:
			break
		if until >= 0 and fight.round_index >= until and fight.step == TimekeeperFight.Step.FIGHT:
			return
		if bool(find("DialogWindow").call("is_open")):
			steer(Vector2.ZERO)
			await wait(20)
			for line in await finish_talk():
				said.call(String(line))
			continue
		if fight.step != TimekeeperFight.Step.FIGHT:
			steer(Vector2.ZERO)
			await wait(1)
			continue
		if fight.round_index != last_round:
			if last_round >= 0:
				rounds.append("%.0f s" % (seconds() - began))
			last_round = fight.round_index
			began = seconds()
		await _duel(timekeeper)
	steer(Vector2.ZERO)
	ok(fight.is_done or may_lose, "%s: der Kampf dauert %.0f s bis Runde %d, %d Blitze, %d Dashs, %d Treffer eingesteckt (%d vom Zeiger), %d Leben verloren" % ["gewonnen" if fight.is_done else "verloren", seconds() - start, fight.round_index + 1, _stuns, _dashes, _hits, _by_hand, roundi(_lost)])
	print("         gesprochen: ", ", ".join(lines), " · Runden: ", ", ".join(rounds))


# Eine Entscheidung und ein paar Bilder in diese Richtung: weg vom Licht und vom Zeiger, und wenn
# der Handschuh bereit ist, hin zu ihm; steht seine Tür offen, zuschlagen.
func _duel(timekeeper: Timekeeper) -> void:
	var stun := player.find_child("Stun", true, false) as Ability
	var energy := player.get_node("Energy") as Supply
	var center := timekeeper.global_position
	var me := player.global_position
	if timekeeper.is_open():
		if timekeeper.still_left() < 0.3:
			steer((me - center).normalized())
			await wait(6)
			return
		var spot := center + Vector2(0, 12)
		if me.distance_to(spot) > 5.0:
			steer((spot - me).normalized())
			await wait(3)
			return
		steer(Vector2.ZERO)
		await strike(center + Vector2(0, -10))
		return
	# Der Zeiger ist gleich da: mit dem Dash hindurch, ihm entgegen.
	var dash := player.get_node("Dash") as Dash
	var feet := me + Pit.FEET
	for hand: ClockHand in [timekeeper.minute_hand, timekeeper.hour_hand]:
		if not hand.is_sweeping() or not dash.is_ready():
			continue
		if _is_under(hand, timekeeper.dial, feet, 0.12) or _is_under(hand, timekeeper.dial, feet, 0.2):
			var along := hand.get_direction().orthogonal() * (-1.0 if hand.get_speed() > 0.0 else 1.0)
			var goes := -along.normalized()
			var after := timekeeper.dial.to_plane(feet + goes * 64.0)
			if after.length() > 0.95:
				goes = (goes + (center - me).normalized() * 0.8).normalized()
			steer(goes)
			await wait(1)
			await tap("dash")
			_dashes += 1
			await wait(8)
			return
	var is_ready := stun.is_ready() and energy.current >= stun.stats.cost
	if is_ready and me.distance_to(center + Vector2(0, -8)) < 44.0:
		steer(Vector2.ZERO)
		_stuns += 1
		await tap("ability_3")
		await wait(3)
		return
	var goal := center + Vector2(0, 26) if is_ready else center + Vector2(0, 52)
	# Mensch: Er schaut erst, dann läuft er - und sprintet nur, wenn Gehen nicht mehr reicht.
	var way := _best_way(timekeeper, goal, 80.0)
	if _way_cost >= 400.0:
		var walking := _way_cost
		var fast := _best_way(timekeeper, goal, 130.0)
		if _way_cost < walking:
			way = fast
			Input.action_press("sprint")
	steer(way)
	await wait(20 if _has("langsam") else 9)
	Input.action_release("sprint")


# Welche der 16 Richtungen in der nächsten Sekunde am wenigsten weh tut und dem Ziel nahe bleibt;
# wie viel sie kostet, steht danach in _way_cost.
func _best_way(timekeeper: Timekeeper, goal: Vector2, speed: float) -> Vector2:
	var dial := timekeeper.dial
	var feet := player.global_position + Pit.FEET
	var best := Vector2.ZERO
	var best_cost := INF
	for index in 17:
		var way := Vector2.ZERO if index == 16 else Vector2.from_angle(TAU * index / 16.0)
		var cost := 0.0
		var place := feet
		for step in range(1, 13):
			var time := step * 0.1
			place = feet + way * speed * minf(time, 0.7)
			var plane := dial.to_plane(place)
			if plane.length() > 0.95:
				cost += 30.0
			if absf(place.x - timekeeper.global_position.x) < 21.0 and absf(place.y - timekeeper.global_position.y + 4.0) < 13.0:
				cost += 40.0
			var field := dial.field_at(place)
			if field >= 0:
				var strikes := dial.time_to_strike(field)
				if strikes >= time - 0.08 and strikes < time + 0.08:
					cost += 1000.0
				elif strikes < INF and strikes > time:
					cost += 8.0
			for hand: ClockHand in [timekeeper.minute_hand, timekeeper.hour_hand]:
				if hand.is_sweeping() and _is_under(hand, dial, place, time):
					cost += 400.0
		cost += place.distance_to(goal + Pit.FEET) * 0.5
		if cost < best_cost:
			best_cost = cost
			best = way
	_way_cost = best_cost
	return best


func _is_under(hand: ClockHand, dial: ClockDial, place: Vector2, time: float) -> bool:
	var off := place - dial.global_position
	off.y /= hand.flatness
	if off.length() > hand.length + 8.0 or off.length() < 6.0:
		return false
	var angle := (hand.hour + hand.get_speed() * ClockHand.HOURS * time) / ClockHand.HOURS * TAU - PI * 0.5
	var turn := absf(angle_difference(angle, off.angle()))
	return turn * off.length() < hand.half_width + 9.0
