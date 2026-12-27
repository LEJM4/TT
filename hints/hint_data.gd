class_name HintData
extends Resource
## HintData - ein Tipp: sein Text, wann er gilt und wohin er zeigt (L1d).
##
## Teil einer Tipp-Liste (HintList), etwa data/hints/levels/stone_age.tres. Die
## Reihenfolge in der Liste ist die Reihenfolge der Wichtigkeit. Alle gesetzten
## Bedingungen müssen zugleich stimmen; leer heißt: spielt keine Rolle.
## Wohin der Tipp zeigt, steht nie fest im Text: {richtung} ersetzt der HintGuide
## durch die Richtung von der Spielfigur zum nächsten Ding der Szene target_scene
## im Level, etwa "nach links oben". So stimmt der Tipp auch noch, wenn das Ding
## im Level verschoben wird.

## Stand, den die Mission mission haben muss.
enum MissionState {
	## Sie läuft; mit objective: dieses Ziel ist noch offen.
	RUNNING,
	## Alle Ziele sind erfüllt, sie wartet auf die Abgabe.
	READY,
	## Niemand hat sie bisher angenommen.
	NOT_TAKEN,
	## Sie ist erfüllt.
	DONE,
}

## Zeichen, die die Schrift im Spiel nicht kennt.
const UNKNOWN_CHARACTERS: Array[String] = ["ß", "„", "–", "…"]
## Steht im Text für die Richtung zum Ziel.
const DIRECTION := "{richtung}"

## Kennung, eindeutig in ihrer Liste, etwa "berries".
@export var id: StringName = &""
## Der Text im Dialogfenster, höchstens drei Zeilen. {richtung} wird ersetzt, etwa
## "Der Bär schnuppert {richtung}. Dort gibt es Wasser."
@export_multiline var text := ""
## Die Szene, zu deren nächstem Ding der Tipp zeigt, etwa berry_bush.tscn. Gibt es
## keins mehr im Level, gilt der Tipp nicht. Leer: kein Ziel.
@export var target_scene: PackedScene
## Zählen nur Dinge als Ziel, die gerade E anbieten? So führt kein Tipp zu einem
## leeren Busch. Aus für Dinge, die E erst zeigen, wenn man richtig vor ihnen steht,
## etwa die große Eiche. Dinge ganz ohne E zählen immer.
@export var only_usable := true
## Meldet sich der Begleiter von selbst mit einer Sprechblase, wenn dieser Tipp der
## wichtigste ist? Aus für allgemeine Ratschläge, die es nur auf Nachfrage gibt.
@export var announce := true

@export_group("Wann")
## Name der Mission, um die es geht, etwa "provisions". Leer: keine.
@export var mission: StringName = &""
## Welchen Stand sie haben muss.
@export var mission_state := MissionState.RUNNING
## Welches Ziel der Mission noch offen sein muss, ab 0 gezählt; -1: irgendeins.
@export_range(-1, 9, 1) var objective := -1
## Gilt der Tipp erst, wenn alle Ziele davor erfüllt sind? Für Rätsel in Schritten.
@export var in_order := false
## Nur, wenn alle Pflichtmissionen erfüllt sind - die Zeitkapsel ist bereit.
@export var when_all_done := false
## Nur, wenn die Spielfigur diesen Gegenstand trägt.
@export var with_item: ItemData
## Nur, wenn die Spielfigur diesen Gegenstand nicht trägt.
@export var without_item: ItemData
## So viele davon müssen es bei with_item sein; bei without_item sind es weniger (L3a) -
## etwa 5 Münzen für den Fisch.
@export_range(1, 99, 1) var item_amount := 1
## Nur zu diesen Tageszeiten: dawn, day, dusk, night. Leer: immer.
@export var phases: Array[StringName] = []
## Nur, solange dieser Merker nicht gesetzt ist, etwa "werewolf_curse_broken".
@export var unless_flag: StringName = &""
## Nur, wenn diese Mechanik schon frei ist, etwa "melee" (L3a). Leer: egal.
@export var with_unlock: StringName = &""
## Nur, solange diese Mechanik noch nicht frei ist (L3a). Leer: egal.
@export var without_unlock: StringName = &""
## Nur, wenn das Ziel höchstens so viele Kacheln weit weg ist; 0: egal.
@export_range(0.0, 100.0, 1.0) var within_tiles := 0.0
## Nur, wenn das Ziel im selben Raum liegt wie die Spielfigur - für Warnungen. Aus:
## Liegt es woanders, sagt der Begleiter, wo es hinausgeht.
@export var same_room := false


## Braucht der Text eine Richtung?
func has_direction() -> bool:
	return text.contains(DIRECTION)


## Prüft den Tipp und liefert die Fehler als Sätze; leer heißt: alles gut.
func check() -> PackedStringArray:
	var problems := PackedStringArray()
	var label := "Tipp \"%s\"" % id
	if text.strip_edges().is_empty():
		problems.append("%s hat keinen Text." % label)
	if has_direction() and target_scene == null:
		problems.append("%s nennt eine Richtung, hat aber keine Szene als Ziel." % label)
	if (within_tiles > 0.0 or same_room) and target_scene == null:
		problems.append("%s soll nur in der Nähe gelten, hat aber keine Szene als Ziel." % label)
	if objective >= 0 and mission == &"":
		problems.append("%s nennt ein Ziel, aber keine Mission." % label)
	for character in UNKNOWN_CHARACTERS:
		if text.contains(character):
			problems.append("%s enthält \"%s\" - das kennt die Schrift nicht." % [label, character])
	return problems
