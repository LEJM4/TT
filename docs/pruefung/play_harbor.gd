extends "res://docs/pruefung/check_base.gd"
## Spielt die Hafenstadt der Antike einmal mit echten Tasten durch (L2a): Landung, Erfinderin,
## Zahnräder, Zielscheiben, der Verdacht - dann Schafe, Rätsel, Möwennest und alle Leute.
## Stadion und Tempel spielt play_temple.gd (L2b).
## Angaben: kurz - nur die Pflichtmissionen bis zum Verdacht; warte=30 - so viele Bilder später zum Strand,
## dann stehen die Krabben anders. Wer am Strand etwas ändert, probiert mehrere Werte.
## Szene: levels/antiquity/antiquity.tscn

const AMMO := "shuriken"
## Leute, die nur etwas erzählen: Knoten, Zeilen beim ersten Mal, von wo man sie anspricht.
const PEOPLE: Array = [["HarborTrader", 3, Vector2(-17, 0)], ["Fisherman", 2, Vector2(-17, 0)], ["OliveSeller", 2, Vector2(0, 17)],
	["CaveNeighbor", 2, Vector2(0, 17)], ["Crier", 3, Vector2(0, 17)]]
## Leute, die nach dem Verdacht etwas anderes sagen oder nicht mehr da stehen (L2b).
const EARLY_PEOPLE: Array = [["Priestess", 3, Vector2(0, 17)], ["Hercules", 3, Vector2(0, 17)]]

var _landed: Array[Vector2] = []


func run() -> void:
	EventBus.noise_made.connect(func(origin: Vector2, _reach: float, maker: Node) -> void:
		if maker is Boulder: _landed.append(origin))
	avoid_enemies = true
	ok(not GameState.is_unlocked(&"ranged"), "am Anfang kein Fernkampf")
	ok(_state("find_inventor") == "active" and _state("gears").is_empty(), "am Anfang: Felsen vom Himmel")
	ok(player.global_position.distance_to(_place("TimeCapsule")) < 60.0, "gelandet bei %s" % str(player.global_position.round()))
	await _landing()
	find("DayNightClock").call("skip_to_next_phase")
	await _gears()
	var is_short := OS.get_cmdline_user_args().has("kurz")
	await _targets()
	if not is_short:
		await _people(EARLY_PEOPLE)
	await _suspicion()
	if not is_short:
		await _sheep()
		await _riddles()
		await _people(PEOPLE)
		await _nest()
	await _leave()


func _landing() -> void:
	var window := find("DialogWindow")
	var frames := 0
	while not bool(window.call("is_open")) and frames < 900:
		await wait(1)
		frames += 1
	ok(bool(window.call("is_open")), "die Erfinderin ist da nach %.1f s, sie steht bei %s" % [frames / 60.0, str(_place("Inventor").round())])
	await wait(90)
	ok(_landed.size() >= 1, "der Brocken saust über die Köpfe ins Meer: %s" % str(_landed))
	var lines := await finish_talk([1])
	ok(lines.has(&"accept") and _state("find_inventor") == "done" and _state("gears") == "active", "Auftrag angenommen: %s" % str(lines))
	await walk(_place("Inventor") + Vector2(0, 17), "noch einmal zu ihr")
	lines = await chat()
	ok(lines.size() == 2 and lines[0] == &"where", "sie wartet: %s" % str(lines))


func _gears() -> void:
	await wait(int(argument("warte")))
	var health := player.get_node("Health") as Health
	for step in 12:
		var next: Node2D = null
		for index in range(1, 7):
			var gear := find("Gear%d" % index) as Node2D
			if gear == null or gear.is_queued_for_deletion():
				continue
			if next == null or gear.global_position.distance_to(player.global_position) < next.global_position.distance_to(player.global_position):
				next = gear
		if next == null:
			break
		var label := String(next.name)
		await walk(next.global_position, "zu %s" % label, 3.0, true)
		await wait(15)
		print("         Zahnräder %d, Leben %d" % [count("gear"), health.current])
	ok(_state("gears") == "ready", "alle sechs beisammen")
	await walk(_place("Inventor") + Vector2(0, 17), "zurück zur Erfinderin", 4.0, true)
	var lines := await chat([1])
	ok(_state("gears") == "done" and count("gear") == 0 and count(AMMO) == 10, "abgegeben: %s, Shuriken %d" % [str(lines), count(AMMO)])
	ok(GameState.is_unlocked(&"ranged") and _state("targets") == "active", "Fernkampf ist frei")


func _targets() -> void:
	var start := _place("Inventor")
	var frames := 0
	while _place("Inventor").distance_to(_place("InventorWorkshop")) > 2.0 and frames < 1800:
		await wait(1)
		frames += 1
	ok(frames < 1800, "die Erfinderin geht von %s zur Werkstatt: %.1f s" % [str(start.round()), frames / 60.0])
	for pair: Array in [["TargetNear", Vector2(0, 46)], ["TargetFar", Vector2(20, 70)], ["TargetMoving", Vector2(30, 56)]]:
		var target := find(pair[0]) as ThrowTarget
		await walk(target.global_position + (pair[1] as Vector2), "vor die Scheibe %s" % pair[0], 5.0, true)
		var throws := 0
		while not target.is_counted and throws < 12:
			await _throw(target.global_position + Vector2(0, -14))
			throws += 1
		ok(target.is_counted, "%s getroffen nach %d Würfen" % [pair[0], throws])
		await gather(target.global_position, 60.0)
	ok(_state("targets") == "done" and _state("suspicion") == "active", "alle drei getroffen, Shuriken %d" % count(AMMO))
	if count(AMMO) < 10:
		await walk((level.get_node("Town/WorkshopYard/Basket") as Node2D).global_position + Vector2(0, 12), "zum Korb", 4.0)
		await face(Vector2.UP)
		await tap("interact")
		await wait(20)
	ok(count(AMMO) == 10, "der Korb füllt auf: %d" % count(AMMO))


func _suspicion() -> void:
	await walk(_place("Inventor") + Vector2(0, 17), "zur Erfinderin")
	var before := _landed.size()
	var lines := await chat()
	ok(_state("suspicion") == "done", "der Verdacht: %s" % str(lines))
	await wait(120)
	ok(_landed.size() > before, "dabei fliegt ein Brocken: %s" % str(_landed.slice(before)))
	ok(_state("contest") == "active" and _state("owl_eye") == "active" and _state("glasses").is_empty(), "jetzt fehlen Reif und Kristall")
	lines = await chat()
	ok(lines[0] == &"parts", "danach: %s" % str(lines))


func _sheep() -> void:
	await walk(_place("Shepherd") + Vector2(0, 17), "zum Hirten", 4.0, true)
	var lines := await chat([1])
	ok(_state("sheep") == "active", "Schafe treiben: %s" % str(lines))
	var pen := find("SheepPen") as SheepPen
	await wait(30)
	ok(pen.is_open(), "das Gatter ist offen")
	var total := 0
	for index in range(1, 6):
		var sheep := find("Sheep%d" % index) as Sheep
		var throws := 0
		while not sheep.is_home and throws < 30:
			if count(AMMO) == 0:
				await gather(player.global_position, 200.0)
			if count(AMMO) == 0:
				await walk((level.get_node("Town/Pasture/BasketPasture") as Node2D).global_position + Vector2(0, 12), "zum Korb", 4.0, true)
				await face(Vector2.UP)
				await tap("interact")
				await wait(20)
			# Auf die Seite, die dem Gatter gegenüberliegt, und dicht vorbeiwerfen.
			var away := (pen.get_entrance() - sheep.global_position).normalized()
			var spot := (sheep.global_position - away * 56.0).clamp(Vector2(24, 60), Vector2(438, 420))
			if spot.distance_to(player.global_position) > 26.0:
				var way := NavigationServer2D.map_get_path(player.get_world_2d().navigation_map, player.global_position, spot, true)
				for step in 420:
					if way.size() == 0 or player.global_position.distance_to(way[way.size() - 1]) < 8.0:
						break
					if step % 20 == 0:
						way = NavigationServer2D.map_get_path(player.get_world_2d().navigation_map, player.global_position, spot, true)
					steer((way[mini(1, way.size() - 1)] - player.global_position).normalized())
					await wait(1)
				steer(Vector2.ZERO)
			await _throw(sheep.global_position + (sheep.global_position - player.global_position).normalized().orthogonal() * 3.0)
			await wait(40)
			throws += 1
		total += throws
		ok(sheep.is_home, "Schaf %d daheim nach %d Würfen, bei %s" % [index, throws, str(sheep.global_position.round())])
	ok(_state("sheep") == "ready" and not pen.is_open(), "alle fünf im Pferch nach %d Würfen, das Gatter ist zu" % total)
	await walk(_place("Shepherd") + Vector2(0, 17), "zurück zum Hirten", 4.0, true)
	var coins := count("coin")
	lines = await chat()
	ok(_state("sheep") == "done" and count("coin") == coins + 8 and count("wool") == 3, "Lohn: %s, Münzen %d, Wolle %d" % [str(lines), count("coin"), count("wool")])


func _riddles() -> void:
	await walk(_place("BarrelMan") + Vector2(0, 14), "zum Mann im Fass", 4.0, true)
	var lines := await chat([1, 2, 1, 1])
	ok(_state("barrel_man") == "active" and lines[-1] == &"wrong", "falsch geraten: %s" % str(lines))
	await wait(30)
	lines = await chat([2, 1, 2])
	ok(_state("barrel_man") == "done" and count("lantern") == 1, "alle drei gelöst: %s, Laterne %d" % [str(lines), count("lantern")])
	await wait(30)
	lines = await chat()
	ok(lines.size() == 1 and lines[0] == &"sun", "danach: %s" % str(lines))


func _people(people: Array) -> void:
	for entry: Array in people:
		await walk(_place(entry[0]) + (entry[2] as Vector2), "zu %s" % entry[0], 4.0, true, 60.0)
		await face(-(entry[2] as Vector2))
		var lines := await chat()
		ok(lines.size() == int(entry[1]), "%s erzählt: %s" % [entry[0], str(lines)])
		await wait(20)
		lines = await chat()
		ok(lines.size() == 1, "   danach kurz: %s" % str(lines))


func _nest() -> void:
	await walk(_place("GullNest") + Vector2(-20, 12), "über die Mole zum Nest", 5.0, true, 60.0)
	await walk(_place("GullNest"), "ins Nest", 6.0, false, 10.0)
	await wait(20)
	ok(_state("gull_nest") == "done", "das Nest der Möwe gefunden, Münzen %d" % count("coin"))


func _leave() -> void:
	await walk(_place("TimeCapsule") + Vector2(-20, 20), "zur Zeitkapsel", 5.0, true, 60.0)
	await wait(20)
	await tap("interact")
	await wait(30)
	ok(bool(find("DialogWindow").call("is_open")), "die Zeitkapsel antwortet")
	var line := find("DialogWindow").get("_line") as DialogLine
	var is_ready := bool(find("MissionTracker").call("are_required_done"))
	ok(line != null and line.has_choices() == is_ready, "sie ist %s: %s" % ["bereit" if is_ready else "noch nicht bereit", line.text if line != null else "?"])


# Auf einen Punkt der Welt werfen.
func _throw(point: Vector2) -> void:
	await aim(point)
	Input.action_press("attack_secondary")
	await wait(3)
	Input.action_release("attack_secondary")
	await wait(45)


func _place(node_name: String) -> Vector2:
	return (find(node_name) as Node2D).global_position


func _state(mission: String) -> String:
	return String(find("MissionTracker").call("get_state", StringName(mission)))
