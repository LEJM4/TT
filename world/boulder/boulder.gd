class_name Boulder
extends Node2D
## Boulder - ein Felsbrocken, der in hohem Bogen fliegt (L2a).
##
## Geworfen wird er mit launch(von, nach), etwa vom BoulderThrower. Der Knoten selbst läuft am
## Boden entlang, dort ist auch der Schatten; das Bild (Kind Rock) fliegt darüber. Je näher er
## dem Boden kommt, desto größer und dunkler der Schatten - so sieht man, wo er landet.
## Am Ziel spritzt es im Wasser (splash), an Land staubt es (crash), und es ist weithin zu hören
## (EventBus.noise_made). Er meldet landed und verschwindet. Schaden macht er keinen - außer mit
## einem Kind BoulderStrike (L2c): So wirft der Zyklop aus der Nähe (hurled_boulder.tscn).
## Werte: data/world/boulder.tres.
##
## Abschalten: den BoulderThrower löschen.

## Er fliegt los, vom Ort from zum Ort to (L2c) - darauf hört der BoulderStrike.
signal launched(from: Vector2, to: Vector2)
## Er ist aufgeschlagen.
signal landed(at: Vector2)

## Zeichenebene im Flug: über Häusern und Figuren, unter den Schadenszahlen.
const FLIGHT_Z_INDEX := 45
## Verhältnis Höhe zu Breite des Schattens.
const SHADOW_FLATNESS := 0.45

## Werte-Datei.
@export var settings: BoulderSettings
## Effekt im Wasser. Leer: keiner.
@export var splash: EffectData
## Effekt an Land. Leer: keiner.
@export var crash: EffectData
## Ebenen, auf denen Wasser liegt: Ebene 8 "water".
@export_flags_2d_physics var water_mask := 128

var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _progress := -1.0

@onready var _rock := get_node_or_null("Rock") as Node2D


func _ready() -> void:
	if settings == null:
		push_warning("Boulder: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = BoulderSettings.new()
	visible = _progress >= 0.0


func _physics_process(delta: float) -> void:
	if _progress < 0.0:
		return
	_progress += delta / maxf(settings.flight_time, 0.05)
	if _progress >= 1.0:
		_land()
		return
	_place()


## Wirft ihn von einem Ort der Welt zum anderen.
func launch(from: Vector2, to: Vector2) -> void:
	_from = from
	_to = to
	_progress = 0.0
	z_index = FLIGHT_Z_INDEX
	visible = true
	_place()
	launched.emit(from, to)


## Fliegt er gerade?
func is_flying() -> bool:
	return _progress >= 0.0


# So hoch ist er gerade über dem Boden.
func _height() -> float:
	return settings.start_height * (1.0 - _progress) + settings.peak_height * 4.0 * _progress * (1.0 - _progress)


func _place() -> void:
	global_position = _from.lerp(_to, _progress)
	if _rock != null:
		_rock.position.y = -_height()
		_rock.rotation = _progress * settings.turns * TAU
	queue_redraw()


func _land() -> void:
	_progress = -1.0
	global_position = _to
	OneShotEffect.spawn(splash if _is_water() else crash, _to, get_parent())
	EventBus.noise_made.emit(_to, ViewSettings.tiles(settings.impact_tiles), self)
	landed.emit(_to)
	queue_free()


func _is_water() -> bool:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = _to
	query.collision_mask = water_mask
	query.collide_with_areas = false
	return not get_world_2d().direct_space_state.intersect_point(query, 1).is_empty()


func _draw() -> void:
	if _progress < 0.0:
		return
	var near := 1.0 - clampf(_height() / maxf(settings.peak_height, 1.0), 0.0, 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, SHADOW_FLATNESS))
	draw_circle(Vector2.ZERO, settings.shadow_radius * lerpf(0.45, 1.0, near), Color(0.0, 0.0, 0.0, lerpf(0.14, 0.38, near)))
	draw_set_transform_matrix(Transform2D.IDENTITY)
