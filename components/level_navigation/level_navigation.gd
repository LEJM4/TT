class_name LevelNavigation
extends NavigationRegion2D
## LevelNavigation - die begehbare Fläche eines Levels für die Wegfindung (N1).
##
## Rechnet beim Start des Levels aus, wo man gehen kann: in jedem Raum (Room) die
## ganze Fläche, ohne alles, was dort fest steht - feste Körper und gemalte Kacheln
## mit Kollision auf den Ebenen obstacle_layers aus den Werten: Wände, Felsen,
## Wasser, NPCs, die Zeitkapsel, Töpfe, Kisten und Bäume. Figuren, Gegner und
## Begleiter zählen nicht, sie bewegen sich.
## Größenklassen (seit N1, nachgebessert): Je Abstand aus agent_radii rechnet sie
## eine eigene Fläche - 7 Pixel für normale Figuren, 12 für große wie den Bär. Die
## kleinste Klasse ist sie selbst, jede größere ein Kind "Radius12" usw. auf einer
## eigenen Karte. Welche Karte eine Figur nimmt, fragt ihr Navigator mit map_for().
## Ändert sich ein festes Ding - eine Tür geht auf oder zu, eine Kiste zerbricht,
## ein Baum wird zum Stumpf; sie alle melden das mit dem Signal state_changed -,
## rechnet sie nach rebuild_delay neu. Gebacken wird nichts von Hand, auch nicht
## nach dem Umbauen eines Levels.
## Die Wege darauf geht der Baustein Navigator (components/navigator/).
## Ohne Räume im Level bleibt die Fläche leer: Navigatoren gehen dann geradewegs.
## Liegt im LevelFrame und so in jedem Level mit LevelFrame; die Testkammer hat
## ihn direkt. Steht in der Gruppe "level_navigation".
## Jeder Rechner rechnet seine Fläche selbst; sie entscheidet nichts - Gegner und
## Begleiter laufen dort, wo sie gesteuert werden.
## Ansehen: In Godot zeigt "Debuggen → Sichtbare Navigation" die Flächen im Spiel;
## die der größeren Klassen liegen kleiner darüber.
## Werte: data/world/navigation.tres.
##
## Abschalten: Knoten löschen - alle gehen geradewegs auf ihr Ziel zu, wie vor N1.

## Die Flächen sind neu gerechnet; polygon_count Teilflächen der kleinsten Klasse,
## 0: keine.
signal rebuilt(polygon_count: int)

## Werte-Datei: Größenklassen, Hindernis-Ebenen, Wartezeit.
@export var settings: NavigationSettings

## Wie oft die Fläche schon gerechnet wurde - für die Prüfungen.
var build_count := 0

# Abstände der Größenklassen, aufsteigend; [0] ist diese Fläche selbst.
var _radii := PackedFloat32Array()
# Flächen und Karten der größeren Klassen, in der Reihenfolge von _radii ab [1].
var _class_regions: Array[NavigationRegion2D] = []
var _class_maps: Array[RID] = []

# Wurzel des Levels: Darunter sucht sie Räume und Hindernisse.
var _level: Node
# Zeit bis zum nächsten Rechnen in Sekunden; kleiner 0: nichts angefordert.
var _rebuild_left := -1.0


func _ready() -> void:
	add_to_group("level_navigation")
	if settings == null:
		push_warning("LevelNavigation %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = NavigationSettings.new()
	# Die Fläche liegt in Weltkoordinaten, egal wo der Knoten hängt.
	top_level = true
	global_transform = Transform2D.IDENTITY
	# Unabhängig von der Pause: Änderungen werden immer nachgerechnet.
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Die Fläche gilt im nächsten Physik-Schritt, nicht erst, wenn ein Hintergrund-
	# Faden fertig ist - bei der Größe eines Levels kostet das kaum Zeit.
	NavigationServer2D.region_set_use_async_iterations(get_rid(), false)
	NavigationServer2D.map_set_use_async_iterations(get_world_2d().navigation_map, false)
	_radii = settings.agent_radii.duplicate()
	_radii.sort()
	if _radii.is_empty():
		_radii.append(7.0)
	for i in range(1, _radii.size()):
		_add_class(_radii[i])
	_level = _find_level_root()
	_start.call_deferred()


func _notification(what: int) -> void:
	# Erst beim Löschen die Karten der größeren Klassen freigeben - die Navigatoren
	# sind beim Verlassen des Baums (tree_exiting) schon auf die Karte des Levels
	# zurückgegangen.
	if what == NOTIFICATION_PREDELETE:
		for map in _class_maps:
			NavigationServer2D.free_rid(map)
		_class_maps.clear()


func _process(delta: float) -> void:
	if _rebuild_left < 0.0:
		return
	_rebuild_left -= delta
	if _rebuild_left <= 0.0:
		_rebuild_left = -1.0
		rebuild()


## Rechnet die Fläche sofort neu.
func rebuild() -> void:
	if _level == null or not is_inside_tree():
		return
	var outlines := _room_outlines()
	build_count += 1
	if outlines.is_empty():
		navigation_polygon = null
		for region in _class_regions:
			region.navigation_polygon = null
		rebuilt.emit(0)
		return
	# Hindernisse einmal einlesen, dann je Größenklasse eine Fläche daraus rechnen.
	var polygon := _new_polygon(outlines, _radii[0])
	var source := NavigationMeshSourceGeometryData2D.new()
	NavigationServer2D.parse_source_geometry_data(polygon, source, _level)
	NavigationServer2D.bake_from_source_geometry_data(polygon, source)
	navigation_polygon = polygon
	for i in _class_regions.size():
		var class_polygon := _new_polygon(outlines, _radii[i + 1])
		NavigationServer2D.bake_from_source_geometry_data(class_polygon, source)
		_class_regions[i].navigation_polygon = class_polygon
	rebuilt.emit(polygon.get_polygon_count())


## Rechnet nach rebuild_delay neu; mehrere Anfragen kurz hintereinander zählen einmal.
func request_rebuild() -> void:
	if _rebuild_left < 0.0:
		_rebuild_left = settings.rebuild_delay


## Teilflächen der zuletzt gerechneten Fläche; 0: keine. radius: die Fläche dieser
## Größenklasse, 0: die kleinste.
func polygon_count(radius := 0.0) -> int:
	var polygon := navigation_polygon
	var index := _class_index(radius)
	if radius > 0.0 and index > 0:
		polygon = _class_regions[index - 1].navigation_polygon
	if polygon == null:
		return 0
	return polygon.get_polygon_count()


## Die Karte für eine Figur, die clearance Pixel Abstand braucht: die der kleinsten
## Größenklasse, die reicht - sonst die der größten.
func map_for(clearance: float) -> RID:
	var index := _class_index(clearance)
	if index == 0:
		return get_navigation_map()
	return _class_maps[index - 1]


## Abstand der Größenklasse, die eine Figur mit clearance nimmt.
func radius_for(clearance: float) -> float:
	return _radii[_class_index(clearance)]


## Abstand der größten Größenklasse.
func largest_radius() -> float:
	return _radii[_radii.size() - 1]


# Nummer der kleinsten Klasse, deren Abstand clearance erreicht; sonst die größte.
func _class_index(clearance: float) -> int:
	for i in _radii.size():
		if _radii[i] + 0.01 >= clearance:
			return i
	return _radii.size() - 1


# Eine größere Klasse: eigene Karte, eigene Fläche als Kind.
func _add_class(radius: float) -> void:
	var world_map := get_world_2d().navigation_map
	var map := NavigationServer2D.map_create()
	NavigationServer2D.map_set_cell_size(map, NavigationServer2D.map_get_cell_size(world_map))
	NavigationServer2D.map_set_edge_connection_margin(map, NavigationServer2D.map_get_edge_connection_margin(world_map))
	NavigationServer2D.map_set_link_connection_radius(map, NavigationServer2D.map_get_link_connection_radius(world_map))
	NavigationServer2D.map_set_use_async_iterations(map, false)
	NavigationServer2D.map_set_active(map, true)
	var region := NavigationRegion2D.new()
	region.name = "Radius%d" % roundi(radius)
	region.set_navigation_map(map)
	add_child(region)
	NavigationServer2D.region_set_use_async_iterations(region.get_rid(), false)
	_class_maps.append(map)
	_class_regions.append(region)


func _new_polygon(outlines: Array[PackedVector2Array], radius: float) -> NavigationPolygon:
	var polygon := NavigationPolygon.new()
	for outline in outlines:
		polygon.add_outline(outline)
	polygon.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	polygon.parsed_collision_mask = settings.obstacle_layers
	polygon.agent_radius = radius
	return polygon


# Nach einem Physik-Schritt ist alles aus dem Spielstand angewandt - offene Türen,
# zerstörte Kisten -, dann rechnet sie zum ersten Mal.
func _start() -> void:
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	_watch(_level)
	rebuild()


# Hört auf jedes feste Ding des Levels, das seine Änderung meldet (state_changed).
func _watch(node: Node) -> void:
	for child in node.get_children():
		if child is StaticBody2D and child.has_signal("state_changed"):
			var on_change := Callable(self, "_on_state_changed")
			if not child.is_connected("state_changed", on_change):
				child.connect("state_changed", on_change)
		_watch(child)


func _on_state_changed(_is_on: bool) -> void:
	request_rebuild()


# Je Raum des Levels ein Rechteck in Weltkoordinaten.
func _room_outlines() -> Array[PackedVector2Array]:
	var outlines: Array[PackedVector2Array] = []
	for node in get_tree().get_nodes_in_group("rooms"):
		var room := node as Room
		if room == null or not _level.is_ancestor_of(room):
			continue
		var top_left := room.global_position
		var size := Vector2(room.size)
		outlines.append(PackedVector2Array([
			top_left,
			top_left + Vector2(size.x, 0.0),
			top_left + size,
			top_left + Vector2(0.0, size.y),
		]))
	return outlines


# Der oberste Knoten unter der Wurzel des Baums: das Level selbst.
func _find_level_root() -> Node:
	var node: Node = self
	while node.get_parent() != null and node.get_parent() != get_tree().root:
		node = node.get_parent()
	return node
