extends "res://docs/pruefung/check_base.gd"
## Tipps des Bären (L1d): passt jeder Text ins Fenster, und welcher Tipp ist in jedem
## Stand der Missionen der wichtigste? Zeigt auch Sprechblase und Taste E mit echten
## Tasten. Szene: levels/stone_age/stone_age.tscn

const MAX_LINES := 3

var _guide: Node
var _given := {}


func run() -> void:
	_guide = find("HintGuide")
	EventBus.hint_given.connect(func(_id: int, _source: int, text: String, direction: Vector2) -> void: _given = {"text": text, "direction": direction})
	await _check_texts()
	await jump(Vector2(400, 520))
	await _check_bear()
	await _check_missions()
	await _check_night()


# Jeder Text aller Listen mit der längsten Richtung.
func _check_texts() -> void:
	var settings := load("res://data/hints/hints.tres") as HintSettings
	var label := find("DialogWindow").get_node("Root/Box/Text") as Label
	var words := ""
	for direction in settings.directions:
		if (settings.far_text % direction).length() > words.length():
			words = settings.far_text % direction
	var texts := {"anderer Raum": settings.other_room_text}
	for file in DirAccess.get_files_at(settings.folder):
		var list := load(settings.folder.path_join(file)) as HintList
		ok(list.check().is_empty(), "%s: %d Tipps, Fehler %s" % [file, list.hints.size(), list.check()])
		for hint in list.hints:
			texts["%s %s" % [file, hint.id]] = hint.text
	for key: String in texts:
		label.text = String(texts[key]).replace(HintData.DIRECTION, words)
		await wait(1)
		if label.get_line_count() > MAX_LINES:
			ok(false, "%s braucht %d Zeilen" % [key, label.get_line_count()])
	ok(true, "%d Texte gemessen" % texts.size())


# Begrüßung, Sprechblase nach der Ruhezeit, E neben ihm.
func _check_bear() -> void:
	EventBus.companion_join_requested.emit(1, &"bear", player.global_position + Vector2(40, 30))
	await wait(150)
	await close_talk()
	var bear := get_tree().get_first_node_in_group("companions") as Node2D
	var bubble := bear.get_node("HintGiver/TalkBubble") as CanvasItem
	var frames := 0
	while not bubble.visible and frames < 1800:
		await wait(1)
		frames += 1
	ok(bubble.visible, "Sprechblase nach %.1f s" % (frames / 60.0))
	await tap("interact")
	await wait(4)
	ok(bool(find("DialogWindow").call("is_open")) and not _given.is_empty(), "E neben ihm: \"%s\"" % _given.get("text", ""))
	await close_talk()
	await wait(5)
	ok(not bubble.visible, "Sprechblase weg")


func _check_missions() -> void:
	var bag := player.get_node("Inventory") as Inventory
	await _expect(&"fetch_water", "am Anfang")
	bag.add(load("res://data/items/water.tres"), 1)
	await _expect(&"fill_coolant", "mit Wasser")
	bag.remove(load("res://data/items/water.tres"), 1)
	EventBus.mission_event.emit(&"coolant_water", 1)
	await _expect(&"berries", "Kühlsystem voll")
	bag.add(load("res://data/items/berries.tres"), 5)
	await _expect(&"honey", "genug Beeren")
	bag.add(load("res://data/items/honey.tres"), 1)
	await _expect(&"cave", "Proviant da")
	EventBus.mission_event.emit(&"cave_entered", 1)
	await _expect(&"oak", "Höhle betreten")
	EventBus.mission_event.emit(&"cave_riddle_solved", 1)
	await _expect(&"return", "Eiche gelöst")
	EventBus.mission_event.emit(&"companion_at_capsule", 1)
	await _expect(&"board", "alles bereit")


func _check_night() -> void:
	for i in 3:
		find("DayNightClock").call("skip_to_next_phase")
		await wait(10)
	await _expect(&"werewolf", "nachts")
	EventBus.flag_requested.emit(&"werewolf_curse_broken")
	await _expect(&"board", "Fluch gebrochen")


# Der wichtigste Tipp, und zeigt er zu einem Ding, das es dort gibt?
func _expect(id: StringName, text: String) -> void:
	await wait(20)
	var hints: Array = _guide.call("valid_hints", player)
	var first: StringName = (hints[0] as HintData).id if hints.size() > 0 else &""
	_given = {}
	_guide.set("_round", {})
	EventBus.hint_requested.emit(1, 0)
	ok(first == id, "%s: %s - \"%s\"" % [text, first, _given.get("text", "")])
