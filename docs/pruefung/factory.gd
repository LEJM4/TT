extends "res://docs/pruefung/check_base.gd"
## Bausteine der Fabrik für sich (L4b). In der Testkammer die Werkhalle: Förderbänder, Pakete,
## Motor, Ring mit Stempel, Dampf, Pressen, Wachroboter, Zeitschloss. In der Industriezeit die
## Räume der Fabrik.
## Szene: levels/test_chamber/test_chamber.tscn oder levels/industrial_age/industrial_age.tscn

const LEVEL := "industrial_age"
## Gespräche der Fabrik, nach dem Anfang ihres Dateinamens.
const TALKS: Array[String] = ["fritzi", "spark_lady", "mother", "director", "packer", "speaker", "sign_boiler", "sign_factory", "sign_steam", "sign_office"]
const ROOMS: Array[String] = ["PackingHall", "BoilerHouse", "PressHall", "Office"]
## Raster der Wegprüfung in den Räumen, in Pixeln.
const GRID := 4.0

var _hall: Node2D


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	_hall = find("FactoryPractice") as Node2D
	if _hall != null:
		EventBus.unlock_requested.emit(1, &"stun")
		await wait(20)
		await _check_belt()
		await _check_returns()
		await _check_fast_belt()
		await _check_ring()
		await _check_stamp()
		await _check_steam()
		await _check_presses()
		await _check_robot()
		await _check_lock()
		return
	_check_skins()
	await _check_texts()
	await _check_rooms()
	await _check_doors()
	await _check_hints()
	await _check_clock()
	await _check_lost_items()
	await _check_bear()
	await _check_early_safe()
	await _check_reload()


func _at(x: float, y: float) -> Vector2:
	return _hall.global_position + Vector2(x, y)


func _energy() -> Supply:
	return player.get_node("Energy") as Supply


func _life() -> float:
	return (player.get_node("Health") as Health).current


func _heal() -> void:
	(player.get_node("Health") as Health).heal(1000.0)


# Voller Energie und mit bereitem Handschuh.
func _ready_glove() -> void:
	_energy().add(100.0)
	var stun := player.find_child("Stun", true, false) as Ability
	for i in 600:
		if stun.is_ready():
			return
		await wait(1)


func _still(node: Node) -> bool:
	return (node.get_node("Stunnable") as Stunnable).is_stunned()


# --- Werkhalle in der Testkammer --------------------------------------------------------------
func _check_belt() -> void:
	var belt := _hall.get_node("ParcelBelt/Belt") as ConveyorBelt
	var line := _hall.get_node("ParcelBelt/ParcelLine") as ParcelLine
	ok(belt.is_on and line.get_parcel_count() >= 1, "das Band läuft, %d Pakete liegen schon darauf" % line.get_parcel_count())
	var speeds: Array[float] = []
	line.process_mode = Node.PROCESS_MODE_DISABLED
	for node in line.get_children():
		node.queue_free()
	for push: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.LEFT]:
		await jump(_at(60 if push != Vector2.LEFT else 100, 88))
		steer(push)
		await wait(20)
		var from := player.global_position.x
		await wait(30)
		speeds.append((player.global_position.x - from) * 2.0)
		steer(Vector2.ZERO)
	ok(absf(speeds[0] - 60.0) < 3.0, "wer steht, fährt %.0f Pixel je Sekunde" % speeds[0])
	ok(absf(speeds[1] - 140.0) < 5.0, "wer mitläuft, %.0f" % speeds[1])
	ok(absf(speeds[2] + 20.0) < 5.0, "wer dagegen läuft, %.0f" % speeds[2])
	line.process_mode = Node.PROCESS_MODE_INHERIT
	# Seitlich hält das Geländer, durch die Lücke kommt man herunter.
	await jump(_at(80, 88))
	steer(Vector2.UP)
	await wait(24)
	ok(player.global_position.y > _at(0, 72).y, "das Geländer hält")
	await wait(40)
	steer(Vector2.ZERO)
	var off := player.global_position.y < _at(0, 72).y
	for i in 40:
		if off:
			break
		steer(Vector2.UP)
		await wait(2)
		off = player.global_position.y < _at(0, 72).y
	steer(Vector2.ZERO)
	ok(off, "durch die Lücke kommt man herunter, bei x = %.0f" % (player.global_position.x - _hall.global_position.x))
	# Pakete: Sie fahren mit und verschwinden in der Klappe.
	var seen := 0
	var most := 0
	for i in 60 * 12:
		await wait(1)
		most = maxi(most, line.get_parcel_count())
		if i % 60 == 0:
			seen += 1
	ok(most <= line.settings.limit and line.get_parcel_count() >= 1, "höchstens %d Pakete zugleich, jetzt %d" % [most, line.get_parcel_count()])


func _check_returns() -> void:
	var notices: Array[String] = []
	var hear := func(kind: String, title: String) -> void: notices.append(kind + ": " + title)
	EventBus.notice_requested.connect(hear)
	await jump(_at(215, 88))
	for i in 200:
		await wait(1)
		if not notices.is_empty():
			break
	await wait(80)
	EventBus.notice_requested.disconnect(hear)
	ok(not notices.is_empty() and player.global_position.distance_to(_at(150, 134)) < 6.0, "am Ende: %s, wieder am Anfang bei %s" % [", ".join(notices), player.global_position - _hall.global_position])


func _check_fast_belt() -> void:
	var belt := _hall.get_node("FastBelt/Belt") as ConveyorBelt
	var motor := _hall.get_node("FastBelt/Motor") as Machine
	await jump(_at(64, 334))
	Input.action_press("sprint")
	steer(Vector2.UP)
	await wait(120)
	steer(Vector2.ZERO)
	Input.action_release("sprint")
	ok(player.global_position.y > _at(0, 250).y, "gegen das schnelle Band kommt auch im Sprint niemand an")
	await wait(90)
	await jump(_at(70, 334))
	await _ready_glove()
	await tap("ability_3")
	await wait(20)
	ok(_still(motor) and not belt.is_on, "der Blitz hält den Motor an, das Band steht")
	steer(Vector2.UP)
	await wait(150)
	steer(Vector2.ZERO)
	ok(player.global_position.y < _at(0, 172).y, "in drei Sekunden ist man zu Fuss oben, bei y = %.0f" % (player.global_position.y - _hall.global_position.y))
	await jump(_at(150, 250))
	for i in 240:
		if belt.is_on:
			break
		await wait(1)
	ok(belt.is_on, "danach läuft es wieder")


func _check_ring() -> void:
	var stamp := _hall.get_node("Ring/Stamp") as Press
	stamp.process_mode = Node.PROCESS_MODE_DISABLED
	await jump(_at(300, 306))
	var corners := [_at(216, 306), _at(216, 186), _at(344, 186), _at(344, 306)]
	var start := Engine.get_physics_frames()
	var worst := 0
	var stood := 0
	var last := player.global_position
	for round_ in 2:
		for i in corners.size():
			var goal: Vector2 = corners[i]
			for k in 600:
				await wait(1)
				stood = stood + 1 if player.global_position.distance_to(last) < 0.2 else 0
				worst = maxi(worst, stood)
				last = player.global_position
				if player.global_position.distance_to(goal) < 14.0:
					break
			if player.global_position.distance_to(goal) >= 14.0:
				ok(false, "auf dem Ring hängen geblieben vor Ecke %d bei %s" % [i, player.global_position - _hall.global_position])
				stamp.process_mode = Node.PROCESS_MODE_INHERIT
				return
	var time := (Engine.get_physics_frames() - start) / 60.0
	ok(worst < 20, "zwei Runden auf dem Ring in %.1f s, längster Halt %.2f s" % [time, worst / 60.0])
	# Auch die Pakete kommen um jede Ecke.
	await jump(_at(280, 250))
	var line := _hall.get_node("Ring/ParcelRing") as ParcelLine
	await wait(60 * 12)
	var stuck := 0
	var places := {}
	for node in line.get_children():
		places[node] = (node as Node2D).global_position
	await wait(60)
	for node: Node in places:
		if is_instance_valid(node) and (node as Node2D).global_position.distance_to(places[node]) < 20.0:
			stuck += 1
	ok(places.size() == line.settings.limit and stuck == 0, "%d Pakete kreisen, %d hängen" % [places.size(), stuck])
	stamp.process_mode = Node.PROCESS_MODE_INHERIT


func _check_stamp() -> void:
	var stamp := _hall.get_node("Ring/Stamp") as Press
	_heal()
	var before := _life()
	var sent := [0]
	var count := func(_actor: Node) -> void: sent[0] += 1
	stamp.get_node("SendBack").connect("sent", count)
	await jump(_at(280, 350))
	while stamp.phase != Press.Phase.UP:
		await wait(1)
	# Unter dem Stempel festgehalten, bis er kommt.
	for i in 300:
		if sent[0] > 0:
			break
		if stamp.phase != Press.Phase.DOWN and stamp.phase != Press.Phase.LIFT:
			player.global_position = stamp.global_position
		await wait(1)
	steer(Vector2.ZERO)
	await wait(80)
	ok(sent[0] == 1 and _life() == before and player.global_position.distance_to(_at(280, 350)) < 6.0, "der Stempel schickt zurück, ohne wehzutun, nach %s" % (player.global_position - _hall.global_position))
	stamp.get_node("SendBack").disconnect("sent", count)
	var line := _hall.get_node("Ring/ParcelRing") as ParcelLine
	await wait(60 * 8)
	var stamped := 0
	for node in line.get_children():
		if (node as Parcel).is_stamped:
			stamped += 1
	ok(stamped > 0, "%d Pakete tragen einen Stempel" % stamped)


func _check_steam() -> void:
	var first := _hall.get_node("Steam/Vent1") as SteamVent
	var steady := _hall.get_node("Steam/VentSteady") as SteamVent
	_heal()
	# Von links hineinlaufen, während es zischt: ein halbes Herz und zurück.
	await jump(_at(398, 74))
	while not (first.phase == SteamVent.Phase.BLOW and first.is_on):
		await wait(1)
	var before := _life()
	steer(Vector2.RIGHT)
	var pushed := false
	for i in 60:
		await wait(1)
		if _life() < before:
			steer(Vector2.ZERO)
			await wait(16)
			pushed = player.global_position.x < first.global_position.x - 10.0
			break
	steer(Vector2.ZERO)
	ok(before - _life() == 10.0 and pushed, "heisser Dampf: %d Schaden, zurückgestossen" % roundi(before - _life()))
	# In der Ruhe kommt man gehend vorbei.
	_heal()
	await jump(_at(398, 74))
	before = _life()
	while first.phase == SteamVent.Phase.REST:
		await wait(1)
	while first.phase != SteamVent.Phase.REST:
		await wait(1)
	await wait(12)
	steer(Vector2.RIGHT)
	await wait(36)
	steer(Vector2.ZERO)
	ok(_life() == before and player.global_position.x > first.global_position.x + 10.0, "in der Ruhe kommt man vorbei")
	# Die letzte zischt immer: nur mit dem Stun.
	await jump(_at(560, 74))
	await wait(60 * 5)
	ok(steady.is_on, "die letzte Düse zischt ohne Pause")
	await _ready_glove()
	before = _life()
	await tap("ability_3")
	await wait(4)
	ok(_still(steady) and not steady.is_on, "der Blitz dreht ihr das Ventil zu")
	steer(Vector2.RIGHT)
	await wait(50)
	steer(Vector2.ZERO)
	ok(_life() == before and player.global_position.x > steady.global_position.x + 12.0, "dann kommt man vorbei")
	await wait(60 * 4)
	ok(steady.is_on, "danach zischt sie wieder")


func _check_presses() -> void:
	var press := _hall.get_node("Presses/PressA") as Press
	var block := press.get_node("Block/CollisionShape2D") as CollisionShape2D
	_heal()
	await jump(press.global_position + Vector2(-34, 0))
	while press.phase != Press.Phase.LIFT:
		await wait(1)
	steer(Vector2.RIGHT)
	await wait(24)
	steer(Vector2.ZERO)
	var before := _life()
	for i in 200:
		await wait(1)
		if _life() < before:
			break
	await wait(14)
	ok(before - _life() == 20.0 and not press.covers(player.global_position), "die Presse: %d Schaden, hinausgestossen" % roundi(before - _life()))
	var solid := not block.disabled
	for i in 200:
		await wait(1)
		solid = solid or not block.disabled
	ok(solid, "unten ist sie fest wie eine Wand")
	# Mit dem Stun drunter durch.
	_heal()
	await jump(press.global_position + Vector2(-34, 0))
	await _ready_glove()
	while press.phase != Press.Phase.UP:
		await wait(1)
	before = _life()
	await tap("ability_3")
	await wait(4)
	steer(Vector2.RIGHT)
	await wait(56)
	steer(Vector2.ZERO)
	ok(press.is_still() and _life() == before and player.global_position.x > press.global_position.x + 24.0, "steht sie still, geht man drunter durch")
	await wait(60 * 4)
	# Über dem Band: Wer stehen bleibt, wird hineingetragen.
	var over := _hall.get_node("Presses/PressC") as Press
	_heal()
	await jump(_at(436, 290))
	for i in 300:
		await wait(1)
		if player.global_position.x > over.global_position.x + 40.0:
			break
	ok(player.global_position.x > over.global_position.x + 30.0, "das Band trägt unter der dritten Presse durch, Schaden %d" % roundi(100.0 - _life()))


func _check_robot() -> void:
	var robot := _hall.get_node("Watch/WatchRobot") as Enemy
	_heal()
	var shouts := [0]
	robot.alerted.connect(func() -> void: shouts[0] += 1)
	var shots := [0]
	var hear := func(_s: PackedScene, _o: Vector2, _d: Vector2, _st: Resource, mask: int) -> void:
		if mask == 8:
			shots[0] += 1
	EventBus.projectile_requested.connect(hear)
	await jump(_at(726, 286))
	var before := _life()
	for i in 60 * 8:
		await wait(1)
		if _life() < before:
			break
	ok(shouts[0] >= 1 and shots[0] >= 1 and before - _life() == 10.0, "der Wachroboter ruft HALT und trifft mit einer Niete, %d Schaden" % roundi(before - _life()))
	await _ready_glove()
	await jump(robot.global_position + Vector2(0, 30))
	await tap("ability_3")
	await wait(4)
	ok(robot.is_stunned(), "der Blitz hält ihn an")
	var stood := 0
	while is_instance_valid(robot) and robot.is_stunned():
		stood += 1
		await wait(1)
	ok(absf(stood / 60.0 - 1.9) < 0.2, "zwei Sekunden lang (%.1f s)" % (stood / 60.0))
	EventBus.projectile_requested.disconnect(hear)
	# Eine Presse macht auch ihn platt.
	var press := _hall.get_node("Presses/PressB") as Press
	robot.process_mode = Node.PROCESS_MODE_DISABLED
	await jump(_at(600, 330))
	while press.phase != Press.Phase.UP:
		await wait(1)
	robot.global_position = press.global_position
	robot.process_mode = Node.PROCESS_MODE_INHERIT
	robot.brain.process_mode = Node.PROCESS_MODE_DISABLED
	robot.velocity = Vector2.ZERO
	var coins := count("coin")
	for i in 240:
		await wait(1)
		if not is_instance_valid(robot) or robot.is_dead:
			break
	ok(not is_instance_valid(robot) or robot.is_dead, "eine Presse macht auch ihn platt")
	await wait(90)
	await jump(press.global_position + Vector2(-40, 0))
	await gather(press.global_position, 60.0)
	ok(count("coin") - coins == 3, "er lässt %d Münzen fallen" % (count("coin") - coins))


func _check_lock() -> void:
	var lock := _hall.get_node("LockCorner/TimeLock") as TimeLock
	var bars := _hall.get_node("LockCorner/Bars") as Door
	await jump(_at(640, 396))
	ok(not lock.is_on and not bars.is_on, "das Zeitschloss ist zu")
	await _ready_glove()
	while absf(lock.hours_to_goal()) < 3.0:
		await wait(1)
	await tap("ability_3")
	await wait(4)
	ok(lock.misses == 1 and not lock.is_on, "daneben: %.1f Stunden, es bleibt zu" % lock.hours_to_goal())
	var hour := lock.get_hour()
	await wait(60)
	ok(lock.get_hour() == hour, "der Zeiger steht so lange")
	await wait(60 * 4)
	ok(lock.get_hour() != hour, "danach läuft er weiter")
	await _ready_glove()
	while not lock.is_right() or lock.hours_to_goal() < 0.0:
		await wait(1)
	await tap("ability_3")
	await wait(20)
	ok(lock.is_on and bars.is_on, "auf der Sechs geht es auf, das Gitter auch")
	await wait(60 * 4)
	ok(lock.is_on and bars.is_on, "und bleibt offen")


# --- In der Industriezeit: die Räume der Fabrik ------------------------------------------------
func _state(mission: String) -> String:
	return String(GameState.get_mission_state(LEVEL, mission).get("state", ""))


func _place(node_name: String) -> Vector2:
	return (find(node_name) as Node2D).global_position


func _room(path: String) -> Node2D:
	return level.get_node(path) as Node2D


# Neue Skins müssen feine Bilder haben, sonst zeigt die Figur halbe.
func _check_skins() -> void:
	var coarse: Array[String] = []
	var count_views := 0
	for room in ROOMS:
		for node in _room(room).find_children("*", "", true, false):
			var view := node as CharacterView
			if view == null or view.skin == null:
				continue
			count_views += 1
			if view.skin.pixel_density != 2 and not coarse.has(view.skin.resource_path.get_file()):
				coarse.append(view.skin.resource_path.get_file())
	ok(coarse.is_empty() and count_views >= 7, "%d Figuren in den Räumen mit feinen Bildern %s" % [count_views, str(coarse) if not coarse.is_empty() else ""])


func _check_texts() -> void:
	var list := load("res://data/missions/%s.tres" % LEVEL) as MissionList
	ok(list.check().is_empty(), "Missionen-Datei ohne Fehler: %s" % str(list.check()))
	var hints := load("res://data/hints/levels/%s.tres" % LEVEL) as HintList
	ok(hints.check().is_empty(), "Tipp-Liste ohne Fehler: %s" % str(hints.check()))
	var label := find("DialogWindow").get_node("Root/Box/Text") as Label
	var lines := 0
	for file in DirAccess.get_files_at("res://data/dialogs"):
		if not TALKS.any(func(start: String) -> bool: return file.begins_with(start)):
			continue
		var dialog := load("res://data/dialogs".path_join(file)) as DialogData
		ok(dialog != null and dialog.check().is_empty(), "%s ohne Fehler" % file)
		for line in dialog.lines:
			lines += 1
			await _measure(label, line.text, "%s, Zeile %s" % [file, line.id])
	for hint in hints.hints:
		await _measure(label, hint.text.replace(HintData.DIRECTION, "weit nach rechts unten"), "Tipp %s" % hint.id)
	ok(lines > 40, "%d Gesprächszeilen und %d Tipps gemessen" % [lines, hints.hints.size()])


func _measure(label: Label, text: String, where: String) -> void:
	label.text = text
	await get_tree().process_frame
	if label.get_line_count() > 3:
		ok(false, "%s braucht %d Zeilen" % [where, label.get_line_count()])
	for character in HintData.UNKNOWN_CHARACTERS:
		if text.contains(character):
			ok(false, "%s enthält %s" % [where, character])


# Alle Felder, die eine Figur in einem Raum von start aus erreicht. on_belts: Darf sie dabei über
# Bänder? Ob ein Band sie woandershin trägt, zählt hier nicht.
func _reach(room: Node2D, start: Vector2, on_belts: bool) -> Dictionary:
	var space := room.get_world_2d().direct_space_state
	var shape := RectangleShape2D.new()
	shape.size = Vector2(11.0, 11.0)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = player.collision_mask
	var skip: Array[RID] = [player.get_rid()]
	for node in level.find_children("*", "CharacterBody2D", true, false):
		skip.append((node as CharacterBody2D).get_rid())
	for node in level.find_children("Block", "StaticBody2D", true, false):
		# Eine Presse ist nur unten fest.
		skip.append((node as StaticBody2D).get_rid())
	query.exclude = skip
	var belts: Array[Rect2] = []
	if not on_belts:
		for node in room.find_children("*", "ConveyorBelt", true, false):
			var belt := node as ConveyorBelt
			var way := ConveyorBelt.VECTORS[belt.direction] * belt.length
			var side := Vector2(0.0, ConveyorBelt.WIDTH) if way.y == 0.0 else Vector2(ConveyorBelt.WIDTH, 0.0)
			belts.append(Rect2(belt.global_position - side * 0.5, way + side).abs())
	var first := Vector2i((start / GRID).round())
	var seen := {first: true}
	var open: Array[Vector2i] = [first]
	while not open.is_empty() and seen.size() < 40000:
		var cell: Vector2i = open.pop_back()
		for step: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			if seen.has(next):
				continue
			var point := Vector2(next) * GRID + room.global_position
			if belts.any(func(rect: Rect2) -> bool: return rect.has_point(point)):
				continue
			query.transform = Transform2D(0.0, point)
			if not space.intersect_shape(query, 1).is_empty():
				continue
			seen[next] = true
			open.append(next)
	return seen


func _has_cell(seen: Dictionary, x: float, y: float) -> bool:
	var cell := Vector2i((Vector2(x, y) / GRID).round())
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			if seen.has(cell + Vector2i(dx, dy)):
				return true
	return false


func _check_rooms() -> void:
	var starts := {"PackingHall": Vector2(264, 474), "BoilerHouse": Vector2(344, 84), "PressHall": Vector2(64, 200), "Office": Vector2(152, 176)}
	for room_name: String in ROOMS:
		var room := _room(room_name) as Room
		await jump(room.global_position + (starts[room_name] as Vector2))
		await wait(10)
		var seen := _reach(room, starts[room_name], true)
		var outside: Array[Vector2i] = []
		for cell: Vector2i in seen:
			if not Rect2(Vector2(4, 4), Vector2(room.size) - Vector2(8, -6)).has_point(Vector2(cell) * GRID):
				outside.append(cell * int(GRID))
		ok(outside.is_empty() and seen.size() > 1000, "%s: dicht, %d Felder begehbar %s" % [room.title, seen.size(), str(outside.slice(0, 4)) if not outside.is_empty() else ""])
	# Die Packhalle ohne Bänder: Jede Ecke ist für sich.
	var hall := _room("PackingHall")
	await jump(hall.global_position + Vector2(264, 474))
	var low := _reach(hall, Vector2(264, 474), false)
	ok(_has_cell(low, 470, 402) and _has_cell(low, 200, 480), "unten kommt man zu Fuss zur Stechuhr und zum Rolltor")
	for spot: Array in [["zur Mitte", 300, 310], ["zu den Fundsachen", 136, 416], ["nach oben", 130, 140], ["auf die Insel", 290, 110], ["zu Band 4", 410, 130]]:
		ok(not _has_cell(low, spot[1], spot[2]), "aber nicht %s" % spot[0])
	var middle := _reach(hall, Vector2(300, 310), false)
	ok(_has_cell(middle, 72, 338) and _has_cell(middle, 392, 314) and _has_cell(middle, 186, 304) and not _has_cell(middle, 130, 140), "in der Mitte: Motor, Packer und Säule, nach oben nur mit Band 2")
	var top := _reach(hall, Vector2(130, 140), false)
	ok(_has_cell(top, 190, 130) and not _has_cell(top, 290, 110) and not _has_cell(top, 410, 130), "oben links endet es an Band 3")
	var all := _reach(hall, Vector2(264, 474), true)
	ok(_has_cell(all, 290, 110) and _has_cell(all, 410, 130) and _has_cell(all, 136, 416), "mit den Bändern kommt man überallhin")
	# Das Presswerk: Der Vorraum hängt nur an Band 5 und an der Abkürzung.
	var press := _room("PressHall")
	await jump(press.global_position + Vector2(64, 200))
	var walk_in := _reach(press, Vector2(64, 200), false)
	ok(_has_cell(walk_in, 490, 140) and _has_cell(walk_in, 430, 82) and not _has_cell(walk_in, 70, 90), "Presswerk: zu Fuss ins Lager und zur Truhe, in den Vorraum nur mit Band 5")
	var boiler := _room("BoilerHouse")
	await jump(boiler.global_position + Vector2(344, 84))
	var house := _reach(boiler, Vector2(344, 84), true)
	ok(_has_cell(house, 236, 258) and _has_cell(house, 188, 316) and _has_cell(house, 368, 318) and not _has_cell(house, 148, 360), "Kesselhaus: zu Mama, zum Hebel, in die Nische; das Gitter ist zu")


# Jeder Durchgang von Fabrik und Uhrturm hat ein Ziel, und wo man ankommt, ist Platz.
func _check_doors() -> void:
	var count_doors := 0
	var bad: Array[String] = []
	var space := player.get_world_2d().direct_space_state
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12.0, 12.0)
	for node in level.find_children("*", "Passage", true, false):
		var passage := node as Passage
		count_doors += 1
		var goal: Variant = passage.get_target_position()
		if not goal is Vector2:
			bad.append("%s ohne Ziel" % passage.get_path())
			continue
		var query := PhysicsShapeQueryParameters2D.new()
		query.shape = shape
		query.transform = Transform2D(0.0, goal as Vector2)
		query.collision_mask = player.collision_mask
		var skip: Array[RID] = [player.get_rid()]
		for body in level.find_children("*", "CharacterBody2D", true, false):
			skip.append((body as CharacterBody2D).get_rid())
		query.exclude = skip
		if not space.intersect_shape(query, 1).is_empty():
			bad.append("%s: Ziel nicht frei" % passage.get_path())
		query.collide_with_areas = true
		query.collide_with_bodies = false
		query.collision_mask = 0xFFFFFFFF
		for hit in space.intersect_shape(query, 16):
			if hit["collider"] is Passage:
				bad.append("%s: landet in einem Durchgang" % passage.get_path())
	ok(bad.is_empty() and count_doors == 15, "%d Durchgänge mit freiem Ziel %s" % [count_doors, str(bad) if not bad.is_empty() else ""])
	ok(not (find("PackingDoor") as Door).is_on and not (find("BoilerDoor") as Door).is_on, "am Anfang sind beide Hallentore zu")


func _expect(id: StringName, text: String, place := 0) -> void:
	await wait(20)
	var hints: Array = find("HintGuide").call("valid_hints", player)
	var found: StringName = (hints[place] as HintData).id if hints.size() > place else &""
	ok(found == id, "Tipp %s: %s" % [text, found])


func _event(which: StringName) -> void:
	EventBus.mission_event.emit(which, 1)
	await wait(8)


func _check_hints() -> void:
	await jump(Vector2(816, 420))
	var bag := player.get_node("Inventory") as Inventory
	await _event(&"fritzi_met")
	await _event(&"funke_met")
	bag.add(load("res://data/items/copper_coil.tres"), 6)
	await wait(5)
	EventBus.mission_hand_in_requested.emit(1, &"copper")
	await wait(5)
	await _event(&"yard_still")
	await _event(&"gate_opened")
	ok(_state("find_mother").is_empty(), "vor dem Fabrikhof beginnt Fritzis Mama noch nicht")
	await _event(&"factory_entered")
	ok(_state("find_mother") == "active", "danach von selbst")
	await _expect(&"packing", "in die Packhalle")
	await _event(&"packing_entered")
	await _expect(&"coal", "mit der Kohle weiter")
	await _event(&"boiler_reached")
	await _expect(&"mother", "ins Kesselhaus")
	await _event(&"mother_met")
	await wait(20)
	ok(count("punch_card") == 1 and count("sandwich") == 1 and _state("director") == "active" and _state("lunch") == "ready", "Karte und Brot sind da, zwei Missionen beginnen")
	await _expect(&"time_clock", "zur Stechuhr")
	await _expect(&"lunch", "danach das Brot", 1)


# Ohne Karte schüttelt sich die Stechuhr nur; der Hebel öffnet zwei Türen und schliesst sie wieder.
func _check_clock() -> void:
	var bag := player.get_node("Inventory") as Inventory
	var clock := _room("PackingHall/PressDoor/TimeClock") as Deposit
	var door := _room("PackingHall/PressDoor/Door") as Door
	bag.remove(load("res://data/items/punch_card.tres"), 1)
	await jump(clock.global_position + Vector2(0, 14))
	await face(Vector2.UP)
	await tap("interact")
	await wait(4)
	ok(not clock.is_on and not door.is_on and (clock.get_node("NeedHint") as CanvasItem).visible, "ohne Karte bleibt das Rolltor zu, ein Bild zeigt, was fehlt")
	var lever := _room("BoilerHouse/YardDoor/Lever")
	var gate := _room("BoilerHouse/YardDoor/Gate") as Door
	await jump(lever.global_position + Vector2(0, -15))
	await face(Vector2.DOWN)
	await tap("interact")
	await wait(20)
	ok(gate.is_on and (find("BoilerDoor") as Door).is_on, "der Hebel öffnet Gitter und Hoftor")
	await tap("interact")
	await wait(20)
	ok(not gate.is_on and not (find("BoilerDoor") as Door).is_on, "und schliesst sie wieder")
	await tap("interact")
	await wait(20)


# Verlorenes liegt nach ein paar Sekunden wieder da.
func _check_lost_items() -> void:
	var bag := player.get_node("Inventory") as Inventory
	var card := _room("PackingHall/LostCard") as LostItem
	await jump(card.global_position + Vector2(-60, 30))
	await wait(60 * 7)
	ok(card.is_lying() and count("punch_card") == 0, "die verlorene Stechkarte liegt vor der Stechuhr")
	await gather(card.global_position, 40.0)
	await wait(20)
	ok(count("punch_card") == 1, "aufgehoben")
	bag.remove(load("res://data/items/sandwich.tres"), 1)
	var bread := _room("BoilerHouse/LostSandwich") as LostItem
	await jump(bread.global_position + Vector2(0, 40))
	await wait(60 * 7)
	ok(bread.is_lying(), "bei Mama liegt ein neues Pausenbrot")
	await gather(bread.global_position, 40.0)
	await wait(20)
	ok(_state("lunch") == "ready", "das Brot für Fritzi ist wieder dabei")
	var key := _room("Office/LostKey") as LostItem
	ok(not key.is_lying() and not key.can_process(), "der Turmschlüssel liegt nicht vorzeitig herum")


# Der Bär passt in keine Halle: Er wartet draussen und ist wieder da, auch wenn man woanders herauskommt.
func _check_bear() -> void:
	await jump(_place("PackingDoor") + Vector2(0, 40))
	GameState.join_companion(&"bear", 1, player.global_position + Vector2(-30, 14))
	# Er gibt gleich einen Tipp; der muss erst zu Ende sein.
	await wait(420)
	await finish_talk()
	await wait(60)
	var bear := get_tree().get_first_node_in_group("companions") as Companion
	ok(bear != null and bear.global_position.distance_to(player.global_position) < 80.0, "der Bär ist dabei")
	if bear == null:
		return
	EventBus.switch_changed.emit(&"factory_gate", 4711, true)
	await wait(30)
	for i in 120:
		var off := _place("PackingDoor").x - player.global_position.x
		steer(Vector2(signf(off), 0.0) if absf(off) > 3.0 else Vector2.UP)
		await wait(1)
		if player.global_position.x > 1500.0:
			break
	steer(Vector2.ZERO)
	await wait(120)
	ok(player.global_position.x > 1500.0 and bear.global_position.x < 1400.0, "in der Packhalle ist er nicht dabei: Figur bei %s, Bär bei %s" % [str(player.global_position.round()), str(bear.global_position.round())])
	await finish_talk()
	await jump(_room("BoilerHouse").global_position + Vector2(148, 320))
	await wait(60)
	for i in 120:
		steer(Vector2.DOWN)
		await wait(1)
		if player.global_position.x < 1400.0:
			break
	steer(Vector2.ZERO)
	await wait(150)
	ok(player.global_position.x < 1400.0 and bear.global_position.distance_to(player.global_position) < 110.0 and bear.visible, "kommt man am Kesselhaus heraus, ist er wieder da: %.0f Pixel" % bear.global_position.distance_to(player.global_position))


# Wer den Tresor öffnet, bevor er mit dem Direktor spricht, muss es nicht noch einmal tun.
func _check_early_safe() -> void:
	EventBus.unlock_requested.emit(1, &"stun")
	await wait(10)
	await _event(&"press_hall_open")
	await _expect(&"office", "zum Büro")
	await _event(&"office_open")
	await _expect(&"boss", "zum Direktor")
	var office := _room("Office")
	var lock := _room("Office/SafeLock") as TimeLock
	await jump(office.global_position + Vector2(208, 80))
	for attempt in 5:
		if lock.is_on:
			break
		await _ready_glove()
		while lock.is_right():
			await wait(1)
		while not lock.is_right():
			await wait(1)
		await tap("ability_3")
		await wait(8)
	await wait(50)
	ok(lock.is_on and (_room("Office/Safe") as Door).is_on and _state("tower_key").is_empty(), "der Tresor ist offen, bevor der Direktor davon spricht")
	await jump(office.global_position + Vector2(222, 116))
	await gather(_room("Office/Safe").global_position, 80.0)
	ok(count("tower_key") == 1, "der Schlüssel ist eingesteckt")
	await _event(&"director_met")
	await wait(40)
	ok(_state("director") == "done" and _state("tower_key") == "done", "nach dem Gespräch gilt beides gleich: %s" % _state("tower_key"))
	await _expect(&"lunch", "nur das Brot ist noch offen")
	await _expect(&"tower", "danach der Uhrturm", 1)


func _check_reload() -> void:
	var clock := _room("PackingHall/PressDoor/TimeClock") as Deposit
	await jump(clock.global_position + Vector2(0, 14))
	await face(Vector2.UP)
	await tap("interact")
	await wait(30)
	ok(clock.is_on, "gestempelt")
	var coins := count("coin")
	EventBus.save_requested.emit("Prüfung")
	level.call("restart", "Prüfung")
	await wait(240)
	refresh()
	ok((_room("PackingHall/PressDoor/Door") as Door).is_on and (_room("PackingHall/PressDoor/TimeClock") as Deposit).is_on, "nach dem Neuladen: Rolltor offen, die Karte steckt")
	ok((find("BoilerDoor") as Door).is_on and (_room("BoilerHouse/YardDoor/Gate") as Door).is_on, "Kesselhaus und Gitter offen")
	var lock := _room("Office/SafeLock") as TimeLock
	ok(lock.is_on and (_room("Office/Safe") as Door).is_on and lock.get_hour() == 6.0, "der Tresor ist offen, seine Uhr steht auf sechs")
	await jump(_room("Office").global_position + Vector2(222, 130))
	await wait(60)
	await gather(_room("Office/Safe").global_position, 80.0)
	ok(count("tower_key") == 1 and count("coin") == coins, "es fällt nichts noch einmal heraus")
	ok(_state("tower_key") == "done" and _state("lunch") == "ready", "die Missionen stehen, wie sie waren")
	ok(not bool(find("DialogWindow").call("is_open")), "keine Durchsage kommt noch einmal")
