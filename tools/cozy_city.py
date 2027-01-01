# cozy_city.py - abgeleitete Bilder für Zeitkapsel und Industriestadt (31.12.2026).
#
# Was niemand eigens malen muss: Türen, die aufgehen, Schrift auf den Schildern, vier weitere Türfarben, Zäune von der
# Seite, Straßenlaterne und Straßenuhr, das fallende Tuch, das Feuer im Kessel. Alles entsteht aus den Bildern des
# Nutzers in assets/cozy/. make_cozy_things.py nimmt die Liste DERIVED hier unten in seine eigene auf und ruft sie auf;
# dieses Skript wird nicht selbst aufgerufen.
#
# NAME_glow ist jeweils das Nachtblatt für components/window_glow: nur, was im Dunkeln leuchtet.
import numpy as np
from PIL import Image

from cozy_paint import BIG, INK, SMALL, ellipse, empty, fill, lettering, load, mapped, paint, polygon, rgb, stamp, write
from fit_images import glow_sheet

CREAM = rgb("f3e2b8")
WARM = np.array([rgb("6b3420"), rgb("c4662f"), rgb("f2a848"), rgb("ffdc94"), rgb("fff2cc")], float)
IRON = {"o": "08070e", "d": "1f1d27", "m": "35333c", "g": "565154", "l": "7d7674", "L": "b4d7df", "W": "e2f2f3", "G": "8fb6cc",
        "c": "b2713f", "C": "e4ac5e"}


# --- Licht -----------------------------------------------------------------------------------------
def lit(image, box, low=0.0):
    """Ein Blick in einen hellen Raum: Alles in box wird warm, Dunkles rötlich, Helles fast weiß."""
    x0, y0, x1, y1 = box
    out = empty(*image.shape[:2])
    piece = image[y0:y1 + 1, x0:x1 + 1]
    light = piece[..., :3].astype(float).mean(-1) / 255
    share = np.clip(low + (1 - low) * (light - light.min()) / max(light.max() - light.min(), 0.05), 0, 1) * (len(WARM) - 1)
    out[y0:y1 + 1, x0:x1 + 1, :3] = np.stack([np.interp(share, range(len(WARM)), WARM[:, i]) for i in range(3)], -1).round()
    out[y0:y1 + 1, x0:x1 + 1, 3] = np.where(piece[..., 3] > 0, 255, 0)
    return out


def panes(image, boxes, darkest=0.3):
    """Nachtblatt nur für die Scheiben in boxes (x0, y0, x1, y1 in Bildpunkten): So brennt nicht überall Licht."""
    high, wide = image.shape[:2]
    return glow_sheet(image, [(x0 / wide, y0 / high, (x1 + 1) / wide, (y1 + 1) / high) for x0, y0, x1, y1 in boxes], darkest)


def dial(image, x, y, radius):
    """Nachtblatt für ein Zifferblatt: Sein helles Blatt leuchtet, Striche und Rahmen bleiben dunkel."""
    out = empty(*image.shape[:2])
    face = ellipse(image, x, y, radius, radius) & (image[..., :3].min(-1) > 170)
    paint(out, face, rgb("ffe9b4"))
    paint(out, face & ellipse(image, x, y, radius * 0.7, radius * 0.7), rgb("fff4d2"))
    return out


def together(*sheets):
    out = sheets[0].copy()
    for sheet in sheets[1:]:
        stamp(out, sheet, 0, 0)
    return out


def flame(sheet, image, box):
    """Das Glas einer kleinen Laterne in box: Was dort hell gemalt ist, brennt nachts."""
    x0, y0, x1, y1 = box
    glass = image[y0:y1 + 1, x0:x1 + 1, :3].astype(int).sum(-1) > 330
    sheet[y0:y1 + 1, x0:x1 + 1][glass] = rgb("ffd98c") + (255,)
    return sheet


def without_holes(glow, box):
    """Der Lichtpunkt auf einer Glaskugel ist weiß und fällt beim Suchen durch: Er leuchtet mit."""
    x0, y0, x1, y1 = box
    piece = glow[y0:y1 + 1, x0:x1 + 1]
    for row in piece:
        there = np.flatnonzero(row[:, 3])
        if len(there):
            hole = np.arange(len(row))
            hole = (hole > there[0]) & (hole < there[-1]) & (row[:, 3] == 0)
            row[hole] = row[there[len(there) // 2]]
    return glow


# --- Reihenhäuser ------------------------------------------------------------------------------------
DOORS = {       # dunkel, mittel, hell
    "yellow": ("85561f", "c08a30", "e8bd62"), "green": ("22483a", "3d7350", "6ea36f"),
    "blue": ("243c5e", "3b6192", "7097c4"), "plum": ("472748", "74426f", "a5719c"),
}
UPPER_LEFT, UPPER_RIGHT, LOWER, OVER_DOOR = (15, 87, 36, 114), (59, 87, 80, 109), (59, 137, 79, 162), (14, 136, 37, 140)
AT_HOME = {     # hinter diesen Scheiben brennt nachts Licht
    "red": (UPPER_RIGHT, LOWER, OVER_DOOR), "yellow": (UPPER_LEFT, LOWER), "green": (UPPER_LEFT, UPPER_RIGHT, OVER_DOOR),
    "blue": (LOWER, OVER_DOOR), "plum": (UPPER_RIGHT, LOWER),
}


def terrace(color):
    """Das Reihenhaus mit anderer Türfarbe; das Licht auf der Tür bleibt, wie es gemalt ist."""
    image = load("city/terrace_red")
    leaf = image[143:170, 14:38]
    r, g, b = (leaf[..., i].astype(float) for i in range(3))
    red = r - np.maximum(g, b) > 38
    light = np.clip((r[red] - 95) / (210 - 95), 0, 1) * 2
    tones = np.array([rgb(t) for t in DOORS[color]], float)
    leaf[red, :3] = np.stack([np.interp(light, range(3), tones[:, i]) for i in range(3)], -1).round()
    return image


def terrace_glow(color):
    return panes(load("city/terrace_red"), AT_HOME[color])


def bakery_glow():
    """In der Backstube brennt nachts Licht, das Schaufenster leuchtet, oben ist nur ein Fenster hell."""
    image = load("city/bakery")
    return together(panes(image, [(121, 91, 145, 119), (126, 152, 141, 170)]), *[lit(image, box, 0.25) for box in ((16, 152, 43, 176), (47, 152, 73, 176), (77, 152, 104, 176))])


def bakery_sign():
    image = load("city/bakery")
    write(image, "BÄCKEREI", 60.5, 119, rgb("5a2f22"), rgb("dfb886"))
    return image


# --- Kiosk, Straßenbahn, Tor, Bahnhof ------------------------------------------------------------------
def kiosk_sign():
    image = load("city/kiosk")
    write(image, "ZEITUNG", 42.5, 62, rgb("f0cf7c"), rgb("223a30"), SMALL)
    return image


def kiosk_glow():
    image = load("city/kiosk")
    return lit(image, (22, 82, 62, 108), 0.1)


def tram_sign():
    image = load("city/tram_home")
    write(image, "FUNKE", 124, 55, rgb("f6e6be"), rgb("5a2f22"))
    return image


def tram_glow():
    """Hinter den Scheiben wohnt Frau Funke, die Laterne an der Tür brennt; die beiden Führerstände bleiben dunkel."""
    image = load("city/tram_home")
    return flame(panes(image, [(53, 74, 194, 98)], 0.42), image, (43, 82, 47, 86))


def tram_mice():
    """Die drei Mäuse aus ihrem alten Bild, zwei Phasen, auf drei freie Fenster der Straßenbahn verteilt."""
    old = np.array(Image.open("assets/test_art/tower/tram_mice.png").convert("RGBA"))
    out = empty(24, 240)
    for step in (0, 120):
        for cut, middle in ((4, 15), (42, 69), (80, 105)):      # Fenster 2, 5 und 7
            stamp(out, old[:, step + cut:step + cut + 24], step + middle - 12, 0)
    return out


def gate_sign():
    image = load("city/gate_arch")
    write(image, "TAKT & CO", 100, 53, rgb("f0d48a"), rgb("17141c"), tall=True)
    return image


def gate_glow():
    sheet = panes(load("city/gate_arch"), [(9, 8, 34, 28), (165, 8, 190, 28)])
    return without_holes(without_holes(sheet, (9, 8, 34, 28)), (165, 8, 190, 28))


def station_sign():
    """Zwischen den beiden Haken über der Tür hängt jetzt das Schild."""
    image = load("city/station")
    fill(image, 102, 106, 153, 120, INK)
    fill(image, 103, 107, 152, 119, rgb("d9c69a"))
    fill(image, 104, 108, 151, 118, rgb("2f4a6b"))
    fill(image, 104, 108, 151, 108, rgb("46678e"))
    fill(image, 104, 118, 151, 118, rgb("233851"))
    write(image, "BAHNHOF", 128, 110, CREAM)
    return image


STATION_DIAL = (127.5, 87, 15)


def station_glow():
    image = load("city/station")
    sheet = together(panes(image, [(32, 124, 60, 166), (194, 124, 224, 166)], 0.45), dial(image, *STATION_DIAL))
    return flame(flame(sheet, image, (90, 142, 93, 149)), image, (160, 142, 163, 149))      # die beiden Laternen an der Tür


# --- Uhrturm und Hallen ----------------------------------------------------------------------------------
TOWER_CUT = 23          # so viele Zeilen fallen oben weg: Aus dem Kreuz wird eine Kugel, der Turm passt ganz ins Bild
TOWER_DIAL = (62.5, 193 - TOWER_CUT, 29)


def tower():
    return load("city/clock_tower")[TOWER_CUT:]


def tower_glow():
    image = tower()
    return together(panes(image, [(46, 260 - TOWER_CUT, 78, 316 - TOWER_CUT), (46, 330 - TOWER_CUT, 78, 386 - TOWER_CUT)], 0.45), dial(image, *TOWER_DIAL))


def dark_room(high, wide, floor):
    """Drinnen ist es dunkel, nur unten fällt Licht auf den Boden."""
    out = empty(high, wide)
    out[..., 3] = 255
    top, low = np.array(rgb("15121b"), float), np.array(rgb(floor), float)
    share = np.clip((np.arange(high) / max(1, high - 1) - 0.45) / 0.55, 0, 1) ** 1.4
    out[..., :3] = (top + (low - top) * np.round(share * 6)[:, None] / 6).round()[:, None]
    return out


def swung(leaf, wide, lift, from_left):
    """Ein Türflügel, der nach innen aufgeht: schmaler, zur freien Kante hin etwas höher und im Schatten."""
    high, full = leaf.shape[:2]
    out = empty(high, wide)
    for x in range(wide):
        away = x if from_left else wide - 1 - x             # 0 an der Angel
        source = leaf[:, min(full - 1, int((x + 0.5) * full / wide))]
        up = int(round(lift * away / max(1, wide - 1)))
        out[:high - up, x] = source[up:]
        out[:, x, :3] = (out[:, x, :3] * (0.86 - 0.22 * away / max(1, wide - 1))).astype(np.uint8)
    edge = -1 if from_left else 0
    out[out[:, edge, 3] > 0, edge, :3] = INK
    return out


HALL_GATE = (230, 248, 302, 316)        # rechtes Tor in factory_hall.png
HALL_ARCH = [(4, 68), (4, 11), (8, 9), (13, 7), (18, 5), (24, 4), (29, 3), (43, 3), (48, 4), (54, 5), (59, 7), (64, 9), (68, 11), (68, 68)]


def hall_door():
    """Das Hallentor: zu, halb, offen. Zu ist es genau das gemalte Tor."""
    x0, y0, x1, y1 = HALL_GATE
    closed = load("city/factory_hall")[y0:y1, x0:x1].copy()
    hole = polygon(closed, HALL_ARCH)
    closed[~hole] = 0
    out = empty(y1 - y0, 3 * (x1 - x0))
    stamp(out, closed, 0, 0)
    for number, (wide, lift) in enumerate(((19, 5), (8, 9)), 1):
        frame = dark_room(y1 - y0, x1 - x0, "7a5338")
        for side in (0, 1):
            leaf = closed[:, 4:36] if side == 0 else closed[:, 36:68]
            stamp(frame, swung(leaf, wide, lift, side == 0), 4 if side == 0 else 68 - wide, 0)
        frame[~hole] = 0
        stamp(out, frame, number * (x1 - x0), 0)
    return out


TOWER_DOOR = (47, 410, 80, 470)         # Tür in clock_tower.png


def tower_door():
    """Die Turmtür: zu, halb, offen. Bogenfenster und Rahmen bleiben, der Flügel geht nach innen auf."""
    x0, y0, x1, y1 = TOWER_DOOR
    closed = load("city/clock_tower")[y0:y1, x0:x1].copy()
    out = empty(y1 - y0, 3 * (x1 - x0))
    left, top, right, bottom = 49 - x0, 426 - y0, 78 - x0, 468 - y0
    leaf = closed[top:bottom, left:right].copy()
    for number, share in enumerate((None, (15, 3), (6, 5))):
        frame = empty(y1 - y0, x1 - x0)
        stamp(frame, closed[top:bottom, left:right], left, top)
        if share:
            stamp(frame, dark_room(bottom - top, right - left, "5b4334"), left, top)
            stamp(frame, swung(leaf, share[0], share[1], True), left, top)
        stamp(out, frame, number * (x1 - x0), 0)
    return out


def tower_lock():
    """Ein Vorhängeschloss aus Messing: Hier fehlt ein Schlüssel."""
    return mapped((
        "...oooo...", "..ollllo..", ".olooooldo", ".ogo..ogo.", ".ogo..ogo.",
        "oooooooooo", "oYYYyyyyzo", "oYyyooyyzo", "oyyyooyyzo", "oyyyyoyyzo", "oyyyyoyyzo", "ozzzzzzzzo", "oooooooooo"),
        dict(IRON, Y="ffe39a", y="e2a83f", z="a56a26"))


# --- Straße ----------------------------------------------------------------------------------------------
LANTERN = (
    "......ooo......", "......oCo......", ".....oCcco.....", ".....oocoo.....", "....oollmoo....", "...oolgmmdoo...", "..oollgmmmdoo..",
    ".oollggmmmmdoo.", "oolllggggggmmoo", "ooooooooooooooo", ".oLGoWLLLLoGLo.", ".oLGoWWLLLoGLo.", ".oLGoWWLLLoGLo.", ".oLGoWLLLLoGLo.",
    ".oLGoLLLLLoGLo.", ".oLGoLLLLGoGLo.", ".oGGoLLLLGoGGo.", ".oGGoLLLGGoGGo.", "..oGoLLLGGoGo..", "..oGoLLGGGoGo..", "..ooooooooooo..",
    "...oggggmmdo...", "...ooooooooo...", "....oolmdoo....")


def pole(image, middle, top, bottom, wide=5):
    """Ein Pfosten aus Eisen: links Licht, rechts Schatten, unten ein Fuß in zwei Stufen."""
    half = wide // 2
    tones = [INK, rgb(IRON["l"]), rgb(IRON["g"]), rgb(IRON["m"]), rgb(IRON["d"]), INK]
    for i in range(wide):
        fill(image, middle - half + i, top, middle - half + i, bottom, tones[round(i * 5 / (wide - 1))])
    for reach, y0, y1 in ((half + 1, bottom - 13, bottom - 7), (half + 3, bottom - 6, bottom)):
        fill(image, middle - reach, y0, middle + reach, y1, INK)
        fill(image, middle - reach + 1, y0 + 1, middle + reach - 1, y1 - 1, rgb(IRON["m"]))
        fill(image, middle - reach + 1, y0 + 1, middle + reach - 1, y0 + 1, rgb(IRON["l"]))
        fill(image, middle + reach - 2, y0 + 2, middle + reach - 1, y1 - 1, rgb(IRON["d"]))


def collar(image, middle, y, reach):
    """Ein Ring um den Pfosten."""
    fill(image, middle - reach, y, middle + reach, y + 4, INK)
    fill(image, middle - reach + 1, y + 1, middle + reach - 1, y + 3, rgb(IRON["g"]))
    fill(image, middle - reach + 1, y + 1, middle + reach - 1, y + 1, rgb(IRON["l"]))


def gas_lamp():
    """Die Gaslaterne: gebaut wie die beiden an der Tür des Bahnhofs, auf einem hohen Pfosten."""
    out = empty(102, 19)
    pole(out, 9, 24, 101)
    collar(out, 9, 52, 4)
    stamp(out, mapped(LANTERN, IRON), 2, 0)
    return out


def gas_lamp_glow():
    lamp = gas_lamp()
    out = empty(*lamp.shape[:2])
    glass = np.zeros(lamp.shape[:2], bool)
    for tone in "LWG":
        glass |= (lamp[..., :3] == rgb(IRON[tone])).all(-1)
    down = np.clip((np.arange(lamp.shape[0]) - 10) / 9, 0, 1)
    warm = np.stack([np.interp(down, (0, 0.5, 1), (255, 255, 246)), np.interp(down, (0, 0.5, 1), (238, 212, 166)), np.interp(down, (0, 0.5, 1), (176, 124, 84))], -1).round()
    out[glass, :3] = np.repeat(warm[:, None], lamp.shape[1], 1)[glass]
    out[glass, 3] = 255
    return out


CLOCK_AT = (20, 21)         # Mitte des Zifferblatts der Straßenuhr


def street_clock():
    """Die Straßenuhr: die Uhr vom Giebel des Bahnhofs auf einem Pfosten, oben eine Kugel wie am Fabriktor."""
    out = empty(124, 41)
    x, y = CLOCK_AT
    pole(out, x, y + 14, 123, 7)
    collar(out, x, 66, 5)
    stamp(out, mapped(("..ooo..", ".oCcco.", ".occco.", "..oco.."), IRON), x - 3, 0)
    station = load("city/station")
    cx, cy = 128, 87
    disc = station[cy - 18:cy + 19, cx - 18:cx + 19].copy()
    round_disc = ellipse(disc, 18, 18, 17.6, 17.6)
    disc[~round_disc] = 0
    ring = round_disc & ~ellipse(disc, 18, 18, 16.6, 16.6)
    paint(disc, ring, INK)
    stamp(out, disc, x - 18, y - 18)
    return out


def street_clock_glow():
    return dial(street_clock(), CLOCK_AT[0] - 0.5, CLOCK_AT[1], 15)


def crate_takt():
    """Die Kiste der Fabrik mit Aufkleber."""
    image = load("city/crate")
    fill(image, 9, 24, 30, 32, rgb("4a2a1f"))
    fill(image, 9, 23, 30, 31, rgb("eadcb8"))
    fill(image, 9, 31, 30, 31, rgb("c3ac84"))
    write(image, "TAKT", 19.5, 25, rgb("2a2028"), font=SMALL)
    return image


def iron_fence_strip():
    """Ein Stück Eisenzaun zum Aneinandersetzen: vom ersten Pfosten bis kurz vor den nächsten."""
    fence = load("city/iron_fence")
    solid = (fence[..., 3] > 0).sum(0)
    posts = np.flatnonzero(solid > 0.9 * fence.shape[0])
    first = posts[0] - 3
    return fence[:, first:first + 64]


def iron_fence_side():
    """Eisenzaun, der von vorn nach hinten läuft, 64 Pixel der Welt: Man sieht seine Oberkante mit den Spitzen, vorn den Pfosten."""
    out = empty(128 + 46, 12)
    for y in range(4, 128 + 40, 1):
        out[y, 4:8] = [rgb(t) + (255,) for t in ("08070e", "565154", "35333c", "08070e")]
    for y in range(4, 128 + 8, 16):         # die Spitzen der Stäbe dahinter
        stamp(out, mapped(("..oo..", ".oggo.", ".olmo.", "oogmoo", ".ommo.", "..oo.."), IRON), 3, y)
    post = iron_fence_strip()[:, :9]        # ohne die Riegel, die nach rechts weitergehen
    stamp(out, post, 1, out.shape[0] - post.shape[0])
    return out


def factory_wall_strip():
    """Ein Stück Fabrikmauer zum Aneinandersetzen: An der Naht steht eine ganze Spitze, die Fuge im Pfeiler ist schmal."""
    wall = load("city/factory_wall")
    wall[30:83, 1:3] = wall[30:83, 3:4]
    wall[30:83, -3:-1] = wall[30:83, -4:-3]
    wall[:7, :3] = wall[:7, -3:] = 0
    spike = wall[:22, 15:23].copy()
    stamp(wall, spike[:, 4:], 0, 0)
    stamp(wall, spike[:, :4], wall.shape[1] - 4, 0)
    return wall


def factory_wall_side():
    """Fabrikmauer, die nach hinten läuft, 116 Pixel der Welt: zwei Pfeiler, dazwischen die Krone von oben mit dem Gitter."""
    wall = factory_wall_strip()
    front = np.concatenate([wall[21:, 115:], wall[21:, :12]], axis=1)      # rechte und linke Hälfte ergeben einen ganzen
    front = front[(front[..., 3] > 0).any(1).argmax():]
    front[:, 0], front[:, -1] = INK + (255,), INK + (255,)
    front[-2:] = INK + (255,)
    deck, middle, run = 13, 14, 231
    pillar = empty(deck + front.shape[0], 28)
    fill(pillar, 1, 0, 26, deck, INK)       # die Deckplatte von oben
    fill(pillar, 2, 1, 25, deck, rgb("d1c1a4"))
    fill(pillar, 2, 1, 25, 2, rgb("efdebc"))
    fill(pillar, 24, 3, 25, deck, rgb("ad987d"))
    stamp(pillar, front, middle - front.shape[1] // 2, deck)
    out = empty(run + pillar.shape[0], 28)
    stamp(out, pillar, 0, 0)
    tones = ("08070e", "efdebc", "decdac", "d1c1a4", "c6b494", "c6b494", "c6b494", "c6b494", "b8a486", "b8a486", "ad987d", "ad987d", "a68f74", "977a63", "7d5c50", "08070e")
    for i, tone in enumerate(tones):
        fill(out, middle - 8 + i, deck, middle - 8 + i, run, rgb(tone))
    for y in range(deck + 36, run, 36):     # Fugen zwischen den Decksteinen, so breit wie vorn
        fill(out, middle - 7, y, middle + 6, y, rgb("7d5c50"))
        fill(out, middle - 7, y + 1, middle + 6, y + 1, rgb("efdebc"))
    fill(out, middle - 1, 3, middle - 1, run + deck, INK)
    fill(out, middle, 3, middle, run + deck, rgb(IRON["m"]))
    stamp(out, pillar, 0, run)
    fill(out, middle - 1, run, middle - 1, run + deck - 4, INK)
    fill(out, middle, run, middle, run + deck - 4, rgb(IRON["m"]))
    for y in range(6, run + 4, 18):
        stamp(out, mapped((".oo.", "oggo", "olmo", "ommo", ".oo."), IRON), middle - 2, y)
    return out


def scrap_fence_strip():
    """Wellblechzaun, der mit einem Pfosten beginnt: 3,5 Pixel mehr als ganze Stücke, und er endet auch mit einem."""
    fence = load("city/scrap_fence")
    return np.concatenate([fence[:, 15:], fence[:, :15]], axis=1)


def scrap_fence_side():
    """Wellblechzaun, der nach hinten läuft, 64 Pixel der Welt: die Oberkante der Bleche, vorn der letzte Pfosten."""
    fence = load("city/scrap_fence")
    post = fence[:, 14:22]
    post = post[(post[..., 3] > 0).any(1)]
    out = empty(128 + post.shape[0] - 6, 10)
    for y0, y1, tones in ((0, 40, "7e888c 607572 435159"), (41, 83, "b8603f a4533a 723a34"), (84, 127, "79828a 636c73 515963")):
        fill(out, 2, y0, 2, y1, INK)
        for i, tone in enumerate(tones.split()):
            fill(out, 3 + i, y0, 3 + i, y1, rgb(tone))
        fill(out, 6, y0, 6, y1, INK)
        for y in range(y0, y1, 4):          # die Wellen
            fill(out, 4, y, 5, y, rgb(tones.split()[2]))
        fill(out, 2, y1, 6, y1, INK)
    for y in (12, 76):
        fill(out, 0, y, 8, y + 9, INK)
        fill(out, 1, y + 1, 7, y + 8, rgb("7f5845"))
        fill(out, 1, y + 1, 7, y + 2, rgb("a87c5a"))
        fill(out, 6, y + 3, 7, y + 8, rgb("5d4038"))
    stamp(out, post, 1, out.shape[0] - post.shape[0])
    return out


# --- Kesselhaus ------------------------------------------------------------------------------------------------
BOILER_HOLE = (119, 190, 175, 242)          # das Feuerloch in boiler.png
BOILER_ARCH = [(2, 51), (2, 13), (5, 9), (8, 6), (12, 4), (17, 2.5), (39, 2.5), (44, 4), (48, 6), (51, 9), (54, 13), (54, 51)]


def boiler_fire():
    """Das Feuer im Kessel in vier Bildern, genau in der Form des Feuerlochs."""
    x0, y0, x1, y1 = BOILER_HOLE
    high, wide = y1 - y0, x1 - x0
    out = empty(high, wide * 4)
    hole = polygon(out[:, :wide], BOILER_ARCH)
    ys, xs = np.arange(high)[:, None], np.arange(wide)
    tones = [rgb(t) for t in ("2c1016", "8c2c1c", "d4581f", "f59a2e", "ffd15c", "fff0b0")]
    for frame in range(4):
        sheet = empty(high, wide)
        paint(sheet, hole, tones[0])
        turn = frame * np.pi / 2
        for level, (base, swing) in enumerate(((36, 6), (28, 7), (20, 6), (12, 4), (6, 3)), 1):
            tongue = base + swing * np.sin(xs * 0.42 + turn + level) + swing * 0.7 * np.sin(xs * 0.95 - 2 * turn + level * 2.1)
            tongue = tongue * (1 - 0.45 * np.abs(xs - wide / 2) / (wide / 2))
            paint(sheet, hole & (high - 5 - ys < tongue[None]), tones[level])
        coal = hole & (ys > high - 9 + 2 * np.sin(xs * 0.8)[None])
        paint(sheet, coal, rgb("241b22"))
        paint(sheet, coal & ((xs[None] * 3 + ys * 5 + frame * 2) % 11 < 3), rgb("e0702a"))
        stamp(out, sheet, frame * wide, 0)
    return out


# --- Zeitkapsel --------------------------------------------------------------------------------------------------
def workbench_cloth():
    """Das Tuch auf der Werkbank: zuerst das gemalte Bild, dann sieben Bilder, in denen es herunterfällt."""
    old = np.array(Image.open("assets/test_art/capsule/workbench_cloth.png").convert("RGBA"))
    out = old.copy()
    for before, after in (("7880b0", "7b80b7"), ("9ea6d0", "9da4d2"), ("585e8e", "585c93"), ("121626", "08070e"), ("828ab8", "8287bb")):
        out[(old[..., :3] == rgb(before)).all(-1), :3] = rgb(after)
    out[:, :176] = 0
    covered = load("capsule/workbench_covered")
    stamp(out, covered, 70 - covered.shape[1] // 2, 122 - covered.shape[0])
    return out


DERIVED = {
    "capsule/workbench_cloth": workbench_cloth,
    "city/bakery_sign": bakery_sign, "city/bakery_sign_glow": bakery_glow,
    "city/kiosk_sign": kiosk_sign, "city/kiosk_sign_glow": kiosk_glow,
    "city/tram_sign": tram_sign, "city/tram_sign_glow": tram_glow, "city/tram_mice": tram_mice,
    "city/gate_sign": gate_sign, "city/gate_sign_glow": gate_glow,
    "city/station_sign": station_sign, "city/station_sign_glow": station_glow,
    "city/tower": tower, "city/tower_glow": tower_glow, "city/tower_door": tower_door, "city/tower_lock": tower_lock,
    "city/hall_door": hall_door,
    "city/gas_lamp": gas_lamp, "city/gas_lamp_glow": gas_lamp_glow,
    "city/street_clock": street_clock, "city/street_clock_glow": street_clock_glow,
    "city/crate_takt": crate_takt,
    "city/iron_fence_strip": iron_fence_strip, "city/iron_fence_side": iron_fence_side,
    "city/factory_wall_strip": factory_wall_strip, "city/factory_wall_side": factory_wall_side, "city/scrap_fence_strip": scrap_fence_strip, "city/scrap_fence_side": scrap_fence_side,
    "city/boiler_fire": boiler_fire,
    "city/terrace_red_home_glow": lambda: terrace_glow("red"),
}
for _color in DOORS:
    DERIVED["city/terrace_%s" % _color] = lambda color=_color: terrace(color)
    DERIVED["city/terrace_%s_home_glow" % _color] = lambda color=_color: terrace_glow(color)
