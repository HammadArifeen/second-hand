"""Tiny supersampled vector drawing helper for generating game art with PIL.

Coordinates are in game units, origin at canvas centre, +x right, +y down.
U  = output pixels per game unit.  SS = supersampling factor.
"""
import math
from PIL import Image, ImageDraw, ImageFilter, ImageChops

U = 4
SS = 4


def col(c, a=255):
    if isinstance(c, tuple):
        return c if len(c) == 4 else (c[0], c[1], c[2], a)
    c = c.lstrip('#')
    return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16), a)


def mix(a, b, t):
    a, b = col(a), col(b)
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(4))


class Cv:
    def __init__(self, w, h, origin=None, u=U, ss=SS):
        self.w, self.h = w, h
        self.u, self.ss = u, ss
        self.k = u * ss
        self.ox, self.oy = origin if origin else (w / 2.0, h / 2.0)
        self.im = Image.new('RGBA', (int(w * self.k), int(h * self.k)), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    # -- helpers
    def P(self, x, y):
        return ((x + self.ox) * self.k, (y + self.oy) * self.k)

    def blank(self):
        return Cv(self.w, self.h, (self.ox, self.oy), self.u, self.ss)

    def comp(self, other, alpha=1.0):
        im = other.im if isinstance(other, Cv) else other
        if alpha < 1.0:
            a = im.split()[3].point(lambda v: int(v * alpha))
            im = im.copy()
            im.putalpha(a)
        self.im = Image.alpha_composite(self.im, im)
        self.d = ImageDraw.Draw(self.im)

    def under(self, other):
        im = other.im if isinstance(other, Cv) else other
        self.im = Image.alpha_composite(im, self.im)
        self.d = ImageDraw.Draw(self.im)

    # -- primitives
    def poly(self, pts, fill):
        self.d.polygon([self.P(x, y) for x, y in pts], fill=col(fill))

    def ell(self, cx, cy, rx, ry, fill, rot=0.0, n=72):
        c, s = math.cos(rot), math.sin(rot)
        pts = []
        for i in range(n):
            a = 2 * math.pi * i / n
            x, y = rx * math.cos(a), ry * math.sin(a)
            pts.append((cx + x * c - y * s, cy + x * s + y * c))
        self.poly(pts, fill)

    def circ(self, cx, cy, r, fill):
        self.ell(cx, cy, r, r, fill)

    def ring(self, cx, cy, r, width, fill, a0=0.0, a1=2 * math.pi, n=96):
        pts = []
        for i in range(n + 1):
            a = a0 + (a1 - a0) * i / n
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
        closed = abs((a1 - a0) - 2 * math.pi) < 1e-6
        self.line(pts, width, fill, caps=not closed)

    def rrect(self, cx, cy, w, h, r, fill, rot=0.0):
        r = min(r, w / 2.0, h / 2.0)
        pts = []
        for (sx, sy, a0) in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)):
            ccx, ccy = sx * (w / 2.0 - r), sy * (h / 2.0 - r)
            for i in range(9):
                a = math.radians(a0 + 90 * i / 8.0)
                pts.append((ccx + r * math.cos(a), ccy + r * math.sin(a)))
        c, s = math.cos(rot), math.sin(rot)
        self.poly([(cx + x * c - y * s, cy + x * s + y * c) for x, y in pts], fill)

    def rect(self, x0, y0, x1, y1, fill):
        self.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], fill)

    def line(self, pts, width, fill, caps=True):
        f = col(fill)
        pp = [self.P(x, y) for x, y in pts]
        wpx = max(1, int(round(width * self.k)))
        self.d.line(pp, fill=f, width=wpx, joint='curve')
        r = wpx / 2.0
        ends = pp if caps else pp[1:-1]
        for (x, y) in ends:
            self.d.ellipse([x - r, y - r, x + r, y + r], fill=f)

    # -- effects
    def outline(self, width, color):
        """Add an outline of `width` units around everything drawn so far."""
        px = max(1, int(round(width * self.k)))
        a = self.im.split()[3]
        big = a.filter(ImageFilter.MaxFilter(px * 2 + 1))
        big = big.filter(ImageFilter.GaussianBlur(self.ss * 0.4))
        o = Image.new('RGBA', self.im.size, col(color))
        o.putalpha(big)
        self.im = Image.alpha_composite(o, self.im)
        self.d = ImageDraw.Draw(self.im)

    def glow(self, radius, color, strength=1.0):
        """Put a blurred, tinted copy of the alpha underneath."""
        a = self.im.split()[3].filter(ImageFilter.GaussianBlur(radius * self.k))
        a = a.point(lambda v: min(255, int(v * strength)))
        g = Image.new('RGBA', self.im.size, col(color))
        g.putalpha(a)
        self.im = Image.alpha_composite(g, self.im)
        self.d = ImageDraw.Draw(self.im)

    def blur(self, radius):
        self.im = self.im.filter(ImageFilter.GaussianBlur(radius * self.k))
        self.d = ImageDraw.Draw(self.im)

    def out(self):
        return self.im.resize((int(self.w * self.u), int(self.h * self.u)), Image.LANCZOS)

    def save(self, path):
        self.out().save(path)
