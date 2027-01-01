# make_cozy_house.py - macht aus einem Haus im Cozy-Stil die fertige Szene (28.12.2026).
#
# Das Bild kommt von tools/fit_images.py und liegt mit seinem Nachtblatt NAME_glow.png in assets/cozy/.
# Die Szene bekommt:
#   - eine feste Fußfläche; wer hinter dem Dach steht, bleibt zu sehen (SeeThrough),
#   - WindowGlow: Scheiben und Laternen bleiben nachts hell,
#   - Embers: Glut in Ofen und Esse, bei Tag und Nacht, wenn es NAME_embers.png gibt,
#   - kleine NightLight, die warm auf Hof und Figuren scheinen,
#   - auf Wunsch Rauch aus dem Schornstein.
# Der Ort der Szene ist die Mitte ihrer Unterkante; danach sortiert Godot, wer vor wem steht.
#
# Aufruf im Projektordner:
#   python3 tools/make_cozy_house.py                 zeigt zu jedem Haus Maße, Fuß und Lichter, schreibt nichts
#   python3 tools/make_cozy_house.py tavern smithy   schreibt diese Szenen neu; was dort von Hand geändert ist, geht verloren
# Ein neues Haus: unten in HOUSES eine Zeile dazu. Was None ist, misst das Skript am Bild. Danach im Spiel
# ansehen und die Zahlen eintragen, die besser passen. Knotennamen einer vorhandenen Szene beibehalten.
# Braucht Python 3 mit numpy und Pillow.
import os
import sys

import numpy as np
from PIL import Image

ART = "assets/cozy/"
SMOKE = "res://world/city/chimney_smoke.tscn"
MADE = "Fest (Ebene world); wer hinter dem Dach steht, bleibt zu sehen (Kind SeeThrough). Gemalt ist nur der Tag: Nachts "

# Szene: Bild in assets/cozy/, Knoten, Beschreibung, was nachts leuchtet, dann
#   foot    Fuß in Pixeln der Welt: Mitte, Breite, wie weit er nach hinten fest ist
#   feet    statt foot, wenn das Haus aus mehreren Teilen besteht oder eine Tür zum Hineingehen hat:
#           Name, Mitte, Breite, Tiefe, wie weit seine Vorderkante über der Unterkante des Bilds liegt
#   behind  Fläche dahinter, in der das Haus durchsichtig wird: Breite, Höhe, auf Wunsch Mitte und Unterkante
#   lights  Name, Ort im Bild in Bildpunkten, Größe, Helligkeit, Flackern; heißt es FireLight, leuchtet es rötlich
#   smoke   Ort des Schornsteins im Bild in Bildpunkten, None ohne Rauch
#   sheet   auf Wunsch der Name, unter dem Nachtblatt und Glut liegen, wenn das Bild nur eine Abwandlung ist
#   ground  auf Wunsch so viele Bildpunkte, die unter dem Ort des Hauses liegen - Stufen, auf denen man steht;
#           die Füße zählen trotzdem von der Unterkante des Bilds
#   clock   auf Wunsch die Zeiger einer Uhr (world/town_clock): Mitte im Bild in Bildpunkten, Radius und Breiten
#   steam   statt smoke dünner Rauch aus einem Ofenrohr
#   behind  darf auch None sein - dahinter kommt niemand - oder eine Liste mehrerer Flächen
PAINTED = "Bild des Nutzers vom 29.12.2026 im Cozy-Stil."
PANES = "leuchten die Scheiben (WindowGlow) und werfen warmes Licht (NightLight)."
FIRE = " Die Glut (Embers) brennt auch am Tag."
FOLLOWS = " ChimneySmoke ist der Rauch."
PAINTED_TOO = "Bild des Nutzers vom 30.12.2026 im Cozy-Stil."
HOUSES = {
    "world/village/tavern": dict(
        art="village/inn", node="Tavern",
        text="Wirtshaus: Fachwerk über Feldstein, mit Schild. Bild des Nutzers vom 28.12.2026 im Cozy-Stil, von Claude am selben Tag umgebaut, damit man es wie alles andere von oben sieht.",
        night="leuchten Scheiben und Laterne (WindowGlow) und werfen warmes Licht (vier NightLight). ChimneySmoke ist der Rauch.",
        foot=(1.75, 64, 62), behind=(76, 20), smoke=(129, 5),
        lights=[("WindowLight1", 55, 99, 0.28, 0.7, 0), ("WindowLight2", 126, 99, 0.28, 0.7, 0),
                ("WindowLight3", 124, 145, 0.28, 0.7, 0), ("LanternLight", 81, 136, 0.45, 0.9, 0.05)]),
    "world/village/house_thatch": dict(
        art="village/small_hut", node="HouseThatch",
        text="Kleine Hütte mit Vordach und Efeu. Bild des Nutzers vom 28.12.2026 im Cozy-Stil, von Claude am selben Tag umgebaut, damit man es wie alles andere von oben sieht; der Name der Datei stammt vom Vorgänger, einem Haus mit Strohdach aus Kacheln des Pakets (L3a).",
        night="leuchten Scheibe und Laterne (WindowGlow) und werfen warmes Licht (zwei NightLight).",
        foot=(1, 60, 40), behind=(66, 18), smoke=None,
        lights=[("WindowLight", 106, 96, 0.3, 0.7, 0), ("LanternLight", 67, 97, 0.4, 0.85, 0.05)]),
    "world/village/house_gable": dict(
        art="village/cottage", node="HouseGable",
        text="Haus mit Giebel, Vordach und Ziegeldach. Bild des Nutzers vom 28.12.2026 im Cozy-Stil, von Claude am selben Tag umgebaut, damit man es wie alles andere von oben sieht.",
        night="leuchten Scheiben und Laterne (WindowGlow) und werfen warmes Licht (drei NightLight). ChimneySmoke ist der Rauch.",
        foot=(0, 73, 48), behind=(72, 16), smoke=(126, 4),
        lights=[("WindowLight1", 50, 59, 0.26, 0.6, 0), ("WindowLight2", 121, 102, 0.4, 0.6, 0),
                ("LanternLight", 88, 89, 0.5, 0.9, 0.05)]),
    # Dorf, 29.12.2026
    "world/village/smithy": dict(
        art="village/smithy", node="Smithy", text="Schmiede mit offener Werkstatt und Schieferdach. " + PAINTED,
        night="wirft die Esse ihr Licht nach draußen (NightLight)." + FIRE + FOLLOWS,
        foot=(0, 82, 58), behind=(78, 22), smoke=(109, 6), lights=[("FireLight", 108, 124, 0.62, 0.95, 0.1)]),
    "world/village/bakery": dict(
        art="village/bakery", node="Bakery", text="Bäckerei mit Auslage, rechts der Backofen. " + PAINTED,
        night=PANES + FIRE + FOLLOWS,
        feet=[("CollisionShape2D", -10, 68, 54, 0), ("CollisionShape2D2", 36, 20, 24, 6)], behind=(64, 18, -10, 54), smoke=(165, 80),
        lights=[("WindowLight", 116, 98, 0.28, 0.7, 0), ("FireLight", 164, 126, 0.4, 0.9, 0.1)]),
    "world/village/farmhouse": dict(
        art="village/farmhouse", node="Farmhouse", text="Bauernhaus mit tiefem Strohdach, Tor und Heuboden. " + PAINTED,
        night=PANES + FOLLOWS,
        foot=(0, 97, 66), behind=(92, 24), smoke=(75, 4), lights=[("WindowLight", 163, 153, 0.32, 0.7, 0)]),
    "world/village/house_stone": dict(
        art="village/house_stone", node="HouseStone", text="Haus aus Feldstein mit Strohdach, Bank und Blumenkasten. " + PAINTED,
        night=PANES,
        foot=(0, 82, 48), behind=(80, 18), smoke=None,
        lights=[("WindowLight1", 37, 111, 0.28, 0.7, 0), ("WindowLight2", 149, 109, 0.28, 0.7, 0)]),
    "world/village/stable": dict(
        art="village/stable", node="Stable", text="Langer Stall mit drei Boxen. " + PAINTED, night="bleibt er dunkel.",
        foot=(0, 103, 44), behind=(100, 16), smoke=None, lights=[]),
    "world/village/shed": dict(
        art="village/shed", node="Shed", text="Schiefer Schuppen mit Moos auf dem Dach, davor Rechen und Schaufel. " + PAINTED, night="bleibt er dunkel.",
        foot=(0, 41, 34), behind=(40, 12), smoke=None, lights=[]),
    # Burghof: Die Tür steht offen, darin ist 16 Pixel breit Platz für einen Durchgang (world/passage/).
    "world/castle/jester_house": dict(
        art="village/jester_hut_open", sheet="village/jester_hut", node="JesterHouse",
        text="Die Hütte des Dorfnarren von aussen, bunt gemalt, mit einer Glocke auf dem First. Die Tür ist offen; darin ist Platz für einen Durchgang (world/passage/), 16 Pixel breit. " + PAINTED,
        night=PANES,
        feet=[("Left", -20.5, 25, 32, 0), ("Right", 20.5, 25, 32, 0), ("Back", 0, 66, 44, 14)], behind=(60, 18), smoke=None,
        lights=[("WindowLight1", 29, 138, 0.28, 0.7, 0), ("WindowLight2", 120, 138, 0.28, 0.7, 0)]),
    "world/castle/kitchen_house": dict(
        art="village/kitchen_house", sheet="village/bakery", node="KitchenHouse",
        text="Die Burgküche von aussen: das Backhaus des Nutzers mit offener Tür und einem Kessel auf dem Schild, abgewandelt von tools/make_cozy_things.py. Die Tür liegt 10,5 Pixel rechts der Mitte; darin ist Platz für einen Durchgang (world/passage/), 16 Pixel breit.",
        night=PANES + FIRE + FOLLOWS,
        feet=[("Left", -21, 47, 32, 0), ("Right", 32.5, 28, 24, 0), ("Back", -10, 69, 40, 14)], behind=(64, 18, -10, 54), smoke=(165, 80),
        lights=[("WindowLight", 116, 98, 0.28, 0.7, 0), ("FireLight", 164, 126, 0.4, 0.9, 0.1)]),
    # Hafenstadt
    "world/town/house_flat": dict(
        art="harbor/house_flat", node="HouseFlat", text="Haus mit Dachterrasse und Weinlaube. " + PAINTED, night=PANES,
        foot=(0, 77, 52), behind=(72, 16), smoke=None, lights=[("WindowLight1", 34, 117, 0.28, 0.7, 0), ("WindowLight2", 125, 117, 0.28, 0.7, 0)]),
    "world/town/house_long": dict(
        art="harbor/house_long", node="HouseLong", text="Langes Haus mit Außentreppe, rechts die Tür unter dem Sonnensegel. " + PAINTED, night=PANES,
        feet=[("CollisionShape2D", -29, 51, 46, 0), ("CollisionShape2D2", 25.5, 57, 46, 8)], behind=(100, 16, 0, 54), smoke=None,
        lights=[("WindowLight", 88, 84, 0.5, 0.7, 0)]),
    "world/town/house_corner": dict(
        art="harbor/house_corner", node="HouseCorner", text="Haus mit Hof, Olivenbaum und grünem Tor. " + PAINTED, night=PANES,
        feet=[("CollisionShape2D", -29, 51, 52, 8), ("CollisionShape2D2", 20.5, 56, 52, 0)], behind=(100, 16, -4, 60), smoke=None,
        lights=[("WindowLight1", 52, 98, 0.45, 0.7, 0), ("WindowLight2", 123, 103, 0.28, 0.6, 0)]),
    "world/town/house_terrace": dict(
        art="harbor/house_terrace", node="HouseTerrace", text="Haus mit Balkon, Blumentöpfen und Wäsche auf der Terrasse. " + PAINTED, night=PANES,
        feet=[("CollisionShape2D", 0, 84, 56, 4)], behind=(80, 18), smoke=None,
        lights=[("WindowLight1", 62, 80, 0.45, 0.65, 0), ("WindowLight2", 85, 142, 0.6, 0.65, 0)]),
    # Hafenstadt, 30.12.2026
    "world/town/house_dome": dict(
        art="harbor/house_dome", node="HouseDome", text="Rundes Haus mit blauer Kuppel. " + PAINTED_TOO, night=PANES,
        feet=[("CollisionShape2D", 0, 54, 32, 9), ("CollisionShape2D2", 0, 34, 10, 0)], behind=(50, 30), smoke=None,
        lights=[("WindowLight1", 22, 105, 0.26, 0.65, 0), ("WindowLight2", 94, 105, 0.26, 0.65, 0)]),
    "world/town/house_dome_corner": dict(
        art="harbor/house_dome_corner", node="HouseDomeCorner", text="Haus mit Dachterrasse, blauer Kuppel und Sonnensegel über der Tür. " + PAINTED_TOO, night=PANES,
        foot=(0, 83, 58), behind=(80, 20), smoke=None,
        lights=[("WindowLight1", 37, 107, 0.45, 0.7, 0), ("WindowLight2", 149, 116, 0.28, 0.6, 0)]),
    "world/town/workshop": dict(
        art="harbor/workshop", node="Workshop", text="Werkstatt der Erfinderin mit dem Loch im Dach, davor Werktisch und Schrott. " + PAINTED_TOO, night=PANES,
        feet=[("CollisionShape2D", -4.5, 87, 50, 7), ("CollisionShape2D2", 23, 48, 9, 0)], behind=(82, 14, -4.5, 57), smoke=None,
        lights=[("WindowLight1", 30, 98, 0.32, 0.7, 0), ("WindowLight2", 150, 98, 0.32, 0.7, 0)]),
    "world/town/lighthouse": dict(
        art="harbor/lighthouse", node="Lighthouse", text="Leuchtturm mit Feuerschale unter dem Dach. " + PAINTED_TOO, night=PANES,
        feet=[("CollisionShape2D", 0, 46, 24, 7), ("CollisionShape2D2", 0, 24, 8, 0)], behind=(42, 84), smoke=None,
        lights=[("WindowLight1", 48, 122, 0.24, 0.3, 0), ("WindowLight2", 48, 162, 0.24, 0.3, 0)]),
}


# Industriestadt, 31.12.2026
CITY = "Bild des Nutzers vom 31.12.2026 im Cozy-Stil"
DERIVED_FROM = CITY + ", abgewandelt von tools/cozy_city.py"
CLOCK = " Die Zeiger sind ein eigenes Kind (TownClock)."
TERRACE = dict(feet=[("CollisionShape2D", 0, 48, 44, 3.5), ("Steps", -11, 17, 3.5, 0)], behind=(46, 36), smoke=None)


def terrace(color, text, lights):
    return dict(TERRACE, art="city/terrace_" + color, sheet="city/terrace_%s_home" % color, node="Terrace" + color.capitalize(),
                text="Reihenhaus, %s Tür, 48 Pixel breit: nebeneinander ergeben sie eine Häuserzeile. Die Tür liegt 11 Pixel links der Mitte. %s." % (text, CITY if color == "red" else DERIVED_FROM),
                night=PANES, lights=lights)


HOUSES.update({
    "world/city/terrace_red": terrace("red", "rote", [("WindowLight", 69, 150, 0.32, 0.65, 0)]),
    "world/city/terrace_yellow": terrace("yellow", "gelbe", [("WindowLight", 69, 150, 0.32, 0.65, 0)]),
    "world/city/terrace_green": terrace("green", "grüne", [("WindowLight", 48, 100, 0.42, 0.5, 0)]),
    "world/city/terrace_blue": terrace("blue", "blaue", [("WindowLight", 69, 150, 0.32, 0.65, 0)]),
    "world/city/terrace_plum": terrace("plum", "violette", [("WindowLight", 69, 150, 0.32, 0.65, 0)]),
    "world/city/house_bay": dict(
        art="city/house_bay", node="HouseBay", text="Breites Reihenhaus mit Erker und grüner Tür, 88 Pixel breit, passt in die Häuserzeile. Die Tür liegt 33 Pixel links der Mitte. %s." % CITY,
        night=PANES + FOLLOWS, feet=[("CollisionShape2D", 0, 88, 48, 3), ("Bay", -6, 22, 3, 0), ("Steps", -33, 15, 2, 1)], behind=(84, 38), smoke=(160, 4),
        lights=[("WindowLight", 76, 162, 0.42, 0.7, 0)]),
    "world/city/house_plain": dict(
        art="city/house_plain", node="HousePlain", text="Breites Reihenhaus ohne Tür, 88 Pixel breit: Der Eingang liegt hinten. Passt in die Häuserzeile. %s." % CITY,
        night=PANES, feet=[("CollisionShape2D", 0, 88, 50, 0)], behind=(84, 38), smoke=None,
        lights=[("WindowLight", 88, 158, 0.34, 0.65, 0)]),
    "world/city/bakery": dict(
        art="city/bakery_sign", node="Bakery", text="Bäckerei an der Ecke, die Tür liegt 26 Pixel rechts der Mitte. %s; die Schrift setzt tools/cozy_city.py." % CITY,
        night=PANES + FOLLOWS, feet=[("CollisionShape2D", 0, 81, 48, 1.5), ("Steps", 26, 16, 2, 0)], behind=(78, 38), smoke=(29, 4),
        lights=[("WindowLight1", 60, 164, 0.6, 0.8, 0), ("WindowLight2", 134, 160, 0.28, 0.6, 0)]),
    "world/city/kiosk": dict(
        art="city/kiosk_sign", node="Kiosk", text="Zeitungsbude. %s; die Schrift setzt tools/cozy_city.py." % CITY,
        night="leuchtet sie von innen (WindowGlow, NightLight).", feet=[("CollisionShape2D", 0, 39, 16, 0)], behind=(36, 42), smoke=None,
        lights=[("WindowLight", 42, 96, 0.42, 0.8, 0)]),
    "world/city/station": dict(
        art="city/station_sign", node="Station", text="Empfangsgebäude des Bahnhofs, 128 x 108 Pixel, mit Bank und Milchkanne. %s; das Schild hängt tools/cozy_city.py auf.%s" % (CITY, CLOCK),
        night="leuchten Scheiben, Zifferblatt und die Laternen an der Tür (WindowGlow, NightLight).",
        feet=[("CollisionShape2D", 0, 124, 46, 6.5), ("Front", -10, 90, 6.5, 0)], behind=(118, 44), smoke=None, clock=(128, 87, 7, 1, 0.75),
        lights=[("LanternLight1", 93, 148, 0.4, 0.8, 0.04), ("LanternLight2", 162, 148, 0.4, 0.8, 0.04), ("WindowLight1", 46, 145, 0.28, 0.6, 0), ("WindowLight2", 209, 145, 0.28, 0.6, 0)]),
    "world/city/tram_home": dict(
        art="city/tram_sign", node="TramHome", text="Frau Funkes alte Straßenbahn, aufgebockt auf Balken, 124 x 76 Pixel, die Tür links. %s; das Schild beschriftet tools/cozy_city.py." % CITY,
        night=PANES + " HouseSmoke ist der Rauch aus dem Ofen.", feet=[("CollisionShape2D", 0, 112, 22, 0)], behind=(108, 42), smoke=None, steam=(82, 2),
        lights=[("WindowLight1", 84, 88, 0.4, 0.65, 0), ("WindowLight2", 160, 88, 0.4, 0.65, 0), ("LanternLight", 45, 84, 0.3, 0.7, 0.05)]),
    "world/city/factory_hall": dict(
        art="city/factory_hall", node="FactoryHall", ground=12, text="Fabrikhalle mit vier Giebeln, 178 x 160 Pixel, zwei Tore je 44 Pixel links und rechts der Mitte. Ort: 6 Pixel hinter der Unterkante - wer im offenen Tor steht, steht so vor der Halle. %s." % CITY,
        night="leuchten die Scheiben (WindowGlow, NightLight): Die Schicht hört nie auf.", feet=[("CollisionShape2D", 0, 177, 64, 0)], behind=None, smoke=None,
        lights=[("WindowLight1", 90, 214, 0.75, 0.55, 0), ("WindowLight2", 266, 214, 0.75, 0.55, 0)]),
    "world/city/clock_tower": dict(
        art="city/tower", node="ClockTower", ground=32, text="Der Uhrturm der Fabrik, 63 x 233 Pixel. Ort: 6 Pixel hinter der Schwelle seiner Tür - wer auf den Stufen oder in der Tür steht, steht so vor dem Turm.%s %s; das Kreuz auf dem Dach ist gekürzt." % (CLOCK, CITY),
        night="leuchten Zifferblatt und Scheiben (WindowGlow, NightLight).", feet=[("CollisionShape2D", 0, 60, 30, 4)], behind=None, smoke=None, clock=(62.5, 170, 13.2, 1.5, 1),
        lights=[("DialLight", 63, 170, 0.8, 0.7, 0), ("WindowLight", 63, 330, 0.36, 0.5, 0)]),
    "world/city/gate_arch": dict(
        art="city/gate_sign", node="GateArch", text="Das Fabriktor: zwei Pfeiler, 59 Pixel frei, die Flügel stehen offen, darüber das Schild. Die Schranke ist eine eigene Szene. %s; die Schrift setzt tools/cozy_city.py." % CITY,
        night="leuchten die beiden Kugeln (WindowGlow, NightLight).",
        feet=[("CollisionShape2D", -39.5, 20, 9, 0), ("CollisionShape2D2", 39.5, 20, 9, 0), ("WingLeft", -26, 7, 7, 4), ("WingRight", 26, 7, 7, 4)],
        behind=[(60, 20, 0, 46), (18, 58, -39.5, 14), (18, 58, 39.5, 14)], smoke=None,
        lights=[("LampLight1", 21, 18, 0.95, 0.85, 0.03), ("LampLight2", 178, 18, 0.95, 0.85, 0.03)]),
})


def number(value):
    """Auf Viertelpixel gerundet, ohne überflüssige Nullen."""
    value = round(value * 4) / 4
    return str(int(value)) if value == int(value) else str(value)


def measured_foot(art):
    """Breite und Mitte aus dem unteren Drittel, wo das Haus steht; Tiefe knapp drei Viertel der Höhe."""
    there = np.asarray(art)[..., 3] > 0
    high, wide = there.shape
    lower = there[high * 2 // 3:].mean(0) > 0.6
    if not lower.any():
        lower = there.any(0)
    left, right = np.flatnonzero(lower)[[0, -1]]
    return ((left + right + 1) / 2 - wide // 2) / 2, round((right + 1 - left) / 2) - 4, round(high / 2 * 0.72 / 2) * 2


def measured_lights(glow):
    """Je leuchtender Scheibe ein Licht in ihrer Mitte; was näher als 14 Bildpunkte beieinander liegt, ist eine."""
    if glow is None:
        return []
    groups = []
    for y, x in zip(*np.nonzero(np.asarray(glow)[..., 3] > 0)):
        near = [g for g in groups if (np.hypot(g[:, 0] - x, g[:, 1] - y) < 14).any()]
        merged = np.vstack([np.array([[x, y]])] + near)
        groups = [g for g in groups if not any(g is n for n in near)] + [merged]
    lights = []
    for i, g in enumerate(sorted(groups, key=lambda g: (g[:, 1].mean(), g[:, 0].mean()))):
        if len(g) >= 6:
            lights.append(("WindowLight%d" % (len(lights) + 1), round(g[:, 0].mean()), round(g[:, 1].mean()), round(0.2 + len(g) / 1200, 2), 0.7, 0))
    return lights


def scene(house):
    art = Image.open(ART + house["art"] + ".png").convert("RGBA")
    sheet = ART + house.get("sheet", house["art"])
    glow = Image.open(sheet + "_glow.png").convert("RGBA") if os.path.exists(sheet + "_glow.png") else None
    embers = os.path.exists(sheet + "_embers.png")
    wide, high = art.size
    if house.get("feet"):
        feet = house["feet"]
    else:
        feet = [("CollisionShape2D",) + tuple(house["foot"] or measured_foot(art)) + (0,)]
    middle, foot_wide = feet[0][1:3]
    foot_deep = max(deep + lift for _, _, _, deep, lift in feet)
    if len(feet) > 1:
        middle = 0
    hidden = house["behind"]
    if hidden is not None:
        hidden = hidden if isinstance(hidden, list) else [hidden or (foot_wide - 4, round((high / 2 - foot_deep) * 0.85))]
        hidden = [area if len(area) == 4 else tuple(area) + (middle, foot_deep) for area in hidden]
    lights = measured_lights(glow) if house["lights"] is None else house["lights"]
    ground = house.get("ground", 0)
    left, top = -(wide // 2), ground - high

    def place(x, y):
        return "Vector2(%s, %s)" % (number((x + left) / 2), number((y + top) / 2))

    lines = ["[gd_scene format=3]", "",
             '[ext_resource type="Texture2D" path="res://%s%s.png" id="1_image"]' % (ART, house["art"])]
    if hidden:
        lines.append('[ext_resource type="PackedScene" path="res://components/see_through/see_through.tscn" id="2_see_through"]')
    if glow:
        lines.append('[ext_resource type="Texture2D" path="res://%s_glow.png" id="3_glow"]' % sheet)
    if glow or embers:
        lines.append('[ext_resource type="Script" path="res://components/window_glow/window_glow.gd" id="4_window_glow"]')
    if lights:
        lines.append('[ext_resource type="PackedScene" path="res://components/night_light/night_light.tscn" id="5_light"]')
    if house["smoke"]:
        lines.append('[ext_resource type="PackedScene" path="%s" id="6_smoke"]' % SMOKE)
    if house.get("steam"):
        lines.append('[ext_resource type="PackedScene" path="res://world/city/house_smoke.tscn" id="6_steam"]')
    if embers:
        lines.append('[ext_resource type="Texture2D" path="res://%s_embers.png" id="7_embers"]' % sheet)
    if house.get("clock"):
        lines += ['[ext_resource type="PackedScene" path="res://world/town_clock/town_clock.tscn" id="8_clock"]',
                  '[ext_resource type="PackedScene" path="res://components/mission_condition/mission_condition.tscn" id="9_condition"]']
    ids = ["foot" if len(feet) == 1 else "foot_%d" % (i + 1) for i in range(len(feet))]
    for name, (_, _, foot_w, foot_d, _) in zip(ids, feet):
        lines += ["", '[sub_resource type="RectangleShape2D" id="RectangleShape2D_%s"]' % name, "size = Vector2(%s, %s)" % (number(foot_w), number(foot_d))]
    if glow or embers:
        lines += ["", '[sub_resource type="CanvasItemMaterial" id="CanvasItemMaterial_unshaded"]', "light_mode = 1"]
    names = ["behind" if i == 0 else "behind_%d" % (i + 1) for i in range(len(hidden or []))]
    for name, area in zip(names, hidden or []):
        lines += ["", '[sub_resource type="RectangleShape2D" id="RectangleShape2D_%s"]' % name, "size = Vector2(%s, %s)" % (number(area[0]), number(area[1]))]
    made = MADE if hidden else MADE.replace("; wer hinter dem Dach steht, bleibt zu sehen (Kind SeeThrough)", "")
    lines += ["", '[node name="%s" type="StaticBody2D"]' % house["node"],
              'editor_description = "%s %s%s Abschalten: Knoten löschen."' % (house["text"], made, house["night"]),
              "collision_mask = 0", ""]
    for name, (node, x, _, foot_d, lift) in zip(ids, feet):
        lines += ['[node name="%s" type="CollisionShape2D" parent="."]' % node,
                  "position = Vector2(%s, %s)" % (number(x), number(ground / 2 - lift - foot_d / 2)), 'shape = SubResource("RectangleShape2D_%s")' % name, ""]
    lines += ['[node name="Image" type="Sprite2D" parent="."]', "scale = Vector2(0.5, 0.5)", 'texture = ExtResource("1_image")',
              "centered = false", "offset = Vector2(%d, %d)" % (left, top), ""]
    if glow:
        lines += ['[node name="WindowGlow" type="Sprite2D" parent="."]', 'material = SubResource("CanvasItemMaterial_unshaded")',
                  "scale = Vector2(0.5, 0.5)", 'texture = ExtResource("3_glow")', "centered = false", "offset = Vector2(%d, %d)" % (left, top),
                  'script = ExtResource("4_window_glow")', ""]
    if embers:
        lines += ['[node name="Embers" type="Sprite2D" parent="."]', 'material = SubResource("CanvasItemMaterial_unshaded")',
                  "scale = Vector2(0.5, 0.5)", 'texture = ExtResource("7_embers")', "centered = false", "offset = Vector2(%d, %d)" % (left, top),
                  'script = ExtResource("4_window_glow")', "strength = 1.0", "day_strength = 1.0", ""]
    if hidden:
        lines += ['[node name="SeeThrough" parent="." instance=ExtResource("2_see_through")]']
        for i, (name, (_, deep, x, y)) in enumerate(zip(names, hidden)):
            lines += ["", '[node name="CollisionShape2D%s" type="CollisionShape2D" parent="SeeThrough"]' % ("" if i == 0 else i + 1),
                      "position = Vector2(%s, %s)" % (number(x), number(-y - deep / 2)), 'shape = SubResource("RectangleShape2D_%s")' % name]
    else:
        lines.pop()
    for name, x, y, size, energy, flicker in lights:
        lines += ["", '[node name="%s" parent="." instance=ExtResource("5_light")]' % name, "position = " + place(x, y),
                  "color = Color(1, 0.56, 0.28, 1)" if name.startswith("FireLight") else "color = Color(1, 0.72, 0.42, 1)",
                  "texture_scale = %s" % size, "full_energy = %s" % energy]
        if flicker:
            lines.append("flicker = %s" % flicker)
    if house["smoke"]:
        lines += ["", '[node name="ChimneySmoke" parent="." instance=ExtResource("6_smoke")]', "modulate = Color(1.3, 1.3, 1.3, 0.55)",
                  "position = " + place(*house["smoke"]), "scale = Vector2(0.38, 0.38)", "amount = 9"]
    if house.get("steam"):
        lines += ["", '[node name="HouseSmoke" parent="." instance=ExtResource("6_steam")]', "position = " + place(*house["steam"])]
    if house.get("clock"):
        x, y, radius, hours, minutes = house["clock"]
        lines += ["", '[node name="TownClock" parent="." instance=ExtResource("8_clock")]',
                  'editor_description = "Die Zeiger (L4c): fünf vor sechs, bis alle Feierabend haben. Abschalten: Knoten löschen."',
                  "position = " + place(x, y), "radius = %s" % radius]
        if (hours, minutes) != (1.5, 1):
            lines.append("widths = Vector2(%s, %s)" % (hours, minutes))
        lines += ["", '[node name="Condition" parent="TownClock" instance=ExtResource("9_condition")]', 'mission_id = &"mice"']
    return "\n".join(lines) + "\n"


def main():
    if not os.path.isdir(ART):
        sys.exit("Bitte im Projektordner starten - dort, wo assets/ und world/ liegen.")
    wanted = sys.argv[1:]
    unknown = [w for w in wanted if not any(path.endswith("/" + w) for path in HOUSES)]
    if unknown:
        sys.exit("Kein Haus in HOUSES: " + ", ".join(unknown))
    for path, house in HOUSES.items():
        if path.split("/")[-1] in wanted:
            with open(path + ".tscn", "w", encoding="utf-8", newline="\n") as file:
                file.write(scene(house))
            print("geschrieben: %s.tscn" % path)
        elif not wanted:
            art = Image.open(ART + house["art"] + ".png").convert("RGBA")
            sheet = ART + house.get("sheet", house["art"]) + "_glow.png"
            glow = Image.open(sheet).convert("RGBA") if os.path.exists(sheet) else None
            print("%-28s %d x %d Bildpunkte" % (path, *art.size))
            print("    Fuß    eingetragen %s, gemessen %s" % (house.get("feet") or house["foot"], tuple(float(v) for v in measured_foot(art))))
            for light in measured_lights(glow):
                print("    Licht  gemessen %s" % (tuple(v if isinstance(v, str) else float(v) for v in light),))


if __name__ == "__main__":
    main()
