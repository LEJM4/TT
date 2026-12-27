extends "res://docs/pruefung/check_base.gd"
## Spielt die Burg im Mittelalter einmal mit echten Tasten durch (L3b): Ankunft, Wachen,
## Dorfnarr, Kinderkleider, Fangen, Mütze abgeben, Vorstellung, Wachstube mit Fass, Kampf
## und Burgplan. Was davor im Dorf geschieht, spielt play_village.gd; hier ist es erledigt.
## Szene: levels/middle_ages/middle_ages.tscn · Angabe ohne_fass: in der Wachstube nicht
## verstecken, die Wachen sehen die Figur sofort.

var _caught := 0


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	await _prepare()
	await _arrive()
	await _get_caught()
	await _meet_jester()
	await _clothes()
	await _play_tag()
	await _hand_in()
	await _guardroom()
	await _look_after()


# So steht es, wenn das Dorf gespielt ist: beide Missionen erfüllt, Schwert angelegt, Bär dabei.
func _prepare() -> void:
	EventBus.mission_event.emit(&"maid_found", 1)
	EventBus.mission_start_requested.emit(1, &"errand")
	var bag := player.get_node("Inventory") as Inventory
	bag.add(load("res://data/items/fish.tres"), 1)
	bag.add(load("res://data/items/wheat.tres"), 8)
	bag.add(load("res://data/items/iron_sword.tres"), 1)
	(player.get_node("Equipment") as Equipment).equip(load("res://data/items/iron_sword.tres"))
	GameState.unlock(&"melee")
	GameState.unlock(&"dash")
	await wait(20)
	EventBus.mission_hand_in_requested.emit(1, &"errand")
	EventBus.mission_start_requested.emit(1, &"castle")
	EventBus.companion_join_requested.emit(1, &"bear", player.global_position + Vector2(40, 30))
	await wait(150)
	await close_talk()
	ok(_state("errand") == "done" and _state("castle") == "active", "Vorbereitung: In die Burg läuft")
	for guard in find("Watch").get_children():
		if guard is WatchGuard:
			var catcher := guard.get_node("Catcher") as Catcher
			catcher.caught.connect(_on_caught.bind(guard))
			guard.alerted.connect(func() -> void: print("%5.1f s  %s bei %s bemerkt sie bei %s" % [seconds(), guard.name, str(guard.global_position.round()), str(player.global_position.round())]))


func _on_caught(victim: Node2D, guard: Node2D) -> void:
	_caught += 1
	print("%5.1f s  %s erwischt sie bei %s" % [seconds(), guard.name, str(victim.global_position.round())])


func _arrive() -> void:
	await jump(_place("ArrivalSpot"))
	ok(_state("castle") == "active", "angekommen, der Narr fehlt noch: castle %s" % _state("castle"))
	await wait(200)
	ok(_caught == 0, "am Tor lassen die Wachen sie in Ruhe")
	await walk(_place("MaidCastle") + Vector2(0, 17), "zur Magd")
	var lines := await chat()
	ok(lines.size() == 3, "die Magd erzählt vom Narren: %s" % str(lines))
	await walk(_place("UnlockSneak") + Vector2(0, 12), "zur Schriftrolle", 5.0)
	await tap("interact")
	await wait(20)
	ok(GameState.is_unlocked(&"sneak"), "Schleichen gelernt")


# Mitten auf den Platz, den Wachen vor die Nase.
func _get_caught() -> void:
	var guard := find("GuardPlaza") as Node2D
	await walk(Vector2(2160, 520), "zum Platz", 6.0)
	var window := find("DialogWindow")
	var frames := 0
	while not bool(window.call("is_open")) and frames < 3600:
		var way := guard.global_position - player.global_position
		steer(way.normalized() if way.length() > 20.0 else Vector2.ZERO)
		await wait(1)
		frames += 1
	steer(Vector2.ZERO)
	ok(bool(window.call("is_open")) and _caught == 1, "eine Wache hat sie nach %.1f s erwischt" % (frames / 60.0))
	var life := float(player.get_node("Health").get("current"))
	var lines := await finish_talk()
	ok(lines == [&"halt"], "sie sagt: %s" % str(lines))
	await wait(70)
	ok(player.global_position.distance_to(_place("ReleaseSpot")) < 6.0, "abgesetzt am Tor: %s, Leben %.0f" % [str(player.global_position.round()), life])
	ok(life >= 99.0, "ohne Schaden")
	await wait(240)
	print("         Wache danach: ", guard.get_node("Brain").call("get_display_name"))


func _meet_jester() -> void:
	# An der Mauer entlang; in Reichweite der Wache vor der Bühne geduckt.
	await walk(Vector2(2060, 640), "nach links am Wagen vorbei", 6.0)
	await walk(Vector2(1830, 560), "unter die Bäume", 8.0)
	await walk(Vector2(1800, 360), "die Mauer hinauf", 8.0)
	await _wait_until_free()
	await walk(_place("HutDoor") + Vector2(0, 26), "zur Hütte", 6.0, true)
	ok(_caught == 1, "ungesehen bis zur Hütte")
	await _through(_place("HutDoor"), Vector2.UP)
	ok(_room() == "jester_hut", "in der Hütte: %s" % str(player.global_position.round()))
	var bear := get_tree().get_first_node_in_group("companions") as Node2D
	await wait(60)
	ok(bear != null and bear.global_position.x < 2700.0, "der Bär wartet draussen: %s" % str(bear.global_position.round()))
	await walk(_place("Jester") + Vector2(0, 17), "zum Narren")
	var lines := await chat([1])
	ok(_state("castle") == "done" and _state("jester_hat") == "active", "Narr gefunden, Auftrag: %s" % str(lines))
	lines = await chat()
	ok(lines[0] == &"wait", "er wartet: %s" % str(lines))
	await _through(_place("JesterHut") + Vector2(128, 150), Vector2.DOWN)
	ok(_room() == "castle_yard", "wieder draussen: %s" % str(player.global_position.round()))
	await wait(60)
	ok(bear.global_position.distance_to(player.global_position) < 70.0, "der Bär ist wieder da: %.0f px" % bear.global_position.distance_to(player.global_position))


func _clothes() -> void:
	await _wait_until_free()
	await walk(_place("LaundryKids") + Vector2(0, 12), "zur Wäscheleine", 5.0, true)
	await tap("interact")
	await wait(20)
	ok(_costume() == 1 and not bool(find("LaundryKids").get("is_on")), "Kinderkleider genommen")
	await tap("disguise")
	await wait(10)
	ok(player.is_in_group("costume_child"), "als Kind verkleidet")
	await wait(30)
	await tap("disguise")
	await wait(10)
	ok(not player.is_in_group("costume_child"), "und wieder ausgezogen")
	await wait(30)
	await tap("disguise")
	await wait(10)
	# Der Wache mitten in den Weg.
	var guard := find("GuardPlaza") as Node2D
	await walk(Vector2(2030, 470), "auf den Platz", 6.0)
	var frames := 0
	while player.global_position.distance_to(guard.global_position) > 24.0 and frames < 1800:
		steer((guard.global_position - player.global_position).normalized())
		await wait(1)
		frames += 1
	steer(Vector2.ZERO)
	await wait(120)
	ok(_caught == 1, "die Wache sieht nur ein Kind")


func _play_tag() -> void:
	var kid := find("HatKid") as TagKid
	var tries := 0
	while count("jester_hat") == 0 and tries < 4:
		tries += 1
		await _reach(kid)
		var lines := await chat([1])
		if tries == 1:
			ok(lines.has(&"go"), "das Kind lädt ein: %s" % str(lines))
		var start := seconds()
		var frames := 0
		while kid.is_playing() and frames < 4200:
			var way := kid.global_position - player.global_position
			steer(way.normalized())
			if way.length() > 30.0:
				Input.action_press("sprint")
			else:
				Input.action_release("sprint")
			await wait(1)
			frames += 1
		steer(Vector2.ZERO)
		Input.action_release("sprint")
		print("         Runde %d: %d-mal gefangen in %.1f s, Ausdauer %.0f" % [tries, kid.count, seconds() - start, float(player.get_node("Stamina").get("current")) if player.has_node("Stamina") else -1.0])
		await wait(10)
		lines = await finish_talk([2])
		print("         ", lines)
		await wait(60)
	ok(count("jester_hat") == 1, "Fangen gewonnen in Runde %d" % tries)
	ok((kid.get_node("CharacterView") as CharacterView).skin == kid.done_skin, "das Kind trägt keine Mütze mehr")
	ok(_state("jester_hat") == "ready", "Mission bereit")


func _hand_in() -> void:
	await walk(Vector2(1990, 440), "vom Platz herunter", 6.0)
	await _wait_until_free()
	await walk(_place("HutDoor") + Vector2(0, 26), "zur Hütte, als Kind", 6.0, true)
	await _through(_place("HutDoor"), Vector2.UP)
	await walk(_place("Jester") + Vector2(0, 17), "zum Narren")
	var coins := count("coin")
	var lines := await chat([1])
	ok(_state("jester_hat") == "done" and count("jester_hat") == 0 and count("coin") == coins + 5, "Mütze zurück: %s" % str(lines))
	ok(_state("castle_plan") == "active", "Der Plan der Burg beginnt")
	await wait(60)
	ok(not (find("Jester") as Node2D).visible, "der Narr ist fort")
	await _through(_place("JesterHut") + Vector2(128, 150), Vector2.DOWN)
	ok((find("JesterShow") as Node2D).visible and (find("Audience") as Node2D).visible, "er steht auf der Bühne, davor die Zuschauer")
	ok(not (find("Watch") as Node2D).visible and not (find("Doorkeeper") as Node2D).visible, "keine Wache mehr auf Streife")
	await walk(Vector2(1760 + 296, 64 + 150), "neben die Bühne", 5.0)
	await walk(_place("JesterShow") + Vector2(0, 30), "vor die Bühne", 5.0)
	await face(Vector2.UP)
	lines = await chat()
	ok(lines.size() == 2, "er macht Witze: %s" % str(lines))


func _guardroom() -> void:
	var hide := not OS.get_cmdline_user_args().has("ohne_fass")
	await walk(_place("GuardroomDoor") + Vector2(0, 26), "zum Wachhaus", 6.0, true)
	await _through(_place("GuardroomDoor"), Vector2.UP)
	ok(_room() == "guardroom", "in der Wachstube: %s" % str(player.global_position.round()))
	if player.is_in_group("costume_child"):
		await tap("disguise")
		await wait(20)
	var ambush := find("Ambush") as GuardAmbush
	await walk(ambush.global_position + Vector2(0, 10), "zum Tisch", 5.0)
	await face(Vector2.UP)
	var lines := await chat()
	ok(lines == [&"read", &"steps"], "der Plan: %s" % str(lines))
	ok(ambush.step == GuardAmbush.Step.HIDING, "Schritte vor der Tür")
	await wait(20)
	ok(not bool(find("DoorLeft").get("is_on")), "die Tür ist zu")
	if hide:
		await walk(ambush.barrel.global_position + Vector2(0, 9), "zum Fass", 5.0, true)
		await tap("interact")
		await wait(10)
		ok(player.is_in_group("in_hiding"), "im Fass, Zeit übrig: %.1f s" % float(ambush.get("_wait")))
	var window := find("DialogWindow")
	var frames := 0
	var said: Array[StringName] = []
	while ambush.step != GuardAmbush.Step.FIGHT and frames < 3000:
		if bool(window.call("is_open")):
			said.append_array(await finish_talk())
		await wait(1)
		frames += 1
	ok(ambush.step == GuardAmbush.Step.FIGHT, "Kampf nach %.1f s: %s" % [frames / 60.0, str(said)])
	ok(player.visible and not player.is_in_group("in_hiding"), "sie steht im Raum: %s" % str(player.global_position.round()))
	ok(ambush.barrel.visible != hide, "das Fass ist %s" % ("zerbrochen" if hide else "noch ganz"))
	await _fight()
	ok(ambush.is_done and count("castle_plan") == 1, "Burgplan bekommen")
	ok(_state("castle_plan") == "done", "Mission Der Plan der Burg erfüllt")
	ok(_state("royal_dish") == "ready", "danach beginnt von selbst: Ein Gericht für den König")
	await wait(30)
	ok(bool(find("DoorLeft").get("is_on")), "die Tür ist wieder offen")
	await _through(_place("Guardroom") + Vector2(144, 172), Vector2.DOWN)
	ok(_room() == "castle_yard", "wieder im Hof: %s" % str(player.global_position.round()))


# Neu geladen steht alles so da, wie es war.
func _look_after() -> void:
	EventBus.save_requested.emit("Prüfung")
	level.call("restart", "Prüfung")
	await wait(200)
	refresh()
	var ambush := find("Ambush") as GuardAmbush
	ok(ambush.is_done and not ambush.barrel.visible == not OS.get_cmdline_user_args().has("ohne_fass"), "nach dem Laden: Hinterhalt überstanden, Fass %s" % ("da" if ambush.barrel.visible else "weg"))
	ok((find("JesterShow") as Node2D).visible and not (find("Jester") as Node2D).visible, "der Narr ist auf der Bühne")
	ok(not (find("Watch") as Node2D).visible, "die Wachen schauen zu")
	ok(_costume() == 1 and count("castle_plan") == 1, "Kinderkleider und Plan im Inventar")
	ok(not bool(find("LaundryKids").get("is_on")), "die Leine ist leer")


func _fight() -> void:
	var frames := 0
	while frames < 3600 and is_instance_valid(player) and player.get("is_dead") != true:
		var foe: Node2D = null
		for node in get_tree().current_scene.find_children("*", "CastleGuard", true, false):
			var guard := node as CastleGuard
			if guard.is_dead:
				continue
			if foe == null or guard.global_position.distance_to(player.global_position) < foe.global_position.distance_to(player.global_position):
				foe = guard
		if foe == null:
			break
		var way := foe.global_position - player.global_position
		if way.length() > 20.0:
			steer(way.normalized())
			await wait(1)
			frames += 1
		else:
			steer(Vector2.ZERO)
			await strike(foe.global_position)
			frames += 30
	steer(Vector2.ZERO)
	ok(player.get("is_dead") != true, "Kampf gewonnen nach %.1f s, Leben %.0f" % [frames / 60.0, float(player.get_node("Health").get("current"))])
	await wait(30)


# Wartet vor der Hütte oder an der Mauer, bis die Wache vor der Bühne nach rechts geht.
func _wait_until_free() -> void:
	var guard := find("GuardStage") as WatchGuard
	var frames := 0
	while frames < 3600 and guard.visible:
		if guard.global_position.x > 1760 + 200 and guard.facing.x > 0.5:
			break
		if _caught > 1:
			break
		await wait(1)
		frames += 1
	print("         gewartet: %.1f s" % (frames / 60.0))


# Zum Kind gehen, bis es ansprechbar ist.
func _reach(kid: Node2D) -> void:
	var frames := 0
	while frames < 1800:
		var way := kid.global_position - player.global_position
		if way.length() < 18.0:
			break
		steer(way.normalized())
		await wait(1)
		frames += 1
	steer(Vector2.ZERO)
	await face(kid.global_position - player.global_position)
	await wait(5)


func _through(door: Vector2, direction: Vector2) -> void:
	var before := player.global_position
	for i in 120:
		steer((door - player.global_position).normalized() if absf(door.x - player.global_position.x) > 2.0 else direction)
		await wait(1)
		if player.global_position.distance_to(before) > 200.0:
			break
	steer(Vector2.ZERO)
	if player.global_position.distance_to(before) <= 200.0:
		var hits := []
		for index in player.get_slide_collision_count():
			hits.append(player.get_slide_collision(index).get_collider().name)
		print("         kommt nicht durch: von %s nach %s, Tür %s, stößt an %s, Gespräch offen %s" % [str(before.round()), str(player.global_position.round()), str(door.round()), str(hits), str(find("DialogWindow").call("is_open"))])
	await wait(60)


func _room() -> String:
	for node in get_tree().get_nodes_in_group("rooms"):
		if (node as Room).contains(player.global_position):
			return (node as Room).room_id
	return ""


func _costume() -> int:
	return int(player.get_node("Inventory").call("count", load("res://data/costumes/child_clothes.tres")))


func _place(node_name: String) -> Vector2:
	return (find(node_name) as Node2D).global_position


func _state(mission: String) -> String:
	return String(find("MissionTracker").call("get_state", StringName(mission)))
