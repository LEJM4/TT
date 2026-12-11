class_name Flower
extends Node2D
## Flower - eine Blume, zu der die Bienen fliegen (T3).
##
## Steht in der Gruppe "flowers": Die Bienen eines Stocks (BeeColony) fliegen Blumen
## in ihrem Umkreis an - laut data/animals/bees.tres 8 Kacheln - und sammeln dort
## ein paar Sekunden Nektar. Rein fürs Auge, ohne Kollision; sie liegt flach am Boden
## (Ebene -5), die Figur geht darüber. Das Bild zeigt ihr Kind Sprite2D - bis die
## eigenen Bilder kommen, eine Zelle aus TilesetFloorDetail.png.
## Fertige Blumen: flower.tscn (rot) und flower_white.tscn (weiß). Hinlegen wie jedes
## Ding: in den Raum ziehen, in die Nähe eines Bienenstocks.
##
## Abschalten: Knoten löschen - die Bienen fliegen andere Blumen an oder schwirren um
## den Stock.

## Gruppe aller Blumen.
const GROUP := &"flowers"

## So hoch über dem Boden sitzt der Nektar, in Pixeln - dort schwebt die Biene.
@export_range(0.0, 16.0, 0.5) var nectar_height := 6.0


func _enter_tree() -> void:
	add_to_group(GROUP)
