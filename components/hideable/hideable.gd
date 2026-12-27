class_name Hideable
extends Node
## Hideable - lässt seine Figur in einem Versteck verschwinden (L3a).
##
## Hängt als Kind "Hideable" an der Spielfigur. Ein Versteck (world/hide_spot/) ruft
## go_in(): Die Figur ist nicht mehr zu sehen, nicht zu treffen und nicht zu bemerken -
## sie steht in der Gruppe "in_hiding", danach fragen Perception, Gegner und Diebe. Sie
## bleibt an ihrem Versteck, auch wenn es fährt wie der Wagen der Dorfmagd, und tut
## nichts, bis sie wieder heraus ist.
## Heraus will sie mit E, dem Dash oder beim Loslaufen; ob sie darf, entscheidet das
## Versteck (ask_leave). Wird sie versetzt - Durchgang, Ankunft in der Burg -, ist sie
## danach von selbst draußen.
## Die Wünsche liest er aus der Absichten-Quelle der Figur (IntentSource), nie direkt aus
## der Tastatur: So geht es auch für einen Mitspieler.
## Werte: data/player/hide.tres.
##
## Abschalten: Knoten löschen - E am Versteck bewirkt nichts.

## Die Figur ist im Versteck.
signal went_in(spot: HideSpot)
## Die Figur ist wieder draußen.
signal came_out

## Gruppe aller Figuren, die gerade versteckt sind.
const GROUP := &"in_hiding"
## Ab so viel Ausschlag der Laufrichtung will sie heraus.
const MOVE_WISH := 0.5

## Werte-Datei.
@export var settings: HideSettings
## Name der Absichten-Quelle an der Figur.
@export var intent_name := "PlayerInput"

## Das Versteck, in dem die Figur sitzt; null: draußen.
var spot: HideSpot

var _time := 0.0
var _layer := 0
var _body: CharacterBody2D


func _ready() -> void:
	if settings == null:
		push_warning("Hideable: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = HideSettings.new()
	_body = get_parent() as CharacterBody2D
	if _body == null:
		push_warning("Hideable: Die Figur ist kein CharacterBody2D - sie kann sich nicht verstecken.")
		set_physics_process(false)
		return
	EventBus.player_teleported.connect(_on_player_teleported)


func _physics_process(delta: float) -> void:
	if spot == null:
		return
	if not is_instance_valid(spot) or not spot.is_inside_tree():
		# Das Versteck ist weg - dann steht sie eben da.
		come_out(_body.global_position)
		return
	_body.global_position = spot.global_position
	_time += delta
	var intent := _body.get_node_or_null(intent_name) as IntentSource
	if _time < settings.min_time or intent == null:
		return
	if intent.wants_interact or intent.wants_dash or intent.move_direction.length() > MOVE_WISH:
		spot.ask_leave(self)


## Ist die Figur gerade versteckt?
func is_hiding() -> bool:
	return spot != null


## Die Figur, zu der er gehört.
func get_figure() -> CharacterBody2D:
	return _body


## Versteckt die Figur; liefert, ob es ging.
func go_in(new_spot: HideSpot) -> bool:
	if new_spot == null or _body == null or is_hiding() or _body.get("is_dead") == true:
		return false
	spot = new_spot
	_time = 0.0
	_layer = _body.collision_layer
	_body.velocity = Vector2.ZERO
	_body.collision_layer = 0
	_body.visible = false
	_body.add_to_group(GROUP)
	_set_parts(false)
	went_in.emit(spot)
	return true


## Holt die Figur heraus und stellt sie an diesen Ort.
func come_out(point: Vector2) -> void:
	if spot == null or _body == null:
		return
	var old_spot := spot
	spot = null
	_body.global_position = point
	_body.velocity = Vector2.ZERO
	_body.collision_layer = _layer
	_body.visible = true
	_body.remove_from_group(GROUP)
	_set_parts(true)
	if is_instance_valid(old_spot):
		old_spot.forget(self)
	came_out.emit()


# Schaltet ab und an, was die Figur im Versteck nicht darf: laufen, getroffen werden, E.
func _set_parts(active: bool) -> void:
	_body.set_physics_process(active)
	var hurtbox := _body.get_node_or_null("Hurtbox") as Area2D
	if hurtbox != null:
		hurtbox.set_deferred("monitorable", active)
	var interactor := _body.get_node_or_null("Interactor") as Interactor
	if interactor != null:
		interactor.focus = null
		interactor.set_physics_process(active)


func _on_player_teleported(player_id: int, point: Vector2) -> void:
	if spot != null and _body.get("player_id") == player_id:
		come_out(point)
