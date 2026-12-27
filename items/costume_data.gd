class_name CostumeData
extends ItemData
## CostumeData - eine Verkleidung (L3b), etwa die Kinderkleider in der Burg.
##
## Erweitert ItemData: Sie liegt im Inventar wie jeder Gegenstand. Trägt die Figur den
## Baustein Disguise, zieht die Taste V sie an und wieder aus.
## Fertige Verkleidungen liegen in data/costumes/. Eine neue ist eine neue Datei: Skin,
## Symbol und eine eigene costume_id - danach fragt, wer darauf hereinfallen soll
## (Perception.fooled_by, Disguise.is_dressed_as()).

## Als wer man damit gilt, etwa "child". Eigene Kennung, englisch und klein.
@export var costume_id: StringName = &""
## So sieht die Figur darin aus.
@export var skin: CharacterSkin
