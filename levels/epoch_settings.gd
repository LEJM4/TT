class_name EpochSettings
extends Resource
## EpochSettings - die Epochen in der Reihenfolge der Zeitreise, mit dem
## Freischaltplan (M21).
##
## Die Datei liegt fest unter data/world/epochs.tres. GameState liest sie und
## entscheidet daraus, welche Level offen sind und was der Abschluss einer
## Epoche freischaltet; das Zeitreise-Fenster in der Zeitkapsel zeigt sie.
## Neue Epoche: einen Eintrag in epochs ergänzen - ihr Level steht in
## data/world/travel.tres. Ohne diese Datei ist jedes Level offen, wie vor M21.
## Ändern: data/world/epochs.tres doppelklicken und im Inspektor anpassen.

## Zeichen, die die Schrift im Spiel nicht kennt.
const UNKNOWN_CHARACTERS: Array[String] = ["ß", "„", "–", "…"]

## Die Epochen in der Reihenfolge der Reise.
@export var epochs: Array[EpochInfo] = []
## Level nur zum Testen, etwa "test_chamber": offen und im Zeitreise-Fenster nur
## im Debug-Build - also beim Spielen im Editor.
@export var test_levels: Array[String] = []


## Die Epoche, zu der dieses Level gehört, oder null.
func find_by_level(level_id: String) -> EpochInfo:
	var index := index_of_level(level_id)
	return epochs[index] if index >= 0 else null


## Die Stelle der Epoche dieses Levels in der Reihenfolge; -1, wenn es keine ist.
func index_of_level(level_id: String) -> int:
	if level_id.is_empty():
		return -1
	for index in epochs.size():
		var info := epochs[index]
		if info != null and info.level_id == level_id:
			return index
	return -1


## Die Epoche vor der dieses Levels, oder null - auch bei der ersten.
func previous_of(level_id: String) -> EpochInfo:
	var index := index_of_level(level_id)
	return epochs[index - 1] if index > 0 else null


## Ist dieses Level nur zum Testen da?
func is_test_level(level_id: String) -> bool:
	return test_levels.has(level_id)


## Prüft die Datei und liefert die Fehler als Sätze; leer heißt: alles gut.
func check() -> PackedStringArray:
	var problems := PackedStringArray()
	var seen_ids := {}
	var seen_levels := {}
	for index in epochs.size():
		var info := epochs[index]
		if info == null:
			problems.append("Epoche %d ist leer." % (index + 1))
			continue
		var label := String(info.id) if info.id != &"" else "Epoche %d" % (index + 1)
		if info.id == &"":
			problems.append("Epoche %d hat keine Kennung." % (index + 1))
		elif seen_ids.has(info.id):
			problems.append("Die Kennung \"%s\" steht zweimal da." % info.id)
		seen_ids[info.id] = true
		if info.level_id.is_empty():
			problems.append("\"%s\" hat kein Level." % label)
		elif seen_levels.has(info.level_id):
			problems.append("Das Level \"%s\" gehört zu zwei Epochen." % info.level_id)
		elif test_levels.has(info.level_id):
			problems.append("Das Level \"%s\" ist Epoche und Testlevel zugleich." % info.level_id)
		seen_levels[info.level_id] = true
		if info.title.strip_edges().is_empty():
			problems.append("\"%s\" hat keinen Namen." % label)
		for text in [info.title, info.title_after]:
			for character in UNKNOWN_CHARACTERS:
				if String(text).contains(character):
					problems.append("\"%s\" enthält \"%s\" - das kennt die Schrift nicht." % [label, character])
	return problems
