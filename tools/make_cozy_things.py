# make_cozy_things.py - setzt kleine Dinge im Cozy-Stil in ihre Szenen ein (29.12.2026).
#
# Für Häuser gibt es make_cozy_house.py, für alles andere dieses Skript: Fässer, Zäune, Möbel, Truhen, Hebel.
# Die Bilder kommen von tools/fit_images.py und liegen in assets/cozy/. Drei Schritte:
#   1. Abgeleitete Bilder (DERIVED): was niemand eigens malen muss - der umgelegte Hebel, die gedrückte Platte,
#      das offene Fass, der leere Wagen, der lange Zaun und das Gatter aus einem gemalten Stück, offene Türen.
#   2. Szenen (SCENES): Getauscht werden nur Bild, Lage und Fuß. Alles andere bleibt, auch was von Hand
#      geändert ist. Die Knoten behalten ihre Namen, darum stehen die Dinge in den Leveln weiter an ihrem Platz.
#   3. Skins (SKINS) in data/skins/: Dinge mit zwei Zuständen, etwa Truhe zu und offen.
# Der Ort einer Szene ist wie bisher die Mitte ihrer Unterkante, 2 Bildpunkte sind 1 Pixel der Welt.
#
# Aufruf im Projektordner:
#   python3 tools/make_cozy_things.py                       alles, was unten steht
#   python3 tools/make_cozy_things.py barrel_apple lever    nur diese Szenen, Skins oder abgeleiteten Bilder
# Ein neues Ding: fit_images laufen lassen, unten eine Zeile dazu, aufrufen, Godot öffnen.
# Braucht Python 3 mit numpy und Pillow.
import os
import re
import sys

import numpy as np
from PIL import Image

import cozy_city
from cozy_paint import ART, INK, ellipse, empty, load, paint, polygon, rgb, stamp
from fit_images import fit, halve

# Szene: Bild in assets/cozy/, Fuß in Pixeln der Welt (Breite, Tiefe) oder None, wenn er bleibt, dazu auf Wunsch
# der Knoten mit dem Bild (sonst Image) und die Mitte des Bilds in Bildpunkten vom linken Rand (sonst die halbe Breite).
SCENES = {
    # Dorf
    "world/village/barrel_apple": dict(art="village/barrel_apple", foot=(14, 8)),
    "world/village/barrel_cabbage": dict(art="village/barrel_cabbage", foot=(14, 8)),
    "world/village/barrel_fish": dict(art="village/barrel_fish", foot=(14, 8)),
    "world/village/barrel_flour": dict(art="village/barrel_flour", foot=(14, 8)),
    "world/village/crate_bread": dict(art="village/crate_bread", foot=(16, 8)),
    "world/village/crate_carrot": dict(art="village/crate_carrot", foot=(16, 8)),
    "world/village/crate_beet": dict(art="village/crate_beet", foot=(16, 8)),
    "world/village/stall_light": dict(art="village/stall_light", foot=None),
    "world/village/stall_dark": dict(art="village/stall_dark", foot=None),
    "world/village/counter": dict(art="village/counter", foot=(48, 10)),
    "world/village/anvil": dict(art="village/anvil", foot=(14, 7)),
    "world/village/furnace": dict(art="village/furnace", foot=(28, 14)),
    "world/village/weapon_rack": dict(art="village/weapon_rack", foot=(26, 6)),
    "world/village/sword_rack": dict(art="village/sword_rack", foot=(26, 6)),
    "world/village/hay_bale": dict(art="village/hay_bale", foot=(24, 11)),
    "world/village/woodpile": dict(art="village/woodpile", foot=(25, 9)),
    "world/village/chopping_block": dict(art="village/chopping_block", foot=(13, 7)),
    "world/village/scarecrow": dict(art="village/scarecrow", foot=(6, 4)),
    "world/village/laundry": dict(art="village/laundry", foot=None),
    "world/village/laundry_full": dict(art="village/laundry_full", foot=None),
    "world/village/lantern": dict(art="village/lantern", foot=(5, 4), middle=6),
    "world/village/fence": dict(art="village/fence_short", foot=(16, 6)),
    "world/village/fence_long": dict(art="village/fence_long", foot=(48, 6)),
    "world/village/fence_post": dict(art="village/fence_side", foot=(4, 16)),
    "world/village/fence_end_left": dict(art="village/fence_end_left", foot=(8, 6)),
    "world/village/fence_end_right": dict(art="village/fence_end_right", foot=(8, 6)),
    "world/hide_spot/hiding_barrel": dict(art="village/barrel_open", foot=(13, 8)),
    "world/hoard/dragon_nest": dict(art="village/nest", foot=None),
    # Innenräume
    "world/interior/bed_blue": dict(art="interior/bed_blue", foot=(16, 27)),
    "world/interior/bed_red": dict(art="interior/bed_red", foot=(16, 27)),
    "world/interior/bed_patched": dict(art="interior/bed_patched", foot=(16, 27)),
    "world/interior/cabinet": dict(art="interior/cabinet", foot=(16, 10)),
    "world/interior/shelf": dict(art="interior/shelf", foot=(26, 10)),
    "world/interior/bookshelf": dict(art="interior/bookshelf", foot=(26, 10)),
    "world/interior/dresser": dict(art="interior/dresser", foot=(26, 10)),
    "world/interior/plant": dict(art="interior/plant", foot=(12, 8)),
    "world/interior/table_long": dict(art="interior/table_long", foot=(46, 14)),
    "world/interior/table_small": dict(art="interior/table_small", foot=(19, 12)),
    "world/interior/chair": dict(art="interior/chair", foot=(10, 6)),
    "world/interior/chair_right": dict(art="interior/chair_right", foot=(10, 6)),
    "world/interior/trunk": dict(art="interior/trunk", foot=(18, 8)),
    "world/interior/jug": dict(art="interior/jug", foot=(9, 6)),
    "world/interior/straw_mat": dict(art="interior/straw_mat", foot=None),
    "world/interior/curtain_wide": dict(art="interior/curtain_wide", foot=None),
    "world/interior/curtain_small": dict(art="interior/curtain_small", foot=None),
}

# Antike, 30.12.2026. foot darf hier vier Zahlen haben: Breite, Tiefe, Mitte, Vorderkante über der Unterkante;
# behind ist bei Bäumen die Fläche hinter der Krone (Breite, Höhe, Mitte), sie beginnt über dem Fuß.
TODAY = "30.12.2026"
SCENES.update({path: dict(entry, day=TODAY) for path, entry in {
    "world/town/stall_blue": dict(art="harbor/stall_blue", foot=(36, 11)),
    "world/town/stall_green": dict(art="harbor/stall_green", foot=(36, 11)),
    "world/town/stall_red": dict(art="harbor/stall_red", foot=(36, 11)),
    "world/town/stall_yellow": dict(art="harbor/stall_yellow", foot=(36, 11)),
    "world/town/basket_figs": dict(art="harbor/basket_figs", foot=(14, 8)),
    "world/town/basket_fruit": dict(art="harbor/basket_fruit", foot=(14, 8)),
    "world/ammo_basket/ammo_basket": dict(art="harbor/basket_gears", foot=(16, 8)),
    "world/ammo_basket/kunai_basket": dict(art="harbor/basket_kunai", foot=None),
    "world/town/fountain_face": dict(art="harbor/fountain_face", foot=(34, 28)),
    "world/town/lion_statue": dict(art="harbor/lion_statue", foot=(26, 16)),
    "world/town/well_arch": dict(art="harbor/well_arch", foot=(30, 18)),
    "world/town/basin": dict(art="harbor/basin", foot=(34, 24)),
    "world/town/tree_olive": dict(art="harbor/tree_olive", foot=(18, 7), behind=(41, 34)),
    "world/town/tree_pine": dict(art="harbor/tree_pine", foot=(11, 6), behind=(42, 38)),
    "world/town/tree_round": dict(art="harbor/tree_round", foot=(10, 6), behind=(32, 31)),
    "world/town/palm": dict(art="harbor/palm", foot=(10, 6), middle=29, behind=(30, 34, 3)),
    "world/town/palm_dark": dict(art="harbor/palm_dark", foot=(10, 6), middle=46, behind=(30, 35, -3)),
    "world/town/palm_group": dict(art="harbor/palm_group", foot=(27, 9, 1), behind=(46, 36)),
    "world/town/palm_group_wide": dict(art="harbor/palm_group_wide", foot=(46, 10), behind=(50, 26)),
    "world/town/agave": dict(art="harbor/agave", foot=None),
    "world/town/agave_wide": dict(art="harbor/agave_wide", foot=None),
    "world/town/sprout": dict(art="harbor/sprout", foot=None),
    "world/town/sprout_small": dict(art="harbor/sprout_small", foot=None),
    "world/town/cushion_bush": dict(art="harbor/cushion_bush", foot=(14, 7)),
    "world/town/rock_big": dict(art="harbor/rock_big", foot=(30, 18)),
    "world/town/rock_round": dict(art="harbor/rock_round", foot=(28, 16)),
    "world/town/rock_tall": dict(art="harbor/rock_tall", foot=(30, 20)),
    "world/town/rock_wide": dict(art="harbor/rock_wide", foot=(56, 26)),
    "world/town/rock_small_a": dict(art="harbor/rock_small_a", foot=(14, 8)),
    "world/town/rock_small_b": dict(art="harbor/rock_small_b", foot=(16, 8)),
    "world/town/rock_small_c": dict(art="harbor/rock_small_c", foot=(14, 8, 2)),
    "world/town/owl_statue": dict(art="harbor/owl_statue", foot=(21, 10)),
    "world/town/fire_bowl": dict(art="harbor/fire_bowl", foot=None),
    "world/town/fish_net": dict(art="harbor/fish_net", foot=None),
    "world/town/ship": dict(art="harbor/ship_afloat", foot=(84, 26, 1, 2), lift=14),
    "world/town/ship_left": dict(art="harbor/ship_afloat_left", foot=(84, 26, -1, 2), lift=14),
    "world/town/rowboat": dict(art="harbor/rowboat_afloat", foot=(34, 11, 0, 2), lift=4),
    "world/town/moored_boat": dict(art="harbor/rowboat_afloat", foot=None, lift=4),
    "world/town/crane_bare": dict(art="harbor/crane_right", foot=(19, 9), middle=28),
    "world/town/stadium": dict(art="harbor/stadium_clean", foot=None),
    "world/town/stadium_open": dict(art="harbor/stadium_open", foot=None),
    "world/town/cyclops_cave_big": dict(art="harbor/cave", foot=None, lift=2),
    "world/town/temple_stairs": dict(art="harbor/temple_stairs", foot=None),
    "world/temple/column": dict(art="harbor/column", foot=(16, 10)),
    "world/temple/candle": dict(art="harbor/candle", foot=None),
    "world/throw_target/throw_target": dict(art="harbor/target", foot=None, node="Disc"),
}.items()})

# Zeitkapsel und Industriestadt, 31.12.2026. glow: Das Nachtblatt NAME_glow.png kommt an den Knoten WindowGlow.
# Von einer Mauer, die nach hinten läuft, sieht man die Krone von oben und vorn den letzten Pfeiler.
TODAY = "31.12.2026"
FROM_CITY = dict(day=TODAY, made="Aus Bildern des Nutzers vom %s abgeleitet, siehe tools/cozy_city.py." % TODAY)
SCENES.update({path: dict(entry, day=TODAY) for path, entry in {
    "world/capsule/shelf": dict(art="capsule/shelf", foot=None),
    "world/capsule/seat": dict(art="capsule/seat", foot=(16, 8)),
    "world/capsule/switch_panel": dict(art="capsule/switch_panel", foot=None),
    "world/capsule/trader_hatch": dict(art="capsule/trader_hatch", foot=(46, 6)),
    "world/capsule/water_tank": dict(art="capsule/water_tank", foot=(20, 9)),
    "world/capsule/workbench_covered": dict(art="capsule/workbench_covered", foot=(48, 14)),
    "world/capsule/dais": dict(art="capsule/dais", foot=None),
    "world/capsule/floor_hatch": dict(art="capsule/floor_hatch", foot=None),
    "world/capsule/ceiling_lamp": dict(art="capsule/lamp", foot=None, glow=True),
    "world/capsule/capsule_console": dict(art="capsule/console_base", foot=None, node="Base"),
    "world/capsule/time_window": dict(art="capsule/window_frame", foot=None, node="Frame"),
    "world/companion_place/bear_place": dict(art="capsule/bear_cushion", foot=None),
    "world/companion_place/wolf_place": dict(art="capsule/wolf_basket", foot=None),
    "world/workbench/workbench": dict(art="capsule/workbench", foot=(48, 14)),
    "world/city/chimney": dict(art="city/chimney", foot=(26, 14)),
    "world/city/buffer_stop": dict(art="city/buffer_stop", foot=(22, 8)),
    "world/city/bench": dict(art="city/bench", foot=(31, 6)),
    "world/city/mailbox": dict(art="city/mailbox", foot=(12, 7)),
    "world/city/oil_barrel": dict(art="city/oil_barrel", foot=(14, 8)),
    "world/city/coal_heap": dict(art="city/coal_heap", foot=(42, 14, 0, 3)),
    "world/city/empty_bed": dict(art="city/empty_bed", foot=(38, 16, 0, 3)),
    "world/city/manhole": dict(art="city/manhole", foot=None),
    "world/city/luggage": dict(art="city/luggage", foot=(26, 8)),
}.items()})
SCENES.update({path: dict(FROM_CITY, **entry) for path, entry in {
    "world/city/city_crate": dict(art="city/crate_takt", foot=(20, 10)),
    "world/city/gas_lamp": dict(art="city/gas_lamp", foot=(7, 5), glow=True),
    "world/city/street_clock": dict(art="city/street_clock", foot=(9, 6), glow=True),
    "world/city/factory_wall_side": dict(art="city/factory_wall_side", foot=(13, 124)),
    "world/city/iron_fence_side": dict(art="city/iron_fence_side", foot=(5, 64)),
    "world/city/scrap_fence_side": dict(art="city/scrap_fence_side", foot=(5, 64)),
}.items()})

# Zäune und Mauern zum Aneinandersetzen (components/strip_view): Bild und Tiefe des Fußes; wie lang, sagt weiter length.
STRIPS = {
    "world/city/factory_wall": dict(art="city/factory_wall_strip", deep=9),
    "world/city/scrap_fence": dict(art="city/scrap_fence_strip", deep=6),
    "world/city/iron_fence": dict(art="city/iron_fence_strip", deep=5),
}

# Skin in data/skins/: Bild für aus und für an - None: dann ist nichts zu sehen -, dazu, wie viele Pixel der Welt
# die Unterkante unter dem Ort liegt. Beide Bilder bekommen denselben Rahmen, unten und in der Mitte bündig.
SKINS = {
    "chest_small": ("props/chest_small_closed", "props/chest_small_open", 7),
    "chest_big": ("props/chest_big_closed", "props/chest_big_open", 8),
    "time_anchor": ("props/time_anchor_off", "props/time_anchor_on", 8),
    "cooling_system": ("props/cooling_jar", "props/cooling_jar_full", 8),
    "lever": ("props/lever_off", "props/lever_on", 7),
    "pressure_plate": ("props/pressure_plate", "props/pressure_plate_down", 7.5),
    "door_wood": ("props/door_wood", None, 8),
    "gate_bars": ("props/gate_bars", None, 8),
    "sign_post": ("props/sign_post", "props/sign_post", 7),
    "owl_idol": ("harbor/owl_idol", "harbor/owl_idol_empty", 6),
    "crate": ("props/crate", None, 8),
    "pot": ("props/pot", None, 8),
    "rock": ("props/rock", None, 8),
    "barrel": ("village/barrel_closed", None, 0),
    "pen_gate": ("village/pen_gate_closed", "village/pen_gate_open", None),
    "storage_chest": ("capsule/chest_closed", "capsule/chest_open", 0),
    "time_console": ("capsule/crystal", "capsule/crystal", 6),
}
GATE_FRAME = (76, 126, 28, -13)     # Gatter am Pferch: Rahmen und Lage in Bildpunkten, siehe pen_gate()


# --- Abgeleitete Bilder --------------------------------------------------------------------------
def lever(way):
    """Der Hebel mit farbigem Knauf: rot aus, blau an. Umgelegt ist er gespiegelt."""
    image = load("props/lever")
    knob = {"off": ("e0604a", "b03a34"), "on": ("66c4dc", "2f7fa8")}[way]
    top = image[:5, :5]
    wood = (top[..., 3] > 0) & (top[..., :3].astype(int).sum(-1) > 60)
    light = wood & (np.add.outer(np.arange(5), np.arange(5)) < 5)
    paint(top, wood, rgb(knob[1]))
    paint(top, light, rgb(knob[0]))
    return image if way == "off" else image[:, ::-1]


def plate_down():
    """Die Platte steht jemandem unter den Füßen: Der Stein in der Mitte sinkt ein, seine Vorderkante verschwindet."""
    image = load("props/pressure_plate")
    out = image.copy()
    out[7:21, 7:27] = image[4:18, 7:27]
    out[7:21, 7:27, :3] = (out[7:21, 7:27, :3] * 0.86).astype(np.uint8)
    for row, color in ((4, "2e2a36"), (5, "3b3844"), (6, "4b4a54")):
        paint(out[row:row + 1], np.pad(np.ones((1, 20), bool), ((0, 0), (7, out.shape[1] - 27))), rgb(color))
    paint(out[20:22], np.pad(np.ones((2, 20), bool), ((0, 0), (7, out.shape[1] - 27))), rgb("6f736d"))
    return out


def barrel_open():
    """Aus dem Fass mit Deckel eins zum Hineinklettern."""
    image = load("village/barrel_closed")
    hole = ellipse(image, 17.5, 11.2, 12, 7.6)
    ys, xs = np.mgrid[:image.shape[0], :image.shape[1]]
    paint(image, hole, rgb("21131b"))
    wall = hole & ~ellipse(image, 17.5, 16.4, 13.2, 8.4)       # die Rückwand, vom Rand bis ins Dunkle
    paint(image, wall, rgb("6d3c2a"))
    paint(image, wall & (xs > 22), rgb("83492f"))
    paint(image, wall & np.isin(xs, (9, 14, 20, 26)), rgb("4a2622"))
    paint(image, wall & (np.roll(~hole, 1, 0) & hole), rgb("4a2622"))      # Schatten unter dem Rand
    paint(image, hole & ~wall & np.roll(wall, 1, 0), rgb("3a1f20"))
    return image


def cart_emptied():
    """Der Heuwagen ohne Heu, damit er vor und nach dem Beladen derselbe Wagen ist. Schaut nach links wie sein Vorbild."""
    image = load("village/cart_loaded")
    out = image.copy()
    out[polygon(image, [(31, 16), (31, 4), (61, 0), (61, 6.5), (32, 17.5)])] = 0        # Heu über der hinteren Bordwand
    out[polygon(image, [(71, 0), (90, 0), (90, 10), (84, 12.5), (71.5, 5.5)])] = 0      # und über der rechten
    inside = [(31, 17), (62, 5.5), (71, 5.5), (83.5, 13), (50, 27), (44, 31.5), (31, 24.5)]
    paint(out, polygon(image, inside), rgb("5b3129"))                                   # Boden
    paint(out, polygon(image, [(31, 17), (62, 5.5), (62, 15.5), (36, 26.5), (31, 24.5)]), rgb("8a4d35"))     # hintere Wand
    paint(out, polygon(image, [(62, 5.5), (71, 5.5), (83.5, 13), (72, 18.5), (62, 15.5)]), rgb("6f3d2d"))    # rechte Wand
    ys, xs = np.mgrid[:image.shape[0], :image.shape[1]]
    slope = ys + 0.5 + (xs + 0.5 - 31) * 11.5 / 31          # auf der hinteren Wand gleich hoch
    back = polygon(image, [(31, 17), (62, 5.5), (62, 15.5), (36, 26.5), (31, 24.5)])
    paint(out, back & (np.abs(slope - 22.6) < 0.5), rgb("5f3329"))
    paint(out, back & (np.abs(slope - 26.4) < 0.7), rgb("472623"))
    side = polygon(image, [(62, 5.5), (71, 5.5), (83.5, 13), (72, 18.5), (62, 15.5)])
    paint(out, side & (np.abs(xs - 62) < 1), rgb("472623"))
    floor = polygon(image, inside) & ~back & ~side
    paint(out, floor & (np.mod(np.round(slope), 5) == 0), rgb("472623"))
    for x, y in ((47, 23), (48, 23), (49, 22), (56, 20), (57, 20), (52, 25), (64, 18), (65, 17), (43, 27), (60, 22)):
        out[y, x, :3] = rgb("e0a03c")                       # ein paar Halme bleiben liegen
    # Oberkante der hinteren und der rechten Wand neu ziehen
    for x in range(31, 62):
        y = int(round(17 - (x - 31) * 11.5 / 31))
        out[y - 1, x] = INK + (255,)
        out[y, x] = rgb("d48a50") + (255,)
        out[y + 1, x] = rgb("a55f3f") + (255,)
    for x in range(71, 84):
        y = int(round(5.5 + (x - 71) * 7.5 / 12.5))
        out[y - 1, x] = INK + (255,)
        out[y, x] = rgb("b8714a") + (255,)
        out[y + 1, x] = rgb("8a4d35") + (255,)
    return out


def fence_parts():
    """Pfosten und Riegel aus dem gemalten Stück: drei Pfosten, 23 Bildpunkte auseinander."""
    fence = load("village/fence")
    posts = [fence[:, 5 + 23 * i:13 + 23 * i] for i in range(3)]
    rails = [np.insert(fence[:, 13 + 23 * i:28 + 23 * i], 7, fence[:, 20 + 23 * i], axis=1) for i in range(2)]
    return posts, rails


def fence_strip(pattern):
    """Setzt einen Zaun aus Pfosten (0 bis 2) und Riegeln ("a", "b") zusammen; "a<" ist die linke, "a>" die rechte Hälfte."""
    posts, rails = fence_parts()
    pieces = []
    for part in pattern.split():
        if part.isdigit():
            pieces.append(posts[int(part)])
        else:
            rail = rails["ab".index(part[0])]
            pieces.append(rail if len(part) == 1 else rail[:, :8] if part[1] == "<" else rail[:, 8:])
    return np.concatenate(pieces, axis=1)


def rail_from_above(high):
    """Ein Riegel, der nach hinten läuft: von oben gesehen ein senkrechter Balken."""
    beam = empty(high, 6)
    beam[..., 3] = 255
    for column, color in enumerate((INK, rgb("e2964f"), rgb("c67a42"), rgb("b46a3d"), rgb("7c4038"), INK)):
        beam[:, column, :3] = color
    beam[3::11, 2:4, :3] = rgb("a65f3c")        # Maserung
    beam[8::13, 1, :3] = rgb("c67a42")
    return beam


def fence_side(high=58, step=32):
    """Zaun, der von vorn nach hinten läuft: ein Pfosten und der Riegel bis zum nächsten, step Bildpunkte dahinter."""
    post = load("village/fence_post")
    out = empty(high, 10)
    stamp(out, rail_from_above(step), 2, high - 18 - step)
    stamp(out, post, 1, high - post.shape[0])
    return out


def pen_gate(is_open):
    """Das Gatter am Schafpferch, 48 Pixel der Welt breit. Zu: im Zaun, mit Eisenbändern und Riegel. Offen: nach
    außen geschwenkt, die Angel am hinteren Pfosten. Der Rahmen steht in GATE_FRAME; Ort ist die Mitte des Gatters."""
    wide, high, right, down = GATE_FRAME
    out = empty(high, wide)
    x0, y0 = wide // 2 - right, high // 2 - down            # der Ort des Gatters im Rahmen
    if is_open:
        panel = fence_strip("0 a 1 b 2")
        stamp(out, panel, x0 - 4, y0 - 48 - panel.shape[0] + 4)
        return out
    piece = fence_side()
    for base in (-16, 16, 48):
        stamp(out, piece, x0 - 5, y0 + base - piece.shape[0])
    for y, metal in ((-44, True), (-6, False), (26, True)):
        band = empty(6, 12)
        band[..., 3] = 255
        band[..., :3] = INK
        band[1:5, 1:11, :3] = rgb("7d828c") if metal else rgb("e9ab4c")
        band[1:2, 1:11, :3] = rgb("b9bec4") if metal else rgb("ffd98a")
        band[4:5, 1:11, :3] = rgb("565a66") if metal else rgb("b9752f")
        stamp(out, band, x0 - 6, y0 + y)
    return out


def jester_hut_open():
    """Die Hütte des Narren mit offener Tür: Dort geht es hinein."""
    image = load("village/jester_hut")
    ys, xs = np.mgrid[:image.shape[0], :image.shape[1]]
    arch = np.where(np.abs(xs - 74.5) <= 10, 140 - 8 * np.sqrt(np.clip(1 - ((xs - 74.5) / 10.5) ** 2, 0, 1)), 999)
    hole = (xs >= 65) & (xs <= 84) & (ys >= arch) & (ys <= 160)
    paint(image, hole, rgb("1c1320"))
    paint(image, hole & (ys >= 155), rgb("3a2426"))             # ein Streifen Boden im Licht
    paint(image, hole & (ys >= 158), rgb("553430"))
    leaf = hole & (xs <= 69)                                    # die Tür steht nach innen offen
    paint(image, leaf, rgb("7a4330"))
    paint(image, leaf & (xs == 67), rgb("5a3029"))
    paint(image, hole & (xs == 70), INK)
    paint(image, leaf & np.isin(ys, (144, 145, 154, 155)), rgb("3a3340"))
    return image


def kitchen_house():
    """Die Burgküche: das Backhaus mit offener Tür und einem Kessel auf dem Schild."""
    image = load("village/bakery")
    ys, xs = np.mgrid[:image.shape[0], :image.shape[1]]
    hole = (xs >= 107) & (xs <= 125) & (ys >= 121) & (ys <= 152)
    paint(image, hole, rgb("1c1320"))
    paint(image, hole & (ys >= 146), rgb("3a2426"))
    paint(image, hole & (ys >= 150), rgb("553430"))
    leaf = hole & (xs <= 111)
    paint(image, leaf, rgb("7a4330"))
    paint(image, leaf & (xs == 109), rgb("5a3029"))
    paint(image, hole & (xs == 112), INK)
    paint(image, leaf & np.isin(ys, (128, 129, 145, 146)), rgb("3a3340"))
    paint(image, (xs >= 82) & (xs <= 94) & (ys >= 111) & (ys <= 121), rgb("9a5636"))       # Brezel weg, Kessel hin
    pot = ("...ooooooo..", "..oSsSSsSo..", ".ohSSSsSSko.", ".ohhkkkkkko.", ".ohkkkkkko..", "..okkkkkko..", "...oooooo...", "..oo....oo..")
    tone = {"o": "1b1720", "S": "f0953a", "s": "ffc861", "h": "8a8794", "k": "4b4753"}
    for row, line in enumerate(pot):
        for column, letter in enumerate(line):
            if letter in tone:
                image[112 + row, 82 + column, :3] = rgb(tone[letter])
    return image


# --- Antike, 30.12.2026
def afloat(name, keel, draught, ground):
    """Ein Schiff liegt im Wasser: Was unter der Wasserlinie ist, schimmert nur noch durch, darauf liegt Schaum.
    keel: Unterkante des Rumpfs als Punkte (x, y); draught: so tief taucht er ein; ground: so viele Zeilen kommen dazu."""
    image = load(name)
    out = np.concatenate([image, empty(ground, image.shape[1])])
    xs = np.arange(out.shape[1])
    px, py = zip(*keel)
    line = np.interp(xs, px, py)
    ends = np.clip(np.minimum(xs - px[0], px[-1] - xs) / (0.16 * (px[-1] - px[0])), 0.25, 1)      # an Bug und Heck flacher
    line = np.round(line - draught * ends).astype(int)
    rows = np.arange(out.shape[0])[:, None]
    under = (rows > line) & (out[..., 3] > 0)
    out[under, :3] = (out[under, :3] * 0.45 + np.array([72, 158, 190]) * 0.55).astype(np.uint8)
    out[under, 3] = 120
    along = (xs >= px[0]) & (xs <= px[-1])
    foam = rng_dashes(len(xs), 7, 3)
    for x in xs[along]:
        for down, color, alpha, there in ((1, (255, 255, 255), 255, foam[x]), (2, (214, 244, 250), 230, foam[x] and foam[x - 1]), (4, (190, 236, 246), 170, foam[(x + 5) % len(xs)] and x % 11 < 7)):
            y = line[x] + down
            if there and y < out.shape[0]:
                out[y, x] = color + (alpha,)
    return out


def rng_dashes(length, dash, gap):
    """Striche und Lücken von wechselnder Länge, immer dieselben."""
    rng = np.random.default_rng(3)
    out = []
    while len(out) < length:
        out += [True] * int(dash + rng.integers(0, 6)) + [False] * int(gap - rng.integers(0, 2))
    return np.array(out[:length])


SHIP = [(4, 118), (10, 130), (18, 137), (24, 141), (30, 144), (45, 146), (140, 146), (150, 144), (160, 141), (168, 136), (176, 128), (182, 118), (187, 104)]
ROWBOAT = [(2, 27), (4, 32), (9, 35), (16, 36), (22, 37), (52, 37), (60, 36), (66, 34), (70, 31), (75, 25), (78, 18)]


def oar_long():
    """Das gemalte Ruder ist zu kurz für das große Boot: Der Schaft bekommt mehr Stücke von sich selbst."""
    image = load("harbor/oar")
    shaft = image[:, 6:28]
    return np.concatenate([image[:, :6], shaft, shaft[:, ::-1], image[:, 6:]], axis=1)


def ferry_foam():
    """Schaum am großen Ruderboot in vier Bildern: eine wippende Linie am Rumpf, Bugwelle und Kielwasser."""
    boat = load("harbor/ferry")
    high, wide = 164, 440
    left, top = 220 - 154, 82 - 64      # so liegt das Boot im Rahmen
    there = boat[..., 3] > 0
    upper = top + there.argmax(0)
    lower = top + boat.shape[0] - 1 - there[::-1].argmax(0)
    white, pale = (240, 250, 252), (176, 224, 236)
    out = empty(high, wide * 4)
    rng = np.random.default_rng(5)
    wake = [(int(rng.integers(0, 60)), int(y), int(rng.integers(5, 9))) for y in np.linspace(26, 142, 18)]
    for frame in range(4):
        sheet = out[:, wide * frame:wide * (frame + 1)]
        for x in range(24, 296):
            way = (x + frame * 9) % 36
            thick = 3 if 6 < way < 20 else 2
            if way < 31:
                sheet[lower[x]:lower[x] + 1 + thick, left + x] = white + (255,)
                sheet[lower[x] + 1 + thick, left + x] = pale + (200,)
        for x, y, long in wake:                             # Kielwasser: läuft nach links weg
            start = (x - frame * 15) % 60
            sheet[y:y + 2, start:start + long] = white + (90 + int(start / 60 * 150),)
        for i in range(6):                                  # Bugwelle: je Seite eine Reihe Striche, die sich entfernt
            x = 296 - 16 * i - frame * 4
            away = 5 + (296 - x) * 0.13
            for y in (upper[x] - away, lower[x] + away):
                y = int(np.clip(y, 0, high - 2))
                sheet[y:y + 2, left + x - 4:left + x + 5] = white + (max(70, 240 - (296 - x) * 2),)
    return out


def temple_front():
    """Der offene Tempel ohne das, worauf man steht: Stufen und der Weg zwischen den mittleren Säulen fehlen.
    So deckt er alle, die dahinter stehen, und niemanden, der die Stufen hinaufgeht."""
    image = load("harbor/temple_open")
    image[264:] = 0
    image[195:264, 114:160] = 0
    return image


def temple_stairs():
    """Die lange Treppe zum Tempel, aus den Stufen des Tempels selbst, mit einer Wange auf jeder Seite."""
    temple = load("harbor/temple")
    step = np.concatenate([temple[277:281], temple[278:281], temple[281:290]])       # Trittfläche etwas tiefer: 16 Zeilen
    out = empty(176, 132)
    for i in range(11):
        start = 60 + (i * 23) % 41
        out[16 * i:16 * (i + 1), 10:122] = step[:, start:start + 112]
    light, bright, middle, dark = temple[279, 90, :3], temple[281, 90, :3], temple[284, 90, :3], temple[289, 90, :3]
    cheek = (INK, bright, light, light, light, light, middle, middle, dark, INK)
    for x, color in enumerate(cheek):
        out[:, x] = tuple(color) + (255,)
        out[:, 122 + x] = tuple(color) + (255,)
    for y in range(20, 176, 44):                    # Fugen zwischen den Steinen der Wangen
        out[y, 1:9, :3] = out[y, 123:131, :3] = dark
        out[y + 1, 1:9, :3] = out[y + 1, 123:131, :3] = bright
    return out


def plank(image, start, end, thick):
    """Ein Brett von start nach end, mit Licht oben, Maserung und zwei Nägeln."""
    (x0, y0), (x1, y1) = start, end
    ys, xs = np.mgrid[:image.shape[0], :image.shape[1]] + 0.5
    along = (xs - x0) / (x1 - x0)
    row = ys - (y0 + (y1 - y0) * along)             # Zeile im Brett, 0 ist die Oberkante
    wood = (along >= 0) & (along <= 1) & (row >= 0) & (row < thick)
    rim = (along >= -1.5 / (x1 - x0)) & (along <= 1 + 1.5 / (x1 - x0)) & (row >= -1) & (row < thick + 1) & ~wood
    paint(image, rim, INK)
    paint(image, wood, rgb("b06a41"))
    paint(image, wood & (row < 1.2), rgb("dc9a5c"))
    paint(image, wood & (row >= thick - 1.4), rgb("7c4038"))
    paint(image, wood & (np.abs(row - thick * 0.55) < 0.5) & (np.sin(xs * 0.9 + y0) > -0.2), rgb("91522f"))
    for share in (3 / (x1 - x0), 1 - 3 / (x1 - x0)):
        x, y = int(x0 + (x1 - x0) * share), int(y0 + (y1 - y0) * share + thick * 0.35)
        paint(image[y:y + 2], (np.abs(xs[:2] - x - 1) < 1), rgb("8a8f98"))


def boarded_cave():
    """Die kleine zugenagelte Höhle unter dem Tempel: die Höhle des Zyklopen in klein, ohne Augen, mit drei Brettern."""
    cave = load("harbor/cave").astype(float)
    eyes = (cave[..., :3].min(-1) > 150) & ellipse(cave, 102, 100, 58, 50)
    cave[ndilate(eyes), :3] = cave[80, 102, :3]
    out = fit(cave, 78, 59, raster=True, cozy=True)
    plank(out, (14, 25), (63, 29), 7)
    plank(out, (12, 41), (65, 35), 7)
    plank(out, (15, 47), (62, 50), 7)
    return out


def ndilate(mask):
    """Auch die Nachbarn ringsum."""
    grown = np.pad(mask, 1)
    return sum(np.roll(np.roll(grown, y, 0), x, 1) for y in (-1, 0, 1) for x in (-1, 0, 1))[1:-1, 1:-1] > 0


def stadium_clean():
    """Das Stadion mit ruhigem Sand: Die Bild-KI hat dort ein paar dunkle Striche gelassen."""
    image = load("harbor/stadium")
    inside = ellipse(image, 271.5, 179.5, 160, 104)
    ys, xs = np.mgrid[:image.shape[0], :image.shape[1]]
    paint(image, inside, rgb("ffcb8d"))
    for x, y, long in sand_ripples(inside):
        paint(image[y:y + 1], (xs[0] >= x)[None] & (xs[0] < x + long)[None] & inside[y][None], rgb("f8bd7c"))
    return image


def sand_ripples(area):
    rng = np.random.default_rng(8)
    ys, xs = np.nonzero(area)
    return [(int(xs[i]), int(ys[i]), int(rng.integers(6, 15))) for i in rng.choice(len(xs), 90, replace=False)]


def stadium_open():
    """Das Stadion mit offenem Tor: Die Flügel stehen nach innen, der Sand läuft bis nach draußen."""
    image = stadium_clean()
    ys, xs = np.mgrid[:image.shape[0], :image.shape[1]]
    sand = np.array(rgb("ffcb8d"), float)
    way = polygon(image, [(250.5, 278), (293.5, 278), (294, 292), (303, 342), (312, 342), (312, 398), (231, 398), (231, 342), (241, 342), (249, 292)])
    image[way, :3] = sand
    image[way, 3] = 255
    dark = way & (ys >= 341)                                # im Schatten des Torbogens
    share = np.clip((ys - 341) / 46, 0, 1)
    image[dark, :3] = (np.array(rgb("ad7f5e"), float) + (sand - rgb("ad7f5e")) * share[dark][:, None]).round().astype(np.uint8)
    for x0, lean in ((231, 1), (312, -1)):                  # die beiden Flügel, schräg von der Seite gesehen
        edge = x0 + lean * 10
        leaf = polygon(image, [(x0, 346), (edge, 339), (edge, 385), (x0, 397)])
        paint(image, leaf, rgb("b95f33"))
        inner = (xs - x0) * lean
        paint(image, leaf & ((inner == 4) | (inner == 7)), rgb("6e3426"))
        paint(image, leaf & (inner <= 1), rgb("8f4a2c"))
        band = ys - (346 - inner * 0.7)
        paint(image, leaf & ((np.abs(band - 9) < 1.2) | (np.abs(band - 38 + inner * 0.5) < 1.2)), rgb("6d7078"))
        rim = leaf & ~(np.roll(leaf, 1, 0) & np.roll(leaf, -1, 0) & np.roll(leaf, 1, 1) & np.roll(leaf, -1, 1))
        paint(image, rim, INK)
    return image


def crate_hanging():
    """Die Kiste am Kran, für die Testkammer: zwei Seile laufen über ihr zusammen."""
    crate = load("props/crate")
    out = empty(crate.shape[0] + 14, crate.shape[1])
    stamp(out, crate, 0, 14)
    middle = crate.shape[1] / 2
    for side in (-1, 1):
        for step in range(29):
            x, y = middle + side * (1 + step * 0.42), 2 + step * 0.5
            for wide, color in ((-1, INK), (1, INK), (0, rgb("d9a862") if step % 5 < 3 else rgb("a8743f"))):
                out[int(y), int(np.clip(x + wide * 1.1, 0, out.shape[1] - 1))] = color + (255,)
    paint(out[:4], np.pad(np.ones((4, 6), bool), ((0, 0), (int(middle) - 3, out.shape[1] - int(middle) - 3))), INK)
    paint(out[1:3], np.pad(np.ones((2, 4), bool), ((0, 0), (int(middle) - 2, out.shape[1] - int(middle) - 2))), rgb("d9a862"))
    return out


def young_palm(wide):
    """Eine junge Palme: die linke der drei gedrungenen, aus ihrer freien Hälfte ergänzt, klein gerechnet."""
    half = load("harbor/palm_group_wide")[27:, :30].astype(float)
    other = half[:, -2::-1].copy()
    other[..., :3] *= 0.87                          # das Licht kommt von links
    plant = np.concatenate([half, other], axis=1)
    rows = np.flatnonzero((plant[..., 3] > 0).any(1))
    plant = plant[rows[0]:rows[-1] + 1]
    return fit(plant, wide, round(plant.shape[0] * wide / plant.shape[1]), raster=True, cozy=True)


def halved(name):
    """Dasselbe Bild halb so groß, für Dinge in der Ferne."""
    return halve(load(name).astype(float)).round().astype(np.uint8)


DERIVED = {
    "props/lever_off": lambda: lever("off"),
    "props/lever_on": lambda: lever("on"),
    "props/pressure_plate_down": plate_down,
    "village/barrel_open": barrel_open,
    "village/wagon_loaded": lambda: load("village/cart_loaded")[:, ::-1],      # der Esel zieht nach rechts
    "village/wagon_empty": lambda: cart_emptied()[:, ::-1],
    "village/fence_long": lambda: fence_strip("a> 0 a 1 b 2 a 1 a<"),
    "village/fence_short": lambda: fence_strip("b> 0 b<")[:, [0, 0, 1, 1] + list(range(2, 22)) + [22, 22, 23, 23] + [23] * 4],
    "village/fence_end_left": lambda: fence_strip("0 a<"),
    "village/fence_end_right": lambda: fence_strip("b> 2"),
    "village/fence_side": fence_side,
    "village/pen_gate_closed": lambda: pen_gate(False),
    "village/pen_gate_open": lambda: pen_gate(True),
    "village/jester_hut_open": jester_hut_open,
    "village/kitchen_house": kitchen_house,
    "interior/chair_right": lambda: load("interior/chair")[:, ::-1],
    "harbor/agave_wide": lambda: load("harbor/agave")[:, ::-1],
    "harbor/sprout": lambda: young_palm(34),
    "harbor/sprout_small": lambda: young_palm(27),
    "harbor/ship_afloat": lambda: afloat("harbor/ship", SHIP, 6, 2),
    "harbor/ship_afloat_left": lambda: afloat("harbor/ship", SHIP, 6, 2)[:, ::-1],
    "harbor/rowboat_afloat": lambda: afloat("harbor/rowboat", ROWBOAT, 3, 3),
    "harbor/boat_sling": lambda: load("harbor/boat_hanging")[14:],
    "harbor/crane_right": lambda: load("harbor/crane")[:, ::-1],
    "harbor/cave_far": lambda: halved("harbor/cave"),
    "harbor/oar_long": oar_long,
    "harbor/ferry_foam": ferry_foam,
    "harbor/temple_open_front": temple_front,
    "harbor/temple_stairs": temple_stairs,
    "harbor/boarded_cave": boarded_cave,
    "harbor/stadium_clean": stadium_clean,
    "harbor/stadium_open": stadium_open,
    "harbor/crate_hanging": crate_hanging,
}
DERIVED.update(cozy_city.DERIVED)      # Zeitkapsel und Industriestadt


# --- Szenen --------------------------------------------------------------------------------------
def number(value):
    return "%g" % value if value else "0"


def node_block(text, node):
    """Anfang und Ende des Knotens in der Szene."""
    start = re.search(r'^\[node name="%s"[^\]]*\]$' % re.escape(node), text, re.M)
    if not start:
        sys.exit("Knoten %s fehlt" % node)
    end = text.find("\n[", start.end())
    return start.start(), len(text) if end < 0 else end


def swap_picture(text, node, art, middle=None, lift=0):
    """Tauscht im Knoten node das Bild samt Lage: unten bündig mit dem Ort, middle Bildpunkte vom linken Rand."""
    start, end = node_block(text, node)
    block = text[start:end]
    resource = re.search(r'^texture = ExtResource\("([^"]+)"\)$', block, re.M).group(1)
    wide, high = Image.open(ART + art + ".png").size
    if "centered = false" in block or "offset = Vector2(" in block:
        offset = "offset = Vector2(%d, %d)" % (-(wide // 2 if middle is None else middle), lift - high)
        block = re.sub(r"^offset = Vector2\([^)]*\)$", offset, block, flags=re.M)
    text = text[:start] + block + text[end:]
    return re.sub(r'(\[ext_resource type="Texture2D"[^\]]*path=")[^"]+(" id="%s"\])' % re.escape(resource), r"\g<1>res://%s%s.png\g<2>" % (ART, art), text)


def swap_foot(text, foot):
    """foot: Breite, Tiefe, auf Wunsch Mitte und wie weit die Vorderkante über der Unterkante des Bilds liegt."""
    wide, deep, middle, lift = tuple(foot) + (0,) * (4 - len(foot))
    text, count = re.subn(r'(id="RectangleShape2D_foot(?:_1)?"\]\nsize = Vector2)\([^)]*\)', r"\g<1>(%s, %s)" % (number(wide), number(deep)), text)
    if count != 1:
        sys.exit("kein Fuß in der Szene")
    start, end = node_block(text, "CollisionShape2D")
    block = re.sub(r"position = Vector2\([^)]*\)", "position = Vector2(%s, %s)" % (number(middle), number(-lift - deep / 2)), text[start:end])
    return text[:start] + block + text[end:]


def swap_behind(text, behind, foot):
    """Die Fläche von SeeThrough: Breite, Höhe, auf Wunsch Mitte; sie beginnt an der Hinterkante des Fußes."""
    wide, high, middle = tuple(behind) + (0,) * (3 - len(behind))
    text, count = re.subn(r'(id="RectangleShape2D_behind"\]\nsize = Vector2)\([^)]*\)', r"\g<1>(%s, %s)" % (number(wide), number(high)), text)
    if count != 1:
        sys.exit("keine Fläche dahinter in der Szene")
    start = re.search(r'^\[node name="CollisionShape2D"[^\]]*parent="SeeThrough"\]$', text, re.M).start()
    end = text.find("\n[", start + 1)
    end = len(text) if end < 0 else end
    block = re.sub(r"position = Vector2\([^)]*\)", "position = Vector2(%s, %s)" % (number(middle), number(-foot[1] - high / 2)), text[start:end])
    return text[:start] + block + text[end:]


def write_scene(path, entry):
    with open(path + ".tscn", encoding="utf-8") as file:
        text = file.read()
    text = swap_picture(text, entry.get("node", "Image"), entry["art"], entry.get("middle"), entry.get("lift", 0))
    if entry.get("glow"):
        text = swap_picture(text, "WindowGlow", entry["art"] + "_glow", entry.get("middle"), entry.get("lift", 0))
    if entry["foot"]:
        text = swap_foot(text, entry["foot"])
    if entry.get("behind"):
        text = swap_behind(text, entry["behind"], entry["foot"])
    made = entry.get("made", "Bild des Nutzers vom %s im Cozy-Stil, eingesetzt mit tools/make_cozy_things.py." % entry.get("day", "29.12.2026"))
    text = re.sub(r"(?:, aus Kacheln des Pakets mit tools/make_\w+\.py\.)", ". " + made, text)
    text = re.sub(r"Zwischenbild von Claude(?:, 2 Bildpunkte = 1 Pixel der Welt| aus dem Kran des Pakets)?\.", made, text)
    with open(path + ".tscn", "w", encoding="utf-8", newline="\n") as file:
        file.write(text)
    print("  %s.tscn" % path)


def write_strip(path, entry):
    """Ein Zaun oder eine Mauer: Nur Bild, Höhe und Tiefe wechseln, die Länge sagt weiter das Level."""
    with open(path + ".tscn", encoding="utf-8") as file:
        text = file.read()
    text = swap_picture(text, "Image", entry["art"], 0)
    wide, high = Image.open(ART + entry["art"] + ".png").size
    text = re.sub(r"^region_rect = Rect2\(0, 0, ([^,]+), [^)]+\)$", r"region_rect = Rect2(0, 0, \g<1>, %d)" % high, text, flags=re.M)
    text = re.sub(r'(id="RectangleShape2D_foot"\]\nsize = Vector2\([^,]+), [^)]+\)', r"\g<1>, %s)" % number(entry["deep"]), text)
    start, end = node_block(text, "CollisionShape2D")
    block = re.sub(r"position = Vector2\(([^,]+), [^)]*\)", "position = Vector2(\\g<1>, %s)" % number(-entry["deep"] / 2), text[start:end])
    text = text[:start] + block + text[end:]
    text = re.sub(r"ein Stück ist \d+ Pixel breit", "ein Stück ist %d Pixel breit" % (wide // 2), text)
    text = re.sub(r"Zwischenbild von Claude\.", "Bild des Nutzers vom 31.12.2026 im Cozy-Stil, eingesetzt mit tools/make_cozy_things.py.", text)
    with open(path + ".tscn", "w", encoding="utf-8", newline="\n") as file:
        file.write(text)
    print("  %s.tscn" % path)


# --- Skins -----------------------------------------------------------------------------------------
def framed(image, wide, high):
    """Dasselbe Bild in einem größeren Rahmen, unten und in der Mitte bündig."""
    out = empty(high, wide)
    stamp(out, image, (wide - image.shape[1]) // 2, high - image.shape[0])
    return out


def write_skin(name, off, on, ground):
    pictures = [load(art) for art in (off, on) if art]
    wide, high = max(p.shape[1] for p in pictures), max(p.shape[0] for p in pictures)
    for art, picture in zip([a for a in (off, on) if a], pictures):
        if picture.shape[:2] != (high, wide):
            Image.fromarray(framed(picture, wide, high)).save(ART + art + ".png")
    x, y = 0, 0
    if ground is None:
        wide, high, x, y = GATE_FRAME
    else:
        y = round(ground * 2) - high + high // 2
    two = on is not None and on != off
    lines = ['[gd_resource type="Resource" script_class="PropSkin" format=3]', "",
             '[ext_resource type="Script" path="res://components/prop_view/prop_skin.gd" id="1_skin"]',
             '[ext_resource type="Texture2D" path="res://%s%s.png" id="2_sheet"]' % (ART, off)]
    if two:
        lines.append('[ext_resource type="Texture2D" path="res://%s%s.png" id="3_on"]' % (ART, on))
    lines += ["", "[resource]", 'script = ExtResource("1_skin")', 'texture = ExtResource("2_sheet")']
    if two:
        lines.append('on_texture = ExtResource("3_on")')
    lines += ["pixel_density = 2", "frame_size = Vector2i(%d, %d)" % (wide, high), "off_cell = Vector2i(0, 0)",
              "on_cell = Vector2i(%s)" % ("-1, -1" if on is None else "0, 0"), "offset = Vector2i(%d, %d)" % (x, y)]
    with open("data/skins/%s.tres" % name, "w", encoding="utf-8", newline="\n") as file:
        file.write("\n".join(lines) + "\n")
    print("  data/skins/%s.tres  Rahmen %d x %d" % (name, wide, high))


def main():
    if not os.path.isdir(ART):
        sys.exit("Bitte im Projektordner starten - dort, wo assets/ und world/ liegen.")
    wanted = sys.argv[1:]
    names = [path.split("/")[-1] for path in list(SCENES) + list(STRIPS) + list(DERIVED)] + list(SKINS)
    unknown = [w for w in wanted if w not in names]
    if unknown:
        sys.exit("Kein Eintrag für: " + ", ".join(unknown))
    for name, make in DERIVED.items():
        if not wanted or name.split("/")[-1] in wanted:
            Image.fromarray(make()).save(ART + name + ".png")
            print("  %s%s.png" % (ART, name))
    for path, entry in SCENES.items():
        if not wanted or path.split("/")[-1] in wanted:
            write_scene(path, entry)
    for path, entry in STRIPS.items():
        if not wanted or path.split("/")[-1] in wanted:
            write_strip(path, entry)
    for name, skin in SKINS.items():
        if not wanted or name in wanted:
            write_skin(name, *skin)


if __name__ == "__main__":
    main()
