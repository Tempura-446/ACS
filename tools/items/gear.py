"""Weapons, armour and treasures, in the colours of an element ("" is plain mortal work)."""
import math
import numpy as np
from brush import Pic, curve, turn, flip, light, dark, mix, rgb, step

# blade, trim, grip, tassel, stone
SET = {
    "": ("aab2ba", "8a7a62", "5b4030", "8d6b4a", "b8a88a"),
    "wood": ("b9d8c0", "8fae4e", "33543c", "4f9f57", "56c47c"),
    "fire": ("f0c0a0", "e0a23c", "6a1f1c", "d8432c", "ff6a3c"),
    "earth": ("d9c69c", "b98238", "5c3b22", "c98f3a", "e6b04e"),
    "metal": ("dfe6ee", "d9b75a", "3b4252", "e9edf2", "f6f0d8"),
    "water": ("b4d3ee", "b9c8d8", "20385e", "3f7fc8", "58b6f0"),
}
CLOTH = {"": ("a8987e", "7a6a55", "d8ccb4"), "wood": ("4e8a5a", "2f5f43", "d9e6b8"), "fire": ("b8402e", "7a221f", "f2c06a"),
         "earth": ("b98a4a", "80592c", "f1dfae"), "metal": ("d9dde4", "98a0b0", "e0b95a"), "water": ("3f74b0", "274a80", "cfe6f6")}


def tassel(p, at, col, long=18, lean=4):
    x, y = at
    p.part(p.line([(x, y), (x + lean * 0.3, y + 5)], 1.6), dark(col, 0.2), ink=0.8, drop=0)
    p.part(p.circle((x + lean * 0.35, y + 6), 2.6), "e6bd5a", "metal", 2.5, 1.0, drop=1)
    for i in (-1, 1, 0):
        p.part(p.line([(x + lean * 0.35, y + 8), (x + lean * 0.6 + i * 2.4, y + 8 + long * 0.5), (x + lean + i * 3.4, y + 8 + long)], 4.2, 2.0), light(col, 0.12 * (i == 0)), "cloth", 2, 1.0, drop=1)


def wrap(p, x0, x1, y0, y1, col, n=6):
    d = p.box(((x0 + x1) / 2, (y0 + y1) / 2), ((x1 - x0) / 2, (y1 - y0) / 2), 1.2)
    p.part(d, col, "cloth", (x1 - x0) / 2, 1.4)
    for i in range(n):
        y = y0 + (i + 0.5) * (y1 - y0) / n
        s = (y1 - y0) / n * 0.55
        p.mark(p.line([(x0, y - s), (x1, y + s)], 0.9, smooth=False), light(col, 0.35), 0.8, d)
        p.mark(p.line([(x1, y - s), (x0, y + s)], 0.9, smooth=False), dark(col, 0.35), 0.7, d)


def sword(p, el, tones=None):
    """A jian: narrow, straight, two-edged."""
    blade, trim, grip, tas, gem = tones or SET[el]
    p.move(44, (2, -2), 1.16)
    w = 5.6
    d = p.poly([(-w, 24), (-w * 0.86, -52), (0, -64), (w * 0.86, -52), (w, 24)])
    p.part(d, blade, "metal", 1.2, 1.6, bump=np.maximum(0, w - np.abs(p.x)) * 0.9)
    p.mark(p.box((0, -14), (0.5, 38)), dark(blade, 0.6), 0.6, d)
    p.mark(p.poly([(-w, 24), (-w * 0.86, -52), (-w * 0.4, -57), (-w * 0.4, 24)]), light(blade, 0.6), 0.5, d)
    if el:
        for y in (14, 3, -8):
            p.mark(p.box((0, y), (1.3, 3), 0.6), gem, 0.85, d)
    p.part(p.blob([(-11, 20), (-6, 23), (0, 21), (6, 23), (11, 20), (12, 25), (5, 28), (0, 32), (-5, 28), (-12, 25)]), trim, "metal", 3, 1.6)
    p.part(p.circle((0, 25.5), 2.4), gem, "jade", 2, 0.9, drop=0)
    wrap(p, -2.4, 2.4, 30, 46, grip, 5)
    p.part(p.blob([(-4.6, 46), (0, 45), (4.6, 46), (5, 50), (0, 53), (-5, 50)]), trim, "metal", 2.6, 1.4)
    a = math.radians(43)
    at = (2 - 1.14 * 51 * math.sin(a), -2 + 1.14 * 51 * math.cos(a))
    p.move()
    tassel(p, (at[0] + 1, at[1] - 1), tas, 12, 7)


def spear(p, el, tones=None):
    blade, trim, grip, tas, gem = tones or SET[el]
    p.move(41, (0, 0), 1.12)
    p.x = p.x / 1.35  # a little stouter than life: it has to be read at the size of a thumbnail
    d = p.box((0, 20), (2.5, 48), 2)
    p.part(d, light(grip, 0.12), "lacquer", 2.5, 1.5)
    for y in (4, 34, 52):
        p.part(p.box((0, y), (3.2, 2)), trim, "metal", 2, 1.1, drop=0)
    for s in (-1, 1):
        for i in range(3):
            p.part(p.line([(0, -17), (s * (4 + i * 3), -10 + i), (s * (5.5 + i * 3.2), 3 + i * 3)], 5, 1.6), light(tas, 0.1 * i), "cloth", 2.2, 1.0, drop=1)
    d = p.blob([(0, -60), (3.6, -50), (7.6, -38), (6.4, -28), (2.8, -20), (-2.8, -20), (-6.4, -28), (-7.6, -38), (-3.6, -50)])
    p.part(d, blade, "metal", 1.8, 1.6, bump=np.maximum(0, 7.6 - np.abs(p.x)) * 0.6)
    p.mark(p.box((0, -38), (0.6, 15)), dark(blade, 0.5), 0.6, d)
    p.part(p.box((0, -19), (4, 3), 1), trim, "metal", 2.4, 1.3)
    if el:
        p.part(p.circle((0, -31), 2.6), gem, "jade", 2.4, 1.0, drop=0)
    p.move()


def hammer(p, el, tones=None, half=None):
    """A melon hammer: a ribbed round head on a long haft."""
    blade, trim, grip, tas, gem = tones or SET[el]
    p.move(38, (0, 0), 1.06)
    p.part(p.box((0, 18), (2.8, 40), 2), light(grip, 0.12), "lacquer", 2.8, 1.6)
    wrap(p, -3.4, 3.4, 30, 50, grip, 6)
    p.part(p.oval((0, 55), (4.6, 4)), trim, "metal", 3, 1.4)
    head = p.blob([(0, -58), (13, -53), (21, -38), (20, -22), (10, -11), (-10, -11), (-20, -22), (-21, -38), (-13, -53)])
    q = np.clip(p.x / np.sqrt(np.maximum(1 - ((p.y + 34) / 26) ** 2, 0.08)) / 21, -1, 1)
    ribs = np.abs(np.sin(np.arcsin(q) * 4)) * 3.2
    steel = mix(blade, "59606c", 0.35)
    p.part(head, steel, "metal", 15, 1.9, bump=ribs, grade=dark(steel, 0.35))
    if half:
        p.part(np.maximum(head, -p.x + 0.4), half, "metal", 15, 0.8, bump=ribs, drop=0, grade=dark(half, 0.4))
    p.part(p.box((0, -11), (10, 3), 1.5), trim, "metal", 2.6, 1.4)
    p.part(p.box((0, -5), (5, 3.4), 1.4), trim, "metal", 2.6, 1.2)
    p.part(p.blob([(-4, -57), (0, -65), (4, -57), (0, -54)]), trim, "metal", 2.6, 1.3)
    if el:
        p.part(p.circle((0, -34), 4), gem, "jade", 3, 1.1, drop=1)
    p.move()


def fan(p, el, paper=None, ink=None):
    blade, trim, grip, tas, gem = SET[el]
    cloth = CLOTH[el]
    paper = paper or (light(cloth[2], 0.35) if el else "d8d2c4")
    ink = ink or cloth[0]
    foot = (0, 36)
    p.move(0, (0, 4), 1.0)
    r = np.hypot(p.x - foot[0], p.y - foot[1])
    a = np.arctan2(p.y - foot[1], p.x - foot[0])
    lo, hi = -math.pi + 0.36, -0.36
    side = np.maximum(lo - a, a - hi) * r
    leaf = np.maximum(np.maximum(r - 76 - 1.4 * np.cos((a - lo) * 22), 30 - r), side)
    n = 10
    fold = (a - lo) / (hi - lo) * n
    ridge = np.abs((fold % 1) - 0.5) * 3.2
    ribs = []
    for i in range(n + 1):
        b = lo + (hi - lo) * i / n
        ribs.append((math.cos(b), math.sin(b)))
    p.part(leaf, paper, "cloth", 1.8, 1.8, bump=ridge)
    # Mist and hills in ink, in three washes.
    for k, (base, amp, al) in enumerate(((60, 7, 0.35), (51, 6, 0.5), (42, 5, 0.8))):
        edge = base + amp * np.sin(a * (5 + k) + k * 2.1) + amp * 0.5 * np.sin(a * (11 + 2 * k) + k)
        p.mark(np.maximum(r - edge, 33 - r), ink, al * 0.55, leaf)
    sun = p.circle((foot[0] + 20, foot[1] - 60), 6)
    p.mark(sun, gem if el else "b0503a", 0.9, leaf)
    p.mark(np.abs(r - 73) - 1.3, trim, 0.95, leaf)
    for i, (cx, cy) in enumerate(ribs):
        out = 77 if i in (0, n) else 34
        w = 4.6 if i in (0, n) else 2.4
        p.part(p.line([(foot[0] + cx * 5, foot[1] + cy * 5), (foot[0] + cx * out, foot[1] + cy * out)], w * 0.8, w), blade if i in (0, n) else dark(blade, 0.15), "metal", 1.6, 1.1, drop=1.2)
    p.part(p.circle(foot, 5), trim, "metal", 4, 1.5)
    p.part(p.circle(foot, 2.2), gem, "jade", 2, 0.9, drop=0)
    p.move()


def flute(p, el, jade=None):
    blade, trim, grip, tas, gem = SET[el]
    jade = jade or {"": "9fae8e", "wood": "5fb585", "fire": "c8604a", "earth": "c79a55", "metal": "e4e8e4", "water": "5b9fcf"}[el]
    p.move(-38, (0, 0), 1.0)
    p.y = p.y / 1.3
    d = p.box((0, 0), (56, 5.2), 4)
    p.part(d, jade, "jade", 5.2, 1.7)
    for x in (-52, -34, 14, 34, 52):
        p.part(p.box((x, 0), (2.1, 6)), trim, "metal", 2, 1.2, drop=0)
    for x in (-44, -20, -12, -4, 4, 24):
        p.mark(p.oval((x, -0.6), (2.1, 2.5)), dark(jade, 0.78), 1)
        p.mark(p.oval((x, 0.5), (1.5, 1.4)), dark(jade, 0.4), 0.6)
    p.move()
    tassel(p, (39, -28), tas, 24, 3)
    p.part(p.circle((39, -28), 3.2), gem, "jade", 3, 1.2, drop=1)


# Wide sleeves that fall open, a long skirt that spreads: hung out by the arms.
BODY = [(-9, -48), (-22, -45), (-40, -41), (-56, -36), (-57, -14), (-55, 8), (-44, 12), (-33, 9), (-24, -14), (-20, -18), (-17, 2), (-21, 24), (-29, 50), (-12, 54), (0, 52),
        (12, 54), (29, 50), (21, 24), (17, 2), (20, -18), (24, -14), (33, 9), (44, 12), (55, 8), (57, -14), (56, -36), (40, -41), (22, -45), (9, -48)]


def garment(p, col, deep, trim, kind="cloth", how=""):
    p.move(0, (0, -1), 1.0)
    p.part(p.oval((0, -44), (9, 5)), dark(deep, 0.5), "cloth", 3, 1.2)
    d = p.poly(curve(BODY, True, 4))
    folds = np.zeros(p.x.shape)
    for x, w in ((-15, 2.4), (-7, 2.0), (3, 2.2), (9, 2.0), (16, 2.4)):
        bend = x * (0.8 + np.maximum(p.y, 0) * 0.012)
        folds -= 2.6 * np.exp(-((p.x - bend) / w) ** 2) * step(8, 24, p.y)
    for s in (-1, 1):
        for k, x in enumerate((29, 38, 47)):
            folds -= 2.2 * np.exp(-((p.x * s - x - (p.y + 38) * (0.10 - k * 0.03)) / 2.0) ** 2) * step(-40, -22, p.y) * (p.x * s > 20)
        folds -= 2.4 * np.exp(-((p.x * s - 19) / 1.8) ** 2) * step(-40, -26, p.y) * step(2, -12, p.y)
    p.part(d, col, kind, 5, 1.6, bump=folds, grade=mix(col, deep, 0.6))
    p.mark(np.maximum(d, 46.5 - p.y + 0.003 * p.x ** 2), trim, 0.92, d + 0.8)
    for s in (-1, 1):
        cuff = np.maximum(d, 3.5 - p.y + 0.22 * np.abs(p.x * s - 44)) + 100 * (p.x * s < 28)
        p.mark(cuff, trim, 0.92, d + 0.8)
    return d


def collar(p, trim, deep, sash, gem):
    for s in (-1, 1):
        p.part(p.line([(s * 8, -48), (s * 6, -34), (-s * 1, -18), (-s * 8, -3)], 5, 4.4), trim, "cloth", 1.8, 1.1, drop=1.2)
    p.part(p.blob([(-17.5, -6), (0, -4), (17.5, -6), (17, 6), (0, 8), (-17, 6)]), sash, "cloth", 3, 1.3)
    p.mark(np.abs(p.y - 1) - 0.7, trim, 0.7, p.box((0, 1), (16.4, 6)))
    p.part(p.line([(3, 7), (5, 24), (3, 42)], 4.4, 3.2), sash, "cloth", 1.8, 1.0, drop=1.2)
    p.part(p.ring((3, 11), 3.6, 2.2), "b8d8b4", "jade", 1.2, 0.8, drop=0.8)
    p.part(p.circle((0, 1), 2.7), gem, "jade", 2.2, 0.9, drop=0)


def robe(p, el, tones=None):
    col, deep, trim = tones or CLOTH[el]
    d = garment(p, col, deep, trim)
    if el and not tones:
        for c in ((-19, 37), (18, 38), (-45, -8), (45, -8)):
            for k in range(3):
                p.mark(np.abs(p.oval((c[0] + (k - 1) * 3.6, c[1] - (k == 1) * 2), (3, 2.4))) - 0.5, light(trim, 0.2), 0.75, d)
    collar(p, trim, deep, dark(deep, 0.15), SET[el][4])


def mail(p, el, tones=None, cloth=None):
    """Fish-scale armour over a red or dark skirt, with shoulder guards and a round heart mirror."""
    blade, trim, grip, tas, gem = tones or SET[el]
    col, deep, _ = cloth or CLOTH[el]
    p.move(0, (0, -1), 1.04)
    steel = mix(blade, col, 0.18)
    skirt = p.poly(curve([(-20, 8), (20, 8), (31, 50), (12, 54), (0, 50), (-12, 54), (-31, 50)], True, 5))
    fold = np.sin(p.x * 0.55) * 1.3 * step(10, 30, p.y)
    p.part(skirt, col, "cloth", 5, 1.6, bump=fold, grade=deep)
    p.mark(np.maximum(skirt, 46 - p.y), trim, 0.9, skirt + 0.8)

    def scales(area, x0, x1, y0, y1, w=6.0, h=5.6):
        p.part(area, dark(steel, 0.45), "metal", 3, 1.6)
        rows = int((y1 - y0) / h) + 2
        for j in range(rows, -1, -1):
            for i in range(int((x1 - x0) / w) + 2):
                c = (x0 + i * w + (j % 2) * w / 2, y0 + j * h)
                s = np.maximum(p.blob([(c[0] - w * 0.5, c[1] - 3.6), (c[0] + w * 0.5, c[1] - 3.6), (c[0] + w * 0.48, c[1] + 1), (c[0], c[1] + 4.4), (c[0] - w * 0.48, c[1] + 1)]), area + 1.4)
                if (s < -0.5).any():
                    p.part(s, light(steel, 0.10 * ((i + j) % 3 == 0)), "metal", 2.2, 0.9, drop=0.8)
    for s in (-1, 1):
        scales(p.poly(curve([(s * 5, 8), (s * 21, 6), (s * 29, 36), (s * 12, 40)], True, 4)), min(s * 5, s * 29), max(s * 5, s * 29), 6, 38)
    scales(p.poly(curve([(-9, -45), (-19, -42), (-23, -26), (-19, -8), (-20, 6), (20, 6), (19, -8), (23, -26), (19, -42), (9, -45), (0, -38)], True, 5)), -24, 24, -42, 4)
    for s in (-1, 1):
        for k in range(3, -1, -1):
            y = -44 + k * 6.6
            p.part(p.blob([(s * (17 + k * 1.6), y), (s * (32 + k * 2.6), y + 3 + k), (s * (37 + k * 2.4), y + 10 + k), (s * (20 + k * 1.8), y + 9)]), steel, "metal", 2.6, 1.3, drop=1.2)
        p.part(p.circle((s * 21, -39), 5), trim, "metal", 3, 1.3)
    p.part(p.circle((0, -20), 9), trim, "metal", 3, 1.4)
    p.part(p.circle((0, -20), 5.6), light(blade, 0.1), "metal", 5, 0.9, drop=0)
    p.part(p.blob([(-21, 1), (0, 4), (21, 1), (21, 9), (0, 12), (-21, 9)]), grip, "lacquer", 2.6, 1.4)
    p.part(p.oval((0, 6.5), (6, 5.6)), trim, "metal", 3, 1.3)
    p.part(p.oval((0, 6.5), (2.6, 2.6)), gem, "jade", 2, 0.9, drop=0)
    p.part(p.blob([(-9, -47), (0, -42), (9, -47), (10, -41), (0, -35), (-10, -41)]), trim, "cloth", 2.4, 1.2)


def cloak(p, el, col=None, deep=None, trim=None, face=None):
    """A travelling cape: a high collar tied with cord, and a long fall of cloth."""
    c = CLOTH[el]
    col, deep, trim = col or c[0], deep or c[1], trim or c[2]
    p.move(0, (0, 0), 1.0)
    body = p.poly(curve([(-11, -42), (-25, -36), (-34, -12), (-41, 20), (-50, 48), (-30, 54), (-10, 50), (8, 55), (30, 52), (50, 46), (41, 18), (34, -12), (25, -36), (11, -42)], True, 5))
    folds = np.zeros(p.x.shape)
    for x, w in ((-38, 2.6), (-28, 2.4), (-17, 2.2), (17, 2.2), (28, 2.4), (38, 2.6)):
        folds -= 3.2 * np.exp(-((p.x - x * (0.45 + np.maximum(p.y + 36, 0) * 0.0068)) / w) ** 2) * step(-34, 0, p.y)
    p.part(body, col, "cloth", 5, 1.6, bump=folds, grade=mix(col, deep, 0.7))
    p.mark(np.maximum(body, 45 - p.y + 0.0016 * p.x ** 2 + 2 * np.sin(p.x * 0.2)), trim, 0.9, body + 0.8)
    inner = p.blob([(-4, -34), (4, -34), (9, 8), (14, 52), (-12, 50), (-8, 8)])
    p.part(np.maximum(inner, body + 0.5), face or dark(deep, 0.55), "cloth", 3, 1.0, drop=0)
    for s in (-1, 1):
        p.part(p.line([(s * 5, -34), (s * 9, 8), (s * 14, 50)], 3, 3), trim, "cloth", 1.4, 0.9, drop=1.2)
    for s in (-1, 1):
        p.part(p.blob([(0, -34), (s * 13, -54), (s * 23, -50), (s * 24, -38), (s * 12, -28)]), light(col, 0.06), "cloth", 4, 1.4)
        p.mark(p.line([(s * 1, -34), (s * 13, -53), (s * 22, -49)], 1.6), trim, 0.9)
    p.part(p.circle((0, -31), 3.6), "d8ac4c", "metal", 3, 1.2)
    p.part(p.line([(-1, -28), (-4, -16), (-2, -6)], 2, 1.6), trim, "cloth", 1, 0.9)
    p.part(p.line([(1, -28), (5, -14), (3, -2)], 2, 1.6), trim, "cloth", 1, 0.9)


# --- treasures ---

def needle(p):
    for i, (deg, k) in enumerate(((-24, 0.82), (24, 0.82), (0, 1.05))):
        p.move(deg, (0, 6), k)
        p.x = p.x / 1.45
        d = p.poly([(-0.6, -56), (0.6, -56), (3.4, 10), (2.6, 30), (0, 40), (-2.6, 30), (-3.4, 10)])
        p.part(d, "dfe9fb", "metal", 2.4, 1.5)
        p.part(p.oval((0, 24), (5.2, 7)), "d8b050", "metal", 3, 1.4, drop=1)
        p.part(p.oval((0, 24), (2, 3.4)), "2a1f3a", ink=0.8, drop=0)
    p.move()
    p.part(p.line([(0, 32), (-14, 40), (-4, 48), (16, 44), (30, 52)], 2.4, 1.6), "c8372f", "cloth", 1.2, 1.0)
    for c, r in (((0, -52), 9), ((-23, -36), 6), ((23, -36), 6)):
        p.aura(c, (r * 1.8, r * 1.8), "bcd4ff", 0.7)
        for a in range(4):
            v = (math.cos(a * math.pi / 2), math.sin(a * math.pi / 2))
            p.mark(p.line([(c[0], c[1]), (c[0] + v[0] * r, c[1] + v[1] * r)], 2.2, 0.1, False), "ffffff", 0.95)


def mirror(p, rim="a8803c", glass="9fb8b4", bone=False):
    """A round bronze mirror, polished side out, with a cord through the knob behind it."""
    p.move()
    p.part(p.line([(0, 36), (-6, 44), (4, 50)], 3), "b8342a", "cloth", 1.4, 1.0)
    tassel(p, (2, 42), "b8342a", 9, 2)
    c = (0, -8)
    p.part(p.circle(c, 42), rim, "metal", 4, 1.8, grade=dark(rim, 0.3))
    r, a = np.hypot(p.x, p.y + 8), np.arctan2(p.y + 8, p.x)
    p.mark(np.abs(r - 39) - 0.6, dark(rim, 0.65), 0.8)
    band = np.abs(r - 34.4) - 2.6
    p.mark(np.maximum(band, 0.5 - np.sin(a * 24 + np.sign(r - 34.4) * 0.8) * 1.4), light(rim, 0.35), 0.8)
    g = p.circle(c, 30)
    p.part(g, glass, "metal", 7, 1.4, grade=dark(glass, 0.4), drop=0)
    p.mark(p.poly([(-26, 0), (6, -40), (13, -38), (-21, 9)]), "f4f4e4", 0.32, g + 1.5)
    if bone:
        q = p.blob([(0, -25), (10, -20), (12, -9), (6, -1), (5, 6), (-5, 6), (-6, -1), (-12, -9), (-10, -20)])
        p.mark(q, "dfe6d8", 0.6, g + 1.5)
        for s in (-1, 1):
            p.mark(p.oval((s * 5, -10), (3.2, 3.8)), "1c2f38", 0.85, g)
        for x in (-2.4, 0, 2.4):
            p.mark(p.box((x, 3), (0.4, 2.6)), "1c2f38", 0.8, g)
    else:
        # What it shows: a hill, and the moon over it.
        p.mark(p.circle((9, -20), 4), "f2eccc", 0.6, g)
        p.mark(np.maximum(6 - 10 * np.exp(-((p.x + 6) / 9) ** 2) - p.y, g + 1.5), "4a6468", 0.55)


def bell(p, col="a87a34", crack=True, runes="4a2c12"):
    """A temple bell: straight shoulders, rows of knobs, a scalloped lip."""
    p.move()
    p.part(np.maximum(p.ring((0, -44), 8.4, 4.4), p.y + 39), col, "metal", 2.2, 1.4)
    lip = 40 + 2.6 * np.cos(p.x * 0.28)
    d = np.maximum(p.poly(curve([(-13, -42), (-23, -37), (-27, -20), (-28, 10), (-33, 38), (-33, 50), (33, 50), (33, 38), (28, 10), (27, -20), (23, -37), (13, -42)], True, 5)), p.y - lip)
    p.part(d, col, "metal", 15, 1.8, grade=dark(col, 0.4), rough=0.25)
    for y in (-32, -6, 14, 33):
        yy = y + 0.003 * p.x ** 2
        p.mark(np.abs(p.y - yy) - 0.9, light(col, 0.3), 0.8, d)
        p.mark(np.abs(p.y - yy - 1.9) - 0.7, dark(col, 0.65), 0.8, d)
    for j in range(3):
        for i in range(6):
            x = -20 + i * 8
            p.part(p.circle((x, -26 + j * 7 + 0.003 * x * x), 2.1), light(col, 0.12), "metal", 2, 0.8, drop=0.8)
    for i in range(5):
        x = -18 + i * 9
        for q in ([(x - 2, 0), (x + 2, 0)], [(x, -2), (x, 9)], [(x - 2.4, 4.4), (x + 2.4, 4.4)], [(x - 2, 9), (x + 2, 8)]):
            p.mark(p.line(q, 1.2, smooth=False), runes, 0.85, d)
    if crack:
        c = [(9, 40), (13, 28), (7, 21), (14, 12), (10, 4), (15, -3)]
        p.mark(p.line(c, 2.8, 0.8, False), "1c0a06", 1, d)
        p.mark(p.line(c, 1.1, 0.3, False), "f0a040", 1, d)


def scale(p, col="3f9fb8"):
    p.move(8)
    d = p.poly(curve([(0, -54), (22, -42), (38, -14), (36, 16), (20, 40), (0, 54), (-20, 40), (-36, 16), (-38, -14), (-22, -42)], True, 6))
    grow = np.hypot(p.x * 0.9, p.y + 50)
    p.part(d, col, "glass", 13, 1.9, bump=np.sin(grow * 0.62) * 0.55, grade="2a5a9a")
    for i in range(1, 6):
        p.mark(np.abs(grow - i * 17) - 0.7, "d2f6f0", 0.45, d)
    for i in range(-3, 4):
        p.mark(p.line([(0, -50), (i * 9, 0), (i * 7.4, 46)], 1.0, 0.3), "0f3b5c", 0.35, d)
    p.mark(p.oval((-13, -18), (6, 15)), "ffffff", 0.5, d, soft=6)
    p.mark(np.abs(d + 3.4) - 0.8, "f2cf78", 0.8)
    p.move()


def gourd(p, col="b5652c", cup=False):
    p.move(6)
    d1, d2 = p.circle((0, 22), 30), p.circle((0, -18), 18)
    k = 9.0
    h = np.clip(0.5 + 0.5 * (d2 - d1) / k, 0, 1)
    d = d2 * (1 - h) + d1 * h - k * h * (1 - h)
    d = np.minimum(d, p.box((0, -38), (5, 7), 2))
    p.part(d, col, "lacquer", 24, 2.0, grade=mix(col, "5a2413", 0.45))
    for s in (-1, 1):
        p.mark(p.line([(s * 4, -38), (s * 15, -18), (s * 7, 0), (s * 25, 20), (s * 10, 50)], 0.9), dark(col, 0.55), 0.35, d)
    p.part(p.box((0, -48), (4.6, 5), 2), "7d2b22", "lacquer", 3.6, 1.6)
    p.part(p.line([(-12, -2), (0, 2), (12, -2)], 5.4), "c23a2e", "cloth", 2.4, 1.3)
    p.part(p.line([(10, 0), (20, 8), (17, 20), (23, 32)], 3.6, 2.2), "c23a2e", "cloth", 1.8, 1.1)
    p.part(p.line([(9, 0), (14, 13), (10, 26)], 3.4, 2.0), "d9503e", "cloth", 1.8, 1.1)
    p.shine((-12, 12), (4, 10), 0.6)
    p.shine((-7, -24), (2.6, 5), 0.6)
    p.move()


def brushpen(p, hair="2b2430", body="7a3b26", gold="d8ab4c", ink="17121c"):
    p.move(38, (0, 0), 1.03)
    p.x = p.x / 1.4
    p.part(p.box((0, -20), (3.7, 34), 3), body, "lacquer", 3.7, 1.7)
    for y in (-48, -34, 8):
        p.part(p.box((0, y), (4.6, 2.2), 1), gold, "metal", 2, 1.1, drop=0)
    p.part(p.poly([(-4.4, 12), (4.4, 12), (5.6, 20), (-5.6, 20)]), gold, "metal", 2.6, 1.4)
    p.part(p.blob([(-5.4, 20), (5.4, 20), (7.4, 30), (4.4, 42), (0, 57), (-4.4, 42), (-7.4, 30)]), light(hair, 0.55), "cloth", 5, 1.6, grade=ink)
    for x in (-3, 0, 3):
        p.mark(p.line([(x, 22), (x * 1.4, 34), (0, 54)], 0.9, 0.3), dark(ink, 0.4), 0.5)
    p.part(p.line([(0, -54), (4, -60)], 1.6), "c8372f", ink=0.8)
    p.move()


def root(p):
    skin = "d9ab66"
    p.move()
    for q, w in (([(-6, 8), (-18, 24), (-16, 40), (-27, 53)], 11), ([(6, 8), (16, 24), (12, 40), (22, 54)], 11), ([(-10, -8), (-27, -2), (-33, 12), (-46, 16)], 8), ([(10, -8), (26, -4), (35, 8), (47, 8)], 8), ([(0, 14), (2, 34), (-3, 50)], 7)):
        p.part(p.line(q, w, 1.4), skin, "matte", 4, 1.6, rough=0.3)
    d = p.blob([(-9, -24), (9, -24), (15, -10), (15, 8), (9, 20), (-9, 20), (-15, 8), (-15, -10)])
    p.part(d, skin, "matte", 12, 1.7, rough=0.3, grade="b67d3e")
    for i, y in enumerate((-15, -9, 9, 14)):
        p.mark(p.line([(-12 + i % 2 * 3, y), (0, y + 2), (11 - i % 2 * 4, y)], 1.0), "7a4a20", 0.7, d)
    for s in (-1, 1):
        p.mark(p.line([(s * 7, -3), (s * 4.5, -4.6), (s * 2, -3)], 1.3), "4a2612", 1, d)
    p.mark(p.line([(-3, 4), (0, 6), (3, 4)], 1.2), "4a2612", 1, d)
    for a, k in ((-60, 0.9), (60, 0.9), (-26, 1.05), (26, 1.05), (0, 1.1)):
        p.move(a, (0, -24), k)
        q = p.blob([(0, 0), (6, -10), (5, -20), (0, -29), (-5, -20), (-6, -10)])
        p.part(q, "5fae58", "matte", 5, 1.4, grade="2f7a42")
        p.mark(p.line([(0, -2), (0, -26)], 0.9), "c9ecab", 0.7, q)
    p.move()
    for c in ((-4, -29), (4, -30), (0, -35)):
        p.part(p.circle(c, 3.6), "d8382c", "jade", 3.4, 1.1, drop=1)


WEAPONS = {"sword": sword, "spear": spear, "hammer": hammer, "fan": fan, "flute": flute}
ARMOR = {"robe": robe, "mail": mail, "cloak": cloak}
CHARMS = {"needle": needle, "mirror": mirror, "bell": bell, "scale": scale, "gourd": gourd, "brush": brushpen, "root": root}
