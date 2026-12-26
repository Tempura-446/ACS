"""Goods, pills, herbs, cores, eggs, books, talisman paper and the everyday things that wake up."""
import math
import numpy as np
from brush import curve, turn, flip, light, dark, mix, rgb, step
from gear import tassel, wrap, gourd

EL = {"wood": "5fb878", "fire": "e2693f", "earth": "cda055", "metal": "d5dce0", "water": "4f94d4"}


# --- goods ---

def log_end(p, c, r):
    p.part(p.circle(c, r), "7a4a2a", "matte", 3, 2.4, rough=0.3)
    d = p.circle(c, r * 0.8)
    p.part(d, "e2b87c", "matte", 2.5, 0.9, drop=0)
    q = np.hypot(p.x - c[0] - 0.6, p.y - c[1]) + p.wash * 2.5
    for k in (0.2, 0.42, 0.62):
        p.mark(np.abs(q - r * k) - 0.75, "a06c3a", 0.8, d)


def g_wood(p):
    for y0, x0 in ((0, 0),):
        for c in ((-22, 21), (22, 21), (0, -17)):
            p.part(p.line([(c[0] + 3, c[1] - 3), (c[0] + 12, c[1] - 11)], 41, 38, False), "8a5632", "matte", 14, 2.6, rough=0.5)
            log_end(p, c, 21)
    p.part(p.line([(-46, 2), (-18, 0), (2, 4), (26, 0), (52, 4)], 4.6), "d8c07a", "cloth", 2, 1.4)


def rock(p, c, pts, col, seed=0):
    d = p.poly([(c[0] + x, c[1] + y) for x, y in pts])
    p.part(d, col, "matte", 7, 2.4, rough=0.7, grade=mix(col, "33404f", 0.35))
    return d


def g_stone(p):
    d = rock(p, (14, -12), [(-24, 14), (-20, -14), (-4, -26), (18, -20), (28, 2), (24, 18)], "93a5a6")
    p.mark(p.line([(10, -38), (16, -22), (8, -8)], 1.6, 0.4, False), "4b5d66", 0.8, d)
    d = rock(p, (-20, 14), [(-28, 20), (-30, -2), (-14, -20), (10, -18), (24, 0), (22, 20)], "a9b6b2")
    p.mark(p.line([(-24, -5), (-16, 10), (-26, 24)], 1.8, 0.4, False), "566770", 0.8, d)
    d = rock(p, (24, 22), [(-20, 14), (-22, 0), (-8, -14), (12, -12), (24, 4), (20, 14)], "8797a0")
    for x, y in ((-34, 33), (2, 34), (38, 34), (-6, 36)):
        p.part(p.oval((x, y), (6, 2.6)), "5e9a52", "matte", 2, 1, drop=0)


def ear(p, a, at, k=1.0):
    p.move(a, at, k)
    p.part(p.line([(0, 52), (0, 6), (2, -34)], 2.6, 1.8), "b98a2e", "matte", 1.2, 1.2)
    for i in range(6):
        for s in (-1, 1):
            c = (s * 5.4 + 1.2, -6 - i * 7.4)
            q = turn([(0, 8), (4.4, 2), (3.4, -5), (0, -9), (-3.4, -5), (-4.4, 2)], s * 24, c)
            p.part(p.blob(q), "f0c44e" if s < 0 else "e0a936", "matte", 4, 1.3, drop=0.8)
            p.mark(p.line([(c[0] + s * 3, c[1] - 7), (c[0] + s * 7, c[1] - 15)], 0.9, 0.3), "f4d97c", 0.9)
    p.part(p.blob([(1, -44), (5, -50), (2, -58), (-1, -50)]), "f0c44e", "matte", 3, 1.2)
    p.move()


def g_rice(p):
    ear(p, -24, (-8, 4))
    ear(p, 22, (8, 4))
    ear(p, 0, (0, 0), 1.05)
    p.part(p.blob([(-13, 29), (0, 32), (13, 29), (13, 38), (0, 41), (-13, 38)]), "c23a2e", "cloth", 3, 1.6)


def bowl(p, y=8, col="3f78b8", w=46, h=36, trim="e8eef4"):
    d = p.poly(curve([(-w, y), (0, y + 3), (w, y), (w - 8, y + h * 0.55), (w * 0.44, y + h), (0, y + h + 2), (-w * 0.44, y + h), (-w + 8, y + h * 0.55)], True, 6))
    p.part(d, col, "lacquer", 16, 2.2, grade=dark(col, 0.25))
    p.mark(np.abs(p.y - y - 6 - 0.0008 * p.x ** 2) - 1.0, trim, 0.9, d)
    for i in range(7):
        x = -34 + i * 11.4
        p.mark(np.abs(p.oval((x, y + 15), (4.4, 3.2))) - 0.7, trim, 0.7, d)
    p.part(p.poly([(-w * 0.4, y + h), (w * 0.4, y + h), (w * 0.34, y + h + 7), (-w * 0.34, y + h + 7)]), dark(col, 0.2), "lacquer", 3, 1.8)
    return d


def g_meals(p):
    d = p.blob([(-44, 8), (-38, -12), (-20, -27), (0, -31), (20, -27), (38, -12), (44, 8), (0, 14)])
    p.part(d, "f6f1e4", "matte", 20, 2.0, rough=0.5)
    for i in range(42):
        a, r = i * 2.4, 5.4 * math.sqrt(i)
        c = (math.cos(a) * r * 1.12, -8 + math.sin(a) * r * 0.62)
        p.mark(np.abs(p.oval(c, (2.6, 1.5))) - 0.4, "c9b996", 0.55, d)
    p.part(p.oval((-10, -26), (8, 4)), "e8683c", "matte", 3, 1.2)
    p.part(p.line([(4, -28), (16, -24), (24, -18)], 5), "5fae58", "matte", 2, 1.2)
    p.part(p.line([(36, -50), (10, -8)], 3.4, 2.4, False), "8e3d28", "lacquer", 1.6, 1.3)
    p.part(p.line([(46, -44), (18, -6)], 3.4, 2.4, False), "a04a30", "lacquer", 1.6, 1.3)
    bowl(p)
    for x in (-24, -8):
        p.mark(p.line([(x, -36), (x - 4, -43), (x + 3, -50), (x, -57)], 2.2, 0.6), "ffffff", 0.4)


def leaf(p, a, at, long, wide, col, vein="d8f0b4", dk=None):
    p.move(a, at)
    q = p.blob([(0, 0), (wide, -long * 0.34), (wide * 0.72, -long * 0.72), (0, -long), (-wide * 0.72, -long * 0.72), (-wide, -long * 0.34)])
    p.part(q, col, "matte", wide * 0.9, 1.7, grade=dk or dark(col, 0.3))
    p.mark(p.line([(0, -2), (0, -long * 0.92)], 1.3, 0.5), vein, 0.75, q)
    for i in range(1, 4):
        for s in (-1, 1):
            y = -long * (0.18 + i * 0.17)
            p.mark(p.line([(0, y), (s * wide * 0.75, y - wide * 0.5)], 0.8, 0.3), vein, 0.55, q)
    p.move()


def bloom(p, c, n, r, col, heart="f2c94e", k=1.0):
    for i in range(n):
        p.move(i * 360 / n, c, k)
        q = p.blob([(0, 0), (r * 0.36, -r * 0.45), (r * 0.3, -r * 0.88), (0, -r), (-r * 0.3, -r * 0.88), (-r * 0.36, -r * 0.45)])
        p.part(q, col, "matte", r * 0.4, 1.5, drop=1.2)
        p.mark(p.line([(0, -r * 0.2), (0, -r * 0.8)], 0.9, 0.3), dark(col, 0.35), 0.4, q)
    p.move()
    p.part(p.circle(c, r * 0.26), heart, "matte", 3, 1.2, drop=1)


def g_herbs(p):
    p.part(p.line([(0, 52), (-2, 20), (2, -18)], 4.4, 3), "4f8f45", "matte", 2, 1.6)
    for a, at, l, w in ((-72, (-1, 34), 46, 11), (70, (0, 28), 46, 11), (-50, (0, 14), 40, 9.5), (48, (1, 8), 40, 9.5)):
        leaf(p, a, at, l, w, "62b352")
    bloom(p, (2, -26), 6, 25, "9fdcf4")


def crystal(p, x, y, w, h, col, a=0.0):
    p.move(a, (x, y))
    d = p.poly([(0, -h), (w, -h * 0.62), (w, h * 0.2), (0, h * 0.42), (-w, h * 0.2), (-w, -h * 0.62)])
    p.part(d, col, "glass", 4, 2.0, grade=dark(col, 0.25))
    p.mark(p.poly([(0, -h), (w * 0.28, -h * 0.5), (w * 0.2, h * 0.38), (-w * 0.3, h * 0.32), (-w * 0.3, -h * 0.5)]), light(col, 0.7), 0.55, d + 1)
    p.mark(p.poly([(-w, -h * 0.62), (0, -h), (-w * 0.3, -h * 0.5), (-w * 0.3, h * 0.32), (-w, h * 0.2)]), light(col, 0.45), 0.4, d + 1)
    p.move()


def g_spirit(p, col="4fc9d6"):
    p.aura((0, 0), (62, 62), col, 0.55)
    crystal(p, -26, 24, 11, 40, col, -20)
    crystal(p, 28, 24, 11, 38, dark(col, 0.1), 22)
    crystal(p, 0, 16, 16, 66, col)
    p.shine((-6, -26), (2.4, 9), 0.9)


def g_ore(p):
    d = rock(p, (0, 4), [(-46, 26), (-42, -6), (-24, -28), (2, -36), (26, -26), (44, -2), (44, 28), (0, 34)], "5d6474")
    for c, r in (((-18, -8), 10), ((14, -14), 8), ((24, 12), 11), ((-6, 18), 9), ((-32, 16), 6)):
        q = p.poly([(c[0] + math.cos(i * 1.05 + r) * r * (1 if i % 2 else 0.72), c[1] + math.sin(i * 1.05 + r) * r * (1 if i % 2 else 0.72)) for i in range(6)])
        p.part(q, "e8a94a", "metal", 4, 1.4, drop=0.8)
        p.shine((c[0] - 2, c[1] - 3), (2, 2), 0.8)


def g_hide(p):
    pts = [(-30, -44), (-14, -34), (0, -46), (14, -34), (30, -44), (34, -26), (48, -18), (36, -4), (36, 14), (50, 28), (36, 36), (20, 34), (10, 50), (0, 42), (-10, 50), (-20, 34), (-36, 36), (-50, 28), (-36, 14), (-36, -4), (-48, -18), (-34, -26)]
    d = p.poly(curve(pts, True, 4))
    p.part(d, "a8683a", "cloth", 7, 2.2, rough=0.35)
    p.part(d + 7, "d9a86c", "cloth", 5, 0.8, rough=0.25, drop=0)
    p.mark(p.line([(0, -34), (0, 34)], 2.4, 1), "8a5530", 0.55, d + 7)
    for y in (-20, -8, 4, 16):
        for s in (-1, 1):
            p.mark(p.line([(s * 6, y), (s * 18, y - 5), (s * 24, y + 2)], 2.2, 0.5), "8a5530", 0.5, d + 7)


GOODS = {"wood": g_wood, "stone": g_stone, "rice": g_rice, "meals": g_meals, "herbs": g_herbs, "spirit": g_spirit, "ore": g_ore, "hide": g_hide}


# --- pills: [colour, colour of the marks, what is written on it] ---

PILL = {"qi": ("58b8d8", "eafcff", "swirl"), "heal": ("d8503f", "ffe2c8", "leaf"), "clarity": ("8fd8c0", "ffffff", "drop"), "calm": ("6f7fc8", "e4e8ff", "wave"),
        "vigor": ("e08a2e", "4a1f10", "stripe"), "foundation": ("b98a52", "fff0c4", "square"), "thunder": ("5f4fb0", "ffe667", "bolt"), "gold": ("f0b93a", "a0561a", "sun"), "renewal": ("ece4d4", "b0503f", "bone"),
        "root": ("5fb878", "effbd8", "leaf"), "age": ("e88aa0", "fff2f2", "flower"), "bone": ("8d97a6", "eef2f8", "bone"), "wit": ("f2d46a", "8a5a1c", "eye"), "sense": ("7c62c0", "f0e4ff", "eye"),
        "grace": ("f4b6c8", "b04a70", "flower"), "sorrow": ("4a8fa0", "dffaff", "wave"), "clear": ("a4d85a", "3f6a20", "drop"), "sea": ("2f6fc0", "d4f0ff", "swirl"), "truth": ("f4ecd2", "3a2c50", "taiji"), "slag": ("2e2a2c", "57504c", "crack")}


def pill(p, k):
    col, m, sign = PILL[k]
    bad = k == "slag"
    if not bad:
        p.aura((0, -8), (60, 60), light(col, 0.2), 0.55)
    # A small dish of lacquer to lie in.
    p.part(p.oval((0, 34), (45, 14)), "7a2620", "lacquer", 6, 2.0)
    p.part(p.oval((0, 31), (37, 9.5)), "3c120f", "lacquer", 5, 1.2, drop=0)
    p.mark(np.abs(p.oval((0, 32.5), (41, 11.8))) - 0.8, "e6b850", 0.95)
    c, r = (0, -4), 34
    d = p.circle(c, r) + (p.wash * 6 if bad else 0)
    p.part(d, col, "matte" if bad else "jade", 33, 2.2, rough=1.0 if bad else 0, grade=dark(col, 0.28))
    x, y = p.x - c[0], p.y - c[1]
    q, a = np.hypot(x, y), np.arctan2(y, x)

    def ink(s, al=0.9):
        p.mark(s, m, al, d + 2)
    if sign == "swirl":
        for i in range(3):
            pts = [(c[0] + math.cos(i * math.tau / 3 + t * 0.28) * (3 + t * 2.6), c[1] + math.sin(i * math.tau / 3 + t * 0.28) * (3 + t * 2.6)) for t in range(10)]
            ink(p.line(pts, 4.4, 0.8))
    elif sign == "leaf":
        for g in (-46, 0, 46):
            ink(p.blob(turn([(0, 12), (6, 0), (0, -20), (-6, 0)], g, (0, 0))))
    elif sign == "drop":
        ink(p.blob([(0, -24), (9, -4), (11, 5), (0, 15), (-11, 5), (-9, -4)]))
        p.mark(p.oval((-3, 3), (2.4, 4.4)), col, 0.9)
    elif sign == "wave":
        for i in (-1, 0, 1):
            ink(p.line([(-22 + abs(i) * 5, i * 11 - 4), (-11, i * 11 - 9), (0, i * 11 - 4), (11, i * 11 + 1), (22 - abs(i) * 5, i * 11 - 4)], 3.4, 2.2))
    elif sign == "stripe":
        for i, yy in enumerate((-22, -10, 3, 15)):
            for s in (-1, 1):
                ink(p.line([(s * 33, yy), (s * 20, yy + 3), (s * (7 + i % 2 * 4), yy)], 6, 0.6))
    elif sign == "square":
        # Earth over earth: three broken lines.
        for yy in (-15, -4, 7):
            for s in (-1, 1):
                ink(p.box((s * 8.6, yy), (6.2, 2.5), 1))
    elif sign == "bolt":
        ink(p.poly([(6, -28), (-13, 0), (-2, 0), (-8, 21), (14, -9), (3, -9)]), 1)
    elif sign == "sun":
        ink(np.abs(q - 11) - 1.7)
        ink(p.circle(c, 4))
        for i in range(8):
            b = i * math.tau / 8
            ink(p.line([(c[0] + math.cos(b) * 16, c[1] + math.sin(b) * 16), (c[0] + math.cos(b) * 24, c[1] + math.sin(b) * 24)], 3.6, 1, False))
    elif sign == "bone":
        ink(p.line([(-11, 7), (11, -15)], 5.4, smooth=False))
        for b in ((-15, 5), (-9, 12), (15, -13), (9, -20)):
            ink(p.circle(b, 4.8))
    elif sign == "flower":
        for i in range(5):
            b = i * math.tau / 5 - math.pi / 2
            ink(p.circle((c[0] + math.cos(b) * 10.4, c[1] + math.sin(b) * 10.4), 7))
        p.mark(p.circle(c, 4), col, 1)
    elif sign == "eye":
        ink(np.abs(p.blob([(-22, -4), (0, -17), (22, -4), (0, 9)])) - 1.6)
        ink(p.circle(c, 5.6))
    elif sign == "taiji":
        ink(np.abs(q - 19) - 1.4)
        half = np.minimum(np.maximum(q - 19, -x), p.circle((0, c[1] - 9.5), 9.5))
        ink(np.maximum(half, -p.circle((0, c[1] + 9.5), 9.5)))
        p.mark(p.circle((0, c[1] - 9.5), 3), col, 1)
        ink(p.circle((0, c[1] + 9.5), 3))
    elif sign == "crack":
        for b in (0.4, 2.2, 3.9, 5.2):
            p.mark(p.line([(c[0] + math.cos(b) * 6, c[1] + math.sin(b) * 6), (c[0] + math.cos(b + 0.3) * 18, c[1] + math.sin(b + 0.3) * 18), (c[0] + math.cos(b) * 31, c[1] + math.sin(b) * 31)], 1.6, 0.6, False), "0f0c0e", 0.9, d)
    if not bad:
        p.shine((-13, -21), (7, 4.6), 0.95)
        p.shine((-20, -11), (2.4, 2.4), 0.7)


# --- rare herbs, cores and star iron ---

def s_vine(p):
    p.part(p.line([(-34, 50), (-30, 20), (0, 16), (22, 2), (4, -18), (-18, -20), (-10, -44), (24, -48)], 5, 2.4), "3f7f3c", "matte", 2.4, 1.8)
    for a, at, l in ((-110, (-31, 30), 22), (30, (-14, 17), 24), (100, (20, 6), 26), (-40, (12, -10), 22), (-120, (-12, -21), 24), (20, (-12, -38), 18), (80, (18, -48), 26)):
        leaf(p, a, at, l, 7, "6cc25a")
    for c in ((30, -34), (-34, -6)):
        p.part(p.ring(c, 5, 2), "4f9447", ink=1.2)


def s_ginseng(p):
    from gear import root
    p.aura((0, 0), (60, 60), "ffe6a8", 0.5)
    root(p)


def s_lotus(p, col="ea5a3a", tip="ffc46a", glow="ff8a4a"):
    p.aura((0, 0), (60, 56), glow, 0.55)
    for row, (n, spread, r, w, y) in enumerate(((5, 72, 46, 11, 24), (4, 46, 42, 11, 27), (3, 26, 36, 10, 30))):
        for i in range(n):
            a = -spread + 2 * spread * i / (n - 1)
            p.move(a, (0, y))
            q = p.blob([(0, 0), (w, -r * 0.45), (w * 0.7, -r * 0.8), (0, -r * 1.12), (-w * 0.7, -r * 0.8), (-w, -r * 0.45)])
            p.part(q, tip, "matte", w * 0.9, 1.7, grade=dark(col, 0.05 * row), drop=2)
            p.mark(p.line([(0, -4), (0, -r)], 0.9, 0.3), dark(col, 0.4), 0.4, q)
    p.move()
    p.part(p.blob([(-30, 28), (0, 34), (30, 28), (16, 44), (0, 47), (-16, 44)]), "3f8a4c", "matte", 6, 1.8)


def berries(p, col, stem, glow, glass=False):
    p.aura((0, 4), (60, 60), glow, 0.55)
    p.part(p.line([(6, -52), (2, -30), (-4, -12)], 4.4, 2.4), stem, "matte", 2, 1.6)
    for q in ([(2, -30), (14, -16), (20, 2)], [(-2, -16), (-14, -6), (-20, 6)], [(-3, -14), (0, 8), (0, 22)]):
        p.part(p.line(q, 2.8, 2), stem, "matte", 1.4, 1.3)
    leaf(p, 66, (4, -40), 34, 10, "6aa84e")
    leaf(p, -70, (3, -34), 30, 9, "6aa84e")
    for c, r in (((-21, 14), 16), ((21, 11), 16), ((0, 32), 17)):
        p.part(p.circle(c, r), col, "glass" if glass else "jade", r, 1.9, grade=dark(col, 0.25))
        p.shine((c[0] - 5, c[1] - 6), (4, 3), 0.95)


def s_crow(p):
    berries(p, "f0922e", "6b4a2a", "ffcf5a")


def s_dew(p):
    berries(p, "a4dcf4", "6f8fae", "cfeeff", True)


def s_yam(p):
    for q, w in (([(-40, 24), (-14, 14), (10, 22), (40, 10)], 25), ([(-16, 40), (6, 28), (22, 40)], 15)):
        d = p.part(p.line(q, w, w * 0.62), "cf9a45", "matte", 9, 2.0, rough=0.5)
        for i in range(7):
            x = q[0][0] + (i + 0.5) * (q[-1][0] - q[0][0]) / 7
            p.mark(p.line([(x, -20), (x + 3, 20), (x, 60)], 1.1), "8a5a22", 0.45, d)
    p.part(p.line([(-20, 10), (-16, -14), (-22, -40)], 3, 2), "4f8f45", "matte", 1.4, 1.4)
    for a, at in ((-60, (-17, -6)), (56, (-17, -12)), (-34, (-19, -26)), (40, (-19, -28)), (0, (-22, -36))):
        leaf(p, a, at, 24, 6, "6fb656")


def s_marrow(p):
    p.aura((0, 8), (58, 50), "f0ead0", 0.5)
    rock(p, (0, 2), [(-48, -40), (48, -40), (44, -26), (22, -20), (14, -30), (4, -12), (-6, -28), (-22, -14), (-32, -30), (-46, -24)], "7d7a78")
    d = p.blob([(4, -16), (12, 6), (17, 22), (4, 36), (-9, 22), (-4, 6)])
    p.part(d, "efe6cc", "jade", 12, 2, grade="d8b878")
    p.shine((-1, 16), (2.6, 6), 0.95)
    p.part(p.oval((2, 47), (30, 6)), "efe6cc", "jade", 4, 1.7)


def s_frond(p):
    p.part(p.line([(0, 54), (0, 10), (6, -50)], 3.6, 1.6), "8d98a6", "metal", 1.6, 1.5)
    for i in range(8):
        for s in (-1, 1):
            y = 38 - i * 11
            leaf(p, s * (62 - i * 3), (i * 0.6, y), 38 - abs(i - 2) * 4, 5.4, "d3dde8", "ffffff", "8fa0b8")


def s_swordgrass(p):
    p.aura((0, 0), (56, 60), "dfe8ff", 0.5)
    for a, l, w in ((-44, 64, 5), (44, 64, 5), (-24, 82, 6), (24, 82, 6), (0, 100, 7)):
        p.move(a, (0, 48))
        d = p.poly([(-w * 0.5, 0), (w * 0.5, 0), (w, -l * 0.55), (0, -l), (-w, -l * 0.55)])
        p.part(d, "c4d8dc", "metal", 1.6, 1.6, bump=np.maximum(0, w - np.abs(p.x)) * 0.6, grade="4f8a72")
    p.move()
    p.part(p.blob([(-20, 46), (0, 42), (20, 46), (14, 54), (-14, 54)]), "6b4a32", "matte", 4, 1.6)


def s_orchid(p):
    p.aura((6, -14), (54, 50), "bfe2ff", 0.5)
    for a, l in ((-52, 52), (50, 50), (-26, 60)):
        leaf(p, a, (-4, 52), l, 5, "5f9f8a")
    p.part(p.line([(-4, 52), (0, 20), (10, -6)], 3, 2), "5f8f6a", "matte", 1.4, 1.4)
    for a, w in ((0, 9), (72, 10), (-72, 10), (140, 8), (-140, 8)):
        p.move(a, (10, -14))
        q = p.blob([(0, 0), (w, -16), (w * 0.6, -28), (0, -36), (-w * 0.6, -28), (-w, -16)])
        p.part(q, "eaf6ff", "matte", 8, 1.7, grade="8ab8ee", drop=1.6)
    p.move()
    p.part(p.blob([(10, -18), (18, -8), (14, 4), (10, 8), (6, 4), (2, -8)]), "7a6fd0", "matte", 5, 1.5)
    p.part(p.circle((10, -14), 3.4), "ffe08a", "matte", 3, 1.1)
    for c in ((-34, -34), (40, 20), (-22, 10)):
        for i in range(3):
            v = (math.cos(i * math.pi / 3) * 5, math.sin(i * math.pi / 3) * 5)
            p.mark(p.line([(c[0] - v[0], c[1] - v[1]), (c[0] + v[0], c[1] + v[1])], 1.4, smooth=False), "ffffff", 0.9)


def s_star(p):
    p.aura((0, 0), (62, 62), "a8bcff", 0.55)
    d = rock(p, (0, 0), [(-40, 18), (-28, -22), (-4, -34), (26, -30), (42, -2), (30, 28), (-10, 38)], "4f5a80")
    for c, r in (((-14, -4), 7), ((14, -14), 8), ((16, 14), 6), ((-14, 20), 5)):
        for i in range(4):
            b = i * math.pi / 2
            p.mark(p.line([c, (c[0] + math.cos(b) * r, c[1] + math.sin(b) * r)], 3, 0.2, False), "eef4ff", 1, d)


def core(p, el):
    col = EL[el]
    p.aura((0, 0), (62, 62), col, 0.7)
    d = p.circle((0, 0), 37)
    p.part(d, col if el != "metal" else "b8c4d4", "glass", 34, 2.2, grade=dark(col, 0.45))
    for i in range(3):
        pts = [(math.cos(i * math.tau / 3 + t * 0.3) * (2 + t * 2.7), math.sin(i * math.tau / 3 + t * 0.3) * (2 + t * 2.7)) for t in range(11)]
        p.mark(p.line(pts, 6, 0.6), light(col, 0.75), 0.75, d + 2)
    p.mark(p.circle((0, 0), 9), "ffffff", 0.8, soft=7)
    p.shine((-14, -18), (7, 5), 0.95)


SIMPLES = {"vine": s_vine, "ginseng": s_ginseng, "lotus": s_lotus, "crow": s_crow, "yam": s_yam, "marrow": s_marrow, "frond": s_frond,
           "swordgrass": s_swordgrass, "orchid": s_orchid, "dew": s_dew, "star": s_star}


def egg(p, el):
    col = {"metal": "dfe4ea"}.get(el, EL[el])
    p.part(p.oval((0, 42), (44, 10)), "a8763c", "matte", 5, 1.8, rough=0.5)
    for i in range(12):
        x = -42 + i * 7.6
        p.part(p.line([(x, 46), (x + (-6 if i % 2 else 8), 36)], 3, 1.6, False), "d8a85a" if i % 3 else "8a5a2a", "matte", 1.4, 1.0, drop=0.6)
    d = p.poly(curve([(0, -50), (20, -34), (31, -4), (29, 22), (16, 39), (0, 43), (-16, 39), (-29, 22), (-31, -4), (-20, -34)], True, 6))
    p.part(d, light(col, 0.18), "matte", 26, 2.2, grade=dark(col, 0.18))
    for c, r in (((12, -14), 5), ((-12, 8), 6), ((14, 16), 7), ((-4, -28), 4), ((-20, 24), 4), ((2, 28), 5), ((22, 0), 3)):
        p.mark(p.oval(c, (r, r * 0.8)) + p.wash * 2, dark(col, 0.45), 0.6, d)
    p.mark(p.line([(-29, 6), (-12, -6), (2, 2), (16, -4), (30, 4)], 2.2), light(col, 0.75), 0.6, d)
    p.shine((-11, -20), (6, 10), 0.75)


# --- books ---

def book(p, el):
    """A form: a bound manual with a painted label."""
    col = {"wood": "2f7a52", "fire": "a8332a", "earth": "a0702e", "metal": "5a6478", "water": "2c5c9c"}[el]
    p.move(-10, (0, 0))
    p.part(p.box((4, 4), (33, 43), 2), "e8dcc0", "matte", 2, 2.0)
    for i in range(5):
        p.mark(p.box((37.4 - i * 1.6, 5), (0.35, 40)), "9a8a68", 0.8)
    d = p.box((-2, -1), (33, 43), 2)
    p.part(d, col, "cloth", 3, 2.0)
    p.mark(np.abs(p.box((-2, -1), (29, 39), 1)) - 0.6, light(col, 0.4), 0.55, d)
    p.mark(p.box((-26, -1), (0.8, 43)), dark(col, 0.45), 0.8, d)
    for y in (-34, -18, -1, 16, 32):
        p.part(p.line([(-35, y), (-26, y)], 2, smooth=False), "f0e2bc", "cloth", 1, 0.8, drop=0.4)
    p.part(p.box((-9, -16), (8.5, 22), 1), "f6ecd2", "matte", 1.6, 1.3, drop=1)
    for i, y in enumerate((-31, -21, -11, -1)):
        for q in ([(-14, y - 2), (-4, y - 2.6)], [(-9, y - 4.4), (-9.6, y + 3)], [(-14, y + 3), (-9, y), (-4, y + 3)] if i % 2 else [(-13, y + 1.6), (-5, y + 1)]):
            p.mark(p.line(q, 1.6, 0.9), "2a1a18", 0.95)
    c = (13, 20)
    p.mark(np.abs(p.circle(c, 11)) - 0.9, "f0cf7a", 0.95, d)
    p.mark(p.poly([(10, 27), (24, 9), (13, 25)]), "f0cf7a", 0.95, d)
    p.mark(p.line([(6, 24), (15, 29)], 2, smooth=False), "f0cf7a", 0.95, d)
    p.move()


def scroll(p, el):
    """A heart method: a painted scroll, half unrolled."""
    col = {"wood": "3f9464", "fire": "c04030", "earth": "b8822f", "metal": "78849c", "water": "3a72b8"}[el]
    p.move(-8, (0, 0))
    d = p.box((0, 0), (31, 40))
    p.part(d, "f4e8cb", "matte", 2, 1.9, rough=0.12)
    p.mark(p.box((-28.4, 0), (2.8, 40)), col, 0.9, d)
    p.mark(p.box((28.4, 0), (2.8, 40)), col, 0.9, d)
    # Someone sitting, and the Qi going round.
    for r, al in ((22, 0.35), (17, 0.5)):
        p.mark(np.abs(p.circle((0, -1), r)) - 0.8, col, al, d)
    p.mark(p.circle((0, -13), 5.4), "2a1a18", 0.9)
    p.mark(p.blob([(-4, -7), (4, -7), (9, 4), (6, 9), (-6, 9), (-9, 4)]), "2a1a18", 0.9)
    p.mark(p.blob([(-17, 13), (0, 7), (17, 13), (12, 18), (-12, 18)]), "2a1a18", 0.9)
    for y in (-13, -3, 5):
        p.mark(p.circle((0, y), 1.9), light(col, 0.45), 1)
    for s in (-1, 1):
        p.part(p.box((0, s * 42), (40, 4), 3), "5b2a20", "lacquer", 3.6, 1.6)
        p.part(p.box((0, s * 42), (33, 6.6), 4), "ead9b0", "matte", 6, 1.7, drop=2)
        for x in (-41, 41):
            p.part(p.box((x, s * 42), (3, 5.4), 2), "d9ac4a", "metal", 3, 1.3, drop=1)
    p.move()
    tassel(p, (43, 34), col, 12, 2)


# --- everyday things ---

def t_brick(p):
    p.part(p.poly([(-46, 0), (18, -24), (48, -8), (-16, 18)]), "c98a68", "matte", 2, 2.2, rough=0.6)
    d = p.poly([(-46, 0), (-16, 18), (-16, 40), (-46, 21)])
    p.part(d, "8e4f3a", "matte", 2, 2.0, rough=0.6, drop=0)
    d = p.poly([(-16, 18), (48, -8), (48, 13), (-16, 40)])
    p.part(d, "ad664a", "matte", 2, 2.0, rough=0.6, drop=0)
    p.mark(np.abs(p.poly([(2, 18), (30, 6), (30, 14), (2, 27)])) - 0.9, "5a2a1e", 0.8, d)


def t_broom(p):
    p.move(28, (0, 0))
    p.part(p.box((0, -26), (2.6, 32), 2), "a8804a", "matte", 2.6, 1.6)
    for i in range(-5, 6):
        p.part(p.line([(i * 0.9, 6), (i * 3, 26), (i * 4.6, 50 - abs(i))], 5, 2), "d8b05a" if i % 2 else "b88a3c", "matte", 2, 1.1, drop=0.8)
    for y in (8, 16):
        p.part(p.box((0, y), (6 + (y - 8) * 0.4, 2)), "a83a2c", "cloth", 1.6, 1.2)
    p.move()


def t_shoe(p):
    p.part(p.blob([(-46, 22), (0, 25), (44, 20), (47, 30), (0, 35), (-46, 32)]), "efe4c8", "cloth", 4, 2.0)
    d = p.poly(curve([(-46, 20), (-46, -8), (-38, -18), (-22, -16), (-6, 0), (18, 4), (40, 10), (47, 22), (0, 27)], True, 6))
    p.part(d, "3b4a66", "cloth", 9, 2.1, rough=0.2)
    p.part(p.oval((-32, -13), (13, 5)), "1a1c28", ink=1.6, drop=0)
    p.part(p.poly([(14, 8), (26, 6), (29, 15), (17, 18)]), "a8683f", "cloth", 2, 1.3)
    for q in ([(12, 9), (15, 9)], [(17, 5), (17.4, 8)], [(24, 4.4), (24.6, 7)], [(28, 11), (31, 10)], [(20, 19), (20, 16)]):
        p.mark(p.line(q, 1.2, smooth=False), "f2e2b0", 1)
    p.part(p.oval((40, 16), (4, 3.4)), "e0a888", "matte", 2.6, 1.2, drop=0)


def t_umbrella(p):
    p.part(p.box((0, 22), (2.2, 32), 1), "a87846", "matte", 2, 1.5)
    p.part(p.box((0, 50), (3.2, 5), 2), "7a2f22", "lacquer", 2.4, 1.4)
    d = p.poly(curve([(0, -46), (24, -34), (44, -14), (53, 8)], False, 6) + curve([(53, 8), (40, 2), (27, 8), (14, 2), (0, 8), (-14, 2), (-27, 8), (-40, 2), (-53, 8)], False, 4) + curve([(-53, 8), (-44, -14), (-24, -34), (0, -46)], False, 6))
    p.part(d, "c8452f", "cloth", 9, 2.1, bump=np.abs(np.sin(p.x / np.maximum(8, (p.y + 50) * 0.24))) * 1.2)
    for x in (-53, -27, 0, 27, 53):
        p.mark(p.line([(0, -46), (x * 0.55, -26), (x, 8)], 1.1), "5a1612", 0.65, d)
    for c in ((-22, -12), (20, -16), (2, -26)):
        for i in range(5):
            b = i * math.tau / 5
            p.mark(p.circle((c[0] + math.cos(b) * 3.8, c[1] + math.sin(b) * 3.8), 2.7), "ffe9d8", 0.95, d)
        p.mark(p.circle(c, 1.8), "f0b93a", 1, d)
    p.part(p.box((0, -48), (2.6, 5), 2), "5a3a22", "lacquer", 2, 1.4)


def t_pillow(p):
    d = p.poly(curve([(-46, -4), (-34, -20), (0, -13), (34, -20), (46, -4), (45, 22), (32, 30), (-32, 30), (-45, 22)], True, 6))
    p.part(d, "eef4f4", "jade", 14, 2.1, grade="b4cce0")
    p.mark(np.abs(d + 5) - 0.7, "2f62a8", 0.8)
    for x in (-24, 0, 24):
        bl = "2f62a8"
        for i in range(5):
            b = i * math.tau / 5 + x
            p.mark(p.circle((x + math.cos(b) * 4.6, 8 + math.sin(b) * 4.6), 3), bl, 0.85, d)
    p.mark(p.line([(-36, 18), (-12, 14), (12, 20), (36, 14)], 1.6), "2f62a8", 0.8, d)
    p.shine((-20, -7), (10, 2.4), 0.9)


def t_hoe(p):
    p.move(32, (0, 0))
    p.part(p.box((0, 6), (3, 50), 2), "a87642", "matte", 3, 1.7)
    p.part(p.poly(curve([(-8, -48), (8, -48), (30, -38), (33, -22), (26, -24), (10, -34), (-8, -36)], True, 5)), "8c98a4", "metal", 3, 1.9)
    p.part(p.box((0, -42), (6, 7), 2), "5f6a76", "metal", 3, 1.6)
    p.move()


def t_wok(p):
    for s in (-1, 1):
        p.part(np.abs(p.oval((s * 46, -4), (8, 7))) - 2, "5a5f6a", "metal", 2, 1.6)
    d = p.poly(curve([(-46, -6), (0, -2), (46, -6), (36, 20), (16, 33), (0, 35), (-16, 33), (-36, 20)], True, 6))
    p.part(d, "4a4f5a", "metal", 16, 2.2)
    p.part(p.oval((0, -6), (46, 13)), "7a808c", "metal", 4, 2.0)
    p.part(p.oval((0, -4), (40, 9.4)), "23252c", "metal", 6, 1.2, drop=0)
    p.part(p.line([(10, -8), (30, -34), (42, -48)], 5, 4), "b08048", "matte", 2.4, 1.6)
    p.mark(p.oval((-14, -3), (13, 2.4)), "c88a3a", 0.7)


def t_censer(p):
    for s in (-1, 1):
        p.part(p.line([(s * 18, 28), (s * 24, 46)], 8, 5), "a8742e", "metal", 3, 1.7)
        p.part(np.abs(p.oval((s * 35, -8), (8, 10))) - 2.4, "b8843a", "metal", 2.2, 1.6)
    d = p.poly(curve([(-34, -4), (0, 0), (34, -4), (36, 14), (24, 30), (0, 34), (-24, 30), (-36, 14)], True, 6))
    p.part(d, "c08a3a", "metal", 14, 2.1, grade="7a4c1e")
    p.mark(np.abs(p.y - 10) - 1, "6a3c14", 0.7, d)
    p.part(p.oval((0, -5), (36, 8)), "d8a850", "metal", 3, 1.8)
    p.part(p.oval((0, -5), (29, 5)), "3a2018", ink=1.0, drop=0)
    for x in (-8, 0, 8):
        p.part(p.line([(x, -6), (x * 1.4, -34)], 2, smooth=False), "8a3a2a", ink=0.9, drop=0)
        p.mark(p.circle((x * 1.4, -35), 2.6), "ff8a3a", 1, soft=1.6)
        p.mark(p.line([(x * 1.4, -38), (x * 1.4 - 4, -45), (x * 1.4 + 3, -51), (x * 1.4, -57)], 2.6, 0.8), "ffffff", 0.45)


def t_can(p):
    p.part(p.line([(26, 8), (40, -12), (50, -26)], 8, 5), "5a94a8", "metal", 3, 1.8)
    p.part(p.poly(turn([(-9, -3), (9, -3), (6, 4), (-6, 4)], 40, (51, -28))), "78b0c0", "metal", 2, 1.6)
    p.part(np.abs(p.oval((-24, -8), (20, 26))) - 2.6, "4a7f92", "metal", 2.4, 1.7)
    d = p.poly(curve([(-25, -16), (0, -13), (25, -16), (30, 32), (0, 38), (-30, 32)], True, 6))
    p.part(d, "5f9fb4", "metal", 13, 2.1, grade="356a80")
    for y in (-4, 24):
        p.mark(np.abs(p.y - y - 0.004 * p.x ** 2) - 1, "d8f0f4", 0.6, d)
    p.part(p.oval((0, -16), (25, 6)), "2a4c5a", "metal", 3, 1.7, drop=0)
    for c in ((44, -2), (50, 10), (38, 14)):
        p.part(p.blob([(c[0], c[1] - 5), (c[0] + 3, c[1] + 1), (c[0], c[1] + 4), (c[0] - 3, c[1] + 1)]), "8fd4f4", "glass", 3, 1.0, drop=0)


def t_pestle(p):
    p.part(p.line([(6, 2), (26, -30), (36, -46)], 9, 12), "c4c8c0", "matte", 5, 2.0, rough=0.4)
    d = p.poly(curve([(-38, -4), (0, 0), (38, -4), (32, 24), (20, 38), (0, 40), (-20, 38), (-32, 24)], True, 6))
    p.part(p.oval((0, -4), (38, 10)), "a8aca4", "matte", 4, 2.0, rough=0.4)
    p.part(p.oval((0, -3), (31, 6.6)), "5f7a4a", "matte", 4, 1.2, rough=0.5, drop=0)
    p.part(p.line([(4, -2), (14, -14)], 9, 9, False), "c4c8c0", "matte", 5, 1.6, rough=0.3)
    p.part(np.maximum(d, -p.oval((0, -4), (38, 9.6))), "b4b8b0", "matte", 14, 2.1, rough=0.5, grade="7a8480")


def t_dummy(p):
    p.part(p.box((0, 34), (4, 20), 1), "7a5230", "matte", 4, 1.7)
    p.part(p.line([(-44, -8), (44, -8)], 8, smooth=False), "8a5e36", "matte", 4, 1.7)
    d = p.poly(curve([(-16, -24), (0, -26), (16, -24), (21, 0), (16, 27), (0, 30), (-16, 27), (-21, 0)], True, 6))
    p.part(d, "d8b468", "cloth", 12, 2.0, rough=0.4)
    p.part(p.oval((0, -39), (13, 14)), "e0c07a", "cloth", 12, 2.0, rough=0.4)
    for y in (-24, -4, 14):
        p.part(p.line([(-20 + abs(y + 4) * 0.12, y), (0, y + 3), (20 - abs(y + 4) * 0.12, y)], 3.6), "a83a2c", "cloth", 1.6, 1.2, drop=1)
    for s in (-1, 1):
        for a in (-1, 1):
            p.mark(p.line([(s * 5 - 2.4, -40 - 2.4 * a), (s * 5 + 2.4, -40 + 2.4 * a)], 1.4, smooth=False), "3a2218", 1)
    p.mark(np.abs(p.circle((0, 5), 9)) - 1.2, "a83a2c", 0.8, d)
    p.mark(p.circle((0, 5), 3.4), "a83a2c", 0.9, d)


def t_tile(p):
    for x, c in ((-26, 0), (26, 0), (0, 1)):
        p.part(p.poly([(x - 14, -34), (x + 14, -34), (x + 14, 22), (x - 14, 22)]) if c == 0 else p.box((x, -8), (13, 30), 3), "4c6478" if c else "3f5364", "matte", 11 if c else 5, 2.0, rough=0.3)
    for x in (-26, 0, 26):
        d = p.circle((x, 26), 14.5)
        p.part(d, "5c7890", "matte", 3.4, 2.0, rough=0.2)
        p.mark(np.abs(p.circle((x, 26), 10)) - 0.9, "2a3a48", 0.8)
        for i in range(4):
            b = i * math.pi / 2 + 0.78
            p.mark(p.circle((x + math.cos(b) * 4.6, 26 + math.sin(b) * 4.6), 2.8), "2a3a48", 0.8)


def t_abacus(p):
    d = p.box((0, 0), (48, 30), 3)
    p.part(d, "7a4426", "lacquer", 3, 2.1)
    p.part(p.box((0, 0), (42, 24), 1), "2c1710", ink=1.0, drop=0)
    for i in range(6):
        x = -35 + i * 14
        p.part(p.box((x, 0), (0.9, 24)), "c8a060", "metal", 0.9, 0.5, drop=0)
        for y in (-19, -13 if i % 2 else -19, 4, 10, 16 if i % 3 else 20, 21):
            p.part(p.oval((x, y), (5.6, 3)), "c8503a" if y < -8 else "e0a84a", "lacquer", 2.8, 1.0, drop=0.8)
    p.part(p.box((0, -6), (43, 2)), "8a5230", "lacquer", 2, 1.2, drop=0.8)


def t_inkstone(p):
    d = p.poly(curve([(-44, -10), (-34, -26), (30, -28), (45, -12), (43, 20), (28, 30), (-32, 30), (-45, 18)], True, 6))
    p.part(d, "4a5060", "matte", 6, 2.2, rough=0.2)
    p.part(d + 7, "2c3040", "lacquer", 5, 1.0, drop=0)
    p.part(p.oval((-18, -4), (17, 12)), "0f1018", "lacquer", 5, 1.0, drop=0)
    p.shine((-22, -9), (6, 2), 0.7)
    p.part(p.poly(turn([(-6, -20), (6, -20), (6, 18), (-6, 18)], 24, (20, -2))), "1c1a22", "lacquer", 3, 1.6)
    p.part(p.poly(turn([(-6, -20), (6, -20), (6, -10), (-6, -10)], 24, (20, -2))), "d8ac4a", "metal", 2, 1.2, drop=0)


def t_needles(p):
    p.part(p.blob([(-44, -14), (-38, -26), (38, -26), (44, -14), (44, 28), (36, 35), (-36, 35), (-44, 28)]), "2f5f7a", "cloth", 4, 2.1)
    p.part(p.box((0, 6), (36, 22), 2), "e4d4ac", "cloth", 3, 1.3, drop=0)
    for i in range(7):
        x = -28 + i * 9.4
        p.part(p.line([(x, -38 + abs(i - 3) * 3), (x, 20)], 1.8, 1, False), "e4ecf6", "metal", 0.9, 0.9, drop=1)
        p.part(p.circle((x, -39 + abs(i - 3) * 3), 2.8), "e0b04a", "metal", 2.4, 1.0, drop=0.6)
    p.part(p.box((0, 10), (37, 4), 1), "c23a2e", "cloth", 2, 1.2)


def t_tongs(p):
    for s in (-1, 1):
        p.part(p.line([(s * 14, 52), (s * 9, 14), (-s * 3, -10), (-s * 13, -26), (-s * 5, -46)], 6, 5), "6a7280", "metal", 2.6, 1.9)
    p.part(p.circle((0, -2), 5), "a8b0bc", "metal", 4, 1.6)
    p.aura((0, -46), (22, 22), "ff8a3a", 0.9)
    p.part(p.blob([(-6, -40), (-8, -50), (0, -56), (8, -50), (6, -40), (0, -37)]), "ff9a3c", "glow", 6, 1.6)


def t_shuttle(p):
    p.move(-22)
    d = p.poly(curve([(-54, 0), (-30, -13), (0, -16), (30, -13), (54, 0), (30, 13), (0, 16), (-30, 13)], True, 6))
    p.part(d, "b87a42", "lacquer", 10, 2.1)
    p.part(p.oval((0, 0), (27, 8)), "4a2614", ink=1.2, drop=0)
    p.part(p.box((0, 0), (20, 6), 4), "3f8fc8", "cloth", 5, 1.2, drop=0.6)
    for i in range(9):
        p.mark(p.line([(-18 + i * 4.4, -6), (-15 + i * 4.4, 6)], 0.9, smooth=False), "d4ecfa", 0.7)
    for s in (-1, 1):
        p.part(p.poly([(s * 54, 0), (s * 42, -7), (s * 42, 7)]), "d8b050", "metal", 3, 1.4, drop=0)
    p.part(p.line([(18, 0), (32, 20), (20, 34), (40, 44)], 1.5, 1), "8fd0f0", ink=0.7)
    p.move()


def t_padlock(p):
    """A bar lock, as on an old chest, with its long key."""
    p.part(p.box((0, -20), (42, 3.2), 2), "b89a5a", "metal", 3, 1.6)
    for x in (-36, 36):
        p.part(p.box((x, -10), (3.4, 13), 1), "b89a5a", "metal", 3, 1.5)
    d = p.poly([(-46, -4), (46, -4), (42, 20), (-42, 20)])
    p.part(d, "a87a34", "metal", 5, 1.9, grade="6a4418")
    for x in (-28, 28):
        p.part(p.box((x, 8), (3, 12.4)), "c8a050", "metal", 2, 1.1, drop=0.8)
    p.mark(np.abs(p.oval((0, 8), (17, 7))) - 0.8, "4a2c10", 0.85, d)
    for s in (-1, 1):
        p.mark(p.line([(s * 4, 8), (s * 8, 5), (s * 12, 9)], 1.4), "4a2c10", 0.85, d)
    p.part(p.line([(-30, 40), (26, 36)], 4, 3.4, False), "c8b070", "metal", 1.8, 1.4)
    p.part(p.box((29, 41), (3, 5), 1), "c8b070", "metal", 1.8, 1.2, drop=0)
    p.part(p.ring((-36, 41), 6, 3), "c8b070", "metal", 1.4, 1.2)


def t_bowl(p):
    p.part(p.oval((0, 2), (44, 12)), "b87848", "matte", 4, 2.0)
    p.part(p.oval((0, 2), (37, 8.6)), "6a3a20", ink=1.2, drop=0)
    for i in range(9):
        c = (-26 + (i * 13) % 53, -1 - (i * 7) % 9)
        p.part(p.oval(c, (7, 5)), "a8643a" if i % 2 else "c98a50", "matte", 4, 1.2, drop=0.6)
    d = np.maximum(p.poly(curve([(-44, 2), (0, 4), (44, 2), (42, 26), (30, 36), (-30, 36), (-42, 26)], True, 6)), -p.oval((0, 2), (44, 12)))
    p.part(d, "b06a42", "matte", 10, 2.1, rough=0.4, grade="7a4228")
    for s in (-1, 1):
        for k, (x, y, r) in enumerate(((0, 24, 4.4), (-5, 17.4, 2.2), (0, 15.8, 2.2), (5, 17.4, 2.2))):
            p.mark(p.oval((s * 17 + x, y + 1), (r, r * 0.8)), "f4dcb0", 0.9, d)


def t_gong(p):
    for q in ([(-46, 50), (-42, -46)], [(46, 50), (42, -46)], [(-50, -44), (50, -44)]):
        p.part(p.line(q, 6.4, smooth=False), "8a2f22", "lacquer", 3, 1.8)
    for s in (-1, 1):
        p.part(p.line([(s * 16, -42), (s * 13, -26)], 2.2, smooth=False), "d8c08a", "cloth", 1, 1.0)
        p.part(p.circle((s * 51, -44), 4.4), "e0b04a", "metal", 3, 1.4)
    p.part(p.circle((0, 4), 33), "c8923a", "metal", 5, 2.2)
    p.part(p.circle((0, 4), 25), "d8a850", "metal", 3, 1.0, drop=0)
    p.part(p.circle((0, 4), 9), "f0c868", "metal", 8, 1.2, drop=0)
    p.mark(np.abs(p.circle((0, 4), 17)) - 0.8, "7a4a18", 0.6)


def t_rod(p):
    p.move(14)
    p.part(p.box((0, 10), (3, 44), 2), "7a5a48", "metal", 3, 1.8)
    for y in (46, 18, -8):
        p.part(p.box((0, y), (6, 3), 1.6), "c88a4a", "metal", 3, 1.3)
    for a in (-34, 34, 0):
        p.move(14 + a, (6, -20))
        p.part(p.poly([(-3, 0), (3, 0), (0.6, -30), (-0.6, -30)]), "a8705a", "metal", 2, 1.6)
    p.move()
    p.mark(p.line([(-34, -46), (-20, -28), (-26, -22), (-8, -4)], 3.6, 1, False), "fff0a0", 1)
    p.mark(p.line([(44, -34), (32, -18), (38, -12), (20, 4)], 3.2, 1, False), "bfe0ff", 1)


THINGS = {k[2:]: v for k, v in globals().items() if k.startswith("t_")}


# --- talismans ---

def talisman(p, el, strokes):
    """Yellow paper, and the very figure the player draws on it. strokes: [[bent, x, y, x, y ...] ...], one wide and one and a half high."""
    p.move(7, (0, 0))
    d = p.box((0, 0), (31, 50), 1)
    p.part(d, "e8c468", "cloth", 2, 1.8, rough=0.35, grade="cf9f45")
    p.mark(np.abs(p.box((0, 0), (27.4, 46.4))) - 0.6, "a8402c", 0.7, d)
    ink = "a3201a"
    for s in strokes:
        pts = [(-31 + 62 * s[i], -50 + 100 * s[i + 1] / 1.5) for i in range(1, len(s), 2)]
        p.mark(p.line(pts, 5, 3, bool(s[0])), ink, 0.95, d)
    p.part(p.box((0, -50), (33, 3), 1), dark(EL[el], 0.25), "lacquer", 2, 1.3)
    p.move()


# --- what else turns up on a shelf or in a sack ---

def e_bundle(p):
    """Something wrapped in cloth, that nobody will talk about."""
    d = p.blob([(-42, 20), (-34, -6), (-12, -18), (12, -18), (34, -6), (42, 20), (28, 40), (-28, 40)])
    folds = np.sin(np.arctan2(p.y + 20, p.x) * 11) * 2.2 * step(0, 40, p.y + 20)
    p.part(d, "5c5a86", "cloth", 16, 1.9, bump=folds, grade="2e2c50")
    for i in range(9):
        c = (-30 + (i * 23) % 62, -4 + (i * 17) % 38)
        for k in range(4):
            a = k * math.pi / 2
            p.mark(p.circle((c[0] + math.cos(a) * 2.4, c[1] + math.sin(a) * 2.4), 1.5), "d8d4f0", 0.7, d + 2)
    for s in (-1, 1):
        p.part(p.blob([(s * 2, -16), (s * 14, -34), (s * 34, -46), (s * 36, -30), (s * 20, -14)]), "6e6c9c", "cloth", 4, 1.6)
        p.mark(p.line([(s * 6, -18), (s * 20, -30), (s * 32, -40)], 1.4), "2e2c50", 0.6)
    p.part(p.oval((0, -16), (9, 8)), "7c7aac", "cloth", 6, 1.6)


def e_map(p):
    p.move(-6)
    d = p.poly(curve([(-44, -30), (-20, -34), (0, -30), (20, -34), (44, -30), (42, 0), (45, 30), (20, 33), (0, 29), (-20, 33), (-45, 30), (-42, 0)], True, 5))
    p.part(d, "e6cf98", "cloth", 3, 1.9, rough=0.3, grade="c09a58")
    for c, r in (((-24, 2), 11), ((-12, -8), 14), ((22, 14), 12)):
        p.mark(p.line([(c[0] - r, c[1] + r * 0.6), (c[0] - r * 0.3, c[1] - r * 0.7), (c[0] + r * 0.2, c[1] - r * 0.2), (c[0] + r, c[1] + r * 0.6)], 2.2, 1.2), "4a4238", 0.85, d)
    p.mark(p.line([(-40, 20), (-20, 14), (-2, 22), (10, 8), (24, -6), (42, -10)], 4, 2.4), "5a8a9a", 0.7, d)
    for i in range(6):
        p.mark(p.circle((-28 + i * 9, 18 - i * 6.4 + (i % 2) * 3), 1.3), "a3201a", 0.95, d)
    for a in (-1, 1):
        p.mark(p.line([(22, -20 - 5 * a), (32, -20 + 5 * a)], 3, 2, False), "a3201a", 1, d)
    p.move()


def e_page(p):
    p.move(8)
    d = p.poly([(-26, -44), (28, -46), (30, -10), (24, 0), (29, 8), (18, 18), (20, 28), (6, 30), (2, 42), (-10, 36), (-18, 44), (-28, 38)])
    p.part(d, "ecdcb4", "cloth", 2, 1.9, rough=0.3, grade="b89a62")
    for j in range(4):
        x = 20 - j * 12
        for i in range(6 - (j == 0) * 2):
            y = -36 + i * 12
            p.mark(p.line([(x - 3.4, y), (x + 3.4, y - 0.8)], 1.8, 1.2), "2a1a18", 0.9, d + 1)
            p.mark(p.line([(x, y - 3), (x - (i + j) % 3 + 0.6, y + 5)], 1.8, 1.0), "2a1a18", 0.9, d + 1)
            if (i * 3 + j) % 2:
                p.mark(p.line([(x - 3, y + 4), (x + 3, y + 3.6)], 1.6, 1), "2a1a18", 0.9, d + 1)
    p.move()


def e_ration(p):
    """Rice steamed in leaves, tied with string."""
    for c, s in (((-18, 12), 1.0), ((20, 16), 0.92)):
        q = [(c[0] + x * s, c[1] + y * s) for x, y in ((0, -44), (28, 14), (20, 24), (-20, 24), (-28, 14))]
        d = p.poly(curve(q, True, 5))
        p.part(d, "5f8f45", "matte", 9, 2.0, bump=np.sin((p.x - c[0]) * 0.8 + (p.y - c[1]) * 0.35) * 0.8, grade="2f5a2c")
        p.mark(p.line([(c[0], c[1] - 34 * s), (c[0] + 5 * s, c[1]), (c[0] - 2, c[1] + 23 * s)], 1.6), "a4c878", 0.8, d)
        for y in (-6, 8):
            p.part(np.maximum(p.line([(c[0] - 30, c[1] + y), (c[0], c[1] + y + 5), (c[0] + 30, c[1] + y - 3)], 2.6), d), "e8d8a4", "cloth", 1.2, 0.9, drop=0.6)
    p.part(p.line([(-18, -30), (-4, -46), (6, -38), (20, -24)], 2.4), "e8d8a4", "cloth", 1.2, 1.0)


def e_satchel(p):
    p.part(np.maximum(np.abs(p.oval((0, -14), (26, 32))) - 2.6, p.y + 8), "7a4a2a", "cloth", 2.4, 1.6)
    d = p.box((0, 14), (40, 27), 6)
    p.part(d, "a86c3c", "lacquer", 6, 2.1, grade="6a3c1e")
    q = p.poly(curve([(-41, -14), (41, -14), (40, 8), (0, 20), (-40, 8)], True, 5))
    p.part(q, "bc7c48", "lacquer", 4, 1.6)
    p.part(p.circle((0, 10), 11), "efe2c0", "cloth", 2, 1.4)
    leaf(p, 40, (-6, 16), 17, 5, "62b352")
    for x in (-28, 28):
        leaf(p, x * 0.5, (x, -12), 20, 6, "62b352")


EXTRA = {k[2:]: v for k, v in globals().items() if k.startswith("e_")}
