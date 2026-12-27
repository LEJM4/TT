class_name SeeThrough
extends Area2D
## SeeThrough - macht einen Baum durchsichtig, solange jemand hinter ihm steht (A4b).
##
## Benutzung: see_through.tscn als Kind an den Baum hängen und darunter eine
## CollisionShape2D über die Krone legen. Das Bild ist image, von allein das
## Geschwister "Image". Steht jemand in der Fläche, wird das Bild blass; ist sie
## wieder leer, wird es voll.
## Wer zählt, sagt collision_mask: Spielfiguren, Gegner und Begleiter. So bleibt auch
## ein Gegner zu sehen, der hinter einem Baum lauert, und im Mehrspieler jede Figur.
## Die Fläche liegt über dem Fuß des Baums: Wer darin steht, steht dahinter - wer vor
## dem Stamm steht, berührt sie nicht.
## Werte: data/world/see_through.tres, für alle Bäume dieselben. Rein fürs Auge - der
## Baustein entscheidet nichts.
##
## Abschalten: Knoten löschen - der Baum bleibt immer voll zu sehen.

## Werte-Datei: wie blass und wie schnell.
@export var settings: SeeThroughSettings
## Das Bild, das blass wird.
@export var image: NodePath = ^"../Image"

var _picture: CanvasItem
# Alle, die gerade dahinter stehen.
var _behind: Array[Node2D] = []


func _ready() -> void:
	set_process(false)
	if settings == null:
		push_warning("SeeThrough an %s: keine Werte-Datei gesetzt, nutze Standardwerte." % get_parent().name)
		settings = SeeThroughSettings.new()
	_picture = get_node_or_null(image) as CanvasItem
	if _picture == null:
		push_warning("SeeThrough an %s: Das Bild \"%s\" fehlt, nichts wird durchsichtig." % [get_parent().name, image])
		return
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _exit_tree() -> void:
	# Fällt der Baustein zur Laufzeit weg, bleibt kein blasses Bild zurück.
	if is_instance_valid(_picture):
		_picture.self_modulate.a = 1.0


func _process(delta: float) -> void:
	if not is_instance_valid(_picture):
		# Das Bild ist weg - dann gibt es nichts mehr zu tun.
		set_process(false)
		return
	var goal := settings.faded_alpha if is_covering() else 1.0
	var way := maxf(1.0 - settings.faded_alpha, 0.001)
	var step := way * delta / maxf(settings.fade_time, 0.001)
	_picture.self_modulate.a = move_toward(_picture.self_modulate.a, goal, step)
	if is_equal_approx(_picture.self_modulate.a, goal):
		set_process(false)


## Steht gerade jemand dahinter?
func is_covering() -> bool:
	return not _behind.is_empty()


func _on_body_entered(body: Node2D) -> void:
	if not _behind.has(body):
		_behind.append(body)
	set_process(true)


func _on_body_exited(body: Node2D) -> void:
	_behind.erase(body)
	set_process(true)
