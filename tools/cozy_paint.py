# cozy_paint.py - kleines Malwerkzeug für make_cozy_things.py und cozy_city.py (31.12.2026).
#
# Bilder laden, Flächen füllen, Stücke aufeinanderlegen, Schrift aus Bildpunkten. Alles in Bildpunkten des
# fertigen Bilds: 2 davon sind 1 Pixel der Welt. Wird nur von den anderen Skripten benutzt, nicht aufgerufen.
# Braucht Python 3 mit numpy und Pillow.
import numpy as np
from PIL import Image

ART = "assets/cozy/"
INK = (8, 7, 14)        # der fast schwarze Rand aller Bilder im Cozy-Stil


def load(name):
    return np.array(Image.open(ART + name + ".png").convert("RGBA"))


def rgb(text):
    return tuple(int(text[i:i + 2], 16) for i in (0, 2, 4))


def empty(high, wide):
    return np.zeros((high, wide, 4), np.uint8)


def stamp(target, sprite, x, y):
    """Legt sprite mit der linken oberen Ecke auf (x, y); was hinausragt, fällt weg."""
    high, wide = target.shape[:2]
    x0, y0 = max(0, x), max(0, y)
    x1, y1 = min(wide, x + sprite.shape[1]), min(high, y + sprite.shape[0])
    piece = sprite[y0 - y:y1 - y, x0 - x:x1 - x]
    there = piece[..., 3] > 0
    target[y0:y1, x0:x1][there] = piece[there]


def paint(image, mask, color):
    image[mask, :3] = color
    image[mask, 3] = 255


def fill(image, x0, y0, x1, y1, color):
    """Füllt das Rechteck von (x0, y0) bis einschließlich (x1, y1)."""
    image[y0:y1 + 1, x0:x1 + 1] = tuple(color) + (255,)


def ellipse(image, x, y, wide, high):
    ys, xs = np.mgrid[:image.shape[0], :image.shape[1]]
    return ((xs - x) / wide) ** 2 + ((ys - y) / high) ** 2 <= 1


def polygon(image, points):
    """Alle Bildpunkte, deren Mitte im Vieleck liegt."""
    ys, xs = np.mgrid[:image.shape[0], :image.shape[1]] + 0.5
    inside = np.zeros(image.shape[:2], bool)
    for (x0, y0), (x1, y1) in zip(points, points[1:] + points[:1]):
        if y0 != y1:
            inside ^= ((y0 > ys) != (y1 > ys)) & (xs < (x1 - x0) * (ys - y0) / (y1 - y0) + x0)
    return inside


def mapped(lines, tones):
    """Ein Bild aus Buchstaben: Jeder steht für einen Ton aus tones, ein Punkt bleibt leer."""
    out = empty(len(lines), max(len(line) for line in lines))
    for y, line in enumerate(lines):
        for x, letter in enumerate(line):
            if letter in tones:
                out[y, x] = rgb(tones[letter]) + (255,)
    return out


# --- Schrift ---------------------------------------------------------------------------------------
# Schilder bekommen ihre Schrift hier: Eine Bild-KI schreibt selten richtig.
BIG = {     # 5 x 7
    "A": "01110 10001 10001 11111 10001 10001 10001", "B": "11110 10001 10001 11110 10001 10001 11110",
    "C": "01111 10000 10000 10000 10000 10000 01111", "E": "11111 10000 10000 11110 10000 10000 11111",
    "F": "11111 10000 10000 11110 10000 10000 10000", "H": "10001 10001 10001 11111 10001 10001 10001",
    "I": "111 010 010 010 010 010 111", "K": "10001 10010 10100 11000 10100 10010 10001",
    "N": "10001 11001 11001 10101 10011 10011 10001", "O": "01110 10001 10001 10001 10001 10001 01110",
    "R": "11110 10001 10001 11110 10100 10010 10001", "T": "11111 00100 00100 00100 00100 00100 00100",
    "U": "10001 10001 10001 10001 10001 10001 01110", "&": "01100 10010 10100 01000 10101 10010 01101",
    " ": "00 00 00 00 00 00 00",
}
SMALL = {   # 4 x 5
    "A": "0110 1001 1111 1001 1001", "E": "111 100 110 100 111", "G": "0111 1000 1011 1001 0111", "I": "1 1 1 1 1",
    "K": "1001 1010 1100 1010 1001", "N": "1001 1101 1011 1001 1001", "T": "111 010 010 010 010",
    "U": "1001 1001 1001 1001 0110", "Z": "1111 0010 0100 1000 1111",
}


def lettering(text, font=BIG, tall=False):
    """Die Schrift als Maske, ein Bildpunkt Abstand. Ä hat zwei Punkte darüber; tall streckt um zwei Zeilen."""
    dots = "Ä" in text
    pieces = []
    for letter in text:
        rows = [[c == "1" for c in row] for row in font["A" if letter == "Ä" else letter].split()]
        if tall:
            rows = rows[:2] + rows[1:-1] + rows[-2:]
        if dots:
            wide = len(rows[0])
            above = [letter == "Ä" and i in (1, wide - 2) for i in range(wide)]
            rows = [above, [False] * wide] + rows
        pieces += [np.array(rows, bool), np.zeros((len(rows), 1), bool)]
    return np.concatenate(pieces[:-1], axis=1)


def write(image, text, middle, top, color, shade=None, font=BIG, tall=False):
    """Schreibt text in color, waagerecht um middle; shade ist ein dunkler Ton einen Bildpunkt darunter."""
    mask = lettering(text, font, tall)
    left = int(round(middle - mask.shape[1] / 2))
    spot = (slice(top, top + mask.shape[0]), slice(left, left + mask.shape[1]))
    if shade is not None:
        image[top + 1:top + 1 + mask.shape[0], left:left + mask.shape[1], :3][mask] = shade
    image[spot][mask] = tuple(color) + (255,)
