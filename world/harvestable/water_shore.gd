class_name WaterShore
extends Harvestable
## WaterShore - Wasser schöpfen am ganzen Ufer: überall an Fluss und See (L1a).
##
## Ein Knoten je Level genügt. Beim Start sucht er alles Wasser im Level und legt
## dessen Fläche als Formen in sein Kind Interactable:
##   - jeden festen Körper auf der Kollisions-Ebene "water" (water_mask), etwa die
##     Platzhalter Clearing/Water/River und Clearing/Water/Lake der Steinzeit;
##   - jede Kachel einer TileMapLayer, die Kollision auf einer Physik-Ebene ihres
##     Kachel-Sets hat, die auf "water" liegt - gemaltes Wasser gehört so von selbst
##     dazu, ohne dass man etwas einstellt.
## Wer am Wasser steht, sieht die Taste E: Der Suchkreis des Interactor der Figur
## (16 Pixel) reicht über ihren Körper hinaus ins Wasser. Liegt ein anderes Ding mit
## E näher, gilt das Ding - der Interactor nimmt das nächste, und der Ort dieses
## Knotens zählt dafür, nicht das Ufer.
## E schöpft: Das Kind LootDropper gibt 1 Wasser (data/loot/water_spring.tres) -
## seit dem 05.12.2026 direkt ins Inventar der Figur, die E gedrückt hat. Passt es
## nicht mehr hinein, springt es dort heraus, wo die Figur steht; der LootSpawner
## legt es an Land. Mit uses 0 geht das immer wieder, mit cooldown Pause dazwischen. Ob
## geschöpft wird, entscheidet nur harvest() - die eine Stelle für den Mehrspieler.
## Wasser, das erst nach dem Start dazukommt, zählt nicht: Es ändert sich im Spiel nicht.
## Gruben auf "water" zählen mit, sobald es welche gibt - dann bekommen sie eine
## eigene Physik-Ebene im Kachel-Set.
## Er selbst liegt auf keiner Kollisions-Ebene. Sein Interactable hat in der Szene
## keine Form - der Editor zeigt daran ein Warndreieck; das ist so gewollt.
##
## Abschalten: Knoten löschen - am Wasser gibt es kein E mehr.

## Kollisions-Ebenen, auf denen Wasser liegt: Ebene 8 "water".
@export_flags_2d_physics var water_mask := 128

## So viele Formen hat er beim Start gefunden.
var shape_count := 0

@onready var _dropper := get_node_or_null("LootDropper") as Node2D


func _ready() -> void:
	super()
	# Erst wenn das ganze Level im Baum ist: Dann stehen alle Körper und Kacheln an ihrem Ort.
	_build.call_deferred()


## Schöpft für actor, wenn es gerade geht. Das Wasser springt dort heraus, wo
## actor steht. Liefert, ob geschöpft wurde.
func harvest(actor: Node = null) -> bool:
	var body := actor as Node2D
	if body != null and _dropper != null and can_harvest():
		_dropper.global_position = body.global_position
	return super(actor)


## Die Stelle am Wasser, die point am nächsten liegt - für Tipps, die den Weg zum
## Wasser zeigen (L1d). Ohne Wasser der Ort dieses Knotens.
func closest_point(point: Vector2) -> Vector2:
	var best := global_position
	var best_distance := INF
	if _interactable == null:
		return best
	for owner_id in _interactable.get_shape_owners():
		var xform := _interactable.global_transform * _interactable.shape_owner_get_transform(owner_id)
		for index in _interactable.shape_owner_get_shape_count(owner_id):
			var shape := _interactable.shape_owner_get_shape(owner_id, index)
			var candidate := xform * _closest_in_shape(shape, xform.affine_inverse() * point)
			var distance := candidate.distance_squared_to(point)
			if distance < best_distance:
				best_distance = distance
				best = candidate
	return best


# Der Punkt einer Form, der point am nächsten liegt; beides im Raster der Form.
func _closest_in_shape(shape: Shape2D, point: Vector2) -> Vector2:
	if shape is CircleShape2D:
		return point.limit_length((shape as CircleShape2D).radius)
	if shape is RectangleShape2D:
		var half := (shape as RectangleShape2D).size * 0.5
		return point.clamp(-half, half)
	if shape is ConvexPolygonShape2D:
		var points := (shape as ConvexPolygonShape2D).points
		if Geometry2D.is_point_in_polygon(point, points):
			return point
		var best := Vector2.ZERO
		var best_distance := INF
		for index in points.size():
			var candidate := Geometry2D.get_closest_point_to_segment(point, points[index], points[(index + 1) % points.size()])
			var distance := candidate.distance_squared_to(point)
			if distance < best_distance:
				best_distance = distance
				best = candidate
		return best
	# Andere Formen kommen als Wasser bisher nicht vor: die Mitte ihres Rechtecks.
	return shape.get_rect().get_center()


# Sucht alles Wasser im Level und legt seine Formen in das Interactable.
func _build() -> void:
	if _interactable == null or not is_inside_tree():
		return
	var root := _search_root()
	if root == null:
		return
	shape_count = 0
	_collect(root)
	if shape_count == 0:
		push_warning("WaterShore %s: kein Wasser auf Ebene %d gefunden - E wirkt nirgends." % [name, water_mask])


func _collect(node: Node) -> void:
	for child in node.get_children():
		if child == self:
			continue
		if child is TileMapLayer:
			_add_tiles(child as TileMapLayer)
		elif child is PhysicsBody2D and ((child as PhysicsBody2D).collision_layer & water_mask) != 0:
			_add_body(child as PhysicsBody2D)
		_collect(child)


# Alle Formen eines Körpers auf "water", an ihrem Ort in der Welt.
func _add_body(body: PhysicsBody2D) -> void:
	for owner_id in body.get_shape_owners():
		if body.is_shape_owner_disabled(owner_id):
			continue
		var xform := body.global_transform * body.shape_owner_get_transform(owner_id)
		for index in body.shape_owner_get_shape_count(owner_id):
			_add_shape(body.shape_owner_get_shape(owner_id, index), xform)


# Jede Kachel mit Kollision auf einer Physik-Ebene, die auf "water" liegt.
func _add_tiles(layer: TileMapLayer) -> void:
	var tiles := layer.tile_set
	if tiles == null:
		return
	var water_layers: Array[int] = []
	for index in tiles.get_physics_layers_count():
		if (tiles.get_physics_layer_collision_layer(index) & water_mask) != 0:
			water_layers.append(index)
	if water_layers.is_empty():
		return
	for cell in layer.get_used_cells():
		var data := layer.get_cell_tile_data(cell)
		if data == null:
			continue
		var xform := layer.global_transform * Transform2D(0.0, layer.map_to_local(cell))
		for physics_layer in water_layers:
			for polygon in data.get_collision_polygons_count(physics_layer):
				var points := data.get_collision_polygon_points(physics_layer, polygon)
				if points.size() < 3:
					continue
				# Kachel-Polygone dürfen hohl sein; eine Fläche braucht konvexe Teile.
				for part in Geometry2D.decompose_polygon_in_convex(points):
					var shape := ConvexPolygonShape2D.new()
					shape.points = part
					_add_shape(shape, xform)


func _add_shape(shape: Shape2D, xform: Transform2D) -> void:
	if shape == null:
		return
	var owner_id := _interactable.create_shape_owner(self)
	_interactable.shape_owner_add_shape(owner_id, shape)
	_interactable.shape_owner_set_transform(owner_id, _interactable.global_transform.affine_inverse() * xform)
	shape_count += 1


# Gesucht wird in der Level-Szene, zu der er gehört.
func _search_root() -> Node:
	var root: Node = self
	while root.owner != null:
		root = root.owner
	if root == self:
		root = get_tree().current_scene
	return root
