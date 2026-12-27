"""The hundred arms: weapons, armour for every part of the body, treasures and materials that came with 0.31.0."""
import math
import numpy as np
from brush import curve, light, dark, mix, step
from gear import SET, CLOTH, tassel, wrap, garment, collar, mail


def saber(p, el):
    """A dao: one edge, a broad curve, a ring at the end."""
    blade, trim, grip, tas, gem = SET[el]
    p.move(42, (2, -2), 1.12)
    d = p.poly(curve([(-5, 22), (-6, -10), (-3, -38), (6, -60), (10, -56), (12, -40), (9, -14), (6, 6), (6, 22)], True, 6))
    p.part(d, blade, "metal", 1.8, 1.6)
    p.mark(p.line([(-3.6, 20), (-4.4, -10), (-1.6, -36), (6, -56)], 3.0, 1.4), dark(blade, 0.42), 0.75, d)
    p.mark(p.line([(7, 0), (9.6, -20), (10.4, -42)], 1.6), light(blade, 0.7), 0.8, d)
    if el:
        for y in (8, -6, -20):
            p.mark(p.circle((1.6 + (8 - y) * 0.05, y), 2), gem, 0.9, d)
    p.part(p.oval((0, 25), (11, 4.4)), trim, "metal", 3, 1.5)
    wrap(p, -2.8, 2.8, 29, 47, grip, 5)
    p.part(p.ring((0, 53), 5.4, 2.6), trim, "metal", 1.4, 1.2)
    a = math.radians(42)
    p.move()
    tassel(p, (2 - 1.12 * 56 * math.sin(a), 1.12 * 56 * math.cos(a) - 6), tas, 10, 6)


def great(p, el):
    """A heavy sword: no point, no edge to speak of."""
    blade, trim, grip, tas, gem = SET[el]
    p.move(42, (1, -1), 1.1)
    iron = mix(blade, "4a5060", 0.45)
    d = p.poly([(-10, 22), (-11, -50), (-7, -60), (7, -60), (11, -50), (10, 22)])
    p.part(d, iron, "metal", 3.2, 1.9, rough=0.35, grade=dark(iron, 0.2))
    p.mark(p.box((0, -16), (3, 34), 1), dark(iron, 0.45), 0.8, d)
    for y in (10, -4, -18, -32, -44):
        p.mark(p.box((0, y), (1.6, 3.4), 0.8), gem if el else light(iron, 0.5), 0.85, d)
    p.part(p.poly([(-17, 19), (17, 19), (14, 28), (-14, 28)]), trim, "metal", 3, 1.6)
    wrap(p, -3.4, 3.4, 28, 50, grip, 6)
    p.part(p.circle((0, 54), 5.2), trim, "metal", 3, 1.4)
    p.move()


def twins(p, el):
    """Two short curved blades, crossed."""
    blade, trim, grip, tas, gem = SET[el]
    for s in (-1, 1):
        p.move(s * 44, (0, 0), 1.0)
        d = p.poly(curve([(-4, 14), (-4.6, -20), (0, -50), (4, -54), (6, -40), (5, -10), (4.4, 14)], True, 6))
        p.part(d, blade, "metal", 1.4, 1.5)
        p.mark(p.line([(-2.4, 12), (-2.8, -20), (1, -46)], 1.8, 1), dark(blade, 0.45), 0.7, d)
        if el:
            p.mark(p.oval((0.4, 0), (1.8, 4)), gem, 0.9, d)
        p.part(p.blob([(-9, 12), (0, 15), (9, 12), (10, 18), (0, 20), (-10, 18)]), trim, "metal", 2.4, 1.4)
        wrap(p, -2.4, 2.4, 20, 38, grip, 5)
        p.part(p.circle((0, 42), 4), trim, "metal", 2.6, 1.2)
    p.move()
    tassel(p, (-29, 33), tas, 11, -2)
    tassel(p, (29, 33), tas, 11, 2)


def halberd(p, el):
    blade, trim, grip, tas, gem = SET[el]
    p.move(41, (0, 0), 1.1)
    p.x = p.x / 1.25
    p.part(p.box((0, 16), (2.5, 50), 2), light(grip, 0.1), "lacquer", 2.5, 1.5)
    for y in (10, 36, 58):
        p.part(p.box((0, y), (3.4, 2)), trim, "metal", 2, 1.0, drop=0)
    moon = np.maximum(p.oval((8, -30), (16, 17)), -p.oval((3, -30), (13, 13.5)))
    moon = np.maximum(moon, 2 - p.x)
    p.part(moon, blade, "metal", 2, 1.5)
    for y in (-37, -24):
        p.part(p.box((7, y), (7, 1.5)), trim, "metal", 1.4, 1.0, drop=0)
    d = p.blob([(0, -62), (4, -50), (5, -42), (2.4, -34), (-2.4, -34), (-5, -42), (-4, -50)])
    p.part(d, blade, "metal", 1.8, 1.5)
    p.part(p.box((0, -31), (3.8, 3), 1), trim, "metal", 2, 1.2)
    if el:
        p.part(p.circle((0, -46), 2.2), gem, "jade", 2, 0.9, drop=0)
    p.part(p.box((0, -17), (3.8, 2.4), 1), trim, "metal", 2, 1.2)
    for i in range(3):
        p.part(p.line([(0, -15), (-4 - i * 2, -6 + i), (-5 - i * 3, 6 + i * 3)], 4.4, 1.6), light(tas, 0.1 * i), "cloth", 2, 1.0, drop=1)
    p.move()


def staff(p, el):
    blade, trim, grip, tas, gem = SET[el]
    p.move(43, (0, 0), 1.08)
    p.x = p.x / 1.3
    wood = {"": "8a6238", "wood": "5f9a58", "fire": "8f3a26", "earth": "a4743a", "metal": "c9ced6", "water": "4a78a8"}[el]
    d = p.box((0, 0), (3.6, 62), 3)
    p.part(d, wood, "metal" if el == "metal" else "lacquer", 3.6, 1.7)
    for s in (-1, 1):
        p.part(p.box((0, s * 53), (4.8, 9), 2), trim, "metal", 3, 1.5, drop=0)
        for y in (46, 53, 60):
            p.mark(p.box((0, s * y), (5, 0.6)), dark(trim, 0.6), 0.8)
        if el:
            p.part(p.circle((0, s * 38), 3), gem, "jade", 2.6, 1.0, drop=0)
    wrap(p, -4, 4, -12, 12, grip, 6)
    p.move()


def axe(p, el):
    blade, trim, grip, tas, gem = SET[el]
    p.move(36, (-4, 2), 1.08)
    p.part(p.box((0, 12), (2.9, 48), 2), light(grip, 0.12), "lacquer", 2.9, 1.6)
    wrap(p, -3.5, 3.5, 34, 54, grip, 6)
    d = p.poly(curve([(-2, -44), (14, -52), (30, -58), (36, -36), (33, -12), (16, -20), (-2, -24)], True, 6))
    p.part(d, blade, "metal", 4, 1.8, grade=dark(blade, 0.15))
    p.mark(p.line([(29, -56), (34, -36), (31.4, -14)], 4), light(blade, 0.55), 0.8, d)
    p.mark(p.line([(6, -44), (18, -36), (6, -27)], 1.6), trim, 0.9, d)
    p.part(p.poly([(-2, -42), (-14, -46), (-17, -34), (-14, -24), (-2, -27)]), dark(blade, 0.2), "metal", 3, 1.6)
    p.part(p.box((0, -34), (5.6, 13), 2), trim, "metal", 3, 1.5)
    p.part(p.circle((0, -34), 3.4), gem, "jade", 3, 1.0, drop=0)
    p.part(p.oval((0, -50), (3.6, 5)), trim, "metal", 3, 1.3)
    p.move()
    tassel(p, (-32, 42), tas, 9, 4)


def whip(p, el):
    """A long whip in a coil, the grip across it."""
    blade, trim, grip, tas, gem = SET[el]
    hide = {"": "7a5636", "wood": "3f7a4a", "fire": "a8382a", "earth": "9a6a34", "metal": "aab2bc", "water": "3a6a9a"}[el]
    p.move()
    for r, k in ((38, 0.86), (31, 0.84), (24, 0.8)):
        ring = [(math.cos(a) * r, 2 + math.sin(a) * r * k) for a in np.linspace(0, math.tau, 26)[:-1]]
        d = p.line(ring + [ring[0]], 7)
        ang = np.arctan2((p.y - 2) / k, p.x)
        p.part(d, hide, "cloth", 3.4, 1.5, bump=np.sin(ang * r * 0.9) * 0.9, drop=1.6)
    p.part(p.line([(20, 24), (34, 36), (28, 46), (42, 53)], 4.6, 1.4), hide, "cloth", 2, 1.3)
    p.move(40, (-2, -4), 1.0)
    p.part(p.box((0, 2), (4.6, 34), 3), grip, "lacquer", 4.6, 1.7)
    wrap(p, -5, 5, -12, 22, dark(hide, 0.2), 7)
    for y in (-26, -14, 24, 34):
        p.part(p.box((0, y), (5.8, 2.4), 1), trim, "metal", 2, 1.2, drop=0)
    p.part(p.circle((0, -34), 5), gem, "jade", 4, 1.2)
    p.move()


def bow(p, el):
    blade, trim, grip, tas, gem = SET[el]
    wood = {"": "8a5a34", "wood": "4f8a50", "fire": "a03a28", "earth": "a87436", "metal": "c4ccd6", "water": "3f70a6"}[el]
    p.move(38, (-2, 0), 1.0)
    p.part(p.line([(-14, -55), (-14, 55)], 1.3, smooth=False), "f0e8d0", ink=0.7, drop=0)
    limb = [(-15, -57), (-8, -50), (6, -40), (17, -22), (12, -6), (10, 0), (12, 6), (17, 22), (6, 40), (-8, 50), (-15, 57)]
    d = p.line(limb, 7)
    p.part(d, wood, "lacquer", 3.4, 1.7)
    p.mark(p.line([(-7, -49), (5, -38.6), (15, -22), (11, -7)], 1.4), light(wood, 0.6), 0.8, d)
    for x, y in ((3, -41), (3, 41), (16, -16), (16, 16)):
        p.part(p.circle((x, y), 4.4), trim, "metal", 2.6, 1.2, drop=0)
    wrap(p, 6.5, 14, -10, 10, grip, 5)
    if el:
        for s in (-1, 1):
            p.part(p.circle((16.6, s * 24), 2.6), gem, "jade", 2, 0.9, drop=0)
    p.move(38, (-2, 0), 1.0)
    p.part(p.box((-2, 0), (34, 1.5)), "c9a26a", ink=1.0, drop=1)
    p.part(p.poly([(46, 0), (30, -5.4), (34, 0), (30, 5.4)]), blade, "metal", 2, 1.3)
    for s in (-1, 1):
        p.part(p.poly([(-36, 0), (-42, s * 6), (-28, s * 6), (-22, 0)]), light(tas, 0.15), "cloth", 1.6, 1.0, drop=0)
    p.move()


def darts(p, el):
    """Three flying knives fanned out, tails of silk."""
    blade, trim, grip, tas, gem = SET[el]
    for a, at in ((-34, (-13, 4)), (34, (13, 4)), (0, (0, -4))):
        p.move(a, at, 0.98)
        for s in (-1, 1):
            p.part(p.line([(0, 30), (s * 5, 40), (s * 3, 52)], 4, 1.4), tas, "cloth", 1.8, 1.0, drop=1)
        d = p.poly([(0, -52), (7.4, -22), (4, 4), (-4, 4), (-7.4, -22)])
        p.part(d, blade, "metal", 1.8, 1.6, bump=np.maximum(0, 7.4 - np.abs(p.x)) * 0.6)
        p.mark(p.box((0, -20), (0.6, 20)), dark(blade, 0.5), 0.6, d)
        p.part(p.box((0, 6), (5, 2.6), 1), trim, "metal", 2, 1.2)
        wrap(p, -2.4, 2.4, 9, 24, grip, 4)
        p.part(p.ring((0, 29), 4, 2.2), trim, "metal", 1.2, 1.0)
        if el:
            p.part(p.circle((0, -8), 2.2), gem, "jade", 2, 0.8, drop=0)
    p.move()


def zither(p, el):
    """A seven-stringed qin, seen from above."""
    blade, trim, grip, tas, gem = SET[el]
    wood = {"": "6a452c", "wood": "3d6a45", "fire": "7e2c22", "earth": "7d5228", "metal": "56606e", "water": "2c4f7c"}[el]
    p.move(-36, (0, 0), 1.06)
    d = p.poly(curve([(-60, -11), (-44, -14), (-14, -14), (-8, -11), (0, -14), (30, -14), (36, -11), (44, -14), (60, -13), (60, 13), (44, 14), (36, 11), (30, 14), (0, 14), (-8, 11), (-14, 14), (-44, 14), (-60, 11)], True, 5))
    p.part(d, wood, "lacquer", 5, 1.9, grade=dark(wood, 0.25))
    p.part(p.box((47, 0), (2.4, 12), 1), trim, "metal", 2, 1.1, drop=0)
    p.part(p.box((-54, 0), (2, 9), 1), trim, "metal", 2, 1.0, drop=0)
    for i in range(7):
        y = (i - 3) * 3
        p.mark(p.line([(-54, y * 0.8), (47, y)], 0.9, smooth=False), "f4ead0", 0.85, d)
    for i in range(11):
        p.mark(p.circle((-44 + i * 8, 11.2), 1.4), gem if el else "e8dcc0", 0.95, d)
    p.move()
    tassel(p, (38, -22), tas, 20, 2)


def pen(p, el):
    """A judge's brush in iron: for writing in the ledger of the dead."""
    blade, trim, grip, tas, gem = SET[el]
    p.move(40, (0, 0), 1.06)
    p.x = p.x / 1.3
    p.part(p.box((0, -14), (3.9, 38), 3), mix(blade, "5a606c", 0.4), "metal", 3.9, 1.7)
    wrap(p, -4.4, 4.4, -22, 2, grip, 6)
    for y in (-50, -36, 10):
        p.part(p.box((0, y), (5, 2.4), 1), trim, "metal", 2, 1.1, drop=0)
    p.part(p.poly([(-4.8, 16), (4.8, 16), (6.4, 25), (-6.4, 25)]), trim, "metal", 2.6, 1.4)
    d = p.blob([(-6, 25), (6, 25), (7.6, 34), (4, 46), (0, 60), (-4, 46), (-7.6, 34)])
    p.part(d, blade, "metal", 3, 1.6, bump=np.maximum(0, 7 - np.abs(p.x)) * 0.5)
    for x in (-3.4, 0, 3.4):
        p.mark(p.line([(x, 27), (x, 38), (0, 56)], 0.8, 0.3), dark(blade, 0.55), 0.6, d)
    p.part(p.circle((0, -55), 4.4), gem, "jade", 3, 1.2)
    p.move()
    tassel(p, (34, -40), tas, 16, 3)


def parasol(p, el):
    blade, trim, grip, tas, gem = SET[el]
    col, deep, edge = CLOTH[el]
    p.move(32, (0, 2), 1.02)
    p.part(p.box((0, 22), (2.2, 38), 1.6), "b98a4a" if el != "metal" else "8a8f9c", "lacquer", 2.2, 1.5)
    p.part(p.line([(0, 56), (4, 62), (10, 58)], 4), trim, "metal", 2, 1.2)
    rim = [(-52, 4), (-40, 9), (-27, 3), (-13, 9), (0, 3), (13, 9), (27, 3), (40, 9), (52, 4)]
    d = p.poly(curve([(0, -44), (18, -39), (38, -22), (50, -4)], False, 5) + rim[::-1] + curve([(-50, -4), (-38, -22), (-18, -39), (0, -44)], False, 5))
    a = np.arctan2(p.x, p.y + 46)
    p.part(d, col, "cloth", 7, 1.8, bump=np.abs(np.sin(a * 5.2)) * 2.0, grade=mix(col, deep, 0.55))
    for x in (-52, -27, 0, 27, 52):
        p.mark(p.line([(0, -44), (x * 0.62, -24), (x, 4)], 1.0), dark(deep, 0.3), 0.6, d)
    p.mark(np.abs(np.hypot(p.x * 0.82, p.y + 44) - 38) - 1.4, edge, 0.85, d)
    for x, y in ((-22, -16), (20, -20), (4, -8)):
        for k in range(5):
            b = k * math.tau / 5
            p.mark(p.circle((x + math.cos(b) * 3, y + math.sin(b) * 3), 2), edge, 0.8, d)
    p.part(p.blob([(-4, -43), (0, -54), (4, -43), (0, -40)]), trim, "metal", 2.4, 1.3)
    p.move()


def flying(p, el):
    """A sword without a hand: it hangs in the air with light behind it."""
    blade, trim, grip, tas, gem = SET[el]
    glow = gem if el else "9fb4d8"
    p.move()
    p.part(p.line([(-46, 46), (-20, 34), (6, 12), (24, -12)], 1.2, 9), glow, "glass", 3, 0.8, drop=0, alpha=0.75)
    p.part(p.line([(-52, 26), (-30, 20), (-8, 4), (10, -14)], 0.8, 6), light(glow, 0.3), "glass", 2.4, 0.7, drop=0, alpha=0.7)
    p.move(45, (6, -6), 1.02)
    d = p.poly([(0, -60), (6.4, -46), (4.4, 14), (0, 18), (-4.4, 14), (-6.4, -46)])
    p.part(d, light(blade, 0.15), "metal", 1.4, 1.5, bump=np.maximum(0, 6.4 - np.abs(p.x)) * 0.8)
    p.mark(p.box((0, -20), (1.0, 32)), glow, 0.85, d)
    p.part(p.blob([(-15, 10), (-7, 17), (0, 14), (7, 17), (15, 10), (10, 24), (0, 28), (-10, 24)]), trim, "metal", 3, 1.5)
    p.part(p.circle((0, 20), 3.2), gem, "jade", 3, 1.0, drop=0)
    p.part(p.blob([(-3, 27), (3, 27), (2, 42), (0, 48), (-2, 42)]), trim, "metal", 2.4, 1.3)
    p.move()


# --- armour ---

def plate(p, el):
    """Mingguang armour: two bright round plates on the chest."""
    blade, trim, grip, tas, gem = SET[el]
    mail(p, el)
    p.move(0, (0, -1), 1.04)
    for s in (-1, 1):
        p.part(p.circle((s * 11, -24), 10.5), trim, "metal", 3, 1.5)
        p.part(p.circle((s * 11, -24), 7.4), light(blade, 0.3), "metal", 7, 1.0, drop=0)
        p.shine((s * 11 - 3, -27), (2.4, 2.4), 0.9)
    p.part(p.box((0, -20), (2.6, 17), 1), grip, "lacquer", 2, 1.1)
    p.part(p.poly(curve([(-11, 6), (0, 1), (11, 6), (9, 18), (0, 24), (-9, 18)], True, 5)), trim, "metal", 4, 1.5)
    for s in (-1, 1):
        p.part(p.circle((s * 4, 11), 2), gem, "jade", 2, 0.9, drop=0)
    p.mark(p.line([(-5, 17), (0, 19), (5, 17)], 1.8), dark(trim, 0.7), 0.9)
    p.move()


def silk(p, el):
    """A soft coat worn under the robe: quilted, sleeveless, thin as a letter."""
    col, deep, trim = CLOTH[el]
    p.move(0, (0, 0), 1.06)
    d = p.poly(curve([(-9, -46), (-24, -44), (-27, -30), (-21, -16), (-23, 20), (-30, 48), (0, 53), (30, 48), (23, 20), (21, -16), (27, -30), (24, -44), (9, -46), (0, -36)], True, 5))
    quilt = (np.abs(np.sin((p.x + p.y) * 0.3)) + np.abs(np.sin((p.x - p.y) * 0.3))) * 1.5
    pale = light(col, 0.3)
    p.part(d, pale, "cloth", 5, 1.7, bump=quilt, grade=mix(pale, deep, 0.35))
    p.mark(np.minimum(np.abs(((p.x + p.y) * 0.3 / math.pi) % 1 - 0.5), np.abs(((p.x - p.y) * 0.3 / math.pi) % 1 - 0.5)) * 10 - 0.5, trim, 0.4, d + 1.5)
    p.mark(np.abs(d + 1.8) - 1.4, trim, 0.9)
    p.part(p.line([(0, -36), (1, 0), (0, 50)], 3.2), trim, "cloth", 1.4, 1.0, drop=1)
    for y in (-20, -4, 12, 28):
        p.part(p.line([(-7, y), (7, y)], 2.6), deep, "cloth", 1.2, 0.9, drop=0.8)
        p.part(p.circle((0, y), 2.4), SET[el][4], "jade", 2, 0.8, drop=0)
    p.move()


def hide(p, el):
    """Laced plates of boiled leather with fur at the shoulders."""
    col, deep, trim = CLOTH[el]
    leather = mix("8a5a34", col, 0.4 if el else 0.0)
    p.move(0, (0, 0), 1.06)
    d = p.poly(curve([(-10, -45), (-24, -40), (-25, -20), (-21, 0), (-26, 34), (-31, 50), (0, 54), (31, 50), (26, 34), (21, 0), (25, -20), (24, -40), (10, -45), (0, -36)], True, 5))
    p.part(d, dark(leather, 0.3), "cloth", 5, 1.7)
    for j in range(5):
        y = -26 + j * 17
        w = 15 + j * 2.0
        for s in (-1, 1):
            q = p.box((s * w * 0.56, y), (w * 0.5, 7.4), 2.5)
            p.part(np.maximum(q, d + 1.6), leather, "lacquer", 3, 1.2, drop=1, grade=dark(leather, 0.25))
            for x in (0.2, 0.9):
                p.mark(p.line([(s * w * x, y + 5), (s * w * x, y + 11)], 1.5, smooth=False), trim, 0.9, d)
    fur = "e8dcc4" if el in ("metal", "water") else "b08a5c"
    for s in (-1, 1):
        for i in range(6):
            p.part(p.line([(s * (8 + i * 5), -45 + i * 1.6), (s * (13 + i * 5.4), -33 + i * 2.6)], 8, 2), light(fur, 0.12 * (i % 2)), "cloth", 2.4, 1.0, drop=1)
    p.part(p.blob([(-23, 4), (0, 7), (23, 4), (23, 12), (0, 15), (-23, 12)]), dark(leather, 0.5), "lacquer", 2.6, 1.3)
    p.part(p.box((0, 9.5), (6, 5.4), 1.5), SET[el][1], "metal", 3, 1.3)
    p.move()


def crown(p, el):
    """A small scholar's crown with a pin through it."""
    blade, trim, grip, tas, gem = SET[el]
    metal = trim if el else "b0925c"
    p.move(0, (0, 6), 1.1)
    p.part(p.line([(-46, 8), (0, 3), (46, -2)], 4.4, 3), light(metal, 0.2), "metal", 2, 1.4)
    p.part(p.circle((-47, 8), 5.6), gem, "jade", 4, 1.2)
    d = p.poly(curve([(-22, 26), (-26, 6), (-22, -14), (-14, -34), (0, -42), (14, -34), (22, -14), (26, 6), (22, 26), (0, 31)], True, 6))
    p.part(d, metal, "metal", 6, 1.9, grade=dark(metal, 0.3))
    for x in (-12, 0, 12):
        p.mark(p.line([(x * 1.4, 24), (x * 1.3, -4), (x * 0.5, -34)], 2.2, 1.4), dark(metal, 0.55), 0.7, d)
    p.part(p.blob([(-25, 14), (0, 19), (25, 14), (24, 27), (0, 33), (-24, 27)]), light(metal, 0.12), "metal", 3, 1.5)
    p.part(p.blob([(0, -28), (8, -12), (0, 4), (-8, -12)]), gem, "jade", 5, 1.4, drop=1)
    for x in (-15, 15):
        p.part(p.circle((x, 22), 2.8), gem, "jade", 2, 0.9, drop=0)
    for s in (-1, 1):
        p.part(p.line([(s * 22, 26), (s * 29, 38), (s * 25, 48)], 3, 1.6), tas, "cloth", 1.4, 1.0)
    p.move()


def helm(p, el):
    blade, trim, grip, tas, gem = SET[el]
    p.move(0, (0, 6), 1.08)
    for s in (-1, 1):
        p.part(p.poly(curve([(s * 20, 2), (s * 31, 10), (s * 33, 34), (s * 20, 42), (s * 15, 20)], True, 5)), mix(blade, grip, 0.35), "metal", 4, 1.6)
        for y in (14, 23, 32):
            p.mark(p.line([(s * 17, y), (s * 31, y + 1)], 1.2), dark(blade, 0.6), 0.7)
    for i, x in enumerate((-9, 9, 0)):
        p.part(p.line([(0, -40), (x, -54), (x * 1.8 + 6, -50 + abs(x))], 7, 2), light(tas, 0.12 * i), "cloth", 3, 1.2, drop=1)
    d = p.poly(curve([(-27, 8), (-26, -14), (-14, -33), (0, -38), (14, -33), (26, -14), (27, 8), (0, 13)], True, 6))
    p.part(d, blade, "metal", 14, 1.9, grade=dark(blade, 0.3))
    for x in (-14, 14):
        p.mark(p.line([(x * 1.3, 8), (x, -14), (x * 0.3, -35)], 1.6), dark(blade, 0.5), 0.6, d)
    p.part(p.blob([(-31, 2), (0, 8), (31, 2), (31, 11), (0, 18), (-31, 11)]), trim, "metal", 3, 1.6)
    p.part(p.poly(curve([(-8, 6), (0, -18), (8, 6), (0, 12)], True, 4)), trim, "metal", 3, 1.4)
    p.part(p.circle((0, 1), 3.6), gem, "jade", 3, 1.0, drop=0)
    p.part(p.oval((0, -39), (5, 4)), trim, "metal", 3, 1.3)
    p.move()


def hood(p, el):
    """A bamboo hat with a veil or a cord, seen a little from above."""
    col, deep, trim = CLOTH[el]
    straw = mix("c9a25c", col, 0.28 if el else 0.0)
    p.move(-6, (0, 0), 1.08)
    if el:
        for s in (-1, 1):
            p.part(p.poly(curve([(s * 14, 8), (s * 46, 8), (s * 43, 34), (s * 36, 50), (s * 18, 44)], True, 5)), light(col, 0.3), "cloth", 4, 1.2, alpha=0.9, bump=np.sin(p.x * 0.5) * 1.0)
    d = p.poly(curve([(0, -36), (10, -30), (30, -10), (53, 8), (40, 17), (0, 22), (-40, 17), (-53, 8), (-30, -10), (-10, -30)], True, 6))
    a = np.arctan2(p.x, p.y + 40)
    r = np.hypot(p.x * 0.75, p.y + 38)
    p.part(d, straw, "cloth", 6, 1.8, bump=np.sin(a * 26) * 0.7 + np.sin(r * 0.9) * 0.6, grade=dark(straw, 0.25))
    for k in (18, 32, 46):
        p.mark(np.abs(r - k) - 0.8, dark(straw, 0.5), 0.6, d)
    p.mark(np.abs(d + 1.8) - 1.5, dark(straw, 0.4), 0.8)
    p.part(p.oval((0, -35), (6, 4)), dark(straw, 0.4), "cloth", 3, 1.3)
    if not el:
        for s in (-1, 1):
            p.part(p.line([(s * 24, 18), (s * 12, 36), (0, 46)], 2.2), "b8452f", "cloth", 1.2, 1.0)
    p.move()


def _pair(p, f, k=0.86, gap=22):
    for s in (-1, 1):
        p.move(s * 7, (s * gap, 0), k)
        p.x = p.x * s
        f(s)
    p.move()


def gauntlets(p, el):
    blade, trim, grip, tas, gem = SET[el]

    def one(s):
        p.part(p.poly(curve([(-14, -46), (14, -46), (11, -8), (-11, -8)], True, 4)), blade, "metal", 6, 1.8, grade=dark(blade, 0.25))
        for y in (-38, -28, -18):
            p.mark(p.line([(-13, y), (0, y + 3), (13, y)], 1.4), dark(blade, 0.55), 0.7)
        p.part(p.box((0, -46), (15.5, 3.4), 1.5), trim, "metal", 2.6, 1.4)
        for i in range(4):
            x = -10 + i * 6.4
            p.part(p.line([(x, 8), (x + 0.6, 26), (x - 0.6, 38 - abs(i - 1.4) * 3)], 6.6, 5.4), grip, "cloth", 2.8, 1.2, drop=1)
        p.part(p.line([(12, 2), (19, 14), (17, 24)], 7.4, 5.4), grip, "cloth", 3, 1.3)
        p.part(p.poly(curve([(-13, -8), (13, -8), (14, 8), (10, 16), (-12, 16), (-14, 4)], True, 4)), blade, "metal", 4, 1.6)
        for i in range(4):
            p.part(p.box((-9.6 + i * 6.4, 17), (3, 4), 1.2), blade, "metal", 2, 1.1, drop=0.8)
        p.part(p.circle((0, 2), 4), gem, "jade", 3, 1.1, drop=0)
    _pair(p, one)


def bracers(p, el):
    blade, trim, grip, tas, gem = SET[el]
    col, deep, edge = CLOTH[el]

    def one(s):
        p.part(p.poly([(-17, -42), (17, -42), (12, 42), (-12, 42)]), mix(col, "6a4428", 0.45), "lacquer", 6, 1.8, grade=dark(deep, 0.1))
        p.part(p.poly(curve([(0, -34), (10, -20), (7, 20), (0, 34), (-7, 20), (-10, -20)], True, 5)), blade, "metal", 4, 1.5)
        p.mark(p.line([(0, -26), (0, 26)], 1.4), dark(blade, 0.5), 0.7)
        p.part(p.circle((0, -6), 4), gem, "jade", 3, 1.1, drop=0)
        for y, w in ((-41, 18), (41, 13)):
            p.part(p.box((0, y), (w, 3), 1.4), trim, "metal", 2.4, 1.3)
        for y in (-22, 0, 22):
            for q in (-1, 1):
                p.mark(p.line([(q * 10, y), (q * 15, y - 3)], 1.8, smooth=False), edge, 0.9)
    _pair(p, one, 0.9, 21)


def wraps(p, el):
    col, deep, edge = CLOTH[el]
    linen = mix("e6dcc4", col, 0.35 if el else 0.0)

    def one(s):
        p.part(p.poly(curve([(-12, -48), (12, -48), (10, -10), (15, 2), (13, 26), (4, 34), (-9, 32), (-15, 18), (-13, 0), (-10, -12)], True, 5)), linen, "cloth", 7, 1.7, grade=mix(linen, deep, 0.3))
        for i in range(9):
            y = -44 + i * 8
            p.mark(p.line([(-16, y + 4), (0, y), (16, y - 4)], 1.2), dark(linen, 0.45), 0.7, p.box((0, -6), (12.5 if i < 5 else 14.5, 38)))
        p.part(p.line([(13, 4), (21, 14), (18, 24)], 7.6, 5), linen, "cloth", 3, 1.3)
        p.part(p.line([(8, -30), (17, -22), (13, -10), (20, 0)], 4, 2), edge if el else "b8452f", "cloth", 1.6, 1.0)
        p.part(p.box((0, -46), (13, 3), 1.2), deep, "cloth", 2, 1.2)
    _pair(p, one, 0.92, 20)


def _belt(p, col, kind, buckle):
    """A belt in a loop, its front towards us."""
    p.move(0, (0, -2), 1.06)
    back = p.oval((0, -8), (46, 22))
    p.part(np.maximum(back, -p.oval((0, -11), (39, 15.5))), dark(col, 0.35), kind, 2.6, 1.6)
    y = -8 + 22 * np.sqrt(np.maximum(0, 1 - (p.x / 47) ** 2))
    d = np.maximum(np.abs(p.y - y + 1) - 7.6, np.abs(p.x) - 45)
    d = np.maximum(d, -8 - p.y)
    p.part(d, col, kind, 4, 1.8)
    p.mark(np.abs(np.abs(p.y - y + 1) - 5.6) - 0.6, light(col, 0.45), 0.8, d)
    buckle(d)
    p.move()


def sash(p, el):
    col, deep, trim = CLOTH[el]

    def knot(d):
        for s in (-1, 1):
            p.part(p.line([(s * 2, 16), (s * 10, 32), (s * 7, 54)], 10, 7), light(col, 0.08), "cloth", 3, 1.3)
            p.mark(p.line([(s * 11, 48), (s * 3, 49)], 3), trim, 0.9)
            p.part(p.oval((s * 11, 12), (11, 6.6)), light(col, 0.12), "cloth", 4, 1.3)
        p.part(p.oval((0, 13), (6, 7)), deep, "cloth", 3, 1.2)
        p.part(p.ring((0, 27), 5, 2.6), SET[el][4], "jade", 1.4, 1.0)
    _belt(p, col, "cloth", knot)


def girdle(p, el):
    blade, trim, grip, tas, gem = SET[el]

    def plates(d):
        for x, y in ((-36, 6), (-20, 12.5), (20, 12.5), (36, 6)):
            p.part(p.box((x, y), (6, 6.4), 1.4), trim, "metal", 2, 1.2, drop=1)
            p.part(p.box((x, y), (4, 4.4), 1), gem if el else "a8c8a8", "jade", 2.4, 0.9, drop=0)
        p.part(p.oval((0, 14), (12, 10)), trim, "metal", 3, 1.6)
        p.part(p.oval((0, 14), (7.6, 6)), gem if el else "a8c8a8", "jade", 4, 1.2, drop=0)
        p.part(p.line([(26, 18), (27, 30)], 1.4), trim, ink=0.7)
        p.part(p.ring((27, 37), 7, 4), "d8e8cc", "jade", 2, 1.1)
        tassel(p, (27, 42), tas, 8, 1)
    _belt(p, grip, "lacquer", plates)


def pouch(p, el):
    blade, trim, grip, tas, gem = SET[el]
    leather = mix("8a5a34", CLOTH[el][0], 0.35 if el else 0.0)

    def bags(d):
        for x, y, k in ((-28, 20, 1.0), (27, 21, 0.9)):
            q = p.poly(curve([(x - 11 * k, y - 8), (x + 11 * k, y - 8), (x + 14 * k, y + 14), (x, y + 21 * k), (x - 14 * k, y + 14)], True, 5))
            p.part(q, leather, "cloth", 6, 1.6, grade=dark(leather, 0.3))
            p.part(p.poly(curve([(x - 12 * k, y - 10), (x + 12 * k, y - 10), (x + 10 * k, y + 2), (x, y + 8), (x - 10 * k, y + 2)], True, 4)), dark(leather, 0.2), "cloth", 3, 1.3, drop=1)
            p.part(p.circle((x, y + 5), 2.8), gem, "jade", 2.4, 1.0, drop=0)
        p.part(p.box((0, 14), (8, 8), 2), trim, "metal", 3, 1.5)
        p.mark(p.box((0, 14), (4.4, 4.4), 1), dark(leather, 0.5), 0.9)
        p.part(p.box((3, 38), (2, 16), 1), blade, "metal", 1.6, 1.2)
        p.part(p.box((3, 24), (3, 5), 1), grip, "lacquer", 2, 1.1, drop=0)
    _belt(p, dark(leather, 0.3), "lacquer", bags)


def _foot(p, col, deep, trim, sole, high, extra=None):
    for s, at in ((0, (-17, -7)), (1, (13, 7))):
        p.move(-4, at, 0.92)
        top = -42 if high else -6
        p.part(p.poly(curve([(-16, 24), (16, 26), (36, 24), (38, 32), (10, 36), (-17, 34)], True, 4)), sole, "cloth", 2.6, 1.4)
        d = p.poly(curve([(-15, top), (9, top), (9, 2), (18, 10), (34, 14), (37, 25), (12, 28), (-16, 27), (-17, 8)], True, 5))
        p.part(d, col, "cloth", 8, 1.8, grade=mix(col, deep, 0.7))
        p.mark(np.maximum(d, np.abs(p.y - top - 3) - 3.4), trim, 0.95, d + 0.6)
        p.part(p.line([(28, 14), (39, 10), (41, 3)], 5, 2), trim, "cloth", 2, 1.1, drop=0)
        if extra:
            extra(d)
    p.move()


def boots(p, el):
    blade, trim, grip, tas, gem = SET[el]
    col, deep, edge = CLOTH[el]

    def greave(d):
        p.part(p.poly(curve([(-10, -32), (6, -32), (7, -4), (-1, 4), (-11, -4)], True, 4)), blade, "metal", 3, 1.4, drop=1)
        p.part(p.circle((-2, -18), 3.2), gem, "jade", 2.6, 1.0, drop=0)
        p.part(p.line([(-16, 9), (8, 7)], 4), trim, "metal", 2, 1.1, drop=0)
    _foot(p, mix(col, "3a2c28", 0.45), dark(deep, 0.4), edge, "e8e0cc", True, greave)


def shoes(p, el):
    col, deep, edge = CLOTH[el]

    def cloud(d):
        for x, y, r in ((6, 18, 5), (13, 20, 4), (0, 20, 4)):
            p.mark(np.abs(p.circle((x, y), r)) - 0.8, edge, 0.95, d)
    _foot(p, light(col, 0.05), deep, edge, "f0ead8", False, cloud)
    for i, (x, y) in enumerate(((-34, 44), (-12, 48), (12, 50), (34, 46))):
        p.part(p.oval((x, y), (15, 6)), "f4f6fa", "cloth", 4, 0.9, drop=0, alpha=0.95)


def sandals(p, el):
    col, deep, edge = CLOTH[el]
    straw = mix("d0aa62", col, 0.22 if el else 0.0)
    for at, a in (((-19, -3), -10), ((19, 3), 10)):
        p.move(a, at, 0.96)
        d = p.poly(curve([(0, -48), (14, -40), (15, -14), (11, 10), (14, 34), (0, 48), (-14, 34), (-11, 10), (-15, -14), (-14, -40)], True, 5))
        p.part(d, straw, "cloth", 4, 1.8, bump=np.sin(p.y * 0.95) * 1.2 + np.sin(p.x * 0.9) * 0.6, grade=dark(straw, 0.25))
        p.mark(np.abs(d + 3) - 0.9, dark(straw, 0.5), 0.7)
        for q in ([(-13, -8), (-2, -26), (0, -38)], [(13, -8), (2, -26), (0, -38)], [(-12, 14), (0, 4), (12, 14)]):
            p.part(p.line(q, 4.4), col if el else "9a4a32", "cloth", 2, 1.2, drop=1.2)
        p.part(p.circle((0, -27), 3), edge, "cloth", 2.4, 1.0, drop=0)
    p.move()


# --- treasures ---

def beads(p):
    p.move()
    for i in range(24):
        a = -math.pi / 2 + i * math.tau / 24
        c = (math.cos(a) * 37, -6 + math.sin(a) * 34)
        big = i % 6 == 0
        p.part(p.circle(c, 6.4 if big else 4.9), "4fae7a" if big else "7a3a24", "jade" if big else "lacquer", 5, 1.3, drop=1)
    p.part(p.circle((0, 34), 7), "d8ac4c", "metal", 5, 1.4)
    tassel(p, (0, 38), "c8372f", 10, 0)


def seal(p):
    p.move(0, (0, 2), 1.0)
    p.part(p.poly([(-32, 8), (32, 8), (38, 20), (38, 46), (-38, 46), (-38, 20)]), "c79a55", "jade", 6, 2.0, grade="8a5a2c")
    p.mark(p.box((0, 33), (31, 9)), "9a3426", 0.9)
    for x in (-20, -7, 7, 20):
        for q in ([(x - 4, 28), (x + 4, 28)], [(x, 26), (x, 40)], [(x - 4, 39), (x + 4, 38)]):
            p.mark(p.line(q, 1.5, smooth=False), "f4e2b0", 0.95)
    p.part(p.blob([(-28, 8), (-26, -10), (-12, -20), (8, -18), (24, -8), (28, 8)]), "d8b06a", "jade", 9, 1.8)
    p.part(p.blob([(-30, -6), (-40, -20), (-34, -36), (-20, -38), (-12, -26), (-14, -12)]), "d8b06a", "jade", 7, 1.7)
    for x in (-32, -22):
        p.mark(p.circle((x, -26), 2), "3a1c10", 1)
    p.mark(p.line([(-34, -17), (-26, -15), (-18, -18)], 1.6), "3a1c10", 0.9)
    for q in ([(-22, -36), (-14, -48), (-6, -50)], [(-30, -36), (-30, -48), (-24, -54)]):
        p.part(p.line(q, 4, 1.4), "f0d48a", "metal", 2, 1.1)
    p.part(p.line([(24, -4), (36, -16), (30, -28), (38, -36)], 6, 1.6), "e4c078", "jade", 3, 1.2)


def pagoda(p):
    p.move(0, (0, 2), 1.0)
    for i in range(5, -1, -1):
        y = 40 - i * 15
        w = 27 - i * 3.4
        p.part(p.box((0, y), (w * 0.72, 7)), "d9b75a", "metal", 4, 1.4)
        for x in (-0.36, 0, 0.36):
            p.mark(p.box((x * w, y + 1), (2.0, 4), 1), "4a2414", 0.95)
        p.part(p.poly(curve([(-w - 7, y - 6), (-w * 0.6, y - 9), (0, y - 14), (w * 0.6, y - 9), (w + 7, y - 6), (w * 0.8, y - 3), (-w * 0.8, y - 3)], True, 4)), "3f8a78", "glass", 3, 1.5, drop=1.4)
    p.part(p.box((0, 49), (32, 4), 1), "b98238", "metal", 3, 1.6)
    p.part(p.blob([(-3, -48), (0, -62), (3, -48)]), "f0d080", "metal", 2, 1.3)
    p.part(p.circle((0, -50), 3.6), "ff9a4a", "glass", 3, 1.0, drop=0)


def lantern(p):
    p.move(0, (0, 0), 1.02)
    p.aura((0, -26), (30, 30), "ffc870", 0.8)
    p.part(p.poly(curve([(-20, 50), (-14, 42), (14, 42), (20, 50)], True, 3)), "7a8a6a", "metal", 4, 1.6)
    p.part(p.box((0, 26), (3.6, 18), 2), "8a9a78", "metal", 3.6, 1.5)
    p.part(p.oval((0, 24), (8, 4)), "a8b48a", "metal", 3, 1.3)
    p.part(p.blob([(-28, 0), (0, 5), (28, 0), (20, 13), (0, 17), (-20, 13)]), "8a9a78", "metal", 6, 1.8, grade="4e5e48")
    for i in range(7):
        x = -24 + i * 8
        p.part(p.blob([(x, -8 + abs(x) * 0.1), (x + 6, 4), (x, 9), (x - 6, 4)]), "9aac86", "metal", 3, 1.1, drop=0.8)
    p.part(p.blob([(0, -52), (9, -34), (12, -20), (7, -7), (0, -4), (-7, -7), (-12, -20), (-7, -32)]), "ff9a3a", "glass", 7, 1.2, drop=0)
    p.part(p.blob([(0, -38), (6, -22), (4, -10), (0, -7), (-4, -10), (-6, -22)]), "fff0a8", "glass", 5, 0.4, drop=0)


def compass(p):
    p.move()
    p.part(p.box((0, 6), (46, 44), 3), "8a6a3a", "metal", 4, 1.9, grade="5a4022")
    p.part(p.circle((0, 6), 36), "c79a4c", "metal", 3, 1.4, drop=0)
    r, a = np.hypot(p.x, p.y - 6), np.arctan2(p.y - 6, p.x)
    p.mark(np.abs(r - 26) - 0.6, "4a2c12", 0.8)
    p.mark(np.maximum(np.abs(r - 31) - 2.6, 0.7 - np.abs(np.sin(a * 12)) * 1.0 + 0.25), "4a2c12", 0.8)
    p.part(p.circle((0, 6), 18), "e2c27a", "metal", 6, 1.0, drop=0)
    p.move(28, (0, 4), 1.0)
    p.part(p.line([(0, 2), (-3, -18), (4, -40)], 7, 4.4), "4a5260", "metal", 3, 1.5)
    p.part(p.oval((0, 10), (12, 13)), "4a5260", "metal", 7, 1.7)
    p.mark(p.oval((0, 10), (7, 8)), "2a303c", 0.7)
    p.shine((-4, 5), (2.6, 4), 0.7)
    p.move()


def pendant(p):
    p.move()
    p.part(p.line([(0, -54), (-9, -40), (0, -27), (9, -40), (0, -54)], 2.6), "c8372f", "cloth", 1.4, 1.0)
    ring = np.maximum(p.ring((0, 2), 23, 15), p.x - 3 - 2.6 * np.sin(p.y * 0.5))
    p.part(ring, "a8d8b0", "jade", 6, 1.9, grade="5fae88")
    for y in (-18, -6, 6, 18):
        p.mark(np.abs(p.circle((-22 + abs(y) * 0.5, y + 2), 4)) - 0.8, "3f8a68", 0.8, ring)
    p.shine((-24, -8), (3, 6), 0.8)
    p.part(p.circle((0, -24), 4.4), "e6bd5a", "metal", 3, 1.2)
    tassel(p, (-7, 24), "3f7fc8", 18, 1)


def rope(p):
    p.move()
    for r, dy in ((40, 10), (33, 4), (26, -1)):
        pts = [(math.cos(a) * r, dy + math.sin(a) * r * 0.62) for a in np.linspace(0, math.tau, 26)]
        d = p.line(pts, 8.4)
        ang = np.arctan2((p.y - dy) / 0.62, p.x)
        p.part(d, "e0b84e", "metal", 4, 1.6, bump=np.sin(ang * r * 0.7 + np.hypot(p.x, p.y) * 0.8) * 1.5, grade="a8742a")
    p.part(p.line([(6, -14), (2, -34), (12, -46), (24, -44)], 7.6, 6), "e8c45c", "metal", 3.4, 1.5, bump=np.sin(p.y * 1.1 + p.x) * 1.2)
    for at in ((26, -44), (-34, 34)):
        p.part(p.circle(at, 6), "c8372f", "lacquer", 4, 1.4)
        p.part(p.circle(at, 2.6), "f4dc8a", "metal", 2, 0.8, drop=0)


# --- what things are made of ---

def _bar(p, col, deep, glow=None, rough=0.2):
    p.move(0, (0, 4), 1.0)
    for x, y in ((-17, 24), (19, 26), (1, 4)):
        top = p.poly([(x - 24, y - 6), (x - 17, y - 15), (x + 25, y - 15), (x + 20, y - 6)])
        p.part(p.poly([(x - 24, y - 6), (x + 20, y - 6), (x + 24, y + 8), (x - 28, y + 8)]), col, "metal", 4, 1.8, rough=rough, grade=deep)
        p.part(p.poly([(x + 20, y - 6), (x + 25, y - 15), (x + 30, y - 2), (x + 24, y + 8)]), deep, "metal", 3, 1.5, drop=0)
        p.part(top, light(col, 0.22), "metal", 3, 1.5, drop=0, rough=rough)
        if glow:
            p.mark(p.line([(x - 18, y - 1), (x - 6, y + 3), (x + 4, y - 3), (x + 16, y + 2)], 1.6), glow, 0.95)
    p.move()


def m_cold(p):
    _bar(p, "8fb4d0", "4a6a90", "e8f8ff")
    p.sparks(7, "e8f8ff", 30, 48, 1.5)


def m_copper(p): _bar(p, "d0693c", "8a3420", "ffb870")


def m_mystic(p): _bar(p, "4a4256", "241e30", "e8c04c", 0.1)


def m_meteor(p):
    p.move(0, (0, 2), 1.0)
    d = p.blob([(-6, -40), (20, -36), (38, -14), (36, 16), (18, 38), (-14, 40), (-37, 22), (-40, -8), (-26, -30)])
    p.part(d, "5a5666", "metal", 14, 2.0, rough=0.8, grade="2e2a38")
    for x, y, r in ((-14, -12, 8), (12, -20, 5.4), (16, 8, 9), (-10, 18, 6), (-26, 6, 4)):
        p.part(p.oval((x, y), (r, r * 0.8)), "38343f", "metal", 3, 0.9, drop=0)
        p.mark(p.oval((x + 1, y + 1.6), (r * 0.5, r * 0.3)), "ff9a4a", 0.8)
    p.sparks(6, "ffc070", 36, 50, 1.6)


def _log(p, bark, core, vein=None):
    for x, y, a in ((-10, 24, -8), (12, 4, -14), (-4, -18, -6)):
        p.move(a, (x, y), 1.0)
        p.part(p.box((0, 0), (36, 9.6), 5), bark, "cloth", 8, 1.8, rough=0.5, bump=np.sin(p.y * 1.3 + np.sin(p.x * 0.2)) * 0.9)
        p.part(p.oval((-34, 0), (6.6, 9.4)), core, "matte", 4, 1.5, drop=0)
        for r in (0.35, 0.7):
            p.mark(np.abs(p.oval((-34, 0), (6.6 * r, 9.4 * r))) - 0.5, dark(core, 0.45), 0.8)
        if vein:
            p.mark(p.line([(-24, 4), (-12, -3), (-4, 3), (8, -4), (18, 2), (32, -3)], 2.4, 1.2, False), vein, 1)
    p.move()


def m_thunder(p):
    _log(p, "3a2c2c", "b08a5a", "9adcff")
    p.sparks(8, "bfe8ff", 30, 48, 1.6)


def m_ironwood(p): _log(p, "5a3a26", "a86a3c")


def m_bone(p):
    for a, at, k in ((38, (6, 6), 1.0), (-34, (-6, -2), 1.06)):
        p.move(a, at, k)
        d = p.box((0, 0), (5.6, 34), 4)
        for x, y in ((-6, -37), (6, -37), (-6, 37), (6, 37)):
            d = np.minimum(d, p.circle((x, y), 8.4))
        p.part(d, "e6dabc", "matte", 6, 1.9, grade="b89c70", rough=0.2)
        p.mark(p.line([(-2, -18), (1, -4), (-1, 12)], 1.4, 0.5), "7a6040", 0.8, d)
    p.move()


def m_horn(p):
    p.move()
    d = p.line([(-34, 38), (-10, 34), (14, 16), (26, -12), (24, -46)], 26, 2)
    r = np.hypot(p.x + 40, p.y + 50)
    p.part(d, "4a9ab0", "glass", 9, 1.9, bump=np.sin(r * 0.55) * 1.4, grade="1f4f70")
    p.part(p.line([(4, 26), (12, 34), (30, 32), (40, 20)], 10, 1.6), "5fb0c0", "glass", 4, 1.5)
    p.part(p.oval((-35, 38), (8, 12)), "d8c89a", "matte", 4, 1.6)
    p.sparks(5, "c8f4ff", 34, 48, 1.4)


def _silk(p, col, deep, glow):
    p.move()
    for i in range(5):
        x = -26 + i * 13
        p.part(p.line([(x, -30), (x + 9, 0), (x, 34)], 15), light(col, 0.12 * (i % 2)), "cloth", 6, 1.5, bump=np.sin(p.y * 1.0 + i) * 0.7, grade=deep)
    p.part(p.line([(-36, 0), (0, 5), (38, 0)], 10), deep, "cloth", 4, 1.6)
    p.part(p.line([(20, 4), (34, 22), (24, 36), (40, 46)], 2.2, 1.2), light(col, 0.3), "cloth", 1, 0.9)
    p.mark(p.line([(-30, -24), (-22, 0), (-30, 26)], 1.6), glow, 0.8)
    p.mark(p.line([(8, -24), (16, 0), (8, 26)], 1.6), glow, 0.8)


def m_icesilk(p):
    _silk(p, "cfe6f6", "6f9ac8", "ffffff")
    p.sparks(8, "f0fcff", 30, 48, 1.5)


def m_spider(p): _silk(p, "a8a08e", "4e4a44", "f0e8d0")


def m_firefeather(p):
    for a, at, k in ((-32, (-10, 4), 0.86), (30, (12, 4), 0.86), (-2, (0, -4), 1.04)):
        p.move(a, at, k)
        d = p.blob([(0, -50), (11, -34), (14, -8), (9, 20), (0, 30), (-9, 20), (-14, -8), (-11, -34)])
        p.part(d, "f2a03c", "cloth", 6, 1.5, bump=np.sin(p.y * 0.8 - np.abs(p.x) * 0.9) * 1.0, grade="c8321f")
        p.mark(p.oval((0, -26), (5.4, 8)), "ffe89a", 0.95, d)
        p.part(p.line([(0, -40), (0, 28), (3, 46)], 2.4, 1.6), "fff0c4", ink=0.8, drop=0)
    p.move()


def m_clay(p):
    p.move(0, (0, 4), 1.0)
    d = p.blob([(-42, 26), (-34, 4), (-18, -10), (-6, -28), (10, -26), (22, -8), (36, 2), (43, 26), (20, 36), (-22, 36)])
    p.part(d, "9a6a44", "matte", 13, 2.0, rough=0.9, grade="5a3a2c")
    for x, y, r in ((-20, 14, 3), (-4, -10, 2.4), (10, 8, 3.4), (24, 20, 2.4), (-8, 26, 2.2), (2, -2, 1.6), (-28, 24, 1.8), (16, -8, 1.8)):
        for b in range(4):
            v = (math.cos(b * math.pi / 2), math.sin(b * math.pi / 2))
            p.mark(p.line([(x, y), (x + v[0] * r * 2, y + v[1] * r * 2)], r * 0.7, 0.1, False), "ffe8a0", 0.95, d)
    p.move()


WEAPONS = {"saber": saber, "great": great, "twins": twins, "halberd": halberd, "staff": staff, "axe": axe, "whip": whip, "bow": bow, "darts": darts, "zither": zither,
           "pen": pen, "parasol": parasol, "flying": flying}
WORN = {"plate": plate, "silk": silk, "hide": hide, "crown": crown, "helm": helm, "hood": hood, "gauntlets": gauntlets, "bracers": bracers, "wraps": wraps,
        "sash": sash, "girdle": girdle, "pouch": pouch, "boots": boots, "shoes": shoes, "sandals": sandals}
CHARMS = {"beads": beads, "seal": seal, "pagoda": pagoda, "lantern": lantern, "compass": compass, "pendant": pendant, "rope": rope}
STUFF = {"cold": m_cold, "copper": m_copper, "meteor": m_meteor, "mystic": m_mystic, "thunder": m_thunder, "ironwood": m_ironwood, "bone": m_bone, "horn": m_horn,
         "icesilk": m_icesilk, "spider": m_spider, "firefeather": m_firefeather, "clay": m_clay}
