"""Fifth batch of flat cartoon art: juggler, captain and nesting doll, two bosses, the pawnbroker,
hats, the cuckoo clock, cogs, pickups and upgrade icons.
Run: python tools/gen_parts5.py"""
import math, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from artlib import Cv, mix
from gen_parts import bean, INK, OL, CYAN, ORANGE, CREAM, GOLD, OUT
from gen_parts2 import badge, TIME, SHOT, BODY, RARE, COMBO
from gen_parts3 import star, gear

WHITE = '#ffffff'
RED = '#e0343c'
GREEN = '#2f9a5c'
NIGHT = '#2b2f7a'
CURSE = '#8a1c34'


def save(c, name):
    c.save(os.path.join(OUT, 'p_' + name + '.png'))


# ---------------------------------------------------------------- bodies
def d_juggler(c, w, h):
    c.rrect(-w * 0.25, h * 0.27, w * 0.48, h * 0.42, 2.2, '#3dd6d8')
    c.rect(-w * 0.2, h * 0.06, 0, h * 0.48, '#3dd6d8')
    for i in range(3):
        c.circ(0, h * (0.14 + i * 0.13), 0.7, GOLD)
    for x in (-3.4, -1.2, 1.2, 3.4):
        c.poly([(x - 1.2, h * 0.03), (x + 1.2, h * 0.03), (x, h * 0.16)], CREAM)


def d_captain(c, w, h):
    c.poly([(-2.2, h * 0.05), (2.2, h * 0.05), (0, h * 0.3)], CREAM)
    for sx in (-1, 1):
        c.rrect(sx * w * 0.42, h * 0.09, 3.0, 1.6, 0.7, GOLD)
        for i in range(3):
            c.circ(sx * 1.9, h * (0.2 + i * 0.11), 0.55, GOLD)
    c.line([(-w * 0.44, h * 0.12), (w * 0.3, h * 0.46)], 1.3, RED, caps=False)


def d_conductor(c, w, h):
    c.poly([(-3.0, h * 0.05), (3.0, h * 0.05), (1.6, h * 0.5), (-1.6, h * 0.5)], WHITE)
    for sx in (-1, 1):
        c.poly([(0, h * 0.11), (sx * 2.8, h * 0.05), (sx * 2.8, h * 0.18)], RED)
    for i in range(2):
        c.circ(0, h * (0.25 + i * 0.11), 0.6, INK)


def d_astronomer(c, w, h):
    star(c, 0, h * 0.28, 2.6, GOLD)
    for (x, y, r) in ((-4.6, 0.16, 0.6), (4.8, 0.2, 0.5), (-3.8, 0.4, 0.5), (4.0, 0.42, 0.7)):
        c.circ(x, h * y, r, WHITE)


def d_broker(c, w, h):
    for sx in (-1, 1):
        c.poly([(sx * w * 0.5, h * 0.05), (sx * w * 0.14, h * 0.05), (sx * w * 0.06, h * 0.5), (sx * w * 0.32, h * 0.5), (sx * w * 0.5, h * 0.34)], '#7a45c8')
    c.ring(1.2, h * 0.26, 2.0, 0.6, GOLD, a0=0.2, a1=math.pi - 0.2)


def doll():
    """A nesting doll: shawl, apron and painted flower. Used at three sizes."""
    c = Cv(24, 24)
    c.rrect(0, 1.8, 13.0, 10.4, 5.0, '#d8323c')
    c.rrect(0, -3.2, 10.6, 8.6, 4.3, '#d8323c')
    c.ell(0, -2.9, 3.9, 3.6, '#f6d2ac')
    c.poly([(-2.9, -4.6), (2.9, -4.6), (0, -6.6)], '#5a3420')
    c.circ(-2.3, -1.9, 0.8, '#ff9aa8')
    c.circ(2.3, -1.9, 0.8, '#ff9aa8')
    c.ell(0, 3.4, 4.2, 3.0, '#ffe08a')
    for i in range(5):
        a = -math.pi / 2 + i * 2 * math.pi / 5
        c.circ(1.4 * math.cos(a), 3.4 + 1.4 * math.sin(a), 0.9, '#3f78c8')
    c.circ(0, 3.4, 0.8, WHITE)
    c.rect(-6.4, 0.3, 6.4, 1.0, '#8a1c24')
    c.outline(OL, INK)
    return c


def eyes_doll():
    c = Cv(12, 6)
    for x in (-1.5, 1.5):
        c.circ(x, 0, 0.75, INK)
        c.line([(x - 0.9, -1.1), (x + 0.9, -1.1)], 0.4, INK)
    return c


def eyes_grand():
    """Closed, self-important eyes with a monocle on one side."""
    c = Cv(12, 6)
    c.ring(-2.2, 0.6, 1.2, 0.6, INK, a0=math.pi * 1.1, a1=math.pi * 1.9)
    c.circ(2.2, 0.0, 1.9, INK)
    c.circ(2.2, 0.0, 1.4, '#dff6ff')
    c.circ(2.3, 0.2, 0.7, INK)
    c.outline(0.25, INK)
    return c


# ---------------------------------------------------------------- hats
def hat(kind):
    c = Cv(26, 20)
    if kind == 'maestro':
        # powdered wig
        for (x, y, r) in ((-5.0, 1.8, 2.5), (5.0, 1.8, 2.5), (-5.6, 4.8, 2.0), (5.6, 4.8, 2.0), (-3.2, -1.6, 3.0), (3.2, -1.6, 3.0), (0, -2.8, 3.4)):
            c.circ(x, y, r, '#eceff6')
        c.rrect(0, 0.4, 10.0, 4.4, 2.0, '#eceff6')
        for (x, y) in ((-3.2, -1.6), (3.2, -1.6), (0, -3.0), (-5.0, 2.0), (5.0, 2.0)):
            c.ring(x, y, 1.3, 0.45, '#b6bccc', a0=0.3, a1=4.2)
    elif kind == 'planet':
        c.circ(0, -1.4, 5.0, '#f0802a')
        c.rrect(0, -2.6, 9.0, 1.1, 0.5, '#ffb46a')
        c.rrect(0, 0.2, 9.4, 1.0, 0.5, '#c9601a')
        c.ell(0, -0.8, 10.6, 2.6, GOLD, rot=-0.22)
        c.ell(0, -0.8, 8.0, 1.5, INK, rot=-0.22)
        c.poly([(-4.9, -2.0), (4.9, -3.6), (3.6, -5.4), (0, -6.6), (-3.6, -5.2)], '#f0802a')
        c.rrect(0, -3.8, 7.0, 1.1, 0.5, '#ffb46a')
    elif kind == 'jester':
        c.poly([(-5.4, 3.4), (-0.2, 3.4), (-0.6, -3.4), (-5.2, -4.0), (-9.6, 1.0), (-5.6, 0.4)], '#ff5fb0')
        c.poly([(5.4, 3.4), (-0.2, 3.4), (0.6, -3.4), (5.2, -4.0), (9.6, 1.0), (5.6, 0.4)], '#3dd6d8')
        c.rrect(0, 3.0, 11.6, 2.0, 0.9, GOLD)
        for sx in (-1, 1):
            c.circ(sx * 9.4, 1.9, 1.5, GOLD)
    elif kind == 'admiral':
        c.poly([(-9.8, 2.8), (-6.4, -2.6), (0, -5.8), (6.4, -2.6), (9.8, 2.8), (0, 0.9)], '#22365f')
        c.line([(-9.0, 2.2), (-6.0, -2.0), (0, -4.8), (6.0, -2.0), (9.0, 2.2)], 0.9, GOLD)
        c.circ(0, -1.6, 1.8, RED)
        c.circ(0, -1.6, 0.9, WHITE)
    elif kind == 'scarf':
        c.rrect(0, 0.8, 12.4, 8.4, 4.0, '#3f78c8')
        c.rrect(0, 4.4, 9.6, 4.0, 2.0, '#3f78c8')
        for (x, y) in ((-3.6, -0.8), (0, -2.0), (3.6, -0.8), (-4.8, 2.6), (4.8, 2.6)):
            c.circ(x, y, 0.9, '#ffe08a')
        c.rrect(0, 4.2, 7.4, 2.6, 1.2, INK)
    elif kind == 'propeller':
        c.rrect(0, 1.0, 10.8, 6.4, 3.0, RED)
        c.poly([(-1.8, -2.2), (1.8, -2.2), (2.2, 4.0), (-2.2, 4.0)], GOLD)
        c.rrect(0, 3.8, 12.0, 1.8, 0.8, '#3f78c8')
        c.rect(-0.5, -5.0, 0.5, -2.0, '#8b91a6')
        c.ell(-3.4, -5.2, 3.5, 1.2, CYAN, rot=0.14)
        c.ell(3.4, -5.2, 3.5, 1.2, '#ffe08a', rot=-0.14)
    elif kind == 'explorer':
        c.ell(0, 2.8, 9.8, 2.3, '#c9b27a')
        c.rrect(0, -1.0, 10.6, 7.4, 3.6, '#e6d3a0')
        c.rect(-5.3, 0.6, 5.3, 2.0, '#8a5a34')
        c.rect(-0.4, -4.4, 0.4, 0.6, '#c9b27a')
    elif kind == 'broker':
        c.ell(0, 3.4, 8.2, 1.9, '#4a2a7c')
        c.rrect(0, -1.0, 9.0, 8.6, 1.6, '#7a45c8')
        c.rect(-4.5, 1.0, 4.5, 2.6, GOLD)
        gear(c, 2.6, -0.4, 2.0, GOLD, '#7a45c8')
    elif kind == 'scholar':
        c.rrect(0, 1.8, 9.6, 4.6, 1.6, '#22365f')
        c.poly([(-10.0, -1.6), (0, -5.2), (10.0, -1.6), (0, 2.0)], '#2f4a80')
        c.line([(0, -1.6), (7.4, -0.8), (7.4, 3.0)], 0.7, GOLD)
        c.rrect(7.4, 4.0, 1.7, 2.6, 0.5, GOLD)
    c.outline(OL, INK)
    return c


# ---------------------------------------------------------------- held items
def item(kind):
    c = Cv(32, 16)
    if kind == 'pin':
        pin(c, 5.0, 0, 1.0)
    elif kind == 'megaphone':
        c.poly([(0.4, -1.5), (9.0, -4.8), (9.0, 4.8), (0.4, 1.5)], '#f4f6fb')
        c.ell(9.0, 0, 1.6, 4.8, RED)
        c.rrect(0, 0, 3.0, 3.8, 1.0, RED)
    elif kind == 'baton_c':
        c.line([(0, 0), (13.0, 0)], 0.9, WHITE)
        c.circ(-0.6, 0, 1.5, '#8a5a34')
    elif kind == 'telescope':
        c.rrect(1.0, 0, 7.0, 3.0, 0.8, '#8a5a34')
        c.rrect(6.4, 0, 6.0, 4.2, 0.8, GOLD)
        c.rrect(10.6, 0, 4.6, 5.4, 0.9, '#8a5a34')
        c.rrect(12.8, 0, 1.2, 5.8, 0.4, '#dff6ff')
    c.outline(OL, INK)
    return c


def pin(c, x, y, k):
    c.ell(x + 2.6 * k, y, 3.3 * k, 1.9 * k, CREAM)
    c.rrect(x - 1.6 * k, y, 5.0 * k, 1.5 * k, 0.7 * k, CREAM)
    c.circ(x - 4.2 * k, y, 1.1 * k, CREAM)
    c.rect(x - 1.4 * k, y - 0.85 * k, x - 0.2 * k, y + 0.85 * k, RED)
    c.rect(x + 1.6 * k, y - 1.8 * k, x + 2.8 * k, y + 1.8 * k, RED)


def bullet(kind):
    c = Cv(22, 14)
    if kind == 'pin':
        pin(c, 0.6, 0, 1.15)
    elif kind == 'note':
        c.ell(-1.6, 2.0, 2.6, 2.0, '#ff6ab0', rot=-0.3)
        c.rect(0.1, -4.4, 1.1, 1.6, '#ff6ab0')
        c.poly([(0.1, -4.6), (4.2, -2.6), (4.2, -0.6), (0.1, -2.4)], '#ff6ab0')
        c.circ(-2.4, 1.5, 0.7, '#ffd0e6')
    elif kind == 'planet':
        c.circ(0, 0, 3.6, '#8f7bff')
        c.circ(-1.2, -1.2, 1.1, '#cfc6ff')
        c.ell(0, 0.2, 6.2, 1.5, '#ffe08a', rot=-0.3)
        c.ell(0, -0.1, 4.4, 0.8, '#8f7bff', rot=-0.3)
    elif kind == 'star':
        for i in range(3):
            c.poly([(-9.0 + i * 1.6, 0), (0, -2.0 + i * 0.5), (0, 2.0 - i * 0.5)], ('#f0802a', '#ffb46a', '#ffe9a8')[i])
        star(c, 1.6, 0, 4.4, '#ffe27a')
    c.outline(OL, INK)
    return c


def cuckoo():
    c = Cv(12, 12)
    c.rect(-2.9, -1.4, 2.9, 3.4, '#8a5a34')
    c.poly([(-4.5, -0.8), (0, -4.8), (4.5, -0.8)], '#5f3b20')
    c.circ(0, 1.3, 1.9, CREAM)
    c.line([(0, 1.3), (0, 0.2)], 0.5, INK)
    c.line([(0, 1.3), (0.9, 1.7)], 0.5, INK)
    c.circ(0, -2.1, 1.0, CYAN)
    c.poly([(0.7, -2.4), (2.1, -2.0), (0.7, -1.7)], ORANGE)
    c.circ(-1.4, 4.4, 0.7, GOLD)
    c.circ(1.4, 4.4, 0.7, GOLD)
    c.outline(OL, INK)
    return c


def cog():
    c = Cv(14, 14)
    gear(c, 0, 0, 4.4, GOLD, '#8a5a1a')
    c.ring(0, 0, 3.0, 0.5, '#fff1b8', a0=3.4, a1=5.0)
    c.outline(OL, INK)
    return c


def horse(body):
    """Carousel horse seen from the side."""
    c = Cv(24, 24)
    c.rect(-0.5, -11.0, 0.5, 10.0, GOLD)
    for (x0, x1) in ((-4.0, -6.4), (-2.6, -3.4), (3.0, 5.6), (4.0, 7.2)):
        c.line([(x0, 2.0), (x1, 6.6)], 1.7, body)
    c.ell(0, 1.0, 6.0, 3.2, body)
    c.poly([(3.0, 1.0), (5.6, -6.6), (8.6, -5.6), (6.4, 1.6)], body)
    c.ell(8.4, -5.4, 2.8, 1.6, body, rot=0.4)
    c.line([(4.2, -5.6), (3.2, -2.0), (1.6, -0.6)], 1.4, '#ffe08a')
    c.line([(-5.6, 0.2), (-8.0, 3.4)], 1.5, '#ffe08a')
    c.rrect(0, -1.0, 4.8, 2.6, 1.0, RED)
    c.circ(8.0, -6.0, 0.5, INK)
    c.outline(OL, INK)
    return c


def pickup(kind):
    if kind == 'purse':
        c = badge('#8a5a34')
        c.poly([(-1.8, -2.2), (1.8, -2.2), (3.6, 2.2), (0, 3.9), (-3.6, 2.2)], '#e6c47a')
        c.rrect(0, -2.6, 4.2, 1.2, 0.5, '#c98a1e')
        gear(c, 0, 1.0, 1.5, GOLD, '#8a5a1a')
    c.outline(OL, INK)
    return c


# ---------------------------------------------------------------- upgrade icons
FILL = {'decoy': TIME, 'last': TIME, 'chain': SHOT, 'first': SHOT, 'interest': BODY, 'encore': TIME, 'orbit': RARE, 'mirage': COMBO,
        'hot': CURSE, 'crowd': CURSE, 'cracked': CURSE, 'blood': CURSE, 'jinx': CURSE}


def icon(kind):
    f = FILL[kind]
    c = Cv(20, 20)
    c.rrect(0, 0.8, 16, 15.4, 4, mix(f, '#000000', 0.32))
    c.rrect(0, -0.4, 16, 15, 4, f)
    c.rrect(0, -6.2, 11, 1.1, 0.5, mix(f, WHITE, 0.4))
    W = WHITE
    pale = mix(f, W, 0.5)
    if kind in ('decoy', 'mirage'):
        for (x, fill) in ((-2.4, pale), (1.6, W)):
            c.circ(x, -1.8, 2.2, fill)
            c.rrect(x, 3.0, 5.2, 4.6, 2.0, fill)
            c.rect(x - 3.2, -3.4, x + 3.2, -2.5, fill)
            c.rrect(x, -4.4, 3.8, 2.4, 0.9, fill)
        if kind == 'mirage':
            star(c, 4.6, 3.6, 2.9, '#ff5a4a')
    elif kind == 'last':
        c.ring(0, 0, 4.9, 1.1, W)
        c.poly([(0, 0), (0, -3.9), (-1.9, -3.4)], W)
        c.line([(0, 0), (0, -3.4)], 1.0, W)
        c.circ(0, 0, 0.9, W)
    elif kind == 'chain':
        c.line([(-5.2, 3.6), (-1.0, -2.6)], 1.3, W)
        c.line([(-1.0, -2.6), (4.2, 1.6)], 1.3, W)
        for (x, y) in ((-5.0, 3.4), (-1.0, -3.0), (4.6, 2.0)):
            c.circ(x, y, 1.9, W)
            c.circ(x, y, 0.8, f)
    elif kind == 'first':
        c.rrect(0, 3.4, 8.0, 2.6, 0.8, W)
        c.poly([(-2.2, 2.4), (2.2, 2.4), (1.4, -4.8), (-0.4, -4.8), (-2.8, -3.0), (-0.8, -2.6)], W)
    elif kind == 'interest':
        for i, hh in enumerate((2.6, 5.0, 8.0)):
            c.rrect(-4.2 + i * 4.2, 4.6 - hh / 2, 3.0, hh, 0.6, W)
        c.line([(-5.0, -0.4), (-1.6, -2.6), (2.6, -5.0)], 0.9, W)
    elif kind == 'encore':
        c.ring(0, 0.4, 4.3, 1.4, W, a0=-0.9, a1=math.pi * 1.45)
        c.poly([(1.4, -5.6), (6.0, -3.6), (1.8, -0.9)], W)
    elif kind == 'orbit':
        c.ring(0, 0, 4.6, 0.7, W)
        c.circ(0, 0, 1.7, W)
        for a in (0.6, 0.6 + math.pi):
            c.circ(4.6 * math.cos(a), 4.6 * math.sin(a), 2.0, W)
    elif kind == 'hot':
        c.poly([(0, -5.8), (3.8, -0.6), (3.4, 3.6), (0, 5.4), (-3.4, 3.6), (-3.8, 0), (-1.6, -1.2)], W)
        c.poly([(0.2, -0.6), (1.8, 2.0), (0, 4.0), (-1.8, 2.0)], f)
    elif kind == 'crowd':
        for (x, y) in ((-3.8, 0.4), (3.8, 0.4), (0, -1.6)):
            c.circ(x, y - 1.6, 1.9, W)
            c.rrect(x, y + 2.8, 4.8, 4.0, 1.8, W)
            c.ring(x, y - 1.6, 1.9, 0.5, f)
    elif kind == 'cracked':
        c.ring(0, 0, 4.9, 1.1, W)
        c.line([(-1.4, -4.6), (0.6, -1.4), (-1.6, 0.8), (1.0, 4.4)], 1.0, W)
        c.line([(0.6, -1.4), (3.8, -0.6)], 0.8, W)
    elif kind == 'blood':
        for sx in (-1, 1):
            c.circ(sx * 2.3, -1.6, 2.7, W)
        c.poly([(-4.8, -0.5), (4.8, -0.5), (0, 5.2)], W)
        c.line([(0.4, -4.0), (-1.2, -1.2), (1.2, 0.6), (-0.4, 4.0)], 1.1, f)
    elif kind == 'jinx':
        c.ell(0, 0, 5.8, 3.4, W)
        c.circ(0, 0, 2.3, f)
        c.rrect(0, 0, 1.0, 3.8, 0.5, W)
    c.outline(OL, INK)
    return c


HATS = ('maestro', 'planet', 'jester', 'admiral', 'scarf', 'propeller', 'explorer', 'broker', 'scholar')


def main():
    save(bean('#ff5fb0', w=10.8, h=12.8, detail=d_juggler), 'body_juggler')
    save(bean('#26457f', w=12.0, h=13.2, detail=d_captain), 'body_captain')
    save(bean('#1c1e2b', w=14.0, h=16.0, detail=d_conductor), 'body_conductor')
    save(bean(NIGHT, w=15.0, h=15.5, detail=d_astronomer), 'body_astronomer')
    save(bean(CREAM, w=13.0, h=13.0, detail=d_broker), 'body_broker')
    save(doll(), 'body_doll')
    save(eyes_doll(), 'eyes_doll')
    save(eyes_grand(), 'eyes_grand')
    for k in HATS:
        save(hat(k), 'hat_' + k)
    for k in ('pin', 'megaphone', 'baton_c', 'telescope'):
        save(item(k), k)
    for k in ('pin', 'note', 'planet', 'star'):
        save(bullet(k), 'bullet_' + k)
    save(cuckoo(), 'watch_cuckoo')
    save(cog(), 'cog')
    for i, col in enumerate((CREAM, '#8fd8ff', '#ffb0d0')):
        save(horse(col), 'horse_%d' % i)
    save(pickup('purse'), 'pk_purse')
    for k in FILL:
        save(icon(k), 'icon_' + k)


if __name__ == '__main__':
    main()
