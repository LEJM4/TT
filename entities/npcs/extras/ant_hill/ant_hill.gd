class_name AntHill
extends Line2D
## AntHill - ein Ameisenhaufen mit seiner Ameisenstraße (T4); seine Ameisen sind Statisten.
##
## Benutzung: entities/npcs/extras/ant_hill/ant_hill.tscn ins Level ziehen, etwa in einen Raum, in die Nähe eines
## Ziels wie eines Buschs. Der Haufen ist selbst die Linie der Ameisenstraße: den Knoten
## wählen, oben in der Leiste die Werkzeuge für Punkte nehmen und die Linie Punkt für
## Punkt vom Haufen zum Ziel ziehen - wie das Revier des Wolfs; "Editierbare Kinder"
## braucht es dafür nicht. Die Ameisen laufen vom Eingang des Baus bis zum letzten
## Punkt, kehren um und laufen zurück - als Statisten unbeeinflusst vom Spieler. Im Spiel ist die Linie unsichtbar, außer mit
## debug_draw - F1 blendet sie wie Reviere und Sichtkegel aus und ein.
## Der Hügel liegt flach am Boden (Ebene -5), ohne Kollision: Die Figur geht darüber.
## Sein Bild ist ein Platzhalter aus Flächen im Kind "Mound", bis die eigenen Bilder
## kommen - dann Mound löschen und ein Sprite2D anhängen. Die Ameisen bringt sein Kind
## "AntColony" mit (AntColony, ein ExtraNpc; Werte in data/animals/ants.tres).
## Rein fürs Auge: Er entscheidet nichts und merkt sich nichts im Spielstand.
##
## Abschalten: Knoten löschen - kein Haufen, keine Ameisen. Nur AntColony löschen: ein
## Hügel ohne Ameisen.

## Aktion, die auch die Debug-Anzeige ein- und ausblendet.
const DEBUG_ACTION := "debug_toggle_overlay"

## Die Linie im Spiel zeigen - zum Testen, etwa in der Testkammer.
@export var debug_draw := false

var _line_color := Color.WHITE
var _show_debug := false


func _ready() -> void:
	_line_color = default_color
	_show_debug = debug_draw
	_apply_debug()


func _input(event: InputEvent) -> void:
	if debug_draw and event.is_action_pressed(DEBUG_ACTION):
		_show_debug = not _show_debug
		_apply_debug()


# Im Spiel bleibt die Linie da, aber durchsichtig: Ihre Kinder - Hügel und Ameisen -
# sollen sichtbar bleiben.
func _apply_debug() -> void:
	default_color = _line_color if _show_debug else Color(_line_color, 0.0)
