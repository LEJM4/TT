# make_town.py - baut Häuser, Stände, Palmen, Boote und Kleinkram für die Hafenstadt (L2a).
#
# Wie make_village.py, aus dem es das Zusammensetzen der Kacheln übernimmt:
#   1. Bilder: aus Kacheln des Ninja Adventure Packs, doppelt so fein wie alle Dinge der Welt.
#      Ergebnis: assets/ninja_adventure_fine/town/NAME.png, 2 Bildpunkte = 1 Pixel der Welt.
#   2. Szenen: world/town/NAME.tscn, je nach Art
#      house  fest bis kurz unter das Dach; wer dahinter steht, bleibt zu sehen (SeeThrough).
#      tree   fest nur am Stamm; wer hinter der Krone steht, bleibt zu sehen.
#      solid  steht fest auf dem Boden.
#      flat   liegt am Boden, man läuft darüber.
#      float  schwimmt: fest auf der Ebene "world", unter den Figuren gezeichnet wird nichts.
#      picture  nur das Bild; die Szene ist von Hand gebaut.
# Szenen, die Bilder des Nutzers aus assets/cozy/ zeigen, lässt das Skript in Ruhe, auch mit --neu. Seit dem
# 30.12.2026 sind das alle bis auf die Kräne crane und crane_left, die in keinem Level mehr stehen.
# Der Ort jeder Szene ist die Mitte ihrer Unterkante; danach sortiert Godot, wer vor wem steht.
#
# Aufruf im Projektordner:
#   python tools/make_town.py         schreibt, was noch fehlt
#   python tools/make_town.py --neu   schreibt alles neu - auch von Hand geänderte Szenen
# Ein neues Ding: unten in THINGS eine Zeile dazu, aufrufen, Godot öffnen.
# Braucht Python 3 mit numpy und Pillow (pip install numpy pillow).
import os
import sys

import numpy as np
from PIL import Image

import make_village as village
import refine_sprites as fine

PACK = "assets/ninja_adventure/Backgrounds/"
IMAGES = "assets/ninja_adventure_fine/town/"
SCENES = "world/town/"
DESERT, NATURE, WATER = "Tilesets/TilesetDesert.png", "Tilesets/TilesetNature.png", "Tilesets/TilesetWater.png"
BOAT, SAIL, CRANE, NET = "Vehicles/Boat.png", "Vehicles/Sail.png", "Vehicles/Crane.png", "Vehicles/FishNet.png"
TILE = village.TILE
DENSITY = village.DENSITY

# Das Grün der Dächer im Paket, von hell nach dunkel, und womit es ersetzt wird.
GREEN = ((173, 188, 58), (116, 163, 52), (74, 127, 75))
BLUE = ((92, 160, 214), (62, 116, 184), (44, 82, 142))
RED = ((222, 98, 72), (176, 66, 60), (128, 46, 56))

# Name: Titel, Art, Füße, Teile, neue Dachfarbe oder None.
# Ein Fuß: Breite, Höhe, Mitte in x, Unterkante über dem Ort in y - in Pixeln der Welt.
# Ein Teil: Blatt, Ausschnitt in Pixeln (x, y, Breite, Höhe), Ort im Bild in Pixeln (x, y).
def cells(column, row, wide, high, sheet=DESERT):
    return (sheet, (column * TILE, row * TILE, wide * TILE, high * TILE), (0, 0))


THINGS = {
    # Häuser
    "house_flat": ("Haus mit flachem Dach", "house", [(60, 34, 0, 0)], [cells(6, 0, 4, 3)], None),
    "house_long": ("Langes Haus mit Anbau", "house", [(58, 32, -18, 16), (38, 48, 28, 0)], [cells(10, 0, 6, 4)], None),
    "house_corner": ("Haus mit grünem Tor", "house", [(60, 34, 0, 0)], [cells(16, 0, 4, 4)], None),
    "house_terrace": ("Haus mit Terrasse", "house", [(60, 42, 0, 0)], [cells(6, 3, 4, 4)], None),
    "house_dome": ("Haus mit blauer Kuppel", "house", [(44, 22, 0, 0)], [cells(0, 0, 3, 3)], BLUE),
    "house_dome_corner": ("Eckhaus mit blauer Kuppel", "house", [(60, 40, 0, 16), (16, 16, -23, 0)], [cells(2, 5, 4, 5)], BLUE),
    "lighthouse": ("Leuchtturm", "house", [(46, 28, 0, 0)], [cells(3, 0, 3, 5)], RED),
    # Markt
    "stall_red": ("Marktstand, rotes Tuch", "solid", [(30, 12, 0, 0)], [cells(2, 10, 2, 2)], None),
    "stall_yellow": ("Marktstand, gelbes Tuch", "solid", [(30, 12, 0, 0)], [cells(4, 10, 2, 2)], None),
    "stall_blue": ("Marktstand, blaues Tuch", "solid", [(30, 10, 0, 0)], [cells(6, 7, 2, 2)], None),
    "stall_green": ("Marktstand, grünes Tuch", "solid", [(30, 10, 0, 0)], [cells(6, 9, 2, 2)], None),
    "basket_fruit": ("Korb mit Granatäpfeln", "solid", [(12, 8, 0, 0)], [cells(6, 11, 1, 1)], None),
    "basket_figs": ("Korb mit Feigen", "solid", [(12, 8, 0, 0)], [cells(7, 11, 1, 1)], None),
    "fountain_face": ("Brunnen mit steinernem Gesicht", "solid", [(30, 30, 0, 0)], [cells(0, 6, 2, 3)], None),
    "lion_statue": ("Steinerner Löwe", "solid", [(30, 16, 0, 0)], [cells(0, 9, 2, 3)], None),
    "well_arch": ("Ziehbrunnen", "solid", [(28, 18, 0, 0)], [cells(0, 3, 2, 2)], None),
    "basin": ("Wasserbecken", "solid", [(32, 24, 0, 0)], [cells(8, 7, 2, 2)], None),
    # Bäume und Palmen
    "palm": ("Palme", "tree", [(12, 8, 0, 0)], [cells(10, 10, 2, 2)], None),
    "palm_dark": ("Dunkle Palme", "tree", [(12, 8, 0, 0)], [cells(12, 10, 2, 2)], None),
    "palm_group": ("Drei Palmen, die vordere in der Mitte", "tree", [(12, 8, 0, 0), (44, 8, 0, 18)], [cells(10, 4, 4, 3)], None),
    "palm_group_wide": ("Drei Palmen, die hintere in der Mitte", "tree", [(44, 8, 0, 0)], [cells(10, 7, 4, 3)], None),
    "tree_round": ("Baum mit runder Krone", "tree", [(24, 8, 0, 0)], [cells(0, 0, 2, 2, NATURE)], None),
    "tree_olive": ("Olivenbaum", "tree", [(12, 7, 0, 0)], [cells(6, 8, 2, 2, NATURE)], None),
    "tree_pine": ("Pinie", "tree", [(22, 8, 0, 0)], [cells(6, 0, 2, 2, NATURE)], None),
    "sprout": ("Junge Kokospalme", "flat", [], [cells(14, 10, 1, 1)], None),
    "sprout_small": ("Kokosnuss mit Trieb", "flat", [], [cells(14, 11, 1, 1)], None),
    "agave": ("Agave", "flat", [], [cells(5, 10, 1, 1, NATURE)], None),
    "agave_wide": ("Breite Agave", "flat", [], [cells(9, 10, 1, 1, NATURE)], None),
    "cushion_bush": ("Polsterbusch", "solid", [(12, 7, 0, 0)], [cells(1, 10, 1, 1, NATURE)], None),
    # Felsen
    "rock_big": ("Felsbrocken", "solid", [(28, 18, 0, 0)], [cells(15, 12, 2, 2, NATURE)], None),
    "rock_round": ("Runder Fels", "solid", [(28, 18, 0, 0)], [cells(15, 10, 2, 2, NATURE)], None),
    "rock_wide": ("Breiter Fels", "solid", [(58, 26, 0, 0)], [cells(17, 10, 4, 3, NATURE)], None),
    "rock_tall": ("Hoher Fels", "solid", [(28, 18, 0, 0)], [cells(21, 10, 2, 3, NATURE)], None),
    "rock_small_a": ("Kleiner Stein", "solid", [(12, 8, 0, 0)], [cells(17, 13, 1, 1, NATURE)], None),
    "rock_small_b": ("Kleiner Stein", "solid", [(12, 8, 0, 0)], [cells(18, 13, 1, 1, NATURE)], None),
    "rock_small_c": ("Kleiner Stein", "solid", [(12, 8, 0, 0)], [cells(19, 13, 1, 1, NATURE)], None),
    # Hafen
    "ship": ("Segelschiff", "float", [(68, 22, 0, 4)], [(BOAT, (0, 0, 80, 32), (0, 25)), (SAIL, (0, 0, 30, 43), (35, 0))], None),
    "ship_left": ("Segelschiff, Bug nach links", "float", [(68, 22, 0, 4)], [(BOAT, (0, 0, 80, 32), (0, 25)), (SAIL, (0, 0, 30, 43), (35, 0))], None),
    "rowboat": ("Ruderboot", "float", [(28, 10, 0, 2)], [(WATER, (416, 0, 32, 16), (0, 0))], None),
    "crane": ("Hafenkran", "solid", [(14, 10, 8, 0)], [(CRANE, (0, 0, 33, 36), (0, 0))], None),
    "crane_left": ("Hafenkran, Haken rechts", "solid", [(14, 10, -8, 0)], [(CRANE, (0, 0, 33, 36), (0, 0))], None),
    "fish_net": ("Fischernetz", "flat", [], [(NET, (0, 0, 33, 25), (0, 0))], None),
}

# Diese Bilder werden gespiegelt.
MIRRORED = ("ship_left", "crane_left")

KINDS = {
    "house": "Fest (Ebene world); wer hinter dem Dach steht, bleibt zu sehen (Kind SeeThrough).",
    "tree": "Fest nur am Stamm (Ebene world); wer hinter der Krone steht, bleibt zu sehen.",
    "solid": "Fester Körper am Fuß (Ebene world).",
    "flat": "Ohne Kollision; liegt unter den Figuren.",
    "float": "Schwimmt im Wasser, fester Körper (Ebene world).",
}
# Breite des Streifens am Rand, in dem ein Haus oder Baum noch nicht durchsichtig wird.
EDGE = 3
number = village.number


def picture(parts, colors, mirrored):
    """Setzt die Ausschnitte zusammen, färbt das Dach und macht das Ergebnis fein."""
    width = max(spot[0] + area[2] for _, area, spot in parts)
    height = max(spot[1] + area[3] for _, area, spot in parts)
    canvas = Image.new("RGBA", (width, height))
    for sheet, (x, y, wide, high), spot in parts:
        image = Image.open(PACK + sheet).convert("RGBA")
        canvas.alpha_composite(image.crop((x, y, x + wide, y + high)), spot)
    pixels = np.array(canvas)
    if colors is not None:
        for old, new in zip(GREEN, colors):
            pixels[(pixels[..., :3] == old).all(-1), :3] = new
    if mirrored:
        pixels = pixels[:, ::-1].copy()
    big = fine.refine_sheet(pixels, width, height)
    rows, columns = np.where(big[..., 3] > 0)
    # Links und rechts gleich viel abschneiden: Die Mitte bleibt die Mitte der Kacheln.
    side = min(columns.min(), big.shape[1] - 1 - columns.max()) // 2 * 2
    return big[rows.min() // 2 * 2:rows.max() + 1, side:big.shape[1] - side]


def scene(name, title, kind, feet, size):
    """Die Szene eines Dings: Ort in der Mitte der Unterkante, Füße darüber."""
    wide, high = size[0] / DENSITY, size[1] / DENSITY
    node = "".join(part.capitalize() for part in name.split("_"))
    clear = kind in ("house", "tree")
    lines = ["[gd_scene format=3]", "", '[ext_resource type="Texture2D" path="res://%s%s.png" id="1_image"]' % (IMAGES, name)]
    if clear:
        lines.append('[ext_resource type="PackedScene" path="res://components/see_through/see_through.tscn" id="2_see_through"]')
    for index, foot in enumerate(feet):
        lines += ["", '[sub_resource type="RectangleShape2D" id="RectangleShape2D_foot_%d"]' % (index + 1), "size = Vector2(%s, %s)" % (number(foot[0]), number(foot[1]))]
    top = max((foot[1] + foot[3] for foot in feet), default=0)
    if clear:
        lines += ["", '[sub_resource type="RectangleShape2D" id="RectangleShape2D_behind"]', "size = Vector2(%s, %s)" % (number(wide - 2 * EDGE), number(high - top - EDGE))]
    lines += ["", '[node name="%s" type="%s"]' % (node, "StaticBody2D" if feet else "Node2D")]
    lines.append('editor_description = "%s (L2a), aus Kacheln des Pakets mit tools/make_town.py. %s Abschalten: Knoten löschen."' % (title, KINDS[kind]))
    if kind == "flat":
        lines.append("z_index = -4")
    if feet:
        lines.append("collision_mask = 0")
    for index, foot in enumerate(feet):
        shape = "CollisionShape2D" if index == 0 else "CollisionShape2D%d" % (index + 1)
        lines += ["", '[node name="%s" type="CollisionShape2D" parent="."]' % shape,
                  "position = Vector2(%s, %s)" % (number(foot[2]), number(-foot[3] - foot[1] / 2)), 'shape = SubResource("RectangleShape2D_foot_%d")' % (index + 1)]
    factor = number(1 / DENSITY)
    lines += ["", '[node name="Image" type="Sprite2D" parent="."]', "scale = Vector2(%s, %s)" % (factor, factor), 'texture = ExtResource("1_image")',
              "centered = false", "offset = Vector2(%d, %d)" % (-(size[0] // 2), -size[1])]
    if clear:
        lines += ["", '[node name="SeeThrough" parent="." instance=ExtResource("2_see_through")]', "",
                  '[node name="CollisionShape2D" type="CollisionShape2D" parent="SeeThrough"]',
                  "position = Vector2(0, %s)" % number(-(top + (high - top - EDGE) / 2)), 'shape = SubResource("RectangleShape2D_behind")']
    return "\n".join(lines) + "\n"


def main():
    if not os.path.isdir(PACK):
        sys.exit("Bitte im Projektordner starten - dort, wo assets/ und world/ liegen.")
    again = "--neu" in sys.argv
    os.makedirs(IMAGES, exist_ok=True)
    os.makedirs(SCENES, exist_ok=True)
    for name, (title, kind, feet, parts, colors) in THINGS.items():
        target = IMAGES + name + ".png"
        if again or not os.path.exists(target):
            Image.fromarray(picture(parts, colors, name in MIRRORED)).save(target)
        size = Image.open(target).size
        if kind == "picture" or village.shows_own_picture(SCENES + name + ".tscn"):
            continue
        if again or not os.path.exists(SCENES + name + ".tscn"):
            with open(SCENES + name + ".tscn", "w", encoding="utf-8", newline="\n") as file:
                file.write(scene(name, title, kind, feet, size))
            print("%-18s %3d x %3d Bildpunkte, %s" % (name, size[0], size[1], title))


if __name__ == "__main__":
    main()
