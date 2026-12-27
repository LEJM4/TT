# refine_sprites.py - macht Figuren, Geschosse, Dinge und Effekte des Pakets doppelt so fein.
#
# Die Figuren im Ninja Adventure Pack sind 16 Pixel hoch, die Bilder unter assets/nature/
# haben viel mehr Einzelheiten. Das Skript macht aus jedem Blatt eines mit doppelt so
# vielen Bildpunkten, im Stil dieser Bilder:
#   1. Verdoppeln mit Scale2x: glatte Schrägen, keine neuen Farben.
#   2. Dünnere Kontur: Die innere Hälfte der dunklen Linie bekommt einen dunklen Ton der
#      Farbe daneben.
#   3. Licht von links oben: Jede größere Farbfläche bekommt einen hellen und einen dunklen
#      Ton. Weiß bleibt flach, damit Augen und Zähne klar bleiben.
# Das Paket bleibt unverändert; die neuen Blätter liegen unter denselben Pfaden in
# assets/ninja_adventure_fine/. Die Werte-Datei wird auf sie umgestellt: Bildgröße und Lagen
# mal 2 und pixel_density 2 - im Spiel ist alles so groß wie vorher. Umgestellt werden:
#   Figuren   CharacterSkin in data/skins/
#   Dinge     PropSkin in data/skins/ (A4c): ihre ein, zwei Zellen als eigenes Blatt in props/
#   Geschosse das Bild im Flug aus ihrem ProjectileSkin in data/items/ und data/enemies/
#   Effekte   EffectData in data/effects/ (A4c): nur Schritt 1, Licht und Rauch leuchten von selbst
#   Splitter  DebrisData in data/effects/ (A4c)
#   Beute     Gegenstände in data/items/ (A4c): ein zweites Bild für den Boden, world_image;
#             das Symbol fürs Inventar bleibt das aus dem Paket
#   Einzelnes was eine Szene selbst zeichnet, etwa das Lagerfeuer - Tabelle PICTURES unten (A4c)
#   Boden     die Kacheln für Wege, Pflaster und Wände in Häusern (L3b) - Tabelle GROUNDS
#             unten (L3a), nur Schritt 1
# Anzeigen bleiben grob, weil sie zur Oberfläche gehören: Emotes, Tasten, Herzen, Symbole.
#
# Aufruf im Projektordner:
#   python tools/refine_sprites.py               stellt alles um, was noch grob ist
#   python tools/refine_sprites.py ritter.tres   nur diese Datei, etwa einen neuen Skin
#   python tools/refine_sprites.py --neu         rechnet auch die schon feinen Blätter neu
# Braucht Python 3 mit numpy und Pillow (pip install numpy pillow). Danach Godot öffnen, damit
# es die neuen Bilder einliest.
import os
import re
import sys

import numpy as np
from PIL import Image

PACK = "assets/ninja_adventure/"
FINE = "assets/ninja_adventure_fine/"
SKINS = "data/skins/"
ITEMS = "data/items/"
SHOTS = (ITEMS, "data/enemies/")
EFFECTS = "data/effects/"
# Die Sprechblasen über den Köpfen sind Anzeigen und bleiben, wie sie sind.
KEEP_COARSE = PACK + "Ui/"
# Die alte Wasserstelle hat ihren Boden mit im Bild - Licht und Schatten passen dort nicht.
KEEP_PROPS = ("water_spring.tres",)

# Bilder, die eine Szene selbst zeichnet: Ziel unter FINE, Quelle im Paket, Ausschnitt (x, y,
# Breite, Höhe) oder None für das ganze Blatt, Breite eines Einzelbilds oder 0.
PICTURES = {
    "props/campfire_pit.png": ("Backgrounds/Tilesets/tileset_camp.png", (192, 80, 32, 31), 0),
    "props/flower_red.png": ("Backgrounds/Tilesets/TilesetFloorDetail.png", (80, 32, 16, 16), 0),
    "props/flower_white.png": ("Backgrounds/Tilesets/TilesetFloorDetail.png", (32, 0, 16, 16), 0),
    "props/bramble.png": ("Backgrounds/Tilesets/TilesetNature.png", (64, 144, 16, 16), 0),
    "props/bramble_branch.png": ("Backgrounds/Tilesets/TilesetNature.png", (80, 144, 16, 16), 0),
    "props/beehive.png": ("Backgrounds/Tilesets/TilesetNature.png", (80, 208, 16, 16), 0),
    "FX/Particle/Fire.png": ("FX/Particle/Fire.png", None, 8),
    "Items/Scroll/Scroll.png": ("Items/Scroll/Scroll.png", None, 0),
    "village/water_wheel.png": ("Backgrounds/Animated/WaterMill/Watermill_A_34x36.png", None, 34),
    # Der Zyklop auf seiner Insel (L2a)
    "Actor/Boss/DemonCyclop/Idle.png": ("Actor/Boss/DemonCyclop/Idle.png", None, 50),
    "Actor/Boss/DemonCyclop/Hit.png": ("Actor/Boss/DemonCyclop/Hit.png", None, 50),
}

# Bodenkacheln (L3a): nur Schritt 1, Kachel für Kachel - Licht und Schatten ergäben sonst ein
# Karomuster. Die TileSets in data/tiles/ benutzen sie mit Kacheln von 32 Bildpunkten; ihre
# Ebene im Level hat dafür den Maßstab 0,5.
GROUNDS = ("Backgrounds/Tilesets/TilesetFloor.png", "Backgrounds/Tilesets/Interior/TilesetInteriorFloor.png",
           "Backgrounds/Tilesets/Interior/TilesetWallSimple.png",
           # Meer, Stege und Felswände der Hafenstadt (L2a)
           "Backgrounds/Tilesets/TilesetWater.png", "Backgrounds/Tilesets/TilesetRelief.png",
           "Backgrounds/Tilesets/TilesetReliefDetail.png", "Backgrounds/Animated/Water Ripples/SpriteSheet16x16.png")

# Dunkler als das (0 bis 255) gilt als Kontur.
LINE_LUMINANCE = 36
# Erst ab so vielen Bildpunkten bekommt eine Farbfläche Licht und Schatten.
MIN_REGION = 22
# Heller als das (OKLab, 0 bis 1) bleibt flach: Augen, Zähne, Weiß.
FLAT_WHITE = 0.92
# Richtung zum Licht: links, oben, nach vorn.
LIGHT = (-0.42, -0.72, 0.55)
# Ab hier hell, darunter dunkel; dazwischen bleibt die Farbe, wie sie ist.
LIGHT_FROM, SHADE_BELOW = 0.86, 0.18


# --- Farben in OKLab -----------------------------------------------------------------------
M1 = np.array([[0.4122214708, 0.5363325363, 0.0514459929],
               [0.2119034982, 0.6806995451, 0.1073969566],
               [0.0883024619, 0.2817188376, 0.6299787005]])
M2 = np.array([[0.2104542553, 0.7936177850, -0.0040720468],
               [1.9779984951, -2.4285922050, 0.4505937099],
               [0.0259040371, 0.7827717662, -0.8086757660]])
M1_BACK, M2_BACK = np.linalg.inv(M1), np.linalg.inv(M2)


def to_oklab(color):
    c = np.asarray(color, float) / 255
    linear = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    return M2 @ np.cbrt(M1 @ linear)


def to_rgb(lab):
    linear = np.clip(M1_BACK @ ((M2_BACK @ lab) ** 3), 0, 1)
    c = np.where(linear <= 0.0031308, linear * 12.92, 1.055 * linear ** (1 / 2.4) - 0.055)
    return tuple(int(round(v)) for v in c * 255)


def tone(color, lighter, chroma=1.0, cooler=0.0):
    """Hellerer (+) oder dunklerer (-) Ton; cooler > 0 schiebt nach Blau, < 0 nach Gelb."""
    lightness, a, b = to_oklab(color)
    return to_rgb(np.array([np.clip(lightness + lighter, 0.05, 0.97), a * chroma, b * chroma - cooler]))


# --- Schritt 1: verdoppeln -----------------------------------------------------------------
def color_key(pixels):
    key = (pixels[..., 0].astype(np.int64) << 16) | (pixels[..., 1].astype(np.int64) << 8) | pixels[..., 2]
    key[pixels[..., 3] < 128] = -1
    return key


def scale2x(pixels):
    height, width = pixels.shape[:2]
    key = np.pad(color_key(pixels), 1, constant_values=-1)
    up, right, left, down = key[:-2, 1:-1], key[1:-1, 2:], key[1:-1, :-2], key[2:, 1:-1]
    padded = np.pad(pixels, ((1, 1), (1, 1), (0, 0)))
    p_up, p_right = padded[:-2, 1:-1], padded[1:-1, 2:]
    p_left, p_down = padded[1:-1, :-2], padded[2:, 1:-1]
    out = np.zeros((height * 2, width * 2, 4), np.uint8)
    out[0::2, 0::2] = np.where(((left == up) & (left != down) & (up != right))[..., None], p_up, pixels)
    out[0::2, 1::2] = np.where(((up == right) & (up != left) & (right != down))[..., None], p_right, pixels)
    out[1::2, 0::2] = np.where(((down == left) & (down != right) & (left != up))[..., None], p_left, pixels)
    out[1::2, 1::2] = np.where(((right == down) & (right != up) & (down != left))[..., None], p_down, pixels)
    return out


# --- Schritte 2 und 3: Kontur, Licht und Schatten --------------------------------------------
def color_regions(key, valid):
    """Zusammenhängende Flächen gleicher Farbe, je als Liste von (y, x)."""
    height, width = key.shape
    seen = ~valid
    regions = []
    for y, x in zip(*np.where(valid)):
        if seen[y, x]:
            continue
        seen[y, x] = True
        stack, points = [(y, x)], []
        while stack:
            cy, cx = stack.pop()
            points.append((cy, cx))
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < height and 0 <= nx < width and not seen[ny, nx] and key[ny, nx] == key[y, x]:
                    seen[ny, nx] = True
                    stack.append((ny, nx))
        regions.append(np.array(points))
    return regions


def beside(mask):
    """Bildpunkte, die oben, unten, links oder rechts an mask grenzen."""
    p = np.pad(mask, 1)
    return p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]


def refine_cell(pixels):
    """Ein Einzelbild: verdoppeln, Kontur dünner, Licht von links oben."""
    big = scale2x(pixels)
    visible = big[..., 3] > 127
    out = big.copy()
    if not visible.any():
        return out
    height, width = visible.shape
    luminance = 0.2126 * big[..., 0] + 0.7152 * big[..., 1] + 0.0722 * big[..., 2]
    outline = visible & beside(~np.pad(visible, 1))[1:-1, 1:-1]
    line = visible & (luminance < LINE_LUMINANCE)
    fill = visible & ~line
    # Jede Farbfläche wie eine Kuppel beleuchten.
    for points in color_regions(color_key(big), fill):
        if len(points) < MIN_REGION:
            continue
        color = big[points[0][0], points[0][1], :3]
        lightness = to_oklab(color)[0]
        if lightness > FLAT_WHITE:
            continue
        y, x = points[:, 0].astype(float), points[:, 1].astype(float)
        half_y, half_x = max((np.ptp(y) + 1) / 2, 1), max((np.ptp(x) + 1) / 2, 1)
        u, v = (x - (x.max() + x.min()) / 2) / half_x, (y - (y.max() + y.min()) / 2) / half_y
        far = u * u + v * v
        pull = np.where(far > 0.98, np.sqrt(0.98 / np.maximum(far, 1e-9)), 1.0)
        u, v = u * pull, v * pull
        shine = u * LIGHT[0] + v * LIGHT[1] + np.sqrt(np.maximum(1 - u * u - v * v, 0)) * LIGHT[2]
        bright = tone(color, 0.075 if lightness < 0.8 else 0.03, 1.02, -0.012)
        dark = tone(color, -0.085, 0.96, 0.014)
        for (py, px), value in zip(points, shine):
            if value > LIGHT_FROM:
                out[py, px, :3] = bright
            elif value < SHADE_BELOW:
                out[py, px, :3] = dark
    # Die innere Hälfte der Kontur nimmt die Farbe daneben an, nur dunkler.
    for y, x in zip(*np.where(line & ~outline & beside(outline & line))):
        near = [tuple(big[ny, nx, :3])
                for ny in range(max(y - 1, 0), min(y + 2, height))
                for nx in range(max(x - 1, 0), min(x + 2, width)) if fill[ny, nx]]
        if near:
            color = max(set(near), key=near.count)
            out[y, x, :3] = tone(color, -min(0.21, to_oklab(color)[0] * 0.36), 0.80, 0.022)
    return out


def refine_sheet(pixels, cell_width, cell_height):
    """Ein Blatt, Einzelbild für Einzelbild - so färbt kein Bild auf das nächste ab."""
    out = scale2x(pixels)
    for y in range(0, pixels.shape[0] - cell_height + 1, cell_height):
        for x in range(0, pixels.shape[1] - cell_width + 1, cell_width):
            cell = pixels[y:y + cell_height, x:x + cell_width]
            out[2 * y:2 * (y + cell_height), 2 * x:2 * (x + cell_width)] = refine_cell(cell)
    return out


def double_sheet(pixels, cell_width, cell_height):
    """Nur verdoppeln, Einzelbild für Einzelbild - für Hieb, Funken, Rauch und Feuerball."""
    out = scale2x(pixels)
    for y in range(0, pixels.shape[0] - cell_height + 1, cell_height):
        for x in range(0, pixels.shape[1] - cell_width + 1, cell_width):
            out[2 * y:2 * (y + cell_height), 2 * x:2 * (x + cell_width)] = scale2x(pixels[y:y + cell_height, x:x + cell_width])
    return out


def double_tiles(pixels, size):
    """Bodenkacheln verdoppeln: Über den Rand hinaus geht jede Kachel weiter wie an ihrer Kante,
    sonst bekäme sie an den Ecken Löcher."""
    out = scale2x(pixels)
    for y in range(0, pixels.shape[0] - size + 1, size):
        for x in range(0, pixels.shape[1] - size + 1, size):
            padded = np.pad(pixels[y:y + size, x:x + size], ((1, 1), (1, 1), (0, 0)), mode="edge")
            out[2 * y:2 * (y + size), 2 * x:2 * (x + size)] = scale2x(padded)[2:-2, 2:-2]
    return out


def refine_shadow(pixels):
    """Der Schatten ist eine Fläche mit gleicher Durchsichtigkeit: nur verdoppeln."""
    solid = pixels.copy()
    solid[..., 3] = np.where(pixels[..., 3] > 0, 255, 0)
    out = scale2x(solid)
    out[..., 3] = np.where(out[..., 3] > 127, int(pixels[..., 3].max()), 0)
    return out


# --- Skins umstellen -------------------------------------------------------------------------
def vector(text, field, fallback):
    found = re.search(r"^%s = Vector2i\((-?\d+), (-?\d+)\)$" % field, text, re.M)
    return (int(found.group(1)), int(found.group(2))) if found else fallback


def put(text, field, value):
    """Setzt ein Feld im Teil [resource]; fehlt es dort, kommt es gleich hinter das Skript."""
    line = "%s = Vector2i(%d, %d)" % (field, value[0], value[1])
    text, count = re.subn(r"^%s = Vector2i\([^)]*\)" % field, line, text, flags=re.M)
    if count == 0:
        text = re.sub(r"^(\[resource\]\r?\nscript = [^\r\n]*)(\r?\n)", r"\1\2%s\2" % line, text, count=1, flags=re.M)
    return text


def write_sheets(text, cell):
    """Schreibt die feinen Blätter eines Skins; liefert die Größe seines Schattens im Paket."""
    shadow_size = (0, 0)
    shadow = re.search(r'^shadow = ExtResource\("([^"]+)"\)', text, re.M)
    for path, ref in re.findall(r'type="Texture2D"[^\]]*path="res://([^"]+)" id="([^"]+)"', text):
        source = path.replace(FINE, PACK, 1)
        if not source.startswith(PACK):
            print("  übersprungen, nicht aus dem Paket:", path)
            continue
        pixels = np.array(Image.open(source).convert("RGBA"))
        is_shadow = shadow is not None and shadow.group(1) == ref
        if is_shadow:
            shadow_size = (pixels.shape[1], pixels.shape[0])
        fine = refine_shadow(pixels) if is_shadow else refine_sheet(pixels, *cell)
        target = source.replace(PACK, FINE, 1)
        os.makedirs(os.path.dirname(target), exist_ok=True)
        Image.fromarray(fine).save(target)
        print("  ", target, "%d x %d" % (fine.shape[1], fine.shape[0]))
    return shadow_size


def refine_skin(path, again):
    with open(path, encoding="utf-8", newline="") as file:
        text = file.read()
    if 'script_class="CharacterSkin"' not in text:
        return
    density = re.search(r"^pixel_density = (\d+)$", text, re.M)
    if density is not None:
        if again and FINE in text:
            print(path, "- neu gerechnet")
            width, height = vector(text, "frame_size", (32, 32))
            write_sheets(text, (width // 2, height // 2))
        return
    print(path, "- umgestellt")
    cell = vector(text, "frame_size", (16, 16))
    shadow_size = write_sheets(text, cell)
    text = text.replace('path="res://' + PACK, 'path="res://' + FINE)
    # Godot rundet die halbe Bildgröße ab: Bei ungeraden Maßen fehlt sonst ein halber Pixel.
    offset = vector(text, "offset", (0, 0))
    center = vector(text, "shadow_center", (0, 0))
    text = put(text, "shadow_center", [2 * center[i] + shadow_size[i] % 2 for i in (0, 1)])
    text = put(text, "offset", [2 * offset[i] + cell[i] % 2 for i in (0, 1)])
    text = put(text, "frame_size", [2 * cell[0], 2 * cell[1]])
    newline = "\r\n" if "\r\n" in text else "\n"
    text = re.sub(r"^frame_size = ", "pixel_density = 2" + newline + "frame_size = ", text, count=1, flags=re.M)
    with open(path, "w", encoding="utf-8", newline="") as file:
        file.write(text)


# --- Geschosse umstellen ---------------------------------------------------------------------
def load(path):
    return np.array(Image.open(path).convert("RGBA"))


def save(fine, target):
    os.makedirs(os.path.dirname(target), exist_ok=True)
    Image.fromarray(fine).save(target)
    print("  ", target, "%d x %d" % (fine.shape[1], fine.shape[0]))


def save_fine_sheet(source, cell):
    pixels = load(source)
    save(refine_sheet(pixels, cell[0] or pixels.shape[1], cell[1] or pixels.shape[0]), source.replace(PACK, FINE, 1))


def refine_shot(path, again):
    with open(path, encoding="utf-8", newline="") as file:
        text = file.read()
    script = re.search(r'path="res://entities/projectile/projectile_skin.gd" id="([^"]+)"', text)
    if script is None:
        return
    part = re.search(r'\[sub_resource type="Resource" id="[^"]+"\]\r?\nscript = ExtResource\("%s"\).*?(?=\r?\n\r?\n)'
                     % re.escape(script.group(1)), text, re.S)
    picture = re.search(r'^texture = ExtResource\("([^"]+)"\)', part.group(0), re.M) if part else None
    if picture is None:
        return
    source = re.search(r'path="res://([^"]+)" id="%s"\]' % re.escape(picture.group(1)), text).group(1)
    cell = vector(part.group(0), "frame_size", (0, 0))
    if "pixel_density" in part.group(0):
        if again and source.startswith(FINE):
            print(path, "- neu gerechnet")
            save_fine_sheet(source.replace(FINE, PACK, 1), (cell[0] // 2, cell[1] // 2))
        return
    if not source.startswith(PACK):
        return
    print(path, "- umgestellt")
    save_fine_sheet(source, cell)
    newline = "\r\n" if "\r\n" in text else "\n"
    skin = part.group(0).replace(picture.group(0), 'texture = ExtResource("fine_flight")' + newline + "pixel_density = 2")
    skin = put(skin, "frame_size", [2 * cell[0], 2 * cell[1]])
    text = text.replace(part.group(0), skin)
    last = list(re.finditer(r"^\[ext_resource [^\r\n]*\]", text, re.M))[-1]
    line = '[ext_resource type="Texture2D" path="res://%s" id="fine_flight"]' % source.replace(PACK, FINE, 1)
    text = text[:last.end()] + newline + line + text[last.end():]
    # Das Bild aus dem Paket braucht die Datei nicht mehr - außer es ist auch das Symbol.
    if 'ExtResource("%s")' % picture.group(1) not in text:
        text = re.sub(r'^\[ext_resource [^\r\n]*id="%s"\]\r?\n' % re.escape(picture.group(1)), "", text, count=1, flags=re.M)
    with open(path, "w", encoding="utf-8", newline="") as file:
        file.write(text)


# --- Dinge, Effekte, Splitter und Beute umstellen (A4c) ----------------------------------------
def read(path):
    with open(path, encoding="utf-8", newline="") as file:
        text = file.read()
    return text, "\r\n" if "\r\n" in text else "\n"


def write(path, text):
    with open(path, "w", encoding="utf-8", newline="") as file:
        file.write(text)


def picture_path(text, field):
    """Pfad und Kennung des Bilds in einem Feld des Teils [resource]; ohne Bild (None, None)."""
    found = re.search(r'^%s = ExtResource\("([^"]+)"\)' % field, text[text.index("[resource]"):], re.M)
    if found is None:
        return None, None
    return re.search(r'path="res://([^"]+)" id="%s"\]' % re.escape(found.group(1)), text).group(1), found.group(1)


def refine_prop(path, again):
    """Ein Ding: seine Zellen für aus und an als eigenes Blatt nebeneinander."""
    text, newline = read(path)
    if 'script_class="PropSkin"' not in text or os.path.basename(path) in KEEP_PROPS:
        return
    # Woher das Blatt kommt, steht als Notiz im Skin - so lässt es sich mit --neu neu rechnen.
    note = re.search(r'^metadata/fine_source = "([^"]+)"', text, re.M)
    if note is not None:
        if not again:
            return
        source, cell, off, on = [part if i == 0 else tuple(int(v) for v in part.split(","))
                                 for i, part in enumerate(note.group(1).split(" "))]
    else:
        source, _ = picture_path(text, "texture")
        if source is None or not source.startswith(PACK) or "pixel_density" in text or "on_texture" in text:
            return
        cell = vector(text, "frame_size", (16, 16))
        off, on = vector(text, "off_cell", (0, 0)), vector(text, "on_cell", (-1, -1))
    pixels = load(source)
    cells = [off] if on[0] < 0 or on == off else [off, on]
    parts = [refine_cell(pixels[y * cell[1]:(y + 1) * cell[1], x * cell[0]:(x + 1) * cell[0]]) for x, y in cells]
    target = FINE + "props/" + os.path.basename(path).replace(".tres", ".png")
    print(path, "- neu gerechnet" if note is not None else "- umgestellt")
    save(np.concatenate(parts, axis=1), target)
    if note is not None:
        return
    text = text.replace('path="res://%s"' % source, 'path="res://%s"' % target)
    offset = vector(text, "offset", (0, 0))
    text = put(text, "offset", [2 * offset[i] + cell[i] % 2 for i in (0, 1)])
    text = put(text, "frame_size", [2 * cell[0], 2 * cell[1]])
    text = put(text, "off_cell", (0, 0))
    text = put(text, "on_cell", (1, 0) if len(cells) > 1 else ((-1, -1) if on[0] < 0 else (0, 0)))
    text = re.sub(r"^frame_size = ", "pixel_density = 2" + newline + "frame_size = ", text, count=1, flags=re.M)
    text = text.rstrip() + newline + 'metadata/fine_source = "%s %d,%d %d,%d %d,%d"' % ((source,) + tuple(cell) + tuple(off) + tuple(on)) + newline
    write(path, text)


def refine_effect(path, again):
    """Ein Effekt - nur verdoppelt - oder Splitter, die wie Dinge Licht und Kontur bekommen."""
    text, newline = read(path)
    is_effect, is_debris = 'script_class="EffectData"' in text, 'script_class="DebrisData"' in text
    source, _ = picture_path(text, "texture") if is_effect or is_debris else (None, None)
    if source is None or source.startswith(KEEP_COARSE):
        return
    done = "pixel_density" in text
    if done and not (again and source.startswith(FINE)):
        return
    if not done and not source.startswith(PACK):
        return
    source = source.replace(FINE, PACK, 1)
    pixels = load(source)
    print(path, "- neu gerechnet" if done else "- umgestellt")
    if is_effect:
        cell = vector(text, "frame_size", (32, 32))
        if done:
            cell = (cell[0] // 2, cell[1] // 2)
        save(double_sheet(pixels, *cell), source.replace(PACK, FINE, 1))
    else:
        pieces = int(re.search(r"^piece_count = (\d+)", text, re.M).group(1))
        save(refine_sheet(pixels, pixels.shape[1] // pieces, pixels.shape[0]), source.replace(PACK, FINE, 1))
    if done:
        return
    text = text.replace('path="res://%s"' % source, 'path="res://%s"' % source.replace(PACK, FINE, 1))
    if is_effect:
        text = put(text, "frame_size", [2 * cell[0], 2 * cell[1]])
        text = re.sub(r"^frame_size = ", "pixel_density = 2" + newline + "frame_size = ", text, count=1, flags=re.M)
    else:
        text = re.sub(r"^piece_count = ", "pixel_density = 2" + newline + "piece_count = ", text, count=1, flags=re.M)
    write(path, text)


def refine_item(path, again):
    """Ein Gegenstand: zum Symbol ein feines Bild für den Boden. Eigene Bilder bekommen es daneben."""
    text, newline = read(path)
    if re.search(r'script_class="(Item|Ammo|Equipment|Potion)Data"', text) is None:
        return
    source, icon = picture_path(text, "icon")
    if source is None:
        return
    done = "world_image" in text
    if done and not again:
        return
    target = source.replace(PACK, FINE, 1) if source.startswith(PACK) else source.replace(".png", "_fine.png")
    if done and target not in text:
        return
    print(path, "- neu gerechnet" if done else "- umgestellt")
    pixels = load(source)
    save(refine_sheet(pixels, pixels.shape[1], pixels.shape[0]), target)
    if done:
        return
    known = re.search(r'path="res://%s" id="([^"]+)"' % re.escape(target), text)
    if known is None:
        last = list(re.finditer(r"^\[ext_resource [^\r\n]*\]", text, re.M))[-1]
        line = '[ext_resource type="Texture2D" path="res://%s" id="fine_world"]' % target
        text = text[:last.end()] + newline + line + text[last.end():]
    name = known.group(1) if known is not None else "fine_world"
    line = 'icon = ExtResource("%s")' % icon
    start = text.index("[resource]")
    text = text[:start] + text[start:].replace(line, line + newline + 'world_image = ExtResource("%s")' % name + newline + "world_pixel_density = 2", 1)
    write(path, text)


def refine_pictures(again):
    for target, (source, cut, width) in PICTURES.items():
        if os.path.exists(FINE + target) and not again:
            continue
        pixels = load(PACK + source)
        if cut is not None:
            pixels = pixels[cut[1]:cut[1] + cut[3], cut[0]:cut[0] + cut[2]]
        save(refine_sheet(pixels, width or pixels.shape[1], pixels.shape[0]), FINE + target)
    for source in GROUNDS:
        if again or not os.path.exists(FINE + source):
            save(double_tiles(load(PACK + source), 16), FINE + source)


def main():
    wanted = [name for name in sys.argv[1:] if not name.startswith("--")]
    if not os.path.isdir(SKINS) or not os.path.isdir(PACK):
        sys.exit("Bitte im Projektordner starten - dort, wo data/skins/ und assets/ liegen.")
    wanted = [os.path.basename(name) for name in wanted]
    again = "--neu" in sys.argv
    jobs = [(SKINS, refine_skin), (SKINS, refine_prop)] + [(folder, refine_shot) for folder in SHOTS]
    jobs += [(EFFECTS, refine_effect), (ITEMS, refine_item)]
    for folder, refine in jobs:
        for name in sorted(os.listdir(folder)):
            if name.endswith(".tres") and (not wanted or name in wanted):
                refine(folder + name, again)
    if not wanted:
        refine_pictures(again)


if __name__ == "__main__":
    main()
