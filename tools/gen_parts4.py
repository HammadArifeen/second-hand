"""Fourth batch of flat cartoon art: time agent, engineer and sentry, two bosses, hats, watches,
pickups and upgrade icons.
Run: python tools/gen_parts4.py"""
import math, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from artlib import Cv, mix
from gen_parts import bean, INK, OL, CYAN, ORANGE, CREAM, GOLD, OUT
from gen_parts2 import badge, watch, TIME, SHOT, BODY, RARE, COMBO
from gen_parts3 import star, gear

WHITE = '#ffffff'
RED = '#e0343c'
GREEN = '#2f9a5c'


def save(c, name):
    c.save(os.path.join(OUT, 'p_' + name + '.png'))


# ---------------------------------------------------------------- bodies
def d_agent(c, w, h):
    c.poly([(-2.4, h * 0.05), (2.4, h * 0.05), (0, h * 0.36)], '#d8f8ff')
    c.poly([(-0.9, h * 0.05), (0.9, h * 0.05), (0, h * 0.42)], INK)
    for sx in (-1, 1):
        c.rect(sx * w * 0.38 - 0.4, h * 0.1, sx * w * 0.38 + 0.4, h * 0.48, CYAN)


def d_engineer(c, w, h):
    c.rrect(0, h * 0.32, w * 0.62, h * 0.32, 1.0, '#3f78c8')
    for sx in (-1, 1):
        c.rect(sx * w * 0.24 - 0.7, h * 0.05, sx * w * 0.24 + 0.7, h * 0.24, '#3f78c8')
        c.circ(sx * w * 0.24, h * 0.22, 0.6, GOLD)
    c.rrect(0, h * 0.32, 3.4, 2.2, 0.6, '#2f5fa8')


def d_dealer(c, w, h):
    for sx in (-1, 1):
        c.poly([(sx * w * 0.5, h * 0.05), (sx * w * 0.16, h * 0.05), (sx * w * 0.06, h * 0.5), (sx * w * 0.5, h * 0.5)], GREEN)
    c.poly([(-2.8, h * 0.06), (-2.8, h * 0.2), (2.8, h * 0.06), (2.8, h * 0.2)], INK)
    for i in range(2):
        c.circ(0, h * (0.28 + i * 0.12), 0.6, GOLD)


def d_double(c, w, h):
    c.poly([(-2.6, h * 0.05), (2.6, h * 0.05), (0, h * 0.4)], INK)
    c.poly([(-1.0, h * 0.05), (1.0, h * 0.05), (0.7, h * 0.34), (0, h * 0.42), (-0.7, h * 0.34)], RED)


def sentry():
    c = Cv(24, 24)
    for x in (-5, 0, 5):
        c.line([(0, 1.0), (x, 6.4)], 1.4, '#565c6e')
    c.rrect(0, -1.6, 11.0, 8.0, 2.2, '#f2b83a')
    c.rrect(0, -4.0, 8.0, 1.2, 0.6, '#ffe27a')
    c.circ(0, -1.2, 2.6, INK)
    c.circ(0, -1.2, 1.8, RED)
    c.circ(0.6, -1.8, 0.5, WHITE)
    c.outline(OL, INK)
    return c


def eyes_red():
    c = Cv(12, 6)
    for x in (-2.0, 2.0):
        c.ell(x, 0, 1.2, 1.5, INK)
        c.circ(x + 0.1, 0.1, 0.75, '#ff4a4a')
    return c


# ---------------------------------------------------------------- hats
def hat(kind):
    c = Cv(26, 20)
    if kind == 'bowler':
        c.ell(0, 3.0, 7.8, 1.9, '#1f3f52')
        c.rrect(0, -0.4, 9.4, 7.0, 3.5, '#2a556e')
        c.rect(-4.7, 1.0, 4.7, 2.4, CYAN)
        c.rrect(-1.8, -2.0, 2.2, 1.4, 0.7, '#4f86a2')
    elif kind == 'cap':
        c.rrect(-0.6, 0.6, 10.6, 5.8, 2.8, '#f2b83a')
        c.rrect(4.0, 2.8, 7.4, 1.8, 0.9, '#c98a1e')
        c.circ(-0.6, -2.4, 0.9, '#c98a1e')
        c.rrect(-2.6, -0.6, 2.4, 1.3, 0.6, '#ffe27a')
    elif kind == 'visor':
        c.rrect(0, 1.0, 11.2, 2.6, 1.0, INK)
        c.poly([(-6.4, 2.0), (6.4, 2.0), (8.6, 5.4), (-8.6, 5.4)], '#3fd67a')
        c.poly([(-4.6, 2.6), (-1.6, 2.6), (-2.6, 4.8), (-6.4, 4.8)], '#a8f5c4')
    elif kind == 'double':
        c.ell(0, 3.0, 8.4, 2.3, '#d9dfe8')
        c.rrect(0, -0.8, 9.0, 7.0, 3.0, '#f4f6fb')
        c.rect(-4.5, 0.6, 4.5, 2.4, RED)
        c.ell(0, 3.2, 8.4, 1.5, '#d9dfe8')
    elif kind == 'cowboy':
        c.ell(0, 2.6, 10.6, 2.6, '#8a5a34')
        c.poly([(-10.4, 2.4), (-8.6, -0.6), (-6.2, 2.6)], '#8a5a34')
        c.poly([(10.4, 2.4), (8.6, -0.6), (6.2, 2.6)], '#8a5a34')
        c.rrect(0, -1.4, 9.4, 8.0, 3.0, '#a56c38')
        c.poly([(-2.2, -6.0), (2.2, -6.0), (0, -3.6)], '#8a5a34')
        c.rect(-4.7, 0.6, 4.7, 2.2, RED)
        star(c, 0, 1.4, 1.5, GOLD)
    elif kind == 'party':
        c.poly([(-4.8, 3.6), (4.8, 3.6), (0, -7.0)], '#ff5fb0')
        c.poly([(-3.6, 1.0), (3.6, 1.0), (2.7, -1.0), (-2.7, -1.0)], GOLD)
        c.poly([(-1.8, -3.0), (1.8, -3.0), (1.0, -4.8), (-1.0, -4.8)], CYAN)
        c.circ(0, -7.0, 1.8, WHITE)
    c.outline(OL, INK)
    return c


# ---------------------------------------------------------------- held items
def item(kind):
    c = Cv(32, 16)
    if kind == 'wrench':
        c.rrect(3.0, 0, 11.0, 1.9, 0.8, '#8b91a6')
        c.circ(9.4, 0, 2.9, '#b9c0d2')
        c.rect(9.8, -1.1, 13.0, 1.1, '#565c6e')
    elif kind == 'cards':
        for i, a in enumerate((-0.6, 0.0, 0.6)):
            c.rrect(4.6 + 1.4 * math.cos(a), 4.0 * math.sin(a), 6.6, 4.6, 0.8, INK, rot=a)
            c.rrect(4.6 + 1.4 * math.cos(a), 4.0 * math.sin(a), 5.6, 3.6, 0.5, CREAM, rot=a)
            c.circ(5.4 + 1.4 * math.cos(a), 4.2 * math.sin(a), 0.9, RED if i % 2 == 0 else INK)
    c.outline(OL, INK)
    return c


def card_bullet():
    c = Cv(22, 14)
    c.rrect(0, 0, 10.0, 7.0, 1.2, CREAM)
    c.poly([(0, -2.2), (2.2, 0), (0, 2.2), (-2.2, 0)], RED)
    c.circ(-3.6, -2.0, 0.6, RED)
    c.circ(3.6, 2.0, 0.6, RED)
    c.outline(OL, INK)
    return c


def hourglass():
    c = Cv(12, 12)
    c.poly([(-2.8, -3.6), (2.8, -3.6), (0.5, 0), (2.8, 3.6), (-2.8, 3.6), (-0.5, 0)], '#bfe6ff')
    c.poly([(-1.7, -1.8), (1.7, -1.8), (0, 0.4)], GOLD)
    c.poly([(-2.2, 3.4), (2.2, 3.4), (0, 1.4)], GOLD)
    for y in (-3.8, 3.8):
        c.rrect(0, y, 7.2, 1.4, 0.5, '#9a6238')
    c.outline(OL, INK)
    return c


def alarm():
    c = Cv(12, 12)
    for sx in (-1, 1):
        c.circ(sx * 2.4, -2.9, 1.5, GOLD)
        c.line([(sx * 1.8, 2.6), (sx * 2.7, 3.9)], 1.0, '#8a1c24')
    c.circ(0, 0.2, 3.4, RED)
    c.circ(0, 0.2, 2.4, CREAM)
    c.line([(0, 0.2), (0, -1.2)], 0.5, INK)
    c.line([(0, 0.2), (1.0, 0.7)], 0.5, INK)
    c.outline(OL, INK)
    return c


def stopwatch():
    c = Cv(12, 12)
    c.rrect(0, -4.4, 2.6, 1.6, 0.5, '#8b91a6')
    c.rrect(3.2, -3.0, 1.6, 1.6, 0.5, '#8b91a6', rot=0.8)
    c.circ(0, 0.6, 3.9, '#565c6e')
    c.circ(0, 0.6, 2.9, WHITE)
    c.poly([(0, 0.6), (0, -2.3), (2.4, -0.8)], ORANGE)
    c.circ(0, 0.6, 0.6, INK)
    c.outline(OL, INK)
    return c


def pedometer():
    c = Cv(12, 12)
    c.rrect(0, 0, 7.4, 8.4, 2.0, '#3fae62')
    c.rrect(0, -1.2, 5.4, 3.6, 0.8, '#d8f8c8')
    c.ell(-1.2, -1.2, 0.8, 1.2, INK)
    c.ell(1.2, -1.2, 0.8, 1.2, INK)
    c.circ(-1.3, 2.6, 0.7, WHITE)
    c.circ(1.3, 2.6, 0.7, GOLD)
    c.outline(OL, INK)
    return c


# ---------------------------------------------------------------- props
def lamp():
    c = Cv(30, 30)
    c.circ(0, 0, 10.5, '#3a3f4c')
    c.circ(0, -0.6, 9.4, '#565c6e')
    c.circ(0, -0.6, 7.0, '#ffe27a')
    c.circ(-1.8, -2.4, 2.4, '#fffbe0')
    for a in range(4):
        x, y = math.cos(a * math.pi / 2), math.sin(a * math.pi / 2)
        c.rrect(x * 10.0, y * 10.0 - 0.4, 4.0, 3.0, 0.8, '#2b2f3a', rot=a * math.pi / 2)
    c.outline(OL, INK)
    return c


def pickup(kind):
    if kind == 'freeze':
        c = badge('#5ac8f0')
        flake(c, 0, 0, 3.9, 1.0)
    elif kind == 'double':
        c = badge('#e0486a')
        for y in (-1.7, 1.7):
            c.line([(-3.2, y), (1.4, y)], 1.2, WHITE)
            c.poly([(1.0, y - 1.7), (3.8, y), (1.0, y + 1.7)], WHITE)
    c.outline(OL, INK)
    return c


def flake(c, x, y, r, w, fill=WHITE):
    for i in range(3):
        a = i * math.pi / 3 + math.pi / 6
        c.line([(x - r * math.cos(a), y - r * math.sin(a)), (x + r * math.cos(a), y + r * math.sin(a))], w, fill)


# ---------------------------------------------------------------- upgrade icons
def icon(kind):
    f = {'gravity': TIME, 'frost': SHOT, 'spite': BODY, 'pockets': BODY, 'hunter': SHOT, 'echo': RARE,
         'perpetual': COMBO, 'zero': COMBO}[kind]
    c = Cv(20, 20)
    c.rrect(0, 0.8, 16, 15.4, 4, mix(f, '#000000', 0.32))
    c.rrect(0, -0.4, 16, 15, 4, f)
    c.rrect(0, -6.2, 11, 1.1, 0.5, mix(f, WHITE, 0.4))
    W = WHITE
    if kind == 'gravity':
        c.circ(0, 0, 2.0, W)
        for i in range(4):
            a = i * math.pi / 2 + math.pi / 4
            x, y = math.cos(a), math.sin(a)
            c.line([(x * 6.0, y * 6.0), (x * 4.2, y * 4.2)], 1.1, W)
            px, py = -y, x
            c.poly([(x * 3.0, y * 3.0), (x * 4.8 + px * 1.4, y * 4.8 + py * 1.4), (x * 4.8 - px * 1.4, y * 4.8 - py * 1.4)], W)
    elif kind == 'frost':
        flake(c, 1.6, -0.6, 4.2, 1.1)
        c.line([(-5.4, 4.0), (-1.4, 1.2)], 1.4, W)
    elif kind == 'spite':
        for i in range(8):
            a = i * math.pi / 4
            c.poly([(2.0 * math.cos(a - 0.4), 2.0 * math.sin(a - 0.4)), (5.8 * math.cos(a), 5.8 * math.sin(a)),
                    (2.0 * math.cos(a + 0.4), 2.0 * math.sin(a + 0.4))], W)
        c.circ(0, 0, 2.6, W)
        c.circ(0, 0, 1.2, f)
    elif kind == 'pockets':
        c.poly([(-4.8, -3.4), (4.8, -3.4), (4.4, 3.0), (0, 5.4), (-4.4, 3.0)], W)
        c.rect(-4.8, -1.6, 4.8, -0.6, f)
        c.circ(0, 1.8, 1.2, f)
    elif kind == 'hunter':
        c.poly([(-4.6, 2.0), (-5.0, -3.0), (-2.4, -0.8), (0, -4.4), (2.4, -0.8), (5.0, -3.0), (4.6, 2.0)], W)
        c.rect(-4.6, 3.0, 4.6, 4.6, W)
    elif kind == 'echo':
        for i, x in enumerate((-3.6, -0.4, 3.0)):
            c.ring(-5.0, 0, 3.4 + i * 3.1, 1.3, W, a0=-0.75, a1=0.75)
        c.circ(-4.6, 0, 1.6, W)
    elif kind == 'perpetual':
        c.ring(0, 0, 4.2, 1.3, W, a0=0.5, a1=math.pi * 0.92)
        c.ring(0, 0, 4.2, 1.3, W, a0=math.pi + 0.5, a1=math.pi * 1.92)
        c.poly([(-6.4, 0.6), (-1.9, 0.6), (-4.2, -2.6)], W)
        c.poly([(6.4, -0.6), (1.9, -0.6), (4.2, 2.6)], W)
    elif kind == 'zero':
        c.ring(0, 0, 4.9, 1.0, W)
        flake(c, 0, 0, 3.0, 0.9)
    c.outline(OL, INK)
    return c


def main():
    save(bean('#2a556e', w=11.0, h=13.0, detail=d_agent), 'body_agent')
    save(bean('#f2b83a', w=12.0, h=12.5, detail=d_engineer), 'body_engineer')
    save(sentry(), 'body_sentry')
    save(bean(CREAM, w=14.6, h=15.5, detail=d_dealer), 'body_dealer')
    save(bean('#f4f6fb', detail=d_double), 'body_double')
    save(Cv(4, 4), 'blank')
    save(eyes_red(), 'eyes_red')
    for k in ('bowler', 'cap', 'visor', 'double', 'cowboy', 'party'):
        save(hat(k), 'hat_' + k)
    for k in ('wrench', 'cards'):
        save(item(k), k)
    save(card_bullet(), 'bullet_card')
    save(hourglass(), 'watch_hour')
    save(alarm(), 'watch_alarm')
    save(stopwatch(), 'watch_stop')
    save(pedometer(), 'watch_step')
    save(lamp(), 'lamp')
    for k in ('freeze', 'double'):
        save(pickup(k), 'pk_' + k)
    for k in ('gravity', 'frost', 'spite', 'pockets', 'hunter', 'echo', 'perpetual', 'zero'):
        save(icon(k), 'icon_' + k)


if __name__ == '__main__':
    main()
