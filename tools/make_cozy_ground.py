# make_cozy_ground.py - färbt Bodenkacheln des Pakets für den Cozy-Stil um (28.12.2026).
#
# Nimmt ein verdoppeltes Bodenblatt aus assets/ninja_adventure_fine/ und tauscht nur Farben: Die Kacheln, ihre
# Ränder und alle Übergänge bleiben, wo sie sind. Das TileSet zeigt danach auf das neue Blatt in
# assets/cozy/ground/, das alte bleibt liegen.
#   Dorf: ruhiges Wiesengrün statt Gelbgrün, brauner Weg statt Lachsrot - passend zu den Häusern des Nutzers.
#         Die Rasenfläche selbst malt der Raum: floor_color in der Level-Szene ist dasselbe Grün, #8aa84a.
#
# Aufruf im Projektordner:  python3 tools/make_cozy_ground.py
# Zurück zum alten Boden: in data/tiles/middle_ages.tres wieder TilesetFloor.png eintragen und in
# middle_ages.tscn und castle_yard.tscn die floor_color auf Color(0.678, 0.737, 0.227, 1) stellen.
# Braucht Python 3 mit numpy und Pillow.
import os
import sys

import numpy as np
from PIL import Image

FINE = "assets/ninja_adventure_fine/Backgrounds/Tilesets/"
TARGET = "assets/cozy/ground/"
# Neues Blatt: altes Blatt und je alte Farbe die neue
GROUNDS = {
    "village_floor": ("TilesetFloor.png", {
        "adbc3a": "8aa84a",      # Gras
        "a8a129": "6d8b3c",      # Gras, Halme und Rand
        "d3865f": "bd9264",      # Weg
        "bd7959": "a87d54",      # Weg, Furchen
    }),
}


def color(text):
    return [int(text[i:i + 2], 16) for i in (0, 2, 4)]


def main():
    if not os.path.isdir(FINE):
        sys.exit("Bitte im Projektordner starten - dort, wo assets/ liegt.")
    os.makedirs(TARGET, exist_ok=True)
    for name, (sheet, colors) in GROUNDS.items():
        old = np.asarray(Image.open(FINE + sheet).convert("RGBA"))
        new = old.copy()
        for before, after in colors.items():
            new[(old[..., :3] == color(before)).all(-1) & (old[..., 3] > 0), :3] = color(after)
        Image.fromarray(new).save(TARGET + name + ".png")
        print("%s%s.png  %d x %d" % (TARGET, name, new.shape[1], new.shape[0]))


if __name__ == "__main__":
    main()
