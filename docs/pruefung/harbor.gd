extends "res://docs/pruefung/check_base.gd"
## Bausteine der Hafenstadt für sich (L2a). In der Testkammer der Hafenhof: Korb, Werfen und
## Aufheben, Wände, Zielscheiben, Krabbe, Schafe, Möwe, Brocken, Laterne. In der Antike: Texte,
## Tipps in jedem Stand, Wasser, der Mann im Fass und was nach dem Neuladen bleibt.
## Szene: levels/test_chamber/test_chamber.tscn oder levels/antiquity/antiquity.tscn

const AMMO := "res://data/items/shuriken.tres"
const LEVEL := "antiquity"

var _yard: Node2D
var _bag: Inventory
var _landed: Array[Vector2] = []


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	EventBus.noise_made.connect(func(origin: Vector2, _reach: float, maker: Node) -> void:
		if maker is Boulder: _landed.append(origin))
	_bag = player.get_node("Inventory") as Inventory
	_yard = find("HarborPractice") as Node2D
	if _yard != null:
		await _check_basket()
		await _check_throw()
		await _check_walls()
		await _check_targets()
		await _check_crab()
		await _check_sheep()
		await _check_gull()
		await _check_boulder()
		await _check_lantern()
		return
	await _check_missions()
	await _check_meadow()
	await _check_hints()
	await _check_water()
	await _check_barrel_man()
	await _check_reload()


# --- Hafenhof in der Testkammer -------------------------------------------------------------------------
func _check_basket() -> void:
	for item in _bag.get_items():
		_bag.remove(item, _bag.count(item))
	await jump(_at(76, 330))
	EventBus.unlock_requested.emit(1, &"ranged")
	await wait(20)
	var basket := _yard.get_node("Basket") as AmmoBasket
	var key := basket.get_node("Interactable") as Interactable
	ok(key.enabled and basket.missing_for(player) == 10, "der Korb bietet E an, es fehlen %d" % basket.missing_for(player))
	await tap("interact")
	await wait(20)
	ok(count("shuriken") == 10 and not key.enabled, "aufgefüllt auf %d, danach kein E mehr" % count("shuriken"))


func _check_throw() -> void:
	await jump(_at(110, 330))
	await _throw(_at(236, 336), 90)
	var lying := _lying()
	ok(count("shuriken") == 9 and lying.size() == 1, "geworfen: noch %d dabei, %d liegt am Boden" % [count("shuriken"), lying.size()])
	if lying.size() > 0:
		await walk(lying[0].global_position, "hingehen", 3.0)
		await wait(10)
	ok(count("shuriken") == 10, "wieder aufgehoben: %d" % count("shuriken"))


# Bis L2a flog alles durch Wände (seit M6). Von außen an den Rand des Hofs geworfen, muss es dort liegen.
func _check_walls() -> void:
	await jump(_at(60, 60))
	await _throw(_at(-90, 60), 60)
	var lying := _lying()
	ok(lying.size() == 1 and lying[0].global_position.x > _yard.global_position.x, "die Wand hält das Geschoss auf: %s" % (str(lying[0].global_position - _yard.global_position) if lying.size() > 0 else "nichts da"))
	await gather(player.global_position, 90.0)


func _check_targets() -> void:
	for entry: Array in [["TargetNear", _at(56, 300)], ["TargetFar", _at(120, 260)], ["TargetMoving", _at(184, 250)]]:
		var target := _yard.get_node(entry[0] as String) as ThrowTarget
		await jump(entry[1])
		var throws := 0
		while not target.is_counted and throws < 8:
			await _throw(target.global_position + Vector2(0, -14), 45)
			throws += 1
		ok(target.is_counted and not target.is_hint_target(), "%s getroffen nach %d Würfen" % [entry[0], throws])
		await wait(150)
		ok(not target.is_down, "   steht nach zwei Sekunden wieder")


func _check_crab() -> void:
	var crab := _yard.get_node("Crab") as Enemy
	var health := player.get_node("Health") as Health
	await jump(_at(450, 130))
	var before := health.current
	var frames := 0
	while frames < 600 and health.current >= before:
		await wait(1)
		frames += 1
	ok(health.current < before, "die Krabbe zwickt nach %.1f s: Leben %d -> %d" % [frames / 60.0, before, health.current])
	_fill()
	var throws := 0
	while is_instance_valid(crab) and not crab.is_queued_for_deletion() and crab.get("is_dead") != true and throws < 12:
		await _throw(crab.global_position, 26)
		throws += 1
	ok(throws <= 4, "sie ist nach %d Würfen besiegt" % throws)
	await wait(60)


func _check_sheep() -> void:
	var pen := _yard.get_node("SheepPen") as SheepPen
	ok(pen.is_open(), "das Gatter ist offen")
	var total := 0
	for index in 3:
		var sheep := _yard.get_node("Sheep%d" % (index + 1)) as Sheep
		var throws := 0
		while not sheep.is_home and throws < 25:
			_fill()
			# Auf die Seite, die dem Gatter gegenüberliegt, und dicht vorbeiwerfen.
			var away := (pen.get_entrance() - sheep.global_position).normalized()
			var spot := sheep.global_position - away * 60.0 - _yard.global_position
			spot = _yard.global_position + spot.clamp(Vector2(30, 30), Vector2(610, 370))
			if spot.distance_to(player.global_position) > 26.0:
				await jump(spot)
			await _throw(sheep.global_position + (sheep.global_position - player.global_position).normalized().orthogonal() * 3.0, 80)
			throws += 1
		total += throws
		ok(sheep.is_home and not sheep.is_hint_target(), "Schaf %d daheim nach %d Würfen" % [index + 1, throws])
	ok(pen.get_home_count() == 3 and not pen.is_open(), "%d im Pferch nach %d Würfen, das Gatter ist zu" % [pen.get_home_count(), total])
	await wait(120)
	for index in 3:
		var at := (_yard.get_node("Sheep%d" % (index + 1)) as Node2D).global_position
		ok((pen.get_node("Area") as Territory).contains(at), "   Schaf %d bleibt drin" % (index + 1))


func _check_gull() -> void:
	var nest := _yard.get_node("GullNest") as Hoard
	await jump(_at(40, 40))
	var before := _lying().size()
	var frames := 0
	while frames < 3600 and nest.is_empty():
		await wait(1)
		frames += 1
	ok(not nest.is_empty(), "die Möwe bringt Beute ins Nest nach %.1f s, am Boden %d -> %d" % [frames / 60.0, before, _lying().size()])
	# Unterwegs kann sie noch mehr bringen: Mitgezählt wird, was jeweils im Nest lag, als es leer wurde.
	var ammo := load(AMMO) as ItemData
	var tally := [nest.count(ammo), 0]
	nest.changed.connect(func() -> void:
		if nest.is_empty(): tally[1] += tally[0]
		tally[0] = nest.count(ammo))
	var mine := count("shuriken")
	await jump(_at(560, 70))
	await walk(nest.global_position, "zum Nest", 4.0)
	await wait(10)
	ok(nest.is_empty() and tally[1] > 0 and count("shuriken") == mine + tally[1], "alles zurückgeholt: %d + %d" % [mine, tally[1]])
	var fetched: int = tally[1]
	nest.store(ammo, 1)
	await wait(5)
	ok(nest.is_empty() and tally[1] > fetched and count("shuriken") == mine + tally[1], "wer schon im Nest steht, bekommt auch, was sie gerade bringt")


func _check_boulder() -> void:
	var thrower := _yard.get_node("Thrower") as BoulderThrower
	_landed.clear()
	thrower.throw_at(_at(324, 80))
	await wait(160)
	thrower.throw_at(_at(500, 300))
	await wait(160)
	ok(_landed.size() >= 2, "zwei Brocken sind gelandet: %s" % str(_landed))


func _check_lantern() -> void:
	var light := player.get_node("NightLight") as Node2D
	var equipment := player.get_node("Equipment") as Equipment
	var before: float = light.get("texture_scale")
	_bag.add(load("res://data/items/lantern.tres"), 1)
	equipment.equip(load("res://data/items/lantern.tres"))
	await wait(5)
	var with_lantern: float = light.get("texture_scale")
	ok(with_lantern > before * 1.5, "mit der Laterne reicht das Licht weiter: %.2f -> %.2f" % [before, with_lantern])
	equipment.unequip((load("res://data/items/lantern.tres") as EquipmentData).slot)
	await wait(5)
	ok(is_equal_approx(float(light.get("texture_scale")), before), "abgelegt wie vorher")


# --- Antike ------------------------------------------------------------------------------------------------
func _check_missions() -> void:
	var list := load("res://data/missions/antiquity.tres") as MissionList
	ok(list.check().is_empty(), "Missionen-Datei ohne Fehler: %s" % str(list.check()))
	var hints := load("res://data/hints/levels/antiquity.tres") as HintList
	ok(hints.check().is_empty(), "Tipp-Liste ohne Fehler: %s" % str(hints.check()))
	var label := find("DialogWindow").get_node("Root/Box/Text") as Label
	var lines := 0
	for file in DirAccess.get_files_at("res://data/dialogs"):
		var dialog := load("res://data/dialogs".path_join(file)) as DialogData
		if dialog == null:
			continue
		if not dialog.check().is_empty():
			ok(false, "%s %s" % [file, dialog.check()])
		for line in dialog.lines:
			lines += 1
			await _measure(label, line.text, "%s, Zeile %s" % [file, line.id])
	for hint in hints.hints:
		await _measure(label, hint.text.replace(HintData.DIRECTION, "nach rechts unten"), "Tipp %s" % hint.id)
	ok(true, "%d Gesprächszeilen und %d Tipps gemessen" % [lines, hints.hints.size()])


func _measure(label: Label, text: String, where: String) -> void:
	label.text = text
	await get_tree().process_frame
	if label.get_line_count() > 3:
		ok(false, "%s braucht %d Zeilen" % [where, label.get_line_count()])
	for character in HintData.UNKNOWN_CHARACTERS:
		if text.contains(character):
			ok(false, "%s enthält %s" % [where, character])


func _check_hints() -> void:
	await finish_talk([2])
	await wait(200)
	await finish_talk([2])
	EventBus.mission_event.emit(&"inventor_met", 1)
	await _expect(&"inventor", "nach der Landung, Auftrag noch offen")
	EventBus.mission_start_requested.emit(1, &"gears")
	await _expect(&"gears", "Zahnräder suchen")
	_bag.add(load("res://data/items/gear.tres"), 6)
	await _expect(&"gears_back", "alle sechs dabei")
	EventBus.mission_hand_in_requested.emit(1, &"gears")
	await _expect(&"targets", "auf die Scheiben")
	_bag.remove(load(AMMO), count("shuriken"))
	await _expect(&"empty_hands", "nichts mehr zum Werfen")
	_bag.add(load(AMMO), 10)
	EventBus.mission_event.emit(&"target_hit", 3)
	await _expect(&"suspicion", "der Verdacht")
	EventBus.mission_event.emit(&"suspicion_heard", 1)
	await _expect(&"crier", "danach das Stadion")
	# Stadion, Tempel und Brille prüft temple.gd (L2b); hier zählen sie gleich als erfüllt.
	for event: StringName in [&"contest_won", &"priestess_met", &"owl_eye_taken"]:
		EventBus.mission_event.emit(event, 1)
	for item: String in ["bronze_ring", "owl_crystal"]:
		_bag.add(load("res://data/items/%s.tres" % item), 1)
	await wait(5)
	EventBus.mission_hand_in_requested.emit(1, &"glasses")
	await wait(5)
	# Überfahrt und Zyklop prüft cyclops.gd (L2c), auch sie zählen hier als erfüllt.
	for event: StringName in [&"trader_met", &"boat_cut", &"island_reached", &"cyclops_sees"]:
		EventBus.mission_event.emit(event, 1)
		await wait(5)
	await _expect(&"board", "alle Pflichtmissionen erfüllt")
	await _expect(&"shepherd", "danach der Hirte", 1)
	await _expect(&"barrel_man", "danach das Fass", 2)
	EventBus.mission_start_requested.emit(1, &"sheep")
	await _expect(&"sheep", "Schafe treiben")
	EventBus.mission_event.emit(&"sheep_home", 5)
	await _expect(&"sheep_back", "alle daheim")
	EventBus.mission_hand_in_requested.emit(1, &"sheep")
	EventBus.mission_start_requested.emit(1, &"barrel_man")
	await _expect(&"riddles", "Säulen zählen")


func _check_water() -> void:
	await jump(Vector2(146, 690))
	_fill()
	await _throw(player.global_position + Vector2(0, 100), 90)
	ok(count("shuriken") == 9 and _lying().is_empty(), "ins Meer geworfen: versunken, noch %d" % count("shuriken"))
	await jump(Vector2(530, 674))
	_fill()
	await _throw(player.global_position + Vector2(160, 0), 90)
	ok(_lying().size() == 1, "den Steg entlang geworfen: liegt auf den Planken")
	if not _lying().is_empty():
		var spot := _lying()[0].global_position
		await walk(spot, "hingehen, es liegt bei %s" % str(spot.round()), 12.0)
		await gather(spot, 30.0)
	ok(count("shuriken") == 10, "und lässt sich dort aufheben")
	await jump(Vector2(626, 610))
	steer(Vector2.LEFT)
	await wait(90)
	steer(Vector2.ZERO)
	ok(player.global_position.x > 606.0, "vom Steg fällt man nicht: x = %.0f" % player.global_position.x)


func _check_barrel_man() -> void:
	var man := find("BarrelMan") as BarrelMan
	await jump(man.global_position + Vector2(0, 90))
	await wait(60)
	var away := man.is_peeking()
	await jump(man.global_position + Vector2(0, 16))
	await wait(60)
	ok(not away and man.is_peeking(), "er schaut erst heraus, wenn jemand davorsteht")


# Zwei Minuten lang immer wieder Lärm von irgendwoher, das Gatter noch zu: Kein Schaf darf die Weide
# verlassen. Bis zur Korrektur in L2a rutschte ab und zu eins an einem Haus entlang hinaus und lief
# dann, wohin es wollte.
func _check_meadow() -> void:
	var meadow := find("Meadow") as Territory
	await finish_talk([2])
	await jump(Vector2(608, 214))
	var lost := find("Sheep1") as Sheep
	lost.global_position = Vector2(560, 480)
	lost.startle(Vector2(570, 480))
	await wait(60 * 20)
	ok(meadow.contains(lost.global_position), "ein Schaf, mitten auf dem Markt abgesetzt, läuft zurück auf die Weide: %s" % str(lost.global_position.round()))
	var outside := {}
	for step in 360:
		for index in range(1, 6):
			var sheep := find("Sheep%d" % index) as Sheep
			if not meadow.contains(sheep.global_position):
				outside[index] = str(sheep.global_position.round())
			if step % 6 == index:
				EventBus.noise_made.emit(sheep.global_position + Vector2.from_angle(randf() * TAU) * 12.0, 30.0, self)
		await wait(20)
	ok(outside.is_empty(), "kein Schaf verlässt die Weide %s" % str(outside))


func _check_reload() -> void:
	var sheep := find("Sheep1") as Sheep
	sheep.apply_saved_state({"home": true})
	sheep.progress_changed.emit()
	var target := find("TargetNear") as ThrowTarget
	target.apply_saved_state({"counted": true})
	target.progress_changed.emit()
	await jump(_place("GullNest") + Vector2(-20, 12))
	await walk(_place("GullNest"), "ins Nest", 6.0, false, 10.0)
	await wait(30)
	EventBus.save_requested.emit("Prüfung")
	level.call("restart", "Prüfung")
	await wait(240)
	refresh()
	_bag = player.get_node("Inventory") as Inventory
	ok(_place("Inventor").distance_to(_place("InventorWorkshop")) < 2.0, "die Erfinderin steht gleich an der Werkstatt")
	ok(not bool(find("DialogWindow").call("is_open")), "und läuft nicht noch einmal auf einen zu")
	ok((find("Sheep1") as Sheep).is_home, "das Schaf ist weiter im Pferch")
	ok((find("TargetNear") as ThrowTarget).is_counted, "die Scheibe zählt nicht zweimal")
	ok((find("GullNest") as Hoard).is_empty(), "das Nest bleibt leer")
	ok(_state("suspicion") == "done" and _state("gull_nest") == "done", "die Missionen bleiben erfüllt")


# --- Hilfen ----------------------------------------------------------------------------------------------------
func _expect(id: StringName, text: String, place := 0) -> void:
	await wait(20)
	var hints: Array = find("HintGuide").call("valid_hints", player)
	var found: StringName = (hints[place] as HintData).id if hints.size() > place else &""
	ok(found == id, "Tipp %s: %s" % [text, found])


func _throw(point: Vector2, pause: int) -> void:
	await aim(point)
	Input.action_press("attack_secondary")
	await wait(3)
	Input.action_release("attack_secondary")
	await wait(pause)


func _fill() -> void:
	var missing := 10 - count("shuriken")
	if missing > 0:
		_bag.add(load(AMMO), missing)


# Alles, was am Boden liegt.
func _lying() -> Array[Pickup]:
	var result: Array[Pickup] = []
	for node in find("LootSpawner").get_children():
		if node is Pickup and not node.is_queued_for_deletion():
			result.append(node)
	return result


func _at(x: float, y: float) -> Vector2:
	return _yard.global_position + Vector2(x, y)


func _place(node_name: String) -> Vector2:
	return (find(node_name) as Node2D).global_position


func _state(mission: String) -> String:
	return String(find("MissionTracker").call("get_state", StringName(mission)))
