#!/usr/bin/env python3
"""Grows everything green in the valley, one pixel to a unit of the world: the great trees, art/pictures/trees/NAME.png and
NAME-snow.png, with what they drop on the ground, NAME-ground.png; and the woods, art/woods.png, whose cells ui/woods.gd names.

Every tree is a skeleton of branches, and clouds of leaves at their ends. A cloud is thousands of small leaves, lit from the upper left.
Run from the root of the game: python3 tools/trees/grow.py [name ...], or wood for the woods alone
"""
import math, random, sys
import numpy as np
from PIL import Image

W, H = 416, 352
FOOT = (208, 330)  # where the trunk stands
LIGHT = np.array([-0.5, -0.72, 0.48])

def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)

KINDS = {
    # leaf ramp from the deepest shade to the light, bark dark and light
    "cherry": dict(ramp=["5e2f4a", "8f4a68", "c0708c", "e097ac", "f3bfc9", "fde4e4", "fff6f2"], bark=("3a2529", "7d5a55"), seed=11),
    "maple": dict(ramp=["48151a", "74201f", "a32f22", "c9462a", "e0653a", "f08d52", "f9bc7a"], bark=("33231f", "77564a"), seed=5),
    "ginkgo": dict(ramp=["5d3f14", "8a611a", "b88524", "d9a732", "eec44b", "f8dc77", "fdf0ad"], bark=("3b3027", "857060"), seed=9),
    "pine": dict(ramp=["13291f", "1d3d2b", "2b5539", "3d6e47", "578a55", "7ba768", "a9c786"], bark=("3a2620", "8a5a44"), seed=3),
    "wisteria": dict(ramp=["34264f", "4e3a78", "6f56a0", "9179c2", "b29fdb", "d2c4ee", "efe8fb"], bark=("352a28", "7c675c"), seed=21),
}
SNOW = [rgb(x) for x in ("8fa3b8", "b7c6d6", "dbe5ee", "f7fbff")]

def canvas(w, h, foot):
    global W, H, FOOT
    W, H, FOOT = w, h, foot

class Tree:
    def __init__(self, name, kind=None, seed=None):
        self.k = kind or KINDS[name]; self.name = name
        seed = self.k.get("seed", 0) if seed is None else seed
        self.r = random.Random(seed)
        self.img = np.zeros((H, W, 3)); self.a = np.zeros((H, W)); self.top = np.zeros((H, W)); self.wood = np.zeros((H, W), bool)
        self.limbs, self.clouds = [], []
        self.ramp = [rgb(x) for x in self.k["ramp"]]
        self.shapes = self.SHAPES[self.k.get("leaf", name)]

    # --- the skeleton ---
    def limb(self, x, y, a, length, w0, w1, bend=0.0, wander=0.10, on=False):
        """One branch as a row of discs. Returns where it ends and its direction."""
        pts = []; n = max(4, int(length / 1.5)); w = 0.0
        for i in range(n + 1):
            t = i / n
            pts.append((x, y, w0 + (w1 - w0) * t ** 0.8))
            w = w * 0.85 + self.r.gauss(0, wander) * 0.3
            a += bend / n + w * 0.25
            x += math.cos(a) * length / n; y += math.sin(a) * length / n
        if on: self.limbs[-1] += pts
        else: self.limbs.append(pts)
        return x, y, a

    def cloud(self, x, y, rx, ry, z=0.0, many=1.0):
        x = min(W - rx * 1.2 - 4, max(rx * 1.2 + 4, x)); y = max(ry * 1.2 + 4, y)
        self.clouds.append((x, y, rx, ry, z, many))

    def roots(self, w):
        """The trunk widens at the foot and runs out into the ground."""
        x, y = FOOT
        for d in (-1.0, -0.62, -0.25, 0.2, 0.6, 1.0):
            far = w * self.r.uniform(1.1, 1.7) * (0.55 + abs(d) * 0.75)
            n = 26
            pts = []
            for i in range(n + 1):
                t = i / n
                px = x + d * (w * 0.25 + far * t)
                py = y - 24 * (1 - t) ** 2.4 + (1 - abs(d)) * 7 * t + 1.5 * math.sin(t * 5 + d * 9)
                pts.append((px, py, w * 0.44 * (1 - t) ** 1.1 + 0.9))
            self.limbs.append(pts)

    def branch(self, x, y, a, length, w, depth, spread, lift, tips):
        x, y, a = self.limb(x, y, a, length, w, w * 0.66, bend=self.r.uniform(-0.35, 0.35))
        if depth == 0: tips.append((x, y, a)); return
        if depth <= 2: tips.append((x, y, a))
        for i in range(2 if self.r.random() < 0.55 else 3):
            s = (-1 if i % 2 else 1) * self.r.uniform(0.35, 1.0) * spread
            b = a + s
            b += (-math.pi / 2 - b) * lift
            self.branch(x, y, b, length * self.r.uniform(0.62, 0.84), w * 0.64, depth - 1, spread, lift, tips)

    # --- the paint ---
    def disc(self, x, y, r, z):
        dark, light = rgb(self.k["bark"][0]), rgb(self.k["bark"][1])
        for py in range(int(y - r) - 1, int(y + r) + 2):
            for px in range(int(x - r) - 1, int(x + r) + 2):
                if not (0 <= px < W and 0 <= py < H): continue
                dx, dy = (px + .5 - x) / r, (py + .5 - y) / r
                if dx * dx + dy * dy > 1: continue
                lit = 0.5 - dx * 0.62 - dy * 0.12
                groove = math.sin(px * 1.15 + math.sin(py * 0.13) * 2.6 + 0.0) * 0.5 + math.sin(px * 0.45 - py * 0.31) * 0.25
                lit += groove * 0.17 * min(1, r / 5)
                c = dark + (light - dark) * min(1, max(0, lit))
                self.img[py, px] = c; self.a[py, px] = 1; self.wood[py, px] = True

    def paint_wood(self):
        # thin ones first, so the trunk lies over them
        for i, pts in enumerate(sorted(self.limbs, key=lambda p: p[0][2])):
            for x, y, w in pts: self.disc(x, y, max(0.8, w), i * 0.7)

    def leaf(self, x, y, c, s):
        x, y = int(x), int(y)
        for dx, dy in s:
            if 0 <= x + dx < W and 0 <= y + dy < H:
                self.img[y + dy, x + dx] = c; self.a[y + dy, x + dx] = 1; self.wood[y + dy, x + dx] = False

    SHAPES = {
        "cherry": [[(0, 0), (1, 0), (0, 1), (1, 1)], [(0, 0), (1, 0), (0, 1)], [(0, 0), (1, 0)], [(0, 0), (1, 0), (2, 0), (1, 1), (1, -1)]],
        "maple": [[(0, 0), (1, 0), (2, 0), (1, 1), (1, -1)], [(0, 0), (1, 0), (0, 1)], [(0, 0), (1, 1), (1, 0)], [(0, 0), (1, 0)]],
        "ginkgo": [[(0, 0), (1, 0), (2, 0), (1, 1)], [(0, 0), (1, 0), (0, 1)], [(0, 0), (0, 1)], [(0, 0), (1, 0), (1, 1)]],
        "pine": [[(0, 0), (0, -1), (0, -2)], [(0, 0), (1, -1), (0, -1)], [(0, 0), (-1, -1), (0, -1)], [(0, 0), (0, -1), (1, -2)]],
        "wisteria": [[(0, 0), (1, 0), (0, 1)], [(0, 0), (0, 1)], [(0, 0), (1, 0), (0, 1), (1, 1)]],
    }

    def tone(self, v):
        v = min(0.999, max(0, v)) * (len(self.ramp) - 1)
        i = int(v); f = v - i
        # a painter's few colours, broken into each other
        return self.ramp[i + 1] if self.r.random() < f else self.ramp[i]

    def paint_leaves(self):
        lo = min(c[1] - c[3] for c in self.clouds); hi = max(c[1] + c[3] for c in self.clouds)
        for cx, cy, rx, ry, z, many in sorted(self.clouds, key=lambda c: (c[4], c[1])):
            n = int(rx * ry * 1.25 * many)
            leaves = []
            for _ in range(n):
                u, v = self.r.uniform(0, math.tau), math.sqrt(self.r.random())
                nx, ny = math.cos(u) * v, math.sin(u) * v
                rough = 1 + 0.10 * math.sin(u * 5 + cx) + 0.07 * math.sin(u * 11 + cy)
                nz = math.sqrt(max(0, 1 - nx * nx - ny * ny))
                if ny > 0.45 and self.r.random() < 0.45: continue  # thin below
                leaves.append((cx + nx * rx * rough, cy + ny * ry * rough, nx, ny, nz))
            leaves.sort(key=lambda l: -l[3] + self.r.random() * 0.5)
            for x, y, nx, ny, nz in leaves:
                d = -(nx * LIGHT[0]) * -1
                lit = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
                whole = 1 - (y - lo) / (hi - lo)
                side = (FOOT[0] - x) / W
                v = 0.29 + lit * 0.40 - max(0, ny - 0.25) * 0.34 + whole * 0.26 + side * 0.26 + z * 0.04 + self.r.gauss(0, 0.07)
                self.leaf(x, y, self.tone(v), self.r.choice(self.shapes))
                if lit > 0.45: self.top[max(0, min(H - 1, int(y))), max(0, min(W - 1, int(x)))] = lit

    def racemes(self):
        """The hanging flowers of a wisteria."""
        spots = []
        for cx, cy, rx, ry, z, _ in self.clouds:
            for _ in range(int(rx * 0.42)): spots.append((cx + self.r.uniform(-1, 1) * rx * 0.95, cy + self.r.uniform(-0.1, 0.75) * ry, z))
        for x, y, z in sorted(spots, key=lambda s: s[1]):
            n = int(self.r.choice((14, 22, 30, 44, 62)) * self.r.uniform(0.8, 1.2)); w = self.r.uniform(2.2, 3.6); tint = self.r.uniform(-0.1, 0.12) + (FOOT[0] - x) / W * 0.35
            for i in range(n):
                t = i / n
                half = w * (1 - t) ** 0.7 * min(1, 0.4 + t * 5)
                for _ in range(3):
                    dx = self.r.uniform(-half, half)
                    self.leaf(x + dx + math.sin(t * 3 + x) * 0.8, y + i, self.tone(0.62 - t * 0.12 - dx / max(1, w) * 0.22 + tint + self.r.gauss(0, 0.09)), [(0, 0)] if t > 0.6 else [(0, 0), (1, 0)])

    def fill(self):
        """Pinholes in a crown are leaves in shade; only real gaps, open to the sky, stay open."""
        seen = self.a > 0
        for y0 in range(H):
            for x0 in range(W):
                if seen[y0, x0]: continue
                spot = [(y0, x0)]; seen[y0, x0] = True; k = 0
                while k < len(spot):
                    y, x = spot[k]; k += 1
                    for v, u in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                        if 0 <= v < H and 0 <= u < W and not seen[v, u]: seen[v, u] = True; spot.append((v, u))
                if len(spot) > 26: continue
                for y, x in spot: self.img[y, x] = self.ramp[1 + (self.r.random() < 0.4)]; self.a[y, x] = 1

    def outline(self):
        a = self.a > 0
        near = np.zeros_like(a)
        near[1:] |= a[:-1]; near[:-1] |= a[1:]; near[:, 1:] |= a[:, :-1]; near[:, :-1] |= a[:, 1:]
        edge = near & ~a
        dark = self.ramp[0] * 0.55
        self.img[edge] = dark; self.a[edge] = 0.62

    def shade_wood(self):
        """Wood under leaves lies in their shadow."""
        leaves = (self.a > 0) & ~self.wood
        for x in range(W):
            ys = np.nonzero(leaves[:, x])[0]
            if not len(ys): continue
            low = ys.max()
            for y in range(H):
                if self.wood[y, x]:
                    k = 0.58 if y < low else 0.58 + 0.42 * min(1, (y - low) / 34)
                    self.img[y, x] = self.img[y, x] * k

    def snowed(self):
        img, a = self.img.copy(), self.a.copy()
        r = random.Random(4)
        for y in range(1, H - 1):
            for x in range(W):
                if a[y, x] < 1: continue
                t = self.top[max(0, y - 2):y + 3, max(0, x - 2):x + 3].max()
                bare = a[max(0, y - 3):y, x].min() < 1 if y > 3 else True
                if t > 0.80 + r.random() * 0.16 or bare and r.random() < 0.7:
                    img[y, x] = SNOW[min(3, max(0, int((t if t else 0.8) * 3.2 + r.random())))]
        return img, a

    def save(self, img, a, name):
        out = np.dstack([np.clip(img, 0, 255), a * 255]).astype(np.uint8)
        Image.fromarray(out, "RGBA").save("art/pictures/trees/%s.png" % name, optimize=True)

    def grow(self):
        getattr(self, "shape_" + self.name)()
        self.paint_wood()
        if self.name == "wisteria": self.paint_leaves(); self.racemes()
        else: self.paint_leaves()
        self.fill()
        self.shade_wood()
        plain = self.img.copy(), self.a.copy()
        self.outline(); self.save(self.img, self.a, self.name)
        self.img, self.a = plain
        self.img, self.a = self.snowed(); self.outline(); self.save(self.img, self.a, self.name + "-snow")

    # --- five ways to grow ---
    def shape_cherry(self):
        x, y = FOOT
        self.roots(26)
        x, y, a = self.limb(x, y - 4, -math.pi / 2 - 0.30, 58, 20, 15, bend=0.75, wander=0.16)
        x, y, a = self.limb(x, y, a, 34, 15, 12, bend=-0.5, on=True)
        tips = []
        for b, l, w in ((-2.86, 74, 9), (-2.3, 62, 9), (-1.72, 60, 8), (-1.2, 62, 9), (-0.68, 66, 9), (-0.2, 72, 8)): self.branch(x, y, b, l, w, 1, 0.55, 0.0, tips)
        for tx, ty, _ in tips:
            r = self.r.uniform(22, 32)
            tx = FOOT[0] + (tx - FOOT[0]) * 0.92
            self.cloud(tx, ty, r * 1.25, r * 0.74, self.r.random() * 2)
        for i in range(12):
            u = i / 11 * 2 - 1
            self.cloud(FOOT[0] + u * 118, 150 - (1 - u * u) * 78 + self.r.uniform(-12, 12), self.r.uniform(30, 40), self.r.uniform(19, 25), 0.9 + self.r.random() * 0.6)
        for i in range(5): self.cloud(FOOT[0] + self.r.uniform(-60, 60), 126 + self.r.uniform(-20, 20), 34, 22, 1.5)

    def shape_maple(self):
        x, y = FOOT
        self.roots(20)
        for lean, l in ((-0.34, 70), (0.30, 82)):
            x1, y1, a = self.limb(x + lean * 14, y - 4, -math.pi / 2 + lean, l, 13, 9, bend=-lean * 0.5)
            tips = []
            for b, m in ((-2.75, 50), (-2.1, 52), (-1.5, 50), (-0.95, 52), (-0.35, 50)): self.branch(x1, y1, b, m, 6, 2, 0.6, -0.02, tips)
            for tx, ty, _ in tips:
                r = self.r.uniform(18, 30)
                # leaves lie in layers
                self.cloud(tx, ty, r * 1.45, r * 0.55, (H - ty) / H * 2 + self.r.random() * 0.4, 1.25)

    def shape_ginkgo(self):
        x, y = FOOT
        self.roots(26)
        x1, y1, a = self.limb(x, y - 4, -math.pi / 2 + 0.07, 118, 19, 12, bend=-0.12, wander=0.14)
        for b, l in ((-2.3, 124), (-1.9, 150), (-1.5, 166), (-1.15, 148), (-0.78, 122), (-2.75, 108), (-0.36, 108)):
            ex, ey, _ = self.limb(x1, y1 + 18, b, l, 9, 2, bend=self.r.uniform(-0.2, 0.2))
            for t in (0.5, 0.78, 1.0):
                r = self.r.uniform(28, 40) * (1.12 - t * 0.2)
                self.cloud(x1 + (ex - x1) * t + self.r.uniform(-10, 10), y1 + (ey - y1) * t + self.r.uniform(-8, 8), r * 1.12, r * 0.84, self.r.random() * 2 + t)
        for i in range(14): self.cloud(x1 + self.r.uniform(-96, 96), y1 - 44 + self.r.uniform(-34, 24), self.r.uniform(30, 38), self.r.uniform(17, 23), 0.4)

    def shape_pine(self):
        x, y = FOOT
        x -= 0
        self.roots(22)
        x1, y1, a = self.limb(x, y - 4, -math.pi / 2 - 0.42, 92, 18, 14, bend=0.75)
        x2, y2, a = self.limb(x1, y1, a, 70, 14, 9, bend=0.42, on=True)
        x3, y3, a = self.limb(x2, y2, a - 0.7, 62, 9, 5, bend=-0.3, on=True)
        for (sx, sy, b, l, w) in ((x1, y1, -2.95, 92, 8), (x1 + 6, y1 - 26, -0.25, 104, 8), (x2, y2, -2.8, 88, 7), (x2, y2 - 6, -0.18, 92, 6), (x3, y3, -2.7, 52, 5), (x3, y3, -0.5, 54, 5), (x1 - 2, y1 + 14, 0.02, 74, 6)):
            pts = []
            ex, ey, _ = self.limb(sx, sy, b, l, w, 2, bend=(0.25 if math.cos(b) > 0 else -0.25))
            for t in (0.36, 0.62, 0.86, 1.06):
                px, py = sx + (ex - sx) * t, sy + (ey - sy) * t
                r = self.r.uniform(25, 34) * (0.75 + t * 0.25)
                self.cloud(px, py - 6 + self.r.uniform(-7, 4), r * 1.3, r * 0.44, 1 + (H - py) / H, 1.9)
                if self.r.random() < 0.7: self.cloud(px + self.r.uniform(-16, 16), py - 20 + self.r.uniform(-4, 3), r * 0.9, r * 0.34, 1.3 + (H - py) / H, 1.9)
        self.cloud(x3, y3 - 14, 42, 17, 2.2, 1.9); self.cloud(x3 + 6, y3 - 28, 25, 11, 2.4, 1.9)

    def shape_wisteria(self):
        x, y = FOOT
        self.roots(24)
        tops = []
        for phase in (0, math.pi):  # two stems wound about each other
            pts = []
            for i in range(100):
                t = i / 99
                pts.append((x + math.sin(t * 7.5 + phase) * 11 * (1 - t * 0.3) + 10 * math.sin(t * 2.2), y - 6 - t * 146, 14 - t * 5))
            self.limbs.append(pts); tops.append(pts[-1])
        for tx, ty, _ in tops:
            for b, l in ((-2.95, 104), (-2.45, 92), (-1.7, 66), (-0.72, 92), (-0.2, 104)): self.limb(tx, ty + 6, b, l, 6.5, 2, bend=0.35 if math.cos(b) > 0 else -0.35)
        for i in range(17):
            u = i / 16 * 2 - 1
            self.cloud(x + 8 + u * 142, 168 - (1 - u * u) * 74 + self.r.uniform(-12, 12), self.r.uniform(28, 40), self.r.uniform(13, 19), self.r.random() * 1.5, 1.2)
        for i in range(9): self.cloud(x + 8 + self.r.uniform(-92, 92), 142 + self.r.uniform(-20, 16), self.r.uniform(30, 40), self.r.uniform(15, 20), 1.2, 1.2)

    def petals(self):
        """What lies under it."""
        w, h = 400, 200
        img = np.zeros((h, w, 3)); a = np.zeros((h, w)); r = random.Random(self.k["seed"] + 1)
        for y in range(h):
            for x in range(w):
                d = math.hypot((x - w / 2 - 14) / 150, (y - h / 2 - 4) / 66)
                if d < 1: a[y, x] = 0.34 * (1 - d) ** 0.6; img[y, x] = (16, 20, 18)
        for _ in range(3600 if self.name != "pine" else 1500):
            u, d = r.uniform(0, math.tau), abs(r.gauss(0.12, 0.5))
            x, y = int(w / 2 + math.cos(u) * d * 170), int(h / 2 + math.sin(u) * d * 78)
            c = self.ramp[min(6, max(1, int(r.gauss(3.6, 1.1))))]
            for dx in range(r.choice((1, 1, 2, 2, 3))):
                if 0 <= x + dx < w and 0 <= y < h: img[y, x + dx] = c; a[y, x + dx] = 0.9
        self.save(img, a, self.name + "-ground")

# --- the woods: many small things in one picture ---

LEAF = {  # the land keeps to olive, ochre and brown, so that whatever stands out does so on purpose
    "oak": {"green": ["161d10", "263218", "394a22", "50622d", "6b783a", "8b9150", "a8a866"], "autumn": ["2b1a10", "4b2c17", "70431f", "935f2a", "b07d38", "c79b50", "dcb870"]},
    "pale": {"green": ["23260f", "3b3f18", "585b22", "79782d", "99933a", "b8ad50", "d2c56e"], "autumn": ["33200f", "5a3816", "82531f", "a8722c", "c4913d", "d9ad58", "e8c87c"]},
    "pine": {"green": ["0f1a14", "1a2b1d", "294028", "3a5633", "4f6b3d", "69824c", "879a62"]},
    "willow": {"green": ["1c2412", "2f3b1b", "475627", "627234", "808d45", "9fa85d", "bcc07c"], "autumn": ["30230f", "523d18", "786022", "9b8231", "b89f46", "cfb962", "e0cf86"]},
    "bamboo": {"green": ["141f12", "24351c", "385028", "4f6a35", "6a8446", "88a05c", "a8ba7c"]},
}
for _k in ("cherry", "maple"): LEAF[_k] = {"green": KINDS[_k]["ramp"]}
LEAF["cherry"]["green"] = ["5a3240", "85505f", "ad7384", "cb95a2", "dfb4bc", "eed1d3", "f8e8e4"]
LEAF["maple"]["green"] = ["3a1614", "5f2019", "883022", "aa4629", "c4623a", "d88554", "e8b07c"]
BARK = {"cherry": ("2c1f20", "65483f"), "maple": ("2a1c18", "634a3b"), "oak": ("231a14", "5f4b38"), "pale": ("2a1e14", "6d553c"), "pine": ("251712", "6b4632"), "willow": ("28201a", "695845"), "bamboo": ("24351c", "7f9152")}

def shadow(t, rx, ry, dx=4):
    a = np.zeros((H, W)); x0, y0 = FOOT
    for y in range(H):
        for x in range(W):
            d = math.hypot((x - x0 - dx) / rx, (y - y0 + 1) / ry)
            if d < 1: a[y, x] = 0.30 * min(1, (1 - d) * 2.2)
    under = t.a < 1
    keep = t.a[..., None]
    t.img = np.where(under[..., None], t.img * keep + rgb("0e140e") * (1 - keep), t.img)
    t.a = np.maximum(t.a, a)

def small(kind, leafage, seed, shape, snow=False):
    canvas(112, 128, (56, 112))
    t = Tree(kind, dict(ramp=LEAF[kind].get(leafage, LEAF[kind]["green"]), bark=BARK[kind], leaf={"cherry": "cherry", "maple": "maple", "oak": "cherry", "pale": "ginkgo", "pine": "pine", "willow": "wisteria", "bamboo": "pine"}[kind]), seed)
    shape(t)
    t.paint_wood()
    if t.clouds: t.paint_leaves()
    if kind == "willow": t.racemes()
    t.fill(); t.shade_wood()
    if snow: t.img, t.a = t.snowed()
    t.outline()
    shadow(t, 34 if kind != "bamboo" else 26, 9)
    return t.img, t.a

def oak(t):
    r = t.r; x, y = FOOT; tall = r.uniform(26, 40)
    x1, y1, a = t.limb(x, y, -math.pi / 2 + r.uniform(-0.25, 0.25), tall, 5.2, 3.4, bend=r.uniform(-0.3, 0.3))
    t.limb(x - 5, y + 1, -0.9, 9, 1, 3.5); t.limb(x + 5, y + 1, -2.2, 9, 1, 3.5)
    for i in range(r.randint(7, 10)):
        u = r.uniform(-1, 1)
        ex, ey = x1 + u * 28, y1 - 16 - (1 - u * u) * r.uniform(2, 34)
        b = math.atan2(ey - y1, ex - x1); t.limb(x1, y1 + 3, b, math.hypot(ex - x1, ey - y1), 2.6, 1)
        t.cloud(ex, ey, r.uniform(12, 18), r.uniform(8, 12), r.random() * 1.5, 1.2)

def flat(t):
    """Wide and low, crowns in a layer."""
    r = t.r; x, y = FOOT
    for lean in (-0.45, 0.35):
        x1, y1, a = t.limb(x, y, -math.pi / 2 + lean, r.uniform(34, 44), 4, 2.4, bend=-lean * 0.4)
        for i in range(4): t.cloud(x1 + r.uniform(-24, 24), y1 - r.uniform(0, 14), r.uniform(15, 21), r.uniform(6, 9), r.random() * 1.5, 1.4)

def pine(t):
    r = t.r; x, y = FOOT; lean = r.uniform(-0.2, 0.2); n = r.randint(4, 6); tall = r.uniform(74, 92)
    x1, y1, a = t.limb(x, y, -math.pi / 2 + lean, tall, 4.6, 1.8, bend=-lean * 1.6)
    t.limb(x - 5, y + 1, -0.9, 9, 1, 3); t.limb(x + 5, y + 1, -2.2, 9, 1, 3)
    for i in range(n):
        u = i / (n - 1); yy = y - tall * (0.40 + 0.60 * u); xx = x + (x1 - x) * (0.4 + 0.6 * u); wide = 29 * (1 - u) ** 0.8 + 10
        for s in ((-1, 1) if u < 0.9 else (0,)):
            if s and r.random() < 0.18: continue
            ex = xx + s * wide * r.uniform(0.6, 0.85); ey = yy + r.uniform(-3, 4)
            t.limb(xx, yy + 5, math.atan2(ey - yy - 5, ex - xx + 0.01), math.hypot(ex - xx, ey - yy - 5), 1.8, 0.9)
            t.cloud(ex, ey, wide * r.uniform(0.62, 0.8), r.uniform(4.5, 6.5), 0.5 + u, 2.3)

def willow(t):
    r = t.r; x, y = FOOT
    x1, y1, a = t.limb(x, y, -math.pi / 2 + r.uniform(-0.3, 0.3), 40, 5, 3.4, bend=0.2)
    for i in range(8):
        u = i / 7 * 2 - 1
        t.cloud(x1 + u * 27, y1 - 14 - (1 - u * u) * 22, r.uniform(11, 16), r.uniform(7, 10), r.random(), 1.2)

def bamboo(t):
    """A stand of many thin stems, not three thick ones."""
    r = t.r; x, y = FOOT
    stems = sorted([(r.uniform(-23, 23), r.uniform(-7, 5)) for _ in range(15)], key=lambda s: s[1])
    for dx, dy in stems:
        lean = dx / 23 * 0.13 + r.uniform(-0.05, 0.05); tall = r.uniform(56, 88)
        x1, y1, a = t.limb(x + dx * 0.72, y + dy, -math.pi / 2 + lean, tall, 1.3, 0.8, bend=lean * 1.2)
        for i in range(4):
            u = r.uniform(0.42, 1.03)
            t.cloud(x + dx * 0.72 + (x1 - x - dx * 0.72) * u + r.uniform(-5, 5), y + dy + (y1 - y - dy) * u, r.uniform(6, 10), r.uniform(3, 5), dy * 0.1 + r.random(), 1.7)

def shrub(kind, leafage, seed, snow=False):
    canvas(112, 128, (56, 112))
    t = Tree(kind, dict(ramp=LEAF[kind].get(leafage, LEAF[kind]["green"]), bark=BARK[kind], leaf="cherry" if seed % 2 else "pine"), seed)
    r = t.r; x, y = FOOT
    for i in range(r.randint(2, 4)): t.cloud(x + r.uniform(-9, 9), y - r.uniform(3, 9), r.uniform(6, 11), r.uniform(4, 6.5), r.random(), 1.5)
    t.paint_leaves(); t.fill()
    if snow: t.img, t.a = t.snowed()
    t.outline(); shadow(t, 17, 5, 2)
    return t.img, t.a

def grass(leafage, seed, snow=False):
    canvas(112, 128, (56, 112))
    ramp = [rgb(c) for c in LEAF["pale" if seed % 3 else "oak"][leafage]]
    r = random.Random(seed); img = np.zeros((H, W, 3)); a = np.zeros((H, W)); x, y = FOOT
    for _ in range(r.randint(9, 20)):
        bx, by = x + r.gauss(0, 7), y + r.gauss(0, 2.5); lean = r.uniform(-0.6, 0.6); n = r.randint(3, 8); c = ramp[r.randint(2, 5)]
        for i in range(n):
            px, py = int(bx + lean * i * i / n), int(by - i)
            if 0 <= px < W and 0 <= py < H: img[py, px] = SNOW[2] if snow and i > n - 3 else c * (0.8 + 0.35 * i / n); a[py, px] = 0.9
    return img, a

def stone(seed, snow=False, big=1.0):
    canvas(112, 128, (56, 112))
    r = random.Random(seed); img = np.zeros((H, W, 3)); a = np.zeros((H, W)); x0, y0 = FOOT
    lumps = [(r.uniform(-9, 9) * big, r.uniform(-9, 0) * big, r.uniform(9, 15) * big, r.uniform(7, 12) * big) for _ in range(3)]
    dark, light = rgb("38352e"), rgb("9b927d"); moss = rgb("5d6a34")
    for y in range(H):
        for x in range(W):
            best = None
            for lx, ly, rx, ry in lumps:
                nx, ny = (x - x0 - lx) / rx, (y - y0 - ly + ry * 0.35) / ry
                k = abs(nx) ** 2.6 + abs(ny) ** 2.6
                if k < 1 and (best is None or ly > best[2]): best = (nx, ny, ly)
            if not best: continue
            nx, ny, _ = best
            v = 0.52 - nx * 0.28 - ny * 0.42 + (0.10 if (nx * 1.2 + ny * 0.7) < -0.1 else -0.08) + r.gauss(0, 0.045)
            c = dark + (light - dark) * min(1, max(0, v))
            if ny < -0.35 and r.random() < 0.42: c = c * 0.45 + moss * 0.55
            if snow and ny < -0.12 + r.random() * 0.2: c = SNOW[2 + (r.random() < 0.6)]
            img[y, x] = c; a[y, x] = 1
    t = Tree.__new__(Tree); t.img, t.a, t.ramp = img, a, [dark]
    t.outline(); shadow(t, 21 * big, 7 * big, 3)
    return t.img, t.a

def lotus(seed, flowers):
    canvas(112, 128, (56, 112))
    r = random.Random(seed); img = np.zeros((H, W, 3)); a = np.zeros((H, W)); x0, y0 = FOOT
    pads = sorted([(r.uniform(-24, 24), r.uniform(-13, 4), r.uniform(6, 11)) for _ in range(7)], key=lambda p: p[1])
    ramp = [rgb(c) for c in ("1f3b2b", "2f5a3c", "44764a", "64935a", "8bb173")]
    for px, py, rr in pads:
        cut = r.uniform(0, math.tau)
        for y in range(int(-rr), int(rr) + 1):
            for x in range(int(-rr) - 1, int(rr) + 2):
                d = math.hypot(x / rr, y / (rr * 0.52))
                if d > 1: continue
                w = math.atan2(y / 0.52, x)
                if abs((w - cut + math.pi) % math.tau - math.pi) < 0.22 and d > 0.15: continue
                v = 2.2 - x / rr * 0.9 - y / rr * 0.9 + (0.7 if d > 0.82 else 0) - (0.5 if abs(math.sin(w * 4)) < 0.16 else 0)
                Y, X = int(y0 + py + y), int(x0 + px + x)
                if 0 <= Y < H and 0 <= X < W: img[Y, X] = ramp[min(4, max(0, int(v + r.random() * 0.6)))]; a[Y, X] = 0.96
    for i in range(flowers):
        fx, fy = x0 + r.uniform(-18, 18), y0 + r.uniform(-10, 2); up = r.uniform(7, 13)
        for i in range(int(up)): img[int(fy - i), int(fx)] = ramp[2]; a[int(fy - i), int(fx)] = 1
        cols = [rgb(c) for c in (("c9738f", "e9a5b8", "fbdce2") if r.random() < 0.5 else ("c9b9b4", "efe4dc", "fffaf4"))]
        for ang, l, k in ((-2.7, 7, 0), (-0.44, 7, 0), (-2.25, 8, 1), (-0.9, 8, 1), (-1.57, 8, 2), (-1.95, 7, 2), (-1.2, 7, 2)):
            for q in range(l * 2):
                u = q / (l * 2); wide = math.sin(u * math.pi) * 1.9
                for o in (-wide, 0, wide):
                    X, Y = int(fx + math.cos(ang) * l * u - math.sin(ang) * o), int(fy - up + math.sin(ang) * l * u + math.cos(ang) * o)
                    if 0 <= Y < H and 0 <= X < W: img[Y, X] = cols[k]; a[Y, X] = 1
    return img, a

def woods():
    """Every cell in the order of Woods.CELLS."""
    out = []
    for leafage, snow in (("green", False), ("autumn", False), ("green", True)):
        for i in range(4): out.append(small("oak", leafage, 100 + i, oak, snow))
        for i in range(3): out.append(small("pale", leafage, 200 + i, flat, snow))
        for i in range(2): out.append(small("willow", leafage, 300 + i, willow, snow))
        for i in range(5): out.append(shrub(("oak", "pale", "oak", "pine", "pale")[i], leafage, 400 + i, snow))
        for i in range(6): out.append(grass(leafage, 500 + i, snow))
    for snow in (False, True):
        for i in range(3): out.append(small("cherry", "green", 1000 + i, oak, snow))
        for i in range(3): out.append(small("maple", "green", 1100 + i, flat if i == 1 else oak, snow))
        for i in range(5): out.append(small("pine", "green", 600 + i, pine, snow))
        for i in range(3): out.append(small("bamboo", "green", 700 + i, bamboo, snow))
        for i in range(4): out.append(stone(800 + i, snow, (0.72, 0.9, 1.05, 0.8)[i]))
    for i in range(4): out.append(lotus(900 + i, (0, 1, 2, 1)[i]))
    cols = 12
    sheet = Image.new("RGBA", (112 * cols, 128 * math.ceil(len(out) / cols)))
    for i, (img, a) in enumerate(out):
        sheet.paste(Image.fromarray(np.dstack([np.clip(img, 0, 255), a * 255]).astype(np.uint8), "RGBA"), (i % cols * 112, i // cols * 128))
    sheet.save("art/woods.png", optimize=True)
    return len(out)

if __name__ == "__main__":
    for name in sys.argv[1:] or list(KINDS) + ["wood"]:
        if name == "wood": print(woods()); continue
        canvas(416, 352, (208, 330))
        t = Tree(name); t.grow(); t.petals()
