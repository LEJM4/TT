class_name HideSpot
extends Node2D
## HideSpot - ein Versteck (L3a): Fass, Heuhaufen oder die Ladefläche eines Wagens.
##
## Steht die Figur davor, zeigt sie die Taste E. E versteckt sie: Niemand sieht, hört oder
## trifft sie mehr. Ein Symbol über dem Versteck und zwei Augen darin zeigen, dass jemand
## drin sitzt. Mit E, dem Dash oder beim Loslaufen kommt sie wieder heraus - exit_offset
## sagt, wo; ist dort kein Platz, daneben.
## Was in der Figur geschieht, macht ihr Baustein Hideable; ohne ihn bewirkt E nichts.
##
## Benutzung: hide_spot.tscn an ein Ding hängen, unter Interactable die Form für die
## Reichweite von E einstellen. picture zeigt auf das Bild, das beim Hinein und Heraus
## federt. Fertig zum Hinstellen: hiding_barrel.tscn. Ein Ding, das fährt oder prüft, wer
## hinein darf, benutzt open und locked - so der Wagen (world/wagon/).
## Im Mehrspieler passen capacity Figuren hinein.
##
## Abschalten: Knoten löschen - wer drin sitzt, steht dann einfach da.

## Eine Figur ist hineingeschlüpft.
signal entered(player: Node2D)
## Eine Figur ist wieder draußen.
signal left(player: Node2D)

## So viele Figuren passen hinein.
@export_range(1, 8, 1) var capacity := 1
## Hier kommt die Figur heraus, vom Versteck aus in Pixeln.
@export var exit_offset := Vector2(0.0, 14.0)
## Kommt man gerade hinein?
@export var open := true:
	set(value):
		open = value
		_refresh()
## Ist es zu? Dann kommt niemand heraus, etwa während der Fahrt.
@export var locked := false:
	set(value):
		locked = value
		_refresh()
## Das Bild, das beim Hinein und Heraus federt. Leer: keins.
@export var picture: Node2D
## Ebenen, auf denen beim Herauskommen nichts stehen darf (world, enemy, water).
@export_flags_2d_physics var blocking_mask := 133

var _inside: Array[Hideable] = []
var _squash: Tween
var _picture_scale := Vector2.ONE

@onready var _interactable := get_node_or_null("Interactable") as Interactable
@onready var _eyes := get_node_or_null("Eyes") as CanvasItem
@onready var _leave_prompt := get_node_or_null("LeavePrompt") as CanvasItem


func _ready() -> void:
	if picture != null:
		_picture_scale = picture.scale
	if _interactable != null:
		_interactable.interacted.connect(_on_interacted)
	_refresh()


## Sitzt jemand drin?
func is_occupied() -> bool:
	return not _inside.is_empty()


## Die Figuren, die gerade drin sitzen.
func get_players() -> Array[Node2D]:
	var result: Array[Node2D] = []
	for hideable in _inside:
		if is_instance_valid(hideable) and hideable.get_figure() != null:
			result.append(hideable.get_figure())
	return result


## Lässt die Figur hinein; liefert, ob es ging.
func enter(player: Node) -> bool:
	if not open or _inside.size() >= capacity or player == null:
		return false
	var hideable := player.get_node_or_null("Hideable") as Hideable
	if hideable == null:
		push_warning("HideSpot %s: %s hat keinen Baustein Hideable." % [name, player.name])
		return false
	if not hideable.go_in(self):
		return false
	_inside.append(hideable)
	_bounce(hideable.settings)
	_refresh()
	entered.emit(player as Node2D)
	return true


## Eine versteckte Figur will heraus.
func ask_leave(hideable: Hideable) -> void:
	if locked or not _inside.has(hideable):
		return
	hideable.come_out(_exit_point())


## Vergisst eine Figur, die schon draußen ist - ruft ihr Hideable.
func forget(hideable: Hideable) -> void:
	if not _inside.has(hideable):
		return
	_inside.erase(hideable)
	_bounce(hideable.settings)
	_refresh()
	left.emit(hideable.get_figure())


func _on_interacted(actor: Node) -> void:
	enter(actor)


func _refresh() -> void:
	if not is_node_ready():
		return
	if _interactable != null:
		_interactable.enabled = open and _inside.size() < capacity
	if _eyes != null:
		_eyes.visible = is_occupied()
	if _leave_prompt != null:
		_leave_prompt.visible = is_occupied() and not locked


# Der erste freie Platz: exit_offset, dann im Kreis herum.
func _exit_point() -> Vector2:
	var space := get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	var body := RectangleShape2D.new()
	body.size = Vector2(12.0, 12.0)
	query.shape = body
	query.collision_mask = blocking_mask
	for angle: float in [0.0, 45.0, -45.0, 90.0, -90.0, 135.0, -135.0, 180.0]:
		var point := global_position + exit_offset.rotated(deg_to_rad(angle))
		query.transform = Transform2D(0.0, point)
		if space.intersect_shape(query, 1).is_empty():
			return point
	return global_position + exit_offset


func _bounce(values: HideSettings) -> void:
	if picture == null or values == null or values.squash_time <= 0.0:
		return
	if _squash != null and _squash.is_valid():
		_squash.kill()
	picture.scale = _picture_scale * Vector2(1.0 + values.squash, 1.0 - values.squash)
	_squash = create_tween()
	_squash.tween_property(picture, "scale", _picture_scale, values.squash_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
