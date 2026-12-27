class_name MagnetCrane
extends Node2D
## MagnetCrane - ein Kran mit Magnet, der Leuten nachfährt und Schrott fallen lässt (L4a).
##
## Er bedient ein Feld (yard_size), sein Ort ist dessen linke obere Ecke. Links und rechts laufen
## seine Beine auf Schienen, dazwischen liegt der Balken mit der Laufkatze. Steht eine Figur im
## Feld, fährt er ihr nach. Ist er über ihr, liegt am Boden ein roter Kreis, der sich füllt; am
## Anfang folgt der ihr noch, dann bleibt er liegen (track_share). Ist er voll, fällt der Schrott:
## Wer noch mit den Füßen im Kreis steht, nimmt Schaden und wird weggestoßen. Danach holt der
## Magnet den Schrott wieder herauf - die Zeit, um sich umzusehen.
## Ist niemand da, fährt er langsam zurück nach home_spot.
##
## Der Stun hält ihn an (Kind "Stunnable", es wandert mit dem Magneten mit). Was stillsteht, hält
## nichts fest: Der Schrott fällt gleich herunter, und zwar ohne jemandem zu schaden.
## Der Schaden läuft wie bei jeder Waffe über Hitbox, Hurtbox und Health. Wem er nachfährt und
## wen er trifft, entscheidet nur er - auch später im Mehrspieler: Er nimmt die nächste Figur.
## Werte: data/world/magnet_crane.tres.
##
## Abschalten: Knoten löschen - auf dem Schrottplatz fällt nichts mehr vom Himmel.

## Er lässt den Schrott fallen, auf diese Stelle.
signal dropped(at: Vector2)
## Der Schrott ist aufgeschlagen.
signal struck(at: Vector2)
## Der Stun hat ihm die Last genommen.
signal load_lost

enum Phase { FOLLOW, AIM, REST, LOWER, LIFT, STILL }
enum Cargo { HELD, FALLING, LYING }

## Anzeigenamen für die Debug-Anzeige, in der Reihenfolge von Phase.
const PHASE_NAMES: Array[String] = ["fährt", "zielt", "wartet", "senkt", "hebt", "steht still"]
## So breit ist der Kreis im Bild, in Pixeln der Welt von der Mitte aus.
const PICTURE_RADIUS := 15.5
## Die halbe Breite der Trefferzone einer Figur: Um so viel ist die Hitbox kleiner als der Kreis.
const BODY_HALF := 5.0
## Zeichenebene von allem, was über den Köpfen ist.
const UPPER_Z_INDEX := 20
## Zeichenebene von Schatten und Kreis: flach auf dem Boden.
const GROUND_Z_INDEX := -4
## So weit greift der Magnet über den Schrott.
const GRIP := 5.0

## Werte-Datei.
@export var settings: MagnetCraneSettings
## Größe seines Felds, in Pixeln, von seinem Ort nach rechts unten.
@export var yard_size := Vector2(320.0, 200.0)
## Dort steht er, wenn niemand da ist, vom Ort des Krans aus.
@export var home_spot := Vector2(160.0, 40.0)
## Die Bilder des Kreises, nebeneinander: Er füllt sich.
@export var ring_sheet: Texture2D
@export_range(1, 32) var ring_frames := 8
## Staub beim Aufschlag.
@export var crash: EffectData

## Was er gerade tut.
var phase := Phase.FOLLOW

var _spot := Vector2.ZERO
var _clock := 0.0
var _height := 0.0
var _cargo := Cargo.HELD
var _cargo_height := 0.0
var _drop_height := 0.0
var _drop_spot := Vector2.ZERO
var _drop_clock := 0.0
var _is_sharp := false
var _strike_left := 0.0
var _swing := 0.0
var _swing_speed := 0.0

@onready var _leg_left := get_node_or_null("LegLeft") as Sprite2D
@onready var _leg_right := get_node_or_null("LegRight") as Sprite2D
@onready var _beam := get_node_or_null("Upper/Beam") as Sprite2D
@onready var _trolley := get_node_or_null("Upper/Trolley") as Sprite2D
@onready var _cable := get_node_or_null("Upper/Cable") as Line2D
@onready var _magnet := get_node_or_null("Upper/Magnet") as Sprite2D
@onready var _lump := get_node_or_null("Lump") as Sprite2D
@onready var _floor := get_node_or_null("Floor") as Node2D
@onready var _hitbox := get_node_or_null("Hitbox") as Hitbox
@onready var _shape := get_node_or_null("Hitbox/CollisionShape2D") as CollisionShape2D
@onready var _stunnable := get_node_or_null("Stunnable") as Stunnable


func _ready() -> void:
	if settings == null:
		push_warning("MagnetCrane: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = MagnetCraneSettings.new()
	_spot = home_spot.clamp(Vector2.ZERO, yard_size)
	_height = settings.high
	if _beam != null and _beam.texture != null:
		_beam.region_rect = Rect2(0.0, 0.0, yard_size.x / _beam.scale.x, _beam.texture.get_height())
	if _floor != null:
		_floor.draw.connect(_draw_floor)
	if _stunnable != null:
		_stunnable.stunned.connect(_on_stunned)
		_stunnable.recovered.connect(_on_recovered)
	_build_hitbox()
	_place()
	_report.call_deferred()


func _physics_process(delta: float) -> void:
	_clock += delta
	match phase:
		Phase.FOLLOW:
			_follow(delta)
		Phase.AIM:
			if _clock < settings.aim_time * settings.track_share:
				_drive_to(_nearest_player(), delta)
			if _clock >= settings.aim_time:
				_drop(true)
				_set_phase(Phase.REST)
		Phase.REST:
			if _cargo == Cargo.LYING and _clock >= settings.rest_time:
				_set_phase(Phase.LOWER)
		Phase.LOWER:
			_lower(delta)
		Phase.LIFT:
			_height = lerpf(settings.low, settings.high, minf(_clock / settings.lift_time, 1.0))
			if _clock >= settings.lift_time:
				_set_phase(Phase.FOLLOW)
	_move_cargo(delta)
	_sway(delta)
	_place()


## Die Stelle am Boden unter dem Magneten, in der Welt.
func get_spot() -> Vector2:
	return to_global(_spot)


## Hängt gerade Schrott am Magneten?
func has_load() -> bool:
	return _cargo == Cargo.HELD


## Liegt diese Stelle der Welt in seinem Feld?
func covers(point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, yard_size).has_point(to_local(point))


func _follow(delta: float) -> void:
	var player := _nearest_player()
	if _drive_to(player, delta) <= settings.aim_distance and player != null:
		_set_phase(Phase.AIM)


# Fährt dorthin, wo diese Figur gleich mit den Füßen steht, ohne Figur nach Hause. Liefert, wie
# weit es noch ist.
func _drive_to(player: Node2D, delta: float) -> float:
	var goal := home_spot
	var speed := settings.home_speed
	if player != null:
		goal = to_local(player.global_position) + Vector2(0.0, BODY_HALF)
		if player is CharacterBody2D:
			goal += (player as CharacterBody2D).velocity * settings.lead_time
		speed = settings.speed
	goal = goal.clamp(Vector2.ZERO, yard_size)
	var before := _spot
	# Brücke und Laufkatze fahren jede für sich.
	_spot.x = move_toward(_spot.x, goal.x, speed * delta)
	_spot.y = move_toward(_spot.y, goal.y, speed * delta)
	_swing_speed -= (_spot.x - before.x) * 0.9
	return _spot.distance_to(goal)


# Der Magnet kommt herunter, dorthin, wo der Schrott liegt.
func _lower(delta: float) -> void:
	_spot.x = move_toward(_spot.x, _drop_spot.x, settings.speed * delta)
	_spot.y = move_toward(_spot.y, _drop_spot.y, settings.speed * delta)
	_height = lerpf(settings.high, settings.low, minf(_clock / settings.lower_time, 1.0))
	if _clock < settings.lower_time or not _spot.is_equal_approx(_drop_spot):
		return
	_cargo = Cargo.HELD
	_set_phase(Phase.LIFT)


# sharp: Es tut weh. Nimmt ihm der Stun die Last, fällt sie harmlos herunter.
func _drop(sharp: bool) -> void:
	if _cargo != Cargo.HELD:
		return
	_cargo = Cargo.FALLING
	_is_sharp = sharp
	_drop_clock = 0.0
	_drop_spot = _spot
	_drop_height = _cargo_height
	if sharp:
		dropped.emit(get_spot())
	else:
		load_lost.emit()


func _move_cargo(delta: float) -> void:
	if _strike_left > 0.0:
		_strike_left -= delta
		if _strike_left <= 0.0 and _hitbox != null:
			_hitbox.deactivate()
	match _cargo:
		Cargo.HELD:
			_cargo_height = maxf(_height - _lump_size() + GRIP, 0.0)
		Cargo.FALLING:
			_drop_clock += delta
			var share := clampf(_drop_clock / settings.fall_time, 0.0, 1.0)
			_cargo_height = _drop_height * (1.0 - share * share)
			if share >= 1.0:
				_land()
		Cargo.LYING:
			_cargo_height = 0.0


func _land() -> void:
	_cargo = Cargo.LYING
	_cargo_height = 0.0
	var at := to_global(_drop_spot)
	OneShotEffect.spawn(crash, at, get_parent())
	EventBus.noise_made.emit(at, ViewSettings.tiles(settings.noise_tiles), self)
	if _is_sharp and _hitbox != null:
		_hitbox.position = _drop_spot
		_hitbox.activate()
		_strike_left = settings.strike_time
	# Erst ab jetzt zählt die Zeit, bis der Magnet kommt.
	if phase == Phase.REST:
		_clock = 0.0
	struck.emit(at)


func _on_stunned(_seconds: float) -> void:
	_drop(false)
	_is_sharp = false
	if _hitbox != null:
		_hitbox.deactivate()
	_set_phase(Phase.STILL)


func _on_recovered() -> void:
	# Liegt der Schrott am Boden, holt er ihn erst wieder herauf.
	_height = maxf(_height, settings.low)
	_set_phase(Phase.FOLLOW if _cargo == Cargo.HELD else Phase.REST)


# --- Bild ----------------------------------------------------------------------------------

# Der Magnet pendelt: Er bleibt beim Losfahren zurück und schwingt nach.
func _sway(delta: float) -> void:
	if phase == Phase.STILL:
		return
	_swing_speed += (-_swing * 46.0 - _swing_speed * 3.2) * delta
	_swing = clampf(_swing + _swing_speed * delta, -7.0, 7.0)


func _place() -> void:
	var top := _spot + Vector2(0.0, -settings.beam_height)
	if _leg_left != null:
		_leg_left.position = Vector2(0.0, _spot.y)
	if _leg_right != null:
		_leg_right.position = Vector2(yard_size.x, _spot.y)
	if _beam != null:
		_beam.position = Vector2(0.0, top.y)
	if _trolley != null:
		_trolley.position = top
	var shake := 0.0
	if phase == Phase.AIM:
		shake = 0.5 if int(_clock * 22.0) % 2 == 0 else -0.5
	var hook := _spot + Vector2(_swing * _height / settings.high + shake, -_height)
	if _magnet != null:
		_magnet.position = hook
		_magnet.frame = 1 if _cargo == Cargo.HELD or phase == Phase.LOWER else 0
	if _cable != null and _magnet != null:
		_cable.points = PackedVector2Array([top + Vector2(0.0, 8.0), hook - Vector2(0.0, _picture_height(_magnet) - 2.0)])
	if _lump != null:
		var at := Vector2(hook.x, _spot.y) if _cargo == Cargo.HELD else _drop_spot
		_lump.position = at
		_lump.offset.y = -_lump.texture.get_height() - _cargo_height / _lump.scale.y
		_lump.z_index = 0 if _cargo == Cargo.LYING else UPPER_Z_INDEX - 1
	if _stunnable != null:
		_stunnable.position = _spot + Vector2(0.0, -_height * 0.7)
	if _floor != null:
		_floor.queue_redraw()


func _picture_height(sprite: Sprite2D) -> float:
	return sprite.texture.get_height() * sprite.scale.y if sprite.texture != null else 0.0


func _lump_size() -> float:
	return _picture_height(_lump) if _lump != null and _lump.texture != null else 0.0


# Schienen, Schatten und der rote Kreis, flach auf dem Boden.
func _draw_floor() -> void:
	for x: float in [0.0, yard_size.x]:
		_floor.draw_rect(Rect2(x - 4.0, -6.0, 8.0, yard_size.y + 12.0), Color(0.16, 0.14, 0.16, 0.55))
		_floor.draw_rect(Rect2(x - 1.5, -6.0, 3.0, yard_size.y + 12.0), Color(0.44, 0.48, 0.54))
		_floor.draw_rect(Rect2(x - 1.5, -6.0, 1.0, yard_size.y + 12.0), Color(0.74, 0.78, 0.8))
	var under := _spot if _cargo == Cargo.HELD else _drop_spot
	_draw_shadow(_spot, 13.0, 0.2)
	if _cargo != Cargo.LYING:
		_draw_shadow(under, 12.0, 0.26)
	if phase == Phase.AIM or (_cargo == Cargo.FALLING and _is_sharp):
		_draw_ring(clampf(_clock / settings.aim_time, 0.0, 1.0) if phase == Phase.AIM else 1.0)


func _draw_shadow(at: Vector2, radius: float, alpha: float) -> void:
	_floor.draw_set_transform(at, 0.0, Vector2(1.0, 0.45))
	_floor.draw_circle(Vector2.ZERO, radius, Color(0.0, 0.0, 0.0, alpha))
	_floor.draw_set_transform(Vector2.ZERO)


func _draw_ring(progress: float) -> void:
	if ring_sheet == null:
		return
	var at := _drop_spot if _cargo == Cargo.FALLING else _spot
	var cell := Vector2(ring_sheet.get_width() / float(ring_frames), ring_sheet.get_height())
	var index := mini(int(progress * ring_frames), ring_frames - 1)
	var size := cell * 0.5 * settings.radius / PICTURE_RADIUS
	_floor.draw_texture_rect_region(ring_sheet, Rect2(at - size * 0.5, size), Rect2(Vector2(cell.x * index, 0.0), cell))


# --- Hilfen --------------------------------------------------------------------------------

# Eine flache Fläche, so groß wie der Kreis ohne die halbe Breite einer Figur: Es zählt, wo die
# Füße stehen. Wie beim BoulderStrike.
func _build_hitbox() -> void:
	if _hitbox == null or _shape == null:
		return
	_hitbox.damage = settings.damage
	_hitbox.knockback = settings.knockback
	_hitbox.knockback_time = settings.knockback_time
	var half := Vector2(maxf(settings.radius - BODY_HALF, 1.0), maxf(settings.radius * settings.flatness - BODY_HALF, 1.0))
	var points := PackedVector2Array()
	for index in 12:
		points.append(Vector2.from_angle(TAU * index / 12.0) * half)
	var shape := ConvexPolygonShape2D.new()
	shape.points = points
	_shape.shape = shape
	_shape.position = Vector2(0.0, -BODY_HALF)


func _nearest_player() -> Node2D:
	var best: Node2D = null
	var best_gap := INF
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player == null or player.get("is_dead") == true or Perception.is_out_of_sight(player) or not covers(player.global_position):
			continue
		var gap := get_spot().distance_to(player.global_position)
		if gap < best_gap:
			best = player
			best_gap = gap
	return best


func _set_phase(next: Phase) -> void:
	phase = next
	_clock = 0.0
	_report()


func _report() -> void:
	EventBus.debug_value_changed.emit(String(name), PHASE_NAMES[phase])
