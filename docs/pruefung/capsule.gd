extends "res://docs/pruefung/check_base.gd"
## Die Zeitkapsel im Einzelnen (Z): Raum, Lagerkiste, Zeitkarte, Begleiter - mit echten Tasten.
## Szene: levels/time_capsule/time_capsule.tscn
## Der Spielstand wird vorher gesetzt: Steinzeit, Antike und Mittelalter abgeschlossen, der Bär
## ist dabei, der Wolf noch nicht.

const ITEMS := {"arrow": 30, "coin": 14, "berries": 7, "honey": 2, "fur_cloak": 1, "iron_sword": 1, "dragon_scale": 1, "shuriken": 20, "wheat": 8}


func run() -> void:
	SaveManager.open_slot(1)
	GameState.new_game()
	for id: String in ["stone_age", "antiquity", "middle_ages"]:
		complete(id)
	GameState.join_companion(&"bear")
	SceneManager.travel_to_capsule()
	await arrive()
	for item: String in ITEMS:
		bag().add(load("res://data/items/%s.tres" % item), ITEMS[item])
	await room()
	await chest()
	await map()
	await companions()
	await journey()


## Ein Level gilt als abgeschlossen, mit allen sichtbaren Missionen.
func complete(id: String) -> void:
	GameState.begin_level(id)
	for mission in (load("res://data/missions/%s.tres" % id) as MissionList).missions:
		if not mission.is_hidden():
			GameState.set_mission_state(id, String(mission.id), {"state": "done", "progress": []})
	GameState.complete_level()


func arrive() -> void:
	await wait(150)
	refresh()


func bag() -> Inventory:
	return player.get_node("Inventory") as Inventory


func stored() -> Inventory:
	return find("StorageChest").get_node("Inventory") as Inventory


func total(item: String) -> int:
	var data: ItemData = load("res://data/items/%s.tres" % item)
	return bag().count(data) + stored().count(data)


func nothing_lost() -> bool:
	for item: String in ITEMS:
		if total(item) != ITEMS[item]:
			print("        ", item, ": ", total(item), " statt ", ITEMS[item])
			return false
	return true


func beast(id: String) -> Companion:
	for node in get_tree().get_nodes_in_group("companions"):
		var companion := node as Companion
		if companion != null and companion.companion_id == StringName(id) and not companion.is_queued_for_deletion():
			return companion
	return null


func is_open(window: String) -> bool:
	return bool(find(window).call("is_open"))


# --- Raum -------------------------------------------------------------------------------------
func room() -> void:
	print("--- Raum")
	ok(player.global_position.distance_to(Vector2(160, 166)) < 4.0, "Ankunft vor der Bodenluke: %s" % player.global_position)
	ok(beast("bear") != null and not beast("bear").is_resting(), "der Bär ist bei der Figur")
	ok(beast("wolf") == null, "der Wolf ist noch nicht da")
	for spot: Array in [["Lagerkiste", Vector2(42, 94)], ["Werkbank", Vector2(48, 154)], ["Kristall", Vector2(160, 122)], ["Luke des Händlers", Vector2(276, 70)], ["hinter dem Kristall, am Fenster", Vector2(160, 66)], ["Kissen", Vector2(246, 104)], ["Korb", Vector2(236, 154)], ["linke Pflanze", Vector2(74, 176)]]:
		await walk(spot[1], "zu: " + spot[0])
	await walk(Vector2(160, 68), "zu: Fenster")
	await wait(5)
	var lines := await chat()
	ok(lines.size() == 1, "Fenster: E zeigt eine Zeile")
	# Werkbank und Händler haben seit Z2 eigene Fenster; was darin geht, prüft workshop.gd.
	for spot: Array in [["Werkbank", Vector2(48, 156), "WorkbenchWindow"], ["Händler", Vector2(276, 74), "ShopWindow"]]:
		await walk(spot[1], "zu: " + spot[0])
		await wait(5)
		await chat()
		await wait(10)
		ok(is_open(spot[2]), "%s: nach dem ersten Gespräch geht das Fenster auf" % spot[0])
		await tap("pause")
		await wait(5)
		ok(not is_open(spot[2]) and not is_open("PauseMenu"), "%s: Esc schliesst es" % spot[0])
	# Der geschenkte Heiltrank zählt bei der Lagerkiste nicht mit.
	bag().remove(load("res://data/items/healing_potion.tres"), 1)
	# In jede Ecke rennen: Die Wände halten.
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		player.global_position = Vector2(160, 140)
		await wait(5)
		Input.action_press("sprint")
		steer(corner.normalized())
		await wait(200)
		steer(Vector2.ZERO)
		Input.action_release("sprint")
		var at := player.global_position
		ok(at.x > 16.0 and at.x < 304.0 and at.y > 50.0 and at.y < 193.0, "Ecke %s: bleibt im Raum, %s" % [corner, at])


# --- Lagerkiste ---------------------------------------------------------------------------------
func chest() -> void:
	print("--- Lagerkiste")
	var box := find("StorageChest") as StorageChest
	await walk(Vector2(42, 92), "zur Kiste")
	await tap("interact")
	await wait(10)
	ok(is_open("StorageWindow") and box.is_on, "Fenster offen, Deckel offen")
	var before := player.global_position
	steer(Vector2.DOWN)
	await wait(30)
	steer(Vector2.ZERO)
	ok(player.global_position.distance_to(before) < 0.5, "die Figur steht still")
	# Der erste Platz ist gewählt; WASD hat ihn eben gewechselt: zurück nach oben.
	for i in 6:
		await tap("ui_up")
	for i in 6:
		await tap("ui_left")
	await tap("interact")
	ok(bag().count(load("res://data/items/arrow.tres")) == 0 and stored().count(load("res://data/items/arrow.tres")) == 30, "E legt den Stapel Pfeile in die Kiste")
	await tap("inventory")
	await wait(3)
	ok(not is_open("InventoryWindow") and is_open("StorageWindow"), "Tab springt hinüber, statt das Inventar zu öffnen")
	await tap("ui_accept")
	ok(stored().count(load("res://data/items/arrow.tres")) == 0, "Enter holt ihn zurück")
	# Rechtsklick: nur eins; Doppelklick: alles.
	await click("coin", MOUSE_BUTTON_RIGHT, false)
	ok(stored().count(load("res://data/items/coin.tres")) == 1, "Rechtsklick legt eine Münze um: %d" % stored().count(load("res://data/items/coin.tres")))
	await click("coin", MOUSE_BUTTON_LEFT, true)
	ok(stored().count(load("res://data/items/coin.tres")) == 14, "Doppelklick legt den Rest um")
	ok(nothing_lost(), "nichts verloren")
	(find("StorageWindow").get_node("Root/Window/Interior/Rows/Bottom/All") as Button).pressed.emit()
	await wait(3)
	ok(bag().get_used_slots() == 0 and nothing_lost(), "Alles ablegen: Inventar leer, nichts verloren")
	# Volles Inventar: Der Rest bleibt in der Kiste.
	var filler: ItemData = load("res://data/items/katana.tres")
	for i in 19:
		bag().add(filler, 1)
	await click("wheat", MOUSE_BUTTON_LEFT, true)
	await click("honey", MOUSE_BUTTON_LEFT, true)
	ok(bag().count(load("res://data/items/wheat.tres")) == 8 and bag().count(load("res://data/items/honey.tres")) == 0 and nothing_lost(), "volles Inventar: Honig bleibt in der Kiste")
	ok(String(find("StorageWindow").get_node("Root/Window/Interior/Rows/Bottom/Hint").get("text")) == "Kein Platz im Inventar", "und das Fenster sagt es")
	bag().remove(filler, 19)
	var saved := [false]
	var hear := func(_reason: String) -> void: saved[0] = true
	EventBus.game_saved.connect(hear)
	await tap("pause")
	await wait(5)
	ok(not is_open("StorageWindow") and not box.is_on, "Esc schliesst, der Deckel geht zu")
	ok(saved[0], "dabei wird gespeichert")
	EventBus.game_saved.disconnect(hear)
	ok(not is_open("PauseMenu"), "Esc öffnet nicht gleich das Pausenmenü")
	# Neu laden aus der Datei.
	SaveManager.open_slot(1)
	SceneManager.travel_to_capsule()
	await arrive()
	ok(nothing_lost() and stored().count(load("res://data/items/coin.tres")) == 14, "nach dem Laden liegt alles noch da")
	# Ein Level beginnt und wird abgebrochen: Die Kiste bleibt, wie sie war.
	GameState.begin_level("stone_age")
	GameState.leave_level()
	ok(GameState.get_storage(&"capsule").size() == ITEMS.size() - 1, "Abbruch einer Reise ändert die Kiste nicht: %d Plätze" % GameState.get_storage(&"capsule").size())


# Klickt im Lagerfenster auf den Platz mit diesem Gegenstand, wo er gerade liegt.
func click(item: String, button: MouseButton, double: bool) -> void:
	var data: ItemData = load("res://data/items/%s.tres" % item)
	var window := find("StorageWindow")
	for grid: String in ["Bag", "Chest"]:
		var content := bag() if grid == "Bag" else stored()
		if button == MOUSE_BUTTON_LEFT and double and grid == "Chest" and bag().count(data) > 0:
			continue
		for index in content.get_slot_count():
			var slot: Dictionary = content.get_slots()[index]
			if slot["item"] == null or not (slot["item"] as ItemData).is_same_item(data):
				continue
			var cell := window.get_node("Root/Window/Interior/Rows/Sides/%s/Grid/Cell%d" % [grid, index]) as Control
			var event := InputEventMouseButton.new()
			event.button_index = button
			event.pressed = true
			event.double_click = double
			cell.gui_input.emit(event)
			await wait(4)
			return
	ok(false, "%s nicht gefunden" % item)


# --- Zeitkarte ----------------------------------------------------------------------------------
func map() -> void:
	print("--- Zeitkarte")
	await walk(Vector2(160, 122), "zum Kristall")
	await tap("interact")
	await wait(10)
	ok(is_open("TimeMapWindow") and not is_open("TimeTravelWindow"), "E am Kristall öffnet die Zeitkarte, das alte Fenster bleibt zu")
	ok(details("Top/Name") == "Industriezeit" and details("Top/Status") == "offen", "gewählt ist die erste offene Epoche: %s" % details("Top/Name"))
	for i in 3:
		await tap("ui_left")
	ok(details("Top/Name") == "Steinzeit", "links bis zur Steinzeit")
	ok(details("Progress") == "Pflicht 3/3   Neben 1/1" and details("Bottom/Note") == "Hier ist noch etwas verborgen.", "Steinzeit: %s - %s" % [details("Progress"), details("Bottom/Note")])
	await tap("ui_right")
	ok(details("Top/Name") == "Antike" and details("Bottom/Note") == "Hier ist noch etwas verborgen.", "Antike: %s - %s" % [details("Progress"), details("Bottom/Note")])
	await tap("ui_right")
	ok(details("Top/Name") == "Mittelalter", "Mittelalter: %s - %s" % [details("Progress"), details("Bottom/Note")])
	for i in 2:
		await tap("ui_right")
	ok(details("Top/Name") == "Zukunft" and details("Bottom/Note") == "Erst nach der Industriezeit.", "Zukunft: %s" % details("Bottom/Note"))
	await tap("ui_accept")
	await wait(60)
	ok(is_open("TimeMapWindow") and not SceneManager.is_changing(), "Enter auf einer gesperrten Epoche tut nichts")
	# Der Begleiter lässt sich hier wechseln.
	await tap("ui_down")
	await tap("ui_accept")
	await wait(3)
	ok(GameState.get_companion_of(1) == &"" and companion_button() == "Begleiter: niemand", "der Knopf schickt den Bären schlafen: %s" % companion_button())
	await tap("ui_accept")
	await wait(3)
	ok(GameState.get_companion_of(1) == &"bear" and companion_button() == "Begleiter: Bär", "noch einmal, und er kommt wieder mit")
	await tap("pause")
	await wait(10)
	ok(not is_open("TimeMapWindow") and not is_open("PauseMenu"), "Esc schliesst die Karte")


func details(path: String) -> String:
	return String(find("TimeMapWindow").get_node("Root/Window/Interior/Rows/Details/Lines/" + path).get("text"))


func companion_button() -> String:
	return String(find("TimeMapWindow").get_node("Root/Window/Interior/Rows/Buttons/Companion").get("text"))


# --- Begleiter ------------------------------------------------------------------------------------
func companions() -> void:
	print("--- Begleiter")
	await walk(Vector2(246, 162), "zum Korb")
	var lines := await chat()
	ok(lines.size() == 1, "leerer Korb: eine Zeile - %s" % str(lines))
	await walk(Vector2(254, 118), "zum Kissen")
	await tap("interact")
	await wait(30)
	ok(beast("bear").is_resting(), "E am Kissen: Der Bär geht schlafen")
	await wait(260)
	ok(beast("bear").global_position.distance_to(Vector2(272, 104)) < 3.0, "er liegt auf dem Kissen: %s" % beast("bear").global_position)
	await walk(Vector2(160, 150), "weg vom Kissen")
	await wait(60)
	ok(beast("bear").is_resting(), "er bleibt liegen")
	# Der Wolf schließt sich an, wie nach seinem Fluch.
	GameState.join_companion(&"wolf")
	SceneManager.travel_to_capsule()
	await arrive()
	ok(beast("bear") != null and beast("bear").is_resting() and beast("wolf") != null and beast("wolf").is_resting(), "nach dem Laden ruhen beide an ihrem Platz")
	await walk(Vector2(242, 158), "zum Korb")
	await tap("interact")
	await wait(20)
	ok(not beast("wolf").is_resting() and GameState.get_companion_of(1) == &"wolf", "E am Korb: Der Wolf kommt mit")
	await walk(Vector2(100, 130), "durch den Raum")
	await wait(60)
	ok(beast("wolf").global_position.distance_to(player.global_position) < 70.0, "er folgt, Abstand %.0f" % beast("wolf").global_position.distance_to(player.global_position))
	await walk(Vector2(254, 118), "zum Kissen")
	await tap("interact")
	await wait(20)
	ok(not beast("bear").is_resting() and beast("wolf").is_resting() and GameState.get_companion_of(1) == &"bear", "E am Kissen: Bär statt Wolf")
	await wait(200)
	await walk(Vector2(242, 158), "zum Korb")
	await tap("interact")
	await wait(200)
	ok(beast("bear").is_resting() and not beast("wolf").is_resting(), "und wieder der Wolf, der Bär geht zurück")


# --- Reise -----------------------------------------------------------------------------------------
func journey() -> void:
	print("--- Reise")
	await walk(Vector2(160, 122), "zum Kristall")
	await tap("interact")
	await wait(10)
	for i in 3:
		await tap("ui_left")
	await tap("ui_accept")
	await arrive()
	ok(GameState.current_level == "stone_age", "Reise in die alte Steinzeit: %s" % GameState.current_level)
	ok(beast("wolf") != null and beast("bear") == null, "nur der Wolf ist mitgekommen")
	ok(find("Wolf") == null or not find("Wolf") is Wolf, "im Revier gibt es ihn nicht noch einmal")
	ok(stored_in_level() == ITEMS.size() - 1, "die Kiste liegt auch im Levelstand: %d Plätze" % stored_in_level())
	SceneManager.reload_level("Prüfung")
	await arrive()
	ok(beast("wolf") != null and beast("bear") == null, "nach dem Neuladen immer noch")
	EventBus.level_exit_requested.emit(1)
	await arrive()
	ok(get_tree().current_scene.get("level_id") == "time_capsule" and not beast("wolf").is_resting() and beast("bear").is_resting(), "zurück: Der Wolf ist bei der Figur, der Bär ruht")


func stored_in_level() -> int:
	return GameState.get_storage(&"capsule").size()
