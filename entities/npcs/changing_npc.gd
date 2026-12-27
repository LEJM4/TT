class_name ChangingNpc
extends Npc
## ChangingNpc - ein NPC, der etwas anderes sagt, sobald eine Mission so weit ist (L3c).
##
## Er erbt alles vom Npc. Ist condition (MissionCondition) erfüllt, spricht er
## later_dialog - etwa der Hauptmann, der erst die Kellertreppe bewacht und dann am Fenster
## steht. condition darf die Bedingung eines anderen Bausteins sein, etwa SpotMover/Condition:
## Dann geht er zu seinem neuen Platz und sagt dort etwas Neues.
##
## Abschalten: Knoten löschen.

## Diese Bedingung zählt.
@export var condition: MissionCondition
## Das sagt er, sobald sie erfüllt ist.
@export var later_dialog: DialogData


## Das Gespräch, das er jetzt führen würde, oder null.
func current_dialog() -> DialogData:
	if later_dialog != null and condition != null and condition.is_met:
		return later_dialog
	return super()


## Alle Gespräche, die er führen kann - für den Spielstand.
func get_dialogs() -> Array[DialogData]:
	var result: Array[DialogData] = super()
	if later_dialog != null and not result.has(later_dialog):
		result.append(later_dialog)
	return result
