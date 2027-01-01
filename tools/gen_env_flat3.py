"""Two more flat environments: museum and clock tower (assets/env/*.png).
Cover rects must match scripts/environments.gd.
Run: python tools/gen_env_flat3.py"""
import math, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from gen_env_flat import Env, INK, AX0, AY0, AX1, AY1, dark, lite

GOLD = '#ffcf4a'
CREAM = '#f6efdc'


def picture(c, x, y, w, h, fill, accent, k=0.45):
    c.rrect(x, y, w + 4, h + 4, 1, dark(GOLD, 1 - k - 0.1))
    c.rect(x - w / 2.0, y - h / 2.0, x + w / 2.0, y + h / 2.0, dark(fill, 1 - k))
    c.circ(x - w * 0.15, y - h * 0.1, min(w, h) * 0.22, dark(accent, 1 - k))
    c.poly([(x - w / 2.0, y + h / 2.0), (x + w * 0.1, y + h * 0.05), (x + w / 2.0, y + h / 2.0)], dark(accent, 1 - k + 0.15))


def margin_museum(c, floor):
    pals = (('#3f8fe0', GOLD), ('#e0453c', CREAM), ('#3fae62', '#ff8a2a'), ('#9a6bff', '#3df0e0'))
    for side, x0 in enumerate((0, 325)):
        c.rect(x0, 0, x0 + 59, 256, dark('#2f5f54', 0.55))
        c.rect(x0, 196, x0 + 59, 200, dark(GOLD, 0.65))
        for i in range(4):
            f, a = pals[(i + side) % 4]
            picture(c, x0 + 29, 26 + i * 44, 34 if i % 2 else 24, 26, f, a)


def margin_tower(c, floor):
    for x0 in (0, 325):
        c.rect(x0, 0, x0 + 59, 256, dark('#4a5468', 0.55))
        for i in range(9):
            for j in range(3):
                x = x0 + j * 24 - (12 if i % 2 else 0)
                c.rect(max(x0, x), i * 30, min(x0 + 59, x + 22), i * 30 + 1.4, dark('#4a5468', 0.7))
                if x0 <= x < x0 + 58:
                    c.rect(x, i * 30, x + 1.4, i * 30 + 30, dark('#4a5468', 0.7))
        c.rrect(x0 + 29, 128, 26, 60, 12, INK)
        c.rrect(x0 + 29, 128, 22, 56, 10, '#1c2a4c')
        c.rect(x0 + 28, 101, x0 + 30, 155, INK)
        c.rect(x0 + 18, 127, x0 + 40, 129, INK)


def museum():
    e = Env('#b98a5c', '#2f5f54', margin_museum)
    c = e.c
    line = dark(e.floor, 0.1)
    # herringbone-ish parquet
    for j in range(14):
        y = AY0 + j * 16
        c.rect(AX0, y - 0.5, AX1, y + 0.5, line)
        for i in range(9):
            x = AX0 + i * 32 + (16 if j % 2 else 0)
            if AX0 < x < AX1:
                c.rect(x - 0.5, y, x + 0.5, min(AY1, y + 16), line)
    c.rect(AX0, AY0, AX1, AY0 + 3, dark(e.floor, 0.3))
    # red carpet cross
    red, edge = '#b83a4a', GOLD
    c.rect(180, AY0 + 3, 204, AY1, edge)
    c.rect(182, AY0 + 3, 202, AY1, red)
    c.rrect(192, 128, 132, 76, 38, edge)
    c.rrect(192, 128, 127, 71, 35.5, red)
    c.rrect(192, 128, 112, 56, 28, lite(red, 0.1))
    # paintings on the wall
    for x, f in ((96, '#3f8fe0'), (150, '#3fae62'), (234, '#ff8a2a'), (288, '#9a6bff')):
        c.rrect(x, 11.6, 20, 7, 0.6, GOLD)
        c.rect(x - 8.6, 9.4, x + 8.6, 13.8, f)
    # glass display cases
    for (r, gem) in (((90, 48, 44, 26), '#3df0e0'), ((250, 48, 44, 26), '#ff5a8a')):
        e.block(r, '#8a5a34', depth=9)
        x, y, w, h = r
        c.rrect(x + w / 2.0, y + 8, w - 6, 13, 1.6, INK)
        c.rrect(x + w / 2.0, y + 8, w - 7.6, 11.4, 1, '#bfe6ff')
        for i in range(3):
            gx = x + 11 + i * 11
            c.poly([(gx, y + 4.4), (gx + 3.2, y + 7.6), (gx, y + 12), (gx - 3.2, y + 7.6)], INK)
            c.poly([(gx, y + 5.4), (gx + 2.2, y + 7.6), (gx, y + 10.6), (gx - 2.2, y + 7.6)], gem if i % 2 == 0 else GOLD)
    # dinosaur on its plinth
    e.block((150, 112, 84, 30), '#d8d2c0', depth=8)
    bone = '#fbf7ea'
    spine = [(158, 128), (166, 121), (178, 118), (192, 118), (206, 119), (216, 115), (222, 112)]
    c.line(spine, 4.2, INK)
    for i in range(6):
        c.line([(176 + i * 5, 118), (175 + i * 5, 127)], 2.6, INK)
    c.rrect(224, 113, 13, 8, 3, INK)
    c.line(spine, 2.4, bone)
    for i in range(6):
        c.line([(176 + i * 5, 118), (175 + i * 5, 126.6)], 1.2, bone)
    c.rrect(224, 113, 11, 6, 2.4, bone)
    c.circ(225, 112, 1.2, INK)
    # vases on plinths
    for (r, col) in (((98, 176, 24, 28), '#3f8fe0'), ((262, 176, 24, 28), '#e0453c')):
        e.block(r, '#d8d2c0', depth=10)
        x, y = r[0] + 12, r[1] + 8
        c.ell(x, y, 7.4, 6.4, INK)
        c.ell(x, y, 6.4, 5.4, col)
        c.rrect(x, y - 5.4, 7.4, 3.0, 1, INK)
        c.rrect(x, y - 5.4, 5.8, 1.6, 0.6, lite(col, 0.4))
        c.rect(x - 5.6, y - 0.4, x + 5.6, y + 1.2, CREAM)
    e.save('museum')


def gearwheel(c, x, y, r, fill, hole, n=10):
    for k, f, s in ((1.3, INK, 1), (0, fill, 0)):
        for i in range(n):
            a = i * 2 * math.pi / n
            c.rrect(x + r * math.cos(a), y + r * math.sin(a), r * 0.5 + k * 1.6, r * 0.34 + k * 1.6, 0.6, f, rot=a)
        c.circ(x, y, r * 0.98 + k * s, f)
    c.circ(x, y, r * 0.42, INK)
    c.circ(x, y, r * 0.32, hole)


def tower():
    e = Env('#7a8296', '#6b4326', margin_tower)
    c = e.c
    line = dark(e.floor, 0.12)
    for y in range(AY0 + 28, AY1, 28):
        c.rect(AX0, y - 0.6, AX1, y + 0.6, line)
    for i, y in enumerate(range(AY0, AY1, 28)):
        for x in range(AX0 + (28 if i % 2 else 56), AX1, 56):
            c.rect(x - 0.6, y, x + 0.6, y + 28, line)
    c.rect(AX0, AY0, AX1, AY0 + 3, dark(e.floor, 0.3))
    # the great clock face, set into the floor (its hands are drawn live)
    c.circ(192, 136, 62, INK)
    c.circ(192, 136, 60, GOLD)
    c.circ(192, 136, 56, INK)
    c.circ(192, 136, 54.6, '#f0e8d2')
    c.circ(192, 136, 38, '#e2d8bc')
    for i in range(60):
        a = i * math.pi / 30
        r0 = 46 if i % 5 == 0 else 50
        c.line([(192 + r0 * math.cos(a), 136 + r0 * math.sin(a)), (192 + 52 * math.cos(a), 136 + 52 * math.sin(a))],
               2.4 if i % 5 == 0 else 0.7, '#4a3628', caps=False)
    # planks of brass trim along the wall
    for x in range(AX0 + 8, AX1, 16):
        c.circ(x, 12.4, 1.4, GOLD)
    # gear housings
    for r in ((82, 28, 42, 38), (260, 28, 42, 38)):
        e.block(r, '#6b4326', depth=7)
        x, y = r[0] + 21, r[1] + 15
        gearwheel(c, x - 5, y, 9, GOLD, '#6b4326')
        gearwheel(c, x + 10, y + 5, 5.4, '#c3c7d2', '#6b4326', 8)
    # bell
    e.block((174, 24, 36, 24), '#4a5468', depth=5)
    c.ell(192, 34, 12.4, 8.6, INK)
    c.ell(192, 33.4, 11.2, 7.4, GOLD)
    c.ell(192, 33.4, 7.4, 4.6, '#e0a92e')
    c.circ(192, 33.4, 2.4, INK)
    c.ell(187, 30.6, 2.6, 1.2, '#fff3c0', rot=-0.5)
    # clock weights
    for r in ((90, 176, 22, 40), (272, 176, 22, 40)):
        e.block(r, '#c9973a', depth=9, rad=6)
        x, y, w, h = r
        c.rect(x + 1, y + 12, x + w - 1, y + 14, '#8a6420')
        c.rect(x + 1, y + 20, x + w - 1, y + 22, '#8a6420')
        c.circ(x + w / 2.0, y + 5.4, 3.0, INK)
        c.circ(x + w / 2.0, y + 5.4, 1.8, '#c3c7d2')
    e.save('tower')


if __name__ == '__main__':
    museum()
    tower()
