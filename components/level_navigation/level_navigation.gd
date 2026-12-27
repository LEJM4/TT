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
## nach dem Umbauen eines Levels. Im laufenden Spiel rechnet dabei ein Hintergrund-
## Faden, damit auch ein Wald mit hundert Bäumen nicht ruckelt; steht alles noch wie
## vorher - ein Busch ist nur abgeerntet -, rechnet sie gar nicht (A4c).
## Seit L3c rechnet sie je Raum: Räume, die sich berühren, zusammen, alle anderen für
## sich - und nach einer Änderung nur den Raum, in dem sich etwas getan hat. Alles auf
## einmal kostete mit jedem neuen Raum mehr, im Mittelalter mit acht Räumen das Vierfache.
## Splitter und doppelte Teilflächen, die beim Rechnen manchmal entstehen, räumt sie danach
## weg (_clean, A4c) - sonst meldet Godot bei vielen Bäumen und Büschen "edge error(s)".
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
# Die Teile der Fläche, je einer für Räume, die sich berühren (L3c).
var _parts: Array[Part] = []
# Neue Teile, solange ein Hintergrund-Faden an ihnen rechnet.
var _fresh: Array[Part] = []
# Rechnet gerade ein Hintergrund-Faden?
var _is_baking := false


# Ein Teil der Fläche: Räume, zwischen denen man zu Fuss gehen kann (L3c).
class Part:
	# Je Raum ein Rechteck in Weltkoordinaten.
	var rooms: Array[Rect2] = []
	# Umrisse der Hindernisse, die in diese Räume ragen.
	var obstacles: Array[PackedVector2Array] = []
	# Die gerechneten Flächen, in der Reihenfolge von _radii.
	var polygons: Array[NavigationPolygon] = []

	func touches(box: Rect2) -> bool:
		for room in rooms:
			if room.intersects(box, true):
				return true
		return false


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
	# Rechnet der Hintergrund noch, wartet die nächste Anfrage.
	if _rebuild_left < 0.0 or _is_baking:
		return
	_rebuild_left -= delta
	if _rebuild_left <= 0.0:
		_rebuild_left = -1.0
		_rebuild_in_background()


## Rechnet die Fläche sofort neu - so beim Start des Levels. Bei einem Wald dauert das
## einen Wimpernschlag; im laufenden Spiel ist request_rebuild() der bessere Weg.
func rebuild() -> void:
	if _level == null or not is_inside_tree():
		return
	var source := NavigationMeshSourceGeometryData2D.new()
	_parts = _read_parts(source)
	for part in _parts:
		for radius in _radii:
			var polygon := _new_polygon(part, radius)
			NavigationServer2D.bake_from_source_geometry_data(polygon, _source_of(part, source))
			_clean(polygon)
			part.polygons.append(polygon)
	_show()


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


## Der nächste Ort, an dem eine Figur mit clearance Pixel Abstand frei stehen kann (27.12.2026). Gibt es
## keine Fläche, kommt point unverändert zurück.
func closest_spot(point: Vector2, clearance := 0.0) -> Vector2:
	if polygon_count(clearance) == 0:
		return point
	return NavigationServer2D.map_get_closest_point(map_for(clearance), point)


## Abstand der Größenklasse, die eine Figur mit clearance nimmt.
func radius_for(clearance: float) -> float:
	return _radii[_class_index(clearance)]


## Abstand der größten Größenklasse.
func largest_radius() -> float:
	return _radii[_radii.size() - 1]


# Wie rebuild(), aber in einem Hintergrund-Faden; bis er fertig ist, gilt die alte Fläche.
# Ein Teil, in dem noch alles steht wie vorher, behält seine Flächen.
func _rebuild_in_background() -> void:
	if _level == null or not is_inside_tree():
		return
	var source := NavigationMeshSourceGeometryData2D.new()
	_fresh = _read_parts(source)
	var is_changed := _fresh.size() != _parts.size()
	for part in _fresh:
		for old in _parts:
			if old.rooms == part.rooms and old.obstacles == part.obstacles:
				part.polygons = old.polygons
				break
		if part.polygons.is_empty():
			is_changed = true
	if not is_changed:
		_fresh = []
		return
	_is_baking = true
	_bake_next(source)


# Eine Fläche nach der anderen, damit nie mehr als ein Faden beschäftigt ist - sonst
# wartet auf Rechnern mit wenigen Kernen das Bild darauf.
func _bake_next(source: NavigationMeshSourceGeometryData2D) -> void:
	for part in _fresh:
		if part.polygons.size() == _radii.size():
			continue
		var polygon := _new_polygon(part, _radii[part.polygons.size()])
		part.polygons.append(polygon)
		NavigationServer2D.bake_from_source_geometry_data_async(polygon, _source_of(part, source), _on_baked.bind(polygon, source))
		return
	_is_baking = false
	_parts = _fresh
	_fresh = []
	_show()


func _on_baked(polygon: NavigationPolygon, source: NavigationMeshSourceGeometryData2D) -> void:
	_clean(polygon)
	_bake_next(source)


# Liest alle festen Dinge des Levels in source ein und verteilt sie auf die Teile, in deren
# Räume sie ragen.
func _read_parts(source: NavigationMeshSourceGeometryData2D) -> Array[Part]:
	var parts := _group_rooms()
	if parts.is_empty():
		return parts
	NavigationServer2D.parse_source_geometry_data(_new_polygon(parts[0], _radii[0]), source, _level)
	for outline: PackedVector2Array in source.get_obstruction_outlines():
		var box := _box_of(outline)
		for part in parts:
			if part.touches(box):
				part.obstacles.append(outline)
	return parts


# Was ein Teil zum Rechnen braucht: seine Hindernisse. Gemalte Kacheln mit eigener
# Navigationsfläche und NavigationObstacle2D nutzt das Spiel nicht; gäbe es sie, zählen
# sie in jedem Teil mit.
func _source_of(part: Part, source: NavigationMeshSourceGeometryData2D) -> NavigationMeshSourceGeometryData2D:
	var own := NavigationMeshSourceGeometryData2D.new()
	own.set_obstruction_outlines(part.obstacles)
	own.set_traversable_outlines(source.get_traversable_outlines())
	own.set_projected_obstructions(source.get_projected_obstructions())
	return own


# Nimmt die gerechneten Flächen in Gebrauch, eine je Größenklasse; ohne Teile hat das
# Level keine Räume.
func _show() -> void:
	build_count += 1
	navigation_polygon = _join(0)
	for i in _class_regions.size():
		_class_regions[i].navigation_polygon = _join(i + 1)
	rebuilt.emit(polygon_count())


# Setzt die Flächen aller Teile für eine Größenklasse zu einer zusammen.
func _join(index: int) -> NavigationPolygon:
	if _parts.is_empty():
		return null
	if _parts.size() == 1:
		return _parts[0].polygons[index]
	var corners := PackedVector2Array()
	var areas: Array[PackedInt32Array] = []
	for part in _parts:
		var polygon := part.polygons[index]
		var first := corners.size()
		corners.append_array(polygon.get_vertices())
		for i in polygon.get_polygon_count():
			var area := polygon.get_polygon(i)
			for j in area.size():
				area[j] += first
			areas.append(area)
	var joined := NavigationPolygon.new()
	joined.agent_radius = _radii[index]
	joined.set_vertices(corners)
	for area in areas:
		joined.add_polygon(area)
	return joined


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


func _new_polygon(part: Part, radius: float) -> NavigationPolygon:
	var polygon := NavigationPolygon.new()
	for room in part.rooms:
		polygon.add_outline(PackedVector2Array([
			room.position,
			Vector2(room.end.x, room.position.y),
			room.end,
			Vector2(room.position.x, room.end.y),
		]))
	polygon.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	polygon.parsed_collision_mask = settings.obstacle_layers
	polygon.agent_radius = radius
	return polygon


# Räumt auf, was beim Rechnen manchmal übrig bleibt (A4c), wenn viele Hindernisse schräg
# zueinander stehen: zwei Ecken fast am selben Ort mit einem Dreieck ohne Breite dazwischen,
# oder dieselbe Teilfläche zweimal. Godot meldet dann "edge error(s)". Ecken im selben
# Rasterfeld werden eine, Teilflächen ohne Breite und doppelte fallen weg - begehbar
# bleibt dasselbe.
func _clean(polygon: NavigationPolygon) -> void:
	var map := get_navigation_map()
	if not map.is_valid():
		# Das Level wird gerade verlassen (L3b): Es gibt nichts mehr aufzuräumen.
		return
	var field_size := NavigationServer2D.map_get_cell_size(map) * NavigationServer2D.map_get_merge_rasterizer_cell_scale(map)
	var corners := PackedVector2Array()
	# Rasterfeld -> Nummer seiner Ecke, und je alter Ecke die neue Nummer.
	var fields: Dictionary[Vector2i, int] = {}
	var new_index := PackedInt32Array()
	for corner in polygon.get_vertices():
		var field := Vector2i((corner / field_size).floor())
		if not fields.has(field):
			fields[field] = corners.size()
			corners.append(corner)
		new_index.append(fields[field])
	var areas: Array[PackedInt32Array] = []
	# Schon gesehene Teilflächen, erkannt an ihren Ecken in fester Reihenfolge.
	var known: Dictionary[PackedInt32Array, bool] = {}
	for i in polygon.get_polygon_count():
		var area := PackedInt32Array()
		for index in polygon.get_polygon(i):
			if not area.has(new_index[index]):
				area.append(new_index[index])
		var sorted_area := area.duplicate()
		sorted_area.sort()
		if area.size() < 3 or known.has(sorted_area):
			continue
		known[sorted_area] = true
		areas.append(area)
	if areas.size() == polygon.get_polygon_count() and corners.size() == new_index.size():
		return
	polygon.clear_polygons()
	polygon.set_vertices(corners)
	for area in areas:
		polygon.add_polygon(area)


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


# Teilt die Räume des Levels auf: Was sich berührt, gehört zusammen.
func _group_rooms() -> Array[Part]:
	var parts: Array[Part] = []
	for node in get_tree().get_nodes_in_group("rooms"):
		var room := node as Room
		if room == null or not _level.is_ancestor_of(room):
			continue
		var box := Rect2(room.global_position, Vector2(room.size))
		var part := Part.new()
		part.rooms.append(box)
		var others: Array[Part] = []
		for other in parts:
			# Ein Raum kann zwei Teile verbinden, die bis eben getrennt waren.
			if other.touches(box):
				part.rooms.append_array(other.rooms)
			else:
				others.append(other)
		others.append(part)
		parts = others
	return parts


# Das Rechteck um einen Umriss.
func _box_of(outline: PackedVector2Array) -> Rect2:
	if outline.is_empty():
		return Rect2()
	var box := Rect2(outline[0], Vector2.ZERO)
	for corner in outline:
		box = box.expand(corner)
	return box


# Der oberste Knoten unter der Wurzel des Baums: das Level selbst.
func _find_level_root() -> Node:
	var node: Node = self
	while node.get_parent() != null and node.get_parent() != get_tree().root:
		node = node.get_parent()
	return node
