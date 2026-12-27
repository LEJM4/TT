class_name StepView
extends Sprite2D
## StepView - zeigt ein Ding mit einer kurzen Bildfolge zwischen aus und an (L4a).
##
## Hängt als Kind an einem Ding mit is_on und dem Signal state_changed(is_on), etwa an einer Tür
## (Door): Geht sie auf, läuft er vom ersten Bild zum letzten, geht sie zu, zurück. Die Bilder
## liegen nebeneinander im Blatt; wie viele es sind, sagt hframes. So die Schranke am Fabriktor.
## Beim Laden steht gleich das richtige Bild. Das Geschwister "PlaceholderView" blendet er aus.
## Rein fürs Auge - er entscheidet nichts.
##
## Abschalten: Knoten löschen - das Ding zeigt wieder seinen Platzhalter.

## So lange dauert der Weg vom ersten bis zum letzten Bild, in Sekunden.
@export_range(0.0, 5.0, 0.05) var move_time := 0.35

var _position := 0.0
var _goal := 0.0


func _ready() -> void:
	var holder := get_parent()
	var placeholder := holder.get_node_or_null(PropView.PLACEHOLDER_NAME) as CanvasItem
	if placeholder != null:
		placeholder.visible = false
	if holder.has_signal(PropView.STATE_SIGNAL):
		holder.connect(PropView.STATE_SIGNAL, _on_state_changed)
	else:
		push_warning("StepView %s: \"%s\" hat kein Signal state_changed." % [name, holder.name])
	_goal = 1.0 if holder.get("is_on") == true else 0.0
	_position = _goal
	_show()


func _process(delta: float) -> void:
	if is_equal_approx(_position, _goal):
		return
	_position = _goal if move_time <= 0.0 else move_toward(_position, _goal, delta / move_time)
	_show()


func _on_state_changed(is_on: bool) -> void:
	_goal = 1.0 if is_on else 0.0


func _show() -> void:
	frame = clampi(roundi(_position * float(hframes - 1)), 0, hframes - 1)
