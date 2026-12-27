class_name Smog
extends Node2D
## Smog - Dunst, der langsam über die Stadt zieht (L4a).
##
## Große, blasse Schwaden aus dem Bild cloud treiben mit wind über das Gebiet area, das so groß
## wie das Level sein soll. Wer rechts hinauszieht, kommt links wieder herein. Sie liegen über der
## Welt, aber unter Anzeigen, und werden nachts mit dunkel.
## Rein fürs Auge - er entscheidet nichts und läuft auf jedem Rechner für sich.
##
## Abschalten: Knoten löschen - klare Luft.

## Zeichenebene: über allen Häusern, unter Splittern, Lebensleisten und Sprechblasen.
const CLOUD_Z_INDEX := 36

## Bild einer Schwade.
@export var cloud: Texture2D
## Bildpunkte je Pixel der Welt.
@export_range(0.25, 8.0, 0.25) var density := 1.0
## Hierüber zieht er, vom Ort des Knotens aus.
@export var area := Vector2(1280.0, 928.0)
## So viele Schwaden.
@export_range(0, 60) var count := 26
## Zugrichtung und Tempo, in Pixeln je Sekunde.
@export var wind := Vector2(7.0, -1.0)
## So deckend sind sie höchstens.
@export_range(0.0, 1.0, 0.01) var strength := 0.24

var _clouds: Array[Sprite2D] = []
var _speeds: Array[float] = []


func _ready() -> void:
	if cloud == null:
		push_warning("Smog: kein Bild gewählt - die Luft bleibt klar.")
		set_process(false)
		return
	# Immer dieselbe Verteilung, damit sich nichts ballt.
	var random := RandomNumberGenerator.new()
	random.seed = 4
	for index in count:
		var sprite := Sprite2D.new()
		sprite.texture = cloud
		sprite.scale = Vector2.ONE / density * random.randf_range(0.7, 1.35)
		sprite.flip_h = random.randf() < 0.5
		sprite.modulate = Color(1.0, 1.0, 1.0, strength * random.randf_range(0.55, 1.0))
		sprite.z_index = CLOUD_Z_INDEX
		sprite.position = Vector2(area.x * (index + random.randf()) / maxi(count, 1), area.y * random.randf())
		add_child(sprite)
		_clouds.append(sprite)
		_speeds.append(random.randf_range(0.6, 1.4))


func _process(delta: float) -> void:
	for index in _clouds.size():
		var sprite := _clouds[index]
		var half := cloud.get_size() * sprite.scale * 0.5
		var at := sprite.position + wind * _speeds[index] * delta
		at.x = wrapf(at.x, -half.x, area.x + half.x)
		at.y = wrapf(at.y, -half.y, area.y + half.y)
		sprite.position = at
