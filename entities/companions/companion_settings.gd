class_name CompanionSettings
extends Resource
## CompanionSettings - alle Begleiter des Spiels und der Text dazu (L1a).
##
## Die Datei liegt fest unter data/companions/companions.tres; GameState liest sie,
## ebenso der CompanionSpawner. Wer hier nicht steht, kann sich nicht anschließen.
## Neuer Begleiter: eine Szene, die entities/companions/companion.tscn erbt, und
## ein Eintrag in companions mit Kennung, Name und dieser Szene.

## Zeichen, die die Schrift im Spiel nicht kennt.
const UNKNOWN_CHARACTERS: Array[String] = ["ß", "„", "–", "…"]

## Die Begleiter, in der Reihenfolge der Anzeige.
@export var companions: Array[CompanionInfo] = []
## Erste Zeile des Hinweises oben in der Mitte, wenn sich einer anschließt.
@export var notice_kind := "Neuer Begleiter"


## Der Begleiter mit dieser Kennung; null, wenn es ihn nicht gibt.
func find(companion_id: StringName) -> CompanionInfo:
	if companion_id == &"":
		return null
	for info in companions:
		if info != null and info.id == companion_id:
			return info
	return null


## Prüft die Datei und liefert die Fehler als Sätze; leer heißt: alles gut.
func check() -> PackedStringArray:
	var problems := PackedStringArray()
	var seen := {}
	for index in companions.size():
		var info := companions[index]
		if info == null:
			problems.append("Eintrag %d ist leer." % (index + 1))
			continue
		if info.id == &"":
			problems.append("Eintrag %d hat keine Kennung." % (index + 1))
		elif seen.has(info.id):
			problems.append("Die Kennung \"%s\" steht zweimal da." % info.id)
		seen[info.id] = true
		if info.title.strip_edges().is_empty():
			problems.append("\"%s\" hat keinen Namen." % info.id)
		if info.scene == null:
			problems.append("\"%s\" hat keine Szene." % info.id)
		for character in UNKNOWN_CHARACTERS:
			if info.title.contains(character):
				problems.append("\"%s\" enthält \"%s\" - das kennt die Schrift nicht." % [info.id, character])
	for character in UNKNOWN_CHARACTERS:
		if notice_kind.contains(character):
			problems.append("Der Hinweis enthält \"%s\" - das kennt die Schrift nicht." % character)
	return problems
