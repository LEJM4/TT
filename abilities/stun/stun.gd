extends Ability
## Stun - die Fähigkeit Stun: betäubt alles Betäubbare im Umkreis (M7).
##
## Beim Einsatz geht von der Figur ein Ring aus. Jeder Knoten der Gruppe
## "stunnable" (der Baustein Stunnable) innerhalb des Umkreises wird für die
## Dauer der Fähigkeit betäubt. Was eine Betäubung bewirkt, bestimmt das Ziel.
## Seit L4a ist es ein Blitz aus dem Handschuh: Ein Ring aus Blitzen breitet sich aus (burst),
## und um alles, was er trifft, zucken Funken (sparks), bis es sich wieder bewegt. Fehlen die
## beiden Bilder, zeigt er wie früher einen gelben Kreis.

## Gruppe der Ziele, die sich betäuben lassen.
const TARGET_GROUP := "stunnable"
## Name der Funken am Ziel.
const SPARKS_NAME := "Sparks"
## Name des weißen Kreises am Stunnable.
const CIRCLE_NAME := "StunEffect"

## So lange ist der Ring zu sehen, in Sekunden.
@export var pulse_time := 0.25
## Farbe des Rings.
@export var pulse_color := Color(1.0, 0.9, 0.3, 0.9)
## Der Ring aus Blitzen (L4a); er ist so gross gemalt wie der Umkreis. Leer: der gelbe Kreis.
@export var burst: EffectData
## Die Funken um ein Ziel, das stillsteht (L4a). Leer: keine.
@export var sparks: EffectData

var _pulse_left := 0.0

@onready var _pulse := get_node_or_null("Pulse") as Node2D


func _ready() -> void:
	super()
	if _pulse != null:
		_pulse.draw.connect(_on_pulse_draw)


func _process(delta: float) -> void:
	if _pulse_left <= 0.0:
		return
	_pulse_left -= delta
	if _pulse != null:
		_pulse.queue_redraw()


func _begin_effect() -> void:
	var user := get_user() as Node2D
	if user == null:
		return
	var radius := _radius()
	for node in get_tree().get_nodes_in_group(TARGET_GROUP):
		var target := node as Stunnable
		if target == null:
			continue
		if target.global_position.distance_to(user.global_position) <= radius:
			target.apply_stun(stats.duration)
			_strike(target)
	if burst != null:
		OneShotEffect.spawn(burst, user.global_position, get_tree().current_scene)
	elif _pulse != null:
		_pulse.global_position = user.global_position
		_pulse_left = pulse_time
		_pulse.queue_redraw()


# Funken um das Ziel, bis es sich wieder bewegt. Trifft ihn gleich noch ein Stun, bleiben sie.
func _strike(target: Stunnable) -> void:
	if sparks == null or not target.is_stunned() or target.has_node(SPARKS_NAME):
		return
	var node := OneShotEffect.spawn(sparks, target.global_position, target, 0.0, true)
	if node == null:
		return
	node.name = SPARKS_NAME
	node.scale *= target.spark_size
	target.recovered.connect(node.queue_free, CONNECT_ONE_SHOT)
	# Der weiße Kreis (Kind StunEffect) ist für Benommene da, nicht für Blitze.
	var circle := target.get_node_or_null(CIRCLE_NAME) as CanvasItem
	if circle != null:
		circle.visible = false
		target.recovered.connect(circle.show, CONNECT_ONE_SHOT)


func _radius() -> float:
	var own_stats := stats as StunStats
	if own_stats == null:
		return 64.0
	return own_stats.radius


func _on_pulse_draw() -> void:
	if _pulse_left <= 0.0:
		return
	var progress := 1.0 - _pulse_left / maxf(pulse_time, 0.01)
	_pulse.draw_arc(Vector2.ZERO, _radius() * progress, 0.0, TAU, 48, pulse_color, 1.0)
