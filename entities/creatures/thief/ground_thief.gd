class_name GroundThief
extends Thief
## GroundThief - ein Dieb, der stiehlt, was am Boden liegt (L2a): die Möwe im Hafen.
##
## Er fliegt, trägt, trudelt und schläft wie jeder Thief. Er holt aber nichts aus einem
## Inventar, sondern Pickups: In seinem Revier sucht er, was auf seiner Wunschliste steht und
## schon eine Weile daliegt (patience). Geht jemand hin, dreht er ab (shy_tiles). Was er hat,
## bringt er in sein Nest; dort holt man es sich wieder - oder man trifft ihn unterwegs, dann
## lässt er es fallen.
## Werte: data/creatures/gull.tres (GroundThiefSettings).
##
## Abschalten: Knoten löschen - was am Boden liegt, bleibt liegen.

## Ebene der Pickups: Ebene 7 "pickup".
const PICKUP_MASK := 64
## Höchstens so viele Pickups sieht er sich je Suche an.
const MAX_FOUND := 32
## So oft sieht er nach, was am Boden liegt: alle so viele Sekunden.
const LOOK_EVERY := 0.25

# Was zuletzt am Boden lag, und wann er das nächste Mal nachsieht.
var _found: Array[Pickup] = []
var _next_look := 0.0
# Seit wann er ein Pickup kennt: Kennung -> Zeit auf seiner Uhr.
var _seen_since := {}


func _find_prey(reach: float) -> Node2D:
	var best: Node2D = null
	var best_distance := reach
	var still_there := {}
	if _clock >= _next_look:
		_next_look = _clock + LOOK_EVERY
		_found = _pickups()
	for pickup in _found:
		if not is_instance_valid(pickup):
			continue
		var id := pickup.get_instance_id()
		still_there[id] = _seen_since.get(id, _clock)
		if _clock - float(still_there[id]) < _patience() or not _is_prey(pickup):
			continue
		var distance := global_position.distance_to(pickup.global_position)
		if distance <= best_distance:
			best = pickup
			best_distance = distance
	_seen_since = still_there
	return best


func _is_prey(victim: Node2D) -> bool:
	if not is_instance_valid(victim) or victim.is_queued_for_deletion():
		return false
	var pickup := victim as Pickup
	if pickup == null or not pickup.can_collect() or _wish(pickup) == null:
		return false
	if territory != null and not territory.contains(pickup.global_position):
		return false
	var player := _nearest_player_to(pickup.global_position)
	return player == null or player.global_position.distance_to(pickup.global_position) > ViewSettings.tiles(_shyness())


# Der Gegenstand des Pickups, wenn er auf der Wunschliste steht.
func _wish(victim: Node2D) -> ItemData:
	var pickup := victim as Pickup
	if pickup == null or pickup.item == null:
		return null
	for item in settings.wanted:
		if item != null and item.is_same_item(pickup.item) and pickup.amount >= settings.min_amount:
			return pickup.item
	return null


func _steal(victim: Node2D) -> void:
	var pickup := victim as Pickup
	var item := _wish(pickup)
	if item == null:
		_pause = settings.miss_pause
		_begin_roam()
		return
	var amount := mini(pickup.amount, settings.steal_amount)
	pickup.take(amount)
	carried_item = item
	carried_amount = amount
	_show_loot()
	_set_mode(Mode.CARRY)
	stole.emit(item, amount, victim)


# Alle Pickups im Revier - ohne Revier in der Nähe -, höchstens MAX_FOUND.
func _pickups() -> Array[Pickup]:
	var circle := CircleShape2D.new()
	circle.radius = ViewSettings.tiles(settings.notice_tiles)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, global_position)
	if territory != null:
		var box := territory.get_bounds()
		circle.radius = box.size.length() * 0.5
		query.transform = Transform2D(0.0, box.get_center())
	query.collision_mask = PICKUP_MASK
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var result: Array[Pickup] = []
	for hit in get_world_2d().direct_space_state.intersect_shape(query, MAX_FOUND):
		var pickup := hit["collider"] as Pickup
		if pickup != null:
			result.append(pickup)
	return result


func _nearest_player_to(point: Vector2) -> Node2D:
	var best: Node2D = null
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and (best == null or point.distance_squared_to(player.global_position) < point.distance_squared_to(best.global_position)):
			best = player
	return best


func _patience() -> float:
	var own := settings as GroundThiefSettings
	return own.patience if own != null else 0.0


func _shyness() -> float:
	var own := settings as GroundThiefSettings
	return own.shy_tiles if own != null else 0.0
