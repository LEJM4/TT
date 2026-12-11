class_name AntSettings
extends Resource
## AntSettings - Werte und Aussehen der Ameisen (T4).
##
## Eine Datei für alle Ameisenhaufen: data/animals/ants.tres. Ohne Bild (texture leer)
## malt sie einen Platzhalter: zwei dunkelbraune Pixel in Laufrichtung, auf dem Rückweg
## vorn ein heller Krümel. Mit Bild zeigt sie es in frame_count gleich breiten Bildern
## nebeneinander, frames_per_second je Sekunde; das Bild blickt nach rechts und wird in
## Schritten von 90 Grad in die Laufrichtung gedreht, der Krümel liegt davor.

## Die acht Schritte zum Nachbarpixel, im Uhrzeigersinn ab rechts.
const STEPS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1),
	Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
]

@export_group("Ameisenstraße")
## So viele Ameisen hat ein Haufen mindestens ...
@export_range(0, 24) var ant_count_min := 6
## ... und höchstens; jeder Haufen würfelt beim Erscheinen.
@export_range(0, 24) var ant_count_max := 12
## Lauftempo in Pixeln je Sekunde.
@export_range(1.0, 60.0, 0.5) var walk_speed := 12.0
## So viel schneller oder langsamer ist jede Ameise, als Anteil: 0,05 heißt bis zu 5 %.
@export_range(0.0, 0.5, 0.01) var speed_spread := 0.05
## Abstand beim Aufbruch: So viele Sekunden nach der vorigen verlässt die nächste den
## Bau - von ...
@export_range(0.1, 10.0, 0.05) var departure_gap_min := 0.4
## ... bis. Kleine Abstände ergeben eine Kolonne.
@export_range(0.1, 10.0, 0.05) var departure_gap_max := 0.8
## So lange bleibt eine Ameise am Ende der Straße und holt ihren Krümel, in Sekunden -
## von ...
@export_range(0.0, 10.0, 0.1) var pickup_time_min := 0.6
## ... bis.
@export_range(0.0, 10.0, 0.1) var pickup_time_max := 1.2
## So lange bleibt sie zwischen zwei Gängen im Bau, in Sekunden - von ...
@export_range(0.0, 30.0, 0.1) var rest_time_min := 0.5
## ... bis.
@export_range(0.0, 30.0, 0.1) var rest_time_max := 1.5
## Ohne Linie laufen sie zu einem Punkt so weit vom Haufen, in Kacheln.
@export_range(0.5, 10.0, 0.5) var fallback_tiles := 2.5
## Hin- und Rückweg liegen so weit neben der Linie, in Pixeln - so kommen sie
## aneinander vorbei.
@export_range(0.0, 4.0, 0.5) var lane_offset := 1.0
## So weit schlängeln sie sich zur Seite, in Pixeln.
@export_range(0.0, 4.0, 0.1) var wiggle := 0.8
## Nach so vielen Pixeln Weg wiederholt sich das Schlängeln.
@export_range(2.0, 64.0, 1.0) var wiggle_length := 14.0

@export_group("Aufscheuchen")
## Mitglieder dieser Gruppen scheuchen die Ameisen auf: Spielfiguren und Begleiter.
@export var scare_groups: Array[StringName] = [&"players", &"companions"]
## So nah muss eine Figur einer Ameise kommen, in Kacheln.
@export_range(0.25, 4.0, 0.25) var scare_tiles := 1.25
## Nur eine Figur, die sich mindestens so schnell bewegt, scheucht sie auf, in Pixeln je
## Sekunde. Wer still steht, über den laufen sie hinweg.
@export_range(0.0, 200.0, 1.0) var scare_speed := 20.0
## So schnell stieben sie auseinander, in Pixeln je Sekunde.
@export_range(1.0, 120.0, 1.0) var flee_speed := 36.0
## So lange laufen sie davon, in Sekunden - von ...
@export_range(0.05, 3.0, 0.05) var flee_time_min := 0.3
## ... bis.
@export_range(0.05, 3.0, 0.05) var flee_time_max := 0.6
## Dann bleiben sie stehen, bevor sie zurückfinden, in Sekunden - von ...
@export_range(0.0, 5.0, 0.1) var calm_time_min := 0.6
## ... bis.
@export_range(0.0, 5.0, 0.1) var calm_time_max := 1.2
## Zurück zur Straße laufen sie um diesen Faktor schneller.
@export_range(0.5, 3.0, 0.05) var return_speed_factor := 1.3

@export_group("Aussehen")
## Bild einer Ameise, mit Blick nach rechts; leer: der Platzhalter.
@export var texture: Texture2D
## So viele Bilder liegen im Bild nebeneinander.
@export_range(1, 8) var frame_count := 1
## Bilder je Sekunde beim Laufen.
@export_range(1.0, 30.0, 0.5) var frames_per_second := 8.0
## Farbe der Ameise im Platzhalter.
@export var body_color := Color(0.2, 0.11, 0.06)
## Farbe des Krümels, den sie auf dem Rückweg trägt.
@export var crumb_color := Color(0.97, 0.92, 0.74)


## Würfelt die Zahl der Ameisen eines Haufens.
func roll_count() -> int:
	return randi_range(mini(ant_count_min, ant_count_max), maxi(ant_count_min, ant_count_max))


## Würfelt eine Zeit zwischen low und high, in Sekunden.
func roll_time(low: float, high: float) -> float:
	return randf_range(minf(low, high), maxf(low, high))


## Würfelt das Tempo einer Ameise, in Pixeln je Sekunde.
func roll_speed() -> float:
	return walk_speed * (1.0 + randf_range(-speed_spread, speed_spread))


## Der Umkreis, in dem eine Figur aufscheucht, in Pixeln.
func scare_radius() -> float:
	return scare_tiles * 16.0


## Bild Nummer frame zur Zeit seconds.
func frame_at(seconds: float) -> int:
	return int(floorf(seconds * frames_per_second))


## Der Schritt zum Nachbarpixel in Laufrichtung heading - eine der acht Richtungen.
static func step_of(heading: Vector2) -> Vector2i:
	if heading.length_squared() < 0.0001:
		return STEPS[0]
	return STEPS[posmod(roundi(heading.angle() / (PI / 4.0)), STEPS.size())]


## Malt eine Ameise auf canvas: der Kopf bei at, Blick nach heading, carrying mit
## Krümel. Nur im Zeichnen von canvas aufrufen (draw oder _draw).
func draw_ant(canvas: CanvasItem, at: Vector2, heading: Vector2, carrying: bool, frame: int) -> void:
	var head := at.round()
	var step := Vector2(step_of(heading))
	if texture != null:
		var count := maxi(frame_count, 1)
		var size := Vector2(floorf(texture.get_width() / float(count)), texture.get_height())
		var source := Rect2(Vector2(size.x * posmod(frame, count), 0.0), size)
		# In Schritten von 90 Grad: rechts, unten, links, oben.
		var quarter := posmod(roundi(heading.angle() / (PI / 2.0)), 4)
		canvas.draw_set_transform(head + Vector2(0.5, 0.5), quarter * PI / 2.0)
		canvas.draw_texture_rect_region(texture, Rect2((-size * 0.5).floor(), size), source)
		canvas.draw_set_transform(Vector2.ZERO)
		if carrying:
			var reach := ceilf(size.x * 0.5)
			canvas.draw_rect(Rect2(head + Vector2(STEPS[quarter * 2]) * reach, Vector2.ONE), crumb_color)
		return
	canvas.draw_rect(Rect2(head - step, Vector2.ONE), body_color)
	canvas.draw_rect(Rect2(head, Vector2.ONE), body_color)
	if carrying:
		canvas.draw_rect(Rect2(head + step, Vector2.ONE), crumb_color)
