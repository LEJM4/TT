class_name CharacterSkin
extends Resource
## CharacterSkin - welche Grafik eine Figur trägt: Bildgröße, Lage, Schatten
## und Animationen (A1).
##
## Werte-Datei für den Baustein CharacterView. Ein anderer Skin ist eine andere
## Datei, kein Code. Beispiele in data/skins/: ninja_green.tres (Spielfigur),
## bamboo_yellow.tres und bamboo.tres (Übungspuppen), caveman.tres (Probe), seit T2
## wolf.tres - nur von der Seite (side_view) - und werewolf.tres.
##
## Pflicht ist nur "idle". Fehlt eine andere Animation, nimmt CharacterView
## Ersatz: beim Dash Laufen, beim Laufen Stehen, beim Tod Stehen mit
## defeated_tint; ohne Hieb-, Wurf- oder Treffer-Bild bleibt das laufende Bild.
##
## Feine Bilder (A4b): Die Figuren im Spiel haben doppelt so viele Bildpunkte wie im
## Paket und sind auf dem Bildschirm gleich groß - pixel_density 2, die Blätter liegen
## in assets/ninja_adventure_fine/. Gemacht werden sie mit tools/refine_sprites.py.

@export_group("Bild")
## Bildpunkte je Pixel der Welt (A4b): 1 wie im Paket, 2 doppelt so fein. frame_size,
## offset und shadow_center zählen in Bildpunkten.
@export_range(1, 20) var pixel_density := 1
## Größe eines Einzelbilds in Bildpunkten, für alle Animationen dieses Skins.
@export var frame_size := Vector2i(16, 16)
## Lage der Bildmitte zur Mitte der Figur, in Bildpunkten. Negatives y hebt das Bild an.
@export var offset := Vector2i.ZERO
## Färbung im Tod, wenn der Skin keine Animation "dead" hat. Weiß: unverändert.
@export var defeated_tint := Color(0.45, 0.45, 0.5)
## Bei diesem Tempo laufen die Laufbilder genau mit ihren Bildern je Sekunde;
## schneller oder langsamer wird die Animation entsprechend schneller oder
## langsamer. In Pixeln pro Sekunde; 0 schaltet das aus.
@export var walk_reference_speed := 80.0
## Seitenansicht (T2): Das Blatt zeigt die Figur nur von der Seite, mit Blick nach
## rechts - so die Tiere im Paket, etwa der Wolf. Blickt sie nach links, zeigt
## CharacterView das Bild gespiegelt; nach oben oder unten bleibt die Seite, in die
## sie zuletzt sah. Die Animationen brauchen dann nur eine Richtung: direction_step (0, 0).
@export var side_view := false

@export_group("Schatten")
## Bild des Schattens unter der Figur. Leer: kein Schatten.
@export var shadow: Texture2D
## Lage der Schattenmitte zur Mitte der Figur, in Bildpunkten.
@export var shadow_center := Vector2i.ZERO

@export_group("Animationen")
## Stehen. Pflicht.
@export var idle: SkinAnimation
## Laufen.
@export var walk: SkinAnimation
## Hieb mit dem Schwert, Schlag mit der Faust - spielt, wenn MeleeAttack zuschlägt.
@export var attack: SkinAnimation
## Wurf oder Schuss - spielt, wenn RangedAttack ein Geschoss abgibt (M14).
## Leer: Beim Wurf läuft das Bild weiter wie bisher, so bei der Spielfigur.
@export var shoot: SkinAnimation
## Dash, etwa eine Rolle.
@export var dash: SkinAnimation
## Treffer: Schaden kommt an.
@export var hit: SkinAnimation
## Tod.
@export var dead: SkinAnimation
