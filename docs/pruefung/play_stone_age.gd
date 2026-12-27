extends "res://docs/pruefung/check_base.gd"
## Spielt die Steinzeit einmal mit echten Tasten durch: Dash, Beeren, Honig, Wasser,
## Höhle, Eiche, Bär, einsteigen. Szene: levels/stone_age/stone_age.tscn

var _deaths := 0
var _hits := []
var _jumps := 0
var _far := 0.0
var _last := Vector2.ZERO
var _bear: Node2D


# Achtet darauf, ob der Bär zu Fuß mitkommt oder springen muss.
func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_bear) or not is_instance_valid(player):
		return
	if _bear.global_position.distance_to(_last) > 12.0:
		_jumps += 1
	_last = _bear.global_position
	_far = maxf(_far, _bear.global_position.distance_to(player.global_position))


func run() -> void:
	# Seit L2a läuft die Figur um Tiere herum, wie ein Mensch - stur geradeaus starb sie manchmal am Wildschwein.
	avoid_enemies = true
	find("DayNightClock").call("skip_to_next_phase")
	player.get_node("Health").connect("damaged", _on_damaged)
	await walk(Vector2(480, 542), "zur Schriftrolle")
	await tap("interact")
	await wait(20)
	ok(GameState.is_unlocked(&"dash"), "Dash frei")
	for bush: String in ["BerryBushB", "BerryBushA", "BerryBushC", "BerryBushD"]:
		await walk(_place(bush) + Vector2(0, 13), "zu " + bush)
		await tap("interact")
		await wait(40)
	ok(count("berries") >= 5, "Beeren: %d" % count("berries"))
	await walk(_place("Beehive") + Vector2(0, 14), "zum Bienenstock")
	await tap("interact")
	await wait(30)
	ok(count("honey") >= 1, "Honig: %d" % count("honey"))
	await walk(Vector2(655, 792), "vor den Bienen zum See", 5.0, true)
	await tap("interact")
	await wait(40)
	ok(count("water") >= 1, "Wasser: %d" % count("water"))
	await walk(Vector2(524, 497), "zum Kühlsystem")
	await tap("interact")
	await wait(40)
	ok(count("water") == 0, "Wasser eingefüllt")
	await walk(Vector2(144, 852), "zur Höhle")
	await _through(Vector2.UP)
	ok(player.global_position.y > 2000.0, "in der Höhle")
	for cave_sign: String in ["CaveSign1", "CaveSign2", "CaveSign3"]:
		await walk(_place(cave_sign) + Vector2(0, 19), "zu " + cave_sign)
		await tap("interact")
		await wait(30)
		await close_talk()
	await walk(_place("CaveExit") + Vector2(0, -28), "zum Ausgang")
	await _through(Vector2.DOWN)
	ok(player.global_position.y < 1000.0, "wieder draußen")
	await walk(_place("GreatOak") + Vector2(0, 11), "zur Eiche", 3.0)
	await face(Vector2.UP)
	await tap("interact")
	await wait(260)
	var bears := get_tree().get_nodes_in_group("companions")
	ok(bears.size() == 1, "der Bär ist da")
	await close_talk()
	if bears.size() > 0:
		_last = (bears[0] as Node2D).global_position
		_bear = bears[0] as Node2D
	# Oben herum: Sie weicht nicht aus, und links der Kapsel steht das Wildschwein.
	await walk(Vector2(430, 330), "mit dem Bären am Wildschwein vorbei")
	await walk(Vector2(456, 498), "zur Zeitkapsel")
	_bear = null
	if _deaths > 0:
		ok(false, "die Figur ist gestorben - sie weicht hier nicht aus, noch einmal starten")
		return
	await wait(90)
	ok(_jumps == 0, "der Bär kam zu Fuß mit: Sprünge %d, größter Abstand %.0f" % [_jumps, _far])
	ok(find("MissionTracker").call("are_required_done"), "Pflichtmissionen erfüllt, Treffer %s" % str(_hits))
	await tap("interact")
	await wait(60)
	await tap("dialog_next")
	await wait(40)
	await tap("dialog_choice_1")
	await wait(60)
	for i in 3:
		await tap("dialog_next")
		await wait(50)
	await wait(200)
	ok(get_tree().current_scene != null and get_tree().current_scene.scene_file_path.contains("time_capsule"), "eingestiegen")


# Wo und wann die Figur getroffen wurde.
func _on_damaged(amount: float) -> void:
	_hits.append("%.0f nach %.0f s bei %s" % [amount, seconds(), player.global_position.round()])
	if float(player.get_node("Health").get("current")) <= 0.0:
		_deaths += 1
		print("  gestorben, Treffer ", _hits)


func _place(node_name: String) -> Vector2:
	return (find(node_name) as Node2D).global_position


# Durch einen Durchgang gehen und die Überblendung abwarten.
func _through(direction: Vector2) -> void:
	steer(direction)
	await wait(40)
	steer(Vector2.ZERO)
	await wait(60)
