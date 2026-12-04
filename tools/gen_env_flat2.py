"""Four more flat environments: subway, kitchen, casino, docks (assets/env/*.png).
Cover rects must match scripts/environments.gd.
Run: python tools/gen_env_flat2.py"""
import math, os, sys
sys.path.insert(0, os.path.dirname(__file__))
import env_extra as X
from gen_env_flat import Env, INK, AX0, AY0, AX1, AY1, dark, lite

YEL = '#ffd23f'


def subway():
    e = Env('#7d8fa0', '#e9e4d4', X.margin_subway)
    c = e.c
    line = dark(e.floor, 0.12)
    for x in range(AX0 + 32, AX1, 32):
        c.rect(x - 0.6, AY0, x + 0.6, AY1, line)
    for y in (48, 80, 176, 208):
        c.rect(AX0, y - 0.6, AX1, y + 0.6, line)
    # track crossing the middle (the train runs here)
    c.rect(AX0, 106, AX1, 150, INK)
    c.rect(AX0, 108, AX1, 148, '#3a3f4c')
    for x in range(AX0 + 4, AX1, 12):
        c.rect(x, 113, x + 4, 143, '#6b4a34')
    for y in (119, 137):
        c.rect(AX0, y - 1.2, AX1, y + 1.2, '#c3c7d2')
    for (y0, y1) in ((100, 104), (152, 156)):
        c.rect(AX0, y0, AX1, y1, YEL)
        for x in range(AX0, AX1, 16):
            c.poly([(x, y1), (x + 4, y1), (x + 8, y0), (x + 4, y0)], INK)
    X.decals_subway(e)
    for r in ((112, 60, 16, 16), (256, 60, 16, 16), (112, 184, 16, 16)):
        e.block(r, '#dfe3ec', depth=6, rad=1.5)
        x, y, w, h = r
        c.rect(x, y + 3.4, x + w, y + 6.0, '#3f8fe0')
    e.block((176, 28, 40, 26), '#3f8fe0', depth=8)
    c.rrect(196, 48.5, 26, 8, 1, INK)
    c.rrect(196, 48.5, 24.4, 6.4, 0.6, '#bfe6ff')
    c.rrect(196, 36, 30, 9, 2, '#6fb0f0')
    e.block((270, 170, 24, 34), '#e0453c', depth=14)
    c.rrect(282, 181, 18, 15, 1.4, INK)
    c.rrect(282, 181, 16.4, 13.4, 1, '#fff1b8')
    for i in range(3):
        for j in range(2):
            c.circ(276.5 + i * 5.5, 178 + j * 6, 1.7, ('#3fd67a', '#ff8a2a', '#3f8fe0')[(i + j) % 3])
    c.rrect(282, 197, 12, 3.6, 1, INK)
    e.block((180, 186, 52, 18), '#d39a58', depth=5)
    for i in range(1, 4):
        c.rect(180, 186 + i * 3.2, 232, 186.7 + i * 3.2, '#a56c38')
    e.save('subway')


def kitchen():
    e = Env('#4f9a86', '#f4f6fb', X.margin_kitchen)
    c = e.c
    alt = '#5aa894'
    for i in range(16):
        for j in range(14):
            if (i + j) % 2 == 0:
                c.rect(AX0 + i * 16, AY0 + j * 16, AX0 + i * 16 + 16, AY0 + j * 16 + 16, alt)
    c.rect(AX0, AY0, AX1, AY0 + 3, dark(e.floor, 0.3))
    X.decals_kitchen(e)
    steel = '#b9c1d2'
    e.block((80, 24, 60, 24), steel, depth=6)
    for i in range(3):
        bx = 92 + i * 18
        c.circ(bx, 33, 6.4, INK)
        c.circ(bx, 33, 5.4, '#3a3f4c')
        c.ring(bx, 33, 3.4, 1.2, '#ff8a2a')
        c.circ(bx, 33, 1.2, '#ffe27a')
    e.block((280, 30, 26, 36), '#eef1f8', depth=10)
    c.rect(281, 44, 305, 45, '#b9c1d2')
    c.rrect(301, 38, 1.6, 7, 0.6, INK)
    c.rrect(301, 50, 1.6, 5, 0.6, INK)
    e.block((152, 104, 80, 26), '#d39a58', depth=6)
    c.rrect(170, 114, 22, 13, 1.6, INK)
    c.rrect(170, 114, 20.4, 11.4, 1, '#f0d9a8')
    for (x, y, r, f) in ((165, 113, 2.6, '#e0453c'), (171, 116, 2.2, '#e0453c'), (176, 112, 2.0, '#3fae62')):
        c.circ(x, y, r + 0.6, INK)
        c.circ(x, y, r, f)
    c.rrect(202, 113, 14, 2.4, 0.8, INK)
    c.rrect(204, 113, 9, 1.2, 0.5, '#e9edf8')
    c.circ(219, 114, 5.0, INK)
    c.circ(219, 114, 4.2, '#f4f6fb')
    c.circ(219, 114, 2.4, '#ffd23f')
    e.block((100, 170, 44, 24), steel, depth=6)
    for i in range(3):
        px = 110 + i * 12
        c.circ(px, 179, 4.8, INK)
        c.circ(px, 179, 4.0, '#f4f6fb')
        c.circ(px, 179, 2.2, '#dfe4ee')
    wood = '#c98a4e'
    e.block((250, 176, 30, 30), wood, depth=6, rad=1.5)
    c.rect(250, 188, 280, 189, '#a56c38')
    c.rect(264.5, 176, 265.5, 200, '#a56c38')
    for (x, y) in ((257, 182), (272, 182), (257, 194), (272, 194)):
        c.circ(x, y, 3.4, INK)
        c.circ(x, y, 2.7, ('#e0453c', '#3fae62', '#ffd23f', '#ff8a2a')[(x + y) % 4])
    e.save('kitchen')


def table(e, r, cards):
    c = e.c
    x, y, w, h = r
    e.block(r, '#8a5a34', depth=6, rad=10, shine=False)
    c.rrect(x + w / 2.0, y + h / 2.0 - 3, w - 5, h - 11, 8, '#2f9a5c')
    cx, cy = x + w / 2.0, y + h / 2.0 - 3
    if cards:
        for i, dx in enumerate((-9, -3, 3)):
            c.rrect(cx + dx, cy - 1, 5.4, 7.4, 1, INK, rot=(i - 1) * 0.2)
            c.rrect(cx + dx, cy - 1, 4.2, 6.2, 0.6, '#f6efdc', rot=(i - 1) * 0.2)
    for i, (dx, dy) in enumerate(((11, 2), (14, -3), (-14, 3))):
        c.circ(cx + dx, cy + dy, 2.6, INK)
        c.circ(cx + dx, cy + dy, 1.9, ('#e0453c', '#ffd23f', '#3f8fe0')[i])


def casino():
    e = Env('#a63a48', '#3a2230', X.margin_casino)
    c = e.c
    dia = '#b24553'
    for i in range(-1, 9):
        for j in range(-1, 8):
            cx = AX0 + i * 32 + (16 if j % 2 else 0)
            cy = AY0 + j * 32 + 16
            if cx - 12 >= AX0 and cx + 12 <= AX1 and cy - 12 >= AY0 and cy + 12 <= AY1:
                c.poly([(cx, cy - 12), (cx + 12, cy), (cx, cy + 12), (cx - 12, cy)], dia)
    for (a, b, cc, d) in ((AX0 + 6, AY0 + 8, AX1 - 6, AY0 + 9.4), (AX0 + 6, AY1 - 7.4, AX1 - 6, AY1 - 6),
                          (AX0 + 6, AY0 + 8, AX0 + 7.4, AY1 - 6), (AX1 - 7.4, AY0 + 8, AX1 - 6, AY1 - 6)):
        c.rect(a, b, cc, d, YEL)
    X.decals_casino(e)
    # slot machines
    e.block((148, 22, 88, 20), '#6a3f8f', depth=7)
    for i in range(4):
        sx = 159 + i * 22
        c.rrect(sx, 28.5, 17, 9, 1.4, INK)
        c.rrect(sx, 28.5, 15.4, 7.4, 0.8, '#f6efdc')
        for k in range(3):
            c.circ(sx - 4.6 + k * 4.6, 28.5, 1.5, ('#e0453c', '#ffd23f', '#3fae62')[(i + k) % 3])
        c.circ(sx, 38.4, 1.4, YEL)
    # roulette
    r = (96, 62, 56, 34)
    e.block(r, '#8a5a34', depth=6, rad=8, shine=False)
    c.rrect(124, 76, 51, 23, 6, '#2f9a5c')
    c.circ(111, 76, 9.4, INK)
    for k in range(12):
        a0 = k * math.pi / 6
        pts = [(111, 76)] + [(111 + 8.4 * math.cos(a0 + t * math.pi / 30), 76 + 8.4 * math.sin(a0 + t * math.pi / 30)) for t in range(6)]
        c.poly(pts, '#e0453c' if k % 2 == 0 else '#2b2f3a')
    c.circ(111, 76, 4.2, YEL)
    c.circ(111, 76, 1.6, INK)
    for i in range(5):
        for j in range(3):
            c.rrect(126 + i * 5, 70.5 + j * 5.5, 4, 4.4, 0.6, '#e0453c' if (i + j) % 2 == 0 else '#1f6f42')
    table(e, (232, 62, 56, 34), True)
    table(e, (90, 160, 44, 30), False)
    table(e, (250, 160, 44, 30), True)
    e.save('casino')


def container(e, r, body, vertical):
    c = e.c
    x, y, w, h = r
    e.block(r, body, depth=6, rad=1.5)
    rib = dark(body, 0.16)
    if vertical:
        for yy in range(int(y) + 5, int(y + h) - 8, 5):
            c.rect(x + 1.5, yy, x + w - 1.5, yy + 1.4, rib)
    else:
        for xx in range(int(x) + 5, int(x + w) - 3, 5):
            c.rect(xx, y + 3.4, xx + 1.4, y + h - 7.5, rib)
    c.rrect(x + w / 2.0, y + h - 3, min(w - 8, 14), 2.2, 0.8, lite(body, 0.35))


def docks():
    e = Env('#6e8291', '#e0a030', X.margin_docks)
    c = e.c
    line = dark(e.floor, 0.12)
    for x in range(AX0 + 64, AX1, 64):
        c.rect(x - 0.7, AY0, x + 0.7, AY1, line)
    for y in range(AY0 + 56, AY1, 56):
        c.rect(AX0, y - 0.7, AX1, y + 0.7, line)
    # hazard strip along the bottom edge and a painted loading bay
    c.rect(AX0, AY1 - 8, AX1, AY1, YEL)
    for x in range(AX0, AX1 - 8, 16):
        c.poly([(x, AY1), (x + 6, AY1), (x + 14, AY1 - 8), (x + 8, AY1 - 8)], INK)
    white = lite(e.floor, 0.35)
    for (a, b, cc, d) in ((160, 80, 224, 82), (160, 142, 224, 144), (160, 80, 162, 144), (222, 80, 224, 144)):
        c.rect(a, b, cc, d, white)
    c.line([(166, 86), (218, 138)], 1.8, white, caps=False)
    c.line([(218, 86), (166, 138)], 1.8, white, caps=False)
    X.decals_docks(e)
    container(e, (84, 30, 70, 28), '#e0453c', False)
    container(e, (230, 40, 28, 70), '#3f8fe0', True)
    container(e, (96, 150, 28, 62), '#3fae62', True)
    container(e, (220, 170, 70, 28), '#ff8a2a', False)
    wood = '#c98a4e'
    e.block((184, 100, 18, 18), wood, depth=5, rad=1.2)
    c.line([(185.5, 101.5), (200.5, 111.5)], 1.4, '#a56c38', caps=False)
    c.line([(200.5, 101.5), (185.5, 111.5)], 1.4, '#a56c38', caps=False)
    e.save('docks')


if __name__ == '__main__':
    subway()
    kitchen()
    casino()
    docks()
