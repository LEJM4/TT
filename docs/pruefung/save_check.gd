extends Node
## Speichert der Editor jede Szene so, wie sie ist? Prüft jede .tscn, ohne etwas zu schreiben.
##
## Der Editor verwirft beim Speichern still, was eine Szene an den inneren Knoten einer
## instanzierten Szene ändert - außer der Knoten ist dort mit "Bearbeitbare Kinder"
## freigegeben ([editable path=...]). Beim Spielen fällt das nicht auf, erst nach dem
## nächsten Speichern. Das Skript öffnet jede Szene wie der Editor, packt sie wie beim
## Speichern und vergleicht dann Knoten für Knoten alle Werte.
##   bash docs/pruefung/pruefen.sh speichern

var _found := 0
var _scenes := 0


func _ready() -> void:
	await get_tree().process_frame
	_scan("res://")
	print("SPEICHERN %d Szenen, %d Werte gingen verloren" % [_scenes, _found])
	print("FEHLER GESAMT %d" % _found)
	get_tree().quit()


func _scan(folder: String) -> void:
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".tscn"):
			_check(folder.path_join(file))
	for sub in DirAccess.get_directories_at(folder):
		if not sub.begins_with(".") and not sub.begins_with("_"):
			_scan(folder.path_join(sub))


func _check(path: String) -> void:
	var scene := load(path) as PackedScene
	if scene == null:
		print("SPEICHERN %s lädt nicht" % path)
		return
	_scenes += 1
	var opened := scene.instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var saved := PackedScene.new()
	saved.pack(opened)
	var before := scene.instantiate()
	var after := saved.instantiate()
	_compare(path, before, after, before)
	opened.free()
	before.free()
	after.free()


func _compare(path: String, before: Node, after: Node, root: Node) -> void:
	for info in before.get_property_list():
		if not (int(info["usage"]) & PROPERTY_USAGE_STORAGE):
			continue
		var key: String = info["name"]
		var old: Variant = before.get(key)
		var new: Variant = after.get(key)
		if old is Node or new is Node or old is Array and not (old as Array).is_empty() and (old as Array)[0] is Node:
			continue
		if typeof(old) != typeof(new) or old != new:
			_found += 1
			print("SPEICHERN %s: %s.%s ist weg (%s statt %s)" % [path, root.get_path_to(before), key, str(new).left(60), str(old).left(60)])
	for child in before.get_children():
		var other := after.get_node_or_null(NodePath(child.name))
		if other == null:
			_found += 1
			print("SPEICHERN %s: Knoten %s ist weg" % [path, root.get_path_to(child)])
			continue
		_compare(path, child, other, root)
