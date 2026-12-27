class_name GuardShieldView
extends Sprite2D
## GuardShieldView - zeigt den Schild vor dem Bronzewächter (L2b).
##
## Er liest nur zu: Blickt der Wächter nach unten, liegt der Schild vor ihm, nach oben hinter
## ihm, zur Seite schmal daneben. Betäubt oder ohne Dienst lässt er ihn sinken.
##
## Abschalten: Knoten löschen - er trägt den Schild unsichtbar weiter.

## Bild von vorn.
@export var front: Texture2D
## Bild von der Seite.
@export var side: Texture2D
## Bild von hinten - so sieht man den Schild, wenn er nach oben blickt.
@export var back: Texture2D
## So weit neben der Mitte trägt er ihn zur Seite, in Pixeln.
@export_range(0.0, 20.0, 0.5) var side_distance := 7.0
## So hoch trägt er ihn, in Pixeln über der Mitte; betäubt lehnt der Schild am Boden.
@export_range(-20.0, 20.0, 0.5) var height := 0.0

var _guard: BronzeGuard


func _ready() -> void:
	_guard = get_parent() as BronzeGuard
	if _guard == null:
		push_warning("GuardShieldView: hängt an keinem Bronzewächter.")
		set_process(false)


func _process(_delta: float) -> void:
	visible = not _guard.is_dead
	var way := _guard.facing
	var drop := 0.0 if _guard.is_covered() else 5.0
	if absf(way.x) > absf(way.y):
		texture = side
		position = Vector2(signf(way.x) * side_distance, drop - height)
		show_behind_parent = false
		return
	texture = front if way.y > 0.0 else back
	position = Vector2(0.0, (3.0 if way.y > 0.0 else -5.0) + drop - height)
	show_behind_parent = way.y <= 0.0
