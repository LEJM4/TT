# make_nature_scenes.py - macht aus den Bildern in assets/nature/ fertige Szenen für die Level.
#
# Jede Szene zeichnet ihr Bild mit demselben Faktor - IMAGE_PIXELS Bildpunkte sind ein Pixel
# der Welt. In den Bildern ist jeder gemalte Pixel 5 x 5 Bildpunkte groß, also halb so groß
# wie ein Pixel der Welt - genau wie bei den feinen Paketbildern (tools/fit_images.py).
# Dazu kommen je nach Art:
#   tree   Stamm als fester Körper und eine Fläche über der Krone (Baustein SeeThrough):
#          Steht jemand dahinter, wird der Baum durchsichtig.
#   solid  fester Körper am Fuß - Büsche, Stumpf, große Steine.
#   flat   ohne Kollision - Gras, Farn, Blumen, Pilze, Kiesel.
#   ground ohne Kollision, liegt immer unter den Figuren - Fell, Knochen.
# Der Ort jeder Szene liegt in der Mitte ihres Fußes; danach sortiert Godot, wer vor wem steht.
# Dazu Flecken aus mehreren kleinen Bildern in einer Szene (PATCHES) - eine Wiese ist so mit
# wenigen Knoten gefüllt, statt jedes Büschel einzeln ins Level zu ziehen.
#
# Aufruf im Projektordner:
#   python tools/make_nature_scenes.py         schreibt fehlende Szenen nach world/nature/
#   python tools/make_nature_scenes.py --neu   schreibt alle neu - auch von Hand geänderte
# Ein neues Bild: Datei nach assets/nature/ legen, unten in THINGS eine Zeile dazu, aufrufen.
# Braucht Python 3 mit numpy und Pillow (pip install numpy pillow).
import os
import sys

import numpy as np
from PIL import Image

IMAGES = "assets/nature/"
SCENES = "world/nature/"

# So viele Bildpunkte der Datei sind ein Pixel der Welt - für alle Bilder gleich. Kleiner:
# Die Natur wird größer neben den Figuren. Dann auch pixel_density in
# data/skins/berry_bush.tres und das Bild in world/great_oak/great_oak.tscn anpassen.
IMAGE_PIXELS = 10

# Bild: Name im Spiel, Art, Breite und Höhe des Fußes in Pixeln der Welt. Bei "flat" hat der
# Fuß keine Kollision; seine Höhe sagt nur, wo der Ort liegt.
THINGS = {
    "trees/oak_big": ("Eiche", "tree", 24, 8),
    "trees/tree_normal_1": ("Laubbaum", "tree", 16, 8),
    "trees/tree_normal_2": ("Laubbaum, drei Kronen", "tree", 16, 8),
    "trees/tree_skinny": ("Schmaler Baum", "tree", 10, 6),
    "trees/tree_small": ("Krummer Baum", "tree", 10, 6),
    "medium/bush": ("Busch, rund", "solid", 14, 8),
    "medium/bush_2": ("Busch, flach", "solid", 12, 8),
    "medium/bush_3": ("Busch, breit", "solid", 14, 8),
    "medium/fern": ("Farn", "flat", 0, 10),
    "medium/fur": ("Tierfell", "ground", 0, 26),
    "medium/log": ("Baumstamm", "solid", 28, 8),
    "medium/reed": ("Schilf mit Kolben", "flat", 0, 6),
    "medium/stone_big": ("Großer Stein", "solid", 18, 10),
    "medium/tree_stump": ("Baumstumpf", "solid", 14, 8),
    "small/bones": ("Knochen", "ground", 0, 12),
    "small/bush_small": ("Kleiner Busch", "flat", 0, 6),
    "small/flower_blue_single": ("Blaue Blume", "flat", 0, 4),
    "small/flower_purple_single": ("Lila Blume", "flat", 0, 4),
    "small/flower_red_single": ("Rote Blume", "flat", 0, 4),
    "small/flower_yellow_single": ("Gelbe Blume", "flat", 0, 4),
    "small/flowers": ("Blumengruppe", "flat", 0, 6),
    "small/gras": ("Gras", "flat", 0, 4),
    "small/gras_big": ("Hohes Gras", "flat", 0, 6),
    "small/mushroom_group": ("Pilze", "flat", 0, 6),
    "small/mushroom_group_red": ("Fliegenpilze", "flat", 0, 6),
    "small/mushroom_red_single": ("Fliegenpilz", "flat", 0, 4),
    "small/skull": ("Tierschädel", "flat", 0, 6),
    "small/step_stone_1": ("Trittstein", "flat", 0, 14),
    "small/step_stone_2": ("Trittstein mit Moos", "flat", 0, 15),
    "small/step_stone_3": ("Trittstein, kantig", "flat", 0, 14),
    "small/stone_1": ("Stein", "solid", 8, 6),
    "small/stone_2": ("Kiesel, breit", "flat", 0, 4),
    "small/stone_3": ("Kiesel, flach", "flat", 0, 4),
    "small/stone_4": ("Kiesel, spitz", "flat", 0, 4),
}
# Liegt schräg oder breit auf dem Boden: Der Ort sitzt in der Mitte des ganzen Bildes, nicht des Fußes.
LYING = {"medium/fur", "medium/log", "small/bones"}
# Der Beerenbusch fehlt hier mit Absicht: Er lässt sich ernten - world/harvestable/berry_bush.tscn.

# Flecken: Name der Szene, Name im Spiel, flach?, dann je Bild sein Ort in Pixeln der Welt. Flache
# Flecken liegen immer unter den Figuren; Schilf steht und wird nach seinem Fuß sortiert.
PATCHES = {
    "gras_patch": ("Grasfleck", True, [
        ("small/gras", -13, -4), ("small/gras", -7, 5), ("small/gras", -2, -7), ("small/gras", 4, 1),
        ("small/gras", 9, 8), ("small/gras", 14, -3)]),
    "gras_patch_2": ("Grasfleck, breit", True, [
        ("small/gras", -21, 2), ("small/gras", -16, -7), ("small/gras", -9, 7), ("small/gras", -5, -2),
        ("small/gras", 2, -10), ("small/gras", 5, 5), ("small/gras", 12, -4), ("small/gras", 17, 9),
        ("small/gras", 22, 0)]),
    "flower_patch": ("Blumenfleck", True, [
        ("small/flower_blue_single", -15, 1), ("small/flower_purple_single", -10, -7), ("small/flower_yellow_single", -6, 5),
        ("small/flower_red_single", 0, -3), ("small/flower_blue_single", 5, 8), ("small/flower_blue_single", 8, -8),
        ("small/flower_purple_single", 13, 2), ("small/gras", -13, 7), ("small/gras", -4, -10), ("small/gras", 3, 3),
        ("small/gras", 16, -4)]),
    "reed_patch": ("Schilf", False, [
        ("medium/reed", -8, -2), ("small/gras_big", 1, 1), ("medium/reed", 9, 0)]),
}

KINDS = {
    "tree": "Der Stamm ist fest (Ebene world). Steht jemand hinter der Krone, wird der Baum durchsichtig (Kind SeeThrough).",
    "solid": "Fester Körper am Fuß (Ebene world).",
    "flat": "Ohne Kollision; man läuft hindurch.",
    "ground": "Ohne Kollision; liegt flach unter den Figuren.",
}
# So weit bleibt die Fläche über der Krone vom Rand des Bildes weg, in Pixeln der Welt.
CROWN_INSET = 2.0


def span(mask, row):
    columns = np.where(np.atleast_2d(mask[row]).any(0))[0]
    return columns.min(), columns.max() + 1


def measure(mask, lying=False):
    """Unterkante und Mitte des Fußes in Bildpunkten der Datei."""
    rows = np.where(mask.any(1))[0]
    top, bottom = rows.min(), rows.max() + 1
    if lying:
        return sum(span(mask, slice(None))) / 2, bottom
    # Die Mitte des Fußes aus dem unteren Zehntel - bei Bäumen also der Stamm mit den Wurzeln.
    low = mask[bottom - max((bottom - top) // 10, 1):bottom]
    columns = np.where(low.any(0))[0]
    return (columns.min() + columns.max() + 1) / 2, bottom


def crown(mask, center, bottom, drop):
    """Umriss der Krone als konvexe Form, vom Ort der Szene aus in Pixeln der Welt."""
    rows = np.where(mask.any(1))[0]
    widths = np.array([span(mask, y)[1] - span(mask, y)[0] for y in rows])
    widest = int(widths.argmax())
    below = np.where(widths[widest:] < widths.max() * 0.4)[0]
    last = rows[widest + (below[0] if len(below) else len(widths) - widest - 1)]
    first = rows[0]
    points = []
    for part in (0.03, 0.2, 0.45, 0.7, 0.97):
        y = int(first + (last - first) * part)
        left, right = span(mask, y)
        height = (y - bottom) / IMAGE_PIXELS + drop
        points.append(((left - center) / IMAGE_PIXELS + CROWN_INSET, height))
        points.append(((right - center) / IMAGE_PIXELS - CROWN_INSET, height))
    return hull([(round(x * 2) / 2, round(y * 2) / 2) for x, y in points])


def hull(points):
    points = sorted(set(points))

    def half(ordered):
        chain = []
        for p in ordered:
            while len(chain) >= 2 and ((chain[-1][0] - chain[-2][0]) * (p[1] - chain[-2][1])
                                       - (chain[-1][1] - chain[-2][1]) * (p[0] - chain[-2][0])) <= 0:
                chain.pop()
            chain.append(p)
        return chain[:-1]
    return half(points) + half(points[::-1])


def number(value):
    return ("%g" % value) if value != 0 else "0"


def scene(image, title, kind, width, height):
    pixels = np.array(Image.open(IMAGES + image + ".png").convert("RGBA"))
    mask = pixels[..., 3] > 127
    center, bottom = measure(mask, image in LYING)
    drop = height / 2
    solid = kind in ("tree", "solid")
    name = "".join(part.capitalize() for part in image.split("/")[1].split("_"))
    lines = ["[gd_scene format=3]", ""]
    lines.append('[ext_resource type="Texture2D" path="res://%s%s.png" id="1_image"]' % (IMAGES, image))
    if kind == "tree":
        lines.append('[ext_resource type="PackedScene" path="res://components/see_through/see_through.tscn" id="2_see_through"]')
    if solid:
        lines += ["", '[sub_resource type="RectangleShape2D" id="RectangleShape2D_foot"]', "size = Vector2(%d, %d)" % (width, height)]
    if kind == "tree":
        points = ", ".join("%s, %s" % (number(x), number(y)) for x, y in crown(mask, center, bottom, drop))
        lines += ["", '[sub_resource type="ConvexPolygonShape2D" id="ConvexPolygonShape2D_crown"]', "points = PackedVector2Array(%s)" % points]
    lines += ["", '[node name="%s" type="%s"]' % (name, "StaticBody2D" if solid else "Node2D")]
    lines.append('editor_description = "%s (A4b): %s%s.png, 1 Pixel der Welt sind %d Bildpunkte. %s Abschalten: Knoten löschen."'
                 % (title, IMAGES, image, IMAGE_PIXELS, KINDS[kind]))
    if kind == "ground":
        lines.append("z_index = -1")
    if solid:
        lines += ["collision_mask = 0", "", '[node name="CollisionShape2D" type="CollisionShape2D" parent="."]', 'shape = SubResource("RectangleShape2D_foot")']
    factor = number(1 / IMAGE_PIXELS)
    lines += ["", '[node name="Image" type="Sprite2D" parent="."]', "scale = Vector2(%s, %s)" % (factor, factor), 'texture = ExtResource("1_image")',
              "centered = false", "offset = Vector2(%d, %d)" % (-round(center), -round(bottom - drop * IMAGE_PIXELS))]
    if kind == "tree":
        lines += ["", '[node name="SeeThrough" parent="." instance=ExtResource("2_see_through")]', "",
                  '[node name="CollisionShape2D" type="CollisionShape2D" parent="SeeThrough"]', 'shape = SubResource("ConvexPolygonShape2D_crown")']
    return "\n".join(lines) + "\n"


def patch(target, title, flat, pieces):
    """Eine Szene aus mehreren kleinen Bildern; jedes Bild steht mit seinem Fuß an seinem Ort."""
    images = sorted({image for image, _, _ in pieces})
    name = "".join(part.capitalize() for part in target.split("_"))
    lines = ["[gd_scene format=3]", ""]
    lines += ['[ext_resource type="Texture2D" path="res://%s%s.png" id="%d_image"]' % (IMAGES, image, i + 1)
              for i, image in enumerate(images)]
    way = "Liegt flach unter den Figuren." if flat else "Steht nach seinem Fuß sortiert vor oder hinter den Figuren."
    lines += ["", '[node name="%s" type="Node2D"]' % name]
    lines.append('editor_description = "%s (A4b): %d kleine Bilder in einer Szene, 1 Pixel der Welt sind %d Bildpunkte. Ohne Kollision. %s Abschalten: Knoten löschen."'
                 % (title, len(pieces), IMAGE_PIXELS, way))
    if flat:
        lines.append("z_index = -1")
    factor = number(1 / IMAGE_PIXELS)
    for i, (image, x, y) in enumerate(pieces):
        mask = np.array(Image.open(IMAGES + image + ".png").convert("RGBA"))[..., 3] > 127
        center, bottom = measure(mask, image in LYING)
        drop = THINGS[image][3] / 2
        lines += ["", '[node name="Image%d" type="Sprite2D" parent="."]' % (i + 1), "position = Vector2(%d, %d)" % (x, y),
                  "scale = Vector2(%s, %s)" % (factor, factor), 'texture = ExtResource("%d_image")' % (images.index(image) + 1),
                  "centered = false", "offset = Vector2(%d, %d)" % (-round(center), -round(bottom - drop * IMAGE_PIXELS))]
    return "\n".join(lines) + "\n"


def write(target, text):
    if os.path.exists(target) and "--neu" not in sys.argv:
        print("gibt es schon:", target)
        return
    with open(target, "w", encoding="utf-8", newline="\n") as file:
        file.write(text)
    print("geschrieben:", target)


def main():
    if not os.path.isdir(IMAGES):
        sys.exit("Bitte im Projektordner starten - dort, wo assets/ und world/ liegen.")
    os.makedirs(SCENES, exist_ok=True)
    for image, (title, kind, width, height) in THINGS.items():
        write(SCENES + image.split("/")[1] + ".tscn", scene(image, title, kind, width, height))
    for target, (title, flat, pieces) in PATCHES.items():
        write(SCENES + target + ".tscn", patch(target, title, flat, pieces))


if __name__ == "__main__":
    main()
