# fit_images.py - macht Bilder aus einer Bild-KI passend zum Spiel.
#
# Eine Bild-KI trifft den Stil, aber selten das Pixelraster: Jedes Bild hat andere "Pixel", weiche
# Kanten und Tausende Farbtöne. Das Skript bringt alle auf dasselbe Maß:
#   1. Hintergrund weg - Magenta oder schon durchsichtig.
#   2. Ein Bogen wird in seine Dinge zerlegt; was über sein Feld ragt, bleibt ganz.
#   3. Jedes Ding bekommt genau die Größe und den Platz, die sein Bild im Spiel hat:
#      2 Bildpunkte sind 1 Pixel der Welt, wie bei den feinen Paketbildern. Hat die KI schon fast
#      in dieser Größe gemalt, bleibt jeder ihrer Pixel stehen.
#   4. Farben: Laub, Holz und Stein folgen den Verläufen des Pakets, der Rest rückt an die
#      nächste Paketfarbe. Wenige Töne, keine einzelnen Pünktchen.
#   5. Dunkler Rand wie im Paket, bei dünnen Halmen nur ein dunklerer Ton.
#
# Die Bilder liegen in assets/art_new/ und heißen wie ihr Auftrag. Welcher Auftrag was enthält und
# wohin es gehört, steht in ai_art/jobs.json. Prompts und Ablauf: ai_art/LIESMICH.md.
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

from clean_pixel_art import bounds, detect_grid, image_palette, nearest, to_oklab
from refine_sprites import M1_BACK, M2_BACK, beside, scale2x


def colors(text):
    return np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in text.split()], float)


LINE = colors("141b1b")[0]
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


def cut_background(a, glow=1):
    """Ein einfarbiger Hintergrund wird durchsichtig; ein schon durchsichtiger bleibt."""
    if (a[..., 3] < 20).mean() > 0.02:
        return a
    h, w = a.shape[:2]
    edge = np.concatenate([a[:3].reshape(-1, 4), a[-3:].reshape(-1, 4), a[:, :3].reshape(-1, 4), a[:, -3:].reshape(-1, 4)])
    if is_magenta(edge).mean() > 0.05:
        edge = edge[is_magenta(edge)]      # Dinge dürfen bis an den Bildrand reichen
    back = to_oklab(np.median(edge[:, :3], axis=0)[None])[0]
    lab = to_oklab(a[..., :3])
    away = np.sqrt(((lab - back) ** 2).sum(-1))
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


def one_per_cell(a):
    """Gemalte Pixel, die mehrere Bildpunkte groß sind, werden je ein Bildpunkt."""
    grid = detect_grid(a)
    if not grid or grid["px"] < 2:
        return a
    h, w = a.shape[:2]
    bx, by = whole(bounds(w, grid["px"], grid["fx"]), grid["px"]), whole(bounds(h, grid["py"], grid["fy"]), grid["py"])
    cx, cy = ((bx[:-1] + bx[1:]) // 2).clip(0, w - 1), ((by[:-1] + by[1:]) // 2).clip(0, h - 1)
    return a[np.ix_(cy, cx)]


def trim(a):
    ys, xs = np.where(a[..., 3] >= 128)
    return a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def painted(piece, single):
    """Das Ding allein, je gemaltem Pixel ein Bildpunkt; dazu, ob die KI ein sauberes Raster gemalt hat."""
    if single:      # nur das größte Stück, ohne Dampf und Funken
        label = islands(piece[..., 3] >= 128)
        count = np.bincount(label.ravel())
        count[0] = 0
        piece = piece.copy()
        piece[label != count.argmax(), 3] = 0
    piece = trim(piece)
    dots = trim(one_per_cell(piece))
    return dots, dots.shape[1] < 0.6 * piece.shape[1]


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
def fit(a, width, height, tones=None, outline="auto", nature=False, raster=False):
    """a: ein Ding aus painted(). Ergebnis: width x height Bildpunkte, 2 Bildpunkte sind 1 Pixel der Welt."""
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
        lab = sharpen(lab, mask, 0.35 if raster else 0.7)
    if exact:
        lab = smooth(lab, mask, 1, 0.012, 1)      # nur das Rauschen
    elif nature:      # Laub und Stein sind bei einer Bild-KI voller Pünktchen
        lab = smooth(lab, mask, 1 if min(width, height) < 50 else 2, 0.035, 1)
    else:
        lab = smooth(lab, mask, 1, 0.028, 1)
    lab = recolor(lab, mask, nature)
    rgb = to_rgb(lab)
    size = np.sqrt(mask.sum())
    if tones is None:
        tones = np.clip(4 + size / 9, 5, 14) if nature else np.clip(12 + size / 4, 16, 48) if exact else np.clip(9 + size / 5, 9, 36)
    pal = image_palette(rgb[mask], int(tones)) if nature else palette(rgb[mask], int(tones))
    index = nearest(rgb, pal)
    index = merge_specks(index, mask, 2, pal, 0.07, 1) if exact else merge_specks(index, mask, 3, pal)
    out = np.zeros((height, width, 4), np.uint8)
    out[mask, :3] = pal[index[mask]]
    out[mask, 3] = 255
    return draw_outline(out, outline)


def draw_outline(out, way):
    """way: "in" dunkler Rand, "soft" dunklerer Ton, "none" keiner, "auto" nach der Dicke der Form."""
    if way == "none":
        return out
    mask = out[..., 3] > 0
    edge = mask & beside(np.pad(~mask, 1, constant_values=True))[1:-1, 1:-1]
    inside = mask & ~edge
    if way == "auto":
        way = "in" if inside.sum() >= 0.5 * mask.sum() else "soft"
    if way == "in":
        drawn = (to_oklab(out[edge, :3])[:, 0] < 0.4).mean() > 0.5      # die KI hat schon einen Rand gemalt
        second = inside & beside(edge) & (not drawn)
        out[second, :3] = np.round(out[second, :3] * 0.66 + LINE * 0.34)
        out[edge, :3] = LINE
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
def texture(a, size):
    """Eine Bodenfläche: ohne Rand, wenige Töne, setzt sich an allen vier Seiten fort."""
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
        big[:, :lap] = np.where(take[..., None], big[:, :lap], big[:, size:size + lap])
        big = big.transpose(1, 0, 2)
    big = big[:size, :size]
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


def scale_for(shape, box, zoom, room=None, stretch=0.12):
    """Größe im Feld box; weicht das Seitenverhältnis kaum ab, füllt das Ding sein Feld ganz.
    room: so viel Platz ist im ganzen Bild. Hat die KI schon fast in Spielgröße gemalt, bleibt jeder ihrer Pixel."""
    h, w = shape
    bw, bh = box[2] // zoom, box[3] // zoom
    k = min(bw / w, bh / h)
    if room and 0.92 <= k <= 1.12 and w <= room[0] // zoom and h <= room[1] // zoom:
        return w, h
    nw, nh = w * k, h * k
    if nw >= bw * (1 - stretch) and nh >= bh * (1 - stretch):
        nw, nh = bw, bh
    return max(2, round(nw)), max(2, round(nh))


def run(name, job, source, probe):
    parts = job["parts"]
    raw = np.asarray(Image.open(source).convert("RGBA"), float)
    plain = any(p.get("tex") or p.get("full") for p in parts)
    pieces = [field_of(raw, p["field"]) for p in parts] if plain else split(cut_background(raw, job.get("glow", 1)), [p["field"] for p in parts])
    sheets, common = {}, None
    things = [(piece, False) if plain else painted(piece, part.get("single")) if (piece[..., 3] >= 128).any() else (None, False)
              for part, piece in zip(parts, pieces)]
    if job.get("same"):
        tall, wide = (max(t.shape[i] for t, _ in things if t is not None) for i in (0, 1))
        box = parts[0]["box"]
        common = min(box[2] / wide, box[3] / tall)
    for number, (part, (piece, raster)) in enumerate(zip(parts, things), 1):
        if piece is None:
            print("  Feld %d ist leer, %s bleibt wie bisher" % (number, part["file"]))
            continue
        path = part["file"]
        if path not in sheets:
            width, height = part["canvas"]
            old = np.asarray(Image.open(path).convert("RGBA")).copy() if os.path.exists(path) else None
            sheets[path] = old if old is not None and old.shape[:2] == (height, width) else np.zeros((height, width, 4), np.uint8)
        sheet = sheets[path]
        if part.get("tex"):
            sheet[:] = texture(piece, part["tex"])
            continue
        zoom = part.get("zoom", 1)
        if part.get("full"):
            sheet[:] = picture(middle_cut(piece, part["canvas"]), job.get("scene", False))
            continue
        frame = part.get("frame")
        room = (frame or part["canvas"])[:2] if raster and not part.get("fill") else None
        w, h = (max(2, round(piece.shape[1] * common)), max(2, round(piece.shape[0] * common))) if common else scale_for(piece.shape[:2], part["box"], zoom, room)
        alone = sum(other["file"] == path for other in parts) == 1
        middle = part.get("icon", False)
        sprite = fit(piece, w, h, outline=part.get("outline", "auto"), nature=path.startswith("assets/nature/"), raster=raster)
        if part.get("edges") == "x":      # links und rechts geht es im nächsten Stück weiter: kein Rand
            sprite[:, :2], sprite[:, -2:] = sprite[:, 2:3], sprite[:, -3:-2]
        place(sheet, part, sprite, frame, middle, alone)
        if part.get("mirror"):
            place(sheet, part, sprite[:, ::-1], frame[:2] + part["mirror"], middle, alone)
        for copy in part.get("copies", []):
            flat = sprite
            if copy == part.get("squash"):        # ausgeatmet: ein paar Zeilen niedriger
                rows = np.linspace(0, h - 1, h - max(1, h // 16)).round().astype(int)
                flat = sprite[rows]
            place(sheet, part, flat, frame[:2] + copy, middle, alone)
        if part.get("icon"):
            save_small_icon(piece, raster, path, probe)
    for path, sheet in sheets.items():
        save(sheet, path, probe)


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


def save_small_icon(piece, raster, path, probe):
    """Gegenstände haben neben dem feinen Bild mit 32 x 32 ein kleines mit 16 x 16 fürs Inventar."""
    small = path.replace("_fine.png", ".png")
    if small == path:
        return
    w, h = scale_for(piece.shape[:2], [0, 0, 14, 14], 1)
    icon = np.zeros((16, 16, 4), np.uint8)
    sprite = fit(piece, w, h, tones=9, raster=raster)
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
SOURCES = (FOLDER, "assets/art_new")      # hier liegen die Bilder aus der Bild-KI
PICTURES = (".png", ".jpg", ".jpeg", ".webp")


def pictures(jobs):
    """Findet zu jedem Auftrag sein Bild; also_named nennt andere Namen, unter denen es auch kommt."""
    names = {other.lower(): name for name, job in jobs.items() for other in [name] + job.get("also_named", [])}
    found = {}
    for folder in SOURCES:
        for file in sorted(os.listdir(folder)) if os.path.isdir(folder) else []:
            name, ending = os.path.splitext(file)
            if ending.lower() not in PICTURES or name == "style":
                continue
            if name.lower() in names:
                found[names[name.lower()]] = os.path.join(folder, file)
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
        run(name, jobs[name], found[name], probe)


if __name__ == "__main__":
    main()
