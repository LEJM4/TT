class_name HintSettings
extends Resource
## HintSettings - wo die Tipps liegen, wie schnell sie kommen und wie Richtungen
## heißen (L1d). Die Datei: data/hints/hints.tres.

## So viele Richtungen gibt es: rechts, dann im Uhrzeigersinn.
const DIRECTION_COUNT := 8

## Ordner mit den Tipp-Listen; je Level eine Datei mit seiner Kennung als Namen.
@export_dir var folder := "res://data/hints/levels"
## Diese Datei gilt für Level ohne eigene.
@export var default_name := "default"

@export_group("Zeiten")
## So viele Sekunden muss sich nichts getan haben, bis der Begleiter sich mit
## einem neuen Tipp meldet - keine Mission kam voran, kein Tipp wurde erzählt.
@export_range(0.0, 120.0, 1.0) var quiet_time := 12.0
## Kommt die Figur danach so viele Sekunden nicht voran, meldet er sich noch
## einmal; 0: nie.
@export_range(0.0, 600.0, 5.0) var repeat_time := 150.0

@export_group("Richtungen")
## Die acht Richtungen: rechts, rechts unten, unten, links unten, links, links
## oben, oben, rechts oben.
@export var directions := PackedStringArray([
	"nach rechts", "nach rechts unten", "nach unten", "nach links unten",
	"nach links", "nach links oben", "nach oben", "nach rechts oben",
])
## Näher als so viele Kacheln heißt es stattdessen near_text.
@export_range(0.0, 20.0, 0.5) var near_tiles := 3.0
## Ist das Ziel ganz nah.
@export var near_text := "ganz in der Nähe"
## Weiter als so viele Kacheln heißt es far_text; 0: nie.
@export_range(0.0, 200.0, 1.0) var far_tiles := 24.0
## Ist das Ziel weit weg; %s ist die Richtung.
@export var far_text := "weit %s"

@export_group("Anderer Raum")
## Liegt das Ziel in einem anderen Raum, zeigt der Tipp zum nächsten Durchgang -
## einem Ding dieser Szene - und sagt stattdessen other_room_text.
@export var passage_scene: PackedScene
## Der Text dafür; {richtung} zeigt zum Durchgang.
@export_multiline var other_room_text := "Hier drin wittert der Bär nichts mehr. Hinaus geht es {richtung}."


## Der Pfad der Tipp-Liste eines Levels: seine eigene, sonst die für alle, sonst leer.
func list_path(level_id: String) -> String:
	for file_name: String in [level_id, default_name]:
		var path := "%s/%s.tres" % [folder, file_name]
		if not file_name.is_empty() and ResourceLoader.exists(path):
			return path
	return ""


## Wie die Richtung heißt, in die offset zeigt - offset in Pixeln der Welt.
func describe(offset: Vector2) -> String:
	var tiles := offset.length() / ViewSettings.TILE_SIZE
	if tiles < near_tiles or directions.size() != DIRECTION_COUNT:
		return near_text
	var step := TAU / DIRECTION_COUNT
	var words := directions[posmod(roundi(offset.angle() / step), DIRECTION_COUNT)]
	if far_tiles > 0.0 and tiles > far_tiles:
		return far_text % words
	return words


## Prüft die Datei und liefert die Fehler als Sätze; leer heißt: alles gut.
func check() -> PackedStringArray:
	var problems := PackedStringArray()
	if directions.size() != DIRECTION_COUNT:
		problems.append("Es braucht genau %d Richtungen, es sind %d." % [DIRECTION_COUNT, directions.size()])
	if not far_text.contains("%s"):
		problems.append("In far_text fehlt %s für die Richtung.")
	var texts := Array(directions)
	texts.append_array([near_text, far_text, other_room_text])
	for text: String in texts:
		for character in HintData.UNKNOWN_CHARACTERS:
			if text.contains(character):
				problems.append("\"%s\" enthält \"%s\" - das kennt die Schrift nicht." % [text, character])
	return problems
