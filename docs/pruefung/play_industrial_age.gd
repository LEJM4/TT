extends "res://docs/pruefung/play_clock_tower.gd"
## Spielt Level 4 am Stück mit echten Tasten (L4c): Landung, Fritzi, Kupfer, der erste Blitz,
## Fabriktor, Packhalle, Kesselhaus, Presswerk, Büro, Uhrturm, Taktgeber, Umzug, Feierabend,
## zurück zur Zeitkapsel. Die Teile stehen in play_city.gd, play_factory.gd und
## play_clock_tower.gd. Dort beginnt jeder mit gemeldeten Missionen - hier geht einer wirklich aus
## dem anderen hervor, mit einem Inventar, einem Spielstand und einer Uhr.
## Angabe: ganz - mit den Umwegen und Nebenmissionen aller drei Teile.
## Szene: levels/industrial_age/industrial_age.tscn


## Der Teil in der Stadt. Er läuft nicht von selbst los, das Skript außen ruft ihn auf.
class City extends "res://docs/pruefung/play_city.gd":
	func _ready() -> void:
		process_mode = PROCESS_MODE_ALWAYS


func run() -> void:
	avoid_enemies = true
	# Das bringt man aus Antike und Mittelalter mit.
	for unlock: StringName in [&"ranged", &"dash", &"melee"]:
		EventBus.unlock_requested.emit(1, unlock)
	var sword := load("res://data/items/iron_sword.tres") as EquipmentData
	(player.get_node("Inventory") as Inventory).add(sword, 1)
	(player.get_node("Equipment") as Equipment).equip(sword)
	await wait(200)
	find("DayNightClock").call("skip_to_next_phase")
	await _through_the_city()
	if _room() != "factory_town" or _state("factory_gate") != "done":
		ok(false, "nicht im Fabrikhof - der Rest entfällt")
		return
	_watch_life()
	await _through_the_factory()
	if _state("clock_tower") != "active":
		ok(false, "kein Turmschlüssel - der Rest entfällt")
		return
	await _up_the_tower()


func _through_the_city() -> void:
	var city := City.new()
	add_child(city)
	city.set("_start", _start)
	city.avoid_enemies = true
	city.refresh()
	ok(city._state("find_fritzi") == "active", "am Anfang: Fünf vor sechs")
	await city._fritzi()
	if _has("ganz"):
		await city._people()
		await city._papers()
	await city._copper()
	await city._first_spark()
	await city._gate()
	if _has("ganz"):
		await city._chests()
	fails += city.fails
	city.queue_free()
	refresh()


func _through_the_factory() -> void:
	if _has("ganz"):
		await walk(Vector2(816, 394), "vor das Fabriktor", 8.0, true, 60.0)
	await walk(_place("PackingDoor") + Vector2(0, 14), "zur Packhalle", 3.0, true, 60.0)
	await _through(Vector2.UP, "packing_hall", _place("PackingDoor").x)
	await _wait_for_talk()
	await _belt_one()
	await _belt_two()
	await _belt_three()
	await _belt_four()
	if _room() != "boiler_house":
		ok(false, "nicht im Kesselhaus")
		return
	await _boiler_house()
	await _yard()
	await _press_hall()
	if _room() != "office":
		ok(false, "nicht im Büro")
		return
	await _office()
	await _way_out()


func _up_the_tower() -> void:
	await _tower_door()
	await _climb()
	if _room() != "master_clock":
		ok(false, "nicht bei der Mutteruhr")
		return
	await _top()
	if not (_hall("MasterClock/TimekeeperFight") as TimekeeperFight).is_done:
		return
	await _way_down()
	await _spark_yard()
	await _closing_time()
	await _afterwards()
