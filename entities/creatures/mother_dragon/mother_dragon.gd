class_name MotherDragon
extends StaticBody2D
## MotherDragon - die grosse Mutter des Babydrachen (L3c), zusammengesetzt aus Kopf,
## Körpergliedern, Schwanz und Flügeln.
##
## Sie zeigt nur, wie es ihr geht, und steht im Weg - entscheiden und sprechen tun andere:
## in der Schatzkammer die Steuerung DragonRescue, im Dorf ein NPC, unter dem sie hängt.
## Angekettet (start_free aus) liegt sie traurig da, mit Eisenbändern am Körper. set_free()
## lässt die Bänder springen: Sie richtet sich auf und breitet die Flügel aus. roar() lässt
## sie brüllen, take_off() abheben. Sie atmet immer.
## Alles ist ein einziges Bild an einem Ort: Wer weiter unten steht, steht vor ihr.
## Ort: Mitte, unten.
##
## Abschalten: Knoten löschen - das Nest ist leer.

## Sie ist frei.
signal freed
## Sie brüllt.
signal roared

enum Mood { SAD, CALM, ROARING }

## Lage der Körperglieder in Pixeln, angekettet und frei - gleich viele.
const CHAINED: Array[Vector2] = [Vector2(0, -44), Vector2(24, -54), Vector2(50, -52), Vector2(70, -38), Vector2(78, -18), Vector2(68, 0), Vector2(-26, -52), Vector2(-46, -40)]
const FREE: Array[Vector2] = [Vector2(0, -66), Vector2(22, -74), Vector2(44, -66), Vector2(56, -46), Vector2(48, -26), Vector2(26, -14), Vector2(0, -10), Vector2(-26, -14)]
## Diese Glieder tragen ein Eisenband, solange sie angekettet ist.
const IRON: Array[int] = [0, 4]
## Kopf, Schwanz und Flügelgelenk: angekettet, frei.
const HEAD_AT: Array[Vector2] = [Vector2(0, -20), Vector2(0, -42)]
const TAIL_AT: Array[Vector2] = [Vector2(48, 12), Vector2(-50, -22)]
const TAIL_ANGLE: Array[float] = [60.0, 70.0]
const WING_AT: Array[Vector2] = [Vector2(12, -44), Vector2(10, -64)]
## Der Kopf zählt beim Übereinanderlegen so weit unten, in Pixeln unter seiner Mitte.
const HEAD_DEPTH := 20.0
const HEAD_CELL := Vector2(88, 112)
const WING_CELL := Vector2(288, 288)
## Reihenfolge der Flügelbilder beim Schlagen.
const FLAP: Array[int] = [1, 2, 3, 2]
const SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.28)

## Ist sie von Anfang an frei?
@export var start_free := false

@export_group("Bilder")
## Kopf: traurig, ruhig, brüllend nebeneinander.
@export var head_sheet: Texture2D
@export var green_body: Texture2D
@export var cream_body: Texture2D
@export var iron_body: Texture2D
@export var tail: Texture2D
## Rechter Flügel in vier Haltungen nebeneinander: gefaltet, unten, halb, oben.
@export var wing_sheet: Texture2D

@export_group("Bewegung")
## So lange braucht sie, um sich aufzurichten, in Sekunden.
@export_range(0.0, 5.0, 0.05) var rise_time := 0.9
## So weit heben sich ihre Glieder beim Atmen, in Pixeln.
@export_range(0.0, 5.0, 0.1) var breath_height := 1.1
## Atemzüge pro Sekunde.
@export_range(0.05, 5.0, 0.05) var breath_rate := 0.4
## Flügelschläge pro Sekunde beim Fliegen.
@export_range(0.5, 10.0, 0.1) var flap_rate := 2.2
## So hoch steigt sie beim Abheben, in Pixeln.
@export_range(0.0, 600.0, 1.0) var fly_height := 220.0

var mood := Mood.SAD
var is_free := false

var _clock := 0.0
# 0 angekettet, 1 aufgerichtet; dazwischen richtet sie sich auf.
var _rise := 0.0
var _lift := 0.0
var _is_flying := false
var _roar_left := 0.0


func _ready() -> void:
	if start_free:
		is_free = true
		_rise = 1.0
		mood = Mood.CALM


func _process(delta: float) -> void:
	_clock += delta
	if is_free:
		_rise = minf(_rise + delta / maxf(rise_time, 0.01), 1.0)
	if _roar_left > 0.0:
		_roar_left -= delta
		if _roar_left <= 0.0:
			mood = Mood.CALM if is_free else Mood.SAD
	queue_redraw()


## Die Ketten springen: Sie richtet sich auf. at_once: ohne Bewegung, etwa beim Laden.
func set_free(at_once := false) -> void:
	if is_free:
		return
	is_free = true
	mood = Mood.CALM
	if at_once:
		_rise = 1.0
	freed.emit()


## Sie brüllt so lange, in Sekunden.
func roar(time := 1.2) -> void:
	mood = Mood.ROARING
	_roar_left = time
	roared.emit()


## Hebt ab und verschwindet nach oben; so lange dauert es, in Sekunden.
func take_off(time := 1.4) -> void:
	_is_flying = true
	var tween := create_tween()
	tween.tween_property(self, "_lift", fly_height, maxf(time, 0.05)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Sitzt sie wieder am Boden?
func land() -> void:
	_is_flying = false
	_lift = 0.0


func _draw() -> void:
	var share := ease(_rise, -1.8)
	var shake := Vector2(sin(_clock * 60.0), 0.0) if mood == Mood.ROARING else Vector2.ZERO
	_draw_shadow(share)
	var lift := Vector2(0.0, -_lift) + shake
	_draw_wings(WING_AT[0].lerp(WING_AT[1], share) + lift)
	# Von hinten nach vorn: Was weiter unten liegt, liegt davor.
	var parts: Array[Dictionary] = []
	for index in CHAINED.size():
		var place := CHAINED[index].lerp(FREE[index], share)
		var texture := cream_body if index % 2 == 0 else green_body
		if not is_free and IRON.has(index):
			texture = iron_body
		parts.append({"depth": place.y, "texture": texture, "place": place + _breath(index)})
	var tail_place := TAIL_AT[0].lerp(TAIL_AT[1], share)
	parts.append({"depth": tail_place.y, "texture": tail, "place": tail_place, "angle": lerpf(TAIL_ANGLE[0], TAIL_ANGLE[1], share) + sin(_clock * 1.7) * 5.0})
	var head_place := HEAD_AT[0].lerp(HEAD_AT[1], share)
	parts.append({"depth": head_place.y + HEAD_DEPTH, "texture": head_sheet, "place": head_place + _breath(0) * 1.4, "is_head": true})
	parts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["depth"]) < float(b["depth"]))
	for part in parts:
		_draw_part(part, lift)


func _draw_part(part: Dictionary, lift: Vector2) -> void:
	var texture := part["texture"] as Texture2D
	if texture == null:
		return
	# Zwei Bildpunkte sind ein Pixel der Welt.
	draw_set_transform((part["place"] as Vector2) + lift, deg_to_rad(float(part.get("angle", 0.0))), Vector2(0.5, 0.5))
	if part.has("is_head"):
		draw_texture_rect_region(texture, Rect2(-HEAD_CELL * 0.5, HEAD_CELL), Rect2(Vector2(HEAD_CELL.x * mood, 0.0), HEAD_CELL))
	else:
		draw_texture(texture, -texture.get_size() * 0.5)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_wings(place: Vector2) -> void:
	if wing_sheet == null:
		return
	var frame := 0
	if _is_flying or mood == Mood.ROARING:
		frame = FLAP[int(_clock * flap_rate * FLAP.size()) % FLAP.size()]
	elif _rise >= 1.0:
		# In Ruhe halb offen, ab und zu ein kleiner Schlag.
		frame = 1 if fmod(_clock, 4.0) < 0.35 else 2
	elif _rise > 0.35:
		frame = 1
	var cell := Rect2(Vector2(WING_CELL.x * frame, 0.0), WING_CELL)
	for side: float in [1.0, -1.0]:
		draw_set_transform(Vector2(place.x * side, place.y), 0.0, Vector2(0.5 * side, 0.5))
		draw_texture_rect_region(wing_sheet, Rect2(-WING_CELL * 0.5, WING_CELL), cell)
	draw_set_transform_matrix(Transform2D.IDENTITY)


# Ihr Schatten bleibt am Boden und wird kleiner, wenn sie abhebt.
func _draw_shadow(share: float) -> void:
	var size := 1.0 - 0.6 * clampf(_lift / maxf(fly_height, 1.0), 0.0, 1.0)
	draw_set_transform(Vector2(14.0, -16.0).lerp(Vector2(8.0, -16.0), share), 0.0, Vector2(1.0, 0.36))
	draw_circle(Vector2.ZERO, 72.0 * size, SHADOW_COLOR)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _breath(index: int) -> Vector2:
	return Vector2(0.0, sin(_clock * TAU * breath_rate - index * 0.8) * breath_height)
