class_name TownClock
extends Node2D
## TownClock - die Zeiger einer Uhr in der Stadt (L4c): am Uhrturm, am Bahnhof, auf dem Platz.
##
## Sein Ort ist die Mitte des Zifferblatts, auf dem Bild der Uhr. Er malt nur die Zeiger; das Bild
## selbst hat keine. Alle Uhren stehen auf fünf vor sechs, bis run_to() sie vorrücken lässt. Danach
## laufen sie weiter, eine Minute alle minute_time Sekunden.
## Hat er ein Kind "Condition" (MissionCondition) und ist es beim Betreten erfüllt, läuft er
## gleich ab done_minutes.
## Steht in der Gruppe "town_clocks". Rein fürs Auge - er entscheidet nichts.
##
## Abschalten: Knoten löschen - die Uhr hat keine Zeiger.

## Er steht auf der Zeit, zu der run_to() ihn geschickt hat.
signal arrived

const GROUP := &"town_clocks"
const HALF_DAY := 720.0

## Radius des hellen Blatts, in Pixeln.
@export_range(2.0, 200.0, 0.1) var radius := 17.3
## Die Zeit am Anfang, in Minuten seit Mitternacht: 1075 ist fünf vor sechs.
@export_range(0, 1439) var start_minutes := 1075
## Die Zeit, wenn die Bedingung erfüllt ist.
@export_range(0, 1439) var done_minutes := 1080
## So lange dauert eine Minute, wenn er läuft, in Sekunden.
@export_range(0.1, 600.0, 0.1) var minute_time := 4.0
@export var color := Color(0.16, 0.12, 0.16)
@export var hub_color := Color(0.75, 0.22, 0.2)
## Breite der Zeiger, in Pixeln: Stunden, Minuten.
@export var widths := Vector2(1.5, 1.0)
## Von hinten gesehen, etwa durch Milchglas: alles spiegelverkehrt.
@export var is_mirrored := false

## Die Zeit, die er zeigt, in Minuten seit Mitternacht.
var minutes := 1075.0
## Läuft er?
var is_running := false

var _from := 0.0
var _way := 0.0
var _time := 0.0
var _clock := -1.0

@onready var _condition := get_node_or_null("Condition") as MissionCondition


func _ready() -> void:
	add_to_group(GROUP)
	minutes = float(start_minutes)
	if _condition != null:
		_condition.met_changed.connect(_on_condition_changed)
	queue_redraw()


func _process(delta: float) -> void:
	if _clock >= 0.0:
		_clock += delta
		var share := clampf(_clock / _time, 0.0, 1.0)
		minutes = _from + _way * smoothstep(0.0, 1.0, share)
		queue_redraw()
		if share >= 1.0:
			_clock = -1.0
			is_running = true
			arrived.emit()
		return
	if is_running:
		var before := floori(minutes)
		minutes += delta / maxf(minute_time, 0.1)
		if floori(minutes) != before:
			queue_redraw()


## Rückt in so vielen Sekunden auf diese Zeit vor und läuft danach weiter.
func run_to(goal_minutes: float, seconds: float) -> void:
	_from = minutes
	_way = fposmod(goal_minutes - minutes, HALF_DAY)
	_time = maxf(seconds, 0.01)
	_clock = 0.0


# Galt es schon beim Betreten, läuft er längst; mitten im Spiel sagt ihm die Regie, wann.
func _on_condition_changed(is_met: bool) -> void:
	if is_met and not is_running and _clock < 0.0:
		minutes = float(done_minutes)
		is_running = true
		queue_redraw()


func _draw() -> void:
	var whole := floorf(minutes) if is_running and _clock < 0.0 else minutes
	_hand(whole / HALF_DAY, 0.5, widths.x)
	_hand(whole / 60.0, 0.8, widths.y)
	draw_circle(Vector2.ZERO, maxf(widths.x * 0.9, 0.8), hub_color)


func _hand(share: float, length: float, width: float) -> void:
	var tip := Vector2.from_angle(share * TAU - PI * 0.5) * radius * length
	draw_line(Vector2.ZERO, Vector2(-tip.x, tip.y) if is_mirrored else tip, color, width)
