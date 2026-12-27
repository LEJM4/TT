extends Control
## BossPanel - zeigt einen großen Kampf (L2c): Name, Balken und je Runde ein kleines Einglas.
##
## Hört auf EventBus.boss_changed für seine Spielfigur; mit is_on aus verschwindet er. Jede
## geschaffte Runde lässt ein Zeichen aufleuchten (Bild rounds_sheet: links offen, rechts
## geschafft). Er entscheidet nichts. Das HUD ruft bind().
##
## Abschalten: den Knoten aus hud.tscn löschen - gekämpft wird trotzdem.

## Zeichen je Runde: links offen, rechts geschafft.
@export var rounds_sheet: Texture2D
## Eigene Zeichen für einen Kampf (L4c), nach dem Namen in der Anzeige. Fehlt er hier, gilt rounds_sheet.
@export var own_sheets: Dictionary[String, Texture2D] = {}
## Abstand der Zeichen, in Pixeln.
@export_range(0, 40) var rounds_gap := 2
## So schnell folgt der Balken, in Anteilen pro Sekunde.
@export_range(0.1, 20.0, 0.1) var bar_speed := 1.6

var _sheet: Texture2D
var _player_id := 0
var _share := 1.0
var _shown := 1.0
var _round := 0
var _rounds := 3

@onready var _box := get_node_or_null("Box") as Control
@onready var _name := get_node_or_null("Box/Rows/Head/BossName") as Label
@onready var _signs := get_node_or_null("Box/Rows/Head/Rounds") as Control
@onready var _bar := get_node_or_null("Box/Rows/Bar") as Control
@onready var _fill := get_node_or_null("Box/Rows/Bar/Fill") as ColorRect


func _ready() -> void:
	if _box != null:
		_box.visible = false
	if _signs != null:
		_signs.draw.connect(_draw_rounds)
	EventBus.boss_changed.connect(_on_boss_changed)


func _process(delta: float) -> void:
	if _box == null or not _box.visible or _fill == null or _bar == null:
		return
	_shown = move_toward(_shown, _share, bar_speed * delta)
	_fill.size.x = roundf(maxf(_bar.size.x - 2.0, 0.0) * _shown)


## Zeigt die Kämpfe dieser Figur; null blendet die Anzeige aus.
func bind(player: Node) -> void:
	var id: Variant = player.get("player_id") if player != null else null
	_player_id = int(id) if id is int else 0
	if _player_id == 0 and _box != null:
		_box.visible = false


func _on_boss_changed(player_id: int, boss_name: String, share: float, round_index: int, rounds: int, is_on: bool) -> void:
	if player_id != _player_id or _box == null:
		return
	if is_on and not _box.visible:
		_shown = share
	_box.visible = is_on
	if not is_on:
		return
	_share = clampf(share, 0.0, 1.0)
	_round = round_index
	_rounds = rounds
	if _name != null:
		_name.text = boss_name
	_sheet = own_sheets.get(boss_name, rounds_sheet)
	if _signs != null and _sheet != null:
		var size_ := _sheet.get_size()
		_signs.custom_minimum_size = Vector2(_rounds * (size_.x * 0.5 + rounds_gap) - rounds_gap, size_.y)
		_signs.queue_redraw()


func _draw_rounds() -> void:
	if _sheet == null:
		return
	var cell := Vector2(_sheet.get_width() * 0.5, _sheet.get_height())
	for index in _rounds:
		var at := Vector2(index * (cell.x + rounds_gap), 0.0)
		_signs.draw_texture_rect_region(_sheet, Rect2(at, cell), Rect2(Vector2(cell.x if index < _round else 0.0, 0.0), cell))
