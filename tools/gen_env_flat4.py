"""Two more flat environments: laboratory and theatre (assets/env/*.png).
Cover rects must match scripts/environments.gd.
Run: python tools/gen_env_flat4.py"""
import math, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from gen_env_flat import Env, INK, AX0, AY0, AX1, AY1, dark, lite

GOLD = '#ffcf4a'
CYAN = '#3df0e0'


def margin_lab(c, floor):
    base = '#3f5a6b'
    for x0 in (0, 325):
        c.rect(x0, 0, x0 + 59, 256, dark(base, 0.6))
        for i in range(4):
            y = 8 + i * 62
            # server racks and specimen shelves, dimmed
            c.rrect(x0 + 29, y + 24, 46, 50, 2, INK)
            c.rrect(x0 + 29, y + 24, 43, 47, 1.4, dark(base, 0.35))
            for k in range(4):
                c.rrect(x0 + 29, y + 8 + k * 11, 37, 7, 1, dark(base, 0.7))


def margin_theatre(c, floor):
    for x0 in (0, 325):
        c.rect(x0, 0, x0 + 59, 256, '#2b1420')
        for j in range(9):
            for i in range(3):
                x, y = x0 + 11 + i * 19, 12 + j * 29
                c.rrect(x, y + 2, 15, 18, 3, INK)
                c.rrect(x, y, 13.4, 15, 3, '#6b2434')
                c.rrect(x, y + 5, 13.4, 5, 2, '#55192a')


def lab():
    e = Env('#c3cedb', '#2a7f8f', margin_lab)
    c = e.c
    line = dark(e.floor, 0.09)
    for x in range(AX0 + 32, AX1, 32):
        c.rect(x - 0.6, AY0, x + 0.6, AY1, line)
    for y in range(AY0 + 32, AY1, 32):
        c.rect(AX0, y - 0.6, AX1, y + 0.6, line)
    c.rect(AX0, AY0, AX1, AY0 + 3, dark(e.floor, 0.3))
    # cables running to the time machine pad in the middle
    for pts in ([(192, 136), (140, 136), (140, 60), (118, 60)], [(192, 136), (244, 136), (244, 60), (266, 60)],
                [(192, 136), (192, 214)]):
        c.line(pts, 4.2, '#8a97a8')
        c.line(pts, 2.4, '#33475a')
    c.circ(192, 136, 38, '#33475a')
    c.circ(192, 136, 35.5, '#e9f0f6')
    c.circ(192, 136, 30, '#33475a')
    c.circ(192, 136, 28.6, '#24617a')
    for i in range(12):
        a = i * math.pi / 6
        c.circ(192 + 32.8 * math.cos(a), 136 + 32.8 * math.sin(a), 1.5, '#2a7f8f')
    for i in range(8):
        a = i * math.pi / 4
        c.line([(192 + 12 * math.cos(a), 136 + 12 * math.sin(a)), (192 + 25 * math.cos(a), 136 + 25 * math.sin(a))], 1.4, '#3a86a0')
    # hazard ticks around the pad
    for i in range(24):
        if i % 2 == 0:
            a = i * math.pi / 12
            c.line([(192 + 41 * math.cos(a), 136 + 41 * math.sin(a)), (192 + 44.5 * math.cos(a), 136 + 44.5 * math.sin(a))], 2.6, '#f2b83a', caps=False)
    # specimen tanks
    for (r, col) in (((92, 44, 26, 34), '#3fd67a'), ((266, 44, 26, 34), '#b98cff')):
        e.block(r, '#5a6d80', depth=8)
        x, y, w, h = r
        c.ell(x + w / 2, y + 12, 10.8, 9.6, INK)
        c.ell(x + w / 2, y + 12, 9.6, 8.4, col)
        c.ell(x + w / 2, y + 13, 5.4, 4.6, lite(col, 0.4))
        c.ell(x + w / 2 - 4, y + 8, 2.6, 1.3, '#ffffff', rot=-0.5)
    # computer bank along the wall
    e.block((160, 22, 64, 22), '#33475a', depth=6)
    for i in range(3):
        c.rrect(172 + i * 20, 30, 16, 9.4, 1, INK)
        c.rrect(172 + i * 20, 30, 14.4, 7.8, 0.6, ('#6fe0f0', '#3fd67a', '#6fe0f0')[i])
    # benches with glassware
    for r in ((84, 178, 62, 24), (238, 178, 62, 24)):
        e.block(r, '#f4f6fb', depth=6)
        x, y, w, h = r
        for k, col in enumerate(('#ff5a8a', '#ffd23f', '#3fd67a')):
            fx, fy = x + 13 + k * 17, y + 9
            c.poly([(fx - 1.6, fy - 6), (fx + 1.6, fy - 6), (fx + 1.6, fy - 2), (fx + 5.4, fy + 4.6), (fx - 5.4, fy + 4.6), (fx - 1.6, fy - 2)], INK)
            c.poly([(fx - 0.8, fy - 5), (fx + 0.8, fy - 5), (fx + 0.8, fy - 1.6), (fx + 4.2, fy + 3.8), (fx - 4.2, fy + 3.8), (fx - 0.8, fy - 1.6)], '#dff2ff')
            c.poly([(fx - 2.5, fy + 0.8), (fx + 2.5, fy + 0.8), (fx + 4.2, fy + 3.8), (fx - 4.2, fy + 3.8)], col)
    e.save('lab')


def theatre():
    e = Env('#a8693f', '#a32438', margin_theatre)
    c = e.c
    line = dark(e.floor, 0.13)
    # stage boards run up and down
    for i, x in enumerate(range(AX0 + 16, AX1, 16)):
        c.rect(x - 0.5, AY0, x + 0.5, AY1, line)
        for k in range(3):
            y = AY0 + 20 + k * 78 + (i * 37) % 60
            if y < AY1:
                c.rect(x - 16, y - 0.5, x, y + 0.5, line)
    c.rect(AX0, AY0, AX1, AY0 + 3, dark(e.floor, 0.3))
    # curtain folds along the wall
    for i in range(16):
        x = AX0 + 8 + i * 16
        c.rrect(x, 11.8, 7, 9.0, 2, '#c43a4e')
    c.rect(AX0 - 1, 14.6, AX1 + 1, 16.4, GOLD)
    # a painted star centre stage
    pts = []
    for i in range(10):
        r = 34 if i % 2 == 0 else 14.5
        a = -math.pi / 2 + i * math.pi / 5
        pts.append((192 + r * math.cos(a), 128 + r * math.sin(a)))
    c.circ(192, 128, 44, lite(e.floor, 0.12))
    c.circ(192, 128, 41, e.floor)
    c.poly(pts, '#d99a4e')
    # footlights along the front edge
    c.rect(AX0, AY1 - 7, AX1, AY1, dark(e.floor, 0.45))
    for i in range(16):
        c.circ(AX0 + 8 + i * 16, AY1 - 3.4, 2.6, INK)
        c.circ(AX0 + 8 + i * 16, AY1 - 3.4, 1.8, '#fff1b8')
    # grand piano
    r = (88, 40, 56, 34)
    e.block(r, '#2b2f3a', depth=6, rad=9)
    c.rrect(100, 55.5, 9, 22, 1, INK)
    c.rrect(100, 55.5, 7.6, 20.4, 0.8, '#f6efdc')
    for i in range(6):
        c.rect(97.6, 47.4 + i * 3.2, 101.4, 48.8 + i * 3.2, INK)
    c.line([(110, 66), (138, 46)], 1.2, '#565c6e')
    # painted castle flat
    e.block((236, 42, 58, 30), '#8d93b8', depth=9)
    for i in range(5):
        c.rect(238 + i * 12, 42, 244 + i * 12, 47, '#6b719a')
    c.rrect(265, 58, 9, 11, 4, INK)
    for x in (248, 282):
        c.rrect(x, 55, 4.4, 6.4, 2, '#ffe27a')
    # prop tree and prop moon
    e.block((86, 160, 28, 28), '#8a5a34', depth=6, rad=5)
    for (dx, dy, rr, col) in ((0, -4, 12.0, INK), (0, -4, 11.0, '#3fae62'), (-3.4, -7, 5.0, '#62cf7d'), (4.6, -1, 4.0, '#2f8f4f')):
        c.circ(100 + dx, 173 + dy, rr, col)
    e.block((270, 160, 28, 28), '#26386b', depth=6, rad=5)
    c.circ(284, 171, 9.4, INK)
    c.circ(284, 171, 8.4, '#ffe27a')
    c.circ(287.6, 168.6, 6.8, '#26386b')
    # costume trunk
    e.block((170, 184, 44, 22), '#b83a4a', depth=6)
    c.rect(170, 192, 214, 193.4, dark('#b83a4a', 0.3))
    for x in (178, 204):
        c.rect(x, 184.6, x + 2.6, 200, GOLD)
    c.rrect(192, 193, 5, 4.4, 1, GOLD)
    e.save('theatre')


if __name__ == '__main__':
    lab()
    theatre()
