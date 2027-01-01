"""Two more flat environments: carnival and ice rink (assets/env/*.png).
Cover rects must match scripts/environments.gd.
Run: python tools/gen_env_flat5.py"""
import math, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from artlib import mix
from gen_env_flat import Env, INK, AX0, AY0, AX1, AY1, dark, lite

GOLD = '#ffcf4a'
RED = '#d8323c'
CREAM = '#f6efdc'


def margin_carnival(c, floor):
    for x0 in (0, 325):
        c.rect(x0, 0, x0 + 59, 256, '#1b2038')
        for j in range(3):
            # tents in the dark, striped
            y = 46 + j * 84
            c.poly([(x0 + 5, y), (x0 + 29, y - 34), (x0 + 54, y)], INK)
            for k in range(5):
                a, b = x0 + 7 + k * 9, x0 + 16 + k * 9
                c.poly([(a, y - 1), (b, y - 1), (x0 + 29.5, y - 31)], '#6b2434' if k % 2 == 0 else '#6d6a70')
            c.rect(x0 + 7, y - 1, x0 + 52, y + 22, '#4d1c2a')
            c.rect(x0 + 24, y + 4, x0 + 35, y + 22, INK)


def margin_rink(c, floor):
    for x0 in (0, 325):
        c.rect(x0, 0, x0 + 59, 256, '#22304a')
        for j in range(8):
            y = 10 + j * 32
            c.rect(x0, y + 12, x0 + 59, y + 16, '#1a2438')
            for i in range(3):
                c.rrect(x0 + 11 + i * 19, y + 6, 14, 10, 2, '#35507a')


def carnival():
    e = Env('#5f8f4e', '#d8323c', margin_carnival)
    c = e.c
    # trodden grass and a sandy path across it
    c.rrect(192, 128, 250, 60, 26, '#b99a5e')
    c.rrect(192, 128, 64, 218, 26, '#b99a5e')
    for i in range(46):
        x = AX0 + 6 + (i * 73) % 244
        y = AY0 + 10 + (i * 47) % 208
        if abs(y - 128) > 34 and abs(x - 192) > 36:
            c.line([(x, y), (x - 1.2, y - 3.4)], 0.9, '#7fb068')
            c.line([(x + 1.6, y), (x + 2.8, y - 3.0)], 0.9, '#7fb068')
    for i in range(24):
        x, y = AX0 + 8 + (i * 61) % 240, 104 + (i * 29) % 48
        c.circ(x, y, 0.9, '#a3854c')
    # striped awning along the back wall
    for i in range(16):
        x = AX0 + i * 16
        c.rect(x, 9.5, x + 16, 15, RED if i % 2 == 0 else CREAM)
        c.ell(x + 8, 15, 8, 2.6, RED if i % 2 == 0 else CREAM)
    # the carousel: a flat turntable anyone can walk across
    c.circ(192, 131, 57, '#8f7544')
    c.circ(192, 128, 56.5, INK)
    c.circ(192, 128, 55, '#e6c47a')
    c.circ(192, 128, 50, '#c43a4e')
    for i in range(8):
        a = i * math.pi / 4
        b = a + math.pi / 8
        c.poly([(192, 128)] + [(192 + 50 * math.cos(a + (b - a) * k / 6), 128 + 50 * math.sin(a + (b - a) * k / 6)) for k in range(7)], '#f0d9a8')
    c.circ(192, 128, 15, INK)
    c.circ(192, 128, 13.6, GOLD)
    c.circ(192, 128, 9, '#c43a4e')
    for i in range(24):
        a = i * math.pi / 12
        c.circ(192 + 52.5 * math.cos(a), 128 + 52.5 * math.sin(a), 1.4, CREAM)
    # ticket booth
    e.block((84, 38, 40, 32), '#7a45c8', depth=9)
    for i in range(5):
        c.rect(84 + i * 8, 38, 92 + i * 8, 46, CREAM if i % 2 else '#7a45c8')
    c.rrect(104, 54, 20, 9, 1.4, INK)
    c.rrect(104, 54, 17.6, 6.8, 1, '#ffe9a8')
    # popcorn cart
    e.block((262, 42, 36, 28), RED, depth=8)
    c.rrect(280, 51, 27, 13, 2, INK)
    c.rrect(280, 51, 25, 11, 1.5, '#dff2ff')
    for i in range(12):
        c.circ(270 + (i * 7) % 21, 53 + (i * 5) % 4, 2.1, '#ffe9a8' if i % 3 else WHITE)
    c.rect(262, 63, 298, 65, GOLD)
    # balloon stall and prize shelf along the bottom
    e.block((82, 184, 54, 24), '#3f78c8', depth=7)
    for i, col in enumerate(('#ff5fb0', '#ffd23f', '#3dd6d8', '#ff8a2a', '#62cf7d')):
        c.circ(90 + i * 9.6, 192, 4.6, INK)
        c.circ(90 + i * 9.6, 192, 3.8, col)
        c.circ(88.8 + i * 9.6, 190.6, 1.0, lite(col, 0.6))
    e.block((254, 180, 46, 28), '#f0802a', depth=7)
    for i in range(3):
        x = 263 + i * 14
        c.circ(x - 2.6, 185, 1.9, '#8a5a34')
        c.circ(x + 2.6, 185, 1.9, '#8a5a34')
        c.circ(x, 189, 4.6, INK)
        c.circ(x, 189, 3.8, '#a56c38')
        c.circ(x, 190.4, 1.6, '#f6d2ac')
    e.save('carnival')


WHITE = '#ffffff'


def rink():
    e = Env('#cfe6f2', '#2f6fb0', margin_rink)
    c = e.c
    # markings under the ice
    for x in (AX0 + 84, AX1 - 84):
        c.rect(x - 2.2, AY0, x + 2.2, AY1, '#7fb0e0')
    c.rect(190.4, AY0, 193.6, AY1, '#e88a92')
    c.ring(192, 128, 34, 1.8, '#7fb0e0')
    c.circ(192, 128, 3.2, '#e88a92')
    for sx in (-1, 1):
        for sy in (-1, 1):
            c.ring(192 + sx * 74, 128 + sy * 66, 19, 1.4, '#e88a92')
            c.circ(192 + sx * 74, 128 + sy * 66, 2.2, '#e88a92')
    # skate scratches and shine
    for i in range(40):
        x = AX0 + 10 + (i * 89) % 236
        y = AY0 + 12 + (i * 57) % 202
        a = (i * 0.7) % 3.1
        c.ring(x, y, 9 + i % 7, 0.5, '#e9f5fb', a0=a, a1=a + 1.0)
    for (x, y) in ((96, 120), (150, 40), (232, 216), (300, 126)):
        for k in range(3):
            c.line([(x + k * 5, y), (x + k * 5 + 10, y - 14)], 1.6, '#e9f5fb')
    # boards along the wall
    for i in range(8):
        x = AX0 + 16 + i * 32
        c.rrect(x, 12, 26, 5.4, 1, ('#ffd23f', CREAM, '#e8505a', CREAM)[i % 4])
    # goals at both ends
    for (x, y, w, h) in ((72, 110, 18, 36), (294, 110, 18, 36)):
        e.block((x, y, w, h), '#f4f6fb', depth=5)
        for i in range(1, 6):
            c.rect(x + 1, y + i * 5.2, x + w - 1, y + i * 5.2 + 0.6, '#aab6c8')
        for i in range(1, 4):
            c.rect(x + i * 4.5, y + 1, x + i * 4.5 + 0.6, y + h - 6, '#aab6c8')
        c.rect(x, y, x + w, y + 2.2, '#e8505a')
    # the resurfacer, parked
    e.block((160, 36, 64, 30), '#3f78c8', depth=9, rad=4)
    c.rrect(178, 46, 22, 15, 2, INK)
    c.rrect(178, 46, 20, 13, 1.5, '#e9f5fb')
    c.rrect(206, 46, 24, 12, 2, '#2f5fa0')
    c.circ(207, 46, 3.4, INK)
    c.circ(207, 46, 2.4, '#8b91a6')
    for x in (172, 212):
        c.circ(x, 64, 3.4, INK)
    # benches and water
    for (x, y) in ((96, 196), (232, 196)):
        e.block((x, y, 56, 18), '#a56c38', depth=6)
        c.rect(x + 1, y + 5.4, x + 55, y + 6.4, dark('#a56c38', 0.25))
        for k, col in enumerate(('#e8505a', '#3dd6d8', '#ffd23f')):
            c.rrect(x + 11 + k * 17, y + 4.4, 4.6, 7.0, 1.4, INK)
            c.rrect(x + 11 + k * 17, y + 4.4, 3.4, 5.8, 1.0, col)
    e.save('rink')


if __name__ == '__main__':
    carnival()
    rink()
