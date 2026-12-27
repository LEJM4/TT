class_name Octopus
extends Enemy
## Octopus - ein Tintenfisch, der auftaucht, spuckt und wieder abtaucht (L2c).
##
## Er bleibt im Wasser und läuft nicht. Seine Plätze sind die Kinder von spots, je ein Marker2D:
## Er sucht sich einen aus, es blubbert, er taucht auf, zielt, spuckt Tinte auf die nächste
## Spielfigur und taucht wieder ab - dann an einem anderen Platz. Zu treffen ist er nur, solange
## er oben ist. Zwei Tintenfische nehmen nie denselben Platz.
## Ohne spots taucht er immer dort auf, wo er steht. Mit runs taucht er nur so oft auf und
## verschwindet dann.
## Gespuckt wird mit dem Baustein RangedAttack daneben, wie bei jedem Fernkämpfer. Er erbt
## Leben, Tod und Anzeige vom Gegner; Zustände (Brain) hat er keine, sein Ablauf steht hier.
## Werte: data/enemies/octopus.tres, octopus_health.tres, octopus_ink.tres.
##
## Abschalten: Knoten löschen.

## Er ist aufgetaucht.
signal surfaced
## Er hat Tinte gespuckt, in diese Richtung.
signal spat(direction: Vector2)
## Er ist abgetaucht.
signal dived

enum Phase { HIDDEN, BUBBLES, RISING, AIMING, RESTING, SINKING }

## Anzeigenamen, in der Reihenfolge von Phase.
const PHASE_NAMES: Array[String] = ["Unter Wasser", "Blubbert", "Taucht auf", "Zielt", "Schaut", "Taucht ab"]
## Gruppe aller Tintenfische: So sehen sie, welcher Platz belegt ist.
const GROUP := &"octopuses"

## Seine Plätze: ein Knoten, dessen Kinder Marker2D sind. Leer: Er bleibt, wo er ist.
@export var spots: Node2D
## So oft taucht er auf; 0: immer wieder.
@export_range(0, 99) var runs := 0
## So lange wartet er vor dem ersten Mal, in Sekunden.
@export_range(0.0, 60.0, 0.1) var first_wait := 0.0

var phase := Phase.HIDDEN

var _values: OctopusSettings
var _clock := 0.0
var _shots_left := 0
var _runs_done := 0
var _spot: Node2D

@onready var _gun := get_node_or_null("RangedAttack") as RangedAttack


func _ready() -> void:
	_values = stats as OctopusSettings
	if _values == null:
		push_warning("Octopus: keine Werte-Datei gesetzt, nutze Standardwerte.")
		_values = OctopusSettings.new()
		stats = _values
	super()
	add_to_group(GROUP)
	# Er wird nicht überrascht: Er taucht ja selbst auf.
	set_aware(true)
	_enter(Phase.HIDDEN)
	_clock = _values.hidden_time - first_wait


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_clock += delta
	match phase:
		Phase.HIDDEN:
			if _clock >= _values.hidden_time:
				_pick_spot()
				_enter(Phase.BUBBLES)
		Phase.BUBBLES:
			if _clock >= _values.bubble_time:
				_enter(Phase.RISING)
		Phase.RISING:
			if _clock >= _values.rise_time:
				_shots_left = _values.shots
				surfaced.emit()
				_enter(Phase.AIMING if _look() else Phase.RESTING)
		Phase.AIMING:
			_look()
			if _clock >= _values.aim_time:
				_spit()
		Phase.RESTING:
			_look()
			if _clock >= _values.shot_pause:
				_enter(Phase.AIMING if _shots_left > 0 and target != null else Phase.SINKING)
		Phase.SINKING:
			if _clock >= _values.rise_time:
				_go_under()


## Angaben von dem, der ihn bestellt hat (EnemySpawner): "spots", "runs", "first_wait".
func apply_setup(setup: Dictionary) -> void:
	var places := setup.get("spots") as Node2D
	if places != null:
		spots = places
	runs = int(setup.get("runs", runs))
	first_wait = float(setup.get("first_wait", first_wait))


## Ist er oben und zu treffen?
func is_up() -> bool:
	return phase == Phase.AIMING or phase == Phase.RESTING


## So weit ist er aus dem Wasser: 0 gar nicht, 1 ganz.
func get_rise() -> float:
	match phase:
		Phase.RISING:
			return clampf(_clock / _values.rise_time, 0.0, 1.0)
		Phase.SINKING:
			return 1.0 - clampf(_clock / _values.rise_time, 0.0, 1.0)
		Phase.AIMING, Phase.RESTING:
			return 1.0
	return 0.0


## So weit hat er fertig gezielt: 0 bis 1.
func get_aim() -> float:
	return clampf(_clock / maxf(_values.aim_time, 0.01), 0.0, 1.0) if phase == Phase.AIMING else 0.0


## Der Platz, an dem er gerade ist, oder null.
func get_spot() -> Node2D:
	return _spot


## Er taucht ab und kommt nicht wieder - etwa wenn die Fahrt zu Ende ist.
func leave() -> void:
	runs = maxi(_runs_done, 1)
	_runs_done = runs
	if phase == Phase.HIDDEN or phase == Phase.BUBBLES:
		_remove()
	elif phase != Phase.SINKING:
		_enter(Phase.SINKING)


func is_threat() -> bool:
	return not is_dead and phase != Phase.HIDDEN


func _go_under() -> void:
	dived.emit()
	_runs_done += 1
	if runs > 0 and _runs_done >= runs:
		_remove()
		return
	_spot = null
	_enter(Phase.HIDDEN)


# Ein freier Platz, am liebsten nicht derselbe wie eben.
func _pick_spot() -> void:
	if spots == null:
		return
	var taken: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group(GROUP):
		var other := node as Octopus
		if other != null and other != self and other.get_spot() != null:
			taken.append(other.get_spot())
	var free: Array[Node2D] = []
	for child in spots.get_children():
		var spot := child as Node2D
		if spot != null and not taken.has(spot) and spot.global_position.distance_to(global_position) > 4.0:
			free.append(spot)
	if free.is_empty():
		return
	_spot = free.pick_random()
	global_position = _spot.global_position


# Sucht die nächste Spielfigur und schaut sie an.
func _look() -> bool:
	target = null
	for node in get_tree().get_nodes_in_group(&"players"):
		if not is_valid_target(node):
			continue
		var player := node as Node2D
		var distance := global_position.distance_to(player.global_position)
		if distance <= _values.sight and (target == null or distance < global_position.distance_to(target.global_position)):
			target = player
	if target != null:
		face_point(target.global_position)
	return target != null


func _spit() -> void:
	_shots_left -= 1
	if _gun != null and target != null and _gun.try_shoot(target.global_position - _gun.global_position):
		spat.emit(facing)
	_enter(Phase.RESTING)


func _enter(new_phase: Phase) -> void:
	phase = new_phase
	_clock = 0.0
	if _hurtbox != null:
		_hurtbox.set_deferred("monitorable", is_up())
	_state_text = PHASE_NAMES[phase]
	_report()


# Getroffen: Er schaut nur noch grimmiger.
func _on_hit_received(_damage: float, _direction: Vector2) -> void:
	pass


func _on_died() -> void:
	super()
	_spot = null
