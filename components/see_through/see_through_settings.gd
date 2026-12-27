class_name SeeThroughSettings
extends Resource
## SeeThroughSettings - Werte für den Baustein SeeThrough (A4b): wie durchsichtig ein
## Baum wird, hinter dem jemand steht. Die Datei: data/world/see_through.tres.

## So deckend bleibt das Bild, solange jemand dahinter steht: 1 voll, 0 unsichtbar.
@export_range(0.0, 1.0, 0.05) var faded_alpha := 0.45
## So viele Sekunden dauert der Wechsel.
@export_range(0.0, 2.0, 0.05) var fade_time := 0.2
