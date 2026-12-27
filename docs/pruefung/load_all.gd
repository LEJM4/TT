extends Node
## Lädt jede Datei des Projekts, baut jede Szene einmal auf und meldet Skripte mit Fehlern.

var _count := 0
var _bad := 0


func _ready() -> void:
	_scan("res://")
	print("GELADEN %d  FEHLER %d" % [_count, _bad])
	get_tree().quit()


func _scan(dir: String) -> void:
	for sub in DirAccess.get_directories_at(dir):
		if not sub.begins_with(".") and sub not in ["docs", "tools", "_proto"]:
			_scan(dir.path_join(sub))
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() not in ["gd", "tscn", "tres"]:
			continue
		var path := dir.path_join(file)
		var res := load(path)
		_count += 1
		var node: Node = (res as PackedScene).instantiate() if res is PackedScene else null
		# Ein Skript mit Fehlern lädt Godot trotzdem - es lässt sich nur nicht benutzen (L2a).
		var broken := res is GDScript and not (res as GDScript).can_instantiate()
		if res == null or broken or (res is PackedScene and node == null):
			_bad += 1
			print("LEER ", path)
		if node != null:
			node.free()
