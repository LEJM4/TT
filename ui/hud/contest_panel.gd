extends Control
## ContestPanel - zeigt einen Wettkampf (L2b): beide Namen, beide Punktzahlen, die Zeit.
##
## Hört auf EventBus.contest_changed für seine Spielfigur; mit is_on aus verschwindet er.
## Rufe wie "3", "Los!" oder "Schluss!" (EventBus.contest_called) stehen kurz groß im Bild
## (Kind Call); ein leerer Ruf nimmt den letzten gleich weg. Läuft ein großer Kampf
## (EventBus.boss_changed), stehen sie um boss_lift höher, damit sie den Gegner nicht verdecken (L2c).
## Wird die Zeit knapp, färbt sie sich. Er entscheidet nichts. Das HUD ruft bind().
##
## Abschalten: den Knoten aus hud.tscn löschen - geworfen wird trotzdem.

## Farbe der Zeit.
@export var time_color := Color(1.0, 1.0, 1.0)
## Farbe, wenn sie knapp wird.
@export var hurry_color := Color(1.0, 0.45, 0.35)
## Unter so vielen Sekunden wird sie knapp.
@export_range(0.0, 60.0, 1.0) var hurry_time := 10.0
## So lange steht ein Ruf, in Sekunden.
@export_range(0.1, 5.0, 0.1) var call_time := 0.9
## Länger als so viele Zeichen steht er doppelt so lange.
@export_range(1, 60) var long_call := 12
## So viele Pixel höher stehen Rufe in einem großen Kampf (L2c).
@export_range(0.0, 120.0, 1.0) var boss_lift := 60.0

var _player_id := 0
var _call_tween: Tween
# Oberer und unterer Rand des Rufs, wie sie in der Szene stehen.
var _call_edges := Vector2.ZERO

@onready var _box := get_node_or_null("Box") as Control
@onready var _own := get_node_or_null("Box/Columns/Names/OwnPoints") as Label
@onready var _rival := get_node_or_null("Box/Columns/Names/RivalName") as Label
@onready var _rival_points := get_node_or_null("Box/Columns/Names/RivalPoints") as Label
@onready var _time := get_node_or_null("Box/Columns/Time") as Label
@onready var _call := get_node_or_null("Call") as Label


func _ready() -> void:
	if _box != null:
		_box.visible = false
	if _call != null:
		_call.visible = false
		_call_edges = Vector2(_call.offset_top, _call.offset_bottom)
	EventBus.contest_changed.connect(_on_contest_changed)
	EventBus.contest_called.connect(_on_contest_called)
	EventBus.boss_changed.connect(_on_boss_changed)


## Zeigt die Wettkämpfe dieser Figur; null blendet die Anzeige aus.
func bind(player: Node) -> void:
	var id: Variant = player.get("player_id") if player != null else null
	_player_id = int(id) if id is int else 0
	if _player_id == 0 and _box != null:
		_box.visible = false


func _on_contest_changed(player_id: int, own_points: int, rival_name: String, rival_points: int, time_left: float, is_on: bool) -> void:
	if player_id != _player_id or _box == null:
		return
	_box.visible = is_on
	if not is_on:
		return
	if _own != null:
		_own.text = str(own_points)
	if _rival != null:
		_rival.text = rival_name
	if _rival_points != null:
		_rival_points.text = str(rival_points)
	if _time != null:
		var seconds := ceili(time_left)
		_time.text = "Noch %d:%02d" % [floori(seconds / 60.0), seconds % 60]
		_time.add_theme_color_override("font_color", hurry_color if time_left < hurry_time else time_color)


func _on_contest_called(player_id: int, text: String) -> void:
	if player_id != _player_id or _call == null:
		return
	if _call_tween != null and _call_tween.is_valid():
		_call_tween.kill()
	if text.is_empty():
		_call.visible = false
		return
	_call.text = text
	_call.visible = true
	_call.modulate.a = 1.0
	_call.pivot_offset = _call.size * 0.5
	_call.scale = Vector2(1.5, 1.5)
	_call_tween = create_tween()
	_call_tween.tween_property(_call, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_call_tween.tween_interval(call_time * (2.0 if text.length() > long_call else 1.0))
	_call_tween.tween_property(_call, "modulate:a", 0.0, 0.2)
	_call_tween.tween_callback(func() -> void: _call.visible = false)


# Mitten im Bild steht jetzt ein großer Gegner: Rufe rücken nach oben (L2c).
func _on_boss_changed(player_id: int, _boss_name: String, _share: float, _round_index: int, _rounds: int, is_on: bool) -> void:
	if player_id != _player_id or _call == null:
		return
	var lift := boss_lift if is_on else 0.0
	_call.offset_top = _call_edges.x - lift
	_call.offset_bottom = _call_edges.y - lift
