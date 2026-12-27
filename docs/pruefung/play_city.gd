extends "res://docs/pruefung/check_base.gd"
## Spielt die Industriestadt einmal mit echten Tasten durch (L4a): Landung, Fritzi, Frau Funke,
## Schrottplatz mit Magnetkran, der erste Funke, das Fabriktor, zurück zur Zeitkapsel. In der
## Fabrik geht es mit play_factory.gd weiter.
## Angaben:
##   ganz    dazu alle Leute, die Zeitungen, Denkmal, Schilder und Truhen
##   direkt  erst zu Frau Funke, dann zu Fritzi, und das Tor vor den drei Maschinen
##   sterben auf dem Schrottplatz einmal sterben, danach geht es weiter
##   mensch  auf dem Schrottplatz an jeder Spule kurz stehen bleiben und sich umsehen
## Szene: levels/industrial_age/industrial_age.tscn

## Leute, die nur etwas erzählen: Knoten, Zeilen beim ersten Mal, von wo man sie anspricht.
const PEOPLE: Array = [["Conductor", 3, Vector2(0, 17)], ["Detective", 3, Vector2(0, 17)], ["Gardener", 2, Vector2(0, 17)],
	["Baker", 2, Vector2(0, 17)], ["PorterLeft", 2, Vector2(0, 17)], ["PorterRight", 1, Vector2(0, 17)]]

var _hits := 0
var _drops := 0


func run() -> void:
	avoid_enemies = true
	var health := player.get_node("Health") as Health
	var last := [health.current]
	health.changed.connect(func(current: float, _maximum: float) -> void:
		if current < last[0]: _hits += 1
		last[0] = current)
	(find("MagnetCrane") as MagnetCrane).struck.connect(func(_at: Vector2) -> void: _drops += 1)
	ok(not GameState.is_unlocked(&"stun"), "am Anfang kein Stun")
	ok(_state("find_fritzi") == "active" and _state("copper").is_empty(), "am Anfang: Fünf vor sechs")
	ok(player.global_position.distance_to(_place("TimeCapsule")) < 60.0, "gelandet bei %s" % str(player.global_position.round()))
	EventBus.unlock_requested.emit(1, &"ranged")
	EventBus.unlock_requested.emit(1, &"dash")
	await wait(200)
	find("DayNightClock").call("skip_to_next_phase")
	if _has("direkt"):
		await walk(_place("SparkLady") + Vector2(0, 17), "gleich zu Frau Funke", 4.0, true)
		var early := await chat()
		ok(early == [&"bites", &"busy"] and _state("copper").is_empty(), "sie schickt zu Fritzi: %s" % str(early))
	if _has("ganz"):
		await _signs()
	await _fritzi()
	if _has("ganz"):
		await _people()
		await _papers()
	await _copper()
	if _has("direkt"):
		await _gate()
		ok(_state("first_spark") == "done", "wer das Tor schafft, muss nicht zurück in den Hof")
	else:
		await _first_spark()
		await _gate()
	if _has("ganz"):
		await _chests()
	await _leave()


func _has(word: String) -> bool:
	return OS.get_cmdline_user_args().has(word)


func _state(mission: String) -> String:
	return String(GameState.get_mission_state("industrial_age", mission).get("state", ""))


func _place(node_name: String) -> Vector2:
	return (find(node_name) as Node2D).global_position


func _fritzi() -> void:
	await walk(_place("Fritzi") + Vector2(0, 17), "zu Fritzi", 4.0, true)
	var focus := [0]
	var count_focus := func(_id: int, _point: Vector2, is_on: bool) -> void: focus[0] += 1 if is_on else 0
	EventBus.camera_focus_changed.connect(count_focus)
	var lines := await chat()
	EventBus.camera_focus_changed.disconnect(count_focus)
	ok(lines.size() == 6 and _state("find_fritzi") == "done" and _state("copper") == "active", "Fritzi erzählt: %s" % str(lines))
	ok(focus[0] == 1, "dabei blickt die Kamera zur Turmuhr")
	lines = await chat()
	ok(lines == [&"where", &"sell"], "danach: %s" % str(lines))


func _copper() -> void:
	await walk(_place("SparkLady") + Vector2(0, 17), "zu Frau Funke", 4.0, true)
	var lines := await chat()
	ok(lines.size() == 5 and lines[0] == &"glove", "Frau Funke braucht Kupfer: %s" % str(lines))
	lines = await chat()
	ok(lines == [&"where", &"red"], "sie wartet: %s" % str(lines))
	await walk(Vector2(368, 332), "zum Schrottplatz", 6.0, true)
	if _has("sterben"):
		await _die()
	_hits = 0
	_drops = 0
	var start := seconds()
	for step in 12:
		var next: Node2D = null
		for index in range(1, 7):
			var coil := find("CopperCoil%d" % index) as Node2D
			if coil == null or coil.is_queued_for_deletion():
				continue
			if next == null or coil.global_position.distance_to(player.global_position) < next.global_position.distance_to(player.global_position):
				next = coil
		if next == null:
			break
		var label := String(next.name)
		await walk(next.global_position, "zu %s" % label, 4.0)
		await wait(randi_range(35, 75) if _has("mensch") else 6)
		print("         Spulen %d, Leben %d, Schrott gefallen %d" % [count("copper_coil"), (player.get_node("Health") as Health).current, _drops])
	ok(count("copper_coil") == 6 and _state("copper") == "ready", "alle sechs beisammen nach %.0f s, %d Treffer, %d Mal fiel Schrott" % [seconds() - start, _hits, _drops])
	await walk(_place("SparkLady") + Vector2(0, 17), "zurück zu Frau Funke", 4.0, true)
	lines = await chat([1])
	ok(_state("copper") == "done" and count("copper_coil") == 0 and GameState.is_unlocked(&"stun"), "abgegeben, der Stun ist frei: %s" % str(lines))
	ok(_state("first_spark") == "active" and _state("factory_gate") == "active", "jetzt der erste Funke und das Tor")


func _die() -> void:
	await walk(_place("CopperCoil5"), "eine Spule holen", 4.0)
	await wait(6)
	var before := count("copper_coil")
	(player.get_node("Health") as Health).apply_damage(1000.0)
	await wait(60 * 5)
	refresh()
	ok(is_instance_valid(player) and count("copper_coil") == before and _state("copper") == "active", "gestorben und erwacht bei %s, %d Spule noch da" % [str(player.global_position.round()), count("copper_coil")])
	(find("MagnetCrane") as MagnetCrane).struck.connect(func(_at: Vector2) -> void: _drops += 1)
	await walk(Vector2(368, 332), "wieder zum Schrottplatz", 6.0, true)


func _glove_ready() -> void:
	var stun := player.find_child("Stun", true, false) as Ability
	var energy := player.get_node("Energy") as Supply
	for i in 1800:
		if stun.is_ready() and energy.current >= stun.stats.cost:
			return
		await wait(1)


func _first_spark() -> void:
	await walk((_place("MachineFan") + _place("MachineGears")) * 0.5 + Vector2(0, -16), "zwischen die Maschinen", 3.0)
	await _glove_ready()
	await tap("ability_3")
	await wait(10)
	ok(_state("first_spark") == "done", "alle drei stehen still")
	await walk(_place("SparkLady") + Vector2(0, 17), "zu Frau Funke", 4.0)
	var lines := await chat()
	ok(lines == [&"quiet", &"gate"], "sie staunt: %s" % str(lines))


func _gate() -> void:
	var barrier := find("GateBarrier") as Door
	await walk(Vector2(700, 402), "zum Fabriktor", 6.0, true)
	await walk(_place("Fritzi") + Vector2(0, 17), "zu Fritzi", 4.0)
	var lines := await chat()
	ok(lines == [&"glove", &"both", &"jam"], "Fritzis Plan: %s" % str(lines))
	await walk((_place("PorterLeft") + _place("PorterRight")) * 0.5 + Vector2(0, 8), "zwischen die Pförtner", 3.0)
	ok(not barrier.is_on and not (find("PaperStack") as Node2D).visible, "die Schranke ist zu")
	await _glove_ready()
	await tap("ability_3")
	await wait(10)
	ok(barrier.is_on, "beide stehen still, die Schranke geht auf")
	var window := find("DialogWindow")
	var frames := 0
	while not bool(window.call("is_open")) and frames < 600:
		await wait(1)
		frames += 1
	ok(bool(window.call("is_open")), "Fritzi ruft von selbst nach %.1f s, sie steht bei %s" % [frames / 60.0, str(_place("Fritzi").round())])
	lines = await finish_talk()
	ok(lines == [&"open", &"first"] and (find("PaperStack") as Node2D).visible, "die Zeitungen klemmen: %s" % str(lines))
	await wait(240)
	ok(barrier.is_on, "die Schranke bleibt auf")
	var left := find("PorterLeft") as Porter
	ok(not left.is_still() and left.current_dialog().resource_path.ends_with("porter_open.tres"), "der Pförtner meldet Fehler")
	await walk(Vector2(816, 300), "in den Fabrikhof", 5.0)
	ok(_state("factory_gate") == "done", "der Fabrikhof ist erreicht")
	frames = 0
	while not bool(window.call("is_open")) and frames < 900:
		await wait(1)
		frames += 1
	ok(bool(window.call("is_open")), "Fritzi kommt nach und spricht nach %.1f s" % (frames / 60.0))
	lines = await finish_talk()
	ok(lines == [&"hall", &"mama", &"band", &"stay"] and _state("find_mother") == "active", "weiter geht es in der Packhalle: %s" % str(lines))
	ok((find("PackingDoor") as Door).is_on and not (find("BoilerDoor") as Door).is_on, "ihr Tor ist offen, das vom Kesselhaus noch nicht")


func _leave() -> void:
	var capsule := find("TimeCapsule") as Node2D
	await walk(capsule.global_position + Vector2(-16, 14), "zurück zur Zeitkapsel", 6.0, true)
	await face(Vector2.UP)
	await tap("interact")
	await wait(20)
	var window := find("DialogWindow")
	var line := window.get("_line") as DialogLine
	ok(bool(window.call("is_open")) and line != null and line.text.contains("Pflichtmissionen"), "die Kapsel wartet auf die Fabrik: %s" % (line.text if line != null else "-"))
	print("         gespielt %.0f s" % seconds())


# --- ganz ----------------------------------------------------------------------------------
func _signs() -> void:
	await walk(_place("FrontPage") + Vector2(0, 2), "zum Extrablatt", 4.0)
	var lines := await chat()
	ok(lines == [&"news", &"weather"], "das Extrablatt: %s" % str(lines))
	for pair: Array in [["SignStation", 2], ["Monument", 2]]:
		await walk(_place(pair[0]) + Vector2(0, 16), "zu %s" % pair[0], 4.0, true)
		await face(Vector2.UP)
		lines = await chat()
		ok(lines.size() == pair[1], "%s: %s" % [pair[0], str(lines)])


func _people() -> void:
	for person: Array in PEOPLE:
		await walk(_place(person[0]) + (person[2] as Vector2), "zu %s" % person[0], 5.0, true)
		await face(-(person[2] as Vector2))
		var lines := await chat()
		ok(lines.size() == person[1], "%s: %s" % [person[0], str(lines)])
		lines = await chat()
		ok(lines.size() >= 1, "%s noch einmal: %s" % [person[0], str(lines)])


func _papers() -> void:
	var round_ := find("PaperRound") as PaperRound
	await walk(_place("PaperBoy") + Vector2(0, 17), "zu Kalle", 4.0, true)
	var lines := await chat([1])
	await wait(20)
	ok(_state("newspapers") == "active" and round_.is_running and count("newspaper") == 10, "die Runde läuft: %s, %d Zeitungen" % [str(lines), count("newspaper")])
	var stops: Array = [[1, Vector2(0, 44)], [2, Vector2(0, 44)], [3, Vector2(0, 44)], [6, Vector2(0, 34)], [5, Vector2(0, 34)], [4, Vector2(0, 34)]]
	var throws := 0
	# Zweimal herum: Steht der Kehrer vor einer Tür, kommt ein Mensch später noch einmal vorbei.
	for stop: Array in stops + stops:
		var mat := find("Mat%d" % stop[0]) as Doormat
		# Steht jemand im Weg oder rempelt der Kehrer, wirft man eben noch einmal.
		for attempt in 3:
			if mat.is_on or not round_.is_running:
				break
			await walk(_beside_enemies(mat.global_position + (stop[1] as Vector2)), "vor Matte %d, noch %.0f s" % [stop[0], round_.time_left], 8.0, true)
			await aim(mat.global_position)
			Input.action_press("attack_secondary")
			await wait(3)
			Input.action_release("attack_secondary")
			await wait(26)
			throws += 1
	ok(not round_.is_running and _state("newspapers") == "ready", "alle Zeitungen ausgetragen mit %d Würfen, übrig waren %.0f s" % [throws, round_.time_left])
	await walk(_place("PaperBoy") + Vector2(0, 17), "zurück zu Kalle", 4.0, true)
	lines = await chat()
	ok(_state("newspapers") == "done" and count("roller_skates") == 1 and count("newspaper") == 0, "Lohn: Rollschuhe und %d Münzen, %s" % [count("coin"), str(lines)])


# Steht dort gerade der Kehrer, stellt man sich daneben und wirft von der Seite.
func _beside_enemies(goal: Vector2) -> Vector2:
	for aside: float in [0.0, -26.0, 26.0, -40.0, 40.0]:
		var spot := goal + Vector2(aside, 0.0)
		if get_tree().get_nodes_in_group("enemies").all(func(node: Node) -> bool: return (node as Node2D).global_position.distance_to(spot) > 26.0):
			return spot
	return goal


func _chests() -> void:
	for chest: String in ["ChestCourt", "ChestTrain", "ChestStation", "ChestScrap"]:
		await walk(_place(chest) + Vector2(0, 14), "zu %s" % chest, 5.0, true)
		await face(Vector2.UP)
		await tap("interact")
		await wait(40)
		await gather(_place(chest), 50.0)
	ok(count("kunai") >= 24, "vier Truhen geöffnet: %d Kunai, %d Münzen" % [count("kunai"), count("coin")])
