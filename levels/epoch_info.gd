class_name EpochInfo
extends Resource
## EpochInfo - eine Epoche der Zeitreise: Name, Level und was dort frei wird (M21).
##
## Steht in der Reihenfolge der Reise in der Epochen-Datei data/world/epochs.tres
## (EpochSettings). Offen ist eine Epoche, sobald die vorige abgeschlossen ist -
## das entscheidet GameState. Ihre Mechaniken gibt es im Level als Fundstück,
## Mission oder Gespräch; spätestens der Abschluss der Epoche schaltet sie frei,
## damit die nächste nie an einer fehlenden Mechanik hängt.

## Kennung der Epoche: englisch, klein, eindeutig, etwa "stone_age".
@export var id: StringName = &""
## Name im Spiel, etwa "Steinzeit". Die Schrift kennt kein ß, kein unteres
## Anführungszeichen, keinen Gedankenstrich und keine drei Punkte als ein Zeichen.
@export var title := ""
## Der Name mit Artikel nach "nach", etwa "der Steinzeit" oder "dem Mittelalter" -
## für den Hinweis an der nächsten Epoche: "erst nach der Steinzeit".
@export var title_after := ""
## Ihr Zeichen auf der Zeitkarte (Z), 20 × 20 Bildpunkte. Leer: Dort steht nur ihr Name.
@export var icon: Texture2D
## Kennung ihres Levels in data/world/travel.tres, etwa "stone_age".
@export var level_id := ""
## Mechaniken, die in dieser Epoche frei werden: Kennungen aus
## data/unlocks/unlocks.tres, etwa "dash". Spätestens der Abschluss schaltet sie frei.
@export var unlocks: Array[StringName] = []
## Begleiter, die sich in dieser Epoche anschließen: Kennungen aus data/companions/companions.tres, etwa
## "bear". Wie die Mechaniken sind sie spätestens mit dem Abschluss dabei - sonst fehlte der Bär, wenn
## man die Steinzeit beim Prüfen überspringt (27.12.2026).
@export var companions: Array[StringName] = []
