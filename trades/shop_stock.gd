class_name ShopStock
extends Resource
## ShopStock - was ein Laden verkauft und was der Händler dabei sagt (Z2).
##
## Der Laden der Zeitkapsel hat data/trades/capsule_shop.tres. Etwas Neues verkaufen: hier
## eine Zeile in offers ergänzen. Die Schrift kennt kein ß, keine unteren Anführungszeichen,
## keinen Gedankenstrich und keine drei Punkte als ein Zeichen.

## Wer spricht: Name und Bild im Fenster.
@export var speaker: DialogSpeaker
## Die Angebote, in der Reihenfolge des Fensters.
@export var offers: Array[ShopOffer] = []
@export_group("Was er sagt")
## Beim Öffnen; eins nach dem anderen.
@export var greetings: PackedStringArray = []
## Wenn er etwas Neues hat, statt der Begrüßung.
@export_multiline var news := ""
## Nach dem Verkauf; eins nach dem anderen.
@export var thanks: PackedStringArray = []
## Wenn das Geld nicht reicht; %d ist, wie viel fehlt.
@export_multiline var too_poor := "%d"
## Wenn im Inventar kein Platz ist.
@export_multiline var no_room := ""
## Wenn die Figur davon nicht mehr tragen darf; %d ist, wie viele es höchstens sind.
@export_multiline var limit_reached := "%d"


## Prüft alle Angebote; eine leere Liste heißt: alles in Ordnung.
func check() -> PackedStringArray:
	var problems := PackedStringArray()
	var known := {}
	for offer in offers:
		if offer == null:
			problems.append("Ein Angebot ist leer.")
			continue
		for problem in offer.check():
			problems.append("%s: %s" % [offer.id, problem])
		if known.has(offer.id):
			problems.append("Die Kennung %s gibt es zweimal." % offer.id)
		known[offer.id] = true
	return problems
