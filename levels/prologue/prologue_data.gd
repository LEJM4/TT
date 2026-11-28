class_name PrologueData
extends Resource
## PrologueData - der Text des Prologs, Seite für Seite (M21).
##
## Die Datei liegt unter data/story/prologue.tres; die Szene des Prologs
## (levels/prologue/prologue.tscn) zeigt sie. Bis der Nutzer den Prolog schreibt,
## steht dort ein Platzhalter.
## Ändern: data/story/prologue.tres doppelklicken und im Inspektor die Seiten
## bearbeiten. Die Schrift kennt kein ß, kein unteres Anführungszeichen, keinen
## Gedankenstrich und keine drei Punkte als ein Zeichen.

## Zeichen, die die Schrift im Spiel nicht kennt.
const UNKNOWN_CHARACTERS: Array[String] = ["ß", "„", "–", "…"]

## Die Seiten, je eine nach der anderen auf Schwarz.
@export_multiline var pages: PackedStringArray = []
## Hinweis unten auf jeder Seite.
@export var hint := "Weiter: E, Leertaste oder Klick   Überspringen: Esc"
## So lange blendet eine Seite ein, in Sekunden.
@export_range(0.0, 3.0, 0.05) var fade_time := 0.6


## Prüft den Text und liefert die Fehler als Sätze; leer heißt: alles gut.
func check() -> PackedStringArray:
	var problems := PackedStringArray()
	if pages.is_empty():
		problems.append("Der Prolog hat keine Seite.")
	for index in pages.size():
		for character in UNKNOWN_CHARACTERS:
			if pages[index].contains(character):
				problems.append("Seite %d enthält \"%s\" - das kennt die Schrift nicht." % [index + 1, character])
	for character in UNKNOWN_CHARACTERS:
		if hint.contains(character):
			problems.append("Der Hinweis enthält \"%s\" - das kennt die Schrift nicht." % character)
	return problems
