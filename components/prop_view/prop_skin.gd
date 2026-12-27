class_name PropSkin
extends Resource
## PropSkin - die zwei Bilder eines Dings der Welt: aus und an (M8).
##
## Ein Ding wie Tür, Hebel oder Druckplatte ist aus oder an. Für beide Zustände
## nennt der Skin eine Zelle im Blatt; (-1, -1) heißt: In diesem Zustand ist
## nichts zu sehen. Beispiele: data/skins/door_wood.tres, lever.tres.
## Eigene Bilder statt eines Blatts (A4b): je Zustand eine Datei - texture für "aus",
## on_texture für "an" -, frame_size ist dann das ganze Bild, beide Zellen (0, 0), und
## pixel_density sagt, wie viele Bildpunkte ein Pixel der Welt sind. Beispiel:
## data/skins/berry_bush.tres.

## Blatt mit den Bildern.
@export var texture: Texture2D
## Eigene Datei für "an" (A4b). Leer: "an" steht im selben Blatt.
@export var on_texture: Texture2D
## Bildpunkte je Pixel der Welt (A4b): 1 wie im Paket, 10 für die Bilder in
## assets/nature/. frame_size und offset zählen in Bildpunkten.
@export_range(1, 20) var pixel_density := 1
## Größe einer Zelle in Bildpunkten.
@export var frame_size := Vector2i(16, 16)
## Zelle für "aus": Tür zu, Hebel rot, Platte oben. (-1, -1): kein Bild.
@export var off_cell := Vector2i(0, 0)
## Zelle für "an": Tür offen, Hebel blau, Platte gedrückt. (-1, -1): kein Bild.
@export var on_cell := Vector2i(-1, -1)
## Lage der Bildmitte zum Ding, in Bildpunkten.
@export var offset := Vector2i.ZERO
