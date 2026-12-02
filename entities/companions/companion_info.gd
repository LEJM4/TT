class_name CompanionInfo
extends Resource
## CompanionInfo - ein Begleiter: Kennung, Name und Szene (L1a).
##
## Steht in der Werte-Datei data/companions/companions.tres (CompanionSettings).
## Spielstand und Bitten (EventBus.companion_join_requested) nennen ihn über seine
## Kennung id, etwa "bear". Erzeugt wird er vom CompanionSpawner des Levels aus
## scene - meist eine Szene, die entities/companions/companion.tscn erbt.

## Kennung: englisch, klein, eindeutig, etwa "bear".
@export var id: StringName = &""
## Name in der Anzeige, etwa "Bär". Die Schrift kennt kein ß, kein unteres
## Anführungszeichen, keinen Gedankenstrich und keine drei Punkte als ein Zeichen.
@export var title := ""
## Szene des Begleiters, etwa entities/companions/bear.tscn.
@export var scene: PackedScene
