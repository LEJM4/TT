extends "res://docs/pruefung/check_base.gd"
## Bausteine von Küche, Thronsaal, Keller und Schatzkammer für sich (L3c): Missionen, die nach
## einer anderen beginnen (auch in einem alten Spielstand), Suchstellen, der Drache mit Appetit
## auf Gewürz, der König im Halbschlaf, die Torwache, die Tipps und die Pfeiler.
## Szene: levels/middle_ages/middle_ages.tscn

const LEVEL := "middle_ages"

var _bag: Inventory
var _king: King
var _napper: Napper
var _hall := Vector2.ZERO
var _spotted := 0


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	for unlock: StringName in [&"melee", &"dash", &"sneak"]:
		GameState.unlock(unlock)
	await _check_followers()
	_fetch()
	await _check_hints()
	await _check_search()
	await _check_dragon()
	await _check_gate()
	await _check_nap()
	await _check_rounds()
	await _check_posts()


func _fetch() -> void:
	refresh()
	_bag = player.get_node("Inventory") as Inventory
	_king = find("King") as King
	_napper = _king.get_node("Napper") as Napper
	_hall = (level.get_node("ThroneRoom") as Node2D).global_position


# --- Missionen --------------------------------------------------------------------------------------
# Ein Spielstand aus L3b: Alles bis zum Burgplan ist erfüllt, die neuen Missionen kennt er nicht.
func _check_followers() -> void:
	var list := load("res://data/missions/middle_ages.tres") as MissionList
	ok(list.check().is_empty(), "Missionen-Datei ohne Fehler: %s" % str(list.check()))
	var broken := MissionList.new()
	var lost := MissionData.new()
	lost.id = &"lost"
	lost.starts_after = &"nowhere"
	broken.missions = [lost] as Array[MissionData]
	ok(str(broken.check()).contains("nowhere"), "eine Mission nach einer, die es nicht gibt, wird gemeldet")
	for id: String in ["find_maid", "errand", "castle", "jester_hat", "castle_plan"]:
		GameState.set_mission_state(LEVEL, id, {"state": "done", "progress": []})
	EventBus.save_requested.emit("Prüfung")
	level.call("restart", "Prüfung")
	await wait(200)
	refresh()
	ok(_state("royal_dish") == "active" and _state("royal_key") == "", "alter Spielstand: Ein Gericht für den König beginnt beim Laden (%s)" % _state("royal_dish"))
	ok(not bool(find("MissionTracker").call("are_required_done")), "das Level ist damit nicht mehr zu Ende")


func _check_hints() -> void:
	await jump(Vector2(2176, 600))
	await _expect(&"kitchen", "ohne Gewürz")
	_bag.add(load("res://data/items/spice.tres"), 1)
	await _expect(&"spice_back", "mit Gewürz")
	EventBus.mission_hand_in_requested.emit(1, &"royal_dish")
	await _expect(&"throne", "mit der Suppe")
	EventBus.mission_event.emit(&"king_served", 1)
	await _expect(&"sleeping_king", "er schläft")
	EventBus.mission_event.emit(&"king_key_taken", 1)
	await _expect(&"cellar", "Schlüssel dabei")
	EventBus.mission_event.emit(&"vault_opened", 1)
	EventBus.mission_event.emit(&"chain_broken", 3)
	await _expect(&"cellar", "drei Ketten zerbrochen")
	EventBus.mission_event.emit(&"dragon_freed", 1)
	await wait(40)
	ok(_state("free_dragon") == "done" and count("dragon_scale") == 1, "Drachenschuppe als Belohnung")
	var hints: Array = find("HintGuide").call("valid_hints", player)
	ok(hints.any(func(hint: HintData) -> bool: return hint.id == &"board"), "danach zeigt der Bär zur Zeitkapsel")


# --- Suchen --------------------------------------------------------------------------------------------
func _check_search() -> void:
	var spot := level.get_node("Kitchen/SearchSpots/Shelf") as SearchSpot
	spot.item = load("res://data/items/honey.tres")
	spot.only_without = false
	spot.found_dialog = load("res://data/dialogs/search_flour.tres")
	await jump(spot.global_position + Vector2(0, 16))
	await face(Vector2.UP)
	await chat()
	await wait(10)
	ok(count("honey") == 1 and spot.is_empty, "eine Stelle ohne only_without gibt genau einmal etwas")
	await chat()
	await wait(10)
	ok(count("honey") == 1 and spot.get_saved_state() == {"empty": true}, "und merkt sich das")
	ok(not (level.get_node("Kitchen/SearchSpots/Flour") as SearchSpot).has_something_for(player), "das Mehl ist nach der Mission leer")


# --- Drache in der Küche ----------------------------------------------------------------------------------
func _check_dragon() -> void:
	var dragon := level.get_node("Kitchen/KitchenDragon") as Thief
	ok(not dragon.visible and dragon.process_mode == Node.PROCESS_MODE_DISABLED, "nach der Mission ist er weg")
	# Für die Prüfung noch einmal da.
	dragon.get_node("MissionGate").queue_free()
	await wait(2)
	dragon.visible = true
	dragon.process_mode = Node.PROCESS_MODE_INHERIT
	_bag.add(load("res://data/items/coin.tres"), 5)
	var coins := count("coin")
	await jump(level.get_node("Kitchen").get("global_position") + Vector2(160, 150))
	await wait(600)
	ok(count("coin") == coins and not dragon.is_carrying(), "Münzen lassen ihn in der Küche kalt")
	var lost: Array[int] = []
	dragon.escaped.connect(func(_item: ItemData, amount: int) -> void: lost.append(amount))
	_bag.add(load("res://data/items/spice.tres"), 2)
	var frames := 0
	while lost.is_empty() and frames < 2400:
		await wait(1)
		frames += 1
	ok(lost == [1] and count("spice") == 1, "von zwei Gewürzen nimmt er eins und verschwindet damit nach %.1f s" % (frames / 60.0))
	ok(level.find_children("*", "Pickup", true, false).filter(func(node: Node) -> bool: return node.get("item") == load("res://data/items/spice.tres")).is_empty(), "auf dem Boden liegt keins")
	_bag.remove(load("res://data/items/spice.tres"), count("spice"))
	dragon.process_mode = Node.PROCESS_MODE_DISABLED


# --- Tor -------------------------------------------------------------------------------------------------------
func _check_gate() -> void:
	var guard := find("PalaceGuardLeft") as Gatekeeper
	ok(not guard.is_open and guard.get_saved_state().is_empty(), "das Tor ist zu")
	ok(not guard.may_pass(player), "so darf sie nicht hinein")
	(player.get_node("Disguise") as Disguise).put_on(load("res://data/costumes/servant_clothes.tres"))
	ok(guard.may_pass(player), "im Frack mit Suppe schon")
	guard.open(player)
	await wait(10)
	ok(bool(find("PalaceGate").get("is_on")) and guard.get_saved_state().get("open") == true, "offen, und er merkt es sich")


# --- König im Halbschlaf -----------------------------------------------------------------------------------------
func _check_nap() -> void:
	(_king.get_node("Catcher") as Catcher).caught.connect(func(_victim: Node2D) -> void: _spotted += 1)
	_king.apply_saved_state({"served": true, "key": false})
	ok(_king.phase == King.Phase.NAPPING, "geladen: Er schläft, der Schlüssel liegt da")
	var disguise := player.get_node("Disguise") as Disguise
	var spot := _hall + Vector2(256, 98)
	await jump(spot)
	if disguise.costume == null:
		disguise.put_on(load("res://data/costumes/servant_clothes.tres"))
	await _awake()
	await wait(100)
	ok(_spotted == 0, "im Frack und still: Er sieht nichts")
	await _moved(false)
	ok(_spotted == 1, "im Frack und in Bewegung: ertappt")
	await _back_to(spot)
	await _moved(true)
	ok(_spotted == 2, "auch geduckt darf man sich nicht rühren, solange er schaut")
	await _back_to(spot)
	await wait(40)
	disguise.take_off()
	for i in 900:
		if _spotted == 3:
			break
		await wait(1)
	ok(_spotted == 3, "ohne Frack: ertappt, auch wenn sie stillsteht")
	await _back_to(spot)
	player.add_to_group("invisible")
	await _awake()
	await wait(60)
	ok(_spotted == 3, "unsichtbar sieht er sie nicht")
	player.remove_from_group("invisible")
	await jump(_hall + Vector2(192, 132))
	disguise.take_off()
	await _moved(false)
	ok(_spotted == 3, "vor dem Podest darf man herumlaufen, wie man will, auch ohne Frack")
	# Wie lange schläft er, wenn jemand schleicht, und wie lange, wenn jemand läuft?
	disguise.put_on(load("res://data/costumes/servant_clothes.tres"))
	_king.get_node("Catcher").process_mode = Node.PROCESS_MODE_DISABLED
	var quiet := await _sleep_time(true, spot)
	var loud := await _sleep_time(false, spot)
	ok(loud < quiet * 0.75, "Lärm verkürzt den Schlaf: geschlichen %.1f s, gelaufen %.1f s" % [quiet, loud])
	_king.apply_saved_state({"served": true, "key": true})
	await wait(600)
	ok(_napper.mode == Napper.Mode.DEEP, "ohne Schlüssel schläft er tief")


# Wartet, bis er gerade die Augen aufmacht.
func _awake() -> void:
	while _napper.mode == Napper.Mode.AWAKE:
		await wait(1)
	for i in 900:
		if _napper.mode == Napper.Mode.AWAKE:
			return
		await wait(1)
	ok(false, "er wacht nicht auf")


func _moved(sneaking: bool) -> void:
	await _awake()
	if sneaking:
		Input.action_press("sneak")
	for i in 60:
		steer(Vector2.RIGHT if i % 20 < 10 else Vector2.LEFT)
		await wait(1)
	steer(Vector2.ZERO)
	Input.action_release("sneak")


func _back_to(spot: Vector2) -> void:
	await finish_talk()
	await wait(80)
	await jump(spot)


# Mittlere Schlafdauer aus acht Schläfchen.
func _sleep_time(sneaking: bool, spot: Vector2) -> float:
	var total := 0
	if sneaking:
		Input.action_press("sneak")
	for i in 8:
		player.global_position = spot
		_napper.start()
		while _napper.mode == Napper.Mode.SLEEPING:
			steer(Vector2.RIGHT if total / 15 % 2 == 0 else Vector2.LEFT)
			await wait(1)
			total += 1
		steer(Vector2.ZERO)
	Input.action_release("sneak")
	return total / 8.0 / 60.0


# --- Kellerwachen ------------------------------------------------------------------------------------------------
# Fünf Minuten auf Streife: Keine bleibt irgendwo hängen, auch wenn sich ihre Wege kreuzen.
func _check_rounds() -> void:
	var guards: Array[WatchGuard] = [level.get_node("Cellar/Watch/GuardWest") as WatchGuard, level.get_node("Cellar/Watch/GuardEast") as WatchGuard]
	# Beide zugleich in den Durchgang zwischen den Fässern.
	for guard in guards:
		guard.global_position = (level.get_node("Cellar") as Node2D).global_position + (Vector2(238, 60) if guard == guards[0] else Vector2(268, 180))
	var last := [guards[0].global_position, guards[1].global_position]
	var still := [0, 0]
	var longest := 0
	for second in 300:
		await wait(60)
		for index in 2:
			still[index] = still[index] + 1 if guards[index].global_position.distance_to(last[index]) < 2.0 else 0
			last[index] = guards[index].global_position
			if still[index] == 6:
				var place := (guards[index].global_position - (level.get_node("Cellar") as Node2D).global_position).round()
				print("%5.1f s  %s steht fest bei %s: %s, blickt %s, Tempo %s, Ziel %s" % [seconds(), guards[index].name, str(place), guards[index].brain.call("get_display_name"), str(guards[index].facing.round()), str(guards[index].velocity.round()), str(guards[index].target)])
			longest = maxi(longest, still[index])
	ok(longest <= 3, "beide Wachen fünf Minuten auf ihrer Runde, höchstens %d s am Fleck" % longest)


# --- Pfeiler ------------------------------------------------------------------------------------------------------
func _check_posts() -> void:
	var vault := level.get_node("Vault") as Node2D
	(vault.get_node("Rescue") as DragonRescue).process_mode = Node.PROCESS_MODE_DISABLED
	var post := vault.get_node("PostRight") as Destructible
	var health := post.get_node("Health") as Health
	health.damage_factor = 1.0
	var bag_sword := load("res://data/items/iron_sword.tres") as ItemData
	_bag.add(bag_sword, 1)
	(player.get_node("Equipment") as Equipment).equip(bag_sword)
	await jump(post.global_position + Vector2(0, 13))
	var hits := 0
	while not post.is_on and hits < 40:
		await strike(post.global_position + Vector2(0, -8))
		hits += 1
	ok(post.is_on and hits <= 12, "ein Pfeiler hält %d Hiebe aus" % hits)
	await wait(60)
	ok(not (vault.get_node("ChainRight") as Node2D).visible and (vault.get_node("ChainLeft") as Node2D).visible, "seine Kette ist gerissen, die andere nicht")
	ok(post.collision_layer == 4, "der Stumpf steht weiter im Weg")


# --- Hilfen ----------------------------------------------------------------------------------------------------------
func _expect(id: StringName, text: String) -> void:
	await wait(20)
	var hints: Array = find("HintGuide").call("valid_hints", player)
	var first: StringName = (hints[0] as HintData).id if hints.size() > 0 else &""
	ok(first == id, "Tipp %s: %s" % [text, first])


func _state(mission: String) -> String:
	return String(find("MissionTracker").call("get_state", StringName(mission)))
