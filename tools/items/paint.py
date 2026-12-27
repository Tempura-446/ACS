"""Paints every item of the game into art/pictures: python3 tools/items/paint.py [part of a name ...]
Needs numpy and Pillow. Then run godot --headless --import and commit the .png and the .import files."""
import os
import re
import sys
import zlib
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import arms
import gear
import goods
import relics
from brush import Pic

OUT = os.path.join(HERE, "..", "..", "art", "pictures")
ELS = ["wood", "fire", "earth", "metal", "water"]


def figures():
    """The strokes of every talisman, as the rules have them."""
    text = open(os.path.join(HERE, "..", "..", "sim", "talisman.gd"), encoding="utf8").read()
    text = text[text.index("const KINDS"):text.index("static func fresh")]
    for k, el, strokes in re.findall(r'"(\w+)": \{"name".*?"el": "(\w+)".*?"strokes": (\[\[.*?\]\])\}', text, re.S):
        yield k, el, eval(strokes.replace("true", "True").replace("false", "False"), {})


def jobs():
    """Name of the picture -> (size, room around it, who paints it, with what)."""
    out = {}
    for k, f in goods.GOODS.items():
        out["icons/" + k] = (48, 57, f, ())
    for table in (gear.WEAPONS, gear.ARMOR):
        for k, f in table.items():
            for el in [""] + ELS:
                out["items/%s-%s" % (k, el or "plain")] = (80, 68 if k == "fan" else 61, f, (el,))
    for k, f in gear.CHARMS.items():
        out["items/" + k] = (80, 62, f, ())
    for table in (arms.WEAPONS, arms.WORN):
        for k, f in table.items():
            for el in [""] + ELS:
                out["items/%s-%s" % (k, el or "plain")] = (80, 61, f, (el,))
    for k, f in arms.CHARMS.items():
        out["items/" + k] = (80, 62, f, ())
    for k, f in arms.STUFF.items():
        out["stuff/" + k] = (64, 58, f, ())
    for k, f in goods.EXTRA.items():
        out["items/" + k] = (80, 61, f, ())
    for k in goods.PILL:
        out["items/pill-" + k] = (80, 58, goods.pill, (k,))
    for el in ELS:
        out["items/heart-" + el] = (80, 60, goods.scroll, (el,))
        out["items/form-" + el] = (80, 60, goods.book, (el,))
        out["simples/core_" + el] = (64, 58, goods.core, (el,))
        out["eggs/" + el] = (64, 58, goods.egg, (el,))
    for k, f in goods.SIMPLES.items():
        out["simples/" + k] = (64, 60, f, ())
    for k, f in goods.THINGS.items():
        out["things/" + k] = (80, 62, f, ())
    for k, el, strokes in figures():
        out["items/talisman-" + k] = (80, 59, goods.talisman, (el, strokes))
    for k in relics.GLOW:
        out["relics/" + k] = (112, 56, relics.relic, (k,))
    for k in list(list(gear.WEAPONS) + list(gear.ARMOR)) + list(arms.WEAPONS) + list(arms.WORN):
        out["relics/made-" + k] = (112, 56, relics.made, (k,))
    return out


def one(name):
    px, room, f, args = jobs()[name]
    p = Pic(px, zlib.crc32(name.encode()), room)
    f(p, *args)
    path = os.path.join(OUT, name + ".png")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    p.save(path, 3 if px == 48 else 2, not name.startswith("relics/"))
    return name


if __name__ == "__main__":
    want = [n for n in jobs() if not sys.argv[1:] or any(a in n for a in sys.argv[1:])]
    with ProcessPoolExecutor() as pool:
        for n in pool.map(one, want):
            print(n)
