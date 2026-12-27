extends "res://docs/pruefung/check_base.gd"
## Werkbank, Laden und Heiltrank (Z2) - mit echten Tasten und Mausklicks.
## Szenen: levels/time_capsule/time_capsule.tscn und levels/test_chamber/test_chamber.tscn
## (dort nur der Kapselraum). In der Zeitkapsel wird der Spielstand vorher gesetzt.

const SIDES := "Root/Window/Interior/Rows/Sides/"


func run() -> void:
	if String(level.get("level_id")) != "time_capsule":
		await practice()
		return
	await before()
	await bench()
	texts()
	await shop()
	await potion()
	await persistence()
	await later()
	await journey()


# --- Helfer ---------------------------------------------------------------------------------------
func item(item_name: String) -> ItemData:
	return load("res://data/items/%s.tres" % item_name) as ItemData


func bag() -> Inventory:
	return player.get_node("Inventory") as Inventory


func stored() -> Inventory:
	return find("StorageChest").get_node("Inventory") as Inventory


func worn() -> Equipment:
	return player.get_node("Equipment") as Equipment


func upgrades() -> Upgrades:
	return Upgrades.of(player)


func health() -> Health:
	return player.get_node("Health") as Health


func is_open(window: String) -> bool:
	return bool(find(window).call("is_open"))


func text_of(window: String, path: String) -> String:
	return String(find(window).get_node(path).get("text"))


func grid_of(window: String, path: String) -> ItemGrid:
	return find(window).get_node(SIDES + path) as ItemGrid


func speech() -> String:
	return text_of("ShopWindow", "Root/Talk/Text")


## Ein Level gilt als abgeschlossen, mit allen Pflichtmissionen.
func complete(id: String) -> void:
	GameState.begin_level(id)
	for mission in (load("res://data/missions/%s.tres" % id) as MissionList).missions:
		if mission.required:
			GameState.set_mission_state(id, String(mission.id), {"state": "done", "progress": []})
	GameState.complete_level()


func enter_capsule() -> void:
	SceneManager.travel_to_capsule()
	await wait(150)
	refresh()


## Mit der Maus auf diese Stelle eines Bedienelements klicken, mit echten Mausereignissen.
func click(control: Control, inside: Vector2, double := false) -> void:
	var point := get_viewport().get_final_transform() * (control.get_global_transform_with_canvas() * inside)
	var move := InputEventMouseMotion.new()
	move.position = point
	move.global_position = point
	Input.parse_input_event(move)
	await wait(2)
	# Ein Doppelklick kommt wie vom System: erst ein einfacher Klick, dann der zweite.
	for is_double: bool in ([false, true] if double else [false]):
		for pressed: bool in [true, false]:
			var event := InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
			event.position = point
			event.global_position = point
			event.pressed = pressed
			event.double_click = is_double and pressed
			Input.parse_input_event(event)
			await wait(2)


func click_cell(grid: ItemGrid, index: int, double := false) -> void:
	await click(grid, grid.get_cell_rect(index).get_center(), double)


## Wo im Raster liegt dieser Gegenstand? -1: nirgends.
func index_of(entries: Array, wanted: ItemData) -> int:
	for index in entries.size():
		var found: ItemData = entries[index].goods if entries[index] is ShopOffer else entries[index]
		if found.is_same_item(wanted):
			return index
	return -1


## Der wichtigste Tipp des Bären gerade jetzt.
func best_hint() -> StringName:
	var hints: Array = find("HintGuide").call("valid_hints", player)
	return (hints[0] as HintData).id if not hints.is_empty() else &""


## Passt dieser Text in seine Beschriftung? lines 0: in eine Zeile, ohne Umbruch gemessen.
func fits(label: Label, text: String, lines: int) -> bool:
	if lines == 0:
		var font := label.get_theme_font("font")
		var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
		if wide > label.size.x:
			print("        zu breit, %d von %d: %s" % [wide, label.size.x, text])
		return wide <= label.size.x
	label.text = text
	if label.get_line_count() > lines:
		print("        %d Zeilen: %s" % [label.get_line_count(), text])
	return label.get_line_count() <= lines


# --- Vor der Antike -----------------------------------------------------------------------------------
func before() -> void:
	print("--- Vor der Antike")
	SaveManager.open_slot(1)
	GameState.new_game()
	complete("stone_age")
	await enter_capsule()
	var hidden := true
	for node_name: String in ["Workbench", "CapsuleTrader"]:
		hidden = hidden and not (find(node_name) as Node2D).visible and not find(node_name).can_process()
	ok(hidden, "Werkbank ohne Tuch und Händler sind noch nicht da")
	ok((find("WorkbenchCovered") as Node2D).visible and (find("TraderHatch") as Node2D).visible, "dafür das Tuch und die geschlossene Luke")
	for spot: Array in [["Werkbank", Vector2(48, 156)], ["Luke", Vector2(276, 72)]]:
		await walk(spot[1], "zu: " + spot[0])
		await wait(5)
		var lines := await chat()
		ok(lines.size() == 1 and not is_open("WorkbenchWindow") and not is_open("ShopWindow"), "%s: E zeigt eine Zeile, kein Fenster" % spot[0])
	ok(not (find("Workbench") as Workbench).is_hint_target() and not (find("CapsuleTrader") as ShopKeeper).is_hint_target(), "der Bär zeigt noch nicht dorthin")
	ok(best_hint() == &"console", "sein wichtigster Tipp ist die Zeitkarte: %s" % best_hint())
	ok(not (find("PotionSlot") as Control).visible, "kein Platz für Tränke im HUD")


# --- Werkbank -------------------------------------------------------------------------------------------
func bench() -> void:
	print("--- Werkbank")
	complete("antiquity")
	await enter_capsule()
	ok(not (find("WorkbenchCovered") as Node2D).visible and not (find("TraderHatch") as Node2D).visible, "nach der Antike: altes Tuch und Luke sind weg")
	var table := find("Workbench") as Workbench
	ok(table.visible and table.is_covered and best_hint() == &"workbench", "die Werkbank steht da, noch unter dem Tuch, und der Bär zeigt hin: %s" % best_hint())
	for pair: Array in [["iron_sword", 1], ["fur_cloak", 1], ["wolf_tooth", 1], ["kunai", 6], ["shuriken", 10], ["coin", 30], ["bronze", 1], ["wool", 2], ["fish", 1]]:
		bag().add(item(pair[0]), pair[1])
	for gear: String in ["iron_sword", "fur_cloak", "wolf_tooth"]:
		worn().equip(item(gear) as EquipmentData)
	stored().add(item("golden_fleece"), 1)
	stored().add(item("bronze"), 4)
	stored().add(item("coin"), 40)
	stored().add(item("kunai"), 5)
	await walk(Vector2(48, 154), "zur Werkbank")
	var cloth := table.get_node("Cloth") as AnimatedSprite2D
	var fallen: Array[int] = []
	cloth.frame_changed.connect(func() -> void:
		if cloth.is_playing() and cloth.animation == &"fall":
			fallen.append(cloth.frame))
	var lines := await chat()
	ok(lines.size() == 3, "das erste E zeigt den Zettel: %d Zeilen" % lines.size())
	await wait(10)
	ok(is_open("WorkbenchWindow") and not table.is_covered, "danach geht das Fenster von selbst auf, das Tuch ist weg")
	await wait(40)
	ok(fallen == [1, 2, 3, 4, 5, 6] and cloth.frame == 6, "das Tuch ist Bild für Bild heruntergefallen: %s" % [fallen])
	var here := player.global_position
	steer(Vector2.DOWN)
	await wait(30)
	steer(Vector2.ZERO)
	ok(player.global_position.distance_to(here) < 0.5, "die Figur steht still")
	for i in 5:
		await tap("ui_up")
		await tap("ui_left")
	var things := table.find_things(player)
	var names := PackedStringArray()
	for thing in things:
		names.append(String(thing.id))
	ok(names == PackedStringArray(["iron_sword", "fur_cloak", "wolf_tooth", "kunai", "shuriken", "golden_fleece"]), "zu sehen: erst Angelegtes, dann Inventar, dann Kiste, jedes einmal: %s" % ", ".join(names))
	ok(text_of("WorkbenchWindow", SIDES + "Details/Head/Name") == "Schwert", "gewählt ist das Schwert")
	# E verbessert: 8 Münzen, 1 Bronze.
	var melee := player.get_node("MeleeAttack") as MeleeAttack
	ok(is_equal_approx(melee.stats.damage, 12.0), "vorher schlägt es mit 12")
	await tap("interact")
	ok(upgrades().get_level(item("iron_sword")) == 1 and is_equal_approx(melee.stats.damage, 14.0), "E: Schwert +1 schlägt sofort mit 14: %s" % melee.stats.damage)
	ok(count("coin") == 22 and count("bronze") == 0, "bezahlt aus dem Inventar: Münzen %d, Bronze %d" % [count("coin"), count("bronze")])
	ok(text_of("WorkbenchWindow", SIDES + "Details/Head/Name") == "Schwert +1" and text_of("WorkbenchWindow", "Root/Window/Interior/Rows/Bottom/Hint").contains("Schwert +1"), "das Fenster sagt es: %s" % text_of("WorkbenchWindow", "Root/Window/Interior/Rows/Bottom/Hint"))
	ok(is_equal_approx((load("res://data/items/iron_sword.tres") as EquipmentData).melee.damage, 12.0), "die Datei des Schwerts bleibt, wie sie ist")
	# Zweite Stufe: 16 Münzen, 3 Bronze - die Bronze liegt in der Kiste.
	await tap("interact")
	ok(upgrades().get_level(item("iron_sword")) == 2 and stored().count(item("bronze")) == 1 and count("coin") == 6, "zweite Stufe: Die Bronze kommt aus der Kiste, da bleiben %d" % stored().count(item("bronze")))
	await tap("interact")
	ok(upgrades().get_level(item("iron_sword")) == 2 and count("coin") == 6, "weiter geht es nicht, und nichts wird bezahlt")
	ok(text_of("WorkbenchWindow", "Root/Window/Interior/Rows/Bottom/Hint") == "Besser geht es nicht.", "und das Fenster sagt es")
	ok(not (find("WorkbenchWindow").get_node(SIDES + "Details/Cards/Then") as Control).visible, "die Karte Danach ist weg")
	# Maus: ein Klick wählt, der Knopf verbessert; Doppelklick auch.
	var grid := grid_of("WorkbenchWindow", "Things")
	await click_cell(grid, index_of(things, item("fur_cloak")))
	ok(text_of("WorkbenchWindow", SIDES + "Details/Head/Name") == "Fellumhang" and upgrades().get_level(item("fur_cloak")) == 0, "ein Klick wählt den Umhang nur")
	var button := find("WorkbenchWindow").get_node(SIDES + "Details/Price/Improve") as Button
	await click(button, button.size * 0.5)
	ok(upgrades().get_level(item("fur_cloak")) == 1 and is_equal_approx(health().armor, 6.0), "der Knopf verbessert ihn: Rüstung %s" % health().armor)
	ok(count("coin") == 0 and stored().count(item("coin")) == 40 and count("wool") == 1, "Münzen erst aus dem Inventar: %d, Kiste %d" % [count("coin"), stored().count(item("coin"))])
	var before_tooth := health().get_maximum()
	await click_cell(grid, index_of(things, item("wolf_tooth")), true)
	ok(upgrades().get_level(item("wolf_tooth")) == 1 and is_equal_approx(health().get_maximum(), before_tooth + 20.0), "Doppelklick: Wolfszahn +1, ein Herz mehr: %s" % health().get_maximum())
	ok(stored().count(item("coin")) == 30 and count("wool") == 0, "die Münzen kommen jetzt aus der Kiste: %d" % stored().count(item("coin")))
	# Etwas fehlt: Es geht nicht, und nichts ist weg.
	await click_cell(grid, index_of(things, item("golden_fleece")), true)
	ok(upgrades().get_level(item("golden_fleece")) == 0 and stored().count(item("coin")) == 30 and button.disabled, "ohne Wolle geht es nicht, der Knopf ist grau, die Münzen bleiben")
	ok(text_of("WorkbenchWindow", "Root/Window/Interior/Rows/Bottom/Hint") == "Dafür fehlt dir noch etwas.", "und das Fenster sagt es")
	# Geschosse: für alle Stücke, auch die in der Kiste.
	await click_cell(grid, index_of(things, item("kunai")), true)
	var selector := player.get_node("AmmoSelector") as AmmoSelector
	selector.selected = item("kunai") as AmmoData
	ok(upgrades().get_level(item("kunai")) == 1 and is_equal_approx(selector.get_shot().damage, 18.0) and is_equal_approx((item("kunai") as AmmoData).shot.damage, 15.0), "geschärfte Kunai: %s statt 15" % selector.get_shot().damage)
	# Pfeile: nach rechts bis zum Rand, dann zum Knopf und zurück.
	await click_cell(grid, 0)
	await tap("ui_right")
	ok(grid.chosen == 1, "Pfeil rechts wählt das nächste")
	await tap("ui_down")
	ok(grid.chosen == 1 and (find("WorkbenchWindow").get_node("Root/Window/Interior/Rows/Bottom/Done") as Control).has_focus(), "Pfeil runter geht zu Fertig, wenn darunter nichts liegt")
	await tap("ui_up")
	ok(grid.has_focus(), "Pfeil hoch zurück zu den Sachen")
	await tap("pause")
	await wait(5)
	ok(not is_open("WorkbenchWindow") and not is_open("PauseMenu"), "Esc schliesst das Fenster, nicht mehr")
	await tap("interact")
	await wait(10)
	ok(is_open("WorkbenchWindow") and not is_open("DialogWindow"), "ab jetzt öffnet E gleich das Fenster")
	await tap("interact")
	await tap("pause")
	await wait(5)
	ok(best_hint() == &"trader", "der Bär zeigt jetzt zum Händler: %s" % best_hint())


# --- Texte und Stufen -------------------------------------------------------------------------------------
func texts() -> void:
	print("--- Texte und Stufen")
	var catalog := upgrades().catalog
	ok(catalog.check().is_empty(), "die Liste der Stufen ist in Ordnung: %s" % ", ".join(catalog.check()))
	var gear: Array[ItemData] = []
	for file in DirAccess.get_files_at("res://data/items"):
		var found := load("res://data/items".path_join(file.trim_suffix(".remap"))) as ItemData
		if found is EquipmentData:
			gear.append(found)
	var missing := PackedStringArray()
	for thing: ItemData in gear + ([item("shuriken"), item("kunai")] as Array[ItemData]):
		if upgrades().get_level_count(thing) != 2:
			missing.append(thing.display_name)
	ok(missing.is_empty(), "alle %d Waffen, Rüstungen, Anhänger und beide Wurfwaffen haben zwei Stufen %s" % [gear.size(), ", ".join(missing)])
	var bench_window := find("WorkbenchWindow")
	var hint := bench_window.get_node("Root/Window/Interior/Rows/Bottom/Hint") as Label
	var good := true
	for thing: ItemData in gear:
		for text: String in bench_window.get("done_texts"):
			good = fits(hint, text % catalog.find(thing).improved(2).display_name, 0) and good
	ok(good, "jeder Spruch der Werkbank passt in seine Zeile")
	var shop_window := find("ShopWindow")
	var stock := (find("CapsuleTrader") as ShopKeeper).stock
	var talk := shop_window.get_node("Root/Talk/Text") as Label
	var lines := PackedStringArray([stock.news, stock.no_room, stock.too_poor % 35, stock.limit_reached % 3])
	lines.append_array(stock.greetings)
	lines.append_array(stock.thanks)
	good = stock.check().is_empty()
	for offer in stock.offers:
		lines.append(offer.line)
		good = fits(shop_window.get_node(SIDES + "Details/Text") as Label, ItemText.describe(offer.goods), 1) and good
	for line in lines:
		good = fits(talk, line, 3) and good
	ok(good, "alle %d Sprüche des Händlers passen in den Kasten" % lines.size())
	good = true
	for thing: ItemData in gear:
		var best := catalog.find(thing).improved(2) as EquipmentData
		good = fits(shop_window.get_node(SIDES + "Details/Worn") as Label, "Angelegt: %s - %s" % [best.display_name, best.describe()], 2) and good
	ok(good, "was angelegt ist, passt in zwei Zeilen")


# --- Laden ----------------------------------------------------------------------------------------------
func shop() -> void:
	print("--- Laden")
	var trader := find("CapsuleTrader") as ShopKeeper
	bag().add(item("coin"), 20)
	ok(trader.has_news(), "der Händler hat etwas Neues")
	await walk(Vector2(276, 72), "zum Händler")
	var money := Purse.count(player, item("coin"))
	var lines := await chat()
	ok(lines.size() == 4 and count("healing_potion") == 1, "das erste E: %d Zeilen und ein Heiltrank geschenkt" % lines.size())
	await wait(10)
	ok(is_open("ShopWindow"), "danach geht der Laden von selbst auf")
	var offers := trader.get_offers()
	var grid := grid_of("ShopWindow", "Goods")
	var ids := PackedStringArray()
	for offer in offers:
		ids.append(String(offer.id))
	ok(ids == PackedStringArray(["potion", "shuriken", "kunai", "bronze", "wool", "amber", "glove"]), "zu kaufen nach der Antike: %s" % ", ".join(ids))
	ok(offers[grid.chosen].id == &"amber" and not trader.has_news() and best_hint() == &"console", "er zeigt zuerst das Besondere, danach ist es nicht mehr neu, und der Bär zeigt wieder zur Zeitkarte")
	ok(text_of("ShopWindow", "Root/Window/Interior/Rows/Top/Coins") == str(money), "die Münzen in der Kiste zählen mit: %s" % text_of("ShopWindow", "Root/Window/Interior/Rows/Top/Coins"))
	# Heiltränke bis zur Grenze.
	await click_cell(grid, 0)
	ok(speech().begins_with("Schmeckt nach Feige"), "zu jeder Ware sagt er etwas: %s" % speech())
	ok(text_of("ShopWindow", SIDES + "Details/Head/Texts/Owned") == "Du hast 1 von 3", "Grenze zu sehen: %s" % text_of("ShopWindow", SIDES + "Details/Head/Texts/Owned"))
	await tap("interact")
	ok(count("healing_potion") == 2 and Purse.count(player, item("coin")) == money - 5, "E kauft einen Trank für 5: %d" % Purse.count(player, item("coin")))
	var button := find("ShopWindow").get_node(SIDES + "Details/Buy") as Button
	await click(button, button.size * 0.5)
	ok(count("healing_potion") == 3 and Purse.count(player, item("coin")) == money - 10, "der Knopf auch")
	await tap("ui_accept")
	await wait(3)
	ok(count("healing_potion") == 3 and Purse.count(player, item("coin")) == money - 10 and speech().begins_with("3 Tränke"), "ein vierter geht nicht: %s" % speech())
	# Doppelklick auf die Shuriken: genau ein Kauf.
	var stars := count("shuriken")
	await click_cell(grid, 1, true)
	ok(count("shuriken") == stars + 10 and Purse.count(player, item("coin")) == money - 14, "Doppelklick kauft genau einmal: %d Shuriken" % count("shuriken"))
	# Etwas Einmaliges: Es ist danach weg, und ein zweiter schneller Druck kauft nicht das nächste mit.
	await click_cell(grid, 5)
	await tap("interact")
	await tap("interact")
	ok(count("amber") == 1 and count("throwing_glove") == 0 and trader.get_offers().size() == 6, "der Bernstein ist gekauft und weg, das zweite schnelle E kauft nichts")
	ok(Purse.count(player, item("coin")) == money - 34, "bezahlt: %d" % Purse.count(player, item("coin")))
	await wait(60)
	# Zu wenig Geld.
	await click_cell(grid, 5)
	var missing := 25 - Purse.count(player, item("coin"))
	await tap("interact")
	ok(missing > 0 and count("throwing_glove") == 0 and speech().contains("noch %d Münzen" % missing), "zu teuer, er sagt, wie viel fehlt: %s" % speech())
	# Volle Taschen: Er nimmt kein Geld.
	bag().add(item("coin"), 60)
	while bag().get_space(item("dragon_scale")) > 0:
		bag().add(item("dragon_scale"), 1)
	money = Purse.count(player, item("coin"))
	await tap("interact")
	ok(count("throwing_glove") == 0 and Purse.count(player, item("coin")) == money and speech().begins_with("Deine Taschen sind voll"), "volle Taschen: %s" % speech())
	bag().remove(item("dragon_scale"), count("dragon_scale"))
	await tap("interact")
	ok(count("throwing_glove") == 1 and Purse.count(player, item("coin")) == money - 25, "mit Platz geht es")
	await tap("pause")
	await wait(5)
	ok(not is_open("ShopWindow") and not is_open("PauseMenu"), "Esc schliesst den Laden")
	# Der Bernstein: mehr Ausdauer, auch verbessert.
	var stamina := player.get_node("Stamina") as Stamina
	var plain := stamina.get_maximum()
	worn().equip(item("amber") as EquipmentData)
	ok(is_equal_approx(stamina.get_maximum(), plain + 40.0), "Bernstein angelegt: Ausdauer %s statt %s" % [stamina.get_maximum(), plain])
	upgrades().raise(item("amber"))
	ok(is_equal_approx(stamina.get_maximum(), plain + 60.0), "und mit einer Stufe %s" % stamina.get_maximum())
	worn().equip(item("throwing_glove") as EquipmentData)
	ok(is_equal_approx((player.get_node("RangedAttack") as RangedAttack).damage_bonus, 2.0), "Wurfhandschuh: Wurfschaden +2")
	worn().equip(item("wolf_tooth") as EquipmentData)


# --- Heiltrank --------------------------------------------------------------------------------------------
func potion() -> void:
	print("--- Heiltrank")
	var belt := player.get_node("PotionBelt") as PotionBelt
	var slot := find("PotionSlot") as Control
	ok(slot.visible and String(slot.get_node("Cell/Count").get("text")) == "3", "im HUD stehen drei Tränke")
	health().reset()
	var reasons: Array[StringName] = []
	var hear := func(reason: StringName) -> void: reasons.append(reason)
	belt.refused.connect(hear)
	await tap("use_potion")
	ok(count("healing_potion") == 3 and reasons == ([&"full"] as Array[StringName]), "volles Leben: Die Flasche bleibt zu")
	health().apply_damage(76.0 + health().armor)
	var low := health().current
	# Einmal mit der echten Taste: So ist auch die Belegung geprüft.
	for pressed: bool in [true, false]:
		var key := InputEventKey.new()
		key.physical_keycode = KEY_Q
		key.keycode = KEY_Q
		key.pressed = pressed
		Input.parse_input_event(key)
		await wait(2)
	await wait(60)
	ok(count("healing_potion") == 2 and is_equal_approx(health().current, low + 40.0), "Q heilt zwei Herzen: %s auf %s" % [low, health().current])
	await tap("use_potion")
	await wait(1)
	await tap("use_potion")
	await wait(60)
	ok(count("healing_potion") == 1 and is_equal_approx(health().current, health().get_maximum()), "zweimal schnell gedrückt: nur ein Trank, Leben voll: %s" % health().current)
	# Im Inventar: Doppelklick trinkt, Q auch.
	health().apply_damage(30.0 + health().armor)
	low = health().current
	await tap("inventory")
	await wait(5)
	var bag_window := find("InventoryWindow")
	for index in bag().get_slot_count():
		if bag().get_slots()[index]["item"] is PotionData:
			var cell := (bag_window.get("_slot_cells") as Array)[index] as Control
			await click(cell, cell.size * 0.5)
			ok(String(bag_window.get_node("Root/Frame/Interior/InfoHint").get("text")) == "Doppelklick oder Q: trinken", "das Inventar sagt, wie es geht")
			await click(cell, cell.size * 0.5, true)
			break
	await wait(60)
	ok(count("healing_potion") == 0 and is_equal_approx(health().current, low + 30.0), "Doppelklick im Inventar trinkt: %s" % health().current)
	ok(slot.visible and String(slot.get_node("Cell/Count").get("text")) == "0", "der Platz im HUD bleibt, mit 0")
	await tap("inventory")
	reasons.clear()
	await tap("use_potion")
	ok(reasons == ([&"none"] as Array[StringName]), "ohne Trank tut Q nichts")
	belt.refused.disconnect(hear)
	# Vom Boden: nicht mehr als drei; der Rest bleibt liegen.
	EventBus.loot_requested.emit(item("healing_potion"), 5, player.global_position)
	await wait(60)
	await gather(player.global_position, 80.0)
	await wait(30)
	ok(count("healing_potion") == 3 and get_tree().get_nodes_in_group("pickups").size() + level.find_children("*", "Pickup", true, false).size() > 0, "vom Boden nur bis drei, der Rest bleibt liegen: %d" % count("healing_potion"))
	# In die Kiste passen mehr, heraus nur bis drei.
	stored().add(item("healing_potion"), 5)
	EventBus.storage_move_requested.emit(1, &"capsule", item("healing_potion"), 5, false)
	ok(count("healing_potion") == 3 and stored().count(item("healing_potion")) == 5, "aus der Kiste nur bis drei: %d in der Kiste" % stored().count(item("healing_potion")))


# --- Speichern ----------------------------------------------------------------------------------------------
func persistence() -> void:
	print("--- Speichern und Laden")
	EventBus.save_requested.emit("Prüfung")
	await wait(10)
	SaveManager.open_slot(1)
	await enter_capsule()
	var table := find("Workbench") as Workbench
	var trader := find("CapsuleTrader") as ShopKeeper
	ok(upgrades().get_level(item("iron_sword")) == 2 and upgrades().get_level(item("wolf_tooth")) == 1 and upgrades().get_level(item("amber")) == 1, "alle Stufen sind noch da")
	ok(is_equal_approx((player.get_node("MeleeAttack") as MeleeAttack).stats.damage, 16.0), "und wirken: Schwert %s" % (player.get_node("MeleeAttack") as MeleeAttack).stats.damage)
	ok(not table.is_covered and (table.get_node("Open") as CanvasItem).visible, "das Tuch ist weg geblieben")
	ok(trader.is_done and not trader.has_news() and trader.get_offers().size() == 5, "der Händler kennt dich, Einmaliges ist verkauft: %d Angebote" % trader.get_offers().size())
	ok((find("PotionSlot") as Control).visible, "das HUD zeigt den Platz für Tränke")
	# Ein alter Spielstand kennt weder Stufen noch Tränke.
	var data: Dictionary = GameState.get_player_data(1).duplicate(true)
	data.erase("upgrades")
	GameState.set_player_data(1, data)
	await enter_capsule()
	ok(upgrades().get_level(item("iron_sword")) == 0 and is_equal_approx((player.get_node("MeleeAttack") as MeleeAttack).stats.damage, 12.0), "alter Spielstand ohne Stufen lädt, das Schwert ist einfach wieder ein Schwert")


# --- Nach dem Mittelalter --------------------------------------------------------------------------------------
func later() -> void:
	print("--- Nach dem Mittelalter")
	complete("middle_ages")
	await enter_capsule()
	var trader := find("CapsuleTrader") as ShopKeeper
	ok(trader.has_news() and (trader.get_node("TalkBubble") as CanvasItem).visible and trader.is_hint_target(), "der Händler hat wieder etwas Neues, mit Sprechblase")
	await walk(Vector2(276, 72), "zum Händler")
	await tap("interact")
	await wait(20)
	ok(is_open("ShopWindow") and speech().begins_with("Endlich!"), "er freut sich: %s" % speech())
	var offers := trader.get_offers()
	ok(offers[grid_of("ShopWindow", "Goods").chosen].id == &"katana", "gewählt ist gleich das Katana")
	bag().add(item("coin"), 40)
	await tap("interact")
	ok(count("katana") == 1, "gekauft")
	await tap("pause")
	await wait(5)
	worn().equip(item("katana") as EquipmentData)
	ok(is_equal_approx((player.get_node("MeleeAttack") as MeleeAttack).stats.cooldown, 0.25), "das Katana schlägt schneller: Pause %s" % (player.get_node("MeleeAttack") as MeleeAttack).stats.cooldown)


# --- Auf Reisen ---------------------------------------------------------------------------------------------------
func journey() -> void:
	print("--- Auf Reisen")
	upgrades().raise(item("katana"))
	upgrades().raise(item("shuriken"))
	bag().add(item("healing_potion"), 3)
	var melee := player.get_node("MeleeAttack") as MeleeAttack
	ok(count("healing_potion") == 3 and is_equal_approx(melee.stats.damage, 12.0), "in der Kapsel: drei Tränke, Katana +1 schlägt mit %s" % melee.stats.damage)
	await walk(Vector2(160, 122), "zum Kristall")
	await tap("interact")
	await wait(10)
	for i in 3:
		await tap("ui_left")
	await tap("ui_accept")
	await wait(200)
	refresh()
	ok(GameState.current_level == "stone_age", "Reise in die Steinzeit: %s" % GameState.current_level)
	melee = player.get_node("MeleeAttack") as MeleeAttack
	ok(upgrades().get_level(item("katana")) == 1 and is_equal_approx(melee.stats.damage, 12.0), "dort schlägt es genauso")
	ok(String(find("PotionSlot").get_node("Cell/Count").get("text")) == "3", "und das HUD zeigt drei Tränke")
	health().apply_damage(50.0 + health().armor)
	var low := health().current
	await tap("use_potion")
	await wait(60)
	ok(count("healing_potion") == 2 and is_equal_approx(health().current, low + 40.0), "Q heilt: %s auf %s" % [low, health().current])
	# Tod: Am Rückkehrpunkt ist beides noch da.
	health().apply_damage(10000.0)
	await wait(420)
	refresh()
	ok(is_instance_valid(player) and not health().is_dead and count("healing_potion") == 2 and upgrades().get_level(item("katana")) == 1, "nach einem Tod: zwei Tränke, Katana +1")
	# Abbruch: Alles ist wie vor der Reise.
	GameState.leave_level()
	await enter_capsule()
	ok(count("healing_potion") == 3 and upgrades().get_level(item("katana")) == 1 and upgrades().get_level(item("shuriken")) == 1, "Reise abgebrochen: wieder drei Tränke, alle Stufen da")


# --- Testkammer --------------------------------------------------------------------------------------------------
func practice() -> void:
	print("--- Kapselraum der Testkammer")
	var room := find("CapsulePractice") as Node2D
	await jump(room.global_position + Vector2(160, 130))
	EventBus.loot_granted.emit(item("coin"), 90, player.global_position, player)
	EventBus.loot_granted.emit(item("bronze"), 10, player.global_position, player)
	EventBus.loot_granted.emit(item("shuriken"), 10, player.global_position, player)
	await wait(5)
	await walk(room.global_position + Vector2(56, 146), "zur Werkbank")
	var lines := await chat()
	await wait(10)
	ok(lines.size() == 3 and is_open("WorkbenchWindow"), "Tuch weg, Zettel, Fenster")
	await tap("interact")
	ok(upgrades().get_level(item("shuriken")) == 1, "Shuriken geschärft")
	await tap("pause")
	await wait(5)
	await walk(room.global_position + Vector2(108, 72), "zum Händler")
	lines = await chat()
	await wait(10)
	var trader := find("CapsuleTrader") as ShopKeeper
	ok(lines.size() == 4 and is_open("ShopWindow") and trader.get_offers().size() == 8, "Laden offen, alle %d Angebote" % trader.get_offers().size())
	await tap("interact")
	ok(trader.get_offers().size() == 7, "etwas Einmaliges gekauft")
	await tap("pause")
	await wait(5)
	ok(count("healing_potion") == 1, "ein Trank ist geschenkt")
	health().apply_damage(50.0)
	var low := health().current
	await tap("use_potion")
	await wait(60)
	ok(is_equal_approx(health().current, low + 40.0), "Q heilt auch hier: %s auf %s" % [low, health().current])
