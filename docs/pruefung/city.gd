extends "res://docs/pruefung/check_base.gd"
## Bausteine der Industriestadt für sich (L4a). In der Testkammer der Werkhof: Stun und seine
## Blitze, drei Maschinen mit Klappe, Ladesäule und Energie, Magnetkran, Kehrer, Pförtner mit
## Schranke, Zeitungen. In der Industriezeit: Texte, Tipps in jedem Stand, Wege, die Leute und
## was nach dem Neuladen bleibt.
## Szene: levels/test_chamber/test_chamber.tscn oder levels/industrial_age/industrial_age.tscn

const LEVEL := "industrial_age"
## Gespräche dieses Levels, nach dem Anfang ihres Dateinamens.
const TALKS: Array[String] = ["front_page", "sign_industrial", "sign_scrapyard", "sign_factory", "sign_works", "monument", "conductor", "detective",
	"gardener", "baker", "fritzi", "spark_lady", "paper_boy", "porter", "practice_paper", "practice_gate"]
## Dorthin muss man von der Zeitkapsel aus kommen, auch mit dem Bären.
const PLACES: Array[String] = ["Fritzi", "SparkLady", "PaperBoy", "Conductor", "Detective", "Gardener", "Baker", "PorterLeft", "PorterRight", "SignStation",
	"SignScrapyard", "FrontPage", "ChargePost", "AnchorPlaza", "AnchorStation", "ChestTrain", "ChestStation", "ChestScrap", "CopperCoil1", "CopperCoil2", "CopperCoil3",
	"CopperCoil4", "CopperCoil5", "CopperCoil6", "Mat1", "Mat2", "Mat3", "Mat4", "Mat5", "Mat6"]
## Dorthin kommt niemand: hinter Zäune, Häuser und den Rand.
const OUTSIDE: Array[Vector2] = [Vector2(520, 260), Vector2(1160, 300), Vector2(640, 922), Vector2(596, 140), Vector2(1044, 140), Vector2(816, 300)]

var _yard: Node2D
var _hits: Array[float] = []


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	_yard = find("WorksPractice") as Node2D
	if _yard != null:
		await _check_stun()
		await _check_machines()
		await _check_charge_post()
		await _check_crane()
		await _check_sweeper()
		await _check_gate()
		await _check_papers()
		return
	_check_skins()
	await _check_texts()
	await _check_places()
	await _check_hints()
	await _check_yard_edge()
	await _check_round()
	await _check_night()
	await _check_reload()
	await _check_last_hints()


func _at(x: float, y: float) -> Vector2:
	return _yard.global_position + Vector2(x, y)


func _energy() -> Supply:
	return player.get_node("Energy") as Supply


func _life() -> float:
	return (player.get_node("Health") as Health).current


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


# --- Werkhof in der Testkammer --------------------------------------------------------------
func _check_stun() -> void:
	await jump(_at(120, 146))
	var before := _energy().current
	await tap("ability_3")
	ok(not _still(find("MachineFan")) and _energy().current == before, "ohne Freischaltung bewirkt Taste 3 nichts")
	EventBus.unlock_requested.emit(1, &"stun")
	await wait(30)


func _check_machines() -> void:
	var fan := find("MachineFan") as Machine
	var hammer := find("MachineHammer") as Machine
	var gears := find("MachineGears") as Machine
	var flap := _yard.get_node("MachineCorner/Flap") as Door
	var cue := _yard.get_node("MachineCorner/AllStill") as StillCue
	ok(fan.is_on and hammer.is_on and gears.is_on and not flap.is_on, "drei Maschinen laufen, die Klappe ist zu")
	# Zu weit links: das Räderwerk ist ausser Reichweite.
	await jump(_at(44, 146))
	await _ready_glove()
	await tap("ability_3")
	await wait(8)
	ok(_still(fan) and not _still(gears) and not flap.is_on, "vom Rand aus stehen nur %d von %d, die Klappe bleibt zu" % [cue.get_still_count(), cue.get_total()])
	for i in 400:
		if not _still(fan):
			break
		await wait(1)
	await jump(_at(120, 134))
	await _ready_glove()
	var picture := gears.get_node("Picture") as AnimatedSprite2D
	await tap("ability_3")
	var start := Engine.get_physics_frames()
	await wait(8)
	ok(_still(fan) and _still(hammer) and _still(gears) and flap.is_on, "aus der Mitte stehen alle drei, die Klappe geht auf")
	ok(not gears.is_on and not picture.is_playing() and gears.get_node("Stunnable").has_node("Sparks"), "Bild steht, Funken zucken")
	ok(not (gears.get_node("Stunnable/StunEffect") as CanvasItem).visible, "der weisse Kreis bleibt weg")
	while _still(gears):
		await wait(1)
	var time := (Engine.get_physics_frames() - start) / 60.0
	ok(absf(time - 3.0) < 0.15, "Maschinen stehen %.2f s still" % time)
	await wait(12)
	ok(gears.is_on and picture.is_playing() and not flap.is_on and not gears.get_node("Stunnable").has_node("Sparks"), "danach laufen sie wieder, Klappe zu, Funken weg")


func _check_charge_post() -> void:
	var post := find("ChargePost") as ChargePost
	var key := post.get_node("Interactable") as Interactable
	_energy().add(100.0)
	await jump(_at(262, 382))
	ok(not key.enabled, "mit voller Energie bietet die Säule kein E an")
	_energy().spend(80.0)
	await wait(4)
	ok(key.enabled, "mit %d Energie bietet sie E an" % roundi(_energy().current))
	await tap("interact")
	await wait(2)
	ok(_energy().current >= 99.0 and not post.is_on, "aufgeladen auf %d, die Säule ist leer" % roundi(_energy().current))
	_energy().spend(50.0)
	await wait(4)
	ok(not key.enabled, "eine leere Säule bietet kein E an")
	await wait(int(post.rest_time * 60.0) + 10)
	ok(post.is_on and key.enabled, "nach %.0f s ist sie wieder voll" % post.rest_time)
	await jump(_at(330, 330))
	_energy().spend(100.0)
	_energy().spend(_energy().current)
	var low := _energy().current
	await wait(60 * 6)
	ok(_energy().current - low > 17.0 and _energy().current - low < 23.0, "von selbst kommen in 6 s %.0f Energie dazu" % (_energy().current - low))


func _check_crane() -> void:
	var crane := find("MagnetCrane") as MagnetCrane
	var health := player.get_node("Health") as Health
	health.changed.connect(func(current: float, _maximum: float) -> void: _hits.append(current))
	health.reset()
	# Wer stehen bleibt, wird getroffen.
	await jump(_at(330, 150))
	var full := _life()
	_hits.clear()
	var waited := 0
	while waited < 900 and _life() >= full:
		await wait(1)
		waited += 1
	ok(is_equal_approx(full - _life(), 10.0), "stehen geblieben: nach %.1f s %d Schaden" % [waited / 60.0, roundi(full - _life())])
	await wait(60)
	# Wer immer weitergeht, dem fällt nichts auf den Kopf.
	health.reset()
	await jump(_at(300, 120))
	full = _life()
	var drops := [0]
	var count_drop := func(_at_point: Vector2) -> void: drops[0] += 1
	crane.dropped.connect(count_drop)
	var corners: Array[Vector2] = [_at(290, 90), _at(400, 90), _at(400, 170), _at(290, 170)]
	for i in 60 * 16:
		var goal := corners[(i / 70) % 4]
		steer((goal - player.global_position).normalized() if player.global_position.distance_to(goal) > 4.0 else Vector2.ZERO)
		await wait(1)
	steer(Vector2.ZERO)
	crane.dropped.disconnect(count_drop)
	ok(_life() >= full, "im Gehen ausgewichen: %d Mal fiel etwas, kein Treffer" % drops[0])
	# Der Stun nimmt ihm die Last, harmlos.
	await _ready_glove()
	for i in 900:
		if crane.phase == MagnetCrane.Phase.AIM and crane.has_load():
			break
		await wait(1)
	full = _life()
	var lost := [false]
	crane.load_lost.connect(func() -> void: lost[0] = true, CONNECT_ONE_SHOT)
	await tap("ability_3")
	await wait(4)
	ok(crane.phase == MagnetCrane.Phase.STILL and lost[0] and not crane.has_load(), "Stun: Der Kran steht, der Schrott ist gefallen")
	var spot := crane.get_spot()
	await wait(90)
	ok(_life() >= full and crane.get_spot().is_equal_approx(spot), "das tut niemandem weh, und er bleibt stehen")
	await wait(170)
	ok(crane.phase != MagnetCrane.Phase.STILL and crane.has_load(), "danach holt er den Schrott wieder herauf")
	# Verlässt man sein Feld, fährt er heim.
	await jump(_at(340, 330))
	await wait(60 * 9)
	ok(crane.get_spot().distance_to(crane.to_global(crane.home_spot)) < 2.0, "allein fährt er zurück an seinen Platz")
	health.reset()


func _check_sweeper() -> void:
	var sweeper := find("Sweeper") as Enemy
	var health := player.get_node("Health") as Health
	health.reset()
	ok(is_equal_approx(sweeper.health.get_maximum(), 24.0), "der Kehrer hat %d Leben" % roundi(sweeper.health.get_maximum()))
	var full := _life()
	# In sein Revier, vor seinen Besen - dahinter lässt er einen in Ruhe.
	for i in 600:
		if sweeper.facing.x < -0.5 and sweeper.global_position.x > _at(600, 0).x:
			break
		await wait(1)
	await jump(sweeper.global_position + Vector2(-44, 0))
	for i in 600:
		if _life() < full:
			break
		await wait(1)
	ok(is_equal_approx(full - _life(), 10.0), "er rempelt: %d Schaden" % roundi(full - _life()))
	await _ready_glove()
	await jump(sweeper.global_position + Vector2(0, 40))
	await tap("ability_3")
	var start := Engine.get_physics_frames()
	await wait(4)
	ok(sweeper.is_stunned(), "der Stun hält ihn an")
	while sweeper.is_stunned():
		await wait(1)
	ok(absf((Engine.get_physics_frames() - start) / 60.0 - 2.0) < 0.15, "%.2f s lang" % ((Engine.get_physics_frames() - start) / 60.0))
	health.reset()
	sweeper.health.apply_damage(100.0)
	await wait(80)
	ok(not is_instance_valid(sweeper), "besiegt verschwindet er")


func _check_gate() -> void:
	var left := _yard.get_node("Gate/GuardLeft") as Porter
	var right := _yard.get_node("Gate/GuardRight") as Porter
	var barrier := _yard.get_node("Gate/GateBarrier") as Door
	var key := left.get_node("Interactable") as Interactable
	await jump(_at(500, 304))
	await _ready_glove()
	await tap("ability_3")
	await wait(6)
	ok(left.is_still() and not right.is_still() and not barrier.is_on and not key.enabled, "nur einer steht still: Die Schranke bleibt zu, er redet nicht")
	while left.is_still():
		await wait(1)
	ok(key.enabled, "danach lässt er sich wieder ansprechen")
	await jump(_at(592, 300))
	await _ready_glove()
	await tap("ability_3")
	await wait(6)
	ok(left.is_still() and right.is_still() and barrier.is_on, "beide zugleich: Die Schranke geht auf")
	while left.is_still() or right.is_still():
		await wait(1)
	await wait(30)
	ok(barrier.is_on, "und bleibt auf")
	await walk(_at(592, 236), "durch die Schranke")


func _check_papers() -> void:
	var round_ := _yard.get_node("PaperCorner/PaperRound") as PaperRound
	EventBus.unlock_requested.emit(1, &"ranged")
	await wait(10)
	await jump(_at(196, 392))
	player.set("facing", Vector2.RIGHT)
	await face(Vector2.RIGHT)
	await chat([1] as Array[int])
	await wait(20)
	var selector := player.get_node("AmmoSelector") as AmmoSelector
	ok(round_.is_running and count("newspaper") == 7 and selector.selected != null and selector.selected.id == &"newspaper", "die Runde läuft: %d Zeitungen, gleich in der Hand" % count("newspaper"))
	# Daneben zählt nicht.
	await walk(_at(136, 360), "vor die Lücke")
	await _throw(_at(136, 300))
	ok(round_.get_count() == 0, "daneben geworfen: %d von %d" % [round_.get_count(), round_.get_total()])
	for index in 3:
		var mat := _yard.get_node("PaperCorner/PaperRound/Mats/Mat%d" % (index + 1)) as Doormat
		await walk(mat.global_position + Vector2(0, 50), "vor Tür %d" % (index + 1))
		await _throw(mat.global_position)
		ok(round_.get_count() == index + 1 and mat.is_on, "Tür %d hat ihre Zeitung" % (index + 1))
	await wait(6)
	ok(not round_.is_running and count("newspaper") == 0, "geschafft, die übrigen sind wieder weg")
	# Nicht geworfen: Zeit um.
	round_.start(player)
	await wait(6)
	round_.time_left = 1.0
	await wait(90)
	ok(not round_.is_running and count("newspaper") == 0 and round_.get_count() == 0, "zu spät: Die Runde ist vorbei")
	# Alle verworfen.
	await walk(_at(136, 390), "nach unten")
	round_.start(player)
	for i in 7:
		await _throw(_at(136, 420))
	await wait(100)
	ok(not round_.is_running, "keine Zeitung mehr da: auch vorbei")


func _throw(point: Vector2) -> void:
	await aim(point)
	Input.action_press("attack_secondary")
	await wait(3)
	Input.action_release("attack_secondary")
	await wait(45)


# --- In der Industriezeit ---------------------------------------------------------------------
func _state(mission: String) -> String:
	return String(GameState.get_mission_state(LEVEL, mission).get("state", ""))


func _place(node_name: String) -> Vector2:
	return (find(node_name) as Node2D).global_position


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
	ok(true, "%d Gesprächszeilen und %d Tipps gemessen" % [lines, hints.hints.size()])


func _measure(label: Label, text: String, where: String) -> void:
	label.text = text
	await get_tree().process_frame
	if label.get_line_count() > 3:
		ok(false, "%s braucht %d Zeilen" % [where, label.get_line_count()])
	for character in HintData.UNKNOWN_CHARACTERS:
		if text.contains(character):
			ok(false, "%s enthält %s" % [where, character])


# Fehlt nach einem neuen Skin der Lauf von tools/refine_sprites.py, zeigt die Figur halbe Bilder.
func _check_skins() -> void:
	var coarse: Array[String] = []
	var count := 0
	for node in level.find_children("*", "", true, false):
		var view := node as CharacterView
		if view == null or view.skin == null:
			continue
		count += 1
		if view.skin.pixel_density != 2 and not coarse.has(view.skin.resource_path.get_file()):
			coarse.append(view.skin.resource_path.get_file())
	ok(coarse.is_empty() and count >= 18, "%d Figuren mit feinen Bildern %s" % [count, str(coarse) if not coarse.is_empty() else ""])


# Wege auf jeder Fläche der Wegfindung: für die Spielfigur und für den Bären.
func _check_places() -> void:
	var start := _place("TimeCapsule") + Vector2(-20, 14)
	var maps := NavigationServer2D.get_maps().filter(func(map: RID) -> bool: return NavigationServer2D.map_is_active(map) and not NavigationServer2D.map_get_regions(map).is_empty())
	ok(maps.size() >= 2, "%d Flächen für Wege" % maps.size())
	for index in maps.size():
		# Der Bär ist breiter: Er wartet vor schmalen Stellen, statt hineinzugehen.
		var map: RID = maps[index]
		var near := 14.0 if index == 0 else 26.0
		var missing: Array[String] = []
		for place in PLACES:
			var goal := _place(place) + Vector2(0, 16)
			var way := NavigationServer2D.map_get_path(map, start, goal, true)
			if way.is_empty() or way[-1].distance_to(goal) > near:
				missing.append("%s (%.0f)" % [place, way[-1].distance_to(goal) if not way.is_empty() else -1.0])
		ok(missing.is_empty(), "Wege zu %d Orten%s" % [PLACES.size(), "" if missing.is_empty() else ", nicht zu %s" % str(missing)])
		var open: Array[String] = []
		for point in OUTSIDE:
			var way := NavigationServer2D.map_get_path(map, start, point, true)
			if not way.is_empty() and way[-1].distance_to(point) < 8.0:
				open.append(str(point))
		ok(open.is_empty(), "kein Weg hinter die Zäune %s" % str(open))


func _expect(id: StringName, text: String, place := 0) -> void:
	await wait(20)
	var hints: Array = find("HintGuide").call("valid_hints", player)
	var found: StringName = (hints[place] as HintData).id if hints.size() > place else &""
	ok(found == id, "Tipp %s: %s" % [text, found])


func _check_hints() -> void:
	var bag := player.get_node("Inventory") as Inventory
	EventBus.unlock_requested.emit(1, &"ranged")
	await _expect(&"fritzi", "nach der Landung")
	await _expect(&"paper_boy", "danach Kalle", 1)
	EventBus.mission_event.emit(&"fritzi_met", 1)
	await _expect(&"spark_lady", "zu Frau Funke")
	EventBus.mission_event.emit(&"funke_met", 1)
	await _expect(&"copper", "Kupfer suchen")
	await _expect(&"paper_boy", "danach Kalle", 1)
	bag.add(load("res://data/items/copper_coil.tres"), 6)
	await _expect(&"copper_back", "alle sechs dabei")
	EventBus.mission_hand_in_requested.emit(1, &"copper")
	await wait(10)
	ok(GameState.is_unlocked(&"stun") and _state("first_spark") == "active" and _state("factory_gate") == "active", "abgegeben: Der Stun ist frei, zwei Missionen beginnen")
	await _expect(&"first_spark", "der erste Funke")
	EventBus.mission_event.emit(&"yard_still", 1)
	await _expect(&"gate", "zum Fabriktor")
	EventBus.mission_start_requested.emit(1, &"newspapers")
	await _expect(&"papers", "Zeitungen austragen", 1)


# Der Kran bleibt in seinem Feld: Am Eingang ist man sicher.
func _check_yard_edge() -> void:
	var crane := find("MagnetCrane") as MagnetCrane
	var health := player.get_node("Health") as Health
	health.reset()
	await jump(Vector2(368, 318))
	var full := _life()
	var struck := [0]
	crane.struck.connect(func(_at_point: Vector2) -> void: struck[0] += 1)
	await wait(60 * 8)
	ok(_life() >= full and struck[0] == 0, "am Eingang des Schrottplatzes fällt nichts")
	ok(not crane.covers(player.global_position), "er liegt ausserhalb des Felds")


# Wer mitten in der Runde woandershin versetzt wird, trägt nicht weiter aus.
func _check_round() -> void:
	var round_ := find("PaperRound") as PaperRound
	await jump(_place("PaperBoy") + Vector2(0, 40))
	round_.start(player)
	await wait(10)
	ok(round_.is_running and round_.get_total() == 6 and count("newspaper") == 10, "sechs Türen, zehn Zeitungen, %.0f s" % round_.settings.time_limit)
	await jump(Vector2(700, 640))
	ok(not round_.is_running and count("newspaper") == 0, "versetzt: abgebrochen, keine Zeitung bleibt übrig")
	ok(not (find("Mat1") as Doormat).is_wanted and not (find("Mat1/Marker") as CanvasItem).visible if find("Mat1/Marker") != null else true, "die Marken über den Matten sind weg")


func _check_night() -> void:
	var clock := find("DayNightClock")
	var lamp := (find("LampPlazaA") as Node).get_node("NightLight") as NightLight
	for i in 4:
		if lamp.get_darkness() > 0.6:
			break
		clock.call("skip_to_next_phase")
		await wait(60 * 4)
	ok(lamp.enabled and lamp.energy > 0.3, "nachts brennen die Gaslaternen: %.2f" % lamp.energy)


func _check_reload() -> void:
	await jump(Vector2(816, 380))
	await _ready_glove()
	await tap("ability_3")
	await wait(30)
	await wait(60)
	await finish_talk()
	await jump(Vector2(816, 306))
	await wait(60)
	ok(_state("factory_gate") == "done", "das Fabriktor ist geschafft")
	await wait(180)
	await finish_talk()
	EventBus.save_requested.emit("Prüfung")
	level.call("restart", "Prüfung")
	await wait(240)
	refresh()
	ok((find("GateBarrier") as Door).is_on and (find("PaperStack") as Node2D).visible, "nach dem Neuladen ist die Schranke offen, die Zeitungen klemmen")
	ok(_place("Fritzi").distance_to(_place("YardSpot")) < 2.0, "Fritzi steht gleich im Fabrikhof")
	ok(not bool(find("DialogWindow").call("is_open")), "und spricht nicht noch einmal von selbst")
	ok(_state("copper") == "done" and _state("newspapers") == "active", "die Missionen stehen, wie sie waren")
	var round_ := find("PaperRound") as PaperRound
	await jump(_place("PaperBoy") + Vector2(0, 17))
	await face(Vector2.UP)
	var lines := await chat([1])
	await wait(20)
	ok(lines == [&"again", &"go"] and round_.is_running, "Kalle gibt eine neue Runde: %s" % str(lines))


# Das Tor ist geschafft: Weiter geht es in der Fabrik (L4b, prüft factory.gd). Ist auch die fertig,
# lotst der Bär zur Kapsel, mit Zeitungen vorher zu Kalle.
func _check_last_hints() -> void:
	(find("PaperRound") as PaperRound).time_left = 0.1
	await wait(60)
	await _expect(&"packing", "das Hallentor steht offen")
	await _expect(&"papers", "die Zeitungen sind noch offen", 1)
	for event: StringName in [&"packing_entered", &"boiler_reached", &"mother_met", &"press_hall_open", &"office_open", &"director_met", &"safe_open"]:
		EventBus.mission_event.emit(event, 1)
		await wait(10)
	(player.get_node("Inventory") as Inventory).add(load("res://data/items/tower_key.tres"), 1)
	(player.get_node("Inventory") as Inventory).remove(load("res://data/items/sandwich.tres"), 1)
	await wait(20)
	ok(_state("tower_key") == "done", "die Fabrik ist geschafft")
	# Der Uhrturm und der Feierabend (L4c).
	for event: StringName in [&"tower_unlocked", &"tower_climbed", &"timekeeper_done", &"mice_home", &"six_oclock"]:
		EventBus.mission_event.emit(event, 1)
		await wait(10)
	ok(_state("mice") == "done", "und der Uhrturm auch")
	await _expect(&"papers", "nur die Zeitungen sind noch offen")
	await _expect(&"board", "danach die Zeitkapsel", 1)
	EventBus.mission_event.emit(&"papers_delivered", 1)
	await _expect(&"papers_back", "zurück zu Kalle")
	EventBus.mission_hand_in_requested.emit(1, &"newspapers")
	await wait(10)
	ok(_state("newspapers") == "done", "die Zeitungen sind ausgetragen")
	await _expect(&"board", "alles erledigt")
