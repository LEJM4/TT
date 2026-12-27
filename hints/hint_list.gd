class_name HintList
extends Resource
## HintList - die Tipps eines Levels in der Reihenfolge ihrer Wichtigkeit (L1d).
##
## Die Datei heißt wie die Kennung des Levels und liegt in data/hints/levels/,
## etwa stone_age.tres. Level ohne eigene Datei nehmen default.tres. Ein neuer Tipp
## ist ein neuer Eintrag im Inspektor, ohne Code.

## Die Tipps, der wichtigste zuerst.
@export var hints: Array[HintData] = []


## Prüft die Liste und liefert die Fehler als Sätze; leer heißt: alles gut.
func check() -> PackedStringArray:
	var problems := PackedStringArray()
	var seen := {}
	for index in hints.size():
		var hint := hints[index]
		if hint == null:
			problems.append("Eintrag %d ist leer." % (index + 1))
			continue
		if hint.id == &"":
			problems.append("Eintrag %d hat keine Kennung." % (index + 1))
		elif seen.has(hint.id):
			problems.append("Die Kennung \"%s\" steht zweimal da." % hint.id)
		seen[hint.id] = true
		problems.append_array(hint.check())
	return problems
