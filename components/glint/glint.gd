class_name Glint
extends Node2D
## Glint - lässt ein Ding immer wieder kurz aufblitzen, damit man es von Weitem sieht (L2a).
##
## Hängt als Kind an einem Ding, etwa einem Zahnrad im Sand. Alle pause_min bis pause_max Sekunden
## spielt er effect an seinem Ort ab, leicht versetzt um spread. Rein fürs Auge.
##
## Abschalten: Knoten löschen - es glitzert nichts mehr.

## Der Effekt, etwa data/effects/glint.tres.
@export var effect: EffectData
## Kürzeste Pause, in Sekunden.
@export_range(0.1, 60.0, 0.1) var pause_min := 1.4
## Längste Pause, in Sekunden.
@export_range(0.1, 60.0, 0.1) var pause_max := 3.2
## So weit neben seinem Ort blitzt es höchstens, in Pixeln.
@export_range(0.0, 32.0, 0.5) var spread := 3.0

var _wait := 0.0


func _ready() -> void:
	# Nicht alle zugleich.
	_wait = randf_range(0.0, pause_max)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0 or not is_visible_in_tree():
		return
	_wait = randf_range(pause_min, maxf(pause_min, pause_max))
	OneShotEffect.spawn(effect, global_position + Vector2(randf_range(-spread, spread), randf_range(-spread, spread)), self)
