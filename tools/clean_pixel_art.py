# clean_pixel_art.py - bereinigt eigene Pixelgrafik: gleiche Maße, weniger Farben.
#
# Für Bilder aus Bildgeneratoren: Sie sehen aus wie Pixelgrafik, jeder "Pixel" ist aber
# mehrere Bildpunkte groß, hat weiche Kanten und Tausende leicht verschiedene Farbtöne.
# Das Skript ändert weder Größe noch Form, es macht daraus saubere Pixelgrafik:
#   1. Raster suchen: Wie viele Bildpunkte ist ein "Pixel" breit, wo beginnt das Raster?
#      Gilt es sauber (Einrasten ändert Farben und Umriss kaum), bekommt jede Rasterzelle
#      genau eine Farbe (Median ihrer Bildpunkte). Sonst bleibt jeder Bildpunkt für sich.
#   2. Eigene Palette je Bild: k-means im Farbraum OKLab, fast gleiche Farben zusammengelegt.
#      Höchstzahl je Ordner, siehe MAX_COLORS.
#   3. Ohne Raster: einzelne Ausreißer-Pixel bekommen die Farbe ihrer Nachbarn.
#   4. Durchsichtigkeit nur ganz oder gar nicht.
# Ganz durchsichtige (leere) Bilder werden übersprungen.
#
# Aufruf:  python clean_pixel_art.py QUELLORDNER ZIELORDNER
#          (alle PNG unter QUELLORDNER, Unterordner bleiben erhalten)
#          python clean_pixel_art.py QUELLORDNER --ersetzen   (überschreibt die Originale)
# Braucht Python 3 mit numpy und Pillow (pip install numpy pillow).
# Erstmals benutzt am 10.12.2026 für assets/nature/ - Ergebnis siehe docs/asset_katalog.md.
import os
import sys

import numpy as np
from PIL import Image

# Höchstzahl Farben je Bild, nach dem Namen des Unterordners; sonst DEFAULT_MAX_COLORS.
MAX_COLORS = {"trees": 32, "medium": 24, "small": 16}
DEFAULT_MAX_COLORS = 24
# Farben, die näher beieinander liegen (Abstand in OKLab), werden eine.
MERGE_DISTANCE = 0.018
# Raster gilt nur, wenn Einrasten die Farben im Mittel um höchstens so viel ändert (OKLab x 100) ...
SNAP_MAX_DE = 3.2
# ... und höchstens dieser Anteil der Bildpunkte seine Durchsichtigkeit wechselt.
SNAP_MAX_EDGE = 0.004
# Raster gilt nur, wenn Kanten auf den Rasterlinien so viel stärker sind als dazwischen.
GRID_MIN_RATIO = 3.0


# --- Farben in OKLab -----------------------------------------------------------------------
def to_oklab(rgb):
    c = np.asarray(rgb, dtype=np.float64) / 255.0
    lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    m1 = np.array([[0.4122214708, 0.5363325363, 0.0514459929],
                   [0.2119034982, 0.6806995451, 0.1073969566],
                   [0.0883024619, 0.2817188376, 0.6299787005]])
    m2 = np.array([[0.2104542553, 0.7936177850, -0.0040720468],
                   [1.9779984951, -2.4285922050, 0.4505937099],
                   [0.0259040371, 0.7827717662, -0.8086757660]])
    return np.cbrt(lin @ m1.T) @ m2.T


# --- Raster suchen -------------------------------------------------------------------------
def edge_strength(a):
    """Stärke der Farbsprünge zwischen benachbarten Spalten (Sx) und Zeilen (Sy)."""
    pa = a.copy()
    pa[..., :3] *= pa[..., 3:4] / 255.0
    sx = np.abs(pa[:, 1:] - pa[:, :-1]).sum(axis=2).sum(axis=0)
    sy = np.abs(pa[1:] - pa[:-1]).sum(axis=2).sum(axis=1)
    return sx, sy


def spectrum(s, pmin, pmax, step):
    x = np.arange(1, len(s) + 1, dtype=np.float64)
    w = s / max(s.sum(), 1e-9)
    ps = np.arange(pmin, pmax, step)
    return ps, np.array([abs((w * np.exp(2j * np.pi * x / p)).sum()) for p in ps])


def fundamental(s, pmax):
    """Rasterweite: die größte Periode unter den starken Spitzen, danach verfeinert."""
    ps, m = spectrum(s, 1.6, pmax, 0.005)
    peaks = [i for i in range(1, len(m) - 1) if m[i] >= m[i - 1] and m[i] >= m[i + 1]]
    if not peaks:
        return None
    best = max(m[i] for i in peaks)
    i = max((k for k in peaks if m[k] >= 0.8 * best), key=lambda k: ps[k])
    ps2, m2 = spectrum(s, max(1.6, ps[i] - 0.05), ps[i] + 0.05, 0.0005)
    return float(ps2[int(np.argmax(m2))])


def phase(s, p):
    n = len(s)
    best = None
    for phi in np.arange(0, p, 0.01):
        pos = np.round(phi + np.arange(0, n / p + 2) * p).astype(int)
        pos = pos[(pos >= 1) & (pos <= n)]
        v = s[pos - 1].sum()
        if best is None or v > best[0]:
            best = (v, phi)
    return best[1]


def ratio(s, p, phi):
    n = len(s)
    pos = np.round(phi + np.arange(0, n / p + 2) * p).astype(int)
    pos = pos[(pos >= 1) & (pos <= n)] - 1
    on = np.zeros(n, bool)
    on[pos] = True
    active = s > 0
    hit = s[on & active].mean() if (on & active).any() else 0.0
    rest = s[~on & active].mean() if (~on & active).any() else 1e-9
    return hit / max(rest, 1e-9)


def detect_grid(a):
    sx, sy = edge_strength(a)
    h, w = a.shape[:2]
    px = fundamental(sx, min(24, w / 4))
    py = fundamental(sy, min(24, h / 4))
    if px is None or py is None:
        return None
    fx, fy = phase(sx, px), phase(sy, py)
    rx, ry = ratio(sx, px, fx), ratio(sy, py, fy)
    if abs(px - py) / min(px, py) > 0.08:
        # Pixel sind quadratisch: Es gilt die Achse mit dem klareren Raster.
        if rx >= ry:
            py = px
            fy = phase(sy, py)
            ry = ratio(sy, py, fy)
        else:
            px = py
            fx = phase(sx, px)
            rx = ratio(sx, px, fx)
    if min(rx, ry) < GRID_MIN_RATIO:
        return None
    return {"px": px, "py": py, "fx": fx, "fy": fy}


def bounds(n, p, phi):
    b = np.round(phi + np.arange(-2, n / p + 3) * p).astype(int)
    b = np.unique(np.clip(b, 0, n))
    if b[0] != 0:
        b = np.insert(b, 0, 0)
    if b[-1] != n:
        b = np.append(b, n)
    return b


def grid_cells(a, g):
    """Je Rasterzelle eine Farbe; leer, wenn weniger als die Hälfte deckt."""
    h, w = a.shape[:2]
    bx, by = bounds(w, g["px"], g["fx"]), bounds(h, g["py"], g["fy"])
    cells = []
    for j in range(len(by) - 1):
        for i in range(len(bx) - 1):
            x0, x1, y0, y1 = bx[i], bx[i + 1], by[j], by[j + 1]
            blk = a[y0:y1, x0:x1].reshape(-1, 4)
            op = blk[blk[:, 3] >= 128]
            if len(op) == 0 or len(op) < 0.5 * len(blk):
                continue
            if g["px"] >= 6 and x1 - x0 >= 5 and y1 - y0 >= 5:
                inner = a[y0 + 1:y1 - 1, x0 + 1:x1 - 1].reshape(-1, 4)
                inner = inner[inner[:, 3] >= 128]
                if len(inner) >= 4:
                    op = inner  # weiche Kanten der Zelle nicht mitzählen
            cells.append((x0, x1, y0, y1, np.median(op[:, :3], axis=0)))
    return cells


def snap_ok(a, cells):
    h, w = a.shape[:2]
    snap = np.zeros((h, w, 4))
    for x0, x1, y0, y1, col in cells:
        snap[y0:y1, x0:x1, :3] = col
        snap[y0:y1, x0:x1, 3] = 255
    m = a[..., 3] >= 128
    edge = (m != (snap[..., 3] > 0)).mean()
    both = m & (snap[..., 3] > 0)
    de = np.sqrt(((to_oklab(a[both][:, :3]) - to_oklab(snap[both][:, :3])) ** 2).sum(1)).mean() * 100
    return de <= SNAP_MAX_DE and edge <= SNAP_MAX_EDGE


# --- Palette ------------------------------------------------------------------------------
def kmeans(x, k, iters=40, seed=1):
    rng = np.random.default_rng(seed)
    c = [x[rng.integers(len(x))]]
    for _ in range(1, k):
        d = np.min(((x[:, None, :] - np.array(c)[None]) ** 2).sum(2), axis=1)
        c.append(x[rng.choice(len(x), p=d / d.sum())] if d.sum() > 0 else x[rng.integers(len(x))])
    c = np.array(c)
    for _ in range(iters):
        lab = np.argmin(((x[:, None, :] - c[None]) ** 2).sum(2), axis=1)
        for i in range(k):
            sel = x[lab == i]
            if len(sel):
                c[i] = sel.mean(0)
    return c, lab


def image_palette(rgb, k_max, seed=1):
    rgb = np.asarray(rgb, dtype=np.float64)
    if len(rgb) > 20000:
        rgb = rgb[np.random.default_rng(seed).choice(len(rgb), 20000, replace=False)]
    lab = to_oklab(rgb)
    k = min(k_max, len(np.unique(np.round(rgb), axis=0)))
    cent, idx = kmeans(lab, k, seed=seed)
    groups = [[i] for i in range(k)]
    sizes = np.array([(idx == i).sum() for i in range(k)], dtype=np.float64)
    alive = [i for i in range(k) if sizes[i] > 0]
    while len(alive) > 1:
        best = None
        for ai in range(len(alive)):
            for bi in range(ai + 1, len(alive)):
                i, j = alive[ai], alive[bi]
                d = np.sqrt(((cent[i] - cent[j]) ** 2).sum())
                if best is None or d < best[0]:
                    best = (d, i, j)
        if best[0] >= MERGE_DISTANCE:
            break
        _, i, j = best
        cent[i] = (cent[i] * sizes[i] + cent[j] * sizes[j]) / (sizes[i] + sizes[j])
        sizes[i] += sizes[j]
        groups[i] += groups[j]
        alive.remove(j)
    # Jede Palettenfarbe ist der Median ihrer Gruppe - eine Farbe, die es im Bild gibt.
    return np.round(np.array([np.median(rgb[np.isin(idx, groups[i])], axis=0) for i in alive])).astype(np.uint8)


def nearest(rgb, pal):
    a = to_oklab(rgb.reshape(-1, 3))
    b = to_oklab(pal)
    return ((a[:, None, :] - b[None]) ** 2).sum(2).argmin(1).reshape(rgb.shape[:-1])


def despeckle(idx, mask):
    """Ein Pixel, dessen Farbe keiner seiner 8 Nachbarn hat, bekommt die häufigste Nachbarfarbe."""
    h, w = idx.shape
    pad = np.pad(idx, 1, constant_values=-1)
    pm = np.pad(mask, 1, constant_values=False)
    new = idx.copy()
    for y in range(h):
        for x in range(w):
            if not mask[y, x]:
                continue
            nb = [v for k, (v, ok) in enumerate(zip(pad[y:y + 3, x:x + 3].ravel(), pm[y:y + 3, x:x + 3].ravel()))
                  if ok and k != 4]
            if len(nb) < 5 or idx[y, x] in nb:
                continue
            u, c = np.unique(nb, return_counts=True)
            new[y, x] = u[c.argmax()]
    return new


def median_run(idx, mask):
    runs = []
    for y in range(idx.shape[0]):
        r, prev = 0, None
        for x in range(idx.shape[1]):
            if not mask[y, x]:
                if r:
                    runs.append(r)
                r, prev = 0, None
            elif idx[y, x] == prev:
                r += 1
            else:
                if r:
                    runs.append(r)
                r, prev = 1, idx[y, x]
        if r:
            runs.append(r)
    return float(np.median(runs)) if runs else 1.0


# --- ein Bild ----------------------------------------------------------------------------
def clean(a, k_max):
    """Gibt das bereinigte Bild (uint8, RGBA) und eine kurze Beschreibung zurück."""
    h, w = a.shape[:2]
    out = np.zeros((h, w, 4), np.uint8)
    g = detect_grid(a)
    cells = grid_cells(a, g) if g else None
    if cells and snap_ok(a, cells):
        cols = np.array([c[4] for c in cells])
        pal = image_palette(cols, k_max)
        idx = nearest(cols[:, None, :], pal)[:, 0]
        for (x0, x1, y0, y1, _), k in zip(cells, idx):
            out[y0:y1, x0:x1, :3] = pal[k]
            out[y0:y1, x0:x1, 3] = 255
        return out, "Raster %.2f" % g["px"]
    m = a[..., 3] >= 128
    pal = image_palette(a[m][:, :3], k_max)
    idx = nearest(a[..., :3], pal)
    note = "je Bildpunkt"
    if median_run(idx, m) >= 3:
        idx = despeckle(idx, m)
        note += ", Ausreißer entfernt"
    out[m, :3] = pal[idx[m]]
    out[m, 3] = 255
    return out, note


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__ or "Aufruf: python clean_pixel_art.py QUELLORDNER ZIELORDNER|--ersetzen")
    src = os.path.abspath(sys.argv[1])
    replace = sys.argv[2] == "--ersetzen"
    dst = src if replace else os.path.abspath(sys.argv[2])
    for root, _dirs, files in sorted(os.walk(src)):
        for f in sorted(files):
            if not f.lower().endswith(".png"):
                continue
            path = os.path.join(root, f)
            rel = os.path.relpath(path, src)
            a = np.asarray(Image.open(path).convert("RGBA")).astype(np.float64)
            if a[..., 3].max() == 0:
                print("%-36s leer - übersprungen" % rel)
                continue
            k_max = MAX_COLORS.get(os.path.basename(root), DEFAULT_MAX_COLORS)
            out, note = clean(a, k_max)
            target = os.path.join(dst, rel)
            os.makedirs(os.path.dirname(target), exist_ok=True)
            m = a[..., 3] >= 128
            before = len(np.unique(a[m][:, :3].astype(np.uint8), axis=0))
            after = len(np.unique(out[out[..., 3] > 0][:, :3], axis=0))
            Image.fromarray(out, "RGBA").save(target, optimize=True)
            print("%-36s %4d x %-4d  %-34s Farben %5d -> %2d" % (rel, a.shape[1], a.shape[0], note, before, after))


if __name__ == "__main__":
    main()
