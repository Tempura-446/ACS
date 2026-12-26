"""A small painter for things, after the look of Chinese role-playing games of the nineties: every part is a flat shape
raised into a relief, lit from the upper left, sunk into deep shade, outlined in one dark pixel, and then brought down to
a small grid and few colours with a dither. Units are the game's own: 112 across, (0, 0) in the middle, y down."""
import math
import numpy as np
from PIL import Image

INK = (0x24, 0x12, 0x10)
LIGHT = np.array([-0.52, -0.66, 0.62]) / np.linalg.norm([-0.52, -0.66, 0.62])
NIGHT = np.array([0.20, 0.12, 0.34])


def rgb(c):
    if isinstance(c, str):
        return np.array([int(c[i:i + 2], 16) / 255 for i in (0, 2, 4)])
    c = np.array(c, float)
    return c / 255 if c.max() > 1 else c


def mix(a, b, t):
    return rgb(a) * (1 - t) + rgb(b) * t


def light(c, t):
    return mix(c, (1.0, 1.0, 1.0), t)


def dark(c, t):
    return mix(c, (0.0, 0.0, 0.0), t)


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def curve(p, closed=True, n=7):
    """A smooth line through the points."""
    p = [np.array(q, float) for q in p]
    m = len(p)
    out = []
    for i in range(m if closed else m - 1):
        a, b, c, d = (p[(i + k) % m] if closed else p[min(max(i + k, 0), m - 1)] for k in (-1, 0, 1, 2))
        for j in range(n):
            t = j / n
            out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    if not closed:
        out.append(p[-1])
    return [tuple(q) for q in out]


def turn(p, deg, at=(0, 0)):
    a = math.radians(deg)
    return [(at[0] + x * math.cos(a) - y * math.sin(a), at[1] + x * math.sin(a) + y * math.cos(a)) for x, y in p]


def flip(p):
    return [(-x, y) for x, y in p][::-1]


class Pic:
    def __init__(self, px, seed=1, room=56.0):
        self.px = px
        self.n = n = px * 4
        self.u = 2 * room / n  # units in one fine pixel
        axis = (np.arange(n) + 0.5) * self.u - room
        self.X, self.Y = np.meshgrid(axis, axis)
        self.x, self.y = self.X, self.Y
        self.c = np.zeros((n, n, 3))
        self.a = np.zeros((n, n))
        self.rng = np.random.default_rng(seed)
        self.wash = self.noise(9, 3)
        self.hair = self.noise(3, 2, (0.35, 2.2))
        self.hand = self.noise(7, 1)

    # --- where things are ---

    def move(self, deg=0.0, at=(0, 0), k=1.0):
        """Everything after this is drawn turned, moved and scaled."""
        a = math.radians(deg)
        x, y = self.X - at[0], self.Y - at[1]
        self.x, self.y = (x * math.cos(a) + y * math.sin(a)) / k, (-x * math.sin(a) + y * math.cos(a)) / k
        self.k = k
        self.spin = a
        return self

    k = 1.0
    spin = 0.0

    def noise(self, size, octaves=1, squash=(1, 1)):
        out = np.zeros((self.n, self.n))
        for o in range(octaves):
            s = size / 2 ** o
            m = int(112 / s) + 4
            grid = self.rng.random((int(m * squash[1]) + 3, int(m * squash[0]) + 3))
            img = Image.fromarray((grid * 255).astype("uint8")).resize((self.n, self.n), Image.BICUBIC)
            out += (np.asarray(img, float) / 255 - 0.5) / 2 ** o
        return out

    # --- shapes: how far inside (negative) or outside ---

    def circle(self, c, r):
        return np.hypot(self.x - c[0], self.y - c[1]) - r

    def oval(self, c, r):
        x, y = (self.x - c[0]) / r[0], (self.y - c[1]) / r[1]
        k0 = np.hypot(x, y)
        k1 = np.hypot(x / r[0], y / r[1]) + 1e-9
        return k0 * (k0 - 1) / k1

    def box(self, c, h, r=0.0):
        x, y = np.abs(self.x - c[0]) - h[0] + r, np.abs(self.y - c[1]) - h[1] + r
        return np.hypot(np.maximum(x, 0), np.maximum(y, 0)) + np.minimum(np.maximum(x, y), 0) - r

    def poly(self, p, r=0.0):
        p = [np.array(q, float) for q in p]
        best = np.full(self.x.shape, 1e9)
        sign = np.ones(self.x.shape)
        for i in range(len(p)):
            a, b = p[i], p[i - 1]
            e = b - a
            L = e @ e
            if L < 1e-9:
                continue
            wx, wy = self.x - a[0], self.y - a[1]
            t = np.clip((wx * e[0] + wy * e[1]) / L, 0, 1)
            best = np.minimum(best, (wx - e[0] * t) ** 2 + (wy - e[1] * t) ** 2)
            c1, c2, c3 = self.y >= a[1], self.y < b[1], e[0] * wy > e[1] * wx
            sign = np.where((c1 & c2 & c3) | (~c1 & ~c2 & ~c3), -sign, sign)
        return sign * np.sqrt(best) - r

    def blob(self, p, r=0.0):
        return self.poly(curve(p), r)

    def line(self, p, w, w2=None, smooth=True):
        """A stroke that is w wide at its start and w2 at its end."""
        if smooth and len(p) > 2:
            p = curve(p, False)
        w2 = w if w2 is None else w2
        best = np.full(self.x.shape, 1e9)
        m = len(p) - 1
        for i in range(m):
            a, b = np.array(p[i], float), np.array(p[i + 1], float)
            e = b - a
            L = max(e @ e, 1e-9)
            wx, wy = self.x - a[0], self.y - a[1]
            t = np.clip((wx * e[0] + wy * e[1]) / L, 0, 1)
            best = np.minimum(best, np.hypot(wx - e[0] * t, wy - e[1] * t) - (w + (w2 - w) * (i + t) / m) / 2)
        return best

    def ring(self, c, r, w):
        return np.abs(np.hypot(self.x - c[0], self.y - c[1]) - r) - w / 2

    # --- paint ---

    def _lay(self, col, cover):
        a = self.a + cover * (1 - self.a)
        self.c = np.where(a[..., None] > 1e-6, (self.c * (self.a * (1 - cover))[..., None] + col * cover[..., None]) / np.maximum(a, 1e-6)[..., None], self.c)
        self.a = a

    def part(self, d, col, kind="matte", bevel=5.0, ink=1.5, rough=0.0, bump=None, drop=2.6, grade=None, alpha=1.0, tint=None):
        """One solid part. d: its shape. bevel: how far in from the edge it goes on rising. bump: extra height.
        grade: a colour it turns into towards the bottom. tint: a picture of colours in place of col."""
        k = self.k
        d = d * k
        cover = np.clip(0.5 - d / self.u / 1.4, 0, 1)
        if drop and self.a.any():
            far = np.roll(d, (int(drop / self.u), int(drop * 0.7 / self.u)), (0, 1))
            self.c *= (1 - 0.42 * step(3.2, -1.5, far) * (1 - cover))[..., None]
        if ink:
            w = min(ink * 0.72, 1.35) * (1.0 + 0.4 * self.hand)
            edge = np.clip(0.5 - (d - w) / self.u / 1.4, 0, 1) * alpha ** 0.5
            self._lay(rgb(INK) * 0.75 + rgb(col) * 0.1, edge)
        bevel *= k
        t = np.clip(-d / bevel, 0, 1)
        h = bevel * np.sqrt(np.maximum(1 - (1 - t) ** 2, 0))
        if bump is not None:
            h = h + bump * k
        if rough:
            h = h + rough * (self.wash * 2.2 + self.hair)
        gy, gx = np.gradient(h, self.u)
        nz = 1 / np.sqrt(1 + gx * gx + gy * gy)
        nx, ny = -gx * nz, -gy * nz
        base = np.broadcast_to(rgb(col), self.c.shape) if tint is None else tint
        if grade is not None:
            inside = d < 0
            if inside.any():
                yy = self.Y
                lo, hi = yy[inside].min(), yy[inside].max()
                g = np.clip((yy - lo) / max(hi - lo, 1e-6), 0, 1)[..., None]
                base = base * (1 - g) + rgb(grade) * g
        lit = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
        v = lit * 0.86 + 0.13 + self.wash * 0.16
        shade = base * (0.22 + 0.12 * nz)[..., None] + NIGHT * 0.09
        glow = base + (1 - base) * 0.34 * np.array([1.0, 0.93, 0.74])
        lo, hi = step(0.12, 0.74, v)[..., None], step(0.70, 1.02, v)[..., None]
        out = shade * (1 - lo) + base * lo
        out = out * (1 - hi) + glow * hi
        # Light that comes back from below on the right.
        back = np.clip(nx * 0.66 + ny * 0.62 - 0.45, 0, 1)[..., None]
        half = np.clip(nx * -0.33 + ny * -0.42 + nz * 0.85, 0, 1)
        if kind == "metal":
            m = nx * -0.45 + ny * -0.8
            band = 0.5 + 0.5 * np.sin(m * 5.2 + 0.5 + self.wash * 0.7)
            out = out * (0.66 + 0.46 * band)[..., None] + (half ** 30 * 0.5)[..., None] + back * 0.16 * light(col, 0.3)
        elif kind in ("jade", "glass"):
            deep = step(0, 1, t)[..., None]
            out = out * 0.72 + base * 0.40 * deep + light(col, 0.4) * back * 0.4
            out = out + (half ** 70 * 0.6)[..., None] + (half ** 9 * 0.06)[..., None]
        elif kind == "lacquer":
            out = out + (half ** 50 * 0.35)[..., None] + back * 0.10 * light(col, 0.4)
        elif kind == "cloth":
            out = out * (1 + self.hair * 0.12)[..., None] + back * 0.10
        elif kind == "glow":
            out = base * 0.85 + light(col, 0.75) * step(0.2, 1, t)[..., None] * 0.6
        else:
            out = out * (1 + self.hair * 0.10 + self.wash * 0.08)[..., None] + back * 0.10 * base
        self._lay(np.clip(out, 0, 1), cover * alpha)
        return d

    def mark(self, d, col, alpha=1.0, inside=None, soft=0.0):
        """Flat paint on top: a line, a pattern, a gleam. inside: only where that shape is."""
        d = d * self.k
        cover = np.clip(0.5 - d / self.u / 1.4, 0, 1) if not soft else step(soft, -soft, d)
        if inside is not None:
            cover = cover * np.clip(0.5 - inside / self.u / 1.4, 0, 1)
        self._lay(np.broadcast_to(rgb(col), self.c.shape), cover * alpha)

    def shine(self, c, r, a=0.85):
        a *= 0.62
        r = (r[0] * 0.72, r[1] * 0.72)
        self.mark(self.oval(c, r), (1.0, 1.0, 1.0), a, soft=min(r) * 0.5)

    def aura(self, c, r, col, a=0.5):
        """Soft light behind what comes after. Only where there is something for it to fall on."""
        if not self.a.any():
            return
        d = np.hypot((self.x - c[0]) / r[0], (self.y - c[1]) / r[1])
        self._lay(np.broadcast_to(rgb(col), self.c.shape), a * np.clip(1 - d, 0, 1) ** 1.6)

    def sparks(self, n, col, near=26, far=50, size=1.3):
        self.move()
        for i in range(n):
            a = i * 2.4 + 0.4
            r = near + (far - near) * ((i * 7) % n) / max(n - 1, 1)
            c = (math.cos(a) * r, math.sin(a) * r)
            self.mark(self.circle(c, 3.4), col, 0.22, soft=3)
            self.mark(self.circle(c, size * (0.7 + (i % 3) * 0.25)), light(col, 0.7), 0.95)

    def save(self, path, times=2, solid=True):
        """Down to the small grid: a hard edge, few colours, a dither, and every pixel times x times large."""
        n = self.px
        a = self.a.reshape(n, 4, n, 4).mean((1, 3))
        c = (self.c * self.a[..., None]).reshape(n, 4, n, 4, 3).mean((1, 3)) / np.maximum(a, 1e-6)[..., None]
        near = sum(np.roll(c, s, (0, 1)) for s in ((0, 1), (0, -1), (1, 0), (-1, 0))) / 4
        inside = a > 0.98
        for s in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            inside = inside & (np.roll(a, s, (0, 1)) > 0.98)
        c = np.where(inside[..., None], c + (c - near) * 0.55, c)
        # Pigment, not light: a little less colour, a little warmer.
        grey = c.mean(-1, keepdims=True)
        c = (grey + (c - grey) * 0.94) * np.array([1.02, 0.985, 0.93])
        grid = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 - 0.47
        d = np.tile(grid, (n // 4 + 1, n // 4 + 1))[:n, :n, None]
        levels = 21
        c = np.round(np.clip(c, 0, 1) * levels + d * 0.85) / levels
        a = (a > 0.5) * 1.0 if solid else a
        out = (np.dstack([np.clip(c, 0, 1), a]) * 255 + 0.5).astype("uint8")
        out[a == 0] = 0
        img = Image.fromarray(out, "RGBA").resize((n * times, n * times), Image.NEAREST)
        few = img.quantize(256, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE) if not solid else img
        few.save(path, optimize=True)
        return img
