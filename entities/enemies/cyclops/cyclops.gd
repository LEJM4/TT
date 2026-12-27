class_name Cyclops
extends Enemy
## Cyclops - der Zyklop aus der Nähe (L2c): Er sieht schlecht, aber er hört gut.
##
## Er wirft Felsbrocken dorthin, wo es zuletzt laut war: Sprinten und Dash, ein Aufschlag, eine
## Glocke. Hat er nichts gehört, rät er. Wer geht statt zu rennen, ist für ihn nicht da - und wer
## einen Wurfstern zur Seite wirft, lenkt den nächsten Brocken dorthin.
## Verwundbar ist er nur, solange er nach einem Wurf das Auge aufreißt und schaut, ob er
## getroffen hat (FurHurtbox). Läutet eine Glocke, dreht er sich weg: Dann zählen Treffer in den
## Rücken doppelt.
## Weh tut ihm nichts, es kitzelt nur. Ist sein Leben auf null, ist ihm schwindlig (got_dizzy),
## und man kann ihm etwas aufsetzen - was dann geschieht, entscheidet die Regie (CyclopsFight).
## Gekämpft wird in Runden: begin_round() stellt ihn auf eine Runde ein und weckt ihn, rest()
## lässt ihn ruhen. Was er in jeder Runde kann, steht in den Werten.
## Sein Verhalten liegt wie bei jedem Gegner in Zuständen unter "Brain": Rest, Listen, Hurl,
## Look, Turned, Stomp, Dizzy. Wie er aussieht, zeigt sein Kind "View" (CyclopsView).
## Brocken landen nur in seinem Revier (territory).
## Wohin er wirft und ob ihm schwindlig wird, entscheidet nur er - auch später im Mehrspieler.
## Werte: data/enemies/cyclops.tres, cyclops_health.tres.
##
## Abschalten: Knoten löschen.

## Er hat einen Brocken geworfen; er landet bei goal.
signal threw(goal: Vector2)
## Er reißt das Auge auf - jetzt wirken Treffer. Gesendet vom Zustand Look.
@warning_ignore("unused_signal")
signal looked
## Ein Treffer hat gewirkt: Es kitzelt.
signal tickled(amount: float)
## Eine Glocke hat ihn abgelenkt, am Ort at.
signal turned_away(at: Vector2)
## Er stampft gleich auf. Gesendet vom Zustand Stomp.
@warning_ignore("unused_signal")
signal stomp_started
## Ihm ist schwindlig.
signal got_dizzy
## Der Schwindel ist vorbei: Er kam zu sich, oder jemand hat ihm etwas aufgesetzt. Gesendet vom
## Zustand Dizzy.
@warning_ignore("unused_signal")
signal dizzy_ended
## Er ist wieder bei sich, ohne dass ihm jemand etwas aufgesetzt hat.
signal recovered
## Leben oder Runde haben sich geändert - für die Anzeige.
signal round_changed

## So weit unter der Mitte einer Figur sind ihre Füße, in Pixeln.
const FEET := Vector2(0.0, 5.0)
## So viel Platz lässt ein Brocken zu seinen eigenen Füßen, in Pixeln.
const OWN_SPACE := 34.0

## Der Brocken, den er wirft (Boulder).
@export var boulder_scene: PackedScene

## Die Runde, ab 0 gezählt.
var round_index := 0
## Wohin er gerade schaut, ein Ort in der Welt - sein Auge folgt ihm.
var gaze := Vector2.ZERO

var _values: CyclopsSettings
var _noise := Vector2.ZERO
var _noise_age := INF
# Seit wann er auf eine Glocke nicht mehr hereinfällt: Kennung -> Zeit auf seiner Uhr.
var _bells := {}
var _clock := 0.0

@onready var fur := get_node_or_null("Hurtbox") as FurHurtbox


func _ready() -> void:
	_values = stats as CyclopsSettings
	if _values == null:
		push_warning("Cyclops: keine Werte-Datei gesetzt, nutze Standardwerte.")
		_values = CyclopsSettings.new()
		stats = _values
	super()
	health_factor(1.0)
	gaze = global_position + Vector2(0.0, 60.0)
	EventBus.noise_made.connect(_on_noise_made)
	if health != null:
		health.changed.connect(func(_current: float, _maximum: float) -> void: round_changed.emit())


func _physics_process(delta: float) -> void:
	_clock += delta
	_noise_age += delta
	if is_awake():
		_hear_steps()
	super(delta)


## Kämpft er gerade - oder ruht er?
func is_awake() -> bool:
	return brain != null and brain.current_name != &"Rest" and brain.current_name != &""


## Schlafend oder befreundet tut er niemandem etwas.
func is_threat() -> bool:
	return is_awake() and brain.current_name != &"Dizzy"


## Die Werte dieser Datei.
func values() -> CyclopsSettings:
	return _values


## Der Eintrag einer Liste aus den Werten für die laufende Runde.
func now(list: Array, fallback: Variant) -> Variant:
	return CyclopsSettings.at(list, round_index, fallback)


## Beginnt die Runde mit dieser Nummer, ab 0 gezählt: volles Leben, und er horcht.
func begin_round(index: int) -> void:
	round_index = maxi(index, 0)
	if health != null:
		health.set_bonus_maximum(float(now(_values.extra_health, 0.0)))
		health.reset()
	_noise_age = INF
	_bells.clear()
	round_changed.emit()
	if brain != null:
		brain.transition_to(&"Listen")


## Ruht: Er tut nichts und nimmt nichts an, etwa solange gesprochen wird.
func rest() -> void:
	if brain != null:
		brain.transition_to(&"Rest")


## Er kommt zu sich, mit einem Teil seines Lebens.
func recover() -> void:
	if health != null:
		health.reset()
		health.current = health.get_maximum() * _values.recover_share
		health.changed.emit(health.current, health.get_maximum())
	recovered.emit()
	if brain != null:
		brain.transition_to(&"Listen")


## So stark wirkt ein Treffer gerade: 1 ist normal, 2 doppelt.
func health_factor(factor: float) -> void:
	if health != null:
		health.damage_factor = factor


# --- Hören ---------------------------------------------------------------------------------------

## Merkt sich, dass es hier laut war.
func remember_noise(at: Vector2) -> void:
	_noise = at
	_noise_age = 0.0


## Hat er in letzter Zeit etwas gehört?
func has_noise() -> bool:
	return _noise_age <= _values.memory_time


## Wo es zuletzt laut war.
func last_noise() -> Vector2:
	return _noise


## Vergisst, was er gehört hat - nach jedem Wurf.
func forget_noise() -> void:
	_noise_age = INF


# Wer rennt oder dasht, ist zu hören; wer geht oder schleicht, nicht.
func _hear_steps() -> void:
	for player in _players_here():
		var body := player as CharacterBody2D
		if body != null and body.velocity.length() > _values.loud_speed:
			remember_noise(player.global_position + FEET)


func _on_noise_made(origin: Vector2, reach: float, maker: Node) -> void:
	# Seine eigenen Brocken hört er wohl - aber die kennt er.
	if not is_awake() or maker is Boulder:
		return
	var distance := global_position.distance_to(origin)
	if distance > reach * _values.sharpness or distance < ViewSettings.tiles(_values.deaf_tiles):
		return
	var place := _heard_place(origin)
	if place == Vector2.INF:
		return
	remember_noise(place)
	if maker is Bell and brain.current_name in [&"Listen", &"Look"]:
		_hear_bell(maker as Bell)


# Wo er das Geräusch sucht: auf seinem Platz. Prallt etwas knapp dahinter an den Fels, zählt es
# auch - am Rand. INF: Es war zu weit draußen.
func _heard_place(origin: Vector2) -> Vector2:
	for step: float in [0.0, 6.0, 12.0, 18.0, 24.0]:
		var point := origin.move_toward(global_position, step)
		if is_in_territory(point):
			return point
	return Vector2.INF


func _hear_bell(bell: Bell) -> void:
	var last: float = _bells.get(bell.get_instance_id(), -INF)
	if _clock - last < _values.bell_pause:
		return
	_bells[bell.get_instance_id()] = _clock
	turned_away.emit(bell.global_position)
	brain.transition_to(&"Turned", {"point": bell.global_position})


# --- Werfen --------------------------------------------------------------------------------------

## Wohin er als Nächstes wirft: dorthin, wo es laut war - sonst rät er.
func pick_target() -> Vector2:
	if has_noise():
		return _in_reach(_noise)
	var player := nearest_player()
	if player != null and randf() < float(now(_values.guess_near, 0.5)):
		return _in_reach(player.global_position + FEET + Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.0) * _values.guess_spread)
	return _in_reach(territory.random_point() if is_instance_valid(territory) else global_position + Vector2.from_angle(randf_range(0.2, 2.9)) * 80.0)


## Wirft einen Brocken.
func hurl(goal: Vector2) -> Boulder:
	if boulder_scene == null:
		return null
	var boulder := boulder_scene.instantiate() as Boulder
	if boulder == null:
		push_warning("Cyclops: Die Wurzel der Brocken-Szene ist kein Boulder.")
		return null
	get_parent().add_child(boulder)
	boulder.launch(global_position, goal)
	threw.emit(goal)
	return boulder


## Die Spielfigur in seinem Revier, die ihm am nächsten steht; null: keine.
func nearest_player() -> Node2D:
	var best: Node2D = null
	for player in _players_here():
		if best == null or global_position.distance_squared_to(player.global_position) < global_position.distance_squared_to(best.global_position):
			best = player
	return best


## Steht ihm jemand so nahe, dass er aufstampft?
func is_crowded() -> bool:
	if round_index + 1 < _values.stomp_from_round:
		return false
	var player := nearest_player()
	return player != null and global_position.distance_to(player.global_position + FEET) <= _values.stomp_distance


# Nicht auf die eigenen Füße und nie aus dem Revier hinaus.
func _in_reach(point: Vector2) -> Vector2:
	var way := point - global_position
	if way.length() < OWN_SPACE:
		way = (way if way.length() > 1.0 else Vector2.DOWN).normalized() * OWN_SPACE
	var goal := global_position + way
	if not is_instance_valid(territory) or territory.contains(goal):
		return goal
	return territory.random_point(goal, 48.0)


func _players_here() -> Array[Node2D]:
	var list: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Node2D
		if player != null and is_valid_target(player) and is_in_territory(player.global_position):
			list.append(player)
	return list


# --- Treffer -------------------------------------------------------------------------------------

# Es kitzelt. Von hinten merkt er nach ein paar Treffern, dass ihn jemand foppt (Zustand Turned).
func _on_hit_received(damage: float, _direction: Vector2) -> void:
	tickled.emit(damage)


# Er stirbt nicht: Ihm wird schwindlig.
func _on_died() -> void:
	stop()
	if brain != null:
		brain.transition_to(&"Dizzy")
	got_dizzy.emit()


func _on_stunned(_seconds: float) -> void:
	pass


func _on_recovered() -> void:
	pass


## Kurz für die Debug-Anzeige: Zustand, Runde, Leben.
func _report() -> void:
	var text := _state_text + " · Runde %d" % (round_index + 1)
	if not _life_text.is_empty():
		text += " · Leben " + _life_text
	EventBus.debug_value_changed.emit(String(name), text)
