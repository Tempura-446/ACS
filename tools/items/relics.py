"""The things there is only one of. Each fills its whole picture: the thing, and a little of its story behind it."""
import math
import numpy as np
from brush import curve, turn, light, dark, mix, rgb, step
import arms
import gear
import goods

GLOW = {"snowless": "a9d4ff", "argument": "ffb066", "lastgate": "ffd987", "borrowed": "9ff0cf", "riversong": "86e0d8", "ninefold": "ffb0a8", "eelskin": "8fa8ff", "nobody": "a7a0c0",
        "firstbell": "ffd46a", "unfinished": "c9b6ff", "drunkard": "ffb26b", "boneglass": "a4e4f0", "cauldron": "ffb45e", "banner": "dfe6f5", "waterclock": "8fe6ff", "seed": "a8f08c", "blankbook": "fff2c4"}
MYTH = ("cauldron", "banner", "waterclock", "seed", "blankbook")


def sky(p, glow, myth=False):
    p.move()
    y = (p.Y + 56) / 112
    top, low = mix("120d1e", glow, 0.10), mix("2a1a2c", glow, 0.26)
    g = np.clip(y, 0, 1)[..., None]
    p.c = top * (1 - g) + low * g + (p.wash * 0.05)[..., None]
    p.a = np.ones_like(p.a)
    p.aura((0, -2), (64, 64), dark(glow, 0.15), 0.75)
    p.aura((0, -2), (36, 36), light(glow, 0.3), 0.55)
    if myth:
        a, r = np.arctan2(p.Y + 2, p.X), np.hypot(p.X, p.Y + 2)
        ray = np.clip(np.cos(a * 12) * 3 - 1.6, 0, 1) * step(24, 44, r) * step(66, 46, r)
        p._lay(np.broadcast_to(light(glow, 0.4), p.c.shape), ray * 0.45)
        p.mark(np.abs(r - 45) - 0.6, light(glow, 0.4), 0.7)
        p.mark(np.abs(r - 48.5) - 0.3, light(glow, 0.4), 0.6)


def hills(p, glow, y=30, a=0.5):
    for k in range(3):
        edge = y + k * 8 - 9 * np.sin(p.X * 0.06 + k * 2) - 5 * np.sin(p.X * 0.14 + k)
        p.mark(edge - p.Y, mix("1b1a30", glow, 0.34 - k * 0.1), a)


def mist(p, glow, y=46):
    p.move()
    for i in range(6):
        p.aura((-48 + i * 19, y + (i % 2) * 6), (25, 9), light(glow, 0.55), 0.55)


def swirl(p, c, r, col, a=0.7, w=2.4, turns=1.3, start=0.0):
    n = 16
    pts = [(c[0] + math.cos(start + t / n * turns * math.tau) * r * (1 - t / n * 0.85), c[1] + math.sin(start + t / n * turns * math.tau) * r * 0.75 * (1 - t / n * 0.85)) for t in range(n + 1)]
    p.mark(p.line(pts, w, w * 0.3), col, a)


def snowless(p, G):
    hills(p, G)
    gear.sword(p, "", ("c4cedc", "8f98a6", "2e3850", "dfe9f5", "eaf4ff"))
    p.move()
    for i in range(16):
        c = (-50 + (i * 37) % 101, -50 + (i * 53) % 97)
        r = 2.6 + i % 3
        for k in range(3):
            v = (math.cos(k * math.pi / 3) * r, math.sin(k * math.pi / 3) * r)
            p.mark(p.line([(c[0] - v[0], c[1] - v[1]), (c[0] + v[0], c[1] + v[1])], 0.9, smooth=False), "ffffff", 0.9)


def argument(p, G):
    for i in range(9):
        a = i * 0.7 + 0.2
        p.mark(p.line([(math.cos(a) * 30, math.sin(a) * 30 - 6), (math.cos(a) * 60, math.sin(a) * 60 - 6)], 1.2, 0.2, False), "ffd9a0", 0.6)
    gear.hammer(p, "earth", ("8a93a2", "e0b24e", "5a3222", "c9503a", "ffb84a"), "c0683a")


def lastgate(p, G):
    hills(p, G, 26, 0.4)
    for x in (-37, 37):
        p.part(p.box((x, 14), (4.4, 42)), "6e2f28", "lacquer", 4, 1.4)
    p.part(p.box((0, -20), (45, 3.4)), "7f3a2e", "lacquer", 3, 1.3)
    p.part(p.poly(curve([(-55, -24), (-42, -30), (-30, -44), (30, -44), (42, -30), (55, -24), (40, -23), (-40, -23)], True, 4)), "3d5568", "matte", 5, 1.5, bump=np.abs(np.sin(p.x * 0.6)) * 0.9)
    gear.spear(p, "", ("dfe4ec", "dcab4a", "6a3a24", "c23a2e", "ffd987"))


def borrowed(p, G):
    for c, r, s in (((-30, -34), 20, 0.0), ((34, -36), 16, 2.0), ((38, 30), 18, 4.0), ((-36, 34), 16, 1.0)):
        swirl(p, c, r, light(G, 0.5), 0.75, 2.8, 1.5, s)
    p_move = p.move
    p.move = lambda deg=0.0, at=(0, 0), k=1.0: p_move(deg, (at[0] * 0.78, at[1] * 0.78), k * 0.78)
    gear.fan(p, "wood", "effaf0", "2f9c80")
    p.move = p_move
    p.move()
    for i in range(6):
        c = (-44 + (i * 41) % 90, -30 + (i * 29) % 70)
        p.part(p.blob(turn([(0, -4), (2, 0), (0, 4), (-2, 0)], i * 50, c)), "8fd070", "matte", 2, 0.7, drop=0)


def riversong(p, G):
    for i in range(6):
        d = np.abs(p.oval((0, 40), (16 + i * 11, 6 + i * 4.4))) - 0.8
        p.mark(d, light(G, 0.45), 0.75 - i * 0.1)
    p.aura((26, -36), (20, 20), "fff6d8", 0.9)
    p.mark(p.circle((26, -36), 9), "fff9e4", 0.95)
    gear.flute(p, "water", "4fae9c")
    for x, y in ((-30, 22), (-12, 34), (16, 26)):
        p.mark(p.oval((x, y), (2.8, 2)), "eafffb", 0.9)
        p.mark(p.line([(x + 2.4, y), (x + 2.6, y - 11), (x + 7, y - 8)], 1.2), "eafffb", 0.9)


def ninefold(p, G):
    p_move = p.move
    p.move = lambda deg=0.0, at=(0, 0), k=1.0: p_move(deg, at, k * 0.9)
    gear.robe(p, "", ("f4f0ea", "b9b0b8", "e4dcd6"))
    for x, y, a in ((-40, -8, 60), (41, -2, 110), (-17, -22, 40), (18, -18, 130), (-17, 24, 70), (15, 27, 40), (24, 40, 100), (-22, 41, 30), (1, 44, 80)):
        v = (math.cos(math.radians(a)), math.sin(math.radians(a)))
        p.mark(p.line([(x - v[0] * 6, y - v[1] * 6), (x + v[0] * 6, y + v[1] * 6)], 1.5, smooth=False), "c0281f", 1)
        for k in (-4, -1.4, 1.4, 4):
            c = (x + v[0] * k, y + v[1] * k)
            p.mark(p.line([(c[0] - v[1] * 2.6, c[1] + v[0] * 2.6), (c[0] + v[1] * 2.6, c[1] - v[0] * 2.6)], 1.2, smooth=False), "e0402f", 1)
    p.move = p_move
    p.move()


def bolt(p, pts, col="dfe8ff"):
    p.mark(p.line(pts, 6, 2, False), "7f9cff", 0.35, soft=2.4)
    p.mark(p.line(pts, 2.4, 0.6, False), col, 1)


def eelskin(p, G):
    p_move = p.move
    p.move = lambda deg=0.0, at=(0, 0), k=1.0: p_move(deg, at, k * 0.9)
    gear.mail(p, "water", ("4a5a9c", "8fb0ff", "1c2040", "8fb0ff", "bfe0ff"), ("2b3260", "161a38", "6f8ae0"))
    p.move = p_move
    p.move()
    bolt(p, [(-52, -46), (-38, -34), (-44, -26), (-26, -12), (-30, -4), (-16, 8)])
    bolt(p, [(52, -30), (40, -18), (46, -10), (30, 6), (36, 14), (24, 30)])
    bolt(p, [(-46, 44), (-34, 34), (-38, 28), (-24, 20)])


def nobody(p, G):
    hills(p, G, 20, 0.45)
    for i in range(5):
        y = 50 - i * 9
        p.mark(p.oval((38 + (i % 2) * 7 - i * 2, y), (3.4 - i * 0.4, 2 - i * 0.2)), "17131f", 0.8)
    p_move = p.move
    p.move = lambda deg=0.0, at=(0, 0), k=1.0: p_move(deg, at, k * 0.88)
    gear.cloak(p, "", "76708a", "3c384c", "a7a0c0", "0a0810")
    p.move = p_move
    p.move()


def firstbell(p, G):
    for i in range(4):
        r = 34 + i * 8
        for s in (-1, 1):
            b = np.abs(np.arctan2(p.y, p.x * s))
            p.mark(np.maximum(np.abs(np.hypot(p.x, p.y) - r) - 0.9, (b - 0.62) * r), light(G, 0.4), 0.8 - i * 0.15)
    p_move = p.move
    p.move = lambda deg=0.0, at=(0, 0), k=1.0: p_move(deg - 9, at, k * 0.86)
    gear.bell(p, "e2ac44", False, "8a4a14")
    p.move = p_move
    p.move()


def unfinished(p, G):
    p.mark(p.line([(-52, 14), (-30, 4), (-14, 12), (-6, 30), (-22, 44), (-40, 38)], 9, 2), "0c0814", 0.95)
    p.mark(p.line([(-52, 12), (-30, 2), (-13, 10)], 1.4, 0.4), "7f6fb0", 0.7)
    for i in range(6):
        p.mark(p.circle((-34 + i * 11, 46 - (i * 7) % 12), 1.2 + i % 3 * 0.6), "0c0814", 0.9)
    gear.brushpen(p, "3a3048", "3f2c5c", "e4bc5c", "0c0814")


def drunkard(p, G):
    p.aura((-28, -30), (26, 26), "fff0c8", 0.9)
    p.mark(p.circle((-28, -30), 13), "fff4d4", 0.95)
    p.mark(p.oval((-32, -32), (3, 2)), "e4cf9c", 0.7)
    p_move = p.move
    p.move = lambda deg=0.0, at=(0, 0), k=1.0: p_move(deg + 14, (at[0] + 8, at[1] + 2), k * 0.86)
    gear.gourd(p, "c06a2a")
    p.move = p_move
    p.move()
    p.part(p.poly(curve([(-46, 34), (-34, 36), (-22, 34), (-26, 47), (-34, 49), (-42, 47)], True, 5)), "e8eef0", "jade", 5, 1.4)
    p.part(p.oval((-34, 34), (12, 3.4)), "a83a2a", "lacquer", 2, 1.2, drop=0)


def boneglass(p, G):
    p_move = p.move
    p.move = lambda deg=0.0, at=(0, 0), k=1.0: p_move(deg, (at[0], at[1] - 3), k * 0.86)
    gear.mirror(p, "a89a7c", "5fa8b8", True)
    p.move = p_move
    p.move()


def cauldron(p, G):
    p.aura((0, 44), (44, 20), "ff7a2a", 0.9)
    for s in (-1, 1):
        p.part(p.line([(s * 22, 22), (s * 27, 47)], 9, 6), "8a6a34", "metal", 3, 1.6)
        p.part(np.maximum(np.abs(p.box((s * 27, -29), (7, 11), 4)) - 2.6, p.y + 20), "b08a44", "metal", 2.4, 1.5)
    p.part(p.line([(0, 26), (0, 50)], 9, 6, False), "a07a3c", "metal", 3, 1.6)
    d = p.poly(curve([(-37, -18), (0, -15), (37, -18), (39, 6), (28, 26), (0, 32), (-28, 26), (-39, 6)], True, 6))
    p.part(d, "a8843e", "metal", 17, 1.9, grade="5f4420")
    p.mark(np.abs(p.y + 8) - 0.9, "4a3014", 0.8, d)
    p.mark(np.abs(p.y - 14) - 0.9, "4a3014", 0.8, d)
    # Two calm eyes and a patient mouth, as old bronzes have.
    for s in (-1, 1):
        p.mark(np.abs(p.oval((s * 13, 1), (7, 4.4))) - 1.1, "4a3014", 0.95, d)
        p.mark(p.line([(s * 8, 2), (s * 13, 3.6), (s * 18, 2)], 1.6), "4a3014", 1, d)
        for k in range(2):
            swirl(p, (s * 27, -1 + k * 5), 5, "4a3014", 0.8, 1.6, 1.2, 0.0 if s > 0 else math.pi)
    p.mark(p.line([(-8, 10), (0, 12), (8, 10)], 1.6), "4a3014", 0.95, d)
    p.part(p.oval((0, -18), (39, 7)), "c8a050", "metal", 3, 1.6, drop=0)
    p.part(p.oval((0, -18), (31, 4.4)), "ffd98a", "glow", 4, 1.0, drop=0)
    for x in (-14, 2, 16):
        p.mark(p.line([(x, -22), (x - 5, -32), (x + 4, -41), (x - 2, -52)], 4, 1), "fff4dc", 0.55, soft=1.8)


def banner(p, G):
    hills(p, G, 34, 0.35)
    p.part(p.box((-33, 4), (2.2, 50), 1), "7a5a3c", "lacquer", 2, 1.5)
    p.part(p.blob([(-33, -56), (-29, -49), (-33, -43), (-37, -49)]), "e0b64e", "metal", 3, 1.3)
    d = p.poly(curve([(-31, -42), (-10, -46), (12, -38), (36, -44), (46, -40), (40, -16), (46, 8), (30, 16), (10, 10), (-10, 18), (-31, 14)], True, 5))
    p.part(d, "f2f1ec", "cloth", 5, 1.7, bump=np.sin(p.x * 0.17 + p.y * 0.05) * 3.0, grade="b8c0d4")
    # Mountains that are only there as long as nobody looks straight at them.
    for k, c in enumerate(("9aa8c4", "b4bfd4")):
        edge = -6 + k * 9 - 11 * np.abs(np.sin(p.x * 0.09 + k * 1.3))
        p.mark(np.maximum(edge - p.y, p.y - edge - 14), c, 0.30, d + 2)
    mist(p, "ffffff", 24)


def waterclock(p, G):
    p.part(p.line([(33, -40), (33, 48)], 5, smooth=False), "6a4630", "lacquer", 2.4, 1.4)
    for i, (x, y, w) in enumerate(((14, -34, 17), (-2, -4, 19), (-14, 30, 22))):
        p.part(p.box((x + 10, y + 13), (30 - i * 2 if i < 2 else 34, 2.4)), "7a5236", "lacquer", 2, 1.3)
        d = p.poly(curve([(x - w, y - 9), (x, y - 7), (x + w, y - 9), (x + w * 0.86, y + 8), (x + w * 0.5, y + 11), (x - w * 0.5, y + 11), (x - w * 0.86, y + 8)], True, 5))
        p.part(d, "c09a4c", "metal", 8, 1.7, grade="7a5a26")
        p.part(p.oval((x, y - 9), (w, 4)), "e0bc68", "metal", 2, 1.3, drop=0)
        p.part(p.oval((x, y - 9), (w * 0.82, 2.6)), "8fe6ff", "glow", 2, 0.8, drop=0)
        p.mark(np.abs(p.y - y - 1) - 0.8, "5f4218", 0.7, d)
    for x, y in ((-10, -22), (-12, -29), (-9, -37), (-31, 8), (-33, 0), (-30, -8)):
        p.part(p.blob([(x, y + 4), (x + 2.8, y - 1), (x, y - 3.6), (x - 2.8, y - 1)]), "bff2ff", "glass", 2.6, 0.9, drop=0)


def seed(p, G):
    for i in range(12):
        a = i * math.tau / 12
        pts = [(math.cos(a) * 18, 4 + math.sin(a) * 18), (math.cos(a + 0.2) * 34, 4 + math.sin(a + 0.2) * 32), (math.cos(a + 0.05) * 50, 4 + math.sin(a + 0.05) * 46)]
        p.mark(p.line(pts, 2.4, 0.5), light(G, 0.25), 0.5)
    p.part(p.blob([(-44, 34), (-20, 25), (0, 30), (20, 25), (44, 34), (30, 48), (0, 52), (-30, 48)]), "5f7a3c", "matte", 7, 1.7, rough=0.8)
    d = p.poly(curve([(0, -34), (17, -18), (25, 6), (19, 27), (0, 36), (-19, 27), (-25, 6), (-17, -18)], True, 6))
    p.part(d, "a8742e", "lacquer", 22, 2.0, grade="5a3414")
    for x in (-13, -5, 5, 13):
        p.mark(p.line([(0, -32), (x * 1.5, 4), (x * 0.6, 33)], 1.1, 0.5), "4a2a10", 0.6, d)
    p.mark(p.line([(2, -30), (-3, -14), (4, -2), (-2, 12), (3, 26)], 5, 1.4), "eaffb8", 0.5, d, soft=2)
    p.mark(p.line([(2, -30), (-3, -14), (4, -2), (-2, 12), (3, 26)], 2.4, 0.6), "f6ffd8", 1, d)
    p.shine((-10, -8), (3.4, 8), 0.7)
    goods.leaf(p, -48, (0, -32), 20, 6.4, "8fdc60")
    goods.leaf(p, 44, (0, -32), 23, 7, "8fdc60")


def blankbook(p, G):
    for i in range(7):
        a = -math.pi / 2 + (i - 3) * 0.26
        p.mark(p.poly([(-3, 6), (3, 6), (math.cos(a) * 62 + 4, math.sin(a) * 62), (math.cos(a) * 62 - 4, math.sin(a) * 62)]), "fff8dc", 0.16)
    p.part(p.poly([(-49, 4), (0, 12), (49, 4), (49, 37), (0, 46), (-49, 37)]), "6a3a2c", "cloth", 3, 1.8)
    for s in (-1, 1):
        for k in range(3):
            q = curve([(0, 9 - k * 2), (s * 14, 1 - k * 2.4), (s * 30, 0 - k * 2), (s * (47 - k), 3 - k * 2)], False, 5) + curve([(s * (47 - k), 33 - k * 2), (s * 30, 30 - k * 2), (s * 14, 32 - k * 2.4), (0, 41 - k * 2)], False, 5)
            p.part(p.poly(q), "fffdf4", "cloth", 7, 1.2, drop=0.6, grade="e4dcc4")
    p.mark(p.line([(0, 5), (0, 38)], 1.6, smooth=False), "a8987a", 0.8)
    p.part(p.line([(4, 36), (8, 46), (4, 54)], 3, 2), "c8372f", "cloth", 1.4, 1.0)
    p.aura((0, 8), (30, 26), "ffffff", 0.75)


SCENES = {k: v for k, v in globals().items() if k in GLOW}


def relic(p, name):
    G = GLOW[name]
    sky(p, G, name in MYTH)
    SCENES[name](p, G)
    mist(p, G)
    p.sparks(9, G)


AMBER = ("f4dcae", "f0b848", "6a2a20", "c9402e", "ffb84a")


def made(p, kind):
    """A masterwork by one of our own smiths."""
    sky(p, "ffcf8a")
    p_move = p.move
    k0 = 0.8 if kind in ("fan", "robe", "mail", "cloak") else 0.94
    p.move = lambda deg=0.0, at=(0, 0), k=1.0: p_move(deg, (at[0] * k0, at[1] * k0), k * k0)
    if kind in ("sword", "spear", "hammer"):
        getattr(gear, kind)(p, "fire", AMBER)
    elif kind == "fan":
        gear.fan(p, "fire", "fdf0d4", "b8502c")
    elif kind == "flute":
        gear.flute(p, "fire", "e8c890")
    elif kind == "robe":
        gear.robe(p, "fire", ("c8742e", "7a3a1c", "ffe0a0"))
    elif kind in arms.WEAPONS or kind in arms.WORN:
        p_move(0, (0, 0), 1)
        (arms.WEAPONS.get(kind) or arms.WORN[kind])(p, "earth" if kind in ("plate", "helm", "girdle", "zither", "great") else "fire")
    elif kind == "mail":
        gear.mail(p, "earth", AMBER, ("9a5a2c", "5a3018", "ffe0a0"))
    else:
        gear.cloak(p, "fire", "a85a2c", "5a2a18", "ffd98a")
    p.move = p_move
    mist(p, "ffcf8a")
    p.sparks(9, "ffcf8a")
