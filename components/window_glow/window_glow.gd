class_name WindowGlow
extends Sprite2D
## WindowGlow - lässt Fenster und Zifferblätter im Dunkeln leuchten (L4a).
##
## Hängt als Kind "WindowGlow" neben dem Bild (Kind "Image") eines Hauses. Sein Blatt zeigt nur die
## hellen Scheiben, an derselben Stelle wie im Bild, und ist "Unshaded": Am Tag sieht man keinen
## Unterschied, nachts bleiben sie hell. Wird das Haus durchsichtig, weil jemand dahinter steht
## (SeeThrough), wird er es mit.
## Rein fürs Auge - er entscheidet nichts.
##
## Abschalten: Knoten löschen - nachts sind die Fenster dunkel.

## Das Bild, zu dem er gehört.
@export var image: NodePath = ^"../Image"
## So hell leuchtet er bei voller Dunkelheit.
@export_range(0.0, 1.0, 0.05) var strength := 0.9

var _picture: CanvasItem
var _darkness := 0.0


func _ready() -> void:
	_picture = get_node_or_null(image) as CanvasItem
	EventBus.day_time_changed.connect(_on_day_time_changed)
	EventBus.day_time_requested.emit()
	_update()


func _process(_delta: float) -> void:
	_update()


func _on_day_time_changed(_seconds: float, _phase: StringName, darkness: float) -> void:
	_darkness = darkness


func _update() -> void:
	var alpha := clampf(_darkness * 1.6, 0.0, 1.0) * strength
	if is_instance_valid(_picture):
		alpha *= _picture.self_modulate.a
	self_modulate.a = alpha
	visible = alpha > 0.01
