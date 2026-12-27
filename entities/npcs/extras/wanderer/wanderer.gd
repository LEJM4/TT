class_name Wanderer
extends ExtraNpc
## Wanderer - ein Statist, der geht und steht (N2): von Wegpunkt zu Wegpunkt oder im
## Umkreis, mit Pausen, in denen er sich umschaut; nachts an seinem Schlafplatz.
##
## Benutzung: wanderer.tscn ins Level ziehen, in einen Raum, und hier am Statisten
## einstellen - nicht an seinem Kind Wander, das bekommt die Werte von ihm:
##   skin           wie er aussieht, ein CharacterSkin aus data/skins/
##   route          ein Knoten mit Wegpunkten (Marker2D) als Kindern, in Reihenfolge
##   back_and_forth hin und zurück; aus: im Kreis
##   area / roam_radius  ohne route: im Revier oder in diesem Umkreis um den Start
##   sleep_spot     wo er nachts steht, sleep_look_at wohin er dort blickt
## Tag und Nacht sagt ihm sein Kind "DayGate" (Morgen und Tag: unterwegs; Abend und
## Nacht: am Schlafplatz). Den Weg um Hindernisse findet sein "Navigator" (N1).
## Als Statist (ExtraNpc) ist er nicht ansprechbar, nicht angreifbar und ohne
## Kollision; steht die Figur oder der Begleiter im Weg, wartet er kurz und schaut
## sie an, dann kehrt er um. Jeder Rechner lässt seine Statisten selbst gehen; der
## Spielstand merkt sich nichts von ihm. Das Gehen steckt im Baustein Wander
## (components/wander/), den später auch NPCs bekommen, mit denen man spricht.
## Werte: data/npcs/wander.tres.
##
## Abschalten: Knoten löschen - die Welt läuft ohne ihn weiter. Ohne Navigator geht
## er geradewegs, ohne DayGate auch nachts.

## Aussehen; leer: das aus der Szene.
@export var skin: CharacterSkin
## Knoten mit den Wegpunkten (Marker2D) als Kindern, in ihrer Reihenfolge. Leer: Umkreis.
@export var route: Node2D
## Hin und zurück (an), sonst im Kreis.
@export var back_and_forth := true
## Ohne route: streift in diesem Revier (Territory). Geht vor roam_radius.
@export var area: Territory
## Ohne route und area: streift so weit um seinen Startpunkt, in Pixeln. 0: steht.
@export var roam_radius := 0.0
## Wo er nachts steht. Leer: Er bleibt stehen, wo er ist.
@export var sleep_spot: Node2D
## Wohin er am Schlafplatz blickt, etwa zum Lagerfeuer. Leer: nach unten.
@export var sleep_look_at: Node2D
## Eigene Werte fürs Gehen (L3a), etwa für spielende Kinder. Leer: die aus wander.tres.
@export var walk_settings: WanderSettings

## Blickrichtung - so zeigt sein CharacterView, wohin er schaut.
var facing := Vector2.DOWN

@onready var _view := get_node_or_null("CharacterView") as CharacterView
@onready var _wander := get_node_or_null("Wander") as Wander


func _ready() -> void:
	super()
	if _view != null and skin != null:
		_view.set_skin(skin)
	if _wander == null:
		push_warning("Wanderer %s: kein Kind Wander - er steht still." % name)
		return
	_wander.route = route
	_wander.back_and_forth = back_and_forth
	_wander.area = area
	_wander.roam_radius = roam_radius
	_wander.sleep_spot = sleep_spot
	_wander.sleep_look_at = sleep_look_at
	if walk_settings != null:
		_wander.settings = walk_settings


## Was er gerade tut: "walk", "pause", "wait", "to_sleep", "sleep"; ohne Wander leer.
func get_state() -> StringName:
	return _wander.state if _wander != null else &""
