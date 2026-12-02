class_name Room
extends Node2D
## Room - ein Raum eines Levels (M18).
##
## Ein Level besteht aus Räumen in seiner eigenen Szene, etwa die Halle und der
## Ostraum der Testkammer. Ein Raum ist eine Fläche: size Pixel ab seinem Ort,
## nach rechts und unten. Der RoomWatcher des Levels merkt, in welchem Raum die
## Mitte einer Spielfigur liegt. Mit der Kamera-Einstellung ROOM bleibt die
## Kamera dieser Figur in seinen Grenzen und gleitet beim Wechsel hinüber; seit
## M20 folgt sie sonst frei. Seit M20b zeigt die Karte auf M die Räume, die schon
## betreten wurden (RoomExplorer), mit ihrem Namen title. Seit A4 zeigt sie nur
## die Räume des Gebiets (map_area), in dem die Figur ist - in einer Höhle nur die Höhle.
## Auf Wunsch malt der Raum seinen Boden und ein Raster (draw_floor) - seit A4 ganz
## unten (FLOOR_Z_INDEX): Gemalte Bodenkacheln decken ihn zu, wo es sie gibt.
## Wände, Blöcke und Dinge eines Raums liegen am besten als seine Kinder: Sie stehen
## dann relativ zu seinem Ort, und sein Boden liegt unter ihnen. Dinge, die sich
## ihren Zustand merken (Persistent), behalten ihn über ihren Pfad im Level.
## Steht in der Gruppe "rooms".
## Zeichenebenen (A4), von unten: Boden des Raums -20, Bodenkacheln -10, was flach
## auf dem Boden liegt -5 - Spuren, Druckplatten, Schadensfelder -, die Welt 0 - nach
## Höhe sortiert, wo das Level Y-Sort nutzt -, was immer darüber liegt 10 - Kronen,
## Dächer -, Lebensleisten und Sprechblasen 40, Effekte 50, Hinweise 100.
##
## Abschalten: Knoten löschen - die Fläche gehört dann zu keinem Raum: Die Karte
## zeigt sie nicht, und mit ROOM nimmt die Kamera dort die Grenzen des Raums, in
## dem die Figur zuletzt war.

## Zeichenebene des Bodens (A4): unter den Bodenkacheln (-10) und allem, was flach
## auf dem Boden liegt (-5).
const FLOOR_Z_INDEX := -20

## Kennung des Raums, etwa "east". Leer: der Name des Knotens.
@export var room_id := ""
## Name im Spiel, etwa "Ostraum" - für die Debug-Zeile "S1 Raum" und seit M20b
## für die Karte. Leer: die Kennung.
@export var title := ""
## Gebiet des Raums für die Karte (A4), etwa "cave" für eine Höhle: Die Karte zeigt
## nur die Räume des Gebiets, in dem die Figur gerade ist. Leer: das Hauptgebiet.
@export var map_area := ""
## Größe des Raums in Pixeln, ab seinem Ort nach rechts und unten.
@export var size := Vector2i(320, 192)

@export_group("Boden")
## Malt der Raum seinen Boden? Aus, wenn das Level den Boden schon malt. Seit A4
## liegt er unter gemalten Bodenkacheln und darf anbleiben, bis alles gemalt ist.
@export var draw_floor := false
## Raster auf dem Boden einblenden?
@export var show_grid := true
## Kantenlänge einer Rasterzelle in Pixeln.
@export var cell_size := 16
## Farbe des Bodens.
@export var floor_color := Color(0.13, 0.15, 0.2)
## Farbe der Rasterlinien.
@export var grid_color := Color(1.0, 1.0, 1.0, 0.06)

# Malt den Boden auf seiner eigenen Zeichenebene (A4); nur mit draw_floor.
var _floor_view: Node2D


func _enter_tree() -> void:
	add_to_group("rooms")


func _ready() -> void:
	if room_id.is_empty():
		room_id = String(name)
	if draw_floor:
		_floor_view = Node2D.new()
		_floor_view.name = "FloorView"
		_floor_view.z_index = FLOOR_Z_INDEX
		_floor_view.draw.connect(_draw_floor)
		# Intern: Er zählt nicht zu den Kindern, die andere Bausteine durchsuchen.
		add_child(_floor_view, false, Node.INTERNAL_MODE_FRONT)
		_floor_view.queue_redraw()


## Fläche des Raums in der Welt.
func get_bounds() -> Rect2:
	return Rect2(global_position, Vector2(size))


## Liegt dieser Punkt der Welt im Raum?
func contains(point: Vector2) -> bool:
	return get_bounds().has_point(point)


## Name für Anzeigen: title, sonst die Kennung.
func get_display_name() -> String:
	return title if not title.is_empty() else room_id


## Die Fläche, die alle Räume im Baum zusammen mit base bedecken - für die
## Grenzen eines Levels, das ohne RoomWatcher läuft.
static func merge_bounds(tree: SceneTree, base: Rect2) -> Rect2:
	var result := base
	for node in tree.get_nodes_in_group("rooms"):
		var room := node as Room
		if room != null:
			result = result.merge(room.get_bounds())
	return result


func _draw_floor() -> void:
	_floor_view.draw_rect(Rect2(Vector2.ZERO, Vector2(size)), floor_color)
	if show_grid and cell_size > 0:
		for x in range(0, size.x, cell_size):
			_floor_view.draw_rect(Rect2(x, 0, 1, size.y), grid_color)
		for y in range(0, size.y, cell_size):
			_floor_view.draw_rect(Rect2(0, y, size.x, 1), grid_color)
