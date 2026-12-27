extends "res://docs/pruefung/check_base.gd"
## Die Rückkehr durchspielen (Z): mit dem Schwert aus dem Mittelalter zurück in die Steinzeit,
## den Fluch des Wolfs brechen, ihn einladen, heim in die Zeitkapsel, mit ihm ins Mittelalter.
## Szene: levels/time_capsule/time_capsule.tscn
## Angabe tag: Die Figur trifft den befreiten Wolf erst am nächsten Morgen.

var _hits := 0


func run() -> void:
	SaveManager.open_slot(1)
	GameState.new_game()
	for id: String in ["stone_age", "antiquity", "middle_ages"]:
		GameState.begin_level(id)
		for mission in (load("res://data/missions/%s.tres" % id) as MissionList).missions:
			if mission.required:
				GameState.set_mission_state(id, String(mission.id), {"state": "done", "progress": []})
		GameState.complete_level()
	GameState.join_companion(&"bear")
	SceneManager.travel_to_capsule()
	await arrive()
	(player.get_node("Inventory") as Inventory).add(load("res://data/items/iron_sword.tres"), 1)
	(player.get_node("Equipment") as Equipment).equip(load("res://data/items/iron_sword.tres"))
	print("--- In die Steinzeit")
	await travel(3)
	ok(GameState.current_level == "stone_age", "angekommen: %s" % GameState.current_level)
	ok(beast("bear") != null and beast("wolf") == null, "der Bär ist dabei")
	await hunter("vor dem Kampf", [1])
	ok(state("wolf_curse") == "active", "der Jäger gibt den geheimen Auftrag")
	ok(find("Wolf") is Wolf, "der Wolf streift durch sein Revier")
	var wolf := find("Wolf") as Wolf
	for i in 2:
		find("DayNightClock").call("skip_to_next_phase")
		await wait(20)
	await wait(120)
	ok(wolf.is_beast, "am Abend ist er der Werwolf")
	await fight(wolf)
	ok(GameState.has_flag(&"werewolf_curse_broken"), "der Fluch ist gebrochen, Bisse abbekommen: %d" % _hits)
	ok(state("wolf_curse") == "ready", "der Auftrag ist bereit zur Abgabe: %s" % state("wolf_curse"))
	await wait(150)
	ok(is_instance_valid(wolf) and wolf.is_tame() and not wolf.is_threat(), "er ist wieder der Wolf und zutraulich, mitten in der Nacht")
	if OS.get_cmdline_user_args().has("tag"):
		while String(find("HintGuide").get("_phase")) != "dawn":
			find("DayNightClock").call("skip_to_next_phase")
			await wait(20)
		SceneManager.reload_level("Prüfung")
		await arrive()
		wolf = find("Wolf") as Wolf
		ok(wolf != null and wolf.is_tame(), "am Morgen nach dem Laden wartet er noch in seinem Revier")
	await invite(wolf)
	ok(beast("wolf") != null and beast("bear") != null, "er kommt gleich mit, neben dem Bären")
	ok(GameState.has_companion(&"wolf"), "GameState kennt ihn als Begleiter")
	await wait(10)
	ok(find("Wolf") is Companion or find("Wolf") == null, "der wilde Wolf ist weg")
	SceneManager.reload_level("Prüfung")
	await arrive()
	ok(beast("wolf") != null and beast("bear") != null, "nach dem Neuladen sind beide noch da")
	await hunter("mit dem Wolf", [1])
	ok(state("wolf_curse") == "done" and count("wolf_tooth") == 1, "der Jäger gibt den Wolfszahn")
	print("--- Heim in die Zeitkapsel")
	await walk(Vector2(456, 498), "zur Zeitkapsel", 6.0, true, 60.0)
	await wait(30)
	await chat([1])
	await arrive()
	ok(get_tree().current_scene.get("level_id") == "time_capsule", "in der Zeitkapsel")
	ok(not beast("bear").is_resting() and beast("wolf").is_resting(), "der Bär ist bei der Figur, der Wolf liegt in seinem Korb")
	await walk(Vector2(160, 122), "zum Kristall")
	await tap("interact")
	await wait(10)
	for i in 3:
		await tap("ui_left")
	var note := String(find("TimeMapWindow").get_node("Root/Window/Interior/Rows/Details/Lines/Bottom/Note").get("text"))
	ok(note == "Hier wartet noch eine Aufgabe.", "Steinzeit auf der Karte: nichts Geheimes mehr, nur das Feuerholz - %s" % note)
	await tap("pause")
	await wait(5)
	await walk(Vector2(242, 158), "zum Korb")
	await tap("interact")
	await wait(30)
	ok(GameState.get_companion_of(1) == &"wolf", "der Wolf kommt mit")
	print("--- Mit dem Wolf ins Mittelalter")
	await travel(1)
	ok(GameState.current_level == "middle_ages", "angekommen: %s" % GameState.current_level)
	ok(beast("wolf") != null and beast("bear") == null, "nur der Wolf ist dabei")


func arrive() -> void:
	await wait(150)
	refresh()
	var health := player.get_node_or_null("Health")
	if health != null and not health.is_connected("damaged", _on_damaged):
		health.connect("damaged", _on_damaged)


func _on_damaged(_amount: float) -> void:
	_hits += 1


func beast(id: String) -> Companion:
	for node in get_tree().get_nodes_in_group("companions"):
		var companion := node as Companion
		if companion != null and companion.companion_id == StringName(id) and not companion.is_queued_for_deletion():
			return companion
	return null


func state(mission: String) -> String:
	return String(GameState.get_mission_state("stone_age", mission).get("state", ""))


# Am Kristall so viele Epochen nach links gehen und losreisen.
func travel(left: int) -> void:
	await walk(Vector2(160, 122), "zum Kristall")
	await tap("interact")
	await wait(10)
	for i in left:
		await tap("ui_left")
	await tap("ui_accept")
	await arrive()


func hunter(when: String, choices: Array[int]) -> void:
	var at := (find("Hunter") as Node2D).global_position
	await walk(at + Vector2(0, 16), "zum Jäger, " + when, 4.0, true, 60.0)
	await face(Vector2.UP)
	var lines := await chat(choices)
	print("        ", lines)


# Hingehen und zuschlagen, wie ein Mensch: nur, wenn er nah genug ist.
func fight(wolf: Wolf) -> void:
	await walk(Vector2(744, 200), "durch die Furt ins Revier", 6.0, false, 30.0)
	var begin := seconds()
	while is_instance_valid(wolf) and not wolf.is_cured and seconds() - begin < 60.0 and is_instance_valid(player):
		var to_wolf := wolf.global_position - player.global_position
		if to_wolf.length() > 26.0:
			steer(to_wolf.normalized())
			await wait(4)
			continue
		steer(Vector2.ZERO)
		await strike(wolf.global_position)
	steer(Vector2.ZERO)
	print("        Kampf: %.1f s, Leben %.0f" % [seconds() - begin, float(player.get_node("Health").get("current"))])


# Zu Fuß hinter einem Tier her, das selbst umhergeht, bis die Figur neben ihm steht.
func follow(target: Node2D, text: String, near := 22.0, limit := 45.0) -> void:
	var frames := 0
	var way := PackedVector2Array()
	var index := 1
	while frames < limit * 60.0 and player.global_position.distance_to(target.global_position) > near:
		var here := player.global_position
		if frames % 20 == 0:
			way = NavigationServer2D.map_get_path(player.get_world_2d().navigation_map, here, target.global_position, true)
			index = 1
		while index < way.size() - 1 and here.distance_to(way[index]) < 3.0:
			index += 1
		var aim := way[mini(index, way.size() - 1)] if way.size() > 0 else target.global_position
		if here.distance_to(aim) < 2.5:
			aim = target.global_position
		steer(here.direction_to(aim))
		await wait(1)
		frames += 1
	steer(Vector2.ZERO)
	ok(player.global_position.distance_to(target.global_position) <= near, "%s: nach %.1f s neben ihm" % [text, frames / 60.0])


# Zum zutraulichen Wolf gehen: Er bleibt stehen und schaut; E, "Komm mit mir!".
func invite(wolf: Wolf) -> void:
	await follow(wolf, "zum Wolf")
	await wait(20)
	var shown: bool = (wolf.get_node("CompanionOffer/TalkBubble") as CanvasItem).visible
	var stands := wolf.velocity.length() < 1.0
	ok(shown and stands, "er bleibt stehen, über ihm die Sprechblase")
	var lines := await chat([1])
	ok(lines.has(&"join"), "Gespräch: %s" % str(lines))
	await wait(90)
