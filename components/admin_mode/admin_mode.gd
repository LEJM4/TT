class_name AdminMode
extends Node
## AdminMode - ein Schalter, mit dem man die Level schnell durchgehen kann (27.12.2026), nur im
## Debug-Build.
##
## Hängt als Kind "AdminMode" an einer Spielfigur. Die Taste P schaltet ihn um: Das AdminWindow meldet
## EventBus.admin_mode_requested mit ihrer player_id. Solange er an ist:
##   schneller      Laufen, Sprinten und Schleichen mal speed_factor; Sprinten kostet nichts
##   gleiten        durch Wände, Häuser, Leute und Wasser - das macht der Nachbar DebugPowers, wie bei
##                  Einfg. Dabei fällt sie in keinen Abgrund und verlässt die Räume des Levels nicht
##   kein Schaden   jeder Treffer zählt null. Wachen packen sie nicht, und nichts schickt sie zurück
##                  (Catcher und SendBack fragen nach der Gruppe GROUP)
##   nie leer       die Energie für die Fähigkeiten
## Alles andere läuft wie immer: Gegner greifen an, Leute sprechen, Missionen zählen, E bedient.
## Einfg schaltet das Gleiten auch im Admin-Modus aus und wieder ein - schnell, aber nicht durch Wände.
## Geht der Modus aus, während sie in etwas Festem steckt, rückt sie an die nächste freie Stelle.
## Er bleibt an über Neuladen, Tod und Reisen, bis das Spiel endet; gespeichert wird er nicht. Jede
## Änderung meldet er mit admin_mode_changed. Mehrspieler: Jede Figur hat ihren eigenen Schalter.
## Werte: data/player/admin_mode.tres. Debug-Zeile "S1 Admin".
##
## Abschalten: Knoten löschen - P bewirkt nichts. Ohne DebugPowers gleitet sie nicht, der Rest gilt.

## In dieser Gruppe steht eine Figur, solange ihr Admin-Modus an ist.
const GROUP := &"admins"
## So nah an ihren Füßen trägt er sie über einen Abgrund, in Pixeln.
const BRIDGE_REACH := 4.0

## Werte-Datei.
@export var settings: AdminModeSettings

# Wessen Modus an ist: player_id -> true. Statisch, damit es einen Szenenwechsel übersteht.
static var _active := {}

var _normal: MovementStats
var _room: Room

@onready var _body := get_parent() as CharacterBody2D
@onready var _health := get_parent().get_node_or_null("Health") as Health
@onready var _stamina := get_parent().get_node_or_null("Stamina") as Stamina
@onready var _energy := get_parent().get_node_or_null("Energy") as Supply
@onready var _powers := get_parent().get_node_or_null("DebugPowers") as DebugPowers


func _ready() -> void:
	set_physics_process(false)
	if not OS.is_debug_build() or _body == null:
		return
	if settings == null:
		push_warning("AdminMode: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = AdminModeSettings.new()
	# Nach der Figur und allem, was sie schiebt.
	process_physics_priority = 10
	EventBus.admin_mode_requested.connect(_on_requested)
	if is_on():
		_begin()
	# Erst melden, wenn alle bereit sind und zuhören.
	_report.call_deferred()


func _exit_tree() -> void:
	if _normal != null and is_instance_valid(_body):
		_end()


func _physics_process(_delta: float) -> void:
	if _health != null:
		_health.damage_factor = 0.0
	if _energy != null:
		_energy.add(_energy.get_maximum())
	if is_gliding():
		_stay_in_level()


## Ist der Admin-Modus dieser Figur an?
func is_on() -> bool:
	return _active.has(_player_id())


## Gleitet sie gerade durch alles hindurch?
func is_gliding() -> bool:
	return is_on() and _powers != null and _powers.is_on(DebugPowers.FREE_FLIGHT)


## Trägt er diesen Punkt über einen Abgrund? Fragt Pit: Wer gleitet, fällt nicht.
func carries(point: Vector2) -> bool:
	return is_gliding() and point.distance_to(_body.global_position + Pit.FEET) <= BRIDGE_REACH


func _on_requested(player_id: int) -> void:
	if player_id != _player_id():
		return
	var now_on := not is_on()
	if now_on:
		_active[player_id] = true
		_begin()
	else:
		_active.erase(player_id)
		_end()
	if _powers != null:
		_powers.set_on(DebugPowers.FREE_FLIGHT, now_on)
	if not now_on:
		_step_aside()
	_report()


func _begin() -> void:
	_normal = _body.get("stats") as MovementStats
	if _normal != null:
		_body.set("stats", settings.faster(_normal))
	if _stamina != null:
		_stamina.refill()
	_body.add_to_group(GROUP)
	add_to_group(Pit.BRIDGES)
	set_physics_process(true)


func _end() -> void:
	set_physics_process(false)
	if _normal != null:
		_body.set("stats", _normal)
		_normal = null
	if _health != null:
		_health.damage_factor = 1.0
	_body.remove_from_group(GROUP)
	remove_from_group(Pit.BRIDGES)


# Wer schnell gleitet, wäre sonst im Nu im Schwarzen: Die Mitte der Figur bleibt in den Räumen.
func _stay_in_level() -> void:
	var here := _body.global_position
	for node in get_tree().get_nodes_in_group(&"rooms"):
		var room := node as Room
		if room != null and room.contains(here):
			_room = room
			return
	if not is_instance_valid(_room):
		return
	var box := _room.get_bounds().grow(-settings.room_margin)
	_body.global_position = here.clamp(box.position, box.end)


# Steckt sie in etwas Festem, rückt sie an die nächste freie Stelle.
func _step_aside() -> void:
	var holder := _body.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if holder == null or holder.shape == null:
		return
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = holder.shape
	query.transform = holder.global_transform
	query.collision_mask = _body.collision_mask
	query.exclude = [_body.get_rid()]
	if _body.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty():
		return
	var navigation := get_tree().get_first_node_in_group(&"level_navigation") as LevelNavigation
	if navigation != null:
		_body.global_position = navigation.closest_spot(_body.global_position)
		_body.velocity = Vector2.ZERO


func _player_id() -> int:
	var id: Variant = get_parent().get("player_id")
	return int(id) if id is int else 1


func _report() -> void:
	if not is_inside_tree():
		return
	EventBus.debug_value_changed.emit("S%d Admin" % _player_id(), "an" if is_on() else "")
	EventBus.admin_mode_changed.emit(_player_id(), is_on())
