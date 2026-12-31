# make_village.py - baut Häuser, Buden, Zäune und Kleinkram fürs Dorf aus dem Paket (L3a).
#
# Zwei Schritte:
#   1. Bilder: Jedes Ding wird aus Kacheln des Ninja Adventure Packs zusammengesetzt und wie
#      alle Figuren und Dinge doppelt so fein gemacht (refine_sprites.py). Ergebnis:
#      assets/ninja_adventure_fine/village/NAME.png, 2 Bildpunkte = 1 Pixel der Welt.
#   2. Szenen: world/village/NAME.tscn, je nach Art
#      house  Haus: fest bis kurz unter den First; dahinter wird es durchsichtig (SeeThrough).
#      solid  steht fest auf dem Boden - Fässer, Kisten, Brunnen, Zäune.
#      stand  steht, hält aber niemanden auf - Wäscheleine, Dach einer Bude.
#      flat   liegt am Boden, man läuft darüber.
#      picture  nur das Bild; die Szene ist von Hand gebaut.
# Seit dem 29.12.2026 zeigen alle Szenen von unten Bilder des Nutzers aus assets/cozy/, eingesetzt von
# make_cozy_house.py und make_cozy_things.py. Solche Szenen lässt dieses Skript in Ruhe, auch mit --neu.
# Der Ort jeder Szene ist die Mitte ihrer Unterkante; danach sortiert Godot, wer vor wem steht.
#
# Aufruf im Projektordner:
#   python tools/make_village.py         schreibt, was noch fehlt
#   python tools/make_village.py --neu   schreibt alles neu - auch von Hand geänderte Szenen
# Ein neues Ding: unten in THINGS eine Zeile dazu, aufrufen, Godot öffnen.
# Braucht Python 3 mit numpy und Pillow (pip install numpy pillow).
import os
import sys

import numpy as np
from PIL import Image

import refine_sprites as fine

SHEETS = "assets/ninja_adventure/Backgrounds/Tilesets/"
IMAGES = "assets/ninja_adventure_fine/village/"
SCENES = "world/village/"
HOUSE, ELEMENT, CAMP = "TilesetHouse.png", "TilesetElement.png", "tileset_camp.png"

# Name: Titel, Art, Maße des Fußes in Pixeln der Welt (Breite, Höhe), Teile.
# Ein Teil: Blatt, Zellen (Spalte, Zeile, Breite, Höhe), Ort im Bild in Kacheln (Spalte, Zeile).
THINGS = {
    # Häuser - die Höhe des Fußes ist, wie weit das Haus nach hinten fest ist.
    "farmhouse": ("Bauernhaus mit Strohdach", "house", (60, 62), [(HOUSE, (25, 7, 4, 3), (0, 0)), (HOUSE, (25, 12, 4, 2), (0, 3))]),
    "tavern": ("Wirtshaus, Fachwerk mit steilem Dach", "picture", None, [(HOUSE, (25, 14, 4, 5), (0, 0))]),
    "smithy": ("Schmiede", "house", (62, 32), [(HOUSE, (19, 0, 4, 3), (0, 0))]),
    "house_thatch": ("Haus, Strohdach und Fachwerk", "picture", None, [(HOUSE, (0, 0, 4, 3), (0, 0))]),
    "house_stone": ("Haus, Strohdach und Steinwände", "house", (60, 32), [(HOUSE, (8, 0, 4, 3), (0, 0))]),
    "house_gable": ("Kleines Haus mit Giebel", "picture", None, [(HOUSE, (26, 0, 3, 3), (0, 0))]),
    "bakery": ("Backhaus", "house", (46, 32), [(HOUSE, (23, 0, 3, 3), (0, 0))]),
    "shed": ("Schuppen", "house", (46, 32), [(HOUSE, (19, 19, 3, 3), (0, 0))]),
    "stable": ("Stall", "house", (94, 22), [(HOUSE, (22, 14, 3, 2), (0, 0)), (HOUSE, (22, 14, 3, 2), (3, 0))]),
    # Markt
    "stall_light": ("Marktbude, helles Tuch", "stand", (48, 6), [(HOUSE, (16, 16, 3, 2), (0, 0))]),
    "stall_dark": ("Marktbude, dunkles Tuch", "stand", (48, 6), [(HOUSE, (19, 16, 3, 2), (0, 0))]),
    "counter": ("Ladentisch", "solid", (46, 8), [(HOUSE, (17, 18, 3, 1), (0, 0))]),
    "barrel_fish": ("Fass mit Fischen", "solid", (12, 8), [(HOUSE, (16, 13, 1, 1), (0, 0))]),
    "barrel_cabbage": ("Fass mit Kohl", "solid", (12, 8), [(HOUSE, (17, 13, 1, 1), (0, 0))]),
    "barrel_apple": ("Fass mit Äpfeln", "solid", (12, 8), [(HOUSE, (18, 13, 1, 1), (0, 0))]),
    "crate_beet": ("Kiste mit Rüben", "solid", (14, 8), [(HOUSE, (19, 14, 1, 1), (0, 0))]),
    "crate_carrot": ("Kiste mit Möhren", "solid", (14, 8), [(HOUSE, (20, 14, 1, 1), (0, 0))]),
    "crate_bread": ("Kiste mit Brot", "solid", (14, 8), [(HOUSE, (20, 15, 1, 1), (0, 0))]),
    "barrel_flour": ("Fass mit Mehl", "solid", (12, 8), [(HOUSE, (16, 14, 1, 2), (0, 0))]),
    # Schmiede
    "anvil": ("Amboss", "solid", (14, 7), [(HOUSE, (29, 15, 1, 1), (0, 0))]),
    "furnace": ("Schmelzofen", "solid", (28, 14), [(HOUSE, (29, 13, 2, 2), (0, 0))]),
    "weapon_rack": ("Ständer mit Axt und Hammer", "solid", (28, 6), [(HOUSE, (14, 10, 2, 2), (0, 0))]),
    "sword_rack": ("Ständer mit Schwertern", "solid", (28, 6), [(HOUSE, (14, 12, 2, 2), (0, 0))]),
    # Hof und Feld
    "well": ("Brunnen", "solid", (14, 10), [(ELEMENT, (7, 1, 1, 2), (0, 0))]),
    "scarecrow": ("Vogelscheuche", "solid", (6, 4), [(ELEMENT, (15, 0, 1, 1), (0, 0))]),
    "laundry": ("Wäscheleine", "stand", (32, 4), [(ELEMENT, (11, 2, 3, 2), (0, 0))]),
    "laundry_full": ("Wäscheleine mit Wäsche", "stand", (64, 4), [(ELEMENT, (11, 2, 2, 2), (0, 0)), (ELEMENT, (14, 2, 2, 2), (1.0, 0)), (ELEMENT, (12, 2, 2, 2), (3, 0))]),
    "woodpile": ("Holzstapel", "solid", (30, 10), [(CAMP, (0, 0, 2, 1), (0, 0))]),
    "hay_bale": ("Strohballen", "solid", (28, 12), [(CAMP, (1, 3, 2, 2), (0, 0))]),
    "lantern": ("Laterne", "solid", (6, 4), [(CAMP, (6, 5, 1, 2), (0, 0))]),
    "chopping_block": ("Hackklotz", "solid", (12, 7), [(HOUSE, (32, 18, 1, 1), (0, 0))]),
    # Nur Bilder - ihre Szenen sind von Hand gebaut
    "barrel_open": ("Leeres Fass", "picture", None, [(HOUSE, (17, 14, 1, 2), (0, 0))]),
    "barrel_closed": ("Fass mit Deckel", "picture", None, [(HOUSE, (18, 14, 1, 2), (0, 0))]),
    "nest": ("Nest", "picture", None, [(CAMP, (12, 3, 2, 2), (0, 0))]),
    "cart_empty": ("Wagen, leer", "picture", None, [(ELEMENT, (0, 3, 2, 2), (0, 0))]),
    "cart_loaded": ("Wagen, beladen", "picture", None, [(ELEMENT, (2, 3, 2, 2), (0, 0))]),
    # Holzzaun, jedes Stück eine Kachel lang; fence_long drei Kacheln
    "fence": ("Holzzaun", "solid", (16, 6), [(HOUSE, (11, 7, 1, 1), (0, 0))]),
    "fence_long": ("Holzzaun, drei Kacheln", "solid", (48, 6), [(HOUSE, (11, 7, 1, 1), (0, 0)), (HOUSE, (11, 7, 1, 1), (1, 0)), (HOUSE, (11, 7, 1, 1), (2, 0))]),
    "fence_end_left": ("Holzzaun, linkes Ende", "solid", (8, 6), [(HOUSE, (10, 6, 1, 1), (0, 0))]),
    "fence_end_right": ("Holzzaun, rechtes Ende", "solid", (8, 6), [(HOUSE, (10, 7, 1, 1), (0, 0))]),
    "fence_post": ("Holzzaun, senkrecht", "solid", (4, 16), [(HOUSE, (11, 6, 1, 1), (0, 0))]),
}

# Diese Bilder werden gespiegelt, bevor sie fein werden: Der Wagen fährt nach rechts.
MIRRORED = ("cart_empty", "cart_loaded")

KINDS = {
    "house": "Fest (Ebene world); wer hinter dem Dach steht, bleibt zu sehen (Kind SeeThrough).",
    "solid": "Fester Körper am Fuß (Ebene world).",
    "stand": "Ohne Kollision; nach dem Fuß sortiert vor oder hinter den Figuren.",
    "flat": "Ohne Kollision; liegt unter den Figuren.",
}
# So viele Bildpunkte der feinen Bilder sind ein Pixel der Welt.
DENSITY = 2
TILE = 16
# Breite des Streifens am Rand eines Hauses, in dem es noch nicht durchsichtig wird.
EDGE = 3


def picture(parts, mirrored=False):
    """Setzt die Kacheln zusammen und macht das Ergebnis fein; schneidet leere Ränder ab."""
    width = max(int((spot[0] + cells[2]) * TILE) for _, cells, spot in parts)
    height = max(int((spot[1] + cells[3]) * TILE) for _, cells, spot in parts)
    canvas = Image.new("RGBA", (width, height))
    for sheet, (column, row, wide, high), (x, y) in parts:
        image = Image.open(SHEETS + sheet).convert("RGBA")
        cut = image.crop((column * TILE, row * TILE, (column + wide) * TILE, (row + high) * TILE))
        canvas.alpha_composite(cut, (int(x * TILE), int(y * TILE)))
    pixels = np.array(canvas)
    if mirrored:
        pixels = pixels[:, ::-1].copy()
    big = fine.refine_sheet(pixels, width, height)
    rows, columns = np.where(big[..., 3] > 0)
    left = columns.min() // 2 * 2
    return big[rows.min() // 2 * 2:rows.max() + 1, left:columns.max() + 1]


def number(value):
    return ("%g" % value) if value != 0 else "0"


def scene(name, title, kind, foot, size):
    """Die Szene eines Dings: Ort in der Mitte der Unterkante, Fuß darüber."""
    wide, high = size[0] / DENSITY, size[1] / DENSITY
    node = "".join(part.capitalize() for part in name.split("_"))
    lines = ["[gd_scene format=3]", "", '[ext_resource type="Texture2D" path="res://%s%s.png" id="1_image"]' % (IMAGES, name)]
    if kind == "house":
        lines.append('[ext_resource type="PackedScene" path="res://components/see_through/see_through.tscn" id="2_see_through"]')
    if kind in ("house", "solid"):
        lines += ["", '[sub_resource type="RectangleShape2D" id="RectangleShape2D_foot"]', "size = Vector2(%d, %d)" % foot]
    if kind == "house":
        lines += ["", '[sub_resource type="RectangleShape2D" id="RectangleShape2D_behind"]', "size = Vector2(%s, %s)" % (number(wide - 2 * EDGE), number(high - foot[1] - EDGE))]
    lines += ["", '[node name="%s" type="%s"]' % (node, "StaticBody2D" if kind in ("house", "solid") else "Node2D")]
    lines.append('editor_description = "%s (L3a), aus Kacheln des Pakets mit tools/make_village.py. %s Abschalten: Knoten löschen."' % (title, KINDS[kind]))
    if kind == "flat":
        lines.append("z_index = -5")
    if kind in ("house", "solid"):
        lines += ["collision_mask = 0", "", '[node name="CollisionShape2D" type="CollisionShape2D" parent="."]',
                  "position = Vector2(0, %s)" % number(-foot[1] / 2), 'shape = SubResource("RectangleShape2D_foot")']
    factor = number(1 / DENSITY)
    lines += ["", '[node name="Image" type="Sprite2D" parent="."]', "scale = Vector2(%s, %s)" % (factor, factor), 'texture = ExtResource("1_image")',
              "centered = false", "offset = Vector2(%d, %d)" % (-(size[0] // 2), -size[1])]
    if kind == "house":
        lines += ["", '[node name="SeeThrough" parent="." instance=ExtResource("2_see_through")]', "",
                  '[node name="CollisionShape2D" type="CollisionShape2D" parent="SeeThrough"]',
                  "position = Vector2(0, %s)" % number(-(foot[1] + (high - foot[1] - EDGE) / 2)), 'shape = SubResource("RectangleShape2D_behind")']
    return "\n".join(lines) + "\n"


def shows_own_picture(path):
    """Zeigt die Szene schon ein Bild des Nutzers aus assets/cozy/? Dann bleibt sie, auch mit --neu (29.12.2026)."""
    if not os.path.exists(path):
        return False
    with open(path, encoding="utf-8") as file:
        return "res://assets/cozy/" in file.read()


def main():
    if not os.path.isdir(SHEETS):
        sys.exit("Bitte im Projektordner starten - dort, wo assets/ und world/ liegen.")
    again = "--neu" in sys.argv
    os.makedirs(IMAGES, exist_ok=True)
    os.makedirs(SCENES, exist_ok=True)
    for name, (title, kind, foot, parts) in THINGS.items():
        target = IMAGES + name + ".png"
        if again or not os.path.exists(target):
            Image.fromarray(picture(parts, name in MIRRORED)).save(target)
        size = Image.open(target).size
        if kind == "picture" or shows_own_picture(SCENES + name + ".tscn"):
            continue
        if again or not os.path.exists(SCENES + name + ".tscn"):
            with open(SCENES + name + ".tscn", "w", encoding="utf-8", newline="\n") as file:
                file.write(scene(name, title, kind, foot, size))
            print("%-16s %3d x %3d Bildpunkte, %s" % (name, size[0], size[1], title))


if __name__ == "__main__":
    main()
