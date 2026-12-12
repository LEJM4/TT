class_name Knockback
extends Node
## Knockback - Rückstoß als Baustein (Nachbesserung C1, 12.12.2026): Ein Treffer mit
## Rückstoß schiebt die Figur ein Stück weg, etwa der Ansturm des Wildschweins.
##
## Benutzung: die Szene knockback.tscn als Kind an eine Figur hängen, neben ihre
## Hurtbox. Meldet die Hurtbox einen Treffer mit Rückstoß (knocked_back), schiebt
## dieser Baustein die Figur in dessen Richtung und Strecke, in dessen Dauer - beides
## sagt der Angreifer, beim Wildschwein data/enemies/wild_boar_charge.tres. Die Figur
## fragt wie beim Dash is_pushing ab und bewegt sich so lange mit get_velocity();
## sie lenkt dann nicht, schlägt und schießt nicht. An Wänden rutscht sie entlang.
## Ein neuer Rückstoß ersetzt einen laufenden. Stirbt die Figur, endet er.
## Mehrspieler: Ob es einen Rückstoß gibt, entscheidet die Hurtbox des Ziels mit dem
## Schaden - an derselben Stelle.
##
## Abschalten: Knoten löschen - Treffer stoßen die Figur dann nicht zurück.

## Ein Rückstoß hat begonnen; offset ist Richtung und Strecke in Pixeln.
signal push_started(offset: Vector2)
## Der Rückstoß ist vorbei.
signal push_finished

## Wird die Figur gerade zurückgestoßen?
var is_pushing := false

var _velocity := Vector2.ZERO
var _time_left := 0.0
var _health: Health


func _ready() -> void:
	var hurtbox := get_parent().get_node_or_null("Hurtbox") as Hurtbox
	if hurtbox == null:
		push_warning("Knockback %s: keine Hurtbox daneben - die Figur wird nie zurückgestoßen." % name)
	else:
		hurtbox.knocked_back.connect(_on_knocked_back)
	_health = get_parent().get_node_or_null("Health") as Health
	if _health != null:
		_health.died.connect(stop)


func _physics_process(delta: float) -> void:
	if not is_pushing:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		stop()


## Tempo und Richtung des laufenden Rückstoßes.
func get_velocity() -> Vector2:
	return _velocity


## Beendet einen laufenden Rückstoß sofort.
func stop() -> void:
	if not is_pushing:
		return
	is_pushing = false
	_velocity = Vector2.ZERO
	_time_left = 0.0
	push_finished.emit()


## Schiebt die Figur um offset - Richtung und Strecke in Pixeln -, in duration Sekunden.
func push(offset: Vector2, duration: float) -> void:
	if offset == Vector2.ZERO:
		return
	var tick := get_physics_process_delta_time()
	var ticks := maxi(roundi(maxf(duration, tick) / tick), 1)
	# Tempo so, dass nach genau "ticks" Schritten die Strecke zurückgelegt ist - wie beim Dash.
	_velocity = offset / (ticks * tick)
	_time_left = (ticks - 0.5) * tick
	is_pushing = true
	push_started.emit(offset)


func _on_knocked_back(offset: Vector2, duration: float) -> void:
	# Der Treffer hat die Figur besiegt: kein Rückstoß mehr.
	if _health != null and _health.is_dead:
		return
	push(offset, duration)
