class_name TimeMapSettings
extends Resource
## TimeMapSettings - Werte und Texte der Zeitkarte (Z).
##
## Benutzt von TimeMapWindow; die Datei liegt unter data/ui/time_map.tres. Die Schrift kennt
## kein ß, kein unteres Anführungszeichen, keinen Gedankenstrich und keine drei Punkte als
## ein Zeichen.

## Ordner mit den Missionen-Dateien; je Level eine mit seiner Kennung als Namen.
@export_dir var missions_folder := "res://data/missions"

@export_group("Zeitstrom")
## Der Strom schlängelt sich um diese Höhe, von oben in Pixeln der Karte.
@export var stream_middle := 34.0
## So weit weicht er davon ab.
@export var stream_height := 7.0
## So viele Pixel vom linken Rand liegt die erste von fünf Epochen.
@export var stream_start := 40.0
## So viele Pixel liegen zwischen zwei Epochen.
@export var stream_step := 80.0
## Farbe des Namens und des Zeichens einer gesperrten Epoche.
@export var locked_color := Color(0.62, 0.62, 0.72, 0.75)

@export_group("Texte")
## Stand einer abgeschlossenen Epoche.
@export var completed_text := "abgeschlossen"
## Stand einer offenen Epoche.
@export var open_text := "offen"
## Stand einer gesperrten Epoche.
@export var locked_text := "gesperrt"
## Warum sie gesperrt ist; %s ist der Name der vorigen mit Artikel, etwa "der Steinzeit".
@export var locked_reason := "Erst nach %s."
## Pflichtmissionen: erfüllt und alle.
@export var required_text := "Pflicht %d/%d"
## Nebenmissionen: erfüllt und alle.
@export var side_text := "Neben %d/%d"
## Eine abgeschlossene Epoche, in der noch etwas Geheimes offen ist.
@export var secret_open_text := "Hier ist noch etwas verborgen."
## Eine Epoche, in der alles gefunden ist.
@export var all_done_text := "Hier hast du alles gefunden."
## Eine Epoche, in der noch Missionen offen sind.
@export var unfinished_text := "Hier wartet noch eine Aufgabe."
## Eine offene Epoche, die noch nicht abgeschlossen ist.
@export var new_text := "Hier ist noch alles offen."
## Hinweis, wie man losreist.
@export var travel_hint := "Enter oder Klick: losreisen"
## Statt dessen, solange noch eine Reise läuft - nur in der Testkammer.
@export var no_travel_hint := "Gereist wird nur aus der Zeitkapsel."
## Der Knopf mit dem Begleiter; %s ist sein Name.
@export var companion_text := "Begleiter: %s"


## Die Missionen-Datei eines Levels; null, wenn es keine gibt.
func missions_of(level_id: String) -> MissionList:
	var path := "%s/%s.tres" % [missions_folder, level_id]
	if level_id.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as MissionList


## Die Höhe des Stroms an dieser Stelle der Karte, in Pixeln von oben.
func stream_y(x: float) -> float:
	return stream_middle + stream_height * cos(PI * (x - stream_start) / maxf(stream_step, 1.0))
