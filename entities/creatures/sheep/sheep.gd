class_name Sheep
extends CharacterBody2D
## Sheep - ein Schaf, das man mit Lärm treibt (L2a).
##
## Es grast auf seiner Weide (meadow). Hört es ein Geräusch (EventBus.noise_made), etwa einen
## Wurfstern, der vorbeisurrt oder aufschlägt, zuckt es zusammen und rennt davon: weg vom
## Geräusch, run_tiles weit, um Hindernisse herum und nie über den Rand der Weide. Solange es
## rennt, hört es nichts - ein Wurf, ein Lauf. Wirft man links vorbei, läuft es nach rechts.
## Ist sein Pferch (pen) offen und das Gatter nah und ungefähr in Laufrichtung, rennt es
## hinein und ist daheim: Es meldet came_home - darauf hört sein MissionCue - und bleibt
## dort. Das merkt sich sein Kind Persistent.
## Vor Menschen hat es keine Angst und hält niemanden auf. Ein Treffer tut ihm nichts, der
## Wurfstern bleibt in der Wolle hängen.
## Wohin es läuft, entscheidet nur es selbst - auch später im Mehrspieler.
## Werte: data/creatures/sheep.tres.
##
## Abschalten: Knoten löschen.

## Es ist erschrocken und rennt gleich los.
signal startled
## Es ist im Pferch.
signal came_home
## Das merkt sich Persistent.
signal progress_changed

enum Mode { GRAZE, STROLL, STARTLED, RUN, ENTER }
## Anzeigenamen der Zustände, in der Reihenfolge von Mode.
const MODE_NAMES: Array[String] = ["grast", "spaziert", "zuckt zusammen", "rennt davon", "rennt in den Pferch"]
## Ausweichwinkel auf der Flucht, in Grad: Der erste freie Weg, der weit genug führt, gilt.
const TURNS: Array[float] = [0.0, 20.0, -20.0, 40.0, -40.0, 60.0, -60.0, 85.0, -85.0]
## In solchen Schritten sieht es nach, ob der Weg auf der Weide bleibt, in Pixeln.
const STEP := 6.0
## Ab so wenigen Pixeln ist ein Punkt erreicht.
const ARRIVE_DISTANCE := 1.5

## Werte-Datei.
@export var settings: SheepSettings
## Die Weide - darüber hinaus läuft es nie. Leer: überallhin.
@export var meadow: Territory
## Der Pferch, in den es gehört. Leer: Es hat keinen.
@export var pen: SheepPen

## Blickrichtung - so zeigt sein CharacterView, wohin es schaut.
var facing := Vector2.LEFT
var mode := Mode.GRAZE
## Ist es im Pferch?
var is_home := false

var _goal := Vector2.ZERO
# Wegpunkte zurück auf die Weide; leer: Es läuft geradewegs.
var _way := PackedVector2Array()
var _timer := 0.0
var _run_left := 0.0
var _fright := Vector2.ZERO
# Beim Hineinlaufen: erst das Gatter, dann der Platz dahinter.
var _is_past_gate := false
var _hop: Tween

@onready var _view := get_node_or_null("CharacterView") as Node2D
@onready var _view_rest := _view.position if _view != null else Vector2.ZERO
@onready var _hurtbox := get_node_or_null("Hurtbox") as Hurtbox
@onready var _health := get_node_or_null("Health") as Health


func _ready() -> void:
	if settings == null:
		push_warning("Sheep %s: keine Werte-Datei gesetzt, nutze Standardwerte." % name)
		settings = SheepSettings.new()
	facing = Vector2.LEFT if randf() < 0.5 else Vector2.RIGHT
	_timer = randf_range(0.0, settings.graze_max)
	EventBus.noise_made.connect(_on_noise_made)
	if _hurtbox != null:
		_hurtbox.hit_received.connect(_on_hit)
	_report.call_deferred()


func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
	match mode:
		Mode.GRAZE:
			_timer -= delta
			if _timer <= 0.0:
				_begin_stroll()
		Mode.STROLL:
			_run_left -= delta
			if _go(settings.stroll_speed) or _run_left <= 0.0:
				_begin_graze()
		Mode.STARTLED:
			_timer -= delta
			if _timer <= 0.0:
				_begin_run()
		Mode.RUN:
			_run_left -= delta
			if _go(settings.run_speed) or _run_left <= 0.0:
				_begin_graze(settings.calm_time)
		Mode.ENTER:
			_enter(delta)


## Erschrickt vor etwas am Ort origin und rennt davon - wenn es nicht schon rennt oder daheim ist.
func startle(origin: Vector2) -> void:
	if is_home or mode == Mode.STARTLED or mode == Mode.RUN or mode == Mode.ENTER:
		return
	_fright = origin
	_timer = settings.startle_time
	_set_mode(Mode.STARTLED)
	_jump()
	startled.emit()


## Zeigt ein Tipp noch dorthin? Nur, solange es draußen ist.
func is_hint_target() -> bool:
	return not is_home


func get_saved_state() -> Dictionary:
	return {"home": true} if is_home else {}


## Schon daheim: Es steht gleich im Pferch.
func apply_saved_state(data: Dictionary) -> void:
	if data.get("home") != true:
		return
	is_home = true
	_settle.call_deferred()


# --- Grasen --------------------------------------------------------------------------------------
func _begin_graze(at_least := 0.0) -> void:
	_timer = maxf(randf_range(settings.graze_min, maxf(settings.graze_min, settings.graze_max)), at_least)
	_set_mode(Mode.GRAZE)


func _begin_stroll() -> void:
	if not _is_on_meadow():
		_return_to_meadow(settings.stroll_speed, Mode.STROLL)
		return
	var goal := pen.random_place() if is_home and pen != null else global_position + Vector2.from_angle(randf() * TAU) * randf_range(0.4, 1.0) * settings.stroll_distance
	var way := goal - global_position
	if way.length() < 2.0:
		_begin_graze()
		return
	var length := minf(way.length(), settings.stroll_distance)
	_goal = global_position + way.normalized() * _free_length(way.normalized(), length)
	_run_left = 1.0 + length / maxf(settings.stroll_speed, 1.0)
	_set_mode(Mode.STROLL)


# --- Erschrecken -----------------------------------------------------------------------------------
func _on_noise_made(origin: Vector2, reach: float, _maker: Node) -> void:
	if global_position.distance_to(origin) <= reach:
		startle(origin)


func _on_hit(_damage: float, direction: Vector2) -> void:
	if _health != null:
		# Ein Schreck, keine Wunde.
		_health.reset.call_deferred()
	startle(global_position - direction * 8.0)


func _begin_run() -> void:
	var away := global_position - _fright
	away = away.normalized() if away.length() > 0.5 else Vector2.from_angle(randf() * TAU)
	if _sees_gate(away):
		_is_past_gate = false
		_goal = pen.get_entrance()
		_set_mode(Mode.ENTER)
		return
	if not _is_on_meadow():
		_return_to_meadow(settings.run_speed, Mode.RUN)
		return
	var length := ViewSettings.tiles(settings.run_tiles)
	var best := away
	var best_length := 0.0
	var best_score := -1.0
	for turn in TURNS:
		var direction := away.rotated(deg_to_rad(turn))
		var free := _free_length(direction, length)
		# Weit kommen zählt am meisten, geradeaus ein wenig.
		var score := free / length - absf(turn) / 400.0
		if score > best_score:
			best_score = score
			best = direction
			best_length = free
	_goal = global_position + best * best_length
	_run_left = 0.3 + best_length / maxf(settings.run_speed, 1.0)
	_set_mode(Mode.RUN)


# Liegt das offene Gatter nah genug und ungefähr in Fluchtrichtung?
func _sees_gate(away: Vector2) -> bool:
	if pen == null or not pen.is_open():
		return false
	var way := pen.get_entrance() - global_position
	if way.length() > ViewSettings.tiles(settings.gate_tiles):
		return false
	return absf(rad_to_deg(away.angle_to(way))) <= settings.gate_angle and _free_length(way.normalized(), way.length()) >= way.length() - 6.0


func _is_on_meadow() -> bool:
	return is_home or meadow == null or meadow.contains(global_position)


# Steht es neben der Weide, etwa weil es im Level dort liegt, geht es zuerst dorthin zurück - auf
# dem Weg, den die Wegfindung kennt, sonst geradewegs.
func _return_to_meadow(speed: float, new_mode: Mode) -> void:
	var there := meadow.random_point()
	_way = NavigationServer2D.map_get_path(get_world_2d().navigation_map, global_position, there, true)
	_goal = there if _way.is_empty() else _way[0]
	_run_left = 2.0 + 2.0 * global_position.distance_to(there) / maxf(speed, 1.0)
	_set_mode(new_mode)


# So weit ist der Weg in diese Richtung frei: ohne Hindernis und auf der Weide.
func _free_length(direction: Vector2, length: float) -> float:
	var free := length
	var hit := move_and_collide(direction * length, true)
	if hit != null:
		free = maxf(hit.get_travel().length() - 1.0, 0.0)
	if is_home or meadow == null:
		return free
	var along := STEP
	while along <= free:
		if not meadow.contains(global_position + direction * along):
			return maxf(along - STEP, 0.0)
		along += STEP
	return free


# --- In den Pferch ------------------------------------------------------------------------------------
# Durch das Gatter läuft es ohne Kollision, damit es an keinem Pfosten hängen bleibt.
func _enter(delta: float) -> void:
	var way := _goal - global_position
	if way.length() > 0.5:
		facing = way.normalized()
	velocity = facing * settings.run_speed
	global_position = global_position.move_toward(_goal, settings.run_speed * delta)
	if global_position.distance_to(_goal) > ARRIVE_DISTANCE:
		return
	if not _is_past_gate:
		_is_past_gate = true
		_goal = pen.random_place()
		return
	is_home = true
	pen.welcome(self)
	_begin_graze()
	came_home.emit()
	progress_changed.emit()


func _settle() -> void:
	if pen == null:
		return
	global_position = pen.random_place()
	pen.welcome(self)


# --- Bewegen und Bild ------------------------------------------------------------------------------------
# Geht auf das Ziel zu; liefert true, sobald es dort ist.
func _go(speed: float) -> bool:
	var way := _goal - global_position
	if way.length() <= ARRIVE_DISTANCE:
		if _way.is_empty() or _is_on_meadow():
			_way.clear()
			return true
		_goal = _way[0]
		_way.remove_at(0)
		return false
	facing = way.normalized()
	velocity = facing * speed
	var before := global_position
	var was_on_meadow := _is_on_meadow()
	move_and_slide()
	if was_on_meadow and not _is_on_meadow():
		# An einem Hindernis entlanggerutscht und dabei von der Weide: bis hierher, nicht weiter.
		global_position = before
		return true
	return false


func _jump() -> void:
	if _view == null:
		return
	if _hop != null and _hop.is_valid():
		_hop.kill()
	_view.position = _view_rest
	_hop = create_tween()
	_hop.tween_property(_view, "position:y", _view_rest.y - settings.hop_height, settings.startle_time * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_hop.tween_property(_view, "position:y", _view_rest.y, settings.startle_time * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _set_mode(new_mode: Mode) -> void:
	mode = new_mode
	_report()


func _report() -> void:
	EventBus.debug_value_changed.emit(String(name), MODE_NAMES[mode] + (" (daheim)" if is_home else ""))
