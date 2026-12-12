class_name EnemyChargeAttack
extends EnemyAttack
## EnemyChargeAttack - Ansturm eines Gegners (L1c): Er dreht sich zur Figur, läuft im
## Trab an und stürmt dann los, eine feste Strecke bis zu einem errechneten Endpunkt.
## Solange die Figur in seinem Sichtfeld bleibt, lenkt er leicht nach; verlässt sie es,
## rennt er ins Leere bis zum Endpunkt. Trifft er sie, stößt er sie zurück.
##
## Ablauf, gesteuert vom Zustand "Attack" über update():
##   Vorwarnung  windup_time lang: Er steht, blickt zur Figur und zittert (Signal
##               windup_started - für Staub an den Hufen).
##   Anlauf      Er läuft mit runup_speed los, runup_tiles weit (charge_started) -
##               0 Kacheln: kein Anlauf. Dabei errechnet er den Endpunkt: run_tiles
##               weit in seiner Richtung, der Anlauf zählt mit (get_end_point()).
##   Ansturm     Danach stürmt er mit speed weiter bis zum Endpunkt. Seine Waffe ist
##               eine Trefferzone um seinen Körper - eine Hitbox mit dem Namen aus
##               weapon_name, Standard "ChargeHitbox" -, scharf ab dem Anlauf bis zum
##               Ende; sie dreht sich mit ihm.
##   Lenken      Bei Anlauf und Ansturm: Ist die Figur in seinem Sichtfeld - steer_angle,
##               ganzer Winkel -, dreht er sich zu ihr, höchstens steer_rate Grad pro
##               Sekunde; die restliche Strecke bleibt, der Endpunkt wandert mit.
##               Verlässt sie das Sichtfeld, lenkt er nicht mehr (target_lost) und
##               rennt geradeaus bis zum Endpunkt - ins Leere.
##               steer_angle 0: Er lenkt nie, so der Sturzflug der Fledermaus.
##   Ende        Am Endpunkt hält er an. Trifft er die Figur, ist der Angriff vollendet:
##               Er hält an, und die Figur wird knockback_tiles weit in seine
##               Laufrichtung zurückgestoßen (Hitbox.knockback, Baustein Knockback bei
##               der Figur). Hält ihn eine Figur oder ein Gegner auf, drückt er noch kurz
##               dagegen und hält dann an. Prallt er gegen Fels, Baum oder Wand - alles,
##               was keine Figur und kein Gegner ist -, ist er daze_time lang benommen:
##               Er bittet seinen Stunnable darum, wie bei Stun (Signal crashed). Endet
##               sein Revier, bleibt er dort stehen. Danach verschnauft er recover_time
##               (EnemyAttackStats) und kann nach cooldown (ChargeStats) wieder losstürmen.
## Ausweichen: zur Seite, sobald er anläuft - schnell genug, dass er nicht nachlenken
## kann; am besten mit dem Dash. Steht hinter der Figur ein Fels, prallt er dagegen.
## Wird er mitten im Ansturm betäubt oder besiegt, bricht der Ansturm ab.
## Werte: stats (EnemyAttackStats) für freie Sicht und Verschnaufen; charge
## (ChargeStats) für Abstand, Vorwarnung, Anlauf, Tempo, Lenken, Strecke, Schaden,
## Rückstoß und Benommenheit.
## Steht in charge_enemy.tscn als "Attacks/Charge" (Wildschwein) und in
## flyer_enemy.tscn als "Attacks/Dive" (Sturzflug der Fledermaus).
## Mehrspieler: Über Schaden und Rückstoß entscheidet die Hurtbox des Ziels mit Health;
## Ansturm, Lenken und Aufprall entscheidet der Gegner beim Gastgeber.
##
## Abschalten: enabled aus oder den Knoten löschen - der Gegner greift dann nur mit
## seinen übrigen Angriffen an.

## Die Vorwarnung beginnt; direction zeigt vom Gegner zur Figur.
signal windup_started(direction: Vector2)
## Er läuft los - mit Anlauf erst im Trab -, in diese Richtung.
signal charge_started(direction: Vector2)
## Die Figur hat sein Sichtfeld verlassen: Er lenkt nicht mehr und rennt geradeaus bis
## zum Endpunkt - ins Leere.
signal target_lost
## Er ist gegen Fels, Baum oder Wand geprallt; direction ist die Richtung des Ansturms.
signal crashed(direction: Vector2)
## Der Ansturm ist vorbei - getroffen, am Endpunkt, abgeprallt oder abgebrochen.
signal charge_finished

## Zittertakt der Vorwarnung: so oft je Sekunde springt das Bild hin und her.
const SHAKE_RATE := 24.0
## Ab diesem Wert gilt eine Berührung als Aufprall: wie frontal das Hindernis im Weg
## steht (1 genau von vorn, 0 seitlich). Darunter streift er nur daran entlang.
const HEAD_ON := 0.3
## So viel länger als nötig darf ein Ansturm dauern, bevor er endet - etwa an einer
## Wand entlang, in Sekunden.
const RUN_SLACK := 0.25
## So lange drückt er noch gegen eine Figur, die ihn aufhält, damit seine Trefferzone
## sie erwischt - die Physik meldet eine Überlappung erst einen Schritt später, in Sekunden.
const BLOCK_GRACE := 0.12
## Näher als das lenkt er nicht mehr nach - die Richtung wäre zu unruhig, in Pixeln.
const STEER_MIN_DISTANCE := 2.0
## So nah am Endpunkt gilt er als angekommen, in Pixeln.
const END_TOLERANCE := 0.5

enum Phase { IDLE, WINDUP, RUN }
enum Contact { NONE, OBSTACLE, BODY }

## Werte für den Ansturm.
@export var charge: ChargeStats

var _phase := Phase.IDLE
var _direction := Vector2.RIGHT
var _time := 0.0
var _travelled := 0.0
var _runup_distance := 0.0
var _run_limit := 0.0
var _time_limit := 0.0
var _cooldown_left := 0.0
var _end_requested := false
var _blocked_left := 0.0
# Hat die Figur sein Sichtfeld verlassen? Dann geradeaus bis zum Endpunkt.
var _lost := false
var _end_point := Vector2.ZERO
# Hat der Zustand den Angriff in diesem Physik-Schritt gesteuert? Sonst bricht er ab.
var _driven := false
var _last_position := Vector2.ZERO
var _hitbox: Hitbox
var _view: Node2D
var _view_base := Vector2.ZERO


func _init() -> void:
	weapon_name = "ChargeHitbox"


func _ready() -> void:
	if charge == null:
		push_warning("EnemyChargeAttack %s: keine Werte für den Ansturm gesetzt, nutze Standardwerte." % name)
		charge = ChargeStats.new()
	super()
	if weapon != null and not (weapon is Hitbox):
		push_warning("EnemyChargeAttack %s: \"%s\" ist keine Hitbox." % [name, weapon_name])
		weapon = null
	_hitbox = weapon as Hitbox
	if _hitbox != null:
		_hitbox.damage = charge.damage
		_hitbox.knockback = ViewSettings.tiles(charge.knockback_tiles)
		_hitbox.knockback_time = charge.knockback_time
		_hitbox.deactivate()
		_hitbox.hit_landed.connect(_on_hit_landed)
	if enemy != null:
		_view = enemy.get_node_or_null("CharacterView") as Node2D
		if _view != null:
			_view_base = _view.position


# Läuft nach dem Zustand und nach der Bewegung des Gegners: zählt die Pause, sieht
# nach, wogegen er beim Ansturm gestoßen ist, und bricht ab, wenn ihn kein Zustand
# mehr steuert - etwa weil er betäubt oder besiegt wurde.
func _physics_process(delta: float) -> void:
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	if _phase == Phase.IDLE:
		return
	if not _driven:
		_finish()
		return
	_driven = false
	if _phase == Phase.RUN:
		_watch_run()


## Ein Physik-Schritt, solange der Angriff läuft - vom Zustand "Attack". Liefert, ob
## er noch läuft.
func update(delta: float) -> bool:
	_driven = true
	match _phase:
		Phase.WINDUP:
			_wind_up(delta)
		Phase.RUN:
			_run(delta)
		_:
			enemy.stop()
	return is_busy()


## Läuft der Ansturm noch - Vorwarnung, Anlauf oder Ansturm?
func is_busy() -> bool:
	return _phase != Phase.IDLE


## Läuft oder stürmt er gerade - nach der Vorwarnung?
func is_charging() -> bool:
	return _phase == Phase.RUN


## Läuft er noch im Trab an - vor dem Ansturm mit vollem Tempo?
func is_running_up() -> bool:
	return _phase == Phase.RUN and _travelled < _runup_distance


## Hat er die Figur aus dem Sichtfeld verloren und rennt ins Leere?
func has_lost_target() -> bool:
	return _phase == Phase.RUN and _lost


## Der errechnete Endpunkt des laufenden Ansturms; lenkt er nach, wandert er mit.
## Ohne Ansturm: wo der Gegner steht.
func get_end_point() -> Vector2:
	if _phase != Phase.RUN:
		return enemy.global_position
	return _end_point


func _weapon_ready() -> bool:
	return _phase == Phase.IDLE and _cooldown_left <= 0.0


func _weapon_reach() -> float:
	return ViewSettings.tiles(charge.reach_tiles)


func _trigger(direction: Vector2) -> bool:
	if _phase != Phase.IDLE:
		return false
	_direction = direction
	_phase = Phase.WINDUP
	_time = 0.0
	_driven = true
	enemy.stop()
	windup_started.emit(direction)
	return true


# Vorwarnung: stehen, zur Figur blicken, zittern - dann los.
func _wind_up(delta: float) -> void:
	enemy.stop()
	var victim := _current_target()
	if victim != null:
		enemy.face_point(victim.global_position)
	_time += delta
	_shake()
	if _time >= charge.windup_time:
		_launch()


# Loslaufen: zuerst dorthin, wo die Figur gerade steht; danach lenkt er nach.
func _launch() -> void:
	_reset_shake()
	var victim := _current_target()
	if victim != null:
		var to_victim := victim.global_position - enemy.global_position
		if to_victim.length_squared() > 0.0001:
			_direction = to_victim.normalized()
	enemy.face(_direction)
	_phase = Phase.RUN
	_time = 0.0
	_travelled = 0.0
	_end_requested = false
	_blocked_left = 0.0
	_lost = false
	_run_limit = ViewSettings.tiles(charge.run_tiles)
	_runup_distance = minf(ViewSettings.tiles(charge.runup_tiles), _run_limit)
	_time_limit = _runup_distance / maxf(charge.runup_speed, 1.0) \
			+ (_run_limit - _runup_distance) / maxf(charge.speed, 1.0) + RUN_SLACK
	_last_position = enemy.global_position
	_end_point = enemy.global_position + _direction * _run_limit
	if _hitbox != null:
		_aim_hitbox()
		_hitbox.activate()
	enemy.velocity = _direction * _current_speed()
	charge_started.emit(_direction)


# Anlauf und Ansturm: nachlenken, solange er die Figur sieht; bis zum Endpunkt, wenn
# nichts ihn vorher aufhält oder das Revier endet.
func _run(delta: float) -> void:
	_time += delta
	if _blocked_left > 0.0:
		_blocked_left -= delta
		if _blocked_left <= 0.0:
			_end_requested = true
	var remaining := _run_limit - _travelled
	if _end_requested or remaining <= END_TOLERANCE or _time >= _time_limit:
		_finish()
		return
	_steer(delta)
	# Der letzte Schritt endet genau am Endpunkt.
	var speed := minf(_current_speed(), remaining / maxf(delta, 0.0001))
	var step := _direction * speed * delta
	if not enemy.is_in_territory(enemy.global_position + step):
		_finish()
		return
	enemy.face(_direction)
	enemy.velocity = _direction * speed
	_aim_hitbox()


# Nachlenken: Ist die Figur in seinem Sichtfeld, dreht er sich zu ihr - höchstens
# steer_rate Grad pro Sekunde. Sonst verliert er sie und rennt ins Leere.
func _steer(delta: float) -> void:
	if _lost or charge.steer_angle <= 0.0:
		return
	var victim := _current_target()
	if victim == null:
		_lose_target()
		return
	var to_victim := victim.global_position - enemy.global_position
	if to_victim.length() < STEER_MIN_DISTANCE:
		return
	var angle := _direction.angle_to(to_victim)
	if absf(angle) > deg_to_rad(charge.steer_angle * 0.5):
		_lose_target()
		return
	var max_turn := deg_to_rad(charge.steer_rate) * delta
	_direction = _direction.rotated(clampf(angle, -max_turn, max_turn)).normalized()
	# Die restliche Strecke bleibt; der Endpunkt wandert mit der Richtung.
	_end_point = enemy.global_position + _direction * maxf(_run_limit - _travelled, 0.0)


func _lose_target() -> void:
	_lost = true
	target_lost.emit()


# Trefferzone in Laufrichtung drehen; der Rückstoß geht in diese Richtung.
func _aim_hitbox() -> void:
	if _hitbox == null:
		return
	_hitbox.rotation = _direction.angle()
	_hitbox.push_direction = _direction


# Erst Trab, dann volles Tempo.
func _current_speed() -> float:
	if _travelled < _runup_distance:
		return charge.runup_speed
	return charge.speed


# Nach der Bewegung: Strecke zählen und nachsehen, wogegen er gestoßen ist.
func _watch_run() -> void:
	_travelled += enemy.global_position.distance_to(_last_position)
	_last_position = enemy.global_position
	match _contact():
		Contact.OBSTACLE:
			_crash()
		Contact.BODY:
			if _blocked_left <= 0.0:
				_blocked_left = BLOCK_GRACE


# Wogegen ist er bei der letzten Bewegung gestoßen? Seitlich gestreift zählt nicht;
# eine Figur oder ein Gegner hält ihn nur auf, alles andere ist ein Hindernis.
func _contact() -> Contact:
	for index in enemy.get_slide_collision_count():
		var touch := enemy.get_slide_collision(index)
		if touch.get_normal().dot(_direction) > -HEAD_ON:
			continue
		if touch.get_collider() is CharacterBody2D:
			return Contact.BODY
		return Contact.OBSTACLE
	return Contact.NONE


# Aufprall: anhalten, Staub, benommen - über Stunnable, wie bei Stun.
func _crash() -> void:
	var direction := _direction
	_finish()
	crashed.emit(direction)
	if charge.daze_time <= 0.0:
		return
	var stunnable := enemy.get_node_or_null("Stunnable") as Stunnable
	if stunnable != null and stunnable.is_in_group(Stunnable.GROUP):
		stunnable.apply_stun(charge.daze_time)


# Ende des Ansturms, gleich wie: Trefferzone aus, stehen, Pause bis zum nächsten.
func _finish() -> void:
	var was_busy := _phase != Phase.IDLE
	_phase = Phase.IDLE
	_end_requested = false
	_blocked_left = 0.0
	_lost = false
	_driven = false
	_reset_shake()
	if _hitbox != null:
		_hitbox.deactivate()
	if enemy != null:
		enemy.stop()
	if was_busy:
		_cooldown_left = charge.cooldown
		charge_finished.emit()


func _current_target() -> Node2D:
	if enemy == null or not enemy.is_valid_target(enemy.target):
		return null
	return enemy.target


func _shake() -> void:
	if _view == null or charge.windup_shake <= 0.0:
		return
	var side := 1.0 if int(_time * SHAKE_RATE) % 2 == 0 else -1.0
	_view.position = _view_base + Vector2(side * charge.windup_shake, 0.0)


func _reset_shake() -> void:
	if _view != null:
		_view.position = _view_base


func _on_hit_landed(_hurtbox: Hurtbox) -> void:
	if _phase == Phase.RUN:
		_end_requested = true
