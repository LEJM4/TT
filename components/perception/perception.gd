class_name Perception
extends Node2D
## Perception - Sehen und Hören als Baustein (M13).
##
## Benutzung: die Szene perception.tscn als Kind an eine Figur hängen und im
## Inspektor eine Werte-Datei (PerceptionStats) wählen. Die Figur fragt mit
## find_target(blickrichtung), welchen Spieler sie gerade bemerkt - immer den
## nächsten aus der Gruppe "players", nie nur "den einen". Der Baustein
## entscheidet nichts; er sagt nur, wen die Figur sieht oder hört.
##
## Sehen: im Kegel in Blickrichtung, nicht durch Wände (occluder_mask). Kennt
## die Figur ihr Ziel schon (aware), sieht sie es rundum und weiter.
## Hören: im Umkreis, wenn sich eine Figur bewegt und nicht schleicht.
## Schleichen: kürzere Sicht, nicht zu hören. Unsichtbar (Gruppe "invisible")
## oder tot: gar nicht zu bemerken.
## Nacht (T1): Nachts sieht die Figur nur night_sight_factor so weit - 60 % mit den
## Werten des Spiels -, gleitend mit der Dunkelheit aus EventBus.day_time_changed;
## Hören bleibt. Ohne Uhr ist Tag.
## Revier (T2): find_target() nimmt auf Wunsch nur Spieler in einem Revier (Territory).
## Abstände in Kacheln (PerceptionStats). Fair (ViewSettings): Bemerkt wird nur,
## wer ihn auf dem eigenen Bild hat - mit Abstand zum Rand. Der Bereich wächst und
## schrumpft mit dem Zoom; nah dran bleibt alles, wie es ist.
## Mit debug_draw zeigt er Sichtkegel, Hörkreis und diesen Bereich als Rahmen;
## F1 blendet sie aus und ein.
##
## Abschalten: Knoten löschen - die Figur bemerkt niemanden mehr.

## Gruppe der Spielfiguren.
const PLAYER_GROUP := "players"
## Gruppe der Figuren, die gerade unsichtbar sind (Fähigkeit Unsichtbarkeit).
const INVISIBLE_GROUP := "invisible"
## Aktion, die auch die Debug-Anzeige ein- und ausblendet.
const DEBUG_ACTION := "debug_toggle_overlay"

## Werte-Datei mit Sichtweite, Kegel, Hörweite und Schleichen.
@export var stats: PerceptionStats
## Ansicht mit dem Zoom der Welt - aus ihr folgt die faire Grenze (M13).
@export var view: ViewSettings
## Auf diese Verkleidungen fällt sie herein (L3b), etwa "child": Wer sie trägt, wird nicht
## bemerkt. Wen sie schon verfolgt, den erkennt sie trotzdem - Umziehen vor ihren Augen
## hilft also nicht. Leer: Sie lässt sich nicht täuschen.
@export var fooled_by: Array[StringName] = []
## Sichtkegel und Hörkreis zeigen - zum Testen in der Testkammer.
@export var debug_draw := false
## Farbe des Kegels, solange die Figur niemanden bemerkt hat.
@export var debug_color := Color(1.0, 1.0, 1.0, 0.07)
## Farbe des Kegels, sobald die Figur jemanden bemerkt hat.
@export var debug_aware_color := Color(1.0, 0.25, 0.25, 0.1)

var _show_debug := false
var _body: Node2D
# Dunkelheit der Uhr (T1): 0 am Tag, 1 in der Nacht.
var _darkness := 0.0


func _ready() -> void:
	if stats == null:
		push_warning("Perception: keine Werte-Datei gesetzt, nutze Standardwerte.")
		stats = PerceptionStats.new()
	if view == null:
		push_warning("Perception: keine Ansicht gesetzt, nutze Standardwerte.")
		view = ViewSettings.new()
	_body = get_parent() as Node2D
	_show_debug = debug_draw
	EventBus.day_time_changed.connect(_on_day_time_changed)


func _physics_process(_delta: float) -> void:
	if _show_debug:
		queue_redraw()


func _input(event: InputEvent) -> void:
	if debug_draw and event.is_action_pressed(DEBUG_ACTION):
		_show_debug = not _show_debug
		queue_redraw()


## Der nächste Spieler, den die Figur gerade bemerkt; null: keiner.
## aware: Sie kennt ihr Ziel schon - dann sieht sie rundum und bis track_tiles.
## inside (T2): nur Spieler in diesem Revier, etwa beim Werwolf; null: überall.
func find_target(facing: Vector2, aware := false, inside: Territory = null) -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group(PLAYER_GROUP):
		var player := node as Node2D
		if player == null or not can_perceive(player, facing, aware):
			continue
		if inside != null and not inside.contains(player.global_position):
			continue
		var distance := global_position.distance_to(player.global_position)
		if distance < best_distance:
			best = player
			best_distance = distance
	return best


## Bemerkt die Figur dieses Ziel gerade?
func can_perceive(target: Node2D, facing: Vector2, aware := false) -> bool:
	if not is_instance_valid(target) or not target.is_inside_tree():
		return false
	if target.get("is_dead") == true or is_out_of_sight(target):
		return false
	if not aware and is_fooled(target):
		return false
	var to := target.global_position - global_position
	if not is_in_fair_view(to):
		return false
	var distance := to.length()
	var sneaking := _is_sneaking(target)
	if not sneaking and distance <= ViewSettings.tiles(stats.hearing_tiles) and _is_moving(target):
		return true
	var reach := ViewSettings.tiles(stats.sight_tiles)
	if aware:
		reach = ViewSettings.tiles(stats.track_tiles)
	if sneaking:
		reach *= stats.sneak_factor
	reach *= night_factor()
	if distance > reach:
		return false
	if not aware and distance > 0.5 and facing != Vector2.ZERO:
		if absf(facing.angle_to(to)) > deg_to_rad(stats.sight_angle * 0.5):
			return false
	return has_line_of_sight(target.global_position)


## Steht er auf dem Bild einer Figur, die um offset von ihm entfernt ist - mit
## Abstand zum Rand? Nur dann darf er sie bemerken (M13).
func is_in_fair_view(offset: Vector2) -> bool:
	var half := fair_half_extent()
	return absf(offset.x) <= half.x and absf(offset.y) <= half.y


## Halbe Breite und Höhe des fairen Bereichs in Pixeln - hängt vom Zoom ab (M13).
func fair_half_extent() -> Vector2:
	return view.fair_half_extent(get_viewport_rect().size)


## Anteil der Sichtweite, der gerade bleibt (T1): 1 am Tag, nachts night_sight_factor.
func night_factor() -> float:
	return lerpf(1.0, stats.night_sight_factor, _darkness)


## Hält sie diese Figur für jemand anderen, weil sie verkleidet ist (L3b)?
func is_fooled(target: Node) -> bool:
	for costume_id in fooled_by:
		if Disguise.is_dressed_as(target, costume_id):
			return true
	return false


## Kann diese Figur gerade niemand bemerken - unsichtbar (M7) oder in einem Versteck (L3a)?
static func is_out_of_sight(target: Node) -> bool:
	return target.is_in_group(INVISIBLE_GROUP) or target.is_in_group(Hideable.GROUP)


## Ist der Weg von hier bis zum Punkt frei von Wänden und Blöcken?
func has_line_of_sight(point: Vector2) -> bool:
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(global_position, point, stats.occluder_mask)
	return space.intersect_ray(query).is_empty()


func _is_sneaking(target: Node) -> bool:
	return target.has_method("is_sneaking") and target.call("is_sneaking") == true


func _is_moving(target: Node) -> bool:
	var body := target as CharacterBody2D
	if body == null:
		return false
	return body.velocity.length() > stats.silent_speed


func _on_day_time_changed(_seconds: float, _phase: StringName, darkness: float) -> void:
	_darkness = clampf(darkness, 0.0, 1.0)


func _draw() -> void:
	if not _show_debug or _body == null:
		return
	var facing := Vector2.DOWN
	var body_facing: Variant = _body.get("facing")
	if body_facing is Vector2 and body_facing != Vector2.ZERO:
		facing = (body_facing as Vector2).normalized()
	var color := debug_color
	if _body.get("is_aware") == true:
		color = debug_aware_color
	var fair := fair_half_extent()
	var reach := ViewSettings.tiles(stats.sight_tiles) * night_factor()
	# Ohne Sichtweite gibt es keinen Kegel zu zeichnen.
	if reach >= 1.0:
		# Der Kegel zählt nur, soweit er im fairen Bereich liegt (M13).
		var box := PackedVector2Array([
			Vector2(-fair.x, -fair.y), Vector2(fair.x, -fair.y),
			Vector2(fair.x, fair.y), Vector2(-fair.x, fair.y),
		])
		for part in Geometry2D.intersect_polygons(_cone_points(facing, reach), box):
			draw_colored_polygon(part, color)
	var line := Color(color, minf(color.a * 3.0, 1.0))
	draw_arc(Vector2.ZERO, ViewSettings.tiles(stats.hearing_tiles), 0.0, TAU, 32, line, 1.0)
	draw_rect(Rect2(-fair, fair * 2.0), line, false, 1.0)


# Umriss des Sichtkegels. Rundum (C3, nach dem Test) ein Kreis ohne Mittelpunkt - ein
# Kegel über 360° berührt sich selbst, und Godot kann ihn nicht zeichnen.
func _cone_points(facing: Vector2, reach: float) -> PackedVector2Array:
	var steps := 16
	var points := PackedVector2Array()
	if stats.sight_angle >= 360.0:
		for index in steps * 2:
			points.append(Vector2.from_angle(TAU * index / (steps * 2.0)) * reach)
		return points
	var half_angle := deg_to_rad(stats.sight_angle * 0.5)
	points.append(Vector2.ZERO)
	for index in steps + 1:
		var angle := facing.angle() - half_angle + 2.0 * half_angle * index / steps
		points.append(Vector2.from_angle(angle) * reach)
	return points
