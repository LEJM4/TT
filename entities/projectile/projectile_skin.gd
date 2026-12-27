class_name ProjectileSkin
extends Resource
## ProjectileSkin - wie ein Geschoss im Flug aussieht und wie es explodiert (M11a).
##
## Steht in den Werten eines Wurfs (RangedStats.skin) und wird von
## ProjectileView gezeigt. Die Mechanik liest es nicht.

## Bild im Flug. Zeigt das Geschoss eine Richtung, dann nach rechts.
@export var texture: Texture2D
## Bildpunkte je Pixel der Welt (A4b): 1 wie im Paket, 2 doppelt so fein. Gedrehte
## Bilder sehen fein viel sauberer aus. Gemacht mit tools/refine_sprites.py.
@export_range(1, 20) var pixel_density := 1
## Größe eines Einzelbilds in Bildpunkten. (0, 0): Das ganze Blatt ist ein Bild.
@export var frame_size := Vector2i.ZERO
## Erstes Bild im Blatt, von 0 gezählt; die übrigen folgen rechts davon (M14).
## So lässt sich ein einzelnes Bild aus einem Streifen nehmen, etwa ein Stein
## aus FX/Particle/Rock.png.
@export_range(0, 63) var first_frame := 0
## Anzahl der Bilder, nebeneinander im Blatt.
@export_range(1, 64) var frame_count := 1
## Bilder je Sekunde.
@export var fps := 10.0
## Drehung im Flug in Grad pro Sekunde. 0: Das Bild zeigt in Flugrichtung.
@export var spin := 0.0
## Effekt, wenn das Geschoss explodiert. Leer: keiner.
@export var explosion: EffectData
## Effekt, wo es landet, ohne zu explodieren (L2c), etwa ein Tintenklecks. Leer: keiner.
@export var impact: EffectData
