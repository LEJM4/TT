extends PanelContainer
## ChallengePanel - zeigt ein Wettspiel: Name, Stand und Zeit (L3b), etwa beim Fangen in der Burg.
##
## Hört auf EventBus.challenge_changed für seine Spielfigur. Mit goal 0 ist das Spiel vorbei,
## die Anzeige verschwindet. Kinder: Rows/Line mit Title und Count, Rows/Bar mit Fill.
## Wird die Zeit knapp, färbt sich der Balken. Er entscheidet nichts. Das HUD ruft bind().
##
## Abschalten: den Knoten aus hud.tscn löschen - gespielt wird trotzdem.

## Farbe des Balkens.
@export var bar_color := Color(0.62, 0.72, 0.2)
## Farbe, wenn die Zeit knapp wird.
@export var hurry_color := Color(0.9, 0.3, 0.25)
## Unter so vielen Sekunden wird sie knapp.
@export_range(0.0, 60.0, 1.0) var hurry_time := 10.0

var _player_id := 0
var _full_time := 0.0

@onready var _title := get_node_or_null("Rows/Line/Title") as Label
@onready var _count := get_node_or_null("Rows/Line/Count") as Label
@onready var _bar := get_node_or_null("Rows/Bar") as Control
@onready var _fill := get_node_or_null("Rows/Bar/Fill") as ColorRect


func _ready() -> void:
	visible = false
	EventBus.challenge_changed.connect(_on_challenge_changed)


## Zeigt die Spiele dieser Figur; null blendet die Anzeige aus.
func bind(player: Node) -> void:
	var id: Variant = player.get("player_id") if player != null else null
	_player_id = int(id) if id is int else 0
	if _player_id == 0:
		visible = false


func _on_challenge_changed(player_id: int, title: String, done: int, goal: int, time_left: float) -> void:
	if player_id != _player_id:
		return
	if goal <= 0:
		visible = false
		_full_time = 0.0
		return
	visible = true
	_full_time = maxf(_full_time, time_left)
	if _title != null:
		_title.text = title
	if _count != null:
		_count.text = "%d/%d" % [done, goal]
	if _bar == null or _fill == null:
		return
	var share := time_left / _full_time if _full_time > 0.0 else 0.0
	_fill.size.x = roundf((_bar.size.x - 2.0) * clampf(share, 0.0, 1.0))
	_fill.color = hurry_color if time_left < hurry_time else bar_color
