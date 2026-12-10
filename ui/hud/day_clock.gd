extends TextureRect
## DayClock - Sonne oder Mond unten rechts (T1).
##
## Zeigt die Sonne am Morgen und am Tag, den Mond am Abend und in der Nacht - nach
## EventBus.day_time_changed; beim Erscheinen fragt es mit day_time_requested. Ohne
## Uhr, etwa in der Zeitkapsel, ist nichts zu sehen. Gilt für alle Spielfiguren
## gleich; bind() braucht es nicht. Rein fürs Auge - es entscheidet nichts.
##
## Abschalten: den Knoten aus hud.tscn löschen.

## Bild am Morgen und am Tag.
@export var sun_icon: Texture2D
## Bild am Abend und in der Nacht.
@export var moon_icon: Texture2D


func _ready() -> void:
	visible = false
	EventBus.day_time_changed.connect(_on_day_time_changed)
	EventBus.day_time_requested.emit()


func _on_day_time_changed(_seconds: float, phase: StringName, _darkness: float) -> void:
	var icon := sun_icon
	if phase == &"dusk" or phase == &"night":
		icon = moon_icon
	if texture != icon:
		texture = icon
	visible = icon != null
