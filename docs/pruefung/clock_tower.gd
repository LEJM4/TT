extends "res://docs/pruefung/factory.gd"
## Bausteine des Uhrturms für sich (L4c). In der Testkammer das Uhrwerk: Zahnräder über einem
## Abgrund, Pendel, Zifferblatt, Zeiger, Taktgeber und die Mäusefamilie. In der Industriezeit der
## Turm, die Mutteruhr und die Stadt nach sechs.
## Szene: levels/test_chamber/test_chamber.tscn oder levels/industrial_age/industrial_age.tscn

## Gespräche des Turms und der Stadt nach sechs, nach dem Anfang ihres Dateinamens.
const TOWER_TALKS: Array[String] = ["timekeeper", "sign_clock_tower", "sign_tiny", "sign_oak", "pigeon", "spark_lady", "fritzi", "mother_six", "director_six", "conductor_six", "detective_six", "baker_six", "packer_six", "gardener_oak", "farmer_acorn", "sign_clockwork", "speaker_six", "front_page", "paper_boy"]


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	_hall = find("ClockworkPractice") as Node2D
	if _hall != null:
		EventBus.unlock_requested.emit(1, &"stun")
		EventBus.unlock_requested.emit(1, &"dash")
		EventBus.unlock_requested.emit(1, &"melee")
		(player.get_node("Inventory") as Inventory).add(load("res://data/items/iron_sword.tres"), 1)
		(player.get_node("Equipment") as Equipment).equip(load("res://data/items/iron_sword.tres"))
		await wait(20)
		await _check_gears()
		await _check_pit()
		await _check_island()
		await _check_throw_away()
		await _check_pendulum()
		await _check_dial()
		await _check_hands()
		await _check_timekeeper()
		return
	_check_figures()
	await _check_tower_texts()
	_check_shaft()
	await _check_tower_rooms()
	await _check_tower_doors()
	await _check_tower_lock()
	await _check_watch()
	await _check_deadly_fall()
	await _check_lift()
	await _check_fight_memory()
	await _check_mice()
	await _check_closing_again()


func _here() -> Vector2:
	return player.global_position - _hall.global_position


# --- Zahnräder ------------------------------------------------------------------------------------
func _check_gears() -> void:
	var large := _hall.get_node("Works/GearLarge") as GearWheel
	var medium := _hall.get_node("Works/GearMedium") as GearWheel
	var small := _hall.get_node("Works/GearSmall") as GearWheel
	ok(absf(large.get_turn_speed() - 40.0) < 0.5 and absf(medium.get_turn_speed() + 60.0) < 0.5 and absf(small.get_turn_speed() - 80.0) < 0.5, "drei Räder greifen ineinander: %.0f, %.0f und %.0f Grad je Sekunde" % [large.get_turn_speed(), medium.get_turn_speed(), small.get_turn_speed()])
	_heal()
	await jump(large.global_position + Vector2(24, -5))
	var from := large.to_plane(player.global_position + Pit.FEET)
	await wait(60)
	var to := large.to_plane(player.global_position + Pit.FEET)
	ok(absf(rad_to_deg(from.angle_to(to)) - 40.0) < 2.0 and absf(from.length() - to.length()) < 1.0, "wer darauf steht, fährt mit: %.0f Grad in einer Sekunde, Abstand zur Mitte %.1f statt %.1f" % [rad_to_deg(from.angle_to(to)), to.length(), from.length()])
	await wait(60 * 9)
	ok(_life() == 100.0 and large.carries(player.global_position + Pit.FEET), "nach einer ganzen Runde steht man noch immer darauf")
	await _ready_glove()
	await tap("ability_3")
	await wait(6)
	ok(_still(large) and medium.is_train_still() and is_zero_approx(small.get_turn_speed()), "ein Blitz hält die ganze Reihe an")
	from = player.global_position
	await wait(120)
	ok(player.global_position.distance_to(from) < 0.5, "solange steht man still")
	await wait(120)
	ok(absf(large.get_turn_speed() - 40.0) < 0.5, "danach läuft sie wieder an")


# --- Abgrund ----------------------------------------------------------------------------------------
func _check_pit() -> void:
	var pit := _hall.get_node("Works/Pit") as Pit
	_heal()
	await jump(_at(280, 326))
	var safe := player.global_position
	steer(Vector2.UP)
	var fell := false
	for i in 90:
		await wait(1)
		if pit.is_falling(player):
			fell = true
			break
	var over := player.global_position.y - _hall.global_position.y + Pit.FEET.y
	await wait(20)
	var stuck := player.global_position
	await wait(4)
	ok(fell and over > 295.0 and player.global_position.distance_to(stuck) < 0.1, "wer hineinläuft, fällt, mit den Füssen %.0f Pixel hinter der Kante" % (310.0 - over))
	steer(Vector2.ZERO)
	await wait(60)
	ok(not pit.is_falling(player) and player.global_position.distance_to(safe) < 24.0 and not pit.has_hole_at(player.global_position + Pit.FEET), "gleich darauf steht man wieder oben, %.0f Pixel vom Anfang" % player.global_position.distance_to(safe))
	ok(_life() == 90.0, "das kostet %d Leben" % roundi(100.0 - _life()))
	var view := player.get_node("CharacterView") as Node2D
	ok(view.scale.is_equal_approx(Vector2.ONE) and is_equal_approx(player.modulate.a, 1.0), "und die Figur sieht aus wie vorher")
	# Vom Rad herunter: zurück auf den Rand, nicht auf das Rad.
	_heal()
	await jump(_at(100, 326))
	await wait(10)
	safe = player.global_position
	steer(Vector2.UP)
	await wait(24)
	steer(Vector2.LEFT)
	for i in 240:
		await wait(1)
		if pit.is_falling(player):
			break
	steer(Vector2.ZERO)
	await wait(70)
	ok(_life() == 90.0 and player.global_position.distance_to(safe) < 20.0, "wer vom Rad fällt, steht wieder am Rand, %.0f Pixel vom Anfang" % player.global_position.distance_to(safe))
	# Über alle drei Räder hinüber, ohne zu fallen.
	_heal()
	await jump(_at(100, 326))
	var ways: Array[Vector2] = [Vector2(100, 273), Vector2(146, 224.8), Vector2(128, 185.7), Vector2(128, 140)]
	var start := seconds()
	for goal in ways:
		for i in 400:
			var way := _at(goal.x, goal.y) - (player.global_position + Pit.FEET)
			if way.length() < 6.0:
				break
			steer(way.normalized())
			await wait(1)
	steer(Vector2.ZERO)
	ok(_life() == 100.0 and _here().y < 165.0, "zu Fuss über alle drei Räder nach oben, in %.1f s" % (seconds() - start))


func _check_island() -> void:
	_heal()
	await jump(_at(46, 156))
	await wait(60)
	steer(Vector2.DOWN)
	await wait(2)
	await tap("dash")
	await wait(20)
	steer(Vector2.ZERO)
	var there := _here()
	await wait(40)
	ok(_life() == 100.0 and absf(there.x - 46.0) < 16.0 and there.y > 190.0 and there.y < 226.0, "mit dem Dash auf die kleine Insel, nach %s" % there)
	for i in 60:
		if (player.get_node("Dash") as Dash).is_ready():
			break
		await wait(1)
	steer(Vector2.UP)
	await wait(2)
	await tap("dash")
	await wait(24)
	steer(Vector2.ZERO)
	await wait(30)
	ok(_life() == 100.0 and _here().y < 165.0, "und wieder zurück, nach %s" % _here())


# Was in den Abgrund geworfen wird, liegt danach nirgends.
func _check_throw_away() -> void:
	ok(Pit.is_open_at(get_tree(), _at(280, 240)) and not Pit.is_open_at(get_tree(), _at(100, 273)) and not Pit.is_open_at(get_tree(), _at(249, 240)), "offen ist der Abgrund nur, wo weder Boden noch Rad ist")


# --- Pendel ------------------------------------------------------------------------------------------
func _check_pendulum() -> void:
	var pendulum := _hall.get_node("Works/Pendulum") as Pendulum
	var pit := _hall.get_node("Works/Pit") as Pit
	_heal()
	await jump(_at(249, 330))
	await wait(30)
	EventBus.teleport_requested.emit(1, pendulum.global_position + Vector2(0, -6))
	var hit := false
	for i in 200:
		await wait(1)
		if _life() < 100.0:
			hit = true
			break
	await wait(30)
	ok(hit and pit.is_falling(player), "das Pendel schubst vom Steg, Schaden %d" % roundi(100.0 - _life()))
	await wait(60)
	ok(_here().y > 300.0, "danach steht man wieder vor dem Steg")
	# Wer wartet, bis es an einem Ende ist, kommt gehend vorbei.
	var free := 0
	for try_ in 4:
		_heal()
		await jump(_at(249, 268))
		while not (absf(pendulum.get_offset()) < 8.0):
			await wait(1)
		while absf(pendulum.get_offset()) < 24.0:
			await wait(1)
		steer(Vector2.UP)
		await wait(48)
		steer(Vector2.ZERO)
		if _life() == 100.0 and _here().y < 232.0:
			free += 1
	ok(free == 4, "wer den Schwung abwartet, kommt vorbei: %d von 4 Mal" % free)
	_heal()
	await jump(_at(249, 268))
	await _ready_glove()
	await tap("ability_3")
	await wait(4)
	var still_at := pendulum.get_offset()
	await wait(100)
	ok(pendulum.is_still() and pendulum.get_offset() == still_at, "der Blitz hält es an, %.0f Pixel neben der Mitte" % still_at)
	await wait(120)
	ok(not pendulum.is_still(), "danach schwingt es weiter")


# --- Zifferblatt und Zeiger ---------------------------------------------------------------------------
func _check_dial() -> void:
	var dial := _hall.get_node("MasterClock/ClockDial") as ClockDial
	var fight := _hall.get_node("TimekeeperFight") as TimekeeperFight
	fight.process_mode = Node.PROCESS_MODE_DISABLED
	var right := 0
	for field in ClockDial.FIELDS:
		if dial.field_at(dial.place_in(field)) == field:
			right += 1
	ok(right == 12 and dial.field_at(dial.global_position + Vector2(140, 0)) == -1, "zwölf Felder, jedes an seinem Platz")
	_heal()
	await jump(dial.place_in(4, 0.7) - Pit.FEET)
	ok(dial.field_at(player.global_position + Pit.FEET) == 4, "die Figur steht auf der Vier")
	dial.light(5, 0.5)
	await wait(50)
	ok(_life() == 100.0, "schlägt es daneben ein, geschieht ihr nichts")
	dial.light(4, 0.5)
	await wait(20)
	ok(dial.is_lit(4) and _life() == 100.0, "das Feld leuchtet erst auf")
	await wait(30)
	ok(_life() == 80.0, "dann schlägt es ein: %d Schaden" % roundi(100.0 - _life()))
	await wait(60)
	_heal()
	dial.light(dial.field_at(player.global_position + Pit.FEET), 0.5, 0.5)
	await wait(20)
	dial.cancel()
	await wait(60)
	ok(_life() == 100.0 and not dial.is_busy(), "cancel() löscht alles")
	dial.light(dial.field_at(player.global_position + Pit.FEET), 0.3)
	await dial.struck
	dial.cancel()
	await wait(20)
	ok(_life() == 100.0, "cancel() hält auch auf, was gerade einschlägt")
	# Der Rand hält, bei der Sechs ist er offen.
	var held := 0
	for field: int in [0, 1, 2, 3, 4, 5, 7, 8, 9, 10, 11]:
		await jump(dial.place_in(field, 0.8) - Pit.FEET)
		steer((dial.place_in(field, 1.0) - dial.global_position).normalized())
		await wait(50)
		steer(Vector2.ZERO)
		if dial.to_plane(player.global_position + Pit.FEET).length() < 1.06:
			held += 1
	ok(held == 11, "der Rand hält ringsum: %d von 11 Mal" % held)
	EventBus.switch_changed.emit(&"timekeeper_gate", 1, true)
	await jump(_at(560, 360))
	await wait(20)
	steer(Vector2.UP)
	await wait(70)
	steer(Vector2.ZERO)
	ok(dial.to_plane(player.global_position).length() < 0.95, "bei der Sechs kommt man hinein")
	EventBus.switch_changed.emit(&"timekeeper_gate", 1, false)
	await jump(_at(560, 380))
	fight.process_mode = Node.PROCESS_MODE_INHERIT


func _check_hands() -> void:
	var hand := _hall.get_node("MasterClock/MinuteHand") as ClockHand
	var fight := _hall.get_node("TimekeeperFight") as TimekeeperFight
	var dial := _hall.get_node("MasterClock/ClockDial") as ClockDial
	fight.process_mode = Node.PROCESS_MODE_DISABLED
	_heal()
	await jump(dial.place_in(3, 0.7) - Pit.FEET)
	hand.turn_to(0.0, 0.5)
	await wait(40)
	ok(absf(wrapf(hand.hour, -6.0, 6.0)) < 0.01 and _life() == 100.0, "der Zeiger rückt auf die Zwölf, ohne jemanden zu treffen")
	hand.sweep(8.0)
	var from := player.global_position
	for i in 60 * 6:
		await wait(1)
		if _life() < 100.0:
			break
	var at := hand.hour
	await wait(14)
	ok(_life() == 90.0 and absf(at - 3.0) < 0.7 and player.global_position.y > from.y + 6.0, "er fegt im Uhrzeigersinn und schubst mit, bei Stunde %.1f, %d Schaden" % [at, roundi(100.0 - _life())])
	hand.held = true
	at = hand.hour
	await wait(30)
	ok(hand.hour == at, "held hält ihn fest")
	hand.held = false
	hand.halt()
	await jump(_at(560, 380))
	fight.process_mode = Node.PROCESS_MODE_INHERIT


# --- Taktgeber ------------------------------------------------------------------------------------------
func _check_timekeeper() -> void:
	var fight := _hall.get_node("TimekeeperFight") as TimekeeperFight
	var timekeeper := _hall.get_node("MasterClock/Timekeeper") as Timekeeper
	var gate := _hall.get_node("MasterClock/DialGate") as Door
	_heal()
	await jump(_at(560, 380))
	ok(fight.step == TimekeeperFight.Step.WAITING and not timekeeper.is_awake() and gate.is_on, "er wartet, das Gitter ist offen")
	steer(Vector2.UP)
	for i in 120:
		await wait(1)
		if fight.step != TimekeeperFight.Step.WAITING:
			break
	steer(Vector2.ZERO)
	await wait(20)
	var lines := await finish_talk()
	ok(lines.size() == 3 and fight.has_met, "wer das Zifferblatt betritt, wird ausgeschimpft: %s" % str(lines))
	await wait(20)
	ok(not gate.is_on, "das Gitter ist zu")
	for i in 200:
		if fight.step == TimekeeperFight.Step.FIGHT:
			break
		await wait(1)
	ok(timekeeper.is_awake(), "er zieht sich auf und legt los")
	# Am geschlossenen Gehäuse prallt alles ab.
	player.global_position = timekeeper.global_position + Vector2(0, 24)
	var full := timekeeper.health.current
	await strike(timekeeper.global_position + Vector2(0, -10))
	ok(timekeeper.health.current == full, "sein Gehäuse hält, %d Leben" % roundi(full))
	_heal()
	await _ready_glove()
	player.global_position = timekeeper.global_position + Vector2(0, 24)
	await tap("ability_3")
	await wait(6)
	ok(timekeeper.is_open() and not timekeeper.dial.is_busy() and timekeeper.minute_hand.held, "ein Blitz: Die Tür springt auf, Felder und Zeiger stehen still")
	await strike(timekeeper.global_position + Vector2(0, -10))
	ok(timekeeper.health.current < full, "jetzt zählen Treffer: noch %d von %d" % [roundi(timekeeper.health.current), roundi(full)])
	var before := player.global_position
	for i in 240:
		if not timekeeper.is_open():
			break
		await wait(1)
	await wait(20)
	ok(player.global_position.distance_to(before) > 12.0, "fällt sie zu, schubst sie weg: %.0f Pixel" % player.global_position.distance_to(before))


# --- Im Level: der Turm ----------------------------------------------------------------------------------

# Alle neuen Figuren haben feine Bilder.
func _check_figures() -> void:
	var coarse: Array[String] = []
	var number := 0
	for path: String in ["ClockTower", "MasterClock", "City/People", "City/ClosingTime/Cast"]:
		for node in _room(path).find_children("*", "", true, false):
			var view := node as CharacterView
			if view == null or view.skin == null:
				continue
			number += 1
			if view.skin.pixel_density != 2 and not coarse.has(view.skin.resource_path.get_file()):
				coarse.append(view.skin.resource_path.get_file())
	ok(coarse.is_empty() and number >= 20, "%d Figuren mit feinen Bildern %s" % [number, str(coarse) if not coarse.is_empty() else ""])


func _check_tower_texts() -> void:
	var list := load("res://data/missions/%s.tres" % LEVEL) as MissionList
	ok(list.check().is_empty(), "Missionen-Datei ohne Fehler: %s" % str(list.check()))
	var hints := load("res://data/hints/levels/%s.tres" % LEVEL) as HintList
	ok(hints.check().is_empty(), "Tipp-Liste ohne Fehler: %s" % str(hints.check()))
	var label := find("DialogWindow").get_node("Root/Box/Text") as Label
	var lines := 0
	for file in DirAccess.get_files_at("res://data/dialogs"):
		if not TOWER_TALKS.any(func(start: String) -> bool: return file.begins_with(start)):
			continue
		var dialog := load("res://data/dialogs".path_join(file)) as DialogData
		if dialog == null or not dialog.check().is_empty():
			ok(false, "%s: %s" % [file, str(dialog.check()) if dialog != null else "lädt nicht"])
			continue
		for line in dialog.lines:
			lines += 1
			await _measure(label, line.text, "%s, Zeile %s" % [file, line.id])
	ok(lines > 60, "%d Gesprächszeilen gemessen" % lines)


# Der Schacht: Wo ein Rad, ein Steg oder eine Plattform ist, trägt es; daneben nicht.
func _check_shaft() -> void:
	var tower := _room("ClockTower")
	var at := tower.global_position
	var tree := get_tree()
	var good: Array[String] = []
	for spot: Array in [["Erdgeschoss", 168, 650], ["Zunge", 168, 590], ["Plattform", 280, 530], ["Steg A", 253, 446], ["Podest", 276, 368], ["Insel", 142, 300], ["links", 34, 360], ["Steg B", 65, 240], ["Absatz", 168, 120]]:
		if not Pit.is_ground_at(tree, at + Vector2(spot[1], spot[2])):
			good.append(spot[0])
	ok(good.is_empty(), "alle Böden tragen %s" % str(good))
	var closed: Array[String] = []
	for spot: Array in [["unten links", 60, 540], ["rechts oben", 290, 440], ["Mitte", 142, 440], ["neben der Insel", 200, 300], ["neben Steg B", 100, 230]]:
		if not Pit.is_open_at(tree, at + Vector2(spot[1], spot[2])):
			closed.append(spot[0])
	ok(closed.is_empty(), "daneben geht es hinunter %s" % str(closed))
	# Die Zähne greifen ineinander: Rand an Rand, und jedes Rad dreht gegen das davor.
	for pair: Array in [["GearB", "GearC"], ["GearC", "GearD"]]:
		var a := tower.get_node("Gears/" + String(pair[0])) as GearWheel
		var b := tower.get_node("Gears/" + String(pair[1])) as GearWheel
		var gap := a.to_plane(b.global_position).length() - a.radius - b.radius
		ok(absf(gap - 1.2) < 0.6 and a.get_turn_speed() * b.get_turn_speed() < 0.0, "%s und %s greifen ineinander, Abstand %.1f" % [pair[0], pair[1], gap])


func _check_tower_rooms() -> void:
	var starts := {"ClockTower": Vector2(168, 690), "MasterClock": Vector2(168, 324)}
	for room_name: String in starts:
		var room := _room(room_name) as Room
		await jump(room.global_position + (starts[room_name] as Vector2))
		await wait(10)
		var seen := _reach(room, starts[room_name], true)
		var outside: Array[Vector2i] = []
		for cell: Vector2i in seen:
			if not Rect2(Vector2(4, 4), Vector2(room.size) - Vector2(8, -6)).has_point(Vector2(cell) * GRID):
				outside.append(cell * int(GRID))
		ok(outside.is_empty() and seen.size() > 800, "%s: dicht, %d Felder begehbar %s" % [room.title, seen.size(), str(outside.slice(0, 4)) if not outside.is_empty() else ""])


func _check_tower_doors() -> void:
	var ways := 0
	var bad: Array[String] = []
	for path: String in ["City/Factory/TowerEntrance", "ClockTower/Exit", "ClockTower/Stairs", "ClockTower/LiftDown", "ClockTower/LiftUp", "MasterClock/Exit"]:
		var passage := level.get_node(path) as Passage
		var goal: Variant = passage.get_target_position()
		if not goal is Vector2 or not Pit.is_ground_at(get_tree(), (goal as Vector2) + Pit.FEET, 4.0):
			bad.append(path)
			continue
		ways += 1
	ok(bad.is_empty() and ways == 6, "%d Durchgänge führen auf festen Boden %s" % [ways, str(bad) if not bad.is_empty() else ""])
	ok(not (find("TowerDoor") as Door).is_on, "am Anfang ist die Turmtür zu")


# Bis zum Schlüssel melden statt spielen, dann aufschließen und neu laden.
func _check_tower_lock() -> void:
	for event: StringName in [&"fritzi_met", &"funke_met"]:
		await _event(event)
	var bag := player.get_node("Inventory") as Inventory
	bag.add(load("res://data/items/copper_coil.tres"), 6)
	await wait(5)
	EventBus.mission_hand_in_requested.emit(1, &"copper")
	await wait(5)
	for event: StringName in [&"yard_still", &"gate_opened", &"factory_entered", &"packing_entered", &"boiler_reached", &"mother_met", &"press_hall_open", &"office_open", &"director_met", &"safe_open"]:
		await _event(event)
	# Erst das Brot für Fritzi, sonst steht ihr Tipp vorn.
	EventBus.mission_hand_in_requested.emit(1, &"lunch")
	EventBus.unlock_requested.emit(1, &"stun")
	EventBus.unlock_requested.emit(1, &"melee")
	bag.add(load("res://data/items/iron_sword.tres"), 1)
	(player.get_node("Equipment") as Equipment).equip(load("res://data/items/iron_sword.tres"))
	var door := find("TowerDoor") as Door
	await jump(door.global_position + Vector2(0, 13))
	await face(Vector2.UP)
	await tap("interact")
	await wait(6)
	ok(not door.is_on and (door.get_node("Lock/NeedHint") as CanvasItem).visible, "ohne Schlüssel bleibt die Tür zu, ein Bild zeigt, was fehlt")
	bag.add(load("res://data/items/tower_key.tres"), 1)
	await wait(20)
	ok(_state("clock_tower") == "active", "mit dem Schlüssel beginnt die Mission")
	await _expect(&"tower", "zum Turm")
	await tap("interact")
	await wait(40)
	ok(door.is_on and count("tower_key") == 0, "aufgeschlossen")
	await _expect(&"tower_up", "hinauf")
	EventBus.save_requested.emit("Prüfung")
	level.call("restart", "Prüfung")
	await wait(240)
	refresh()
	ok((find("TowerDoor") as Door).is_on and _state("clock_tower") == "active", "nach dem Neuladen ist sie noch offen")


# Die Taschenuhr: mehr Energie, und an der Werkbank noch mehr.
func _check_watch() -> void:
	var energy := player.get_node("Energy") as Supply
	var bag := player.get_node("Inventory") as Inventory
	var watch := load("res://data/items/pocket_watch.tres") as EquipmentData
	var equipment := player.get_node("Equipment") as Equipment
	var worn := equipment.get_item(watch.slot)
	ok(energy.get_maximum() == 100.0, "Energie zuerst höchstens %d" % roundi(energy.get_maximum()))
	bag.add(watch, 1)
	equipment.equip(watch)
	await wait(5)
	ok(energy.get_maximum() == 140.0, "mit der Taschenuhr höchstens %d" % roundi(energy.get_maximum()))
	energy.add(500.0)
	ok(energy.current == 140.0, "und sie füllt sich auch so weit")
	equipment.unequip(watch.slot)
	await wait(5)
	ok(energy.get_maximum() == 100.0 and energy.current == 100.0, "abgelegt gilt wieder das Alte")
	bag.remove(watch, 1)
	if worn != null:
		equipment.equip(worn)
	var path := (load("res://data/upgrades/catalog.tres") as Resource).get("paths") as Array
	ok(path.any(func(entry: Resource) -> bool: return entry.get("item") == watch), "an der Werkbank lässt sie sich verbessern")


# Mit dem letzten bisschen Leben hinunter: ein ganz normaler Tod.
func _check_deadly_fall() -> void:
	var at := _room("ClockTower").global_position
	await jump(at + Vector2(80, 640))
	var health := player.get_node("Health") as Health
	health.apply_damage(health.current - 5.0)
	steer(Vector2.UP)
	await wait(110)
	steer(Vector2.ZERO)
	await wait(60 * 5)
	refresh()
	ok(is_instance_valid(player) and _life() > 50.0, "wer beim Sturz stirbt, erwacht am letzten Anker, Leben %d" % roundi(_life()))
	var from := player.global_position
	steer(Vector2.DOWN)
	await wait(20)
	steer(Vector2.LEFT)
	await wait(20)
	steer(Vector2.ZERO)
	ok(player.global_position.distance_to(from) > 8.0, "und lässt sich steuern")
	ok(is_equal_approx(player.modulate.a, 1.0) and (player.get_node("CharacterView") as Node2D).scale.is_equal_approx(Vector2.ONE), "in voller Grösse")


# Unten ist das Gitter zu, bis oben jemand den Hebel zieht; danach geht es in beide Richtungen.
func _check_lift() -> void:
	var at := _room("ClockTower").global_position
	var bottom := _room("ClockTower/Lift/Bottom") as Door
	await jump(at + Vector2(294, 664))
	steer(Vector2.UP)
	await wait(60)
	steer(Vector2.ZERO)
	ok(not bottom.is_on and player.global_position.y > at.y + 600.0, "unten ist das Gitter des Aufzugs zu")
	await jump(_room("ClockTower/Lift/Lever").global_position + Vector2(0, 16))
	await face(Vector2.UP)
	await tap("interact")
	await wait(30)
	ok(bottom.is_on, "der Hebel oben öffnet es")
	await jump(at + Vector2(294, 664))
	steer(Vector2.UP)
	for i in 120:
		await wait(1)
		if player.global_position.y < at.y + 300.0:
			break
	steer(Vector2.ZERO)
	await wait(60)
	ok(player.global_position.y < at.y + 150.0, "hinauf: %s" % str((player.global_position - at).round()))


# Auf ein Gespräch warten, das von selbst beginnt, und es zu Ende führen.
func _hear(limit := 300) -> Array[StringName]:
	var window := find("DialogWindow")
	for i in limit:
		if bool(window.call("is_open")):
			return await finish_talk()
		await wait(1)
	return []


# Gewonnene Runden bleiben gewonnen; wer stirbt, fängt bei der angefangenen wieder an.
func _check_fight_memory() -> void:
	var fight := _room("MasterClock/TimekeeperFight") as TimekeeperFight
	await jump(_room("ClockTower/TimeAnchor").global_position + Vector2(0, 14))
	await face(Vector2.UP)
	await tap("interact")
	await wait(60)
	await jump(_room("MasterClock").global_position + Vector2(168, 300))
	await wait(20)
	ok(fight.step == TimekeeperFight.Step.WAITING, "er wartet")
	steer(Vector2.UP)
	await wait(40)
	steer(Vector2.ZERO)
	await _hear()
	for i in 200:
		if fight.step == TimekeeperFight.Step.FIGHT:
			break
		await wait(1)
	var panel := (find("MissionPanel") as Node).get_node("List") as Control
	ok(not panel.visible, "im Kampf macht die Missionsliste Platz")
	fight.timekeeper.health.apply_damage(1000.0)
	await wait(10)
	ok(fight.round_index == 1 and fight.step == TimekeeperFight.Step.SLOWING, "die erste Runde ist geschafft")
	for i in 600:
		if fight.step == TimekeeperFight.Step.FIGHT:
			break
		await wait(1)
	ok(roundi(fight.timekeeper.health.get_maximum()) == 96, "die zweite beginnt, er hält jetzt %d aus" % roundi(fight.timekeeper.health.get_maximum()))
	(player.get_node("Health") as Health).apply_damage(1000.0)
	await wait(60 * 5)
	refresh()
	fight = _room("MasterClock/TimekeeperFight") as TimekeeperFight
	panel = (find("MissionPanel") as Node).get_node("List") as Control
	ok(fight.round_index == 1 and fight.has_met and panel.visible, "nach dem Tod weiter bei Runde %d, die Liste ist wieder da" % (fight.round_index + 1))
	ok(player.global_position.distance_to(_room("ClockTower/TimeAnchor").global_position) < 60.0, "erwacht am Anker vor der Treppe")
	await jump(_room("MasterClock").global_position + Vector2(168, 300))
	await wait(20)
	ok((_room("MasterClock/DialGate") as Door).is_on, "das Gitter ist wieder offen")
	var minutes := (_room("MasterClock/MinuteHand") as ClockHand).hour * 5.0
	ok(absf(minutes - 57.0) < 0.6, "die Mutteruhr steht auf 17:%02d" % roundi(minutes))
	steer(Vector2.UP)
	await wait(40)
	steer(Vector2.ZERO)
	var lines := await _hear()
	ok(lines == [&"again"], "er schimpft kürzer: %s" % str(lines))
	for number in 2:
		for i in 900:
			if fight.step == TimekeeperFight.Step.FIGHT:
				break
			await wait(1)
		_heal()
		fight.timekeeper.health.apply_damage(1000.0)
		await wait(20)
	for i in 60 * 30:
		if fight.is_done:
			break
		if bool(find("DialogWindow").call("is_open")):
			await finish_talk()
		await wait(1)
	await wait(20)
	ok(fight.is_done and _state("clock_tower") == "done" and _state("mice") == "active", "danach Freunde, der Umzug beginnt")
	ok(count("pocket_watch") == 1, "die Taschenuhr ist der Lohn")
	await _expect(&"mice", "zu Frau Funke")


# Die Mäuse: Neu laden, durch Türen, und sie warten nicht auf jemanden, der tot ist.
func _check_mice() -> void:
	var family := find("MouseFamily") as MouseFamily
	ok(family.is_following(), "die Mäuse laufen mit")
	await jump(_place("TowerDoor") + Vector2(0, 40))
	EventBus.save_requested.emit("Prüfung")
	level.call("restart", "Prüfung")
	await wait(240)
	refresh()
	family = find("MouseFamily") as MouseFamily
	var fight := _room("MasterClock/TimekeeperFight") as TimekeeperFight
	ok(fight.is_done and fight.gear.frame == TimekeeperFight.GEAR_EMPTY, "nach dem Neuladen: Der Taktgeber ist ein Freund, die Wohnung leer")
	ok(family.is_following(), "die Mäuse laufen noch immer mit")
	steer(Vector2.DOWN)
	await wait(50)
	steer(Vector2.RIGHT)
	await wait(60)
	steer(Vector2.ZERO)
	await wait(30)
	ok(family.count_visible() == 7, "im Gänsemarsch: %d" % family.count_visible())
	var worst := 0.0
	for node in family.get_children():
		if String(node.name).begins_with("Mouse"):
			worst = maxf(worst, (node as Node2D).global_position.distance_to(player.global_position))
	ok(worst < 110.0, "die letzte ist %.0f Pixel hinter der Figur" % worst)


# Zwischen dem Einzug und dem Feierabend neu laden: Die Szene kommt noch.
func _check_closing_again() -> void:
	await _event(&"mice_home")
	EventBus.save_requested.emit("Prüfung")
	level.call("restart", "Prüfung")
	await wait(200)
	refresh()
	var closing := find("ClosingTime") as ClosingTime
	await wait(120)
	ok(not closing.is_running(), "im Turm wartet der Feierabend, bis jemand in die Stadt kommt")
	await jump(_place("SparkLady") + Vector2(0, 20))
	for i in 600:
		if closing.is_running():
			break
		await wait(1)
	ok(closing.is_running() and (find("MouseFamily") as MouseFamily).mode == MouseFamily.Mode.HIDDEN, "nach dem Neuladen beginnt der Feierabend von vorn")
	var panel := (find("MissionPanel") as Node).get_node("List") as Control
	await wait(10)
	ok(not panel.visible, "in der Szene macht die Missionsliste Platz")
	for i in 60 * 30:
		if closing.step == ClosingTime.Step.DONE:
			break
		await wait(1)
	await wait(30)
	ok(_state("mice") == "done" and panel.visible, "Feierabend")
	await _expect(&"board", "in die Zeitkapsel", 0)
	EventBus.save_requested.emit("Prüfung")
	level.call("restart", "Prüfung")
	await wait(240)
	refresh()
	closing = find("ClosingTime") as ClosingTime
	await wait(120)
	ok(not closing.is_running(), "beim nächsten Mal nicht noch einmal")
	var late: Array[String] = []
	for node in get_tree().get_nodes_in_group(TownClock.GROUP):
		if (node as TownClock).minutes < 1080.0:
			late.append(String(node.get_path()))
	ok(late.is_empty(), "alle Uhren gehen wieder %s" % str(late))
	ok((find("MotherCity") as Node2D).visible and (find("TramMice") as Node2D).is_visible_in_tree() and not (_room("BoilerHouse/Furnace/Mother") as Node2D).visible, "alle sind, wo sie hingehören")
