class_name Navigator
extends NavigationAgent2D
## Navigator - Wegfindung für alles, was läuft (N1): Gegner, Begleiter, später
## Statisten und NPCs, die gehen.
##
## Hängt als Kind "Navigator" an einer Figur, die sich selbst bewegt - einem
## Gegner (Enemy.move_to) oder dem Begleiter. Die fragt bei jedem Schritt
## next_point(Ziel) und geht auf den Punkt zu, den sie bekommt: den nächsten Punkt
## des Weges um Wände, Felsen und Wasser herum, auf der Fläche von LevelNavigation.
## Größenklasse: Er misst den Körper seiner Figur - ihre Kollisionsform - und geht
## auf der Fläche der kleinsten Klasse, die halber Körper plus margin Abstand hält:
## Gegner auf der mit 7 Pixeln, der Bär auf der mit 12. Ist die Figur größer als
## die größte Klasse, warnt er einmal.
## Genau gehen (exact): Gegner erreichen jede Ecke ganz, bevor sie abbiegen, und
## streifen so keine Kanten. Der Begleiter hat Schwung; bei ihm gilt ein Wegpunkt
## etwas früher als erreicht, sonst könnte er um ihn kreisen.
## Wandert das Ziel - die verfolgte Figur läuft weiter -, sucht er erst nach
## repath_distance einen neuen Weg; ändert sich die Fläche, sofort. Führt kein Weg
## hin, etwa über den Fluss, geht die Figur so nah heran, wie es geht. Tritt sie
## stuck_time lang auf der Stelle - jemand hat sie vom Weg geschoben, und nun hängt sie an
## einer Ecke -, sucht er den Weg von dort neu (L3c).
## Ohne Fläche im Level - kein LevelNavigation, keine Räume oder noch nicht
## gerechnet - oder mit enabled aus liefert er das Ziel selbst: Die Figur geht
## geradewegs, wie vor N1.
## closest_point() nennt den nächsten Punkt auf seiner Fläche - so wählt der
## Baustein Wander (N2) nur Ziele, die man erreichen kann.
## Er entscheidet nichts: Wohin es geht, sagt die Figur.
## Ansehen: In Godot zeigt "Debuggen → Sichtbare Navigation" auch seinen Weg.
## Werte: data/world/navigation.tres (agent_radii, margin, point_distance,
## exact_point_distance, repath_distance).
##
## Abschalten: Knoten löschen oder enabled aus - die Figur geht geradewegs.

## Geht die Figur Wege? Aus: geradewegs aufs Ziel, wie vor N1.
@export var enabled := true
## Geht die Figur genau? An: Sie erreicht jede Ecke ganz, bevor sie abbiegt - für
## Figuren ohne Schwung wie Gegner. Aus: Wegpunkte gelten nach point_distance als
## erreicht - für Figuren mit Schwung wie den Begleiter.
@export var exact := true
## Werte-Datei; dieselbe wie bei LevelNavigation.
@export var settings: NavigationSettings
## Kommt die Figur so lange nicht vom Fleck, obwohl sie gehen will, sucht er den Weg neu,
## in Sekunden (L3c).
@export_range(0.1, 10.0, 0.1) var stuck_time := 0.6

## Abstand, den die Figur zu Hindernissen braucht: halber Körper plus margin.
var clearance := 0.0

## Weniger als das gilt als nicht vom Fleck gekommen, in Pixeln.
const STUCK_DISTANCE := 1.5

# Wo die Figur zuletzt vorangekommen ist, und wie lange sie seitdem dort gehen will.
var _stuck_place := Vector2.INF
var _stuck_for := 0.0
# Gilt target_position noch? Nach einem Sprung oder einer neuen Fläche nicht mehr.
var _has_target := false
# Die Fläche des Levels, die er nach seiner Karte fragt.
var _level_navigation: Node
# Hat er schon gewarnt, dass die Figur zu groß ist?
var _warned := false


func _ready() -> void:
	if settings == null:
		push_warning("Navigator %s: keine Werte-Datei gesetzt, nutze Standardwerte." % get_path())
		settings = NavigationSettings.new()
	var reach := settings.exact_point_distance if exact else settings.point_distance
	path_desired_distance = reach
	target_desired_distance = reach
	avoidance_enabled = false
	debug_enabled = get_tree().debug_navigation_hint
	clearance = _body_reach() + settings.margin
	NavigationServer2D.map_changed.connect(_on_map_changed)


## Der nächste Punkt auf dem Weg zu target. Ohne Weg: target selbst.
func next_point(target: Vector2) -> Vector2:
	if not enabled:
		return target
	_use_class_map()
	if not has_area():
		return target
	if _is_stuck():
		_has_target = false
	var repath := settings.repath_distance
	if not _has_target or target.distance_squared_to(target_position) > repath * repath:
		target_position = target
		_has_target = true
	var point := get_next_path_position()
	if is_navigation_finished() or get_current_navigation_path().is_empty():
		return target
	return point


## Der nächste Punkt auf seiner Fläche, etwa für ein Ziel im Wasser (N2). Ohne
## Fläche der Punkt selbst.
func closest_point(point: Vector2) -> Vector2:
	if not enabled:
		return point
	_use_class_map()
	if not has_area():
		return point
	return NavigationServer2D.map_get_closest_point(get_navigation_map(), point)


## Gibt es im Level eine berechnete Fläche, auf der er Wege suchen kann?
func has_area() -> bool:
	var map := get_navigation_map()
	if not map.is_valid() or NavigationServer2D.map_get_iteration_id(map) == 0:
		return false
	return not NavigationServer2D.map_get_regions(map).is_empty()


## Vergisst den Weg, etwa nachdem die Figur gesprungen ist.
func reset() -> void:
	_has_target = false


# Will die Figur gehen und kommt nicht voran? Gezählt wird nur, solange sie nach dem Weg fragt.
func _is_stuck() -> bool:
	var body := get_parent() as Node2D
	if body == null:
		return false
	if body.global_position.distance_to(_stuck_place) > STUCK_DISTANCE:
		_stuck_place = body.global_position
		_stuck_for = 0.0
		return false
	_stuck_for += get_physics_process_delta_time()
	if _stuck_for < stuck_time:
		return false
	_stuck_for = 0.0
	return true


# Geht auf der Karte seiner Größenklasse; ohne LevelNavigation auf der des Levels.
func _use_class_map() -> void:
	if not is_instance_valid(_level_navigation):
		_level_navigation = get_tree().get_first_node_in_group("level_navigation")
		if _level_navigation == null or not _level_navigation.has_method("map_for"):
			_level_navigation = null
			return
		_level_navigation.tree_exiting.connect(_on_level_navigation_exiting, CONNECT_ONE_SHOT)
		var largest: float = _level_navigation.call("largest_radius")
		if clearance > largest + 0.01 and not _warned:
			_warned = true
			push_warning("Navigator %s: Die Figur braucht %.0f Pixel Abstand, die größte Klasse hat %.0f - in navigation.tres eine Klasse anhängen." % [get_path(), clearance, largest])
	var map: RID = _level_navigation.call("map_for", clearance)
	if map != get_navigation_map():
		set_navigation_map(map)
		_has_target = false


# Wie weit reicht der Körper der Figur vom Mittelpunkt aus, waagrecht oder senkrecht?
func _body_reach() -> float:
	var reach := 0.0
	var body := get_parent()
	if body == null:
		return reach
	for child in body.get_children():
		var shape_node := child as CollisionShape2D
		if shape_node == null or shape_node.disabled or shape_node.shape == null:
			continue
		var half := Vector2.ZERO
		if shape_node.shape is RectangleShape2D:
			half = (shape_node.shape as RectangleShape2D).size / 2.0
		elif shape_node.shape is CircleShape2D:
			var circle_radius := (shape_node.shape as CircleShape2D).radius
			half = Vector2(circle_radius, circle_radius)
		elif shape_node.shape is CapsuleShape2D:
			var capsule := shape_node.shape as CapsuleShape2D
			half = Vector2(capsule.radius, capsule.height / 2.0)
		else:
			var rect := shape_node.shape.get_rect()
			half = Vector2(maxf(-rect.position.x, rect.end.x), maxf(-rect.position.y, rect.end.y))
		half = half * shape_node.scale.abs() + shape_node.position.abs()
		reach = maxf(reach, maxf(half.x, half.y))
	return reach


func _on_level_navigation_exiting() -> void:
	_level_navigation = null
	set_navigation_map(RID())
	_has_target = false


func _on_map_changed(map: RID) -> void:
	if map == get_navigation_map():
		_has_target = false
