"""Flat, bold environment backdrops (assets/env/*.png). Cover rects match scripts/environments.gd.
Run: python tools/gen_env_flat.py"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from artlib import Cv, mix
import env_extra as X

OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'env')
INK = '#14121f'
AX0, AY0, AX1, AY1 = 64, 16, 320, 240


def dark(c, t=0.25):
    return mix(c, '#000000', t)


def lite(c, t=0.25):
    return mix(c, '#ffffff', t)


class Env:
    def __init__(self, floor, wall, margin=None):
        self.floor = floor
        self.c = c = Cv(384, 256, origin=(0, 0), ss=2)
        c.rect(0, 0, 384, 256, dark(floor, 0.55))
        # chunky diagonal bands in the margins
        band = dark(floor, 0.62)
        for i in range(-6, 12):
            x = i * 48
            c.poly([(x, 256), (x + 20, 256), (x + 148, 0), (x + 128, 0)], band)
        if margin:
            margin(c, floor)
        c.rrect(192, 126, 266, 242, 4, INK)
        c.rect(AX0 - 1, 7, AX1 + 1, 16, wall)
        c.rect(AX0 - 1, 7, AX1 + 1, 9.5, lite(wall, 0.3))
        c.rect(AX0, AY0, AX1, AY1, floor)
        c.rect(AX0, AY0, AX1, AY0 + 3, dark(floor, 0.3))

    def shade(self):
        return dark(self.floor, 0.32)

    def block(self, r, top, depth=5.0, rad=2.0, shine=True):
        c = self.c
        x, y, w, h = r
        cx, cy = x + w / 2.0, y + h / 2.0
        c.rrect(cx + 3, cy + 3.5, w, h, rad, self.shade())
        c.rrect(cx, cy, w + 1.8, h + 1.8, rad + 0.9, INK)
        c.rrect(cx, cy, w, h, rad, dark(top, 0.32))
        c.rrect(cx, cy - depth / 2.0, w, h - depth, rad, top)
        if shine:
            c.rrect(cx, y + 1.7, w - 5, 1.2, 0.6, lite(top, 0.35))

    def save(self, name):
        self.c.save(os.path.join(OUT, name + '.png'))


def office():
    e = Env('#4d5d9c', '#e9dfc6', X.margin_office)
    c = e.c
    line = dark(e.floor, 0.12)
    for x in range(AX0 + 32, AX1, 32):
        c.rect(x - 0.6, AY0, x + 0.6, AY1, line)
    for y in range(AY0 + 32, AY1, 32):
        c.rect(AX0, y - 0.6, AX1, y + 0.6, line)
    c.rrect(192, 128, 96, 62, 4, '#3f4d86')
    c.rrect(192, 128, 88, 54, 3, '#6577c2')
    c.rrect(192, 128, 70, 36, 2, '#5868b0')
    X.decals_office(e)
    for r in ((92, 58, 58, 24), (226, 152, 58, 24)):
        e.block(r, '#d39a58')
        x, y, w, h = r
        c.rrect(x + 16, y + 8, 15, 9.4, 1.4, INK)
        c.rrect(x + 16, y + 8, 12.6, 7, 0.8, '#6fe0f0')
        c.rect(x + 11, y + 6.4, x + 17, y + 7.4, '#d8f8ff')
        c.rrect(x + 40, y + 8.5, 9, 11, 0.8, INK)
        c.rrect(x + 40, y + 8.5, 7.4, 9.4, 0.5, '#f6efdc')
        for i in range(3):
            c.rect(x + 37.5, y + 5.6 + i * 2.4, x + 42.5, y + 6.3 + i * 2.4, '#b9b2a0')
        c.circ(x + 51, y + 13, 2.6, INK)
        c.circ(x + 51, y + 13, 1.8, '#ff5a4a')
    e.block((250, 50, 26, 32), '#9aa2b8', depth=7)
    for i in range(2):
        yy = 56 + i * 9
        c.rrect(263, yy, 20, 6.4, 1, INK)
        c.rrect(263, yy, 18.6, 5, 0.6, '#b9c0d2')
        c.rrect(263, yy, 5, 1.4, 0.6, INK)
    e.block((108, 164, 22, 22), '#d9703f', depth=6, rad=4)
    for (dx, dy, rr, col_) in ((0, -3, 9.4, INK), (0, -3, 8.4, '#3fae62'), (-3, -5, 4.2, '#62cf7d'), (3.4, -1, 3.4, '#2f8f4f')):
        c.circ(119 + dx, 173 + dy, rr, col_)
    e.save('office')


def rooftop():
    e = Env('#3f7a80', '#c8ced8', X.margin_rooftop)
    c = e.c
    line = dark(e.floor, 0.14)
    for x in range(AX0 + 64, AX1, 64):
        c.rect(x - 0.7, AY0, x + 0.7, AY1, line)
    for y in range(AY0 + 56, AY1, 56):
        c.rect(AX0, y - 0.7, AX1, y + 0.7, line)
    c.circ(192, 128, 47, '#356a70')
    c.ring(192, 128, 41, 4.5, '#ffd23f')
    for x in (180, 204):
        c.rrect(x, 128, 6, 40, 1, '#ffd23f')
    c.rrect(192, 128, 24, 6, 1, '#ffd23f')
    X.decals_rooftop(e)
    for r in ((92, 52, 44, 30), (248, 166, 44, 30)):
        e.block(r, '#b4bccd', depth=6)
        x, y, w, h = r
        for fx in (x + 12, x + 32):
            c.circ(fx, y + 12, 8.4, INK)
            c.circ(fx, y + 12, 7.4, '#7d869b')
            for a in range(4):
                c.rrect(fx, y + 12, 13.4, 2.2, 1, '#dfe4ee', rot=a * 0.785)
            c.circ(fx, y + 12, 1.8, INK)
    e.block((238, 50, 48, 32), '#e2714d', depth=9)
    c.rrect(262, 76.5, 13, 10.4, 1, INK)
    c.rrect(262, 77, 11.4, 9, 0.6, '#6b4636')
    c.circ(265.5, 77.5, 1, '#ffd23f')
    c.rrect(262, 61, 38, 13, 2, '#ee8a66')
    e.block((100, 170, 24, 26), '#b4bccd', depth=6)
    for i in range(4):
        c.rrect(112, 175 + i * 4, 17, 2, 1, INK)
    e.save('rooftop')


def car(e, r, body, vertical):
    c = e.c
    x, y, w, h = r
    e.block(r, body, depth=5, rad=6, shine=False)
    cx, cy = x + w / 2.0, y + h / 2.0 - 2.5
    glass = '#2b3a5c'
    if vertical:
        c.rrect(cx, cy, w - 7, h * 0.52, 4, INK)
        c.rrect(cx, cy, w - 9, h * 0.52 - 2, 3, lite(body, 0.3))
        c.rrect(cx, cy - h * 0.2, w - 10, 6, 2, glass)
        c.rrect(cx, cy + h * 0.2, w - 10, 5, 2, glass)
        for sx in (-1, 1):
            c.rrect(cx + sx * (w / 2 - 5), y + 3, 4.4, 2.4, 1, '#fff1b8')
    else:
        c.rrect(cx, cy, w * 0.52, h - 10, 4, INK)
        c.rrect(cx, cy, w * 0.52 - 2, h - 12, 3, lite(body, 0.3))
        c.rrect(cx - w * 0.2, cy, 5, h - 13, 2, glass)
        c.rrect(cx + w * 0.2, cy, 6, h - 13, 2, glass)
        for sy in (-1, 1):
            c.rrect(x + w - 3, cy + sy * (h / 2 - 7), 2.4, 4.4, 1, '#fff1b8')


def garage():
    e = Env('#5c6272', '#d9c76a', X.margin_garage)
    c = e.c
    yel = '#ffd23f'
    for y in range(AY0 + 2, AY1, 34):
        c.rect(AX0, y - 0.9, AX0 + 44, y + 0.9, yel)
        c.rect(AX1 - 44, y - 0.9, AX1, y + 0.9, yel)
    c.rect(AX0 + 44, AY0, AX0 + 45.8, AY1, yel)
    c.rect(AX1 - 45.8, AY0, AX1, AY1, e.floor)
    c.rect(AX1 - 45.8, AY0, AX1 - 44, AY1, yel)
    for y in range(AY0 + 2, AY1, 34):
        c.rect(AX1 - 44, y - 0.9, AX1, y + 0.9, yel)
    arrow = lite(e.floor, 0.22)
    for cy in (60, 150, 210):
        c.rect(189, cy - 2, 195, cy + 14, arrow)
        c.poly([(182, cy), (202, cy), (192, cy - 13)], arrow)
    for x in range(140, 250, 16):
        c.rect(x, 126, x + 9, 128, arrow)
    X.decals_garage(e)
    car(e, (98, 22, 28, 54), '#e0453c', True)
    car(e, (262, 26, 28, 52), '#3f8fe0', True)
    car(e, (220, 174, 58, 28), '#f2b83a', False)
    for r in ((144, 96, 16, 16), (224, 96, 16, 16)):
        e.block(r, '#c3c7d2', depth=6, rad=1.5)
        x, y, w, h = r
        for i in range(4):
            c.poly([(x + i * 4, y + h), (x + i * 4 + 2, y + h), (x + i * 4 + 4, y + h - 6), (x + i * 4 + 2, y + h - 6)], yel if i % 2 == 0 else INK)
        c.rect(x, y + h - 6, x + w, y + h, dark('#c3c7d2', 0.32))
        for i in range(-1, 5):
            c.poly([(x + i * 4, y + h), (x + i * 4 + 2, y + h), (x + i * 4 + 5, y + h - 5.4), (x + i * 4 + 3, y + h - 5.4)], yel)
        c.rect(x - 4, y + h - 6, x, y + h + 1, e.floor)
        c.rect(x + w, y + h - 6, x + w + 6, y + h + 1, e.floor)
        c.rect(x - 0.9, y + h - 6, x, y + h, INK)
        c.rect(x + w, y + h - 6, x + w + 0.9, y + h, INK)
        c.rect(x + w + 0.9, y + h - 2.5, x + w + 3, y + h + 0.9, e.shade())
    e.save('garage')


def club():
    e = Env('#6a3f8f', '#2b2238', X.margin_club)
    c = e.c
    alt = '#7648a0'
    for i in range(8):
        for j in range(7):
            if (i + j) % 2 == 0:
                c.rect(AX0 + i * 32, AY0 + j * 32, AX0 + i * 32 + 32, AY0 + j * 32 + 32, alt)
    c.rect(AX0, AY0, AX1, AY0 + 3, '#4d2d6a')
    c.rrect(192, 144, 102, 102, 3, INK)
    tiles = ['#ff5fb0', '#3dd6d8', '#ffd23f', '#9a6bff']
    for i in range(4):
        for j in range(4):
            c.rrect(192 - 36 + i * 24, 144 - 36 + j * 24, 22, 22, 2, tiles[(i + j * 3) % 4] if (i + j) % 2 == 0 else '#8a52b8')
    X.decals_club(e)
    e.block((160, 24, 64, 24), '#ff4fa8', depth=7)
    for i, col_ in enumerate(('#3dd6d8', '#ffd23f', '#f6efdc', '#3dd6d8', '#ffd23f')):
        bx = 170 + i * 11
        c.rrect(bx, 31, 5.6, 8.6, 1.6, INK)
        c.rrect(bx, 31, 4, 7, 1, col_)
        c.rrect(bx, 26.2, 2.6, 3, 0.6, INK)
    for r in ((96, 28, 24, 24), (264, 28, 24, 24)):
        e.block(r, '#353a4a', depth=5)
        x, y, w, h = r
        c.circ(x + 12, y + 9.5, 7.4, INK)
        c.circ(x + 12, y + 9.5, 6.2, '#565c6e')
        c.circ(x + 12, y + 9.5, 3, INK)
        c.circ(x + 12, y + 9.5, 1.3, '#ff4fa8')
    for r in ((74, 122, 24, 70), (286, 122, 24, 66)):
        e.block(r, '#32c4c8', depth=5, rad=5)
        x, y, w, h = r
        n = 3
        ch = (h - 5 - 8) / n
        for i in range(n):
            c.rrect(x + w / 2.0, y + 4 + ch * (i + 0.5), w - 7, ch - 2, 3, INK)
            c.rrect(x + w / 2.0, y + 4 + ch * (i + 0.5), w - 8.6, ch - 3.6, 2.4, '#6fe6e4')
    e.save('club')


if __name__ == '__main__':
    office()
    rooftop()
    garage()
    club()
