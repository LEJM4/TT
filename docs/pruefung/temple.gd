extends "res://docs/pruefung/check_base.gd"
## Bausteine von Stadion und Tempel für sich (L2b). In der Testkammer der Tempelhof: Abprallen und
## Vorschau, Glocken, Bronzewächter, Wettwerfen mit Abzug, Anzeige. In der Antike: Missionen, Texte und
## Tipps in jedem Stand, direkte Treffer auf die Glocken, die Fundstellen und was nach dem Neuladen
## bleibt.
## Angaben: wettwerfen - in der Testkammer nur das Wettwerfen.
## Szene: levels/test_chamber/test_chamber.tscn oder levels/antiquity/antiquity.tscn

const AMMO := "res://data/items/shuriken.tres"
const KUNAI := "res://data/items/kunai.tres"
const LEVEL := "antiquity"

var _yard: Node2D
var _bag: Inventory
var _preview: BouncePreview
var _noises: Array[float] = []


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	EventBus.noise_made.connect(func(_origin: Vector2, reach: float, maker: Node) -> void:
		if maker is Bell: _noises.append(reach))
	_bag = player.get_node("Inventory") as Inventory
	_preview = player.get_node("BouncePreview") as BouncePreview
	_yard = find("TemplePractice") as Node2D
	if _yard != null:
		await _check_preview_locked()
		EventBus.unlock_requested.emit(1, &"ranged")
		EventBus.unlock_requested.emit(1, &"melee")
		await wait(10)
		if not OS.get_cmdline_user_args().has("wettwerfen"):
			await _check_bells()
			await _check_flights()
			await _check_limit()
			await _check_guard()
		await _check_contest()
		await _check_misses()
		return
	await _check_missions()
	await _check_hints()
	await _check_lost_item()
	await _check_direct_hits()
	await _check_reload()


# --- Tempelhof in der Testkammer ------------------------------------------------------------------------

func _check_preview_locked() -> void:
	await jump(_at(150, 74))
	_fill(AMMO, 10)
	await aim(_spot("OneBounce/Shield"))
	ok(_preview.path.is_empty() or GameState.is_unlocked(&"ranged"), "ohne Fernkampf keine Vorschau")


func _check_bells() -> void:
	var bell := _yard.get_node("OneBounce/Bell") as Bell
	var gate := _yard.get_node("OneBounce/Gate") as Door
	await jump(_at(150, 74))
	await aim(_spot("OneBounce/Shield"))
	ok(_preview.path.size() == 3 and _preview.hits_target, "die Vorschau zeigt einen Knick und den Treffer")
	await aim(_at(150, 300))
	ok(_preview.path.is_empty(), "woandershin gezielt: keine Vorschau")
	await _throw(_spot("OneBounce/Shield"), 70)
	ok(bell.is_on and gate.is_on, "über einen Schild: Die Glocke läutet, das Gitter ist offen")
	ok(_noises.size() == 1 and _noises[0] >= 200.0, "man hört sie %.0f Pixel weit" % (_noises[0] if _noises.size() > 0 else 0.0))
	await wait(700)
	ok(bell.is_on and gate.is_on, "es bleibt offen")
	var timed := _yard.get_node("TwoBounces/Bell") as Bell
	var timed_gate := _yard.get_node("TwoBounces/Gate") as Door
	await jump(_at(200, 74))
	await _throw(_spot("TwoBounces/ShieldTop"), 70)
	ok(timed.is_on and timed_gate.is_on, "über zwei Schilde: noch %.1f s" % timed.time_left())
	await wait(int(timed.time_left() * 60.0) + 20)
	ok(not timed.is_on and not timed_gate.is_on, "danach ist das Gitter wieder zu")
	# Mit einem Kunai: Es prallt nicht ab.
	_bag.remove(load(AMMO), count("shuriken"))
	_fill(KUNAI, 5)
	await wait(5)
	await aim(_spot("TwoBounces/ShieldTop"))
	ok(_preview.path.is_empty(), "mit Kunai keine Vorschau")
	await _throw(_spot("TwoBounces/ShieldTop"), 70)
	ok(not timed.is_on, "ein Kunai prallt nicht ab")
	_bag.remove(load(KUNAI), count("kunai"))
	_fill(AMMO, 10)
	# Ein Hieb genügt auch.
	var noise_bell := _yard.get_node("Guard/NoiseBell") as Bell
	await jump(noise_bell.global_position + Vector2(24, -4))
	await strike(noise_bell.global_position + Vector2(0, -12))
	ok(noise_bell.is_on, "auch ein Hieb läutet sie")


# Aus vielen Richtungen auf Schilde werfen: Fliegt der Stern dorthin, wohin die Punkte zeigen?
func _check_flights() -> void:
	var worst := 0.0
	var shown := 0
	var off := 0
	var landed: Array[Vector2] = []
	for step in 40:
		var shield: String = ["OneBounce/Shield", "TwoBounces/ShieldTop"][step % 2]
		_fill(AMMO, 10)
		# Zwischen den beiden Mauern: von dort trifft man beide Schilde über die Brüstungen.
		await _place_at(_at(randf_range(112, 226), randf_range(44, 100)))
		await aim(_spot(shield) + Vector2(randf_range(-7, 7), randf_range(-7, 7)))
		await wait(30)
		if _preview.path.size() < 3:
			continue
		shown += 1
		var wanted := _preview.path[_preview.path.size() - 1]
		var corners := _preview.path.size() - 2
		landed.clear()
		var bounces := [0]
		var listen := func(_scene: PackedScene, _origin: Vector2, _direction: Vector2, _stats: RangedStats, _mask: int) -> void:
			(func() -> void:
				for node in get_tree().root.find_children("*", "Projectile", true, false):
					var shot := node as Projectile
					shot.landed.connect(func(at: Vector2, _way: Vector2) -> void: landed.append(at))
					shot.bounced.connect(func(_at_: Vector2, _way: Vector2) -> void: bounces[0] += 1)).call_deferred()
		EventBus.projectile_requested.connect(listen, CONNECT_ONE_SHOT)
		Input.action_press("attack_secondary")
		await wait(3)
		Input.action_release("attack_secondary")
		await wait(150)
		if landed.is_empty():
			ok(false, "Wurf %d ist nirgends gelandet" % step)
			continue
		var gap := landed[0].distance_to(wanted)
		if gap <= 16.0 and bounces[0] == corners:
			worst = maxf(worst, gap)
		else:
			# Streift er genau eine Kante, darf das einmal vorkommen.
			off += 1
			print("      Wurf %d von %s auf %s: gezeigt %s mit %d Knick, geflogen %s mit %d" % [step, str((player.global_position - _yard.global_position).round()), shield, str((wanted - _yard.global_position).round()), corners, str((landed[0] - _yard.global_position).round()), bounces[0]])
	ok(shown >= 25 and off <= 1, "%d Würfe über Bronze: höchstens %.1f Pixel neben der Vorschau, %d an einer Kante anders" % [shown, worst, off])


# Zwei Schilde einander gegenüber: Nach dreimal Abprallen ist Schluss.
func _check_limit() -> void:
	var left := (load("res://world/bronze_shield/shield_right.tscn") as PackedScene).instantiate() as Node2D
	var right := (load("res://world/bronze_shield/shield_left.tscn") as PackedScene).instantiate() as Node2D
	for shield: Node2D in [left, right]:
		_yard.add_child(shield)
	left.global_position = _at(360, 374)
	right.global_position = _at(440, 374)
	await _place_at(_at(400, 361))
	_fill(AMMO, 10)
	await aim(_at(440, 360))
	ok(_preview.path.size() == 5 and not _preview.hits_target, "zwischen zwei Schilden: %d Knicke" % (_preview.path.size() - 2))
	await _throw(_at(440, 360), 150)
	ok(_lying(_at(400, 360), 60.0) == 1, "nach dreimal Abprallen liegt er am Boden")
	# Von hinten prallt nichts ab.
	await _place_at(_at(480, 361))
	await aim(_at(440, 360))
	ok(_preview.path.is_empty(), "von hinten zeigt ein Schild keinen Weg")
	left.queue_free()
	right.queue_free()
	await wait(5)


func _check_guard() -> void:
	var guard := _yard.get_node("Guard/BronzeGuard") as BronzeGuard
	var health := player.get_node("Health") as Health
	await jump(_at(320, 350))
	var frames := 0
	while guard.brain.current_name != &"Patrol" and frames < 1500:
		await wait(1)
		frames += 1
	ok(guard.global_position.distance_to(guard.home) < 6.0 and guard.facing.y > 0.9, "er steht auf seinem Posten und blickt nach unten")
	# Lärm außerhalb seines Reviers ist ihm gleich.
	(_yard.get_node("OneBounce/Bell") as Bell).ring()
	await wait(20)
	ok(guard.brain.current_name == &"Patrol", "die Glocke im Nebenraum kümmert ihn nicht")
	await _place_at(_at(150, 378))
	_fill(AMMO, 10)
	await _throw(guard.global_position, 40)
	ok(guard.health.current == guard.health.get_maximum(), "ein Wurf von vorn prallt ab")
	await jump(_at(320, 350))
	await wait(700)
	(_yard.get_node("Guard/NoiseBell") as Bell).ring()
	await wait(10)
	ok(guard.brain.current_name == &"Investigate", "die Glocke in seinem Revier: Er geht nachsehen")
	await wait(130)
	var gap := guard.global_position.distance_to((_yard.get_node("Guard/NoiseBell") as Node2D).global_position)
	ok(gap < 44.0, "er ist %.0f Pixel vor der Glocke" % gap)
	await _place_at(guard.global_position - guard.facing * 60.0)
	await _throw(guard.global_position, 40)
	ok(guard.health.current < guard.health.get_maximum(), "von hinten trifft der Wurf: noch %d Leben" % guard.health.current)
	var before := health.current
	frames = 0
	while health.current >= before and frames < 600:
		await wait(1)
		frames += 1
	ok(is_equal_approx(before - health.current, 20.0), "sein Stoß kostet %d" % (before - health.current))
	# Betäubt sinkt der Schild.
	(guard.get_node("Stunnable") as Stunnable).apply_stun(3.0)
	await wait(5)
	var life := guard.health.current
	await strike(guard.global_position)
	ok(guard.health.current < life, "betäubt ist er auch von vorn zu treffen")
	var bronze := count("bronze")
	guard.health.apply_damage(200.0)
	await wait(90)
	await gather(player.global_position, 60.0)
	ok(not is_instance_valid(guard) and count("bronze") == bronze + 1, "besiegt lässt er Bronze fallen")
	health.reset()


func _check_contest() -> void:
	var contest := _yard.get_node("Contest") as ThrowingContest
	var hercules := _yard.get_node("Hercules") as ContestRival
	var panel := find("ContestPanel")
	var list := find("MissionPanel").get_node("List") as Control
	var results := [0, 0, 0]
	contest.finished.connect(func(won: bool) -> void: results[0 if won else 1] += 1)
	contest.cancelled.connect(func() -> void: results[2] += 1)
	# Mitten im Spiel weglaufen: abgebrochen, die Wurfsterne sind wieder da.
	await jump(_at(480, 270))
	_bag.remove(load(AMMO), count("shuriken"))
	_fill(AMMO, 4)
	ok(contest.start(player), "der Wettkampf beginnt")
	await wait(60)
	ok(player.global_position.distance_to((contest.get_node("StartSpot") as Node2D).global_position) < 4.0, "die Figur steht an der Linie")
	ok(count("shuriken") == 10 and (panel.get_node("Box") as Control).visible and not list.visible, "aufgefüllt auf %d, die Anzeige ist da, die Missionsliste nicht" % count("shuriken"))
	ok(not contest.start(player) and not (hercules.get_node("Interactable") as Interactable).enabled, "zweimal beginnen geht nicht, ansprechen auch nicht")
	await wait(200)
	ok(contest.phase == ThrowingContest.Phase.RUNNING, "nach dem Zählen läuft er")
	ok(_sees_targets(contest), "alle Scheiben sind im Bild, unter der Anzeige")
	await _throw(_at(480, 214), 40)
	await _throw(_at(500, 214), 40)
	await jump(_at(300, 352))
	ok(results[2] == 1 and not contest.is_running() and count("shuriken") == 10, "weggelaufen: abgebrochen, wieder %d Shuriken" % count("shuriken"))
	ok(not (panel.get_node("Box") as Control).visible and list.visible, "die Anzeigen sind wieder wie vorher")
	# Nichts tun: verloren, und er spricht von selbst.
	await jump(_at(480, 270))
	contest.start(player)
	var jugs := [0]
	contest.cheated.connect(func(_at_: Vector2) -> void: jugs[0] += 1)
	var golden := [0.0]
	var most := [0]
	for frame in 60 * 40:
		await wait(1)
		if (contest.get_node("Golden") as Node2D).visible:
			golden[0] += 1.0 / 60.0
		most[0] = maxi(most[0], _jugs_of(contest))
		if not contest.is_running():
			break
	ok(results[1] == 1 and contest.losses == 1 and contest.rival_points > 3, "nichts getan: 0:%d verloren" % contest.rival_points)
	ok(jugs[0] >= 1 and most[0] <= contest.settings.jug_limit, "er hat %d Krüge geworfen, höchstens %d standen zugleich" % [jugs[0], most[0]])
	ok(golden[0] > 2.0 and golden[0] < 10.0, "die goldene Scheibe war %.1f s zu sehen" % golden[0])
	await wait(30)
	ok(hercules.is_talking(), "danach spricht er von selbst")
	var lines := await finish_talk()
	ok(lines[0] == &"won" and not hercules.is_done, "er hat gewonnen: %s" % str(lines))
	await wait(20)
	ok(_jugs_of(contest) == 0, "die Krüge sind weg")
	# Die goldene Scheibe zählt dreifach; Gleichstand entscheidet der nächste Treffer.
	contest.start(player)
	await wait(250)
	contest.hand = null
	contest.call("_show_golden", true)
	(contest.get_node("Golden") as ThrowTarget).knock_down()
	ok(contest.own_points == 3, "die goldene Scheibe zählt %d" % contest.own_points)
	contest.rival_points = 3
	contest.time_left = 0.05
	await wait(10)
	ok(contest.phase == ThrowingContest.Phase.DECIDER, "Gleichstand: Der nächste Treffer entscheidet")
	await wait(200)
	(contest.get_node("Targets").get_child(0) as ThrowTarget).stand_up()
	(contest.get_node("Targets").get_child(0) as ThrowTarget).knock_down()
	await wait(120)
	contest.hand = hercules
	lines = await finish_talk()
	ok(results[0] == 1 and lines.has(&"prize") and count("bronze_ring") == 1 and count("kunai") == 10, "gewonnen: %s, Reif %d, Kunai %d" % [str(lines), count("bronze_ring"), count("kunai")])
	ok(hercules.is_done, "danach ist er erledigt")
	await wait(20)
	lines = await _talk_to(hercules, [1])
	ok(lines == [&"master", &"go"] and contest.is_running(), "zum Spaß noch einmal: %s" % str(lines))
	contest.time_left = 0.05
	contest.phase = ThrowingContest.Phase.RUNNING
	contest.rival_points = 9
	await wait(150)
	lines = await finish_talk()
	ok(lines == [&"still"] and count("bronze_ring") == 1, "zum Spaß verloren: %s" % str(lines))


# Danebenwerfen kostet die Figur einen Punkt (27.12.2026), aber nie unter null. Umsonst sind: ein
# Krug, eine Scheibe, die während des Wurfs verschwindet, alles vor "Los!" und in der Entscheidung.
func _check_misses() -> void:
	var contest := _yard.get_node("Contest") as ThrowingContest
	var hercules := contest.hand
	var disc := contest.get_node("Targets").get_child(2) as ThrowTarget
	var golden := contest.get_node("Golden") as ThrowTarget
	var empty := _at(480, 200)
	var lost: Array[int] = []
	contest.penalized.connect(func(points: int, _at_: Vector2) -> void: lost.append(points))
	# Herkules ruht, damit nur zählt, was die Figur wirft.
	contest.hand = null
	for target: ThrowTarget in [disc, golden]:
		target.set_physics_process(false)
	await jump(_at(480, 270))
	_fill(AMMO, 40)
	contest.start(player)
	while contest.phase != ThrowingContest.Phase.COUNTDOWN:
		await wait(1)
	contest.own_points = 5
	await _throw(empty, 40)
	await aim(_at(480, 400))
	while float(contest.get("_clock")) < contest.settings.countdown - 0.08:
		await wait(1)
	await _throw(_at(480, 400), 60)
	ok(contest.phase == ThrowingContest.Phase.RUNNING and contest.own_points == 5 and lost.is_empty(), "vor dem Los geworfen: kostet nichts, %d Punkte" % contest.own_points)
	_lay_down(contest)
	contest.own_points = 5
	await _throw(empty, 1)
	var shown := await _watch_mark(contest)
	ok(contest.own_points == 4 and lost == [1], "daneben: %d statt 5 Punkte" % contest.own_points)
	ok(shown[0] >= 40 and shown[0] <= 60 and shown[1], "rot steht %.1f s lang -1 da, im Bild und unter der Punktetafel" % (shown[0] / 60.0))
	# In jede Richtung daneben: Die Zahl bleibt im Bild.
	var good := 0
	for step in 8:
		contest.own_points = 2
		await _throw(player.global_position + Vector2.from_angle(step * TAU / 8.0) * 90.0, 1)
		shown = await _watch_mark(contest)
		if shown[0] >= 40 and shown[1] and contest.own_points == 1:
			good += 1
		else:
			print("      Richtung %d: %s, %d statt 2 Punkte" % [step, str(shown), contest.own_points])
	ok(good == 8, "in 8 Richtungen daneben: %d-mal kostet es einen Punkt, die Zahl steht im Bild" % good)
	lost.clear()
	contest.own_points = 0
	await _throw(empty, 60)
	ok(contest.own_points == 0 and lost.is_empty() and _mark_of(contest) == null, "bei 0 Punkten daneben: bleibt bei 0, keine Zahl")
	contest.own_points = 5
	disc.stand_up()
	await wait(20)
	await _throw(disc.global_position + Vector2(0, -14), 60)
	ok(contest.own_points == 6 and lost.is_empty(), "getroffen: %d statt 5 Punkte, kein Abzug" % contest.own_points)
	# Ein Krug: Ein Wurf genügt, und er kostet nichts.
	var way := player.global_position + Vector2(0, -26)
	contest.call("_on_jug_landed", way)
	await wait(10)
	var jug: Destructible = null
	for child in contest.get_children():
		if child is Destructible:
			jug = child
	await _throw(way + Vector2(0, -6), 60)
	ok(jug != null and jug.is_destroyed() and contest.own_points == 6 and lost.is_empty(), "ein Krug: mit einem Wurf kaputt, weiter %d Punkte" % contest.own_points)
	# Herkules schnappt die Scheibe weg, während der Wurf schon fliegt.
	disc.stand_up()
	await wait(20)
	await _throw(disc.global_position + Vector2(0, -14), 2)
	contest.call("_on_rival_arrived", disc, true)
	await wait(60)
	ok(contest.rival_points == 1 and contest.own_points == 6 and lost.is_empty(), "Herkules war schneller: %d:%d, kein Abzug" % [contest.own_points, contest.rival_points])
	await _throw(disc.global_position + Vector2(0, -14), 60)
	ok(contest.own_points == 5 and lost == [1], "auf eine Scheibe, die schon lag: %d statt 6 Punkte" % contest.own_points)
	contest.call("_show_golden", true)
	contest.set("_golden_left", 5.0)
	await wait(20)
	await _throw(golden.global_position + Vector2(0, -14), 2)
	contest.set("_golden_left", 0.001)
	await wait(60)
	ok(not golden.visible and contest.own_points == 5 and lost == [1], "die goldene ist plötzlich weg: weiter %d Punkte" % contest.own_points)
	# Der letzte Wurf fliegt noch, wenn die Zeit um ist, und in der Entscheidung kostet keiner etwas.
	contest.rival_points = 5
	await _throw(empty, 2)
	contest.time_left = 0.02
	await wait(60)
	ok(contest.phase == ThrowingContest.Phase.DECIDER and contest.own_points == 5, "der letzte Wurf fliegt noch: weiter %d:%d" % [contest.own_points, contest.rival_points])
	for number in 3:
		await _throw(empty, 50)
	ok(contest.phase == ThrowingContest.Phase.DECIDER and contest.own_points == 5 and lost == [1], "bei Gleichstand dreimal daneben: weiter %d:%d" % [contest.own_points, contest.rival_points])
	disc.stand_up()
	await wait(20)
	await _throw(disc.global_position + Vector2(0, -14), 150)
	var lines := await finish_talk()
	ok(contest.own_points == 6 and lines == [&"how"], "der nächste Treffer entscheidet: %d:%d %s" % [contest.own_points, contest.rival_points, str(lines)])
	# Ohne die beiden Knoten: Alles läuft, danebenwerfen kostet nichts.
	contest.start(player)
	while contest.phase != ThrowingContest.Phase.RUNNING:
		await wait(1)
	for part: String in ["MissWatch", "MissMark"]:
		contest.get_node(part).queue_free()
	await wait(5)
	_lay_down(contest)
	contest.own_points = 5
	await _throw(empty, 60)
	ok(contest.own_points == 5 and lost == [1], "mittendrin abgeschaltet: weiter %d Punkte" % contest.own_points)
	contest.hand = hercules
	contest.own_points = 0
	contest.rival_points = 9
	contest.time_left = 0.02
	await wait(150)
	lines = await finish_talk()
	ok(lines == [&"still"] and not contest.is_running(), "auch ohne sie geht er zu Ende: %s" % str(lines))
	await wait(20)
	ok(contest.start(player), "und beginnt wieder")
	await wait(300)
	await jump(_at(300, 352))
	ok(not contest.is_running(), "und bricht ab")


# --- Antike ---------------------------------------------------------------------------------------------

func _check_missions() -> void:
	var list := load("res://data/missions/antiquity.tres") as MissionList
	ok(list.check().is_empty(), "Missionen-Datei ohne Fehler: %s" % str(list.check()))
	await finish_talk([2])
	await wait(200)
	await finish_talk([2])
	EventBus.mission_event.emit(&"inventor_met", 1)
	EventBus.mission_start_requested.emit(1, &"gears")
	_bag.add(load("res://data/items/gear.tres"), 6)
	await wait(5)
	EventBus.mission_hand_in_requested.emit(1, &"gears")
	EventBus.mission_event.emit(&"target_hit", 3)
	await wait(5)
	ok(_state("contest").is_empty() and (find("Stadium") as Node2D).visible and not (find("Crier") as Node2D).visible, "vor dem Verdacht ist das Stadion zu")
	EventBus.mission_event.emit(&"suspicion_heard", 1)
	await wait(20)
	ok(_state("contest") == "active" and _state("owl_eye") == "active", "beide Missionen beginnen von selbst")
	ok((find("StadiumOpen") as Node2D).visible and not (find("Stadium") as Node2D).visible and (find("Crier") as Node2D).visible, "das Tor ist offen, der Ausrufer steht davor")


func _check_hints() -> void:
	await jump(Vector2(700, 480))
	await _expect(&"crier", "Stadion und Tempel sind offen")
	await _expect(&"priestess", "danach die Priesterin", 1)
	EventBus.mission_event.emit(&"priestess_met", 1)
	await _expect(&"temple", "nach dem Gespräch mit ihr", 1)
	_bag.remove(load(AMMO), count("shuriken"))
	await _expect(&"throw_more", "nichts mehr zum Werfen", 2)
	_fill(AMMO, 10)
	EventBus.mission_event.emit(&"contest_won", 1)
	await _expect(&"temple", "nach dem Sieg im Stadion")
	_bag.add(load("res://data/items/bronze_ring.tres"), 1)
	_bag.add(load("res://data/items/owl_crystal.tres"), 1)
	EventBus.mission_event.emit(&"owl_eye_taken", 1)
	await wait(10)
	ok(_state("glasses") == "ready", "Reif und Kristall: bereit zur Abgabe")
	await _expect(&"glasses_back", "zur Erfinderin")


func _check_lost_item() -> void:
	_bag.remove(load("res://data/items/bronze_ring.tres"), 1)
	await wait(60)
	var place := find("LostRing") as LostItem
	ok(not place.is_lying() and _state("glasses") == "active", "der Reif fehlt: Die Abgabe geht nicht")
	await wait(60 * 6)
	ok(place.is_lying() and not (find("LostCrystal") as LostItem).is_lying(), "nach ein paar Sekunden liegt er vor dem Stadion")
	await _expect(&"glasses_lost", "der Bär weiß, wo")
	await jump(place.global_position + Vector2(0, 14))
	await gather(place.global_position, 30.0)
	await wait(20)
	ok(count("bronze_ring") == 1 and _state("glasses") == "ready", "aufgehoben: bereit zur Abgabe")
	await wait(60 * 6)
	ok(not place.is_lying(), "danach kommt keiner mehr nach")
	# In der Hand eines anderen Pickups am Boden zählt er auch als da.
	_bag.remove(load("res://data/items/owl_crystal.tres"), 1)
	EventBus.loot_requested.emit(load("res://data/items/owl_crystal.tres"), 1, player.global_position + Vector2(60, 40))
	await wait(60 * 7)
	ok(not (find("LostCrystal") as LostItem).is_lying(), "liegt er irgendwo am Boden, kommt kein zweiter")
	_bag.add(load("res://data/items/owl_crystal.tres"), 1)


# Trifft man die Glocken im Tempel auch ohne Schild? Von jedem Platz, an den man kommt, in jede Richtung.
func _check_direct_hits() -> void:
	var hall := find("TempleInside") as Node2D
	var space := player.get_world_2d().direct_space_state
	var map := player.get_world_2d().navigation_map
	for entry: Array in [["Hall/BellLeft", Rect2(100, 488, 88, 120)], ["Hall/BellRight", Rect2(100, 488, 88, 120)], ["OwlChamber/Bell", Rect2(18, 42, 180, 180)]]:
		var bell := (hall.get_node(entry[0] + "/Hurtbox") as Hurtbox)
		var area: Rect2 = entry[1]
		var found: Array[Vector2] = []
		for y in range(int(area.position.y), int(area.end.y), 6):
			for x in range(int(area.position.x), int(area.end.x), 6):
				var from := hall.global_position + Vector2(x, y)
				if NavigationServer2D.map_get_closest_point(map, from).distance_to(from) > 2.0:
					continue
				for offset: Vector2 in [Vector2.ZERO, Vector2(-7, -8), Vector2(7, -8), Vector2(-7, 8), Vector2(7, 8)]:
					var query := PhysicsRayQueryParameters2D.create(from, bell.global_position + offset, 1)
					if from.distance_to(bell.global_position) < 200.0 and space.intersect_ray(query).is_empty():
						found.append(Vector2(x, y))
						break
		ok(found.is_empty(), "%s: direkt zu treffen von %d Plätzen %s" % [entry[0], found.size(), str(found.slice(0, 6))])


# Gitter, Glocken, Eule, Wächter und Türen stehen nach dem Neuladen, wie man sie verlassen hat.
func _check_reload() -> void:
	(find("TempleInside").get_node("Hall/BellLeft") as Bell).ring()
	(find("TempleInside").get_node("OwlChamber/Owl") as Chest).open(player)
	await wait(20)
	EventBus.mission_hand_in_requested.emit(1, &"glasses")
	await wait(20)
	ok(_state("glasses") == "done", "die Brille ist abgegeben")
	EventBus.save_requested.emit("Prüfung")
	level.call("restart", "Prüfung")
	await wait(240)
	refresh()
	_bag = player.get_node("Inventory") as Inventory
	var hall := find("TempleInside") as Node2D
	ok((hall.get_node("Hall/BarsFront") as Door).is_on and not (hall.get_node("Hall/BarsBack") as Door).is_on, "neu geladen: das vordere Gitter ist offen, das hintere zu")
	ok((hall.get_node("OwlChamber/Bars") as Door).is_on and (hall.get_node("OwlChamber/Owl") as Chest).is_open(), "die Nische ist offen, das Auge ist weg")
	ok((hall.get_node("OwlChamber/GuardLeft") as BronzeGuard).is_halted() and (hall.get_node("GuardHall/Guard") as BronzeGuard).is_halted(), "die Wächter stehen still")
	ok((find("TempleOpen") as Node2D).visible and (find("StadiumOpen") as Node2D).visible, "Tempel und Stadion sind offen")
	ok(_state("boat") == "active" and not bool(find("MissionTracker").call("are_required_done")), "weiter geht es am Hafen: Ein Boot am Seil")
	await _expect(&"trader", "der Bär schickt zum Händler")


# --- Hilfen ---------------------------------------------------------------------------------------------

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


func _talk_to(npc: Node2D, choices: Array[int]) -> Array[StringName]:
	await _place_at(npc.global_position + Vector2(0, 17))
	await face(Vector2.UP)
	return await chat(choices)


# Was gerade im Bild ist, ohne die Punktetafel am oberen Rand.
func _view() -> Rect2:
	var half := get_viewport().get_visible_rect().size * 0.5 / get_viewport().get_camera_2d().zoom
	var view := Rect2(get_viewport().get_camera_2d().get_screen_center_position() - half, half * 2.0)
	return view.grow_side(SIDE_TOP, -17.0)


# Liegen alle Scheiben im Bild, und keine unter der Punktetafel am oberen Rand?
func _sees_targets(contest: ThrowingContest) -> bool:
	var view := _view()
	for node in contest.get_node("Targets").get_children():
		var target := node as ThrowTarget
		var box := Rect2(target.global_position - Vector2(10.0, 30.0), Vector2(20.0, 30.0))
		if not view.encloses(box):
			print("      %s liegt bei %s, zu sehen ist %s" % [target.name, box, view])
			return false
	return true


# Alle Scheiben liegen und bleiben liegen: Jeder Wurf geht daneben.
func _lay_down(contest: ThrowingContest) -> void:
	for node in contest.get_node("Targets").get_children():
		var target := node as ThrowTarget
		target.up_after = 0.0
		target.knock_down()


# Wartet, bis die rote Zahl wieder weg ist. Liefert, wie viele Bilder lang sie dastand und ob sie
# immer rot, ganz im Bild und unter der Punktetafel war.
func _watch_mark(contest: ThrowingContest) -> Array:
	var seen := 0
	var is_fine := true
	for frame in 240:
		await wait(1)
		var label := _mark_of(contest)
		if label == null:
			if seen > 0:
				break
			continue
		seen += 1
		var color := label.get_theme_color("font_color")
		if label.text != "-1" or color.r < 0.9 or color.g > 0.4 or not _view().encloses(Rect2(label.global_position, label.size)):
			is_fine = false
			print("      %s bei %s, zu sehen ist %s" % [label.text, label.global_position, _view()])
	return [seen, is_fine]


# Die rote Zahl, die gerade zeigt, was ein Fehlwurf gekostet hat.
func _mark_of(contest: ThrowingContest) -> Label:
	for child in contest.get_node("MissMark").get_children():
		if child is Label and not child.is_queued_for_deletion():
			return child
	return null


# So viele Krüge stehen gerade in der Bahn.
func _jugs_of(contest: ThrowingContest) -> int:
	var result := 0
	for child in contest.get_children():
		if child is Destructible and not child.is_queued_for_deletion():
			result += 1
	return result


# Sofort dorthin, ohne Blende - innerhalb eines Raums.
func _place_at(point: Vector2) -> void:
	player.global_position = point
	player.velocity = Vector2.ZERO
	await wait(4)


func _fill(path: String, amount: int) -> void:
	var item := load(path) as ItemData
	var missing := amount - _bag.count(item)
	if missing > 0:
		_bag.add(item, missing)


func _lying(around: Vector2, radius: float) -> int:
	var result := 0
	for node in find("LootSpawner").get_children():
		if node is Pickup and not node.is_queued_for_deletion() and (node as Pickup).global_position.distance_to(around) <= radius:
			result += 1
	return result


func _spot(shield: String) -> Vector2:
	return (_yard.get_node(shield + "/Reflector") as Node2D).global_position


func _at(x: float, y: float) -> Vector2:
	return _yard.global_position + Vector2(x, y)


func _state(mission: String) -> String:
	return String(find("MissionTracker").call("get_state", StringName(mission)))
