"""Third batch of flat cartoon art: thief, magician, three more bosses, hats, pickups, upgrade icons, pendulum.
Run: python tools/gen_parts3.py"""
import math, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from artlib import Cv, mix
from gen_parts import bean, bullet, INK, OL, CYAN, ORANGE, CREAM, GOLD, OUT
from gen_parts2 import badge, heart_shape, TIME, SHOT, BODY, RARE, COMBO

WHITE = '#ffffff'
RED = '#e0343c'
SAVED = []


def save(c, name):
    c.save(os.path.join(OUT, 'p_' + name + '.png'))
    SAVED.append('p_' + name + '.png')


# ---------------------------------------------------------------- bodies
def d_thief(c, w, h):
    for i in range(3):
        y = h * (0.1 + i * 0.14)
        c.rect(-w * 0.48, y, w * 0.48, y + h * 0.07, CREAM)


def d_magician(c, w, h):
    c.poly([(-w * 0.5, h * 0.06), (-w * 0.16, h * 0.06), (-w * 0.42, h * 0.48)], '#c8324e')
    c.poly([(w * 0.5, h * 0.06), (w * 0.16, h * 0.06), (w * 0.42, h * 0.48)], '#c8324e')
    c.poly([(-2.6, h * 0.1), (-2.6, h * 0.24), (2.6, h * 0.1), (2.6, h * 0.24)], GOLD)


def gear(c, x, y, r, fill, hole, n=8):
    for i in range(n):
        a = i * 2 * math.pi / n
        c.rrect(x + r * math.cos(a), y + r * math.sin(a), r * 0.62, r * 0.5, r * 0.1, fill, rot=a)
    c.circ(x, y, r * 0.95, fill)
    c.circ(x, y, r * 0.42, hole)


def d_clock(c, w, h):
    c.poly([(-3.0, h * 0.05), (3.0, h * 0.05), (0, h * 0.34)], CREAM)
    c.poly([(-1.0, h * 0.05), (1.0, h * 0.05), (0, h * 0.36)], '#1fa8b8')
    gear(c, w * 0.3, h * 0.33, 1.7, GOLD, '#6b4326')
    c.ring(-w * 0.2, h * 0.24, 2.0, 0.5, GOLD, a0=0, a1=math.pi)


def d_demo(c, w, h):
    for i in range(4):
        x = -w * 0.44 + i * w * 0.26
        c.poly([(x, h * 0.48), (x + w * 0.11, h * 0.48), (x + w * 0.2, h * 0.28), (x + w * 0.09, h * 0.28)], INK)
    for sx in (-1, 1):
        c.rect(sx * w * 0.28 - 0.8, h * 0.04, sx * w * 0.28 + 0.8, h * 0.28, '#fff1b8')


def d_warden(c, w, h):
    for i in range(3):
        c.circ(0, h * (0.13 + i * 0.13), 0.75, GOLD)
    c.poly([(-w * 0.36, h * 0.12), (-w * 0.16, h * 0.12), (-w * 0.16, h * 0.24), (-w * 0.26, h * 0.32), (-w * 0.36, h * 0.24)], GOLD)
    for sx in (-1, 1):
        c.rrect(sx * w * 0.42, h * 0.09, 2.6, 1.6, 0.6, GOLD)


# ---------------------------------------------------------------- faces
def eyes(kind):
    c = Cv(14, 7)
    if kind == 'mask':
        c.rrect(0, 0, 9.4, 3.4, 1.6, INK)
        for x in (-2.1, 2.1):
            c.ell(x, 0, 1.15, 1.1, WHITE)
            c.circ(x + 0.3, 0.1, 0.55, INK)
    elif kind == 'sly':
        for sx in (-1, 1):
            c.ell(sx * 2.0, 0.3, 1.0, 1.2, INK)
            c.circ(sx * 2.0 + 0.3, 0.0, 0.35, WHITE)
        c.line([(-3.4, -1.2), (-0.9, -1.8)], 0.7, INK)
        c.line([(0.9, -1.2), (3.4, -2.0)], 0.7, INK)
    elif kind == 'loupe':
        c.ell(-2.2, 0.2, 1.0, 1.4, INK)
        c.circ(-1.9, -0.3, 0.4, WHITE)
        c.circ(2.3, 0, 2.6, INK)
        c.circ(2.3, 0, 2.0, GOLD)
        c.circ(2.3, 0, 1.35, CYAN)
        c.circ(2.8, -0.5, 0.4, WHITE)
    elif kind == 'stern':
        for sx in (-1, 1):
            c.ell(sx * 2.1, 0.7, 1.0, 1.0, INK)
        c.rrect(0, -1.1, 8.6, 1.3, 0.5, INK)
        c.rrect(0, 2.7, 5.4, 1.2, 0.6, '#4a3628')
    return c


# ---------------------------------------------------------------- hats
def star(c, x, y, r, fill):
    pts = []
    for i in range(10):
        rr = r if i % 2 == 0 else r * 0.45
        a = -math.pi / 2 + i * math.pi / 5
        pts.append((x + rr * math.cos(a), y + rr * math.sin(a)))
    c.poly(pts, fill)


def hat(kind):
    c = Cv(26, 20)
    if kind == 'beanie':
        c.rrect(0, 0.6, 10.8, 7.0, 3.4, '#2b2f3a')
        c.rrect(0, 3.4, 11.8, 2.2, 1.0, '#454b5c')
        c.circ(0, -3.4, 1.5, '#454b5c')
    elif kind == 'wizard':
        c.poly([(-4.8, 3.4), (4.8, 3.4), (2.6, -2.4), (5.2, -7.0), (0.4, -5.6)], '#3b3f9c')
        c.ell(0, 3.6, 9.0, 2.0, '#2f3280')
        c.rect(-4.7, 1.6, 4.7, 3.2, '#c8324e')
        star(c, 0.4, -1.0, 1.8, GOLD)
    elif kind == 'gear':
        c.ell(0, 3.8, 8.8, 2.0, '#5a3820')
        c.rrect(0, -1.4, 9.8, 9.4, 1.4, '#6b4326')
        c.rect(-4.9, 1.2, 4.9, 3.0, '#1fa8b8')
        c.ell(0, 4.0, 8.8, 1.3, '#5a3820')
        gear(c, 2.8, -0.6, 2.3, GOLD, '#6b4326')
    elif kind == 'hard':
        c.ell(0, 3.4, 8.2, 1.8, '#e0a92e')
        c.rrect(0, 0.2, 12.0, 7.4, 3.7, GOLD)
        c.rrect(0, -1.2, 2.6, 7.0, 1.0, '#ffe27a')
        c.rect(-6.0, 2.0, 6.0, 3.2, '#e0a92e')
    elif kind == 'warden':
        c.rrect(0, -0.6, 14.0, 5.6, 2.6, '#26386b')
        c.rrect(0, 2.2, 11.4, 2.6, 0.8, INK)
        c.ell(0, 4.0, 5.6, 1.4, INK)
        star(c, 0, -0.6, 1.9, GOLD)
    elif kind == 'gold':
        c.ell(0, 3.0, 8.4, 2.3, '#e0a92e')
        c.rrect(0, -0.8, 9.0, 7.0, 3.0, GOLD)
        c.rect(-4.5, 0.6, 4.5, 2.4, WHITE)
        c.ell(0, 3.2, 8.4, 1.5, '#e0a92e')
        c.rrect(-1.6, -2.4, 2.4, 1.6, 0.8, '#fff3c0')
    elif kind == 'halo':
        c.outline(OL, INK)
        ring = Cv(26, 20)
        pts = [(5.6 * math.cos(i * math.pi / 24), -2.4 + 1.9 * math.sin(i * math.pi / 24)) for i in range(49)]
        ring.line(pts, 1.5, GOLD)
        ring.outline(OL, INK)
        ring.line(pts[26:36], 0.6, '#fff3c0')
        return ring
    c.outline(OL, INK)
    return c


# ---------------------------------------------------------------- held items
def item(kind):
    c = Cv(32, 16)
    if kind == 'wand':
        c.rrect(4.0, 0, 11.0, 1.7, 0.6, INK)
        c.rrect(8.8, 0, 2.4, 1.7, 0.6, WHITE)
        c.outline(OL * 0.7, INK)
        star(c, 11.6, 0, 2.4, GOLD)
        return c
    if kind == 'sack':
        c.ell(3.0, 0.6, 4.2, 3.8, '#c98a4e')
        c.poly([(-1.6, -1.8), (0.6, -3.4), (1.4, -1.2)], '#a56c38')
        c.rrect(3.2, 0.8, 0.9, 3.4, 0.3, CREAM)
        c.rrect(3.2, 0.8, 2.8, 0.9, 0.3, CREAM)
    elif kind == 'staff':
        c.rrect(1.0, 0, 17.0, 1.8, 0.7, '#6b4326')
        c.circ(10.4, 0, 4.2, GOLD)
        c.circ(10.4, 0, 3.0, CREAM)
        c.line([(10.4, 0), (10.4, -2.0)], 0.6, INK)
        c.line([(10.4, 0), (11.8, 0.8)], 0.6, INK)
    c.outline(OL, INK)
    return c


# ---------------------------------------------------------------- pickups and props
def pickup(kind):
    if kind == 'recall':
        c = badge('#3a78d8')
        c.ring(0, 0, 2.7, 1.2, WHITE, a0=-0.4, a1=math.pi * 1.35)
        c.poly([(-2.9, -4.0), (0.9, -3.0), (-2.0, -0.4)], WHITE)
    elif kind == 'armor':
        c = badge('#e0a92e')
        c.poly([(-3.2, -3.2), (3.2, -3.2), (3.2, 0.4), (0, 3.8), (-3.2, 0.4)], WHITE)
        c.poly([(0, -2.0), (2.0, -2.0), (2.0, 0.1), (0, 2.3)], GOLD)
    c.outline(OL, INK)
    return c


def bob():
    c = Cv(56, 56)
    c.circ(0, 0, 20, '#b8791e')
    c.circ(0, -0.8, 19, GOLD)
    c.ring(0, -0.8, 14.5, 1.4, '#e0a92e')
    c.circ(0, -0.8, 5.4, '#e0a92e')
    for i in range(12):
        a = i * math.pi / 6
        c.circ(11 * math.cos(a), -0.8 + 11 * math.sin(a), 0.9, '#b8791e')
    c.ell(-7.5, -9.5, 5.0, 2.6, '#fff3c0', rot=-0.7)
    c.outline(1.2, INK)
    return c


# ---------------------------------------------------------------- upgrade icons
def icon(kind):
    f = {'ricochet': SHOT, 'shave': BODY, 'borrowed': TIME, 'cold': TIME, 'second': RARE, 'pinball': COMBO,
         'slipstream': COMBO}[kind]
    c = Cv(20, 20)
    c.rrect(0, 0.8, 16, 15.4, 4, mix(f, '#000000', 0.32))
    c.rrect(0, -0.4, 16, 15, 4, f)
    c.rrect(0, -6.2, 11, 1.1, 0.5, mix(f, WHITE, 0.4))
    W = WHITE
    if kind == 'ricochet':
        c.rect(-5.4, 3.6, 5.4, 4.8, mix(f, '#000000', 0.45))
        c.line([(-4.8, -3.6), (0, 2.6), (3.4, -1.8)], 1.4, W)
        c.poly([(1.6, -2.6), (5.2, -4.4), (4.8, -0.2)], W)
    elif kind == 'shave':
        c.circ(-1.8, 1.0, 2.6, W)
        c.line([(-4.8, -4.4), (5.0, -2.2)], 1.3, W)
        for x, y in ((3.0, 1.4), (3.6, 4.0)):
            c.line([(x, y), (x + 1.8, y)], 0.9, W)
    elif kind == 'borrowed':
        c.ring(0, 0, 4.4, 1.1, W)
        c.line([(0, 0), (0, -2.6)], 1.0, W)
        c.line([(0, 0), (1.8, 1.0)], 1.0, W)
        c.rect(3.0, 3.0, 6.2, 4.2, W)
        c.rect(4.0, 2.0, 5.2, 5.2, W)
    elif kind == 'cold':
        for i in range(3):
            a = i * math.pi / 3
            dx, dy = 5.0 * math.cos(a), 5.0 * math.sin(a)
            c.line([(-dx, -dy - 0.2), (dx, dy - 0.2)], 1.0, W)
        for i in range(6):
            a = i * math.pi / 3
            x, y = 3.2 * math.cos(a), 3.2 * math.sin(a) - 0.2
            for s in (-0.7, 0.7):
                c.line([(x, y), (x + 1.7 * math.cos(a + s), y + 1.7 * math.sin(a + s))], 0.7, W)
    elif kind == 'second':
        heart_shape(c, 0, -0.6, 4.0, W)
        c.line([(-3.6, 0.2), (-1.2, 0.2), (0, -2.2), (1.2, 2.2), (2.0, 0.2), (3.6, 0.2)], 0.8, f)
    elif kind == 'pinball':
        c.line([(-5.0, 3.6), (-2.6, -3.8), (0.4, 3.6), (3.0, -3.0)], 1.1, W)
        c.circ(4.0, -4.0, 1.9, W)
    elif kind == 'slipstream':
        for y, x0 in ((-3.2, -2.2), (0, -5.0), (3.2, -2.2)):
            c.line([(x0, y), (2.4, y)], 1.2, W)
        c.poly([(1.6, -3.6), (5.8, 0), (1.6, 3.6)], W)
    c.outline(OL, INK)
    return c


def main():
    save(bean('#2b2f3a', w=10.4, h=12.0, detail=d_thief), 'body_thief')
    save(bean('#3b3f9c', w=10.6, h=13.4, detail=d_magician), 'body_magician')
    save(bean('#6b4326', w=15.0, h=15.5, detail=d_clock), 'body_clock')
    save(bean('#ff8a2a', w=16.6, h=15.0, detail=d_demo), 'body_demo')
    save(bean('#26386b', w=16.8, h=16.0, detail=d_warden), 'body_warden')
    for k in ('mask', 'sly', 'loupe', 'stern'):
        save(eyes(k), 'eyes_' + k)
    for k in ('beanie', 'wizard', 'gear', 'hard', 'warden', 'gold', 'halo'):
        save(hat(k), 'hat_' + k)
    for k in ('wand', 'sack', 'staff'):
        save(item(k), k)
    for k in ('recall', 'armor'):
        save(pickup(k), 'pk_' + k)
    save(bob(), 'pendulum')
    save(bullet('#b06aff', '#f3e4ff'), 'bullet_magic')
    for k in ('ricochet', 'shave', 'borrowed', 'cold', 'second', 'pinball', 'slipstream'):
        save(icon(k), 'icon_' + k)


if __name__ == '__main__':
    main()
