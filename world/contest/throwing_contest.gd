class_name ThrowingContest
extends Node2D
## ThrowingContest - das Wettwerfen gegen Herkules (L2b).
##
## Er leitet einen Wettkampf: start(player) stellt die Figur an die Wurflinie (start_spot) und
## zählt herunter, dann fahren die Scheiben (Kinder von Targets, je ein ThrowTarget) duration
## Sekunden lang, und wer am Ende mehr Punkte hat, gewinnt.
## Jeder Treffer ist ein Punkt, die goldene Scheibe (Golden) zählt mehr und zeigt sich nur ab
## und zu. Wirft die Figur daneben, verliert sie Punkte (miss_points, 27.12.2026), aber nie unter
## null; das merkt sein Kind MissWatch. Ein Krug ist nicht daneben. Steht es am Ende unentschieden,
## entscheidet der nächste Treffer, und danebenwerfen kostet nichts mehr.
## Der Gegner steht bei hand: Alle paar Sekunden wirft er auf eine Scheibe, die noch steht. Er
## trifft nicht immer, und ist die Figur schneller, wirft er ins Leere. Liegt er zurück, beeilt
## er sich; führt er weit, gibt er an (boasted). Nach jeder Niederlage der Figur lässt er
## etwas nach (losses).
## In der zweiten Hälfte schummelt er: Er wirft Krüge in die Bahn (cheated). Sie stehen im Weg,
## bis ein Wurf sie zerbricht.
## Solange es läuft, ruht der Blick auf camera_spot. Was hinter der Linie (sweep) liegen
## bleibt, sammeln die Helfer ein; nach dem Ende hat die Figur so viele Wurfsterne wie vorher,
## mindestens aber start_ammo. Verlässt sie ihren Platz (area) oder stirbt sie, ist es abgebrochen.
## Der Stand geht über EventBus.contest_changed und contest_called an die Anzeige. Wer
## gewonnen hat, entscheidet nur dieser Knoten - auch später im Mehrspieler.
## Werte: data/world/contest.tres.
##
## Abschalten: Knoten löschen - Herkules hat nichts anzubieten.

## Er beginnt.
signal started(player: Node2D)
## Es geht los: Die Scheiben stehen auf.
signal opened
## Jemand hat getroffen: die Figur (by_player) oder der Gegner, bei at.
signal scored(by_player: bool, points: int, at: Vector2)
## Die Figur hat danebengeworfen und so viele Punkte verloren; der Wurf endete bei at (27.12.2026).
signal penalized(points: int, at: Vector2)
## Der Gegner wirft - dorthin.
signal rival_threw(at: Vector2)
## Der Gegner gibt an, statt zu werfen.
signal boasted
## Der Gegner hat einen Krug in die Bahn geworfen; er landet bei at.
signal cheated(at: Vector2)
## Es ist vorbei. won: Die Figur hat gewonnen.
signal finished(won: bool)
## Die Figur hat gewonnen - darauf hört ein MissionCue.
signal won
## Abgebrochen: Die Figur ist weggelaufen oder gestorben.
signal cancelled

enum Phase { IDLE, PLACING, COUNTDOWN, RUNNING, DECIDER, OVER }

## Ebene der Pickups: Ebene 7 "pickup".
const PICKUP_MASK := 64
## Höchstens so viele sammeln die Helfer auf einmal ein.
const MAX_SWEPT := 64
## Namen der Phasen für die Debug-Anzeige.
const PHASE_NAMES: Array[String] = ["-", "An die Linie", "Zählt", "Läuft", "Entscheidung", "Vorbei"]
## So lange wartet er höchstens darauf, dass die Figur an der Linie steht, in Sekunden.
const PLACE_LIMIT := 2.0

## Werte-Datei.
@export var settings: ContestSettings
## So heißt der Gegner in der Anzeige.
@export var rival_name := "Herkules"
## Von hier wirft er: die Figur des Gegners.
@export var hand: Node2D
## Korb, aus dem die Figur am Anfang genug bekommt.
@export var basket: AmmoBasket
## Hier darf die Figur stehen. Leer: überall.
@export var area: Territory
## Hierhin stellt er die Figur am Anfang, mit kurzer Blende. Leer: Sie bleibt, wo sie ist.
@export var start_spot: Node2D
## Die Bahn: Hier landen die Krüge.
@export var lane: Territory
## Hier sammeln die Helfer auf, was liegen bleibt: alles hinter der Wurflinie. Leer: nichts.
@export var sweep: Territory
## Dorthin blickt die Kamera, solange es läuft. Leer: Sie folgt der Figur.
@export var camera_spot: Node2D
@export_group("Szenen")
## Der Krug, der im Weg steht (Destructible).
@export var jug_scene: PackedScene
## Der Krug im Flug (Boulder).
@export var flying_jug_scene: PackedScene
## Bild vom Wurf des Gegners.
@export var throw_texture: Texture2D
## Bildpunkte dieses Bilds je Pixel der Welt.
@export_range(1, 20) var throw_density := 2

## Was gerade geschieht.
var phase := Phase.IDLE
## Punkte der Figur.
var own_points := 0
## Punkte des Gegners.
var rival_points := 0
## So oft hat die Figur schon verloren.
var losses := 0
## Sekunden bis zum Ende.
var time_left := 0.0

var _player: Node2D
var _player_id := 0
var _targets: Array[ThrowTarget] = []
var _golden: ThrowTarget
var _misses: MissWatch
var _jugs: Array[Node2D] = []
var _clock := 0.0
var _called := 0
var _rival_wait := 0.0
var _boast_left := 0.0
var _jug_wait := 0.0
var _golden_wait := 0.0
var _golden_left := 0.0
var _sweep_wait := 0.0
# Trifft gerade der Gegner? Sonst zählt ein Treffer für die Figur.
var _rival_hits := false
var _stock := 0
var _result := false


func _ready() -> void:
	if settings == null:
		push_warning("ThrowingContest: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = ContestSettings.new()
	var holder := get_node_or_null("Targets")
	if holder != null:
		for child in holder.get_children():
			var target := child as ThrowTarget
			if target != null:
				_targets.append(target)
				target.struck.connect(_on_struck.bind(target))
	_golden = get_node_or_null("Golden") as ThrowTarget
	if _golden != null:
		_golden.struck.connect(_on_struck.bind(_golden))
	_misses = get_node_or_null("MissWatch") as MissWatch
	if _misses != null:
		_misses.missed.connect(_on_missed)
	EventBus.player_teleported.connect(_on_player_teleported)
	_show_golden.call_deferred(false)


func _physics_process(delta: float) -> void:
	if phase == Phase.IDLE:
		return
	if phase != Phase.OVER and phase != Phase.PLACING and _has_left():
		_cancel()
		return
	_clock += delta
	match phase:
		Phase.PLACING:
			if _clock >= PLACE_LIMIT:
				_begin_count()
		Phase.COUNTDOWN:
			_count_down()
		Phase.RUNNING:
			time_left = maxf(time_left - delta, 0.0)
			_run(delta)
			if time_left <= 0.0:
				_check_end()
		Phase.DECIDER:
			_run(delta)
		Phase.OVER:
			if _clock >= settings.end_pause:
				_close()
	_report()


## Läuft gerade einer?
func is_running() -> bool:
	return phase != Phase.IDLE


## Beginnt mit dieser Figur; liefert, ob es ging.
func start(player: Node2D) -> bool:
	if is_running() or not is_instance_valid(player) or _targets.is_empty():
		return false
	_player = player
	var id: Variant = player.get("player_id")
	_player_id = int(id) if id is int else 0
	own_points = 0
	rival_points = 0
	time_left = settings.duration
	_clock = 0.0
	_called = 0
	_rival_wait = _next_pause() * 0.6
	_boast_left = 0.0
	_jug_wait = settings.jug_pause * 0.3
	_golden_wait = settings.golden_pause
	_golden_left = 0.0
	_sweep_wait = 0.0
	var carried := _count_ammo()
	_stock = maxi(carried, settings.start_ammo)
	if basket != null:
		var amount := _stock - carried
		if amount > 0:
			EventBus.loot_granted.emit(basket.ammo, amount, basket.global_position, player)
	started.emit(player)
	if start_spot == null or EventBus.teleport_requested.get_connections().is_empty():
		_begin_count()
		return true
	# Weiter geht es, sobald sie dort steht (player_teleported).
	phase = Phase.PLACING
	EventBus.teleport_requested.emit(_player_id, start_spot.global_position)
	return true


func _begin_count() -> void:
	phase = Phase.COUNTDOWN
	_clock = 0.0
	for target in _targets:
		target.up_after = 0.0
		target.knock_down()
	if camera_spot != null:
		EventBus.camera_focus_changed.emit(_player_id, camera_spot.global_position, true)


## Der Vorsprung des Gegners; unter 0 liegt er zurück.
func rival_lead() -> int:
	return rival_points - own_points


func _count_down() -> void:
	var step := int(_clock) + 1
	if step == _called:
		return
	_called = step
	if step <= settings.countdown:
		_call(str(settings.countdown - step + 1))
		return
	_call("Los!")
	phase = Phase.RUNNING
	for target in _targets:
		target.up_after = settings.down_time
		target.stand_up()
	if is_instance_valid(_misses):
		_misses.watch(_player)
	opened.emit()


func _run(delta: float) -> void:
	_run_golden(delta)
	_run_rival(delta)
	_sweep_wait -= delta
	if _sweep_wait <= 0.0:
		_sweep_wait = 1.5
		_sweep_lane()
	if phase != Phase.RUNNING or time_left > settings.duration * (1.0 - settings.cheat_from):
		return
	_jug_wait -= delta
	if _jug_wait <= 0.0:
		_jug_wait = settings.jug_pause * randf_range(0.8, 1.2)
		_throw_jug()


# --- Der Gegner --------------------------------------------------------------------------

func _run_rival(delta: float) -> void:
	if hand == null:
		return
	if _boast_left > 0.0:
		_boast_left -= delta
		return
	_rival_wait -= delta
	if _rival_wait > 0.0:
		return
	if phase == Phase.RUNNING and rival_lead() >= settings.boast_lead and randf() < 0.6:
		_boast_left = settings.boast_time
		_rival_wait = 0.3
		boasted.emit()
		return
	var target := _pick_target()
	if target == null:
		_rival_wait = 0.3
		return
	_rival_wait = _next_pause()
	var is_hit := randf() < settings.hit_chance
	var offset := Vector2(0.0, -14.0)
	if not is_hit:
		offset += Vector2(18.0 if randf() < 0.5 else -18.0, -10.0)
	var flight := ContestThrow.new()
	flight.texture = throw_texture
	flight.scale = Vector2.ONE / float(maxi(throw_density, 1))
	add_child(flight)
	var gap := hand.global_position.distance_to(target.global_position)
	flight.arrived.connect(_on_rival_arrived.bind(target, is_hit))
	flight.launch(hand.global_position, target, offset, gap / settings.throw_speed)
	rival_threw.emit(target.global_position)


# So lange bis zu seinem nächsten Wurf: nach Punktestand, mit etwas Zufall. Nach jeder
# Niederlage der Figur wird er langsamer und holt auch nicht mehr so eifrig auf.
func _next_pause() -> float:
	var easing := minf(float(losses) * settings.ease_per_loss, settings.ease_max)
	var hurry := lerpf(settings.behind_factor, 1.0, minf(easing * 1.6, 1.0))
	var share := clampf(float(rival_lead()) / float(settings.lead_range), -1.0, 1.0)
	var factor := lerpf(1.0, settings.ahead_factor, share) if share > 0.0 else lerpf(1.0, hurry, -share)
	return settings.throw_pause * factor * (1.0 + easing) * randf_range(1.0 - settings.throw_spread, 1.0 + settings.throw_spread)


# Eine Scheibe, die steht. Die goldene überlässt er meistens der Figur.
func _pick_target() -> ThrowTarget:
	if _golden_left > 0.0 and not _golden.is_down and randf() < 0.25:
		return _golden
	var standing: Array[ThrowTarget] = []
	for target in _targets:
		if not target.is_down:
			standing.append(target)
	return standing.pick_random() if not standing.is_empty() else null


func _on_rival_arrived(target: ThrowTarget, is_hit: bool) -> void:
	if not is_hit or not is_instance_valid(target) or target.is_down:
		return
	if phase != Phase.RUNNING and phase != Phase.DECIDER:
		return
	_rival_hits = true
	target.knock_down()
	_rival_hits = false


# --- Punkte ------------------------------------------------------------------------------

func _on_struck(target: ThrowTarget) -> void:
	if phase != Phase.RUNNING and phase != Phase.DECIDER:
		return
	var points := settings.golden_points if target == _golden else 1
	if _rival_hits:
		rival_points += points
		_excuse(target)
	else:
		own_points += points
	if target == _golden:
		_golden_left = minf(_golden_left, 0.5)
	scored.emit(not _rival_hits, points, target.global_position)
	if phase == Phase.DECIDER:
		_check_end()


# Daneben: nie unter null, und in der Entscheidung zählt nur noch der nächste Treffer.
func _on_missed(at: Vector2) -> void:
	var points := mini(settings.miss_points, own_points)
	if phase != Phase.RUNNING or points <= 0:
		return
	own_points -= points
	penalized.emit(points, at)


# Diese Scheibe ist weg, ehe ein Wurf der Figur dort war, der schon fliegt.
func _excuse(target: ThrowTarget) -> void:
	if is_instance_valid(_misses):
		_misses.excuse(target)


func _check_end() -> void:
	if is_instance_valid(_misses):
		_misses.stop()
	if own_points == rival_points:
		if phase != Phase.DECIDER:
			phase = Phase.DECIDER
			_call("Gleichstand! Der nächste Treffer zählt!")
		return
	_result = own_points > rival_points
	phase = Phase.OVER
	_clock = 0.0
	_call("Schluss!")
	_show_golden(false)
	for target in _targets:
		target.up_after = 0.0
		target.knock_down()


func _close() -> void:
	var has_won := _result
	if not has_won:
		losses += 1
	_clear()
	finished.emit(has_won)
	if has_won:
		won.emit()


func _cancel() -> void:
	_clear()
	cancelled.emit()


# Räumt die Bahn, gibt den Blick frei und die Wurfsterne zurück.
func _clear() -> void:
	phase = Phase.IDLE
	if is_instance_valid(_misses):
		_misses.stop()
	_return_ammo()
	_show_golden(false)
	for target in _targets:
		target.up_after = settings.down_time
		target.stand_up()
	for jug in _jugs:
		if is_instance_valid(jug):
			jug.queue_free()
	_jugs.clear()
	_sweep_lane()
	EventBus.contest_changed.emit(_player_id, 0, "", 0, 0.0, false)
	if camera_spot != null:
		EventBus.camera_focus_changed.emit(_player_id, camera_spot.global_position, false)
	_report()


# --- Krüge und goldene Scheibe -----------------------------------------------------------

# Er landet vor einer Scheibe, die steht - genau dort, wo die Figur gerade hinwerfen will.
func _throw_jug() -> void:
	_jugs = _jugs.filter(func(jug: Variant) -> bool: return is_instance_valid(jug) and jug.get("is_on") != true)
	if flying_jug_scene == null or jug_scene == null or lane == null or hand == null or _jugs.size() >= settings.jug_limit:
		return
	var at := lane.random_point()
	var target := _pick_target()
	if target != null and is_instance_valid(_player):
		var wanted := _player.global_position.lerp(target.global_position, 0.55)
		if lane.contains(wanted):
			at = wanted
	for jug in _jugs:
		if jug.global_position.distance_to(at) < 18.0:
			return
	var flight := flying_jug_scene.instantiate() as Boulder
	if flight == null:
		push_warning("ThrowingContest: Die Wurzel des fliegenden Krugs ist kein Boulder.")
		return
	add_child(flight)
	flight.landed.connect(_on_jug_landed)
	flight.launch(hand.global_position, at)
	cheated.emit(at)


func _on_jug_landed(at: Vector2) -> void:
	if phase != Phase.RUNNING and phase != Phase.DECIDER:
		return
	var jug := jug_scene.instantiate() as Node2D
	if jug == null:
		return
	add_child(jug)
	jug.global_position = at
	_jugs.append(jug)


func _run_golden(delta: float) -> void:
	if _golden == null:
		return
	if _golden_left > 0.0:
		_golden_left -= delta
		if _golden_left <= 0.0:
			if not _golden.is_down:
				_excuse(_golden)
			_show_golden(false)
		return
	_golden_wait -= delta
	if _golden_wait <= 0.0:
		_golden_wait = settings.golden_pause
		_golden_left = settings.golden_time
		_show_golden(true)


func _show_golden(is_shown: bool) -> void:
	if _golden == null:
		return
	if not is_shown:
		_golden_left = 0.0
	_golden.visible = is_shown
	_golden.process_mode = Node.PROCESS_MODE_INHERIT if is_shown else Node.PROCESS_MODE_DISABLED
	var hurtbox := _golden.get_node_or_null("Hurtbox") as Hurtbox
	if is_shown:
		_golden.stand_up()
	if hurtbox != null:
		hurtbox.set_deferred("monitorable", is_shown)


# --- Wurfsterne --------------------------------------------------------------------------

# Was hinter der Linie liegt, kommt weg - von selbst käme niemand mehr daran.
func _sweep_lane() -> void:
	if sweep == null:
		return
	var bounds := sweep.get_bounds()
	var box := RectangleShape2D.new()
	box.size = bounds.size
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = box
	query.transform = Transform2D(0.0, bounds.get_center())
	query.collision_mask = PICKUP_MASK
	query.collide_with_areas = true
	query.collide_with_bodies = false
	for hit in get_world_2d().direct_space_state.intersect_shape(query, MAX_SWEPT):
		var pickup := hit["collider"] as Pickup
		if pickup != null and pickup.can_collect() and sweep.contains(pickup.global_position):
			pickup.queue_free()


func _count_ammo() -> int:
	if basket == null or basket.ammo == null or not is_instance_valid(_player):
		return 0
	var inventory := _player.get_node_or_null("Inventory") as Inventory
	return inventory.count(basket.ammo) if inventory != null else 0


func _return_ammo() -> void:
	if basket == null or basket.ammo == null:
		return
	if not is_instance_valid(_player) or _player.get("is_dead") == true:
		return
	var missing := _stock - _count_ammo()
	if missing > 0:
		EventBus.loot_granted.emit(basket.ammo, missing, _player.global_position, _player)


# --- Hilfen ------------------------------------------------------------------------------

func _has_left() -> bool:
	if not is_instance_valid(_player) or _player.get("is_dead") == true:
		return true
	return area != null and not area.contains(_player.global_position)


func _on_player_teleported(player_id: int, _point: Vector2) -> void:
	if not is_running() or player_id != _player_id or phase == Phase.OVER:
		return
	if phase == Phase.PLACING:
		# Erst wenn alle davon wissen: Die Kamera lässt beim Versetzen jeden anderen Blick los.
		_begin_count.call_deferred()
	else:
		_cancel()


func _call(text: String) -> void:
	EventBus.contest_called.emit(_player_id, text)


func _report() -> void:
	if is_running():
		EventBus.contest_changed.emit(_player_id, own_points, rival_name, rival_points, time_left, true)
	EventBus.debug_value_changed.emit("Wettwerfen", "" if not is_running() else "%s %d:%d" % [PHASE_NAMES[phase], own_points, rival_points])
