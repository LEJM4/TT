class_name DayNightView
extends CanvasModulate
## DayNightView - tönt die Welt nach der Tageszeit (T1).
##
## Benutzung: day_night_view.tscn liegt im LevelFrame und in der Testkammer. Sie hört
## auf EventBus.day_time_changed und färbt die ganze Welt mit der Farbe der Uhrzeit
## aus der Werte-Datei (DayNightSettings): am Tag Weiß - unverändert -, am Abend
## orange, nachts bläulich gedimmt, am Morgen rosa.
## Was hell bleibt: die Bildebenen der Anzeigen - HUD, Fenster, Menüs - und Anzeigen
## in der Welt mit einem CanvasItemMaterial "Unshaded" - Taste E, Beute-Einblendung,
## Schadenszahlen, Sprechblasen, Lebensleisten, Emotes, Hinweise an Truhe und Ablage,
## "Gespeichert". Neue Anzeigen in der Welt bekommen dieses Material auch.
## Drinnen: Steht die eigene Figur (player_id, aus der Gruppe "players") in einem Raum
## mit RoomAmbient, gilt dessen feste Farbe - die Höhle ist dunkel, egal wie spät es
## ist. Der Wechsel kommt sofort; durch einen Durchgang also unter der Überblendung.
## Ohne Uhr bleibt die Welt ungetönt; nur Räume mit RoomAmbient haben ihre Farbe.
## Rein fürs Auge - sie entscheidet nichts. Im Online-Spiel hat jeder Bildschirm
## seine eigene.
##
## Abschalten: Knoten löschen - die Welt ist immer ungetönt.

## Werte-Datei mit den Farben der Tageszeiten.
@export var settings: DayNightSettings
## Nummer der Spielfigur, deren Ort zählt: die Figur dieses Bildschirms.
@export var player_id := 1

var _outside := Color.WHITE
var _player: Node2D


func _ready() -> void:
	if settings == null:
		push_warning("DayNightView: keine Werte-Datei gesetzt, nutze Standardwerte.")
		settings = DayNightSettings.new()
	color = Color.WHITE
	EventBus.day_time_changed.connect(_on_day_time_changed)
	EventBus.day_time_requested.emit()
	_apply()


func _process(_delta: float) -> void:
	_apply()


func _on_day_time_changed(seconds: float, _phase: StringName, _darkness: float) -> void:
	_outside = settings.tint_at(seconds)
	_apply()


func _apply() -> void:
	var wanted := _outside
	var player := _find_player()
	if player != null:
		var inside := RoomAmbient.find_at(get_tree(), player.global_position)
		if inside != null:
			wanted = inside.color
	if color != wanted:
		color = wanted


func _find_player() -> Node2D:
	if is_instance_valid(_player) and _player.is_inside_tree():
		return _player
	_player = null
	for node in get_tree().get_nodes_in_group("players"):
		if node.get("player_id") == player_id and node is Node2D:
			_player = node as Node2D
			break
	return _player
