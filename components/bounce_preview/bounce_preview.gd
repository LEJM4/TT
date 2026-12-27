class_name BouncePreview
extends Node2D
## BouncePreview - zeigt, wohin ein Wurf von Bronze abprallt (L2b).
##
## Hängt als Kind "BouncePreview" an der Spielfigur. Zielt sie mit etwas, das abprallen kann
## (RangedStats.bounces), auf eine blanke Fläche (Reflector) in Reichweite, erscheint der Weg
## als Punkte: von der Figur über jeden Schild bis dorthin, wo der Flug endet. Trifft er eine
## Glocke oder sonst ein Ziel, blinkt dort ein Ring.
## Gerechnet wird mit denselben Regeln wie im Flug (Reflector.touch_point und redirect), also
## stimmt der Weg auch mit der Zielhilfe. Zielt sie woandershin, ist nichts zu sehen.
## Rein fürs Auge, und nur für die Figur an diesem Rechner: Ohne eigene Eingabe
## (PlayerInput) bleibt sie aus. Sie bleibt auch im Dunkeln hell (Material "Unshaded").
## Aussehen: data/player/bounce_preview.tres.
##
## Abschalten: Knoten löschen - man muss den Winkel schätzen.

## Zeichenebene: über den Figuren, unter den Effekten.
const PREVIEW_Z_INDEX := 44

## Werte-Datei.
@export var settings: BouncePreviewSettings

## Der Weg, den sie gerade zeigt: Ecken in der Welt. Leer: keiner.
var path := PackedVector2Array()
## Trifft der Weg am Ende etwas?
var hits_target := false

var _figure: Node2D
var _ranged: RangedAttack
var _clock := 0.0


func _ready() -> void:
	if settings == null:
		push_warning("BouncePreview: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = BouncePreviewSettings.new()
	_figure = get_parent() as Node2D
	_ranged = get_parent().get_node_or_null("RangedAttack") as RangedAttack
	z_index = PREVIEW_Z_INDEX
	# Sie zeichnet in der Welt, nicht an der Figur.
	top_level = true
	if _figure == null or _ranged == null or not get_parent().has_node("PlayerInput"):
		set_physics_process(false)


func _physics_process(delta: float) -> void:
	_clock += delta
	var before := path.size()
	_trace()
	if before > 0 or path.size() > 0:
		queue_redraw()


# Fliegt den Wurf in Gedanken ab, von Bronze zu Bronze.
func _trace() -> void:
	path.clear()
	hits_target = false
	if not is_instance_valid(_ranged):
		return
	# Tot oder im Gespräch: Sie zielt nicht.
	if _figure.get("is_dead") == true or is_instance_valid(_figure.get("look_target")):
		return
	var gate := _figure.get_node_or_null("Unlocks") as UnlockGate
	if gate != null and not gate.can_shoot():
		return
	var shot := _ranged.get_shot()
	if shot == null or shot.bounces <= 0:
		return
	var direction: Vector2 = _figure.get("facing")
	var from := _ranged.global_position + direction * shot.spawn_distance
	var reach := shot.max_distance
	var skip: Array[RID] = []
	var points := PackedVector2Array([from])
	for bounce in shot.bounces + 1:
		var hit := _next_hit(from, direction, reach, skip)
		if hit.is_empty():
			points.append(from + direction * reach)
			break
		var bronze := hit["collider"] as Reflector
		if bronze == null or not bronze.is_front(direction) or bounce == shot.bounces:
			points.append(hit["position"])
			hits_target = hit["collider"] is Hurtbox and (hit["collider"] as Hurtbox).accepts(Hitbox.Kind.PROJECTILE)
			break
		from = bronze.touch_point(from, direction)
		direction = bronze.redirect(from, direction)
		skip = [bronze.get_rid()]
		points.append(from)
	# Ohne Bronze auf dem Weg gibt es nichts zu zeigen.
	if points.size() > 2:
		path = points
	else:
		hits_target = false


# Das Nächste auf dem Weg: eine Wand, eine Trefferzone, ein Schild. Leer: nichts. Drei Strahlen
# nebeneinander, denn ein Geschoss ist breiter als ein Strich: Es bleibt auch an Kanten hängen.
func _next_hit(from: Vector2, direction: Vector2, reach: float, skip: Array[RID]) -> Dictionary:
	var best := {}
	var best_distance := INF
	for side: float in [0.0, -settings.half_width, settings.half_width]:
		var start := from + direction.orthogonal() * side
		var query := PhysicsRayQueryParameters2D.create(start, start + direction * reach, settings.wall_mask | _ranged.target_mask, skip)
		query.collide_with_areas = true
		query.hit_from_inside = true
		var hit := get_world_2d().direct_space_state.intersect_ray(query)
		if hit.is_empty():
			continue
		var distance := ((hit["position"] as Vector2) - start).dot(direction)
		if distance < best_distance:
			best_distance = distance
			best = hit
			# Der Weg läuft in der Mitte.
			best["position"] = from + direction * distance
	return best


func _draw() -> void:
	if path.size() < 3:
		return
	# Die Punkte wandern langsam mit dem Wurf.
	var offset := fposmod(_clock * settings.dot_speed, settings.dot_gap)
	var half := settings.dot_size * 0.5
	for index in path.size() - 1:
		var from := path[index]
		var way := path[index + 1] - from
		var length := way.length()
		var step := way / maxf(length, 0.001)
		while offset < length:
			var at := from + step * offset
			draw_rect(Rect2(at - Vector2(half, half) - Vector2(0.5, 0.5), Vector2.ONE * (settings.dot_size + 1.0)), settings.outline_color)
			draw_rect(Rect2(at - Vector2(half, half), Vector2.ONE * settings.dot_size), settings.dot_color)
			offset += settings.dot_gap
		offset -= length
	if hits_target:
		var radius := settings.ring_radius + sin(_clock * 8.0) * 0.8
		draw_arc(path[path.size() - 1], radius, 0.0, TAU, 20, settings.outline_color, 2.5)
		draw_arc(path[path.size() - 1], radius, 0.0, TAU, 20, settings.ring_color, 1.25)
