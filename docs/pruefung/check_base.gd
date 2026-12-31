extends Node
## Gemeinsames für die Prüfskripte: warten, Tasten drücken, gehen, Ergebnis zählen.
## Läuft als Autoload in einer Kopie des Repos, siehe pruefen.sh. Kein Teil des Spiels.

var level: Node
var player: CharacterBody2D
var fails := 0
## Weicht walk() Gegnern aus, die im Weg stehen, wie es ein Mensch täte (L2a)?
var avoid_enemies := false
var _start := 0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_begin.call_deferred()


func _begin() -> void:
	await wait(60)
	_start = Engine.get_physics_frames()
	refresh()
	# Angabe admin: der ganze Ablauf im Admin-Modus (27.12.2026) - es darf nichts hängen bleiben.
	if OS.get_cmdline_user_args().has("admin"):
		EventBus.admin_mode_requested.emit(1)
	await run()
	print("FEHLER GESAMT ", fails)
	get_tree().quit()


## Der Ablauf - überschreibt jedes Prüfskript.
func run() -> void:
	pass


## Level und Figur neu holen - nach einem Tod oder Levelwechsel nötig.
func refresh() -> void:
	level = get_tree().current_scene
	player = get_tree().get_first_node_in_group("players") as CharacterBody2D


func seconds() -> float:
	return (Engine.get_physics_frames() - _start) / 60.0


func ok(good: bool, text: String) -> void:
	if not good:
		fails += 1
	print("%5.1f s  %s%s" % [seconds(), "" if good else "FEHLER  ", text])


func wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


## Der erste Knoten dieses Namens im Level, auch aus eingesetzten Szenen.
func find(node_name: String) -> Node:
	var found := level.find_children(node_name, "", true, false)
	return found[0] if found.size() > 0 else null


func argument(key: String) -> String:
	for text in OS.get_cmdline_user_args():
		if text.begins_with(key + "="):
			return text.trim_prefix(key + "=")
	return ""


## Eine Taste kurz drücken, wie ein Mensch.
func tap(action: String) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
		await wait(3)


## Richtungstasten halten; ZERO lässt los.
func steer(direction: Vector2) -> void:
	for pair: Array in [["move_right", direction.x], ["move_left", -direction.x], ["move_down", direction.y], ["move_up", -direction.y]]:
		if pair[1] > 0.01:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])


## Kurz in eine Richtung drehen.
func face(direction: Vector2) -> void:
	steer(direction.normalized())
	await wait(2)
	steer(Vector2.ZERO)
	await wait(3)


## Zu Fuß auf dem Weg der Navigation nach goal. Leute kennt die Navigation nicht: Steht jemand im
## Weg, geht die Figur wie ein Mensch um ihn herum (L4b). Liefert, ob sie ankam.
func walk(goal: Vector2, text: String, near := 4.0, sprint := false, limit := 45.0) -> bool:
	var frames := 0
	var stuck := 0
	var stuck_at := ""
	var last := player.global_position
	var way := PackedVector2Array()
	var index := 0
	var around := 0
	var side := 1.0
	# Wer einem Gegner nur ausweicht, bleibt leicht zwischen ihm und dem Ufer hängen. Kommt er kurz
	# nicht voran, läuft er wie ein Mensch erst ein Stück ins Freie: Der Gegner kommt nach, der Weg ist frei.
	var shortest := INF
	var waited := 0
	var free_spot := Vector2.ZERO
	var running := 0
	if sprint:
		Input.action_press("sprint")
	while frames < limit * 60.0 and is_instance_valid(player):
		var here := player.global_position
		if here.distance_to(goal) <= near:
			break
		if frames % 20 == 0:
			way = NavigationServer2D.map_get_path(player.get_world_2d().navigation_map, here, goal, true)
			index = 1
			var left := _length(way)
			waited = 0 if left < shortest - 4.0 else waited + 1
			shortest = minf(shortest, left)
			if avoid_enemies and waited >= 2 and running <= 0:
				free_spot = _free_spot(here, goal)
				running = 36
				waited = 0
				shortest = INF
		while index < way.size() - 1 and here.distance_to(way[index]) < 3.0:
			index += 1
		var aim := way[mini(index, way.size() - 1)] if way.size() > 0 else goal
		if way.size() > 0 and way[way.size() - 1].distance_to(here) < 2.5:
			aim = goal
		var direction := (aim - here).normalized()
		if around > 0:
			direction = direction.orthogonal() * side
			around -= 1
		if running > 0 and here.distance_to(free_spot) > 5.0:
			direction = (free_spot - here).normalized()
		elif avoid_enemies and around <= 0:
			direction = _dodge(here, direction)
		running -= 1
		steer(direction)
		await wait(1)
		frames += 1
		var hit := player.get_last_slide_collision() if is_instance_valid(player) else null
		if hit != null and hit.get_collider() is Npc and around <= 0:
			around = 14
			side = 1.0 if (aim - here).orthogonal().dot(here - (hit.get_collider() as Node2D).global_position) >= 0.0 else -1.0
		if frames % 60 == 0:
			if player.global_position.distance_to(last) < 4.0:
				stuck += 1
				stuck_at = " bei %s" % str(last.round())
			last = player.global_position
	steer(Vector2.ZERO)
	Input.action_release("sprint")
	var there := is_instance_valid(player) and player.global_position.distance_to(goal) <= near + 0.5
	ok(there and stuck == 0, "%s: %s nach %.1f s, hängen geblieben %d s%s" % [text, "angekommen" if there else "NICHT angekommen", frames / 60.0, stuck, stuck_at])
	return there


func _length(way: PackedVector2Array) -> float:
	var sum := 0.0
	for index in range(1, way.size()):
		sum += way[index].distance_to(way[index - 1])
	return sum


# Ein begehbarer Fleck, bis 64 Pixel weg: weit von den Gegnern, nicht an ihnen vorbei, eher Richtung Ziel.
func _free_spot(here: Vector2, goal: Vector2) -> Vector2:
	var map := player.get_world_2d().navigation_map
	var best := here
	var best_score := -INF
	for step in 48:
		var reach: float = [64.0, 42.0, 24.0][step % 3]
		var spot := here + Vector2.from_angle(floorf(step / 3.0) * TAU / 16.0) * reach
		if NavigationServer2D.map_get_closest_point(map, spot).distance_to(spot) > 3.0:
			continue
		if player.test_move(player.global_transform, (spot - here).normalized() * 10.0):
			continue
		var score := -0.5 * spot.distance_to(goal)
		for node in get_tree().get_nodes_in_group("enemies"):
			var at := (node as Node2D).global_position
			if at.distance_to(here) > 120.0 or node.get("is_dead") == true:
				continue
			score += minf(spot.distance_to(at), 80.0)
			if Geometry2D.get_closest_point_to_segment(at, here, spot).distance_to(at) < 14.0:
				score -= 100.0
		if score > best_score:
			best_score = score
			best = spot
	return best


# Die Richtung, in die ein Mensch liefe: möglichst zum Ziel, aber um Gegner herum und nicht
# gegen eine Wand oder ins Wasser.
func _dodge(here: Vector2, wish: Vector2) -> Vector2:
	var close: Array[Vector2] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		var at := (node as Node2D).global_position
		if at.distance_to(here) < 48.0 and node.get("is_dead") != true:
			close.append(at)
	if close.is_empty():
		return wish
	var best := wish
	var best_score := -INF
	for step in 16:
		var direction := Vector2.from_angle(step * TAU / 16.0)
		var score := direction.dot(wish)
		for at in close:
			score -= 2.2 * maxf(0.0, 1.0 - (here + direction * 14.0).distance_to(at) / 34.0)
		if player.test_move(player.global_transform, direction * 10.0):
			score -= 2.0
		if score > best_score:
			best_score = score
			best = direction
	return best


## Die Figur versetzen und warten, bis die Überblendung vorbei ist.
func jump(to: Vector2) -> void:
	EventBus.teleport_requested.emit(1, to)
	await wait(70)


## E drücken und das Gespräch zu Ende führen (L3a). choices: die Antworten der Reihe nach, von
## 1 an; fehlt eine, nimmt es die erste. Liefert die Namen der gezeigten Zeilen.
func chat(choices: Array[int] = []) -> Array[StringName]:
	await tap("interact")
	await wait(6)
	return await finish_talk(choices)


## Ein offenes Gespräch mit diesen Antworten zu Ende führen (L3a).
func finish_talk(choices: Array[int] = []) -> Array[StringName]:
	var window := find("DialogWindow")
	var shown: Array[StringName] = []
	var used := 0
	for i in 80:
		if window == null or not bool(window.call("is_open")):
			return shown
		var line := window.get("_line") as DialogLine
		if line != null and (shown.is_empty() or shown[-1] != line.id):
			shown.append(line.id)
		if line != null and line.has_choices() and not bool(window.get("_typing")):
			var number := choices[used] if used < choices.size() else 1
			used += 1
			await tap("dialog_choice_%d" % number)
		else:
			await tap("dialog_next")
		await wait(5)
	ok(false, "Dialogfenster bleibt offen")
	return shown


## Mit der Maus auf einen Punkt der Welt zielen (L3a).
func aim(point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = get_viewport().get_final_transform() * (get_viewport().get_canvas_transform() * point)
	# Ohne Bildschirm liest Godot den Ort der Maus aus global_position, mit Bildschirm vom System.
	event.global_position = event.position
	Input.warp_mouse(event.position)
	event.relative = Vector2(40, 0)
	event.screen_relative = Vector2(40, 0)
	Input.parse_input_event(event)
	await wait(3)


## Auf einen Punkt der Welt zielen und einmal zuschlagen (L3a).
func strike(point: Vector2) -> void:
	await aim(point)
	Input.action_press("attack_primary")
	await wait(3)
	Input.action_release("attack_primary")
	await wait(24)


## Alles aufheben, was höchstens radius Pixel um around am Boden liegt (L3b). Beute springt
## zufällig zur Seite; wer nur zum Fass läuft, verfehlt sie manchmal.
func gather(around: Vector2, radius := 40.0) -> void:
	for node in level.find_children("*", "Pickup", true, false):
		if not is_instance_valid(node):
			# Inzwischen weg, etwa in den Fängen der Möwe (L2a).
			continue
		var pickup := node as Pickup
		if pickup == null or pickup.is_queued_for_deletion() or pickup.global_position.distance_to(around) > radius:
			continue
		var spot := pickup.global_position
		for step in 90:
			if not is_instance_valid(pickup) or pickup.is_queued_for_deletion() or player.global_position.distance_to(spot) < 2.0:
				break
			steer((spot - player.global_position).normalized())
			await wait(1)
		steer(Vector2.ZERO)
		await wait(4)


## Ein offenes Gespräch bis zum Ende weiterdrücken.
func close_talk() -> void:
	var window := find("DialogWindow")
	for i in 20:
		if window == null or not window.call("is_open"):
			return
		await tap("dialog_next")
		await wait(8)
	ok(false, "Dialogfenster bleibt offen")


func count(item: String) -> int:
	return int(player.get_node("Inventory").call("count", load("res://data/items/%s.tres" % item)))
