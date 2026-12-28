class_name MissWatch
extends Node
## MissWatch - merkt im Wettwerfen, wenn ein Wurf danebengeht (27.12.2026).
##
## Kind des ThrowingContest. Der sagt mit watch(player), wessen Würfe zählen, und mit stop(),
## dass es vorbei ist. Dazwischen begleitet er jedes Geschoss dieser Figur bis zum Ende seines
## Flugs: Hat es dann weder eine Scheibe noch einen Krug getroffen, meldet er missed.
## Verschwindet eine Scheibe, während ein Wurf schon zu ihr unterwegs ist - Herkules war
## schneller, oder die goldene ist wieder weg -, sagt der Leiter excuse(): Fliegt der Wurf dort
## durch, wo sie eben noch stand, zählt er nicht als daneben.
## Was ein Fehlwurf kostet, entscheidet nur der ThrowingContest - auch später im Mehrspieler.
##
## Abschalten: Knoten löschen - danebenwerfen kostet nichts.

## Ein Wurf ging daneben; er endete bei at.
signal missed(at: Vector2)

## So weit neben der verschwundenen Scheibe gilt ein Wurf noch als zu ihr unterwegs, in Pixeln:
## Sie wäre ja noch ein Stück gefahren.
@export_range(0.0, 40.0, 1.0) var excuse_margin := 8.0


## Ein Wurf, der noch fliegt.
class Flight:
	var shot: Projectile
	## Hat er etwas getroffen, das zählt, oder ist er entschuldigt?
	var is_fine := false
	## Hier war der Flug zu Ende; INF: Er fliegt noch.
	var end := Vector2.INF
	## Hier standen Scheiben, die seit dem Wurf verschwunden sind.
	var gone: Array[Rect2] = []


var _ranged: RangedAttack
var _newest: Projectile
var _flights: Array[Flight] = []


func _physics_process(_delta: float) -> void:
	for flight in _flights:
		if flight.gone.is_empty() or not is_instance_valid(flight.shot):
			continue
		for box in flight.gone:
			if box.has_point(flight.shot.global_position):
				flight.is_fine = true


## Ab jetzt zählen die Würfe dieser Figur.
func watch(player: Node2D) -> void:
	stop()
	_ranged = player.get_node_or_null("RangedAttack") as RangedAttack if is_instance_valid(player) else null
	if _ranged == null:
		return
	_ranged.shot_fired.connect(_on_shot_fired)
	get_tree().node_added.connect(_on_node_added)


## Ab jetzt zählt keiner mehr, auch keiner, der noch fliegt.
func stop() -> void:
	_flights.clear()
	_newest = null
	if is_instance_valid(_ranged) and _ranged.shot_fired.is_connected(_on_shot_fired):
		_ranged.shot_fired.disconnect(_on_shot_fired)
	_ranged = null
	if is_inside_tree() and get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)


## Diese Scheibe steht auf einmal nicht mehr da: Wer schon zu ihr unterwegs ist, kann nichts dafür.
func excuse(target: ThrowTarget) -> void:
	var shape := target.get_node_or_null("Hurtbox/CollisionShape2D") as CollisionShape2D
	if shape == null or shape.shape == null:
		return
	var box := (shape.global_transform * shape.shape.get_rect()).grow(excuse_margin)
	for flight in _flights:
		flight.gone.append(box)


# Der ProjectileSpawner hängt das Geschoss ein, noch bevor shot_fired kommt.
func _on_node_added(node: Node) -> void:
	if node is Projectile:
		_newest = node as Projectile


func _on_shot_fired(_direction: Vector2) -> void:
	if not is_instance_valid(_newest):
		return
	var flight := Flight.new()
	flight.shot = _newest
	_newest = null
	_flights.append(flight)
	for part: String in ["Hitbox", "ExplosionHitbox"]:
		var hitbox := flight.shot.get_node_or_null(part) as Hitbox
		if hitbox != null:
			hitbox.hit_landed.connect(_on_hit_landed.bind(flight))
	flight.shot.landed.connect(func(at: Vector2, _way: Vector2) -> void: flight.end = at)
	flight.shot.detonated.connect(func(at: Vector2) -> void: flight.end = at)
	# Erst wenn das Geschoss weg ist, steht alles fest - auch, was eine Explosion noch trifft.
	flight.shot.tree_exited.connect(_on_flight_over.bind(flight))


# Scheiben und Krüge sind Kinder des Wettkampfs.
func _on_hit_landed(hurtbox: Hurtbox, flight: Flight) -> void:
	if get_parent().is_ancestor_of(hurtbox):
		flight.is_fine = true


func _on_flight_over(flight: Flight) -> void:
	if not _flights.has(flight):
		return
	_flights.erase(flight)
	if not flight.is_fine and flight.end != Vector2.INF:
		missed.emit(flight.end)
