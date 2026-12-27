extends "res://docs/pruefung/play_return.gd"
## Das Geheimnis "Fünfhundert Jahre" durchspielen (L4c): Der Gärtner der Industriestadt erzählt von
## seinem Baum, unter der großen Eiche der Steinzeit liegt eine Eichel, der Bauer im Mittelalter
## steckt sie in die Erde - und fünfhundert Jahre später steht dort eine uralte Eiche.
## Szene: levels/time_capsule/time_capsule.tscn


func run() -> void:
	SaveManager.open_slot(1)
	GameState.new_game()
	for id: String in ["stone_age", "antiquity", "middle_ages", "industrial_age"]:
		GameState.begin_level(id)
		for mission in (load("res://data/missions/%s.tres" % id) as MissionList).missions:
			if mission.required:
				GameState.set_mission_state(id, String(mission.id), {"state": "done", "progress": []})
		GameState.complete_level()
	SceneManager.travel_to_capsule()
	await arrive()
	print("--- In die Steinzeit, ohne davon zu wissen")
	await travel(4)
	ok(GameState.current_level == "stone_age", "angekommen: %s" % GameState.current_level)
	ok(not _is_there("Acorn"), "unter der Eiche liegt noch nichts")
	await _home(Vector2(456, 498))
	print("--- In die Industriezeit")
	await travel(1)
	ok(GameState.current_level == "industrial_age", "angekommen: %s" % GameState.current_level)
	ok(_is_there("EmptyBed") and _is_there("Gardener") and not _is_there("AncientOak") and not _is_there("GardenerOak"), "das Beet ist leer")
	ok(_secret() == "active", "das Geheimnis wartet (%s), im Buch steht nichts davon" % _secret())
	await _talk_to("Gardener", [&"bed", &"seed"])
	ok(GameState.has_flag(&"gardener_wish"), "der Gärtner hat erzählt, was hier fehlt")
	await _home(_spot("TimeCapsule") + Vector2(-16, 14))
	print("--- Noch einmal in die Steinzeit")
	await travel(4)
	ok(_is_there("Acorn"), "jetzt liegt unter der grossen Eiche eine Eichel")
	await walk(_spot("Acorn") + Vector2(10, 6), "zur Eichel", 6.0, true, 60.0)
	await gather(_spot("Acorn"), 30.0)
	await wait(20)
	ok(count("acorn") == 1, "aufgehoben")
	await _home(Vector2(456, 498))
	print("--- Ins Mittelalter")
	await travel(2)
	ok(GameState.current_level == "middle_ages", "angekommen: %s" % GameState.current_level)
	ok(_is_there("SignOakBed") and not _is_there("SignOakPlanted"), "am Beet steht, was fehlt")
	var bed := find("OakBed") as Deposit
	await walk(bed.global_position + Vector2(0, 17), "zum Beet", 4.0, true, 60.0)
	await face(Vector2.UP)
	await tap("interact")
	await wait(40)
	var lines := await finish_talk()
	ok(lines == [&"acorn", &"plant"] and bed.is_on and count("acorn") == 0, "die Eichel ist in der Erde, der Bauer staunt: %s" % str(lines))
	ok(GameState.has_flag(&"acorn_planted"), "das ganze Spiel merkt es sich")
	await wait(10)
	ok(not _is_there("SignOakBed") and _is_there("SignOakPlanted"), "das Schild ist ein anderes")
	await _home(_spot("TimeCapsule") + Vector2(-16, 14))
	print("--- Fünfhundert Jahre später")
	await travel(1)
	ok(not _is_there("EmptyBed") and not _is_there("Gardener") and _is_there("AncientOak") and _is_there("GardenerOak"), "im Beet steht eine uralte Eiche")
	var arrows := count("arrow")
	await _talk_to("GardenerOak", [&"tree", &"odd", &"legend", &"bow"])
	await wait(30)
	ok(_secret() == "done", "Geheimnis gelüftet")
	ok(count("bow") == 1 and count("arrow") - arrows == 12, "der Lohn: ein Bogen und %d Pfeile" % (count("arrow") - arrows))
	await _talk_to("GardenerOak", [&"water"])
	SceneManager.reload_level("Prüfung")
	await arrive()
	ok(_is_there("AncientOak") and _secret() == "done", "nach dem Neuladen steht sie noch")


func _secret() -> String:
	return String(GameState.get_mission_state("industrial_age", "five_hundred_years").get("state", ""))


func _spot(node_name: String) -> Vector2:
	return (find(node_name) as Node2D).global_position


# Ist das Ding zu sehen und im Betrieb?
func _is_there(node_name: String) -> bool:
	var node := find(node_name) as Node2D
	return node != null and node.is_visible_in_tree() and node.can_process()


func _talk_to(node_name: String, expected: Array[StringName]) -> void:
	await walk(_spot(node_name) + Vector2(0, 17), "zu %s" % node_name, 4.0, true, 60.0)
	await face(Vector2.UP)
	var lines := await chat()
	ok(lines == expected, "%s: %s" % [node_name, str(lines)])


# Zur Zeitkapsel und heim.
func _home(capsule: Vector2) -> void:
	await walk(capsule, "zur Zeitkapsel", 6.0, true, 90.0)
	await wait(30)
	await chat([1])
	await arrive()
	ok(get_tree().current_scene.get("level_id") == "time_capsule", "heim in die Zeitkapsel")
