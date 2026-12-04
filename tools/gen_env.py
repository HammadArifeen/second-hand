"""Generates the four environment backdrops (assets/env/*.png) and scripts/environments.gd.
Run: python tools/gen_env.py"""
import math, os, sys, random
import numpy as np
from PIL import Image, ImageFilter
sys.path.insert(0, os.path.dirname(__file__))
from artlib import Cv, col, mix

ROOT = os.path.join(os.path.dirname(__file__), '..')
OUT = os.path.join(ROOT, 'assets', 'env')
os.makedirs(OUT, exist_ok=True)

W, H = 384, 256
AX0, AY0, AX1, AY1 = 64, 16, 320, 240   # arena
INK = '#07080c'


def new():
    return Cv(W, H, origin=(0, 0), u=4, ss=2)


def box(c, x, y, w, h, r, fill):
    c.rrect(x + w / 2.0, y + h / 2.0, w, h, r, fill)


def drop_shadow(c, x, y, w, h, r=2.0, off=(2.0, 3.0), blur=2.2, alpha=170):
    s = c.blank()
    box(s, x + off[0], y + off[1], w, h, r, col('#000000', alpha))
    s.blur(blur)
    c.comp(s)


def value_noise(shape, cell, rng, lo=0.0, hi=1.0):
    h, w = shape
    small = rng.random((h // cell + 2, w // cell + 2)).astype(np.float32)
    im = Image.fromarray((small * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    return lo + (hi - lo) * np.asarray(im, dtype=np.float32) / 255.0


# ------------------------------------------------------------------ props
def desk(c, x, y, w, h, rng):
    drop_shadow(c, x, y, w, h)
    box(c, x, y, w, h, 1.6, '#4a3424')
    box(c, x + 0.7, y + 0.7, w - 1.4, h - 1.4, 1.2, '#8a6442')
    box(c, x + 0.7, y + 0.7, w - 1.4, (h - 1.4) * 0.5, 1.2, '#96704b')
    for i in range(1, int(w // 9)):
        c.line([(x + i * 9, y + 1.2), (x + i * 9, y + h - 1.2)], 0.25, '#77553a')
    n = max(1, int(w // 26))
    for i in range(n):
        mx = x + (i + 0.5) * w / n
        g = c.blank()
        box(g, mx - 6.5, y + h * 0.42, 13, 7, 2, col('#7fd0ff', 150))
        g.blur(2.0)
        c.comp(g)
        box(c, mx - 6, y + 2.0, 12, 3.2, 0.8, '#15171c')
        box(c, mx - 5.4, y + 2.4, 10.8, 1.2, 0.4, '#8fd6ff')
        box(c, mx - 1.2, y + 4.8, 2.4, 1.6, 0.4, '#23262d')
        box(c, mx - 5, y + h * 0.55, 10, 3.6, 0.6, '#d8dbe2')
        box(c, mx - 4.6, y + h * 0.55 + 0.5, 9.2, 2.6, 0.4, '#aeb3bf')
    px, py = x + w - 9, y + h - 8
    c.rrect(px, py, 6, 8, 0.3, '#f1ead9', rot=0.25)
    c.rrect(px - 1.5, py + 0.5, 6, 8, 0.3, '#ffffff', rot=-0.12)
    c.circ(x + 5.5, y + h - 5, 2.2, '#f1ead9')
    c.circ(x + 5.5, y + h - 5, 1.5, '#4a2c1a')


def copier(c, x, y, w, h):
    drop_shadow(c, x, y, w, h)
    box(c, x, y, w, h, 2.0, '#5b606c')
    box(c, x + 0.8, y + 0.8, w - 1.6, h - 1.6, 1.6, '#c9cdd6')
    box(c, x + 2.5, y + 2.5, w - 5, h * 0.52, 1.2, '#8f95a3')
    box(c, x + 3.2, y + 3.2, w - 6.4, h * 0.52 - 1.4, 0.9, '#a7adba')
    box(c, x + 2.5, y + h * 0.66, w - 5, h * 0.22, 0.8, '#2a2d35')
    c.circ(x + 5, y + h * 0.77, 1.0, '#50e08a')
    c.circ(x + 8.5, y + h * 0.77, 1.0, '#ff8a2a')
    box(c, x + w - 9, y + h * 0.71, 6, 3, 0.5, '#7fd0ff')


def planter(c, x, y, w, h, rng):
    drop_shadow(c, x, y, w, h, r=3)
    box(c, x, y, w, h, 3.0, '#2b2622')
    box(c, x + 1, y + 1, w - 2, h - 2, 2.4, '#b9b2a4')
    box(c, x + 2.6, y + 2.6, w - 5.2, h - 5.2, 1.8, '#3a2a1e')
    cx, cy = x + w / 2.0, y + h / 2.0
    for i in range(16):
        a = i * 2 * math.pi / 16 + rng.uniform(-0.2, 0.2)
        r = rng.uniform(w * 0.2, w * 0.5)
        g = rng.choice(['#2f7a45', '#3b9455', '#58b06a', '#27663a'])
        c.ell(cx + r * 0.6 * math.cos(a), cy + r * 0.6 * math.sin(a), r * 0.75, r * 0.3, g, rot=a)
    c.circ(cx, cy, 2.2, '#6cc47c')


def ac_unit(c, x, y, w, h):
    drop_shadow(c, x, y, w, h, off=(3, 4), blur=3)
    box(c, x, y, w, h, 2.0, '#3d424c')
    box(c, x + 0.9, y + 0.9, w - 1.8, h - 1.8, 1.5, '#8b919e')
    box(c, x + 0.9, y + 0.9, w - 1.8, 2.2, 1.0, '#a9afbb')
    n = 2 if w > h * 1.2 else 1
    for i in range(n):
        fx = x + (i + 0.5) * w / n
        fy = y + h / 2.0 + 0.6
        r = min(w / n, h) * 0.36
        c.circ(fx, fy, r + 1.0, '#3d424c')
        c.circ(fx, fy, r, '#1b1d23')
        for k in range(5):
            a = k * 2 * math.pi / 5 + 0.3
            c.ell(fx + r * 0.5 * math.cos(a), fy + r * 0.5 * math.sin(a), r * 0.5, r * 0.2, '#4a4f5a', rot=a + 0.5)
        c.circ(fx, fy, r * 0.22, '#8b919e')
        for k in range(-2, 3):
            c.line([(fx - r, fy + k * r * 0.4), (fx + r, fy + k * r * 0.4)], 0.2, '#5d6370')


def skylight(c, x, y, w, h):
    drop_shadow(c, x, y, w, h, off=(2, 3))
    box(c, x, y, w, h, 1.5, '#2c3038')
    box(c, x + 1, y + 1, w - 2, h - 2, 1.0, '#9aa0ad')
    nx, ny = 3, 2
    pw, ph = (w - 4.0) / nx, (h - 4.0) / ny
    for i in range(nx):
        for j in range(ny):
            gx, gy = x + 2 + i * pw + 0.6, y + 2 + j * ph + 0.6
            box(c, gx, gy, pw - 1.2, ph - 1.2, 0.5, '#16283c')
            box(c, gx, gy, pw - 1.2, (ph - 1.2) * 0.5, 0.5, '#1f3854')
            c.line([(gx + 1.5, gy + ph - 3), (gx + pw - 3.5, gy + 1.5)], 0.6, col('#bfe6ff', 120))
    g = c.blank()
    box(g, x + 2, y + 2, w - 4, h - 4, 1, col('#ffd28a', 60))
    g.blur(1.5)
    c.comp(g)


def vent(c, x, y, w, h):
    drop_shadow(c, x, y, w, h)
    box(c, x, y, w, h, 1.5, '#2c3038')
    box(c, x + 0.9, y + 0.9, w - 1.8, h - 1.8, 1.0, '#777d8a')
    for k in range(int((h - 5) // 3) + 1):
        yy = y + 3 + k * 3
        c.line([(x + 3, yy), (x + w - 3, yy)], 1.1, '#2c3038')
        c.line([(x + 3, yy - 0.6), (x + w - 3, yy - 0.6)], 0.3, '#a9afbb')


def car(c, x, y, w, h, body, vertical):
    drop_shadow(c, x, y, w, h, r=5, off=(3, 4), blur=3.2, alpha=190)
    L, Wd = (h, w) if vertical else (w, h)
    t = c.blank()
    # draw horizontally centred at (0,0) pointing +x, then paste rotated via coordinate transform
    cx, cy = x + w / 2.0, y + h / 2.0
    rot = -math.pi / 2 if vertical else 0.0

    def R(px, py):
        cs, sn = math.cos(rot), math.sin(rot)
        return (cx + px * cs - py * sn, cy + px * sn + py * cs)

    def rr(px, py, ww, hh, r, fill):
        c.rrect(*R(px, py), ww, hh, r, fill, rot=rot)

    rr(0, 0, L, Wd, 5.5, mix(body, '#000000', 0.55))
    rr(0, 0, L - 1.4, Wd - 1.4, 5.0, body)
    rr(-1, 0, L * 0.5, Wd - 3.0, 4.0, mix(body, '#ffffff', 0.14))
    rr(-L * 0.04, 0, L * 0.50, Wd - 4.6, 3.6, '#101219')
    rr(-L * 0.05, 0, L * 0.30, Wd - 6.4, 2.6, mix(body, '#ffffff', 0.22))
    rr(L * 0.17, 0, L * 0.07, Wd - 6.6, 1.2, '#2c4460')
    rr(-L * 0.25, 0, L * 0.05, Wd - 7.0, 1.0, '#22364d')
    for sy in (-1, 1):
        rr(L / 2 - 1.8, sy * (Wd / 2 - 4.2), 1.6, 4.0, 0.7, '#fff3c4')
        rr(-L / 2 + 1.6, sy * (Wd / 2 - 4.2), 1.3, 4.0, 0.6, '#e0343c')
        rr(L * 0.16, sy * (Wd / 2 + 0.4), 2.4, 1.4, 0.5, mix(body, '#000000', 0.4))
    c.line([R(L * 0.26, -Wd * 0.3), R(L * 0.42, -Wd * 0.3)], 0.5, mix(body, '#ffffff', 0.35))


def pillar(c, x, y, w, h):
    drop_shadow(c, x, y, w, h, r=1, off=(3, 4), blur=3)
    box(c, x, y, w, h, 1.0, '#2a2c33')
    box(c, x + 0.8, y + 0.8, w - 1.6, h - 1.6, 0.6, '#9a9da6')
    box(c, x + 0.8, y + 0.8, w - 1.6, 2.4, 0.6, '#b6b9c2')
    n = int(w // 3)
    for i in range(n + 1):
        px = x + 0.8 + i * 3
        c.poly([(px, y + h - 4.2), (min(px + 1.5, x + w - 0.8), y + h - 4.2), (min(px + 1.5, x + w - 0.8) - 1.2, y + h - 1.0), (px - 1.2 if px - 1.2 > x + 0.8 else x + 0.8, y + h - 1.0)], '#e8b72e')
    c.line([(x + 0.8, y + h - 4.4), (x + w - 0.8, y + h - 4.4)], 0.4, '#17181d')


def speaker(c, x, y, w, h):
    drop_shadow(c, x, y, w, h)
    box(c, x, y, w, h, 2.0, '#08090c')
    box(c, x + 0.8, y + 0.8, w - 1.6, h - 1.6, 1.5, '#1d1f26')
    cx, cy = x + w / 2.0, y + h / 2.0
    r = min(w, h) * 0.36
    c.circ(cx, cy, r + 0.8, '#0c0d11')
    c.circ(cx, cy, r, '#33363f')
    c.circ(cx, cy, r * 0.7, '#22242b')
    c.circ(cx, cy, r * 0.32, '#4a4e5a')
    c.ring(cx, cy, r + 0.8, 0.5, '#ff3fa4')


def dj_booth(c, x, y, w, h):
    drop_shadow(c, x, y, w, h)
    box(c, x, y, w, h, 2.0, '#08090c')
    box(c, x + 0.8, y + 0.8, w - 1.6, h - 1.6, 1.5, '#23252d')
    for sx in (0.2, 0.8):
        cx, cy = x + w * sx, y + h / 2.0
        c.circ(cx, cy, h * 0.36, '#0c0d11')
        c.circ(cx, cy, h * 0.32, '#17181d')
        c.ring(cx, cy, h * 0.22, 0.3, '#33363f')
        c.circ(cx, cy, h * 0.1, '#ff3fa4')
    box(c, x + w * 0.36, y + 2.5, w * 0.28, h - 5, 1.0, '#33363f')
    for i in range(6):
        for j in range(3):
            clr = ['#3df0e0', '#ff3fa4', '#ffd24a'][(i + j) % 3]
            c.circ(x + w * 0.39 + i * (w * 0.22 / 5), y + 5 + j * (h - 10) / 2.0, 0.7, clr)


def bar_counter(c, x, y, w, h, rng):
    drop_shadow(c, x, y, w, h)
    box(c, x, y, w, h, 2.5, '#1a0f0c')
    box(c, x + 0.8, y + 0.8, w - 1.6, h - 1.6, 2.0, '#5a2f22')
    box(c, x + 0.8, y + 0.8, (w - 1.6) * 0.45, h - 1.6, 2.0, '#6d3a2a')
    c.line([(x + w - 2.2, y + 3), (x + w - 2.2, y + h - 3)], 0.6, '#c9a05a')
    for i in range(int(h // 7)):
        by = y + 5 + i * 7 + rng.uniform(-1, 1)
        bx = x + w * 0.35 + rng.uniform(-2, 2)
        clr = rng.choice(['#3df0e0', '#ffd24a', '#50e08a', '#ff8a2a', '#e8ecf5'])
        c.circ(bx, by, 1.7, mix(clr, '#000000', 0.5))
        c.circ(bx, by, 1.2, clr)
        c.circ(bx - 0.3, by - 0.3, 0.4, '#ffffff')


def sofa(c, x, y, w, h):
    drop_shadow(c, x, y, w, h, r=4)
    box(c, x, y, w, h, 4.0, '#2a0e1c')
    box(c, x + 0.8, y + 0.8, w - 1.6, h - 1.6, 3.4, '#7a2350')
    box(c, x + w * 0.45, y + 0.8, w * 0.55 - 0.8, h - 1.6, 3.0, '#5a1a3c')
    n = int(h // 14)
    for i in range(1, n):
        c.line([(x + 2, y + i * h / n), (x + w * 0.45, y + i * h / n)], 0.5, '#4a1632')
    for i in range(n):
        c.circ(x + w * 0.24, y + (i + 0.5) * h / n, 1.0, '#93356a')


# ------------------------------------------------------------------ shared pieces
def walls(c, face, top, edge, thick=6.0):
    o = thick
    c.rect(AX0 - o, AY0 - o, AX1 + o, AY0, face)
    c.rect(AX0 - o, AY1, AX1 + o, AY1 + o, face)
    c.rect(AX0 - o, AY0 - o, AX0, AY1 + o, face)
    c.rect(AX1, AY0 - o, AX1 + o, AY1 + o, face)
    i = thick * 0.3
    c.rect(AX0 - o + i, AY0 - o + i, AX1 + o - i, AY0 - i, top)
    c.rect(AX0 - o + i, AY1 + i, AX1 + o - i, AY1 + o - i, top)
    c.rect(AX0 - o + i, AY0 - o + i, AX0 - i, AY1 + o - i, top)
    c.rect(AX1 + i, AY0 - o + i, AX1 + o - i, AY1 + o - i, top)
    c.line([(AX0, AY0), (AX1, AY0), (AX1, AY1), (AX0, AY1), (AX0, AY0)], 0.7, edge, caps=False)
    c.line([(AX0 - o, AY0 - o), (AX1 + o, AY0 - o), (AX1 + o, AY1 + o), (AX0 - o, AY1 + o), (AX0 - o, AY0 - o)], 0.7, INK, caps=False)


def finish(c, name, lights, ambient, tint, rng, margin=0.42, grain=0.035):
    """Apply inner wall shadow, light pools, vignette and grain; save at 4x."""
    im = c.out().convert('RGB')
    a = np.asarray(im, dtype=np.float32) / 255.0
    hh, ww = a.shape[:2]
    yy, xx = np.mgrid[0:hh, 0:ww].astype(np.float32)
    ux, uy = xx / 4.0, yy / 4.0
    inside = ((ux > AX0) & (ux < AX1) & (uy > AY0) & (uy < AY1)).astype(np.float32)
    # ambient occlusion along the inside of the walls
    d = np.minimum(np.minimum(ux - AX0, AX1 - ux), np.minimum(uy - AY0, AY1 - uy))
    ao = 1.0 - 0.45 * np.exp(-np.clip(d, 0, None) / 5.0)
    light = np.full((hh, ww), ambient, dtype=np.float32)
    colr = np.zeros((hh, ww, 3), dtype=np.float32)
    for (lx, ly, rad, inten, lc) in lights:
        g = np.exp(-((ux - lx) ** 2 + (uy - ly) ** 2) / (2.0 * rad * rad))
        light += inten * g
        lc = np.array(col(lc)[:3], dtype=np.float32) / 255.0
        colr += (inten * g)[..., None] * lc[None, None, :] * 0.12
    cx, cy = (AX0 + AX1) / 2.0, (AY0 + AY1) / 2.0
    vig = 1.0 - 0.28 * np.clip((((ux - cx) / 150.0) ** 2 + ((uy - cy) / 130.0) ** 2), 0, 1.4)
    shade = np.where(inside > 0, light * ao * vig, margin + 0.25 * (light - ambient))
    t = np.array(col(tint)[:3], dtype=np.float32) / 255.0
    a = a * shade[..., None] * (0.55 + 0.45 * t[None, None, :] * 1.6) + colr * inside[..., None]
    n = (rng.random((hh, ww)).astype(np.float32) - 0.5) * 2 * grain
    a = np.clip(a + n[..., None], 0, 1)
    Image.fromarray((a * 255).astype(np.uint8)).save(os.path.join(OUT, name + '.png'))


def mottle(c, rect, rng, strength=0.12, cell=24):
    """Multiply the region by smooth noise to break up flat fills."""
    x0, y0, x1, y1 = [int(v * c.k) for v in rect]
    region = np.asarray(c.im.crop((x0, y0, x1, y1)), dtype=np.float32)
    n = value_noise(region.shape[:2], cell, rng, 1.0 - strength, 1.0 + strength)
    n2 = value_noise(region.shape[:2], max(2, cell // 6), rng, 1.0 - strength * 0.5, 1.0 + strength * 0.5)
    region[..., :3] = np.clip(region[..., :3] * (n * n2)[..., None], 0, 255)
    c.im.paste(Image.fromarray(region.astype(np.uint8)), (x0, y0))
    from PIL import ImageDraw
    c.d = ImageDraw.Draw(c.im)


# ------------------------------------------------------------------ environments
def office(rng, R):
    c = new()
    c.rect(0, 0, W, H, '#12141b')
    for i in range(0, W, 16):
        for j in range(0, H, 16):
            if (i // 16 + j // 16) % 2 == 0:
                c.rect(i, j, i + 16, j + 16, '#14171f')
    for i in range(16):
        for j in range(14):
            base = '#3a4458' if (i + j) % 2 == 0 else '#354054'
            c.rect(AX0 + i * 16, AY0 + j * 16, AX0 + i * 16 + 16, AY0 + j * 16 + 16, mix(base, '#000000', R.uniform(0, 0.07)))
            c.line([(AX0 + i * 16, AY0 + j * 16), (AX0 + i * 16 + 16, AY0 + j * 16)], 0.15, '#2a3242')
            c.line([(AX0 + i * 16, AY0 + j * 16), (AX0 + i * 16, AY0 + j * 16 + 16)], 0.15, '#2a3242')
    box(c, 150, 92, 84, 72, 3, '#5a3340')
    box(c, 152.5, 94.5, 79, 67, 2, '#6b3d4b')
    box(c, 157, 99, 70, 58, 1.5, '#5f3643')
    c.ring(192, 128, 16, 0.8, '#7b4a58')
    c.ring(192, 128, 22, 0.4, '#7b4a58')
    mottle(c, (AX0, AY0, AX1, AY1), rng, 0.10, 40)
    walls(c, '#3b3f4a', '#d9d4c6', '#1b1d24')
    for x0 in (84, 150, 216, 268):
        w = 46 if x0 != 268 else 36
        box(c, x0, AY0 - 4.6, w, 3.2, 0.6, '#17304a')
        box(c, x0 + 0.5, AY0 - 4.2, w - 1, 1.2, 0.4, '#7fd0ff')
    cover = [(92, 58, 58, 24), (250, 50, 26, 32), (226, 152, 58, 24), (108, 164, 22, 22)]
    desk(c, *cover[0], R)
    copier(c, *cover[1])
    desk(c, *cover[2], R)
    planter(c, *cover[3], R)
    lights = [(128, 72, 46, 0.55, '#fff0d0'), (256, 72, 46, 0.55, '#fff0d0'), (128, 184, 46, 0.5, '#fff0d0'), (256, 184, 46, 0.5, '#fff0d0'), (192, 128, 60, 0.35, '#cfe0ff')]
    finish(c, 'office', lights, 0.52, '#a8b8e0', rng)
    return cover


def rooftop(rng, R):
    c = new()
    c.rect(0, 0, W, H, '#070a14')
    # city far below
    for k in range(260):
        x, y = R.uniform(0, W), R.uniform(0, H)
        if AX0 - 8 < x < AX1 + 8 and AY0 - 8 < y < AY1 + 8:
            continue
        bw, bh = R.choice([(2.2, 1.2), (1.2, 2.2), (1.4, 1.4)])
        clr = R.choice(['#ffd27a', '#ffb347', '#9fd8ff', '#ffe9b0', '#ffd27a'])
        c.rect(x, y, x + bw, y + bh, mix(clr, '#070a14', R.uniform(0.2, 0.7)))
    for x in (20, 44, 340, 366):
        c.line([(x, 0), (x, H)], 0.6, '#141a2c')
    for y in (60, 150, 222):
        c.line([(0, y), (58, y)], 0.6, '#141a2c')
        c.line([(326, y), (W, y)], 0.6, '#141a2c')
    c.rect(AX0, AY0, AX1, AY1, '#4a4e58')
    for i in range(8):
        for j in range(7):
            c.rect(AX0 + i * 32, AY0 + j * 32, AX0 + i * 32 + 32, AY0 + j * 32 + 32, mix('#4a4e58', '#000000', R.uniform(0, 0.10)))
    for i in range(1, 8):
        c.line([(AX0 + i * 32, AY0), (AX0 + i * 32, AY1)], 0.5, '#31343c')
    for j in range(1, 7):
        c.line([(AX0, AY0 + j * 32), (AX1, AY0 + j * 32)], 0.5, '#31343c')
    # helipad
    c.ring(192, 128, 54, 3.2, '#d9a92c')
    c.ring(192, 128, 46, 0.8, '#d9a92c')
    for sx in (-14, 14):
        c.line([(192 + sx, 106), (192 + sx, 150)], 5.0, '#e6e2d6', caps=False)
    c.line([(178, 128), (206, 128)], 5.0, '#e6e2d6', caps=False)
    for k in range(60):
        x, y = R.uniform(AX0 + 4, AX1 - 4), R.uniform(AY0 + 4, AY1 - 4)
        c.circ(x, y, R.uniform(0.3, 0.9), mix('#4a4e58', R.choice(['#000000', '#ffffff']), R.uniform(0.1, 0.3)))
    p = c.blank()
    for (px, py, rx, ry) in ((120, 204, 22, 9), (268, 110, 16, 8), (160, 44, 14, 6)):
        p.ell(px, py, rx, ry, col('#101622', 150), rot=R.uniform(-0.3, 0.3))
        p.ell(px - 2, py - 1, rx * 0.5, ry * 0.3, col('#9fc0ff', 40))
    p.blur(0.8)
    c.comp(p)
    mottle(c, (AX0, AY0, AX1, AY1), rng, 0.16, 28)
    walls(c, '#2a2d35', '#8d93a0', '#16181d')
    for x in range(AX0, AX1, 24):
        c.circ(x + 12, AY0 - 3, 0.7, '#3d414b')
        c.circ(x + 12, AY1 + 3, 0.7, '#3d414b')
    cover = [(92, 52, 44, 30), (248, 166, 44, 30), (238, 50, 48, 32), (100, 170, 24, 26)]
    ac_unit(c, *cover[0])
    ac_unit(c, *cover[1])
    skylight(c, *cover[2])
    vent(c, *cover[3])
    lights = [(192, 128, 80, 0.5, '#bcd0ff'), (262, 66, 34, 0.5, '#ffd28a'), (84, 228, 40, 0.3, '#ff7a6a'), (300, 28, 40, 0.3, '#ff7a6a')]
    finish(c, 'rooftop', lights, 0.5, '#9fb4e6', rng)
    return cover


def garage(rng, R):
    c = new()
    c.rect(0, 0, W, H, '#0e0f13')
    c.rect(AX0, AY0, AX1, AY1, '#3b3d44')
    for k in range(900):
        x, y = R.uniform(AX0, AX1), R.uniform(AY0, AY1)
        c.circ(x, y, R.uniform(0.2, 0.5), mix('#3b3d44', R.choice(['#000000', '#ffffff']), R.uniform(0.05, 0.22)))
    # bays along top and bottom
    line_c = '#c9ccd4'
    for i in range(9):
        x = AX0 + 8 + i * 30
        c.line([(x, AY0 + 2), (x, AY0 + 46)], 1.0, line_c, caps=False)
        c.line([(x, AY1 - 46), (x, AY1 - 2)], 1.0, line_c, caps=False)
    for i, n in enumerate(('14', '15', '16')):
        pass
    # centre lane arrows
    for ax in (104, 280):
        c.line([(ax - 12, 128), (ax + 8, 128)], 2.2, '#d9a92c', caps=False)
        c.poly([(ax + 6, 122), (ax + 16, 128), (ax + 6, 134)], '#d9a92c')
    c.line([(AX0 + 4, 104), (AX1 - 4, 104)], 0.6, col('#d9a92c', 255))
    c.line([(AX0 + 4, 152), (AX1 - 4, 152)], 0.6, col('#d9a92c', 255))
    st = c.blank()
    for k in range(9):
        x, y = R.uniform(AX0 + 16, AX1 - 16), R.uniform(AY0 + 12, AY1 - 12)
        st.ell(x, y, R.uniform(3, 9), R.uniform(2, 6), col('#0c0d10', R.randint(70, 150)), rot=R.uniform(0, 3))
    st.blur(1.0)
    c.comp(st)
    mottle(c, (AX0, AY0, AX1, AY1), rng, 0.22, 30)
    walls(c, '#2a2c33', '#8a8d96', '#15161a')
    for x in range(AX0 - 6, AX1 + 6, 8):
        for yb in (AY0 - 4.2, AY1 + 1.8):
            c.poly([(x, yb), (x + 4, yb), (x + 6.4, yb + 2.4), (x + 2.4, yb + 2.4)], '#e8b72e')
    cover = [(98, 22, 28, 54), (220, 174, 58, 28), (144, 96, 16, 16), (224, 96, 16, 16), (262, 26, 28, 52)]
    car(c, *cover[0], '#2f5fa8', True)
    car(c, *cover[1], '#b5b8c0', False)
    pillar(c, *cover[2])
    pillar(c, *cover[3])
    car(c, *cover[4], '#8c2530', True)
    lights = [(128, 128, 60, 0.6, '#fff2c8'), (256, 128, 60, 0.6, '#fff2c8'), (192, 40, 50, 0.3, '#d0ffe0'), (192, 216, 50, 0.3, '#d0ffe0')]
    finish(c, 'garage', lights, 0.42, '#c8cbb8', rng, grain=0.045)
    return cover


def club(rng, R):
    c = new()
    c.rect(0, 0, W, H, '#0d0812')
    c.rect(AX0, AY0, AX1, AY1, '#1b1420')
    for i in range(32):
        c.line([(AX0 + i * 8, AY0), (AX0 + i * 8, AY1)], 0.2, '#241a2a')
    # dance floor
    fx0, fy0, n = 112, 64, 10
    glow = c.blank()
    for i in range(n):
        for j in range(n - 2):
            x, y = fx0 + i * 16, fy0 + j * 16
            base = R.choice(['#3a1d4a', '#2a1c4e', '#4a1c44', '#1f2552', '#2c1638'])
            lit = R.random() < 0.26
            clr = mix(base, R.choice(['#ff3fa4', '#8a5cff', '#5a6cff']), 0.26) if lit else base
            box(c, x + 0.5, y + 0.5, 15, 15, 1.0, mix(clr, '#000000', 0.25))
            box(c, x + 1.3, y + 1.3, 13.4, 13.4, 0.8, clr)
            box(c, x + 2.2, y + 2.2, 11.6, 5.0, 0.6, mix(clr, '#ffffff', 0.07))
            if lit:
                box(glow, x - 1, y - 1, 18, 18, 2, col(clr, 70))
    glow.blur(2.5)
    c.comp(glow)
    mottle(c, (AX0, AY0, AX1, AY1), rng, 0.08, 36)
    walls(c, '#17101c', '#35243c', '#0a070d')
    c.line([(AX0 - 1.6, AY0 - 1.6), (AX1 + 1.6, AY0 - 1.6), (AX1 + 1.6, AY1 + 1.6), (AX0 - 1.6, AY1 + 1.6), (AX0 - 1.6, AY0 - 1.6)], 0.8, '#ff3fa4', caps=False)
    cover = [(160, 24, 64, 24), (96, 28, 24, 24), (264, 28, 24, 24), (74, 122, 24, 70), (286, 122, 24, 66)]
    dj_booth(c, *cover[0])
    speaker(c, *cover[1])
    speaker(c, *cover[2])
    bar_counter(c, *cover[3], R)
    sofa(c, *cover[4])
    lights = [(150, 100, 44, 0.55, '#ff3fa4'), (240, 150, 44, 0.55, '#3df0e0'), (192, 128, 70, 0.4, '#b08aff'), (192, 36, 40, 0.35, '#ffd24a'), (120, 200, 36, 0.3, '#8a5cff'), (270, 80, 36, 0.3, '#ff3fa4')]
    finish(c, 'club', lights, 0.5, '#c8a8e8', rng)
    return cover


ENVS = (('office', 'THE OFFICE', office, '#7fd0ff'),
        ('rooftop', 'THE ROOFTOP', rooftop, '#ffd27a'),
        ('garage', 'THE GARAGE', garage, '#e8b72e'),
        ('club', 'THE CLUB', club, '#ff3fa4'))


def main():
    lines = ['extends Node', '', '# Generated by tools/gen_env.py - cover rectangles are in world units.', 'const LIST = [']
    for i, (key, title, fn, accent) in enumerate(ENVS):
        rng = np.random.default_rng(100 + i)
        R = random.Random(200 + i)
        cover = fn(rng, R)
        rects = ', '.join('Rect2(%d, %d, %d, %d)' % r for r in cover)
        lines.append('\t{"key": "%s", "title": "%s", "texture": "res://assets/env/%s.png", "accent": Color("%s"), "cover": [%s]},' % (key, title, key, accent.lstrip('#'), rects))
        print('done', key)
    lines.append(']')
    lines.append('')
    open(os.path.join(ROOT, 'scripts', 'environments.gd'), 'w', newline='\n').write('\n'.join(lines))
    ims = [Image.open(os.path.join(OUT, k[0] + '.png')).resize((768, 512), Image.LANCZOS) for k in ENVS]
    sheet = Image.new('RGB', (1536, 1024))
    for i, im in enumerate(ims):
        sheet.paste(im, ((i % 2) * 768, (i // 2) * 512))
    sheet.save(os.path.join(os.path.dirname(__file__), 'sheet_env.png'))


if __name__ == '__main__':
    main()
