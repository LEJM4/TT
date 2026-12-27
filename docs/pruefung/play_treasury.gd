extends "res://docs/pruefung/check_base.gd"
## Spielt das Ende des Mittelalters mit echten Tasten durch (L3c): Küche mit Koch und Drache,
## Dienerfrack, Tor zum Thronsaal, König, Schlüssel, Keller, Schatzkammer, Hauptmann, Rettung
## der Drachenmutter und Heimflug. Was davor geschieht, spielen play_village.gd und
## play_castle.gd; hier ist es erledigt.
## Szene: levels/middle_ages/middle_ages.tscn
## Angaben: abgeben  das mitgebrachte Gewürz gleich beim Koch abgeben, der Drache geht leer aus
##          schwert  den Hauptmann besiegen und die Pfeiler mit dem Schwert zerschlagen
##          sterben  im Kampf einmal sterben und wiederkommen
##          ab=keller, ab=schatz  erst dort beginnen

const COSTUME := "costume_servant"

var _caught := 0


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	await _prepare()
	var start := argument("ab")
	if start.is_empty():
		await _kitchen()
		await _palace_gate()
		await _king()
		await _steal_key()
	else:
		await _skip_to(start)
	if start != "schatz":
		await _cellar()
	if _room() != "vault":
		ok(false, "nicht in der Schatzkammer - der Rest entfällt")
		return
	await _vault()
	if not is_instance_valid(level):
		refresh()
	if not (level.get_node("Vault/Rescue") as DragonRescue).is_done:
		ok(false, "die Mutter ist nicht gerettet - der Rest entfällt")
		return
	await _look_after()
	await _fly_home()


# So steht es, wenn Dorf und Burg gespielt sind: Burgplan gefunden, Gewürz von der Magd dabei.
func _prepare() -> void:
	var bag := player.get_node("Inventory") as Inventory
	EventBus.mission_event.emit(&"maid_found", 1)
	EventBus.mission_start_requested.emit(1, &"errand")
	bag.add(load("res://data/items/fish.tres"), 1)
	bag.add(load("res://data/items/wheat.tres"), 8)
	bag.add(load("res://data/items/iron_sword.tres"), 1)
	(player.get_node("Equipment") as Equipment).equip(load("res://data/items/iron_sword.tres"))
	for unlock: StringName in [&"melee", &"dash", &"sneak"]:
		GameState.unlock(unlock)
	await wait(20)
	EventBus.mission_hand_in_requested.emit(1, &"errand")
	EventBus.mission_start_requested.emit(1, &"castle")
	await wait(5)
	EventBus.mission_event.emit(&"castle_arrived", 1)
	EventBus.mission_event.emit(&"jester_found", 1)
	EventBus.mission_start_requested.emit(1, &"jester_hat")
	bag.add(load("res://data/items/jester_hat.tres"), 1)
	bag.add(load("res://data/costumes/child_clothes.tres"), 1)
	await wait(5)
	EventBus.mission_hand_in_requested.emit(1, &"jester_hat")
	EventBus.mission_start_requested.emit(1, &"castle_plan")
	await wait(30)
	ok(_state("castle_plan") == "active" and _state("royal_dish") == "", "Vorbereitung: Der Plan der Burg läuft, die Küche noch nicht")
	await jump(_place("KitchenDoor") + Vector2(0, 40))
	ok((find("KitchenServant") as Node2D).visible, "der Diener steht vor der Küche")
	var before := player.global_position
	for i in 60:
		steer(Vector2.UP)
		await wait(1)
	steer(Vector2.ZERO)
	ok(_room() == "castle_yard", "er lässt niemanden vorbei: %.0f px" % before.distance_to(player.global_position))
	await face(Vector2.UP)
	var lines := await chat()
	ok(lines == [&"closed", &"later"], "er sagt: %s" % str(lines))
	EventBus.mission_event.emit(&"castle_plan_taken", 1)
	await wait(90)
	ok(_state("castle_plan") == "done" and _state("royal_dish") == "ready", "Plan gefunden, danach beginnt von selbst: Ein Gericht für den König (%s)" % _state("royal_dish"))
	ok(not (find("KitchenServant") as Node2D).visible and (find("ServantAudience") as Node2D).visible, "die Diener schauen dem Narren zu")
	ok(count("spice") == 1, "das Gewürz der Magd ist dabei")


# --- Küche --------------------------------------------------------------------------------------------
func _kitchen() -> void:
	await _through(_place("KitchenDoor"), Vector2.UP)
	ok(_room() == "kitchen", "in der Küche: %s" % str(player.global_position.round()))
	var dragon := find("KitchenDragon") as Thief
	if OS.get_cmdline_user_args().has("abgeben"):
		await walk(_place("Cook") + Vector2(0, 17), "schnell zum Koch", 5.0, true)
		ok(count("spice") == 1, "schneller als der Drache (%s)" % Thief.MODE_NAMES[dragon.mode])
		await _hand_over()
		return
	# Einmal zuschlagen, einmal stehlen lassen.
	var hits := 0
	var frames := 0
	while frames < 1800 and hits == 0:
		if dragon.is_carrying():
			await _chase(dragon)
			hits += 1
			break
		await wait(1)
		frames += 1
	ok(hits == 1, "der Drache stiehlt das Gewürz nach %.1f s, ein Hieb hält ihn auf (%s)" % [frames / 60.0, Thief.MODE_NAMES[dragon.mode]])
	await wait(40)
	await gather(player.global_position, 60.0)
	ok(count("spice") == 1, "das Gewürz ist wieder da")
	frames = 0
	while frames < 4200 and count("spice") == 1:
		await wait(1)
		frames += 1
	ok(count("spice") == 0, "nach %.1f s Schmollen stiehlt er es noch einmal" % (frames / 60.0))
	while frames < 6000 and dragon.is_carrying():
		await wait(1)
		frames += 1
	await wait(30)
	ok(_state("royal_dish") == "active", "und entwischt damit: Mission %s" % _state("royal_dish"))
	await walk(_place("Cook") + Vector2(0, 17), "zum Koch", 5.0)
	var lines := await chat()
	ok(lines.size() == 3 and lines[-1] == &"where", "er schickt sie suchen: %s" % str(lines))
	var spots := level.get_node("Kitchen/SearchSpots")
	for spot: Array in [["Pot", Vector2(8, 18), Vector2.UP], ["Shelf", Vector2(0, 14), Vector2.UP], ["Cabinet", Vector2(0, 14), Vector2.UP], ["Fish", Vector2(-16, 0), Vector2.RIGHT]]:
		await walk((spots.get_node(spot[0]) as Node2D).global_position + spot[1], "zu %s" % spot[0], 5.0)
		await face(spot[2])
		lines = await chat()
		ok(lines == [&"empty"] and count("spice") == 0, "%s: %s" % [spot[0], str(lines)])
	await walk((spots.get_node("Flour") as Node2D).global_position + Vector2(-2, 14), "zum Mehl", 5.0, true)
	await face(Vector2.UP)
	lines = await chat()
	await wait(10)
	ok(lines == [&"found"] and count("spice") == 1, "im Mehl: %s, Gewürz %d" % [str(lines), count("spice")])
	lines = await chat()
	ok(lines == [&"empty"] and count("spice") == 1, "ein zweites gibt es nicht: %s" % str(lines))
	await walk(_place("Cook") + Vector2(0, 17), "zurück zum Koch", 5.0, true)
	await _hand_over()
	await walk((spots.get_node("Flour") as Node2D).global_position + Vector2(-2, 14), "noch einmal zum Mehl", 5.0)
	await face(Vector2.UP)
	lines = await chat()
	ok(lines == [&"empty"] and count("spice") == 0, "danach ist das Mehl leer: %s" % str(lines))


func _hand_over() -> void:
	await face(Vector2.UP)
	var lines := await chat([1])
	await wait(30)
	ok(lines.has(&"clothes") and _state("royal_dish") == "done", "Gewürz abgegeben: %s" % str(lines))
	ok(count("spice") == 0 and count("royal_soup") == 1 and _clothes() == 1, "dafür Königssuppe und Dienerfrack")
	ok(_state("royal_key") == "active", "danach beginnt von selbst: Der Schlüssel des Königs")
	await wait(40)
	ok(not (find("KitchenDragon") as Node2D).visible, "der Drache ist fort")


func _chase(dragon: Thief) -> void:
	var frames := 0
	while frames < 600 and dragon.is_carrying():
		var way := dragon.global_position - player.global_position
		if way.length() > 15.0:
			steer(way.normalized())
			await wait(1)
			frames += 1
		else:
			steer(Vector2.ZERO)
			await strike(dragon.global_position)
			frames += 30
	steer(Vector2.ZERO)


# --- Thronsaal ------------------------------------------------------------------------------------------
func _palace_gate() -> void:
	await _through(_place_in("Kitchen/Exit"), Vector2.DOWN)
	ok(_room() == "castle_yard", "wieder im Hof: %s" % str(player.global_position.round()))
	await walk(_place("PalaceGuardLeft") + Vector2(0, 17), "zur Wache am Tor", 5.0, true)
	await face(Vector2.UP)
	var lines := await chat()
	ok(lines == [&"smell"], "in eigenen Kleidern: %s" % str(lines))
	var bag := player.get_node("Inventory") as Inventory
	bag.remove(load("res://data/items/royal_soup.tres"), 1)
	await _dress()
	await face(Vector2.UP)
	lines = await chat()
	ok(lines == [&"empty"], "als Diener ohne Suppe: %s" % str(lines))
	ok(not bool(find("PalaceGate").get("is_on")), "das Tor ist zu")
	bag.add(load("res://data/items/royal_soup.tres"), 1)
	await wait(10)
	lines = await chat()
	await wait(20)
	ok(lines == [&"pass"] and bool(find("PalaceGate").get("is_on")), "als Diener mit Suppe geht das Tor auf: %s" % str(lines))
	await walk(_place("ThroneDoor") + Vector2(0, 44), "vor das Tor", 5.0)
	await _through(_place("ThroneDoor"), Vector2.UP)
	ok(_room() == "throne_room", "im Thronsaal: %s" % str(player.global_position.round()))


func _king() -> void:
	var king := find("King") as King
	var captain := find("CaptainStairs") as Node2D
	await walk(captain.global_position + Vector2(0, 17), "zum Hauptmann", 5.0)
	await face(Vector2.UP)
	var lines := await chat()
	ok(lines == [&"stairs"], "er bewacht die Treppe: %s" % str(lines))
	for i in 60:
		steer(Vector2.UP)
		await wait(1)
	steer(Vector2.ZERO)
	ok(_room() == "throne_room", "an ihm kommt niemand vorbei")
	await walk(king.global_position + Vector2(0, 11), "an die Tafel", 4.0)
	await face(Vector2.UP)
	await _undress()
	lines = await chat()
	ok(lines == [&"out"], "ohne Frack: %s" % str(lines))
	await _dress()
	lines = await chat()
	ok(lines == [&"soup", &"captain"], "serviert: %s" % str(lines))
	await wait(5)
	ok(king.phase == King.Phase.EATING and count("royal_soup") == 0, "er isst")
	var frames := 0
	var window := find("DialogWindow")
	while not bool(window.call("is_open")) and frames < 600:
		await wait(1)
		frames += 1
	lines = await finish_talk()
	ok(lines == [&"full", &"snore"] and king.phase == King.Phase.NAPPING, "nach %.1f s ist er satt und schläft: %s" % [frames / 60.0, str(lines)])
	frames = 0
	while captain.global_position.distance_to(_place("WindowSpot")) > 3.0 and frames < 1500:
		await wait(1)
		frames += 1
	ok(captain.global_position.distance_to(_place("WindowSpot")) < 4.0, "der Hauptmann steht nach %.1f s am Fenster" % (frames / 60.0))


# Erst einmal erwischen lassen, dann richtig: schleichen und stillstehen.
func _steal_key() -> void:
	var king := find("King") as King
	var napper := king.get_node("Napper") as Napper
	(king.get_node("Catcher") as Catcher).caught.connect(func(_victim: Node2D) -> void: _caught += 1)
	var frames := 0
	while _caught == 0 and frames < 1800:
		steer(Vector2.LEFT if frames / 20 % 2 == 0 else Vector2.RIGHT)
		await wait(1)
		frames += 1
	steer(Vector2.ZERO)
	ok(_caught == 1, "wer herumläuft, wird nach %.1f s ertappt" % (frames / 60.0))
	await wait(10)
	var lines := await finish_talk()
	await wait(70)
	ok(lines == [&"caught"] and player.global_position.distance_to(_place("ReleaseSpot", "ThroneRoom")) < 6.0, "zurück an der Tür: %s" % str(player.global_position.round()))
	var start := seconds()
	var stops := 0
	Input.action_press("sneak")
	for goal: Vector2 in [Vector2(192, 160), Vector2(122, 122), Vector2(122, 62), Vector2(134, 57)]:
		var point: Vector2 = (level.get_node("ThroneRoom") as Node2D).global_position + goal
		var steps := 0
		while player.global_position.distance_to(point) > 3.0 and steps < 3000:
			if napper.mode == Napper.Mode.SLEEPING:
				steer((point - player.global_position).normalized())
			else:
				if napper.mode == Napper.Mode.STIRRING and player.velocity.length() > 1.0:
					stops += 1
				steer(Vector2.ZERO)
			await wait(1)
			steps += 1
		steer(Vector2.ZERO)
	ok(_caught == 1, "in %.1f s zum Schlüssel geschlichen, dabei %d-mal stillgestanden" % [seconds() - start, stops])
	for i in 900:
		if napper.mode == Napper.Mode.SLEEPING:
			break
		await wait(1)
	await face(Vector2.RIGHT)
	await tap("interact")
	await wait(20)
	Input.action_release("sneak")
	ok(count("vault_key") == 1 and king.is_deep_asleep(), "Schlüssel genommen, der König schläft tief")
	ok(_state("royal_key") == "done" and _state("free_dragon") == "active", "danach beginnt von selbst: Das Weinen in der Tiefe")
	await walk(_place("CaptainStairs") + Vector2(16, 6), "zum Hauptmann am Fenster", 6.0)
	await face(Vector2.LEFT)
	lines = await chat()
	ok(lines == [&"window"], "er schaut hinaus: %s" % str(lines))


# --- Keller -----------------------------------------------------------------------------------------------
func _cellar() -> void:
	if _room() != "cellar":
		await walk(_place_in("ThroneRoom/StairsDown") + Vector2(0, 34), "zur Treppe", 4.0)
		await _through(_place_in("ThroneRoom/StairsDown"), Vector2.UP)
	ok(_room() == "cellar", "im Keller: %s" % str(player.global_position.round()))
	var cellar := level.get_node("Cellar") as Node2D
	var guards: Array[WatchGuard] = [cellar.get_node("Watch/GuardWest") as WatchGuard, cellar.get_node("Watch/GuardEast") as WatchGuard]
	for guard in guards:
		(guard.get_node("Catcher") as Catcher).caught.connect(func(_victim: Node2D) -> void: _caught += 1)
		guard.alerted.connect(func() -> void: print("%5.1f s  %s bei %s bemerkt sie bei %s" % [seconds(), guard.name, str((guard.global_position - cellar.global_position).round()), str((player.global_position - cellar.global_position).round())]))
	var before := _caught
	await wait(1200)
	ok(_caught == before, "an der Treppe lassen einen die Wachen 20 s in Ruhe")
	# Im Frack einer Wache vor die Nase.
	await _dress()
	var frames := 0
	while _caught == before and frames < 2400:
		var way := guards[0].global_position - player.global_position
		steer(way.normalized() if way.length() > 18.0 else Vector2.ZERO)
		await wait(1)
		frames += 1
	steer(Vector2.ZERO)
	await wait(6)
	var lines := await finish_talk()
	await wait(80)
	ok(_caught == before + 1 and lines == [&"halt"], "auf den Frack fallen sie nicht herein: %s" % str(lines))
	ok(player.global_position.distance_to(cellar.global_position + Vector2(42, 104)) < 6.0, "zurück an der Treppe: %s" % str(player.global_position.round()))
	await _undress()
	await _sneak_past(cellar, guards)
	await walk(_place("VaultDoor") + Vector2(0, 14), "vor die Schatzkammer", 5.0)
	await face(Vector2.UP)
	ok(not bool(find("VaultDoor").get("is_on")), "die Tür ist zu")
	await tap("interact")
	await wait(20)
	ok(bool(find("VaultDoor").get("is_on")) and count("vault_key") == 0, "der Schlüssel passt")
	await wait(10)
	ok(_state("free_dragon") == "active", "Mission: Tür zur Schatzkammer")
	await _through(_place_in("Cellar/VaultDoorway"), Vector2.UP)
	ok(_room() == "vault", "in der Schatzkammer: %s" % str(player.global_position.round()))


# Alles bis vor die Kellertreppe oder die Schatzkammer als erledigt melden.
func _skip_to(part: String) -> void:
	EventBus.mission_hand_in_requested.emit(1, &"royal_dish")
	await wait(20)
	EventBus.mission_event.emit(&"king_served", 1)
	EventBus.mission_event.emit(&"king_key_taken", 1)
	(player.get_node("Inventory") as Inventory).add(load("res://data/items/vault_key.tres"), 1)
	await wait(10)
	ok(_state("free_dragon") == "active", "übersprungen bis %s" % part)
	var cellar := (level.get_node("Cellar") as Node2D).global_position
	if part == "keller":
		await jump(cellar + Vector2(40, 82))
		return
	await jump(cellar + Vector2(424, 74))
	await face(Vector2.UP)
	await tap("interact")
	await wait(30)
	await _through(_place_in("Cellar/VaultDoorway"), Vector2.UP)


# Hinter der ersten Wache her, geduckt: Biegt sie in den Gang ab, geht es oben weiter.
func _sneak_past(cellar: Node2D, guards: Array[WatchGuard]) -> void:
	var start := seconds()
	var tries := 0
	var guard := guards[0]
	while tries < 4:
		tries += 1
		var before := _caught
		var frames := 0
		await walk(cellar.global_position + Vector2(74, 74), "neben die Treppe", 5.0)
		Input.action_press("sneak")
		# Warten, bis sie oben links war und von dort nach rechts geht.
		while frames < 3000 and guard.global_position.distance_to(cellar.global_position + Vector2(118, 56)) > 6.0:
			await wait(1)
			frames += 1
		while frames < 3000 and not (guard.global_position.x > cellar.global_position.x + 150.0 and guard.facing.x > 0.7 and guard.global_position.y < cellar.global_position.y + 70.0):
			await wait(1)
			frames += 1
		for goal: Vector2 in [Vector2(196, 42), Vector2(300, 38), Vector2(384, 68)]:
			var point := cellar.global_position + goal
			var steps := 0
			while player.global_position.distance_to(point) > 4.0 and steps < 2400 and _caught == before:
				var way := player.global_position - guard.global_position
				var is_close := way.length() < 44.0 or (way.length() < 58.0 and guard.facing.dot(way.normalized()) > 0.3)
				steer(Vector2.ZERO if is_close else (point - player.global_position).normalized())
				await wait(1)
				steps += 1
			steer(Vector2.ZERO)
		Input.action_release("sneak")
		if _caught == before and player.global_position.x > cellar.global_position.x + 380.0:
			ok(true, "an den Wachen vorbei nach %.1f s, Versuch %d" % [seconds() - start, tries])
			return
		await wait(10)
		await finish_talk()
		await wait(80)
		await jump(cellar.global_position + Vector2(40, 82))
	ok(false, "kommt nicht an den Wachen vorbei")


# --- Schatzkammer -------------------------------------------------------------------------------------------
func _vault() -> void:
	var vault := level.get_node("Vault") as Node2D
	var rescue := vault.get_node("Rescue") as DragonRescue
	var coins := count("coin")
	for chest: String in ["ChestSword", "ChestCoins"]:
		# Unten herum, nicht an der Mutter vorbei.
		await walk(vault.global_position + Vector2(192, 220), "in die Mitte", 8.0)
		await walk((vault.get_node(chest) as Node2D).global_position + Vector2(0, 14), "zu %s" % chest, 5.0)
		await face(Vector2.UP)
		await tap("interact")
		await wait(50)
	ok(count("broadsword") == 1 and count("coin") == coins + 10, "Truhen: Breitschwert und %d Münzen" % (count("coin") - coins))
	ok(rescue.step == DragonRescue.Step.WAITING, "die Drachenmutter wartet")
	var post := vault.get_node("PostLeft") as Destructible
	await walk(vault.global_position + Vector2(192, 220), "in die Mitte", 8.0)
	await walk(post.global_position + Vector2(0, 12), "zum linken Pfeiler", 5.0)
	for i in 3:
		await strike(post.global_position + Vector2(0, -8))
	ok(float(post.get_node("Health").get("current")) >= 119.0, "vor dem Kampf hält er alles aus")
	await walk(rescue.global_position + Vector2(-6, 78), "zu ihr", 5.0)
	for i in 60:
		if rescue.step != DragonRescue.Step.WAITING:
			break
		steer(Vector2.UP)
		await wait(1)
	steer(Vector2.ZERO)
	ok(rescue.step == DragonRescue.Step.PLEADING, "sie spricht einen an")
	var window := find("DialogWindow")
	var said: Array[StringName] = []
	var frames := 0
	while rescue.step != DragonRescue.Step.FIGHT and frames < 3600:
		if bool(window.call("is_open")):
			said.append_array(await finish_talk())
		await wait(1)
		frames += 1
	ok(rescue.step == DragonRescue.Step.FIGHT, "Kampf nach %.1f s: %s" % [frames / 60.0, str(said)])
	if OS.get_cmdline_user_args().has("sterben"):
		rescue = await _die_and_return(rescue)
		vault = level.get_node("Vault") as Node2D
		window = find("DialogWindow")
	await _fight(vault, rescue)
	if not is_instance_valid(player) or player.get("is_dead") == true:
		return
	said.clear()
	frames = 0
	while rescue.step != DragonRescue.Step.DONE and frames < 1800:
		if bool(window.call("is_open")):
			said.append_array(await finish_talk())
		await wait(1)
		frames += 1
	ok(rescue.is_done and rescue.dragon.is_free, "sie ist frei und dankt: %s" % str(said))
	await wait(20)
	ok(_state("free_dragon") == "done" and count("dragon_scale") == 1, "Mission erfüllt, Drachenschuppe bekommen")
	ok(bool(find("MissionTracker").call("are_required_done")), "alle Pflichtmissionen des Mittelalters erfüllt")
	await wait(120)
	ok(level.find_children("*", "Captain", true, false).is_empty(), "der Hauptmann ist fort")


# Ein Pfeiler ist zerbrochen, dann stirbt die Figur: Am Zeitanker vor der Schatzkammer geht es weiter.
func _die_and_return(rescue: DragonRescue) -> DragonRescue:
	(rescue.posts[0].get_node("Hurtbox") as Hurtbox).receive_hit(500.0)
	await wait(30)
	(player.get_node("Hurtbox") as Hurtbox).receive_hit(9999.0)
	var before := level
	for i in 1800:
		await wait(1)
		if not is_instance_valid(before) or get_tree().current_scene != before:
			break
	await wait(200)
	refresh()
	ok(_room() == "cellar" and player.global_position.distance_to(_place("TimeAnchor", "Cellar")) < 40.0, "nach dem Tod vor der Schatzkammer: %s in %s" % [str(player.global_position.round()), _room()])
	ok(bool(find("VaultDoor").get("is_on")), "die Tür ist noch offen")
	var again := level.get_node("Vault/Rescue") as DragonRescue
	ok(again.get_posts_left() == 2 and again.has_met, "ein Pfeiler bleibt zerbrochen, die Mutter kennt einen")
	await walk(_place("VaultDoor") + Vector2(0, 14), "vor die Schatzkammer", 5.0)
	await _through(_place_in("Cellar/VaultDoorway"), Vector2.UP)
	await walk(again.global_position + Vector2(-6, 78), "zu ihr", 5.0)
	var window := find("DialogWindow")
	var said: Array[StringName] = []
	for i in 1200:
		if again.step == DragonRescue.Step.FIGHT:
			break
		steer(Vector2.UP if again.step == DragonRescue.Step.WAITING else Vector2.ZERO)
		if bool(window.call("is_open")):
			steer(Vector2.ZERO)
			said.append_array(await finish_talk())
		await wait(1)
	ok(again.step == DragonRescue.Step.FIGHT and said == [&"again"], "beim zweiten Mal gleich zur Sache: %s" % str(said))
	return again


func _fight(vault: Node2D, rescue: DragonRescue) -> void:
	var by_sword := OS.get_cmdline_user_args().has("schwert")
	var start := seconds()
	var health := player.get_node("Health")
	var lowest := float(health.get("current"))
	var frames := 0
	var rams: Array[String] = []
	var known := {}
	(health as Health).damaged.connect(func(amount: float) -> void: print("%5.1f s  Treffer: %.0f" % [seconds(), amount]))
	while is_instance_valid(rescue) and rescue.step == DragonRescue.Step.FIGHT and frames < 14400:
		if not is_instance_valid(player) or player.get("is_dead") == true:
			ok(false, "im Kampf gestorben nach %.1f s, Pfeiler übrig %d" % [seconds() - start, rescue.get_posts_left()])
			return
		lowest = minf(lowest, float(health.get("current")))
		var captain: Captain = null
		for node in level.find_children("*", "Captain", true, false):
			if not (node as Captain).is_dead and not (node as Captain).is_fleeing:
				captain = node as Captain
		if captain != null and not known.has(captain):
			known[captain] = true
			(captain.get_node("Rammer") as Rammer).rammed.connect(func(thing: Node2D) -> void:
				rams.append(String(thing.name))
				print("%5.1f s  gerammt: %s" % [seconds(), thing.name]))
		var post := _next_post(rescue)
		if post == null:
			break
		if captain == null:
			await _cut(post)
			frames += 30
		elif by_sword:
			await _duel(captain)
			frames += 1
		else:
			await _lure(captain, post, vault)
			frames += 1
	steer(Vector2.ZERO)
	ok(rescue.get_posts_left() == 0, "alle Pfeiler zerbrochen nach %.1f s, %d davon gerammt, Leben mindestens %.0f" % [seconds() - start, rams.size(), lowest])
	if not by_sword:
		ok(not rams.is_empty(), "der Hauptmann rammt die Pfeiler")


func _next_post(rescue: DragonRescue) -> Destructible:
	var best: Destructible = null
	for node in rescue.posts:
		var post := node as Destructible
		if post != null and not post.is_on and (best == null or post.global_position.distance_to(player.global_position) < best.global_position.distance_to(player.global_position)):
			best = post
	return best


func _cut(post: Destructible) -> void:
	var spot := post.global_position + Vector2(0, 13)
	if player.global_position.distance_to(spot) > 6.0:
		await walk(spot, "zu %s" % post.name, 5.0)
	await strike(post.global_position + Vector2(0, -8))


# Vor dem Pfeiler warten, bis er losrennt, dann zur Seite.
func _lure(captain: Captain, post: Destructible, vault: Node2D) -> void:
	var charge := captain.get_node("Attacks/Charge") as EnemyChargeAttack
	var here := player.global_position
	var foe := captain.global_position
	var foot := post.global_position + Vector2(0, -6)
	if charge.is_charging():
		# Quer zu seiner Richtung weg, dorthin, wo Platz ist.
		var line := (here - foe).normalized()
		if foe.distance_to(here) < 74.0:
			var side := line.orthogonal()
			var middle := vault.global_position + Vector2(192, 180)
			if side.dot(middle - here) < 0.0:
				side = -side
			steer(side)
			Input.action_press("sprint")
			await wait(1)
			return
		steer(Vector2.ZERO)
		await wait(1)
		return
	Input.action_release("sprint")
	if captain.is_stunned():
		var way := foe - here
		if way.length() > 18.0:
			steer(way.normalized())
			await wait(1)
		else:
			steer(Vector2.ZERO)
			await strike(foe)
		return
	# Zwischen ihn und den Pfeiler stellen.
	var spot := foot + (foe - foot).normalized() * 24.0
	if here.distance_to(spot) > 3.0:
		steer((spot - here).normalized())
	else:
		steer(Vector2.ZERO)
	if foe.distance_to(here) < 26.0 and not charge.is_busy():
		# Kommt er mit dem Schwert, erst Abstand gewinnen.
		var away := (here - foe).normalized()
		steer((away + away.orthogonal() * 0.7).normalized())
		Input.action_press("sprint")
	await wait(1)


func _duel(captain: Captain) -> void:
	var charge := captain.get_node("Attacks/Charge") as EnemyChargeAttack
	var here := player.global_position
	var way := captain.global_position - here
	if charge.is_busy() and not captain.is_stunned():
		steer(way.normalized().orthogonal())
		Input.action_press("sprint")
		await wait(1)
		Input.action_release("sprint")
	elif way.length() > 19.0:
		steer(way.normalized())
		await wait(1)
	else:
		steer(Vector2.ZERO)
		await strike(captain.global_position)


# --- Danach ----------------------------------------------------------------------------------------------------
# Neu geladen steht alles so da, wie es war.
func _look_after() -> void:
	EventBus.save_requested.emit("Prüfung")
	level.call("restart", "Prüfung")
	await wait(200)
	refresh()
	var rescue := level.get_node("Vault/Rescue") as DragonRescue
	var king := find("King") as King
	ok(_state("free_dragon") == "done" and rescue.is_done, "nach dem Laden: Mission erfüllt, Mutter gerettet")
	ok(not argument("ab").is_empty() or king.phase == King.Phase.DEEP and king.is_key_taken and not (king.get_node("Key") as Node2D).visible, "der König schläft tief, der Schlüssel ist weg")
	ok((not argument("ab").is_empty() or bool(find("PalaceGate").get("is_on"))) and bool(find("VaultDoor").get("is_on")), "beide Türen sind offen")
	ok(not (find("KitchenDragon") as Node2D).visible, "kein Drache mehr in der Küche")
	ok((level.get_node("Vault/PostLeft") as Destructible).is_on and not (level.get_node("Vault/ChainLeft") as Node2D).visible, "Pfeiler und Ketten sind zerbrochen")
	print("         wieder da bei %s in %s, die Mutter: %s" % [str(player.global_position.round()), _room(), DragonRescue.STEP_NAMES[rescue.step]])


func _fly_home() -> void:
	var rescue := level.get_node("Vault/Rescue") as DragonRescue
	if _room() != "vault":
		await jump(rescue.global_position + Vector2(0, 60))
	if rescue.step == DragonRescue.Step.DONE:
		await walk(rescue.global_position + Vector2(-6, 14), "zur Mutter", 6.0)
		await face(Vector2.UP)
		var lines := await chat([1])
		ok(lines == [&"ask", &"go"] and rescue.step == DragonRescue.Step.FLYING, "sie hebt ab: %s" % str(lines))
		await wait(200)
	else:
		print("         sie war schon vorausgeflogen")
		await jump(_place("DragonLanding"))
	ok(_room() == "village" and player.global_position.distance_to(_place("DragonLanding")) < 8.0, "im Dorf gelandet: %s" % str(player.global_position.round()))
	ok(rescue.step == DragonRescue.Step.GONE and not rescue.dragon.visible, "in der Schatzkammer ist niemand mehr")
	ok((find("DragonFamily") as Node2D).visible, "Mutter und Kind sitzen im Dorf")
	ok(not (level.get_node("Village/BabyDragon") as Node2D).visible, "niemand stiehlt mehr Münzen")
	await walk(level.get_node("Village/DragonFamily/Mother").get("global_position") + Vector2(-10, 12), "zur Drachenmutter", 6.0)
	await face(Vector2.UP)
	var talk := await chat()
	ok(talk == [&"home", &"trip"], "sie wünscht gute Reise: %s" % str(talk))
	ok(bool(find("TimeCapsule").call("is_ready_to_leave")) if find("TimeCapsule").has_method("is_ready_to_leave") else true, "die Zeitkapsel ist bereit")


# --- Hilfen ------------------------------------------------------------------------------------------------------
func _dress() -> void:
	for i in 4:
		if player.is_in_group(COSTUME):
			return
		await tap("disguise")
		await wait(40)
	ok(player.is_in_group(COSTUME), "als Diener verkleidet")


func _undress() -> void:
	for i in 4:
		if not Disguise.is_disguised(player):
			return
		await tap("disguise")
		await wait(40)


func _through(door: Vector2, direction: Vector2) -> void:
	var before := player.global_position
	for i in 150:
		steer((door - player.global_position).normalized() if absf(door.x - player.global_position.x) > 2.0 else direction)
		await wait(1)
		if player.global_position.distance_to(before) > 250.0:
			break
	steer(Vector2.ZERO)
	ok(player.global_position.distance_to(before) > 250.0, "durch die Tür bei %s" % str(door.round()))
	await wait(60)


func _room() -> String:
	for node in get_tree().get_nodes_in_group("rooms"):
		if (node as Room).contains(player.global_position):
			return (node as Room).room_id
	return ""


func _clothes() -> int:
	return int(player.get_node("Inventory").call("count", load("res://data/costumes/servant_clothes.tres")))


func _place(node_name: String, room := "") -> Vector2:
	if room.is_empty():
		return (find(node_name) as Node2D).global_position
	return (level.get_node(room).find_children(node_name, "", true, false)[0] as Node2D).global_position


func _place_in(path: String) -> Vector2:
	return (level.get_node(path) as Node2D).global_position


func _state(mission: String) -> String:
	return String(find("MissionTracker").call("get_state", StringName(mission)))
