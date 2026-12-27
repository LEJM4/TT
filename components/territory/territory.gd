class_name Territory
extends Polygon2D
## Territory - ein Revier: eine Fläche, in der ein Tier oder Gegner lebt (T2).
##
## Benutzung: territory.tscn ins Level legen, etwa als Kind eines Raums, und im
## 2D-Editor die Fläche als Vieleck ziehen: den Knoten wählen, oben in der Leiste
## das Werkzeug für Punkte nehmen und die Ecken setzen oder verschieben. Wer darin
## lebt, bekommt die Fläche im Inspektor bei "territory" - etwa der Wolf. Ein Wolf
## ohne Eintrag sucht sich die Fläche, in der er steht.
## Im Editor ist die Fläche halb durchsichtig zu sehen; im Spiel nur mit debug_draw,
## dann mit Rand - F1 blendet sie wie die Sichtkegel aus und ein.
## Der Baustein entscheidet nichts; er sagt nur, ob ein Punkt im Revier liegt, und
## nennt Punkte darin. Was daraus folgt, entscheiden die Bewohner: Ein Gegner mit
## Revier bemerkt und verfolgt nur Figuren darin (Enemy.territory), ein Wolf streift
## nur darin umher.
## Steht in der Gruppe "territories".
##
## Abschalten: Knoten löschen - wer darin lebte, hat kein Revier mehr: Der Wolf
## streift dann um seinen Startpunkt, der Werwolf jagt nicht.

## Gruppe aller Reviere.
const GROUP := "territories"
## Aktion, die auch die Debug-Anzeige ein- und ausblendet.
const DEBUG_ACTION := "debug_toggle_overlay"
## So oft wird höchstens gewürfelt, um einen Punkt im Revier zu finden.
const MAX_TRIES := 24

## Die Fläche im Spiel zeigen - zum Testen, etwa in der Testkammer.
@export var debug_draw := false
## Farbe des Rands im Spiel.
@export var debug_line_color := Color(1.0, 0.55, 0.3, 0.7)

var _show_debug := false
# Die Ecken in Weltkoordinaten; berechnet beim Start und neu, wenn die Fläche wandert.
var _world_points := PackedVector2Array()
var _world_transform := Transform2D()
var _bounds := Rect2()


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	_show_debug = debug_draw
	visible = _show_debug
	_refresh_points()


func _input(event: InputEvent) -> void:
	if debug_draw and event.is_action_pressed(DEBUG_ACTION):
		_show_debug = not _show_debug
		visible = _show_debug


## Liegt der Punkt in der Welt im Revier? Ohne Ecken liegt nichts darin.
func contains(world_point: Vector2) -> bool:
	_refresh_points()
	if _world_points.size() < 3:
		return false
	if not _bounds.has_point(world_point):
		return false
	return Geometry2D.is_point_in_polygon(world_point, _world_points)


## Ein zufälliger Punkt im Revier, in Weltkoordinaten. near und max_distance: nur
## Punkte höchstens so weit von near entfernt - so streift ein Tier in kurzen
## Stücken. Findet sich keiner, kommt near selbst zurück, wenn es im Revier liegt,
## sonst die Mitte des Reviers.
func random_point(near := Vector2.INF, max_distance := INF) -> Vector2:
	_refresh_points()
	if _world_points.size() < 3:
		return global_position
	var area := _bounds
	if near != Vector2.INF and max_distance < INF:
		area = area.intersection(Rect2(near - Vector2.ONE * max_distance, Vector2.ONE * max_distance * 2.0))
	for _try in MAX_TRIES:
		var point := Vector2(randf_range(area.position.x, area.end.x), randf_range(area.position.y, area.end.y))
		if not contains(point):
			continue
		if near != Vector2.INF and point.distance_to(near) > max_distance:
			continue
		return point
	if near != Vector2.INF and contains(near):
		return near
	return center()


## Die Mitte des Reviers, in Weltkoordinaten: der Schwerpunkt der Ecken - bei
## einer Fläche mit Einbuchtungen nicht unbedingt darin.
func center() -> Vector2:
	_refresh_points()
	if _world_points.is_empty():
		return global_position
	var sum := Vector2.ZERO
	for point in _world_points:
		sum += point
	return sum / _world_points.size()


## Das Rechteck um das Revier, in Weltkoordinaten (L2a).
func get_bounds() -> Rect2:
	_refresh_points()
	return _bounds


## Das Revier, in dem der Punkt liegt; null, wenn keins.
static func find_at(tree: SceneTree, world_point: Vector2) -> Territory:
	if tree == null:
		return null
	for node in tree.get_nodes_in_group(GROUP):
		var territory := node as Territory
		if territory != null and territory.contains(world_point):
			return territory
	return null


func _draw() -> void:
	# Polygon2D malt die Fläche; dazu im Spiel ein Rand, damit die Grenze zu sehen ist.
	if not _show_debug or polygon.size() < 3:
		return
	var outline := PackedVector2Array()
	for point in polygon:
		outline.append(point + offset)
	outline.append(polygon[0] + offset)
	draw_polyline(outline, debug_line_color, 1.0)


# Die Ecken in Weltkoordinaten; nur neu, wenn sich die Lage geändert hat.
func _refresh_points() -> void:
	if not is_inside_tree():
		return
	var now := global_transform
	if now == _world_transform and _world_points.size() == polygon.size():
		return
	_world_transform = now
	_world_points.clear()
	for point in polygon:
		_world_points.append(now * (point + offset))
	if _world_points.is_empty():
		_bounds = Rect2()
		return
	_bounds = Rect2(_world_points[0], Vector2.ZERO)
	for point in _world_points:
		_bounds = _bounds.expand(point)
