extends "res://docs/pruefung/check_base.gd"
## Spielt das Dorf im Mittelalter einmal mit echten Tasten durch (L3a): Dorfmagd, Schmied,
## Fässer, Fisch, Getreide, Sense, Wagen, Burghof und zurück ins Dorf. Der Babydrache
## stiehlt dabei, wann er will; seinen Diebstahl prüft village.gd genau. In der Burg geht es
## mit play_castle.gd weiter (L3b).
## Szene: levels/middle_ages/middle_ages.tscn

var _dragon: Node2D
var _stolen := 0


func run() -> void:
	find("DayNightClock").call("skip_to_next_phase")
	_dragon = find("BabyDragon")
	_dragon.connect("stole", func(_item: ItemData, amount: int, _victim: Node2D) -> void: _stolen += amount)
	ok(not GameState.is_unlocked(&"melee"), "am Anfang kein Nahkampf")
	ok(_state("find_maid") == "active" and _state("errand").is_empty(), "am Anfang: Finde die Dorfmagd")
	await _maid_offer()
	await _smith()
	await _barrels()
	await _fish()
	await _wheat()
	await _scythe()
	await _hand_in()
	await _ride()
	await _back()


func _maid_offer() -> void:
	await walk(_place("Maid") + Vector2(0, 17), "zur Dorfmagd")
	await face(Vector2.UP)
	var lines := await chat([1])
	ok(_state("find_maid") == "done", "Dorfmagd gefunden")
	ok(lines.has(&"accept") and _state("errand") == "active", "Auftrag angenommen: %s" % str(lines))
	await walk(_place("Fishmonger") + Vector2(0, 17), "zum Fischhändler ohne Münzen")
	lines = await chat()
	ok(lines[0] == &"price", "er nennt den Preis: %s" % str(lines))
	await walk(_place("GuardLeft") + Vector2(0, 17), "zur Wache")
	lines = await chat()
	ok(lines[0] == &"stop", "die Wache schickt sie weg")
	ok(not bool(find("Gate").get("is_on")), "das Tor ist zu")
	await tap("interact")
	await close_talk()
	await walk(_place("MaidWagon") + Vector2(0, 14), "zum Wagen, noch leer", 5.0)
	await tap("interact")
	await wait(10)
	ok(player.visible, "in den leeren Wagen kommt sie nicht")


func _smith() -> void:
	await walk(_place("Smith") + Vector2(0, 17), "zum Schmied")
	var lines := await chat()
	ok(GameState.is_unlocked(&"melee") and count("iron_sword") == 1, "Schwert und Nahkampf: %s" % str(lines))


func _barrels() -> void:
	for index in range(1, 6):
		var barrel := find("Barrel%d" % index) as Node2D
		await walk(barrel.global_position + Vector2(0, 9), "zum Fass %d" % index, 4.0, true)
		for hit in 3:
			if not bool(barrel.call("is_destroyed")):
				await strike(barrel.global_position + Vector2(0, -4))
		ok(bool(barrel.call("is_destroyed")), "Fass %d zerschlagen" % index)
		await wait(30)
		# Geradewegs hin: Die Karte der Wege kennt die Lücke erst einen Augenblick später.
		await gather(barrel.global_position)
		await wait(20)
		print("         Münzen %d, gestohlen %d, Drache %s" % [count("coin"), _stolen, Thief.MODE_NAMES[_dragon.get("mode")]])


func _fish() -> void:
	await walk(_place("Fishmonger") + Vector2(0, 17), "zum Fischhändler", 4.0, true)
	var before := count("coin")
	var lines := await chat([1])
	ok(count("fish") == 1 and count("coin") == before - 5, "Fisch gekauft: %s, Münzen %d -> %d" % [str(lines), before, count("coin")])


func _wheat() -> void:
	await walk(Vector2(620, 690), "zum Acker", 5.0, true)
	for index in 14:
		if count("wheat") >= 8:
			break
		var best: Node2D = null
		for node in find("WheatField").get_children():
			var tuft := node as Node2D
			if bool(tuft.call("is_destroyed")):
				continue
			if best == null or tuft.global_position.distance_to(player.global_position) < best.global_position.distance_to(player.global_position):
				best = tuft
		await walk(best.global_position + Vector2(14, 0), "zum Getreide", 5.0)
		await strike(best.global_position)
		await wait(20)
		await walk(best.global_position, "Bündel aufheben", 4.0)
		await wait(10)
	ok(count("wheat") >= 8, "Getreide: %d" % count("wheat"))


func _scythe() -> void:
	await walk(_place("Farmer") + Vector2(0, 17), "zum Bauern", 4.0, true)
	var lines := await chat([1])
	ok(_state("scythe") == "active", "Sense suchen: %s" % str(lines))
	await walk(_place("Nest"), "über die Brücke ins Nest", 6.0, true, 60.0)
	await wait(20)
	ok(count("scythe") == 1 and _state("scythe") == "ready", "Sense gefunden, Münzen %d" % count("coin"))
	await walk(_place("Farmer") + Vector2(0, 17), "zurück zum Bauern", 4.0, true, 60.0)
	lines = await chat([1])
	ok(_state("scythe") == "done" and count("scythe") == 0, "Sense abgegeben: %s, Münzen %d" % [str(lines), count("coin")])


func _hand_in() -> void:
	await walk(_place("Maid") + Vector2(0, 17), "zur Dorfmagd", 4.0, true)
	ok(_state("errand") == "ready", "Fisch und Getreide beisammen")
	var lines := await chat([1, 1])
	ok(_state("errand") == "done" and count("spice") == 1 and count("fish") == 0, "abgegeben: %s" % str(lines))
	ok(_state("castle") == "active", "In die Burg beginnt")
	var start := _place("Maid")
	var frames := 0
	while _place("Maid").distance_to(_place("MaidSpot")) > 1.5 and frames < 1800:
		await wait(1)
		frames += 1
	ok(frames < 1800, "die Magd geht von %s zu ihrem Wagen: %.1f s" % [str(start.round()), frames / 60.0])


func _ride() -> void:
	await walk(_place("MaidWagon") + Vector2(-4, 14), "zum Wagen", 5.0, true)
	await tap("interact")
	await wait(10)
	ok(not player.visible and player.is_in_group("in_hiding"), "im Wagen versteckt")
	await wait(30)
	await tap("interact")
	await wait(10)
	ok(player.visible and player.global_position.distance_to(_place("MaidWagon")) < 34.0, "wieder heraus: %s" % str(player.global_position.round()))
	await walk(_place("MaidWagon") + Vector2(-4, 14), "noch einmal hinein", 5.0)
	await tap("interact")
	var window := find("DialogWindow")
	var frames := 0
	while not bool(window.call("is_open")) and frames < 900:
		await wait(1)
		frames += 1
	ok(bool(window.call("is_open")), "Kontrolle am Tor nach %.1f s" % (frames / 60.0))
	var lines := await finish_talk()
	ok(lines.size() == 5, "die Wache fragt: %s" % str(lines))
	await wait(20)
	ok(bool(find("Gate").get("is_on")), "das Tor geht auf")
	frames = 0
	while not player.visible and frames < 900:
		await wait(1)
		frames += 1
	await wait(60)
	ok(player.visible and player.global_position.x > 1700.0, "im Burghof: %s nach %.1f s" % [str(player.global_position.round()), frames / 60.0])
	ok(_state("castle") == "active", "in der Burg, jetzt fehlt noch der Narr")
	ok(not bool(find("Gate").get("is_on")), "das Tor ist wieder zu")


func _back() -> void:
	await walk(_place("MaidCastle") + Vector2(0, 17), "zur Magd in der Burg")
	var lines := await chat()
	ok(lines.size() == 3, "sie erzählt vom Narren: %s" % str(lines))
	await walk(_place("GateToVillage") + Vector2(0, -26), "zum Tor")
	steer(Vector2.DOWN)
	await wait(40)
	steer(Vector2.ZERO)
	await wait(60)
	ok(player.global_position.x < 1200.0, "wieder im Dorf: %s" % str(player.global_position.round()))
	await walk(_place("TimeCapsule") + Vector2(-20, 20), "zur Zeitkapsel", 5.0, true, 60.0)
	await wait(20)
	await tap("interact")
	await wait(30)
	ok(bool(find("DialogWindow").call("is_open")), "die Zeitkapsel antwortet")
	ok(not bool(find("MissionTracker").call("are_required_done")), "weiter geht es erst nach der Burg")


func _place(node_name: String) -> Vector2:
	return (find(node_name) as Node2D).global_position


func _state(mission: String) -> String:
	return String(find("MissionTracker").call("get_state", StringName(mission)))
