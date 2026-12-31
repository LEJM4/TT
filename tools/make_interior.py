# make_interior.py - baut Möbel für Innenräume aus dem Paket (L3b).
#
# Arbeitet wie make_village.py und benutzt dessen Werkzeug: Jedes Möbel wird aus Kacheln des
# Ninja Adventure Packs zusammengesetzt und doppelt so fein gemacht. Ergebnis:
#   assets/ninja_adventure_fine/interior/NAME.png   2 Bildpunkte = 1 Pixel der Welt
#   world/interior/NAME.tscn                        Ort: Mitte der Unterkante
# Seit dem 29.12.2026 zeigen die Möbel Bilder des Nutzers aus assets/cozy/ (make_cozy_things.py). Solche Szenen
# lässt dieses Skript in Ruhe, auch mit --neu.
# Die Arten sind dieselben: solid steht fest, stand hält niemanden auf, flat liegt am Boden.
#
# Aufruf im Projektordner:
#   python tools/make_interior.py         schreibt, was noch fehlt
#   python tools/make_interior.py --neu   schreibt alles neu - auch von Hand geänderte Szenen
# Ein neues Möbel: unten in THINGS eine Zeile dazu, aufrufen, Godot öffnen.
# Boden und Wände der Räume malt man im Editor mit dem TileSet data/tiles/interior.tres.
# Braucht Python 3 mit numpy und Pillow (pip install numpy pillow).
import os
import sys

from PIL import Image

import make_village as village

ELEMENT, BED = "TilesetElement.png", "tileset_bed.png"
IMAGES = "assets/ninja_adventure_fine/interior/"
SCENES = "world/interior/"

# Name: Titel, Art, Maße des Fußes in Pixeln der Welt, Teile - wie in make_village.py.
THINGS = {
    "bed_blue": ("Bett, blaue Decke", "solid", (16, 28), [(BED, (12, 3, 1, 2), (0, 0))]),
    "bed_red": ("Bett, rote Decke", "solid", (16, 28), [(BED, (5, 3, 1, 2), (0, 0))]),
    "bed_patched": ("Bett, geflickte Decke", "solid", (16, 28), [(BED, (6, 0, 1, 2), (0, 0))]),
    "table_long": ("Langer Tisch", "solid", (46, 12), [(ELEMENT, (2, 10, 3, 1), (0, 0))]),
    "table_small": ("Kleiner Tisch", "solid", (16, 10), [(ELEMENT, (3, 9, 1, 1), (0, 0))]),
    "chair": ("Stuhl, Lehne links", "solid", (8, 6), [(ELEMENT, (0, 9, 1, 1), (0, 0))]),
    "chair_right": ("Stuhl, Lehne rechts", "solid", (8, 6), [(ELEMENT, (0, 9, 1, 1), (0, 0))]),
    "bookshelf": ("Bücherregal", "solid", (32, 10), [(ELEMENT, (8, 7, 2, 2), (0, 0))]),
    "shelf": ("Leeres Regal", "solid", (32, 10), [(ELEMENT, (10, 7, 2, 2), (0, 0))]),
    "cabinet": ("Schrank", "solid", (16, 10), [(ELEMENT, (1, 7, 1, 2), (0, 0))]),
    "dresser": ("Kommode", "solid", (32, 10), [(ELEMENT, (6, 7, 2, 2), (0, 0))]),
    "plant": ("Topfpflanze", "solid", (12, 8), [(ELEMENT, (0, 7, 1, 2), (0, 0))]),
    "trunk": ("Reisetruhe", "solid", (15, 8), [(ELEMENT, (3, 1, 1, 1), (0, 0))]),
    "jug": ("Krug", "solid", (12, 7), [(ELEMENT, (0, 10, 1, 1), (0, 0))]),
    "curtain_small": ("Kurzer roter Vorhang", "stand", (16, 2), [(ELEMENT, (7, 9, 1, 1), (0, 0))]),
    "curtain_wide": ("Breiter roter Vorhang", "stand", (32, 2), [(ELEMENT, (8, 9, 3, 1), (0, 0))]),
    "straw_mat": ("Strohmatte", "flat", (48, 48), [(ELEMENT, (13, 4, 3, 3), (0, 0))]),
}
MIRRORED = ("chair_right",)


def picture(name, kind, parts):
    """Das Bild eines Möbels. Was flach liegt, bekommt kein Licht - sonst liefe ein Schatten quer darüber."""
    refine = village.fine.refine_sheet
    if kind == "flat":
        village.fine.refine_sheet = village.fine.double_sheet
    try:
        return village.picture(parts, name in MIRRORED)
    finally:
        village.fine.refine_sheet = refine


def main():
    if not os.path.isdir(village.SHEETS):
        sys.exit("Bitte im Projektordner starten - dort, wo assets/ und world/ liegen.")
    again = "--neu" in sys.argv
    os.makedirs(IMAGES, exist_ok=True)
    os.makedirs(SCENES, exist_ok=True)
    village.IMAGES = IMAGES
    for name, (title, kind, foot, parts) in THINGS.items():
        target = IMAGES + name + ".png"
        if again or not os.path.exists(target):
            Image.fromarray(picture(name, kind, parts)).save(target)
        if not again and os.path.exists(SCENES + name + ".tscn") or village.shows_own_picture(SCENES + name + ".tscn"):
            continue
        size = Image.open(target).size
        text = village.scene(name, title, kind, foot, size)
        text = text.replace("(L3a)", "(L3b)").replace("make_village.py", "make_interior.py")
        with open(SCENES + name + ".tscn", "w", encoding="utf-8", newline="\n") as file:
            file.write(text)
        print("%-16s %3d x %3d Bildpunkte, %s" % (name, size[0], size[1], title))


if __name__ == "__main__":
    main()
