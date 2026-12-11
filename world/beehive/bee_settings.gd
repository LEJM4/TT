class_name BeeSettings
extends Resource
## BeeSettings - Werte und Aussehen der Bienen (T3).
##
## Eine Datei für alle Stöcke: data/animals/bees.tres. Der Schwarm aus einem
## zerstörten Stock malt seine Bienen mit demselben Aussehen (BeeSwarmStats.look).
## Ohne Bild (texture leer) malt sie einen Platzhalter: gelber Leib mit dunklem
## Streifen und hellen Flügeln, die schlagen - drei mal zwei Pixel. Mit Bild zeigt
## sie es in frame_count gleich breiten Bildern nebeneinander, frames_per_second je
## Sekunde, nach links gespiegelt.

@export_group("Ausflug")
## So viele Bienen hat ein Stock mindestens ...
@export_range(0, 12) var bee_count_min := 3
## ... und höchstens; jeder Stock würfelt beim Erscheinen.
@export_range(0, 12) var bee_count_max := 5
## Blumen in diesem Umkreis um den Stock fliegen sie an, in Kacheln.
@export_range(1.0, 20.0, 0.5) var flower_tiles := 8.0
## Ohne Blumen schwirren sie in diesem Umkreis um den Stock, in Kacheln.
@export_range(0.5, 8.0, 0.5) var wander_tiles := 2.5
## Fluggeschwindigkeit in Pixeln je Sekunde.
@export_range(5.0, 120.0, 1.0) var flight_speed := 28.0
## So weit schlingert eine Biene im Flug zur Seite, in Pixeln.
@export_range(0.0, 12.0, 0.5) var wobble := 3.0
## Flughöhe über dem Boden in Pixeln; ihr Schatten bleibt am Boden.
@export_range(0.0, 24.0, 0.5) var fly_height := 8.0
## So lange sammelt sie an einer Blume Nektar, in Sekunden - von ...
@export_range(0.0, 20.0, 0.1) var nectar_time_min := 2.0
## ... bis.
@export_range(0.0, 20.0, 0.1) var nectar_time_max := 4.0
## So lange bleibt sie zwischen zwei Ausflügen im Stock, in Sekunden - von ...
@export_range(0.0, 30.0, 0.1) var rest_time_min := 1.5
## ... bis. Am Morgen fliegen sie nach und nach aus, höchstens so spät.
@export_range(0.0, 30.0, 0.1) var rest_time_max := 5.0

@export_group("Aussehen")
## Bild der Biene; leer: der Platzhalter.
@export var texture: Texture2D
## So viele Bilder liegen im Bild nebeneinander, etwa 2: Flügel oben und unten.
@export_range(1, 8) var frame_count := 2
## Bilder je Sekunde im Flug.
@export_range(1.0, 30.0, 0.5) var frames_per_second := 12.0
## Farbe des Leibs im Platzhalter.
@export var body_color := Color(0.98, 0.78, 0.18)
## Farbe des Streifens im Platzhalter.
@export var stripe_color := Color(0.16, 0.12, 0.08)
## Farbe der Flügel im Platzhalter.
@export var wing_color := Color(0.95, 0.97, 1.0, 0.9)
## Farbe des Schattens am Boden.
@export var shadow_color := Color(0.0, 0.0, 0.0, 0.25)


## Würfelt die Zahl der Bienen eines Stocks.
func roll_count() -> int:
	var low := mini(bee_count_min, bee_count_max)
	var high := maxi(bee_count_min, bee_count_max)
	return randi_range(low, high)


## Würfelt eine Zeit zwischen low und high, in Sekunden.
func roll_time(low: float, high: float) -> float:
	return randf_range(minf(low, high), maxf(low, high))


## Bild Nummer frame der Flügel zur Zeit seconds, für eine Biene mit eigenem Takt.
func frame_at(seconds: float) -> int:
	return int(floorf(seconds * frames_per_second))


## Malt eine Biene auf canvas, die Mitte bei at; frame zählt fort, alpha blendet aus.
## Nur im Zeichnen von canvas aufrufen (draw oder _draw).
func draw_bee(canvas: CanvasItem, at: Vector2, frame: int, alpha := 1.0, facing_left := false) -> void:
	if texture != null:
		var count := maxi(frame_count, 1)
		var size := Vector2(texture.get_width() / float(count), texture.get_height())
		var source := Rect2(Vector2(size.x * posmod(frame, count), 0.0), size)
		var rect := Rect2((at - size * 0.5).round(), size)
		if facing_left:
			rect = Rect2(rect.position + Vector2(size.x, 0.0), Vector2(-size.x, size.y))
		canvas.draw_texture_rect_region(texture, rect, source, Color(1.0, 1.0, 1.0, alpha))
		return
	var base := at.round()
	var wing := Color(wing_color, wing_color.a * alpha)
	if posmod(frame, 2) == 0:
		canvas.draw_rect(Rect2(base + Vector2(-1.0, -2.0), Vector2.ONE), wing)
		canvas.draw_rect(Rect2(base + Vector2(1.0, -2.0), Vector2.ONE), wing)
	else:
		canvas.draw_rect(Rect2(base + Vector2(-2.0, -1.0), Vector2.ONE), wing)
		canvas.draw_rect(Rect2(base + Vector2(2.0, -1.0), Vector2.ONE), wing)
	canvas.draw_rect(Rect2(base + Vector2(-1.0, -1.0), Vector2(3.0, 2.0)), Color(body_color, body_color.a * alpha))
	canvas.draw_rect(Rect2(base + Vector2(0.0, -1.0), Vector2(1.0, 2.0)), Color(stripe_color, stripe_color.a * alpha))


## Malt den Schatten einer Biene auf canvas, am Boden bei at.
func draw_shadow(canvas: CanvasItem, at: Vector2, alpha := 1.0) -> void:
	canvas.draw_rect(Rect2(at.round() + Vector2(-1.0, 0.0), Vector2(3.0, 1.0)), Color(shadow_color, shadow_color.a * alpha))
