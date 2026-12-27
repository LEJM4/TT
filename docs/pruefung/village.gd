extends "res://docs/pruefung/check_base.gd"
## Bausteine des Dorfs für sich (L3a): Passt jeder Text ins Fenster, kauft der Händler nur
## gegen Geld, der Schmied genau eine Schere (L2c), fängt man den Babydrachen, bringt er Beute ins Nest, schläft er nachts, bleibt
## eine versteckte Figur unbemerkt, übersteht das Nest das Neuladen, und sagt der Bär in
## jedem Stand das Richtige? Szene: levels/middle_ages/middle_ages.tscn

const MAX_LINES := 3
const COIN := "res://data/items/coin.tres"

var _guide: Node
var _dragon: Thief
var _nest: Hoard
var _bag: Inventory


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	_fetch()
	await _check_texts()
	await _check_hints()
	await _check_trader()
	await _check_smith()
	await _check_thief()
	await _check_hiding()
	await _check_night()
	await _check_reload()


func _fetch() -> void:
	_guide = find("HintGuide")
	_dragon = find("BabyDragon") as Thief
	_nest = find("Nest") as Hoard
	_bag = player.get_node("Inventory") as Inventory


# Jedes Gespräch und jeder Tipp des Mittelalters: höchstens drei Zeilen, nur bekannte Zeichen.
func _check_texts() -> void:
	var label := find("DialogWindow").get_node("Root/Box/Text") as Label
	var count_texts := 0
	for file in DirAccess.get_files_at("res://data/dialogs"):
		var dialog := load("res://data/dialogs".path_join(file)) as DialogData
		if dialog == null:
			continue
		ok(dialog.check().is_empty(), "%s %s" % [file, dialog.check()]) if not dialog.check().is_empty() else null
		for line in dialog.lines:
			label.text = line.text
			await get_tree().process_frame
			count_texts += 1
			if label.get_line_count() > MAX_LINES:
				ok(false, "%s, Zeile %s braucht %d Zeilen" % [file, line.id, label.get_line_count()])
			for character in HintData.UNKNOWN_CHARACTERS:
				if line.text.contains(character):
					ok(false, "%s, Zeile %s enthält %s" % [file, line.id, character])
	ok(true, "%d Gesprächszeilen gemessen" % count_texts)


# Der wichtigste Tipp in jedem Stand der Missionen.
func _check_hints() -> void:
	await _expect(&"maid", "am Anfang")
	EventBus.mission_event.emit(&"maid_found", 1)
	EventBus.mission_start_requested.emit(1, &"errand")
	await _expect(&"smith", "Auftrag angenommen")
	EventBus.unlock_requested.emit(1, &"melee")
	await _expect(&"wheat", "mit Schwert")
	_bag.add(load("res://data/items/wheat.tres"), 8)
	await _expect(&"coins", "genug Getreide")
	_bag.add(load(COIN), 5)
	await _expect(&"fish", "fünf Münzen")
	_bag.remove(load(COIN), 5)
	_bag.add(load("res://data/items/fish.tres"), 1)
	await _expect(&"hand_in", "Fisch und Getreide")
	EventBus.mission_hand_in_requested.emit(1, &"errand")
	await wait(5)
	EventBus.mission_start_requested.emit(1, &"castle")
	await _expect(&"ride", "in die Burg")
	# Was in der Burg folgt, prüft castle.gd (L3b).
	EventBus.mission_event.emit(&"castle_arrived", 1)
	EventBus.mission_event.emit(&"jester_found", 1)
	EventBus.mission_start_requested.emit(1, &"jester_hat")
	_bag.add(load("res://data/items/jester_hat.tres"), 1)
	await wait(5)
	EventBus.mission_hand_in_requested.emit(1, &"jester_hat")
	EventBus.mission_start_requested.emit(1, &"castle_plan")
	EventBus.mission_event.emit(&"castle_plan_taken", 1)
	EventBus.mission_start_requested.emit(1, &"scythe")
	# Seit L3c geht es nach dem Burgplan gleich weiter: Der Koch steht in der Liste davor.
	await _expect(&"spice_back", "Gewürz dabei")
	await _expect(&"scythe", "Sense suchen", 1)
	_bag.add(load("res://data/items/scythe.tres"), 1)
	await _expect(&"scythe_back", "Sense dabei", 1)
	EventBus.mission_hand_in_requested.emit(1, &"scythe")


# place: an welcher Stelle der Liste er stehen soll, 0 ist der wichtigste.
func _expect(id: StringName, text: String, place := 0) -> void:
	await wait(20)
	var hints: Array = _guide.call("valid_hints", player)
	var found: StringName = (hints[place] as HintData).id if hints.size() > place else &""
	ok(found == id, "Tipp %s: %s" % [text, found])


func _check_trader() -> void:
	var trader := find("Fishmonger") as Trader
	_bag.remove(load(COIN), count("coin"))
	ok(not trader.sell_to(player), "ohne Münzen kein Fisch")
	_bag.add(load(COIN), 7)
	ok(trader.sell_to(player) and count("coin") == 2, "ein Fisch für fünf Münzen")
	_bag.remove(load(COIN), count("coin"))


# Erst schenkt er das Schwert, danach verkauft er einmal die Schere für das goldene Schaf (L2c).
func _check_smith() -> void:
	var smith := find("Smith") as GiftTrader
	await jump(smith.global_position + Vector2(0, 17))
	await face(Vector2.UP)
	var lines := await chat()
	ok(lines[0] == &"greet" and lines.has(&"sword"), "der Schmied schenkt das Schwert: %s" % str(lines))
	lines = await chat()
	ok(lines == [&"barrels", &"shears"] and count("shears") == 0, "ohne Münzen keine Schere: %s" % str(lines))
	_bag.add(load(COIN), 9)
	lines = await chat([2])
	ok(lines[-1] == &"no" and count("coin") == 9 and count("shears") == 0, "nein, danke: %s" % str(lines))
	lines = await chat([1])
	ok(count("shears") == 1 and count("coin") == 1, "eine Schere für acht Münzen: %s" % str(lines))
	lines = await chat()
	ok(lines == [&"again"], "mehr hat er nicht: %s" % str(lines))
	_bag.remove(load(COIN), count("coin"))


# Er kommt, greift zu, und mit einem Hieb hat man alles wieder; ohne Hieb liegt es im Nest.
func _check_thief() -> void:
	await jump(Vector2(700, 440))
	_bag.add(load(COIN), 10)
	var frames := await _until(Thief.Mode.CARRY, 60.0)
	ok(_dragon.mode == Thief.Mode.CARRY and count("coin") == 8, "gestohlen nach %.1f s, Münzen %d" % [frames / 60.0, count("coin")])
	frames = 0
	Input.action_press("sprint")
	while _dragon.mode == Thief.Mode.CARRY and frames < 900:
		var to := _dragon.global_position - player.global_position
		steer(to.normalized() if to.length() > 14.0 else Vector2.ZERO)
		if to.length() <= 22.0:
			await strike(_dragon.global_position + Vector2(0, -5))
			frames += 30
		await wait(1)
		frames += 1
	Input.action_release("sprint")
	steer(Vector2.ZERO)
	await wait(60)
	# Was er fallen lässt, liegt vor der Figur.
	for node in find("LootSpawner").get_children():
		var pickup := node as Pickup
		if pickup != null and pickup.global_position.distance_to(player.global_position) < 40.0:
			await walk(pickup.global_position, "Münzen aufheben", 4.0)
			await wait(10)
	ok(count("coin") == 10, "eingeholt nach %.1f s, Münzen %d, Drache %s" % [frames / 60.0, count("coin"), Thief.MODE_NAMES[_dragon.mode]])
	await _until(Thief.Mode.REST, 20.0)
	ok(_dragon.mode == Thief.Mode.REST and _dragon.global_position.distance_to(_nest.global_position) < 4.0, "er schmollt im Nest")
	# Noch einmal, diesmal lassen wir ihn.
	_dragon.set("_timer", 0.1)
	await jump(Vector2(700, 440))
	await _until(Thief.Mode.CARRY, 90.0)
	var before := _nest.count(load(COIN))
	await _until(Thief.Mode.REST, 30.0)
	ok(_nest.count(load(COIN)) == before + 2, "ohne Hieb liegen im Nest %d Münzen" % _nest.count(load(COIN)))


func _until(mode: int, limit: float) -> int:
	var frames := 0
	while int(_dragon.mode) != mode and frames < limit * 60.0:
		await wait(1)
		frames += 1
	return frames


# Versteckt: nicht zu sehen, nicht zu treffen, nicht zu bestehlen.
func _check_hiding() -> void:
	await jump(find("HidingBarrels").get_child(0).get("global_position") + Vector2(0, 9))
	await tap("interact")
	await wait(30)
	ok(not player.visible and Perception.is_out_of_sight(player), "im Fass")
	ok(not bool(_dragon.call("_is_prey", player)), "der Drache lässt sie in Ruhe")
	var hurtbox := player.get_node("Hurtbox") as Area2D
	ok(not hurtbox.monitorable, "nicht zu treffen")
	await tap("interact")
	await wait(10)
	ok(player.visible and hurtbox.monitorable and player.is_physics_processing() and player.collision_layer == 2, "wieder draußen, alles wie vorher")


func _check_night() -> void:
	for i in 2:
		find("DayNightClock").call("skip_to_next_phase")
		await wait(10)
	_dragon.set("_timer", 0.0)
	await wait(1500)
	ok(_dragon.mode == Thief.Mode.REST, "nachts schläft der Drache im Nest")


# Neu geladen: Münzen im Nest, Fässer, Missionen und der Platz der Magd bleiben.
func _check_reload() -> void:
	var inside := _nest.count(load(COIN))
	(find("Barrel1").get_node("Health") as Health).apply_damage(100.0)
	await wait(20)
	level.call("restart", "Prüfung")
	await wait(240)
	refresh()
	_fetch()
	ok(_nest.count(load(COIN)) == inside and _nest.count(load("res://data/items/scythe.tres")) == 1, "im Nest liegen weiter %d Münzen und die Sense" % inside)
	ok(bool(find("Barrel1").call("is_destroyed")), "das Fass bleibt zerschlagen")
	ok((find("Maid") as Node2D).global_position.distance_to((find("MaidSpot") as Node2D).global_position) < 1.0, "die Magd steht gleich an ihrem Wagen")
	ok(bool(find("MaidWagon").get_node("HideSpot").get("open")), "der Wagen ist beladen")
	ok((find("Smith") as GiftTrader).is_sold_out and count("shears") == 1, "die Schere bleibt verkauft")
