class_name Leftover
extends Node
## Leftover - was geworfen wurde, bleibt liegen (L2a).
##
## Hängt als Kind "Leftover" am Geschoss (entities/projectile/projectile.tscn). Ist der Flug
## zu Ende (Projectile.landed), legt er den Gegenstand hin, der in den Werten des Wurfs steht
## (RangedStats.leaves_behind): Er bestellt ihn beim LootSpawner, und der lässt ihn an einen
## freien Platz springen. Wer ihn aufhebt, hat ihn wieder - so steht im Fernkampf niemand
## lange ohne da.
## Endet der Flug über dem Wasser, spritzt es nur (splash), und der Gegenstand ist weg.
## Ohne leaves_behind bleibt nichts liegen: so bei den Würfen der Gegner und bei allem, was
## explodiert.
##
## Abschalten: Knoten löschen - Geworfenes verschwindet wie vor L2a.

## Er hat den Gegenstand hingelegt.
signal left(item: ItemData)
## Er ist ins Wasser gefallen.
signal sunk(item: ItemData)

## Effekt, wenn es ins Wasser fällt. Leer: keiner.
@export var splash: EffectData
## Ebenen, auf denen Wasser liegt: Ebene 8 "water".
@export_flags_2d_physics var water_mask := 128
## So weit vor dem Ende des Flugs liegt es, in Pixeln - sonst spränge es durch einen Zaun
## auf die andere Seite.
@export_range(0.0, 32.0, 1.0) var step_back := 8.0

var _projectile: Projectile


func _ready() -> void:
	_projectile = get_parent() as Projectile
	if _projectile == null:
		push_warning("Leftover %s: hängt nicht an einem Geschoss." % name)
		return
	_projectile.landed.connect(_on_landed)


func _on_landed(at: Vector2, direction: Vector2) -> void:
	var shot := _projectile.shot
	if shot == null or shot.leaves_behind.is_empty():
		return
	var item := load(shot.leaves_behind) as ItemData if ResourceLoader.exists(shot.leaves_behind) else null
	if item == null:
		push_warning("Leftover: %s ist kein Gegenstand - es bleibt nichts liegen." % shot.leaves_behind)
		return
	if _is_water(at):
		OneShotEffect.spawn(splash, at, _projectile.get_parent())
		sunk.emit(item)
		return
	# In einen Abgrund gefallen (L4c): weg.
	if Pit.is_open_at(get_tree(), at - direction * step_back):
		sunk.emit(item)
		return
	EventBus.loot_requested.emit(item, 1, at - direction * step_back)
	left.emit(item)


func _is_water(at: Vector2) -> bool:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = at
	query.collision_mask = water_mask
	query.collide_with_areas = false
	return not _projectile.get_world_2d().direct_space_state.intersect_point(query, 1).is_empty()
