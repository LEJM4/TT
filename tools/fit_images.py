# fit_images.py - macht Bilder aus einer Bild-KI passend zum Spiel.
#
# Eine Bild-KI trifft den Stil, aber selten das Pixelraster: Jedes Bild hat andere "Pixel", weiche
# Kanten und Tausende Farbtöne. Das Skript bringt alle auf dasselbe Maß:
#   1. Hintergrund weg - Magenta, ein gemaltes Schachbrett oder schon durchsichtig.
#   2. Ein Bogen wird in seine Dinge zerlegt; was über sein Feld ragt, bleibt ganz.
#   3. Jedes Ding bekommt genau die Größe und den Platz, die sein Bild im Spiel hat:
#      2 Bildpunkte sind 1 Pixel der Welt, wie bei den feinen Paketbildern. Hat die KI schon fast
#      in dieser Größe gemalt, bleibt jeder ihrer Pixel stehen.
#   4. Farben: Im Cozy-Stil (28.12.2026, "cozy" im Auftrag) bleiben die Farben des Bilds, mit vielen
#      Tönen und fast schwarzem Rand, wie bei den drei Häusern des Nutzers. Ohne "cozy" gilt der
#      Mittelweg vom 27.12.2026: Laub, Holz und Stein folgen den Verläufen des Pakets, der Rest rückt an
#      die nächste Paketfarbe.
#   5. Dunkler Rand, bei dünnen Halmen nur ein dunklerer Ton.
#   6. Gemalt wird nur der Tag. Hellblaue Scheiben und Lampengläser findet das Skript und schreibt sie
#      warm leuchtend nach NAME_glow.png - das Blatt für components/window_glow ("panes" im Auftrag).
#      Glut in Ofen und Esse kommt auf ein eigenes Blatt, NAME_embers.png ("embers": die Felder mit dem dunklen Loch).
#
# Die Bilder liegen in assets/art_new/ oder assets/assets_new/, auch in Unterordnern, und heißen wie ihr Auftrag.
# Welcher Auftrag was enthält und wohin es gehört, steht in ai_art/jobs.json. Prompts und Ablauf: ai_art/LIESMICH.md.
#
# Aufruf im Projektordner:
#   python3 tools/fit_images.py                  alle Bilder, zu denen es einen Auftrag gibt
#   python3 tools/fit_images.py kitchen flowers  nur diese
#   python3 tools/fit_images.py --probe kitchen  schreibt nur nach ai_art/probe/, das Spiel bleibt, wie es ist
# Danach einmal importieren (Godot öffnen genügt). Vorher sichert Git den alten Stand.
# Braucht Python 3 mit numpy und Pillow, dazu clean_pixel_art.py und refine_sprites.py aus tools/.
import json
import os
import sys

import numpy as np
from PIL import Image

from clean_pixel_art import bounds, detect_grid, edge_strength, image_palette, nearest, phase, to_oklab
from refine_sprites import M1_BACK, M2_BACK, beside, scale2x


def colors(text):
    return np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in text.split()], float)


LINE = colors("141b1b")[0]
INK = colors("08070e")[0]       # Rand im Cozy-Stil, gemessen an den drei Häusern des Nutzers
GLOW = colors("ffe08a ffc45e f2914a")       # Licht hinter einer Scheibe, von oben nach unten
EMBERS = colors("7a2a1c c2461f f08a2e ffd06a")       # Glut in Ofen und Esse, von oben nach unten
# Verläufe von dunkel nach hell, aus den Farben des Pakets
RAMPS = {
    "leaf": colors("28504a 2f6b48 4d9240 78a938 a9be3c c9d552"),
    "wood": colors("453031 744a35 9c6641 c28552 dcab6b f1d6a0"),
    "stone": colors("3a3f45 5c6a62 7f8a7c a6ae9c cdd0bd f5f0ea"),
}
PACK = colors("""d78b4a ffad5d ffbc75 d2b37d f1c471 ffcb8d eecf9b ffe18d fce2ca ffffff 965340 9c6546 a3754e bd7959
 d3865f c8966b f2ad7d ffcba9 d14b34 e46d3a ef914f ff9554 e0394c cf736d ef9597 4a5270 2d697b 548789 79b8ce 71ddee 8feff1
 b8dce5 f2eaf1 56864c 74a334 a8a129 adbc3a 3b3643 543c52 8f3e56 a5608b d3a2c0 345a52 5f7160 8d977f abc2bc 4e484a 695953
 816855 90775e 8e7c73 b3957f 4a7f4b 7b473c 965746 c69469 141b1b 1e1c26 2c2833 3d3a66 5b5594 7f7cb8 a9a6d8 35549a 4d82cf""")
RAMPS_LAB = {name: to_oklab(ramp) for name, ramp in RAMPS.items()}
PACK_LAB = to_oklab(PACK)


def to_rgb(lab):
    linear = np.clip(((lab @ M2_BACK.T) ** 3) @ M1_BACK.T, 0, 1)
    c = np.where(linear <= 0.0031308, linear * 12.92, 1.055 * linear ** (1 / 2.4) - 0.055)
    return np.clip(np.round(c * 255), 0, 255)


# --- Hintergrund ---------------------------------------------------------------------------
def spread(seed, area):
    """Füllt area von seed aus: ganze Läufe auf einmal, abwechselnd Zeilen und Spalten."""
    reached, before = seed & area, -1
    while reached.sum() != before:
        before = reached.sum()
        for _ in range(2):
            runs = np.cumsum(~area, axis=1) + (np.arange(area.shape[0]) * (area.shape[1] + 1))[:, None]
            hit = np.zeros(runs.max() + 1, bool)
            hit[runs[reached]] = True
            reached = (area & hit[runs]).T
            area = area.T
    return reached


def islands(mask):
    """Zusammenhängende Stücke: je Bildpunkt eine Nummer, 0 ist leer."""
    label = np.where(mask, np.arange(1, mask.size + 1).reshape(mask.shape), 0)
    before = None
    while before is None or (label != before).any():
        before = label.copy()
        for _ in range(2):
            runs = np.cumsum(~mask, axis=1) + (np.arange(mask.shape[0]) * (mask.shape[1] + 1))[:, None]
            low = np.full(runs.max() + 1, mask.size + 1)
            np.minimum.at(low, runs[mask], label[mask])
            label = np.where(mask, low[runs], 0).T
            mask = mask.T
    return label


def is_magenta(a):
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    return (r > 150) & (b > 130) & (g < 110) & (np.abs(r - b) < 110)


def without_glow(a, depth):
    """Nimmt am Umriss den rosa Schimmer weg, den der Hintergrund auf das Ding wirft; depth in Bildpunkten."""
    near = a[..., 3] < 128
    for _ in range(depth):
        near = near | beside(near)
    pink = np.maximum(np.minimum(a[..., 0], a[..., 2]) - np.maximum(a[..., 1], 0.6 * np.abs(a[..., 0] - a[..., 2])), 0) * near
    out = a.copy()
    out[..., 0] -= pink * 0.7
    out[..., 2] -= pink * 0.9
    return out


def light_grey(a):
    return (a[..., :3].mean(-1) > 128) & (a[..., :3].max(-1) - a[..., :3].min(-1) < 26)


def cut_checkerboard(a):
    """Manche Bild-KI malt "durchsichtig" als graues Karomuster. Es wird vom Bildrand her entfernt, der dunkle
    Rand des Dings hält auf. Ringsum eingeschlossene Stücke nur, wenn beide Grautöne des Musters darin liegen -
    oder wenn sie klein sind und genau einen davon haben, wie zwischen einem Schild und seiner Stange."""
    grey = light_grey(a)
    border = np.zeros(grey.shape, bool)
    border[0], border[-1], border[:, 0], border[:, -1] = True, True, True, True
    empty = spread(border, grey)
    light = a[..., :3].mean(-1)
    dark_tone, light_tone = np.percentile(light[empty], (15, 85))
    middle = (dark_tone + light_tone) / 2
    rest = islands(grey & ~empty & (light > dark_tone - 12))
    names, size = np.unique(rest, return_counts=True)
    for name, count in zip(names, size):
        if name == 0 or count < rest.size / 60000:
            continue
        spot = rest == name
        share = (light[spot] > middle).mean()
        own = np.minimum(abs(np.median(light[spot]) - dark_tone), abs(np.median(light[spot]) - light_tone))
        colourless = np.median((a[..., :3].max(-1) - a[..., :3].min(-1))[spot]) < 7      # eine Scheibe ist bläulich
        if 0.25 < share < 0.75 or (count < rest.size / 3000 and own < 7 and colourless):
            empty |= spot
    # Der Saum ist aus Grau und Rand gemischt
    pale = (light > 96) & (a[..., :3].max(-1) - a[..., :3].min(-1) < 40)
    for _ in range(max(1, round(min(grey.shape) / 1000))):
        empty |= beside(empty) & pale
    out = a.copy()
    out[..., 3] = np.where(empty, 0, 255)
    return out


def cut_background(a, glow=1):
    """Ein einfarbiger Hintergrund wird durchsichtig, ein gemaltes Schachbrett auch; ein schon durchsichtiger bleibt."""
    if (a[..., 3] < 20).mean() > 0.02:
        return a
    h, w = a.shape[:2]
    edge = np.concatenate([a[:3].reshape(-1, 4), a[-3:].reshape(-1, 4), a[:, :3].reshape(-1, 4), a[:, -3:].reshape(-1, 4)])
    if is_magenta(edge).mean() > 0.05:
        edge = edge[is_magenta(edge)]      # Dinge dürfen bis an den Bildrand reichen
    back = to_oklab(np.median(edge[:, :3], axis=0)[None])[0]
    lab = to_oklab(a[..., :3])
    away = np.sqrt(((lab - back) ** 2).sum(-1))
    tones = np.percentile(edge[:, :3].mean(-1), (10, 90))
    if light_grey(edge).mean() > 0.9 and 8 < tones[1] - tones[0]:
        return cut_checkerboard(a)
    if np.sqrt(((to_oklab(edge[:, :3]) - back) ** 2).sum(-1)).mean() > 0.08:
        return a   # kein einfarbiger Rand, also ein Bild ohne Hintergrund zum Entfernen
    border = np.zeros((h, w), bool)
    border[0], border[-1], border[:, 0], border[:, -1] = True, True, True, True
    empty = spread(border, away < 0.16)
    # Löcher mitten im Ding - nur bei Magenta: Ein weißer Hintergrund gliche auch einem weißen Tuch
    if np.hypot(back[1], back[2]) > 0.15:
        empty |= away < 0.12
    # Der Saum mischt sich mit dem Hintergrund und fällt weg
    mixed = away < 0.32
    if is_magenta(edge).mean() > 0.5:      # auch dunkles Lila ist Magenta, gemischt mit dem schwarzen Rand
        mixed |= (np.minimum(a[..., 0], a[..., 2]) - a[..., 1] > 45) & (np.abs(a[..., 0] - a[..., 2]) < 60)
    for _ in range(max(1, round(min(h, w) / 500))):
        empty |= beside(empty) & mixed
    out = a.copy()
    out[..., 3] = np.where(empty, 0, 255)
    return without_glow(out, round(min(h, w) / 140 * glow)) if is_magenta(edge).mean() > 0.5 else out


# --- Raster, Ausschnitt, Größe ---------------------------------------------------------------
def whole(lines, size):
    """Lässt am Rand angeschnittene Rasterzellen weg: Dort sitzt nur der Saum zum Hintergrund."""
    if lines[1] - lines[0] < size * 0.5:
        lines = lines[1:]
    return lines[:-1] if lines[-1] - lines[-2] < size * 0.5 else lines


def one_raster(pieces):
    """Je Ding das Raster, in dem die KI gemalt hat. Ein Bogen hat nur eine Pixelgröße: Zeigt sie weniger als
    die Hälfte der Dinge, ist es Zufall - etwa die gleichmäßigen Pfosten eines Zauns."""
    grids = [None if a is None else detect_grid(a) for a in pieces]
    sizes = [grid["px"] for grid in grids if grid]
    if len(sizes) * 2 <= sum(a is not None for a in pieces):
        return [None] * len(pieces)
    usual = np.median(sizes)
    return [grid if grid and abs(grid["px"] - usual) < 0.1 * usual else None for grid in grids]


def known_raster(a, size):
    """Das Raster, wenn die Weite schon feststeht ("raster" im Auftrag): Gesucht wird nur noch, wo es anfängt."""
    across, down = edge_strength(a)
    return {"px": size, "py": size, "fx": phase(across, size), "fy": phase(down, size)}


def one_per_cell(a, grid):
    """Gemalte Pixel, die mehrere Bildpunkte groß sind, werden je ein Bildpunkt."""
    if not grid or grid["px"] < 2:
        return a
    h, w = a.shape[:2]
    bx, by = whole(bounds(w, grid["px"], grid["fx"]), grid["px"]), whole(bounds(h, grid["py"], grid["fy"]), grid["py"])
    cx, cy = ((bx[:-1] + bx[1:]) // 2).clip(0, w - 1), ((by[:-1] + by[1:]) // 2).clip(0, h - 1)
    if grid["px"] < 5:
        return a[np.ix_(cy, cx)]
    # Aus der Mitte jeder Zelle der mittlere Wert von 3 x 3 Bildpunkten: ohne das Rauschen eines JPEG
    around = [a[np.ix_((cy + dy).clip(0, h - 1), (cx + dx).clip(0, w - 1))] for dy in (-1, 0, 1) for dx in (-1, 0, 1)]
    return np.median(np.stack(around), axis=0)


def trim(a):
    ys, xs = np.where(a[..., 3] >= 128)
    return a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def only_thing(piece, single):
    """Das Ding allein, ohne leeren Rand; None, wenn das Feld leer ist."""
    if not (piece[..., 3] >= 128).any():
        return None
    if single:      # nur das größte Stück, ohne Dampf und Funken
        label = islands(piece[..., 3] >= 128)
        count = np.bincount(label.ravel())
        count[0] = 0
        piece = piece.copy()
        piece[label != count.argmax(), 3] = 0
    else:           # Krümel weit weg vom Ding zählen nicht zu seiner Größe
        label = islands(piece[..., 3] >= 128)
        count = np.bincount(label.ravel())
        count[0] = 0
        if (count > 0).sum() > 1:
            piece = piece.copy()
            piece[(count[label] < 0.0006 * count.max()) & (label > 0), 3] = 0
    return trim(piece)


def painted(piece, grid):
    """Je gemaltem Pixel ein Bildpunkt; dazu, ob die KI ein sauberes Raster gemalt hat."""
    if piece is None:
        return None, False
    dots = trim(one_per_cell(piece, grid))
    return dots, dots.shape[1] < 0.6 * piece.shape[1]


def peeled(dots):
    """Ohne den gemalten Rand, wenn er gröber ist als im Spiel ("peel" im Auftrag): draw_outline zieht einen neuen."""
    out = dots.copy()
    mask = np.pad(out[..., 3] >= 128, 1)
    edge = (mask & beside(~mask))[1:-1, 1:-1]
    out[edge & (to_oklab(np.clip(out[..., :3], 0, 255))[..., 0] < 0.42), 3] = 0
    return trim(out)


def enlarge(a, width):
    """Grob gemalt: verdoppeln wie bei den feinen Paketbildern, bis die Breite reicht."""
    mask = a[..., 3] >= 128
    pal = palette(np.clip(a[mask][:, :3], 0, 255), 32)
    out = np.zeros(a.shape, np.uint8)
    out[mask, :3] = pal[nearest(a[mask][:, :3], pal)]
    out[mask, 3] = 255
    while out.shape[1] < width:
        out = scale2x(out)
    return out.astype(float)


def halve(a):
    """Doppelt so fein gemalt: je 2 x 2 Punkte werden einer. Dunkle Linien bleiben Linien, statt grau zu werden."""
    h, w = a.shape[0] // 2 * 2, a.shape[1] // 2 * 2
    four = a[:h, :w].reshape(h // 2, 2, w // 2, 2, 4).transpose(0, 2, 1, 3, 4).reshape(h // 2, w // 2, 4, 4)
    there = four[..., 3] >= 128
    line = there & (four[..., :3].mean(-1) < 34)
    count = line.sum(-1)
    use = np.where((count >= 2)[..., None], line, there & ~line)
    use = np.where(use.any(-1, keepdims=True), use, there).astype(float)
    out = np.zeros((h // 2, w // 2, 4))
    out[..., :3] = (four[..., :3] * use[..., None]).sum(2) / np.maximum(use.sum(-1), 1e-6)[..., None]
    out[count == 1, :3] *= 0.72
    out[..., 3] = np.where(there.sum(-1) >= 2, 255, 0)
    return out


def resize(a, width, height):
    """Mittelt beim Verkleinern über die Fläche, ohne dass Farbe aus leeren Stellen einsickert."""
    alpha = a[..., 3:4] / 255
    way = Image.Resampling.BOX if width <= a.shape[1] else Image.Resampling.BILINEAR
    layers = np.dstack([a[..., :3] * alpha, alpha * 255])

    def scaled(layer):
        return np.asarray(Image.fromarray(layer.astype(np.float32), "F").resize((width, height), way))
    small = np.dstack([scaled(layers[..., i]) for i in range(4)])
    cover = np.maximum(small[..., 3] / 255, 1e-3)
    small[..., :3] /= cover[..., None]
    if a.shape[1] > width * 2.5:
        # Dunkle Fugen und Linien gehen beim Mitteln verloren: Wo es darin Kontrast gab, etwas dunkler
        grey = a[..., :3].mean(-1)
        mean = scaled(grey * alpha[..., 0]) / cover
        spreading = np.sqrt(np.maximum(scaled(grey ** 2 * alpha[..., 0]) / cover - mean ** 2, 0))
        small[..., :3] *= np.clip(1 - 0.3 * spreading / np.maximum(mean, 20), 0.5, 1)[..., None]
    return small


# --- Farben ----------------------------------------------------------------------------------
def shifted(field, dy, dx):
    h, w = field.shape[:2]
    y, x = np.arange(h).clip(0, h - 1) + dy, np.arange(w) + dx
    return field[np.ix_(y.clip(0, h - 1), x.clip(0, w - 1))]


def smooth(lab, mask, radius, sigma, turns=2):
    """Beruhigt Flächen und lässt Kanten stehen."""
    for _ in range(turns):
        total, weight = np.zeros_like(lab), np.zeros(mask.shape)
        for dy in range(-radius, radius + 1):
            for dx in range(-radius, radius + 1):
                other, there = shifted(lab, dy, dx), shifted(mask, dy, dx)
                w = np.exp(-((other - lab) ** 2).sum(-1) / (2 * sigma ** 2)) * there
                total += other * w[..., None]
                weight += w
        lab = np.where(mask[..., None], total / np.maximum(weight, 1e-6)[..., None], lab)
    return lab


def ease(x, low, high):
    t = np.clip((x - low) / (high - low), 0, 1)
    return t * t * (3 - 2 * t)


def sharpen(lab, mask, amount):
    """Holt nach dem Verkleinern die Zeichnung zurück."""
    around = sum(shifted(lab * mask[..., None], y, x) for y in (-1, 0, 1) for x in (-1, 0, 1))
    count = sum(shifted(mask, y, x) for y in (-1, 0, 1) for x in (-1, 0, 1))
    return np.where(mask[..., None], lab + (lab - around / np.maximum(count, 1)[..., None]) * amount, lab)


def recolor(lab, mask, nature):
    """Rückt die Farben an die des Pakets. nature: Laub, Holz und Stein folgen dabei festen Verläufen."""
    light, chroma = lab[..., 0], np.hypot(lab[..., 1], lab[..., 2])
    if not nature:
        near = PACK_LAB[(((lab[..., None, :] - PACK_LAB) * (0.8, 1.4, 1.4)) ** 2).sum(-1).argmin(-1)]
        return np.where(mask[..., None], lab + (near - lab) * 0.4, lab)
    hue = np.degrees(np.arctan2(lab[..., 2], lab[..., 1])) % 360
    low, high = np.percentile(light[mask], (3, 97))
    # Schatten aufhellen und den Umfang der Helligkeit angleichen: Im Paket ist nur der Rand fast schwarz.
    to_low, to_high = np.clip(low, 0.38, 0.55), np.clip(high, min(0.78, high + 0.1), 0.94)
    curve = to_low + (light - low) / max(high - low, 0.05) * (to_high - to_low)
    tint = chroma / np.maximum(light, 0.12)     # auch ein sehr dunkles Braun ist noch braun
    black = (1 - ease(light, 0.24, 0.36)) * (1 - ease(tint, 0.07, 0.14)) * mask
    hole = islands(black > 0.5)
    if np.bincount(hole.ravel())[1:].max(initial=0) < 0.08 * mask.sum():
        black = 0       # nur eine große schwarze Öffnung bleibt schwarz, etwa in einer Höhle
    light = light + (np.clip(curve, 0.3, 0.97) - light) * 0.85 * (1 - black)
    green = ease(hue, 100, 114) * (1 - ease(hue, 185, 215)) * ease(tint, 0.03, 0.075)
    brown = ease(hue, 34, 48) * (1 - ease(hue, 94, 108)) * ease(tint, 0.03, 0.07) * (1 - ease(chroma, 0.10, 0.14))
    grey = 1 - ease(tint, 0.028, 0.065)
    kinds = {"leaf": green, "wood": brown, "stone": grey}
    count = sum(shifted(mask, y, x) for y in (-1, 0, 1) for x in (-1, 0, 1))
    kinds = {k: sum(shifted(v * mask, y, x) for y in (-1, 0, 1) for x in (-1, 0, 1)) / np.maximum(count, 1) for k, v in kinds.items()}
    out = np.dstack([light, lab[..., 1], lab[..., 2]])
    target, used = np.zeros_like(out), np.zeros(mask.shape)
    for name, weight in kinds.items():
        ramp = RAMPS_LAB[name]
        follow = np.dstack([light, np.interp(light, ramp[:, 0], ramp[:, 1]), np.interp(light, ramp[:, 0], ramp[:, 2])])
        target += follow * weight[..., None]
        used += weight
    rest = np.clip(1 - used, 0, 1)
    near = PACK_LAB[(((out[..., None, :] - PACK_LAB) * (0.6, 1.4, 1.4)) ** 2).sum(-1).argmin(-1)]
    target = (target + near * rest[..., None]) / np.maximum(used + rest, 1e-6)[..., None]
    return np.where(mask[..., None], out + (target - out) * 0.7, lab)


def palette(rgb, tones):
    """Wenige Farben fürs ganze Bild; auch ein kleiner, kräftiger Fleck behält seine eigene."""
    lab = to_oklab(rgb)
    _, group, count = np.unique(np.round(lab / 0.03).astype(int), axis=0, return_inverse=True, return_counts=True)
    share = 1 / np.sqrt(count[group.ravel()])      # große Flächen zählen weniger, als sie groß sind
    pick = np.random.default_rng(1).choice(len(rgb), min(len(rgb), 6000), p=share / share.sum())
    return image_palette(rgb[pick], tones)


def merge_specks(index, mask, smallest, pal, bold=0.16, alone=2):
    """Flecken unter smallest Bildpunkten nehmen die häufigste Farbe ringsum an.
    Hebt sich einer mindestens um bold ab und hat alone Bildpunkte, ist er gewollt und bleibt."""
    tone = to_oklab(pal)
    for _ in range(4):
        changed = False
        for color in np.unique(index[mask]):
            label = islands((index == color) & mask)
            count = np.bincount(label.ravel())
            for i in np.where((count > 0) & (count < smallest))[0]:
                if i == 0:
                    continue
                spot = label == i
                around = index[beside(spot) & ~spot & mask]
                if len(around):
                    values, n = np.unique(around, return_counts=True)
                    most = values[n.argmax()]
                    if count[i] >= alone and np.linalg.norm(tone[most] - tone[color]) > bold:
                        continue
                    index[spot] = most
                    changed = True
        if not changed:
            break
    return index


# --- Alles zusammen ----------------------------------------------------------------------------
def fit(a, width, height, tones=None, outline="auto", nature=False, raster=False, cozy=False):
    """a: ein Ding aus painted(). Ergebnis: width x height Bildpunkte, 2 Bildpunkte sind 1 Pixel der Welt.
    cozy: Die Farben des Bilds bleiben, mit vielen Tönen; sonst rücken sie an die des Pakets."""
    if cozy and raster and a.shape[1] // 2 == width and a.shape[0] // 2 == height:
        a = halve(a)
    exact = raster and a.shape[:2] == (height, width)      # die KI hat schon in Spielgröße gemalt
    shrink = a.shape[1] / width
    if raster and shrink < 0.95:
        a = enlarge(a, width)
    if not exact:
        a = resize(a, width, height)
    mask = a[..., 3] >= 118
    label = islands(mask)
    count = np.bincount(label.ravel())
    count[0] = 0
    mask &= count[label] >= max(3, 0.004 * mask.sum())
    lab = to_oklab(np.clip(a[..., :3], 0, 255))
    if shrink > 1.5:
        lab = sharpen(lab, mask, (0.35 if raster else 0.7) * (0.8 if cozy else 1))
    if exact:
        lab = smooth(lab, mask, 1, 0.012, 1)      # nur das Rauschen
    elif cozy:
        lab = smooth(lab, mask, 1, 0.018, 1)
    elif nature:      # Laub und Stein sind bei einer Bild-KI voller Pünktchen
        lab = smooth(lab, mask, 1 if min(width, height) < 50 else 2, 0.035, 1)
    else:
        lab = smooth(lab, mask, 1, 0.028, 1)
    if not cozy:
        lab = recolor(lab, mask, nature)
    rgb = to_rgb(lab)
    size = np.sqrt(mask.sum())
    if tones is None and cozy:
        tones = np.clip(18 + size / 3, 20, 64)
    elif tones is None:
        tones = np.clip(4 + size / 9, 5, 14) if nature else np.clip(12 + size / 4, 16, 48) if exact else np.clip(9 + size / 5, 9, 36)
    pal = image_palette(rgb[mask], int(tones)) if nature and not cozy else palette(rgb[mask], int(tones))
    index = nearest(rgb, pal)
    index = merge_specks(index, mask, 2, pal, 0.07 if exact else 0.1, 1) if exact or cozy else merge_specks(index, mask, 3, pal)
    out = np.zeros((height, width, 4), np.uint8)
    out[mask, :3] = pal[index[mask]]
    out[mask, 3] = 255
    return draw_outline(out, outline, INK if cozy else LINE)


def without_pink(sprite):
    """Kleine Löcher im Ding, etwa zwischen Blättern oder Speichen, malt die KI manchmal rosa statt magenta.
    Sie nehmen den Ton ihrer Umgebung an. Nur auf Wunsch ("no_pink"): Rosa Blüten sähen genauso aus."""
    out = sprite.astype(float)
    r, g, b = out[..., 0], out[..., 1], out[..., 2]
    pink = (out[..., 3] > 0) & (np.minimum(r, b) - g > 28) & (np.abs(r - b) < 75)
    while pink.any():
        known = (out[..., 3] > 0) & ~pink
        count = sum(shifted(known, y, x) for y in (-1, 0, 1) for x in (-1, 0, 1))
        total = sum(shifted(out[..., :3] * known[..., None], y, x) for y in (-1, 0, 1) for x in (-1, 0, 1))
        ready = pink & (count > 0)
        if not ready.any():
            break
        out[ready, :3] = total[ready] / count[ready][:, None]
        pink &= ~ready
    return out.astype(np.uint8)


def draw_outline(out, way, ink=LINE):
    """way: "in" dunkler Rand, "soft" dunklerer Ton, "none" keiner, "auto" nach der Dicke der Form,
    "ropes" dunkler Rand, nur dünne Seile behalten ihre Farbe."""
    if way == "none":
        return out
    mask = out[..., 3] > 0
    edge = mask & beside(np.pad(~mask, 1, constant_values=True))[1:-1, 1:-1]
    inside = mask & ~edge
    if way == "auto":
        way = "in" if inside.sum() >= 0.5 * mask.sum() else "soft"
    thin = edge & ~beside(inside)       # Striche ohne Fläche dahinter
    ropes = out[thin, :3].copy() if way == "ropes" else None
    if way in ("in", "ropes"):
        drawn = (to_oklab(out[edge, :3])[:, 0] < 0.4).mean() > 0.5      # die KI hat schon einen Rand gemalt
        second = inside & beside(edge) & (not drawn)
        out[second, :3] = np.round(out[second, :3] * 0.66 + ink * 0.34)
        out[edge, :3] = ink
        if ropes is not None:
            out[thin, :3] = ropes
    else:   # dünne Halme: Der Rand ist nur ein dunklerer Ton, sonst bliebe nichts übrig
        lab = to_oklab(out[edge, :3])
        lab[:, 0] = np.minimum(lab[:, 0], 0.42)
        out[edge, :3] = to_rgb(lab)
    return out


# --- Bogen zerlegen ------------------------------------------------------------------------------
def split(a, fields):
    """Schneidet jedes Ding ganz aus: Ein zusammenhängendes Stück gehört in das Feld, in dem das meiste liegt."""
    h, w = a.shape[:2]
    if len(fields) == 1:
        return [a]
    f = max(1, round(max(h, w) / 384))
    solid = a[..., 3] >= 128
    rough = np.pad(solid, ((0, -h % f), (0, -w % f))).reshape((h + -h % f) // f, f, -1, f).any((1, 3))
    label = islands(rough)
    names, label = np.unique(label, return_inverse=True)
    label = label.reshape(rough.shape)
    votes = np.zeros((len(fields), len(names)))
    for i, (x0, y0, x1, y1) in enumerate(fields):
        ys, xs = slice(round(y0 * h / f), round(y1 * h / f)), slice(round(x0 * w / f), round(x1 * w / f))
        votes[i] = np.bincount(label[ys, xs].ravel(), minlength=len(names))
    size = np.bincount(label.ravel(), minlength=len(names))
    owner = votes.argmax(0)
    owner[(names == 0) | (size < max(2, rough.size * 0.00008))] = -1
    owner_of = np.repeat(np.repeat(owner[label], f, 0), f, 1)[:h, :w]
    out = []
    for i in range(len(fields)):
        piece = a.copy()
        piece[~(solid & (owner_of == i)), 3] = 0
        out.append(piece)
    return out


def field_of(a, field):
    h, w = a.shape[:2]
    x0, y0, x1, y1 = field
    return a[round(y0 * h):round(y1 * h), round(x0 * w):round(x1 * w)]


# --- Flächen ---------------------------------------------------------------------------------------
def texture(a, size, sky=False):
    """Eine Bodenfläche: ohne Rand, wenige Töne, setzt sich an allen vier Seiten fort. sky: Sterne bleiben stehen."""
    empty = is_magenta(a)
    rows, cols = np.where((~empty).mean(1) > 0.6)[0], np.where((~empty).mean(0) > 0.6)[0]
    a = a[rows.min():rows.max() + 1, cols.min():cols.max() + 1, :]
    inset = max(2, min(a.shape[:2]) // 40)
    a = a[inset:-inset, inset:-inset].copy()
    a[..., 3] = 255
    lap = size // 8
    big = resize(a, size + lap, size + lap)[..., :3]
    # Die Ränder überlappen; wo die eine Seite aufhört und die andere beginnt, folgt einer Zackenlinie
    rng = np.random.default_rng(1)
    for _ in range(2):
        jag = np.clip(np.cumsum(rng.integers(-1, 2, size + lap)), 1 - lap // 2, lap // 2 - 1) + lap // 2
        take = np.arange(lap)[None] >= jag[:, None]
        if sky:      # Wolken haben keine Kante: gepunktet überblenden
            dots = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16
            take = np.arange(lap)[None] / lap > np.tile(dots, (size, size))[:size + lap, :lap]
        big[:, :lap] = np.where(take[..., None], big[:, :lap], big[:, size:size + lap])
        big = big.transpose(1, 0, 2)
    big = big[:size, :size]
    if sky:
        rgb = np.clip(big, 0, 255)
        pal = palette(rgb.reshape(-1, 3), 24)
        return np.dstack([pal[nearest(rgb, pal)], np.full((size, size), 255, np.uint8)]).astype(np.uint8)
    mask = np.ones((size, size), bool)
    lab = recolor(smooth(to_oklab(np.clip(big, 0, 255)), mask, 1, 0.03, 1), mask, False)
    middle = np.median(lab.reshape(-1, 3), axis=0)
    lab = middle + (lab - middle) * 0.75      # ruhig bleiben: Figuren müssen sich abheben
    rgb = to_rgb(lab)
    pal = image_palette(rgb.reshape(-1, 3), 5)
    index = merge_specks(nearest(rgb, pal), mask, 3, pal)
    return np.dstack([pal[index], np.full((size, size), 255, np.uint8)]).astype(np.uint8)


# --- Aufträge ----------------------------------------------------------------------------------------
def place(sheet, part, sprite, frame, middle, alone):
    """Setzt ein fertiges Bild an seinen Platz: unten auf dem Boden, waagerecht in der Mitte."""
    zoom = part.get("zoom", 1)
    x, y, w, h = part["box"]
    fx = fy = 0
    if frame:
        fw, fh, fx, fy = frame[0], frame[1], frame[0] * frame[2], frame[1] * frame[3]
        sheet[fy:fy + fh, fx:fx + fw] = 0
    elif alone:
        sheet[:] = 0
    else:
        sheet[y:y + h, x:x + w] = 0
    sprite = np.repeat(np.repeat(sprite, zoom, 0), zoom, 1)
    sh, sw = sprite.shape[:2]
    fw, fh = (frame or part["canvas"])[:2]
    left = fx + int(np.clip(x + (w - sw) // 2, 0, max(0, fw - sw)))
    top = fy + int(np.clip(y + (h - sh) // 2 if middle else y + h - sh, 0, max(0, fh - sh)))
    spot = sheet[top:top + sh, left:left + sw]
    spot[sprite[..., 3] > 0] = sprite[sprite[..., 3] > 0]


def scale_for(shape, box, zoom, room=None, stretch=0.12, cozy=False, free=False):
    """Größe im Feld box; weicht das Seitenverhältnis kaum ab, füllt das Ding sein Feld ganz.
    room: so viel Platz ist im ganzen Bild. Hat die KI schon fast in Spielgröße gemalt, bleibt jeder ihrer Pixel.
    cozy: auch bei doppelt so feinen Bildern, dann werden je 2 x 2 einer. free: ein neues Bild ohne festen Platz,
    es darf ein Viertel größer oder kleiner sein als gedacht - Hauptsache, die Pixel bleiben scharf."""
    h, w = shape
    bw, bh = box[2] // zoom, box[3] // zoom
    k = min(bw / w, bh / h)
    if cozy and room:
        for step in (1, 2):
            sw, sh = w // step, h // step
            fits = free or (sw <= room[0] // zoom and sh <= room[1] // zoom)
            if fits and (0.75 if free else 0.9) <= k * step <= (1.34 if free else 1.15):
                return sw, sh
    if room and 0.92 <= k <= 1.12 and w <= room[0] // zoom and h <= room[1] // zoom:
        return w, h
    nw, nh = w * k, h * k
    if nw >= bw * (1 - stretch) and nh >= bh * (1 - stretch):
        nw, nh = bw, bh
    return max(2, round(nw)), max(2, round(nh))


def glow_sheet(sheet, spots=None, darkest=0.5):
    """Das Nachtblatt eines Hauses: nur die hellblauen Scheiben und Lampengläser, warm von oben nach unten.
    spots: Felder (Anteile am fertigen Bild), in denen die Scheiben liegen - nötig, wenn auch Türen, Läden oder
    Stoffe blau sind. Dort zählen auch dunklere und graue Stellen des Glases, bis zur Helligkeit darkest."""
    lab = to_oklab(sheet[..., :3].astype(float))
    hue = np.degrees(np.arctan2(lab[..., 2], lab[..., 1])) % 360
    blue = (hue > 200) & (hue < 262)
    pane = (sheet[..., 3] > 0) & (lab[..., 0] > 0.62) & (np.hypot(lab[..., 1], lab[..., 2]) > 0.03) & blue
    if spots:
        high, wide = sheet.shape[:2]
        field = np.zeros(pane.shape, bool)
        for x0, y0, x1, y1 in spots:
            field[round(y0 * high):round(y1 * high), round(x0 * wide):round(x1 * wide)] = True
        pane = field & (sheet[..., 3] > 0) & (lab[..., 0] > darkest) & (np.hypot(lab[..., 1], lab[..., 2]) > 0.012) & (hue > 175) & (hue < 290)
    label = islands(pane)
    out = np.zeros_like(sheet)
    for name in np.unique(label[pane]):
        ys, xs = np.where(label == name)
        if len(ys) < 3:
            continue
        down = (ys - ys.min()) / max(1, ys.max() - ys.min())
        out[ys, xs, :3] = np.round(np.stack([np.interp(down, (0, 0.5, 1), GLOW[:, i]) for i in range(3)], 1))
        out[ys, xs, 3] = 255
    return out


def ember_sheet(sheet, spots):
    """Glut für Ofen und Esse: In jedem Feld aus spots (Anteile am fertigen Bild) wird das größte dunkle Loch
    unten zu Glut. Oben bleibt es dunkel, damit es ein Loch bleibt."""
    high, wide = sheet.shape[:2]
    out = np.zeros_like(sheet)
    dark = (sheet[..., 3] > 0) & (to_oklab(sheet[..., :3].astype(float))[..., 0] < 0.36)
    for x0, y0, x1, y1 in spots:
        field = np.zeros(dark.shape, bool)
        field[round(y0 * high):round(y1 * high), round(x0 * wide):round(x1 * wide)] = True
        label = islands(dark & field)
        count = np.bincount(label.ravel())
        count[0] = 0
        ys, xs = np.where(label == count.argmax())
        inside = ~beside(~(label == count.argmax()))[ys, xs]      # der dunkle Rand bleibt stehen
        down = (ys - ys.min()) / max(1, ys.max() - ys.min())
        lit = inside & (down > 0.38 + 0.07 * np.sin(xs * 1.7) + 0.04 * np.cos(xs * 3.1))
        step = np.clip(((down - 0.38) / 0.62 * 4).astype(int), 0, 3)
        out[ys[lit], xs[lit], :3] = EMBERS[step[lit]]
        out[ys[lit], xs[lit], 3] = 255
    return out


def common_scale(parts, pieces):
    """Alle Haltungen eines Tiers bekommen denselben Maßstab; Bildpunkte im Spiel je Bildpunkt der KI."""
    used = [piece.shape for part, piece in zip(parts, pieces) if piece is not None and part.get("file")]
    if not used:
        return None
    box = next(part["box"] for part in parts if part.get("file"))
    return min(box[2] / max(s[1] for s in used), box[3] / max(s[0] for s in used))


def run(name, job, source, probe, base=None):
    """base: Auftrag und Bild, von dem dieses hier nur eine Änderung ist ("like") - es behält dessen Maßstab."""
    parts, cozy = job["parts"], job.get("cozy", False)
    raw = np.asarray(Image.open(source).convert("RGBA"), float)
    plain = any(p.get("tex") or p.get("full") for p in parts)
    sheets, common = {}, None
    if plain:
        things = [(field_of(raw, part["field"]), False) for part in parts]
    else:
        pieces = split(cut_background(raw, job.get("glow", 1)), [part["field"] for part in parts])
        pieces = [only_thing(piece, part.get("single")) for part, piece in zip(parts, pieces)]
        grids = one_raster(pieces)
        for i, part in enumerate(parts):      # am Bild gemessen, wo die Suche nichts findet oder ein Ding gröber gemalt ist
            size = part.get("raster", job.get("raster"))
            if size and pieces[i] is not None:
                grids[i] = known_raster(pieces[i], size)
        things = [painted(piece, grid) for piece, grid in zip(pieces, grids)]
    if job.get("same"):
        common = common_scale(parts, pieces)
        if base:
            first = np.asarray(Image.open(base[1]).convert("RGBA"), float)
            before = split(cut_background(first, base[0].get("glow", 1)), [part["field"] for part in base[0]["parts"]])
            common = common_scale(base[0]["parts"], [only_thing(piece, False) for piece in before]) * first.shape[1] / raw.shape[1]
        dot = next((grid["px"] for grid in grids if grid), None)
        for step in (1, 0.5):       # fast genau ein gemalter Pixel je Bildpunkt oder zwei: Dann ganz genau
            if cozy and dot and common and abs(common * dot / step - 1) < 0.08:
                common = step / dot
    for number, (part, (piece, raster)) in enumerate(zip(parts, things), 1):
        if not part.get("file"):
            continue        # eine Zugabe der KI, die das Spiel nicht braucht
        if piece is None:
            print("  Feld %d ist leer, %s bleibt wie bisher" % (number, part["file"]))
            continue
        path = part["file"]
        if part.get("peel"):
            piece = peeled(piece)
        if "canvas" not in part:      # neues Bild: so groß wie das Ding selbst
            if part.get("half"):      # genau zwei gemalte Pixel je Bildpunkt
                w, h = piece.shape[1] // 2, piece.shape[0] // 2
            elif part.get("wide"):      # im Spiel erprobte Breite; ein neu gemaltes Bild wird wieder so groß
                w, h = part["wide"], max(2, round(piece.shape[0] * part["wide"] / piece.shape[1]))
            else:
                w, h = scale_for(piece.shape[:2], part["box"], 1, part["box"][2:] if raster else None, cozy=cozy, free=True)
            sprite = fit(piece, w, h, outline=part.get("outline", "auto"), raster=raster, cozy=cozy)
            if part.get("no_pink"):
                sprite = without_pink(sprite)
            if part.get("edges") == "x":
                open_sides(sprite)
            save(sprite, path, probe)
            save_glow(sprite, part, path, probe)
            continue
        if path not in sheets:
            width, height = part["canvas"]
            old = np.asarray(Image.open(path).convert("RGBA")).copy() if os.path.exists(path) else None
            sheets[path] = old if old is not None and old.shape[:2] == (height, width) else np.zeros((height, width, 4), np.uint8)
        sheet = sheets[path]
        if part.get("tex"):
            sheet[:] = texture(piece, part["tex"], job.get("sky", False))
            continue
        zoom = part.get("zoom", 1)
        if part.get("full"):
            alone = piece if len(parts) == 1 else inside_bars(piece)
            sheet[:] = picture(middle_cut(alone, part["canvas"]), job.get("scene", False))
            continue
        frame = part.get("frame")
        room = (frame or part["canvas"])[:2] if raster and not part.get("fill") else None
        whole = pieces[number - 1].shape if common else None
        w, h = (max(2, round(whole[1] * common)), max(2, round(whole[0] * common))) if common else scale_for(piece.shape[:2], part["box"], zoom, room, cozy=cozy)
        alone = sum(other.get("file") == path for other in parts) == 1
        middle = part.get("icon", False)
        sprite = fit(piece, w, h, outline=part.get("outline", "auto"), nature=path.startswith("assets/nature/"), raster=raster, cozy=cozy)
        if part.get("edges") == "x":
            open_sides(sprite)
        place(sheet, part, sprite, frame, middle, alone)
        for spot in [part["mirror"]] if part.get("mirror") else part.get("mirrors", []):
            place(sheet, part, sprite[:, ::-1], frame[:2] + spot, middle, alone)
        for copy in part.get("copies", []):
            flat = sprite
            if copy == part.get("squash"):        # ausgeatmet: ein paar Zeilen niedriger
                rows = np.linspace(0, h - 1, h - max(1, h // 16)).round().astype(int)
                flat = sprite[rows]
            place(sheet, part, flat, frame[:2] + copy, middle, alone)
        if part.get("icon"):
            save_small_icon(piece, raster, path, probe, cozy)
    for path, sheet in sheets.items():
        save(sheet, path, probe)
        save_glow(sheet, next(part for part in parts if part.get("file") == path), path, probe)


def open_sides(sprite):
    """Links und rechts geht es im nächsten Stück weiter ("edges"): Dort ist kein Rand."""
    sprite[:, :2], sprite[:, -2:] = sprite[:, 2:3], sprite[:, -3:-2]


def save_glow(sheet, part, path, probe):
    if part.get("panes"):
        glow = glow_sheet(sheet, part["panes"] if part["panes"] is not True else None, part.get("darkest_pane", 0.5))
        if glow[..., 3].any():
            save(glow, path[:-4] + "_glow.png", probe)
        else:
            print("  keine hellblauen Scheiben gefunden, %s leuchtet nachts nicht von selbst" % path)
    if part.get("embers"):
        save(ember_sheet(sheet, part["embers"]), path[:-4] + "_embers.png", probe)


def inside_bars(a):
    """Porträts auf einem gemeinsamen Bogen trennen Stege aus Magenta: Nur das Bild dazwischen zählt."""
    filled = ~is_magenta(a)
    rows, cols = filled.mean(1), filled.mean(0)
    ys, xs = np.where(rows > rows.max() * 0.7)[0], np.where(cols > cols.max() * 0.7)[0]
    seam = 1 + min(len(ys), len(xs)) // 100       # der Saum mischt sich mit dem Steg
    return a[ys.min() + seam:ys.max() + 1 - seam, xs.min() + seam:xs.max() + 1 - seam]


def middle_cut(a, canvas):
    """Schneidet auf das Seitenverhältnis des Spiels zu, statt zu verzerren."""
    h, w = a.shape[:2]
    wide, tall = min(w, round(h * canvas[0] / canvas[1])), min(h, round(w * canvas[1] / canvas[0]))
    top, left = (h - tall) // 2, (w - wide) // 2
    small = resize(a[top:top + tall, left:left + wide], canvas[0], canvas[1])
    small[..., 3] = 255
    return small


def picture(a, scene):
    """Ein Bild ohne Hintergrund zum Entfernen: Porträt, Titelbild, Programm-Symbol."""
    mask = np.ones(a.shape[:2], bool)
    lab = smooth(to_oklab(np.clip(a[..., :3], 0, 255)), mask, 1, 0.03, 1)
    rgb = to_rgb(lab)
    pal = image_palette(rgb.reshape(-1, 3), 48 if scene else 14)
    return np.dstack([pal[nearest(rgb, pal)], np.full(mask.shape, 255, np.uint8)]).astype(np.uint8)


def save_small_icon(piece, raster, path, probe, cozy=False):
    """Gegenstände haben neben dem feinen Bild mit 32 x 32 ein kleines mit 16 x 16 fürs Inventar."""
    small = path.replace("_fine.png", ".png")
    if small == path:
        return
    w, h = scale_for(piece.shape[:2], [0, 0, 14, 14], 1)
    icon = np.zeros((16, 16, 4), np.uint8)
    sprite = fit(piece, w, h, tones=12 if cozy else 9, raster=raster, cozy=cozy)
    top, left = (16 - sprite.shape[0]) // 2, (16 - sprite.shape[1]) // 2
    icon[top:top + sprite.shape[0], left:left + sprite.shape[1]] = sprite
    save(icon, small, probe)


def save(pixels, path, probe):
    target = os.path.join(FOLDER, "probe", os.path.basename(path)) if probe else path
    os.makedirs(os.path.dirname(target), exist_ok=True)
    new = not os.path.exists(path)
    Image.fromarray(pixels).save(target)
    print("  %s  %d x %d%s" % (target, pixels.shape[1], pixels.shape[0], "  (neu, muss noch eingebaut werden)" if new else ""))


FOLDER = "ai_art"
SOURCES = (FOLDER, "assets/art_new", "assets/assets_new")      # hier liegen die Bilder aus der Bild-KI
PICTURES = (".png", ".jpg", ".jpeg", ".webp")


def every_file():
    """Ordner und Name aller Dateien; unter assets/ zählen auch Unterordner, etwa assets/art_new/industrial/."""
    for source in SOURCES:
        for folder, inside, files in os.walk(source):
            inside.sort()
            if source == FOLDER:
                inside.clear()
            for file in sorted(files):
                yield folder, file


def pictures(jobs):
    """Findet zu jedem Auftrag sein Bild; also_named nennt andere Namen, unter denen es auch kommt."""
    names = {other.lower(): name for name, job in jobs.items() for other in [name] + job.get("also_named", [])}
    found = {}
    for folder, file in every_file():
        name, ending = os.path.splitext(file)
        name = name.strip()      # ein Leerzeichen vor dem Namen stört nicht
        if ending.lower() not in PICTURES or name.lower().startswith(("style", "stil")):
            continue
        if name.lower() in names:
            job, path = names[name.lower()], os.path.join(folder, file)
            if job in found:  # etwa inn.png und inn.jpeg: Das jüngere Bild gilt.
                path = max(found[job], path, key=os.path.getmtime)
                print("%s: zwei Bilder da, genommen wird das neuere, %s." % (job, os.path.basename(path)))
            found[job] = path
        else:
            print("%s: zu diesem Namen gibt es keinen Auftrag. Er muss heißen wie auf der Karte, zum Beispiel cave_mouth.png." % file)
    return found


def main():
    table = os.path.join(FOLDER, "jobs.json")
    if not os.path.exists(table):
        sys.exit("Bitte im Projektordner starten - dort, wo ai_art/ und assets/ liegen.")
    with open(table, encoding="utf-8") as file:
        jobs = json.load(file)
    probe = "--probe" in sys.argv
    wanted = [arg for arg in sys.argv[1:] if not arg.startswith("--")]
    unknown = [name for name in wanted if name not in jobs]
    if unknown:
        sys.exit("Kein Auftrag mit diesem Namen: " + ", ".join(unknown))
    found = pictures(jobs)
    if not found:
        print("Noch kein Bild da. Es gehört nach assets/art_new/ und heißt wie sein Auftrag, zum Beispiel cave_mouth.png.")
    for name in wanted or found:
        if name not in found:
            print("%s: kein Bild da" % name)
            continue
        print("%s - %s" % (name, jobs[name]["title"]))
        like = jobs[name].get("like")
        run(name, jobs[name], found[name], probe, (jobs[like], found[like]) if like in found else None)


if __name__ == "__main__":
    main()
