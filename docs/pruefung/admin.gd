extends "res://docs/pruefung/check_base.gd"
## Admin-Modus und Admin-Fenster (27.12.2026): Tasten P, O und T; schneller, gleiten, kein Schaden,
## nicht in den Abgrund, nicht aus der Karte; jeder Ort jedes Levels, jede Pflichtmission auf der
## Stelle, Sprünge zwischen den Leveln, Zeitkapsel.
## Angabe: level=antiquity - nur dieses Level. Ohne: alle vier und die Testkammer.
## Szene: levels/stone_age/stone_age.tscn

const LEVELS: Array[String] = ["stone_age", "antiquity", "middle_ages", "industrial_age", "test_chamber"]
const NORMAL_SPEED := 80.0

var _window: AdminWindow
var _seen: Array[String] = []


func run() -> void:
	await wait(120)
	await finish_talk()
	if argument("level") == "":
		await _keys_and_body()
	for level_id in LEVELS:
		if argument("level") != "" and argument("level") != level_id:
			continue
		await _one_level(level_id)
	if argument("level") == "":
		await _capsule()


func refresh() -> void:
	super()
	_window = find("AdminWindow") as AdminWindow if level != null else null


# --- Tasten und Figur ---------------------------------------------------------------------------------

func _keys_and_body() -> void:
	ok(_window != null and player.has_node("AdminMode"), "Fenster und Baustein sind da")
	var mode := player.get_node("AdminMode") as AdminMode
	var health := player.get_node("Health") as Health
	var hurtbox := player.get_node("Hurtbox") as Hurtbox
	var energy := player.get_node("Energy") as Supply
	var badge := _window.get_node("Badge") as Label
	ok(not mode.is_on() and not badge.visible, "am Anfang aus")
	var normal_mask := player.collision_mask
	var slow := await _speed_over(Vector2(480, 520), Vector2.RIGHT)
	await _key(KEY_P)
	ok(mode.is_on() and mode.is_gliding() and badge.visible and badge.text == "ADMIN", "P schaltet ein, im Bild steht %s" % badge.text)
	var fast := await _speed_over(Vector2(480, 520), Vector2.RIGHT)
	ok(absf(slow - NORMAL_SPEED) < 3.0 and absf(fast - NORMAL_SPEED * 2.5) < 6.0, "Tempo %.0f, mit Admin %.0f" % [slow, fast])
	var life := health.current
	ok(not hurtbox.receive_hit(40.0) and health.current == life, "ein Treffer mit 40 kostet nichts")
	ok(not health.is_invulnerable(), "und die Figur blinkt nicht")
	energy.spend(60.0)
	await wait(3)
	ok(energy.current == energy.get_maximum(), "Energie ist gleich wieder voll")
	# Quer durch alles: vom Rand der Lichtung einmal durch den Wald und zurück.
	var room := find("Clearing") as Room
	player.global_position = Vector2(480, 480)
	for direction: Vector2 in [Vector2.UP, Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT]:
		steer(direction)
		Input.action_press("sprint")
		await wait(240)
		var here := player.global_position
		ok(room.contains(here), "4 s nach %s gesprintet: am Rand der Karte bei %s" % [direction, here.round()])
	steer(Vector2.ZERO)
	Input.action_release("sprint")
	# Mitten in einem Baum ausschalten.
	var tree := find("GreatOak") as Node2D
	player.global_position = tree.global_position + Vector2(0, -4)
	await wait(5)
	await _key(KEY_P)
	await wait(5)
	ok(not mode.is_on() and player.collision_mask == normal_mask and not badge.visible, "P schaltet aus")
	ok(not _is_stuck(), "in der Eiche ausgeschaltet: steht frei bei %s" % player.global_position.round())
	ok((player.get("stats") as MovementStats).walk_speed == NORMAL_SPEED, "wieder normales Tempo")
	ok(hurtbox.receive_hit(10.0), "wieder verwundbar")
	health.reset()
	# Zeitraffer
	Input.action_press("debug_time_lapse")
	await wait(4)
	var clock := find("DayNightClock")
	ok(Engine.time_scale == 4.0 and Engine.physics_ticks_per_second == 240 and badge.text == "x4", "T gehalten: vierfach, im Bild %s" % badge.text)
	ok(clock != null and is_equal_approx(player.get_physics_process_delta_time(), 1.0 / 60.0), "ein Schritt ist so lang wie sonst: %.4f s" % player.get_physics_process_delta_time())
	Input.action_release("debug_time_lapse")
	await wait(4)
	ok(Engine.time_scale == 1.0 and Engine.physics_ticks_per_second == 60 and not badge.visible, "losgelassen: normal")
	# Fenster auf und zu, mit offenem Gespräch bleibt es zu
	await _key(KEY_O)
	ok(_window.is_open(), "O öffnet das Fenster")
	await _key(KEY_O)
	ok(not _window.is_open(), "O schließt es")
	await tap("inventory")
	await _key(KEY_O)
	ok(not _window.is_open(), "über dem Inventar öffnet es sich nicht")
	await tap("inventory")
	# Der Modus übersteht Neuladen und Tod.
	await _key(KEY_P)
	SceneManager.reload_level("Prüfung")
	await _arrive()
	mode = player.get_node("AdminMode") as AdminMode
	ok(mode.is_on() and mode.is_gliding() and (_window.get_node("Badge") as Label).visible, "nach dem Neuladen noch an")
	await _key(KEY_P)
	ok(not mode.is_on() and player.collision_mask == normal_mask, "und lässt sich ausschalten")


# --- Ein Level ----------------------------------------------------------------------------------------

func _one_level(level_id: String) -> void:
	print("======== ", level_id)
	await _open()
	var button := _button(_window.get_node("Root/Window/Interior/Rows/Columns/Levels/List"), _title(level_id))
	if button == null:
		ok(false, "%s steht nicht im Fenster" % level_id)
		return
	button.pressed.emit()
	await _arrive()
	ok(GameState.current_level == level_id, "gesprungen nach %s" % GameState.current_level)
	await _wait_for_calm()
	var index := LEVELS.find(level_id)
	if level_id != "test_chamber":
		var done: Array = (GameState.active() as Dictionary).get("completed", [])
		ok(done == LEVELS.slice(0, index), "davor geschafft: %s, frei: %s" % [str(done), ", ".join(GameState.get_unlock_titles(true))])
		ok(index == 0 or get_tree().get_nodes_in_group("companions").size() == 1, "der Bär ist dabei" if index > 0 else "noch allein")
	await _every_place(level_id)
	if level_id != "test_chamber":
		await _every_duty(level_id)


func _every_place(level_id: String) -> void:
	await _open()
	var titles: Array[String] = []
	for child in _window.get_node("Root/Window/Interior/Rows/Columns/Places/Scroll/List").get_children():
		titles.append((child as Button).text)
	_window.close()
	print("        Orte: ", ", ".join(titles))
	var rooms := get_tree().get_nodes_in_group("rooms").size()
	ok(titles.size() >= rooms - 2, "%d von %d Räumen stehen da" % [titles.size(), rooms])
	for title in titles:
		await _open()
		var button := _button(_window.get_node("Root/Window/Interior/Rows/Columns/Places/Scroll/List"), title)
		button.pressed.emit()
		await wait(75)
		await _wait_for_calm()
		var room := _room_of(player.global_position)
		ok(room != null and room.get_display_name() == title and not _is_stuck(), "%s: %s bei %s%s" % [level_id, title, player.global_position.round(), ", steckt fest" if _is_stuck() else ""])


func _every_duty(level_id: String) -> void:
	await _open()
	_button(_window.get_node("Root/Window/Interior/Rows/Columns/Places/Scroll/List"), _window.get_node("Root/Window/Interior/Rows/Columns/Places/Scroll/List").get_child(0).get("text")).pressed.emit()
	await wait(75)
	await _wait_for_calm()
	await _key(KEY_P)
	var last_spot := Vector2.INF
	for step in 14:
		await _open()
		var duty: Dictionary = _window.call("_next_duty")
		if duty.is_empty():
			ok(not (_window.get_node("Root/Window/Interior/Rows/Columns/Help/Finish") as Button).visible or (_window.get_node("Root/Window/Interior/Rows/Columns/Help/Finish") as Button).disabled, "alles erfüllt: %s" % (_window.get_node("Root/Window/Interior/Rows/Columns/Help/Task") as Label).text)
			_window.close()
			break
		var title := String(duty["title"])
		var before := player.global_position
		(_window.get_node("Root/Window/Interior/Rows/Columns/Help/Goal") as Button).pressed.emit()
		await wait(75)
		if before.distance_to(player.global_position) < 0.5 and before.distance_to(last_spot) > 0.5:
			ok(false, "%s: kein Ziel bekannt" % title)
		last_spot = player.global_position
		var spot := player.global_position.round()
		await _wait_for_calm()
		await _open()
		(_window.get_node("Root/Window/Interior/Rows/Columns/Help/Finish") as Button).pressed.emit()
		await wait(10)
		_window.close()
		var state: Dictionary = GameState.get_mission_state(level_id, String(duty["id"]))
		ok(state.get("state", "") == "done", "%s: Ziel bei %s (%d Pixel weit), dann %s" % [title, spot, roundi(before.distance_to(spot)), "erfüllt" if state.get("state", "") == "done" else "NICHT erfüllt"])
		await wait(60)
		await _wait_for_calm()
	await _key(KEY_P)
	var tracker := find("MissionTracker") as MissionTracker
	ok(tracker.are_required_done(), "die Zeitkapsel ist bereit")


func _capsule() -> void:
	print("======== Zeitkapsel")
	await _open()
	_button(_window.get_node("Root/Window/Interior/Rows/Columns/Levels/List"), "Antike").pressed.emit()
	await _arrive()
	await _wait_for_calm()
	await _open()
	(_window.get_node("Root/Window/Interior/Rows/Columns/Help/Give") as Button).pressed.emit()
	await wait(30)
	var inventory := player.get_node("Inventory") as Inventory
	ok(inventory.count(load("res://data/items/coin.tres")) >= 60 and inventory.count(load("res://data/items/katana.tres")) >= 1, "Test-Sachen im Inventar: %d Münzen" % inventory.count(load("res://data/items/coin.tres")))
	await _open()
	(_window.get_node("Root/Window/Interior/Rows/Columns/Levels/Complete") as Button).pressed.emit()
	await _arrive()
	ok(level.scene_file_path.ends_with("time_capsule.tscn"), "Level abschließen führt in die Zeitkapsel")
	ok((find("Workbench") as Node) != null, "Werkbank und Händler sind da: Antike %s" % ("geschafft" if GameState.is_level_completed("antiquity") else "offen"))
	await _open()
	ok((_window.get_node("Root/Window/Interior/Rows/Columns/Levels/Complete") as Button).disabled, "in der Kapsel gibt es nichts abzuschließen")
	_window.close()


# --- Helfer -------------------------------------------------------------------------------------------

func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		await wait(3)


func _open() -> void:
	if not _window.is_open():
		await _key(KEY_O)
	if not _window.is_open():
		ok(false, "das Fenster geht nicht auf (offene Menüs: %s)" % str(_window.get("_open_menus")))
		_window.open()
	await wait(2)


# Läuft gerade ein Gespräch oder eine Szene? Weiterklicken, bis die Figur frei ist.
func _wait_for_calm() -> void:
	for i in 60:
		await finish_talk()
		if int(_window.get("_open_menus")) == 0:
			await wait(20)
			if int(_window.get("_open_menus")) == 0:
				return
		await wait(20)
	ok(false, "ein Fenster oder eine Szene hört nicht auf")


func _arrive() -> void:
	for i in 40:
		await wait(10)
		if not SceneManager.is_changing():
			break
	await wait(110)
	refresh()


func _speed_over(from: Vector2, direction: Vector2) -> float:
	player.global_position = from
	player.velocity = Vector2.ZERO
	steer(direction)
	await wait(40)
	var speed := player.velocity.length()
	steer(Vector2.ZERO)
	await wait(30)
	return speed


func _is_stuck() -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = (player.get_node("CollisionShape2D") as CollisionShape2D).shape
	query.transform = Transform2D(0.0, player.global_position)
	query.collision_mask = 133
	query.exclude = [player.get_rid()]
	for hit in player.get_world_2d().direct_space_state.intersect_shape(query, 8):
		if not (hit["collider"] as Node).is_in_group("enemies"):
			return true
	return false


func _room_of(point: Vector2) -> Room:
	for node in get_tree().get_nodes_in_group("rooms"):
		if (node as Room).contains(point):
			return node as Room
	return null


func _title(level_id: String) -> String:
	return SceneManager.travel.find(level_id).title


func _button(holder: Node, text: String) -> Button:
	for child in holder.get_children():
		if child is Button and (child as Button).text == text:
			return child as Button
	return null
