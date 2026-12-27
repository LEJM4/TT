class_name UpgradeCatalog
extends Resource
## UpgradeCatalog - alles, was sich an der Werkbank verbessern lässt (Z2).
##
## Die Liste liegt in data/upgrades/catalog.tres. Etwas Neues: eine eigene Datei nach dem
## Muster von data/upgrades/iron_sword.tres anlegen und hier eintragen.

## Je Gegenstand sein UpgradePath.
@export var paths: Array[UpgradePath] = []


## Wie sich dieser Gegenstand verbessern lässt; null: gar nicht.
func find(item: ItemData) -> UpgradePath:
	if item == null:
		return null
	for path in paths:
		if path != null and item.is_same_item(path.item):
			return path
	return null


## Prüft alle Dateien der Liste; eine leere Liste heißt: alles in Ordnung.
func check() -> PackedStringArray:
	var problems := PackedStringArray()
	var known := {}
	for path in paths:
		if path == null:
			problems.append("Ein Eintrag ist leer.")
			continue
		problems.append_array(path.check())
		if path.item == null:
			continue
		if known.has(path.item.id):
			problems.append("%s steht zweimal in der Liste." % path.item.display_name)
		known[path.item.id] = true
	return problems
