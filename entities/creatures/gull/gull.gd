class_name Gull
extends GroundThief
## Gull - die Möwe im Hafen (L2a): stibitzt Wurfsterne, die am Boden liegen.
##
## Was sie tut, steht im GroundThief; hier steht nur, wie sie aussieht. Ihr Bild "CharacterView"
## ist ein AnimatedSprite2D mit zwei Animationen: "fly", solange sie in der Luft ist, und "sit"
## im Nest. Es zeigt nach rechts und wird für links gespiegelt.
##
## Abschalten: Knoten löschen.

@onready var _bird := get_node_or_null("CharacterView") as AnimatedSprite2D


func _process(_delta: float) -> void:
	if _bird == null:
		return
	if absf(facing.x) > 0.15:
		_bird.flip_h = facing.x < 0.0
	var wanted := &"sit" if mode == Mode.REST else &"fly"
	if _bird.animation != wanted or not _bird.is_playing():
		_bird.play(wanted)
