class_name SharpView
extends Node
## SharpView - zeichnet das Spiel in der vollen Auflösung des Fensters (A4b).
##
## Das Spiel rechnet mit einer Bildfläche von 480 × 270. Von allein malt Godot sie
## auch nur in 480 × 270 Bildpunkten und vergrößert dann das fertige Bild. Die Bilder
## unter assets/nature/ und die feinen Figuren haben mehr Bildpunkte, als darauf
## passen. Solange dieser Knoten im Level liegt, malt Godot deshalb gleich in der
## Größe des Fensters: 1440 × 810, im Vollbild auf einem Full-HD-Monitor 1920 × 1080.
## Sonst bleibt alles, wie es ist: Kamera, Maus, Fenster und Anzeigen rechnen weiter
## mit 480 × 270, und die Grafik des Pakets sieht aus wie vorher.
## Bewegungen laufen weicher: Solange er da ist, rundet Godot Figuren nicht mehr auf
## ganze Pixel der Welt ("Snap 2D Transforms to Pixel" ist aus) - einer davon ist hier
## sechs Bildpunkte breit -, und die Kamera rundet auf die Bildpunkte des Bildschirms.
## Liegt im LevelFrame und so in jedem Level mit LevelFrame; die Testkammer hat ihn
## direkt. Mit dem Level geht er aus - dann gelten wieder die Einstellungen des Projekts.
## Rein fürs Auge; im Mehrspieler gilt er für jeden Bildschirm einzeln.
##
## Abschalten: Knoten löschen - Natur und Figuren sehen dann grob aus und laufen wie
## vorher.

# Wie viele davon gerade im Spiel sind, und die Einstellungen davor: Beim Wechsel des
# Levels darf der alte Knoten dem neuen nichts wegnehmen.
static var _active := 0
static var _mode_before := Window.CONTENT_SCALE_MODE_VIEWPORT
static var _snap_before := true


func _enter_tree() -> void:
	var window := get_tree().root
	if _active == 0:
		_mode_before = window.content_scale_mode
		_snap_before = window.snap_2d_transforms_to_pixel
	_active += 1
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	window.snap_2d_transforms_to_pixel = false


func _exit_tree() -> void:
	_active = maxi(_active - 1, 0)
	if _active > 0:
		return
	var window := get_tree().root
	window.content_scale_mode = _mode_before
	window.snap_2d_transforms_to_pixel = _snap_before
