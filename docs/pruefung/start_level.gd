extends Node
## Lässt eine Szene sechs Sekunden laufen; Fehler und Warnungen stehen in der Ausgabe.


func _ready() -> void:
	for i in 360:
		await get_tree().physics_frame
	var full := get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	print("GESTARTET %s  volle Auflösung %s  Figuren %d" % [get_tree().current_scene.scene_file_path, full, get_tree().get_nodes_in_group("players").size()])
	get_tree().quit()
