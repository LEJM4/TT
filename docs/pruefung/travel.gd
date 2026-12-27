extends "res://docs/pruefung/check_base.gd"
## Reisen und Speichern: vom Hauptmenü in die Steinzeit, ein Busch wird geerntet, neu
## laden, die Eiche wecken, zurück ins Menü. Prüft auch die Auflösung (SharpView).
## Szene: levels/boot/boot.tscn


func run() -> void:
	ok(_mode() == "480x270", "Hauptmenü: %s" % _mode())
	SaveManager.open_slot(1)
	GameState.new_game()
	GameState.unlock_all()
	SceneManager.travel_to_level("stone_age")
	await _arrive()
	ok(_scene() == "stone_age" and _mode() == "volle Auflösung", "%s: %s" % [_scene(), _mode()])
	player.global_position = (find("BerryBushA") as Node2D).global_position + Vector2(0, 14)
	await wait(15)
	await tap("interact")
	await wait(30)
	ok(_picture("BerryBushA") == "bush.png", "Busch A leer")
	ok(_picture("BerryBushB") == "bush_berries_red.png", "Busch B voll")
	SaveManager.save("Prüfung")
	await wait(5)
	SceneManager.reload_level("Prüfung")
	await _arrive()
	ok(_picture("BerryBushA") == "bush.png", "nach dem Laden: Busch A leer")
	EventBus.mission_event.emit(&"cave_entered", 1)
	await wait(5)
	player.global_position = (find("GreatOak") as Node2D).global_position + Vector2(0, 14)
	await wait(20)
	await tap("interact")
	await wait(200)
	ok(get_tree().get_nodes_in_group("companions").size() == 1, "Eiche erwacht, der Bär ist da")
	SceneManager.go_to_menu()
	await _arrive()
	ok(_scene() == "boot" and _mode() == "480x270", "%s: %s" % [_scene(), _mode()])


func _arrive() -> void:
	await wait(150)
	refresh()


func _mode() -> String:
	return "volle Auflösung" if get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS else "480x270"


func _scene() -> String:
	return get_tree().current_scene.scene_file_path.get_file().get_basename() if get_tree().current_scene != null else ""


func _picture(bush: String) -> String:
	return (find(bush).get_node("PropView") as Sprite2D).texture.resource_path.get_file()
