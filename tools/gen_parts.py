"""Flat cartoon character parts and bullets for the animated rigs (assets/gfx/p_*.png).
Run: python tools/gen_parts.py"""
import math, os, sys
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from artlib import Cv, col, mix

OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'gfx')
INK = '#14121f'
OL = 0.85
CYAN = '#3df0e0'
ORANGE = '#ff9a2e'
SKIN = '#f2c29b'
CREAM = '#f6efdc'
GOLD = '#ffcf4a'


def save(c, name):
    c.save(os.path.join(OUT, 'p_' + name + '.png'))


def bean(suit, w=11.0, h=12.5, skin=SKIN, detail=None):
    """Front-facing bean: face on the top half, outfit on the bottom half. Feet at canvas centre + h/2."""
    c = Cv(24, 24)
    r = w / 2 - 0.2
    c.rrect(0, 0, w, h, r, suit)
    c.rrect(0, -h * 0.22, w, h * 0.56, r, skin)
    c.rrect(0, h * 0.27, w, h * 0.46, 2.6, suit)
    c.rect(-w / 2, h * 0.05, w / 2, h * 0.2, suit)
    c.rrect(-w * 0.24, -h * 0.30, 2.2, 3.2, 1.0, mix(skin, '#ffffff', 0.35))
    if detail:
        detail(c, w, h)
    c.outline(OL, INK)
    return c


def d_hitman(c, w, h):
    c.poly([(-2.4, h * 0.05), (2.4, h * 0.05), (0, h * 0.38)], CREAM)
    c.poly([(-0.9, h * 0.05), (0.9, h * 0.05), (0.6, h * 0.34), (0, h * 0.42), (-0.6, h * 0.34)], CYAN)


def d_guard(c, w, h):
    c.poly([(-2.2, h * 0.05), (2.2, h * 0.05), (0, h * 0.34)], CREAM)
    c.poly([(-0.8, h * 0.05), (0.8, h * 0.05), (0, h * 0.4)], INK)


def d_vest(c, w, h):
    c.rrect(0, h * 0.27, w * 0.62, h * 0.36, 1.2, '#3a3f4c')
    for x in (-w * 0.36, w * 0.36):
        c.rrect(x, h * 0.12, 1.6, 1.4, 0.5, ORANGE)


def d_sniper(c, w, h):
    c.poly([(-2.0, h * 0.05), (2.0, h * 0.05), (0, h * 0.34)], '#2b2f3a')
    c.poly([(-0.8, h * 0.05), (0.8, h * 0.05), (0, h * 0.4)], '#e0343c')


def eyes(kind):
    c = Cv(12, 6)
    if kind == 'eyes':
        for x in (-2.0, 2.0):
            c.ell(x, 0, 1.0, 1.5, INK)
            c.circ(x + 0.3, -0.5, 0.4, '#ffffff')
    elif kind == 'blink':
        for x in (-2.0, 2.0):
            c.line([(x - 0.9, 0.3), (x + 0.9, 0.3)], 0.7, INK)
    elif kind == 'shades':
        c.rrect(0, 0, 8.4, 2.6, 1.0, INK)
        c.line([(-2.9, -0.4), (-1.4, -0.4)], 0.5, '#8b90a8')
        c.line([(1.2, -0.4), (2.7, -0.4)], 0.5, '#8b90a8')
    elif kind == 'visor':
        c.rrect(0, 0, 8.8, 2.8, 1.2, INK)
        c.rrect(0, 0, 7.4, 1.5, 0.7, '#7fd8ff')
    elif kind == 'scope':
        c.ell(-2.0, 0, 1.0, 1.5, INK)
        c.circ(2.0, 0, 1.9, INK)
        c.circ(2.0, 0, 1.2, '#ff5a4a')
        c.circ(2.3, -0.3, 0.4, '#ffffff')
    return c


def hat(kind):
    c = Cv(24, 14)
    if kind == 'fedora':
        c.ell(0, 3.0, 8.4, 2.3, '#8c93a6')
        c.rrect(0, -0.8, 9.0, 7.0, 3.0, '#a7aec0')
        c.rect(-4.5, 0.6, 4.5, 2.4, CYAN)
        c.ell(0, 3.2, 8.4, 1.5, '#8c93a6')
        c.rrect(-1.6, -2.4, 2.4, 1.6, 0.8, '#c4cada')
    elif kind == 'hair':
        c.rrect(0, 1.2, 10.4, 5.0, 2.4, '#3a2a22')
        c.rrect(-1.0, 0.2, 5.0, 1.6, 0.8, '#57402f')
    elif kind == 'helmet':
        c.rrect(0, 0.6, 12.0, 7.0, 3.4, '#343947')
        c.rect(-1.0, -2.9, 1.0, 4.1, ORANGE)
        c.rrect(-2.8, -1.2, 2.2, 1.4, 0.7, '#565c6e')
    elif kind == 'beret':
        c.ell(0.8, 1.2, 6.8, 3.6, '#d5343c')
        c.ell(-0.4, 0.4, 3.0, 1.2, '#ee5a5f')
        c.rrect(1.8, -2.6, 1.2, 2.0, 0.6, '#d5343c')
    c.outline(OL, INK)
    return c


def hand(fill):
    c = Cv(8, 8)
    c.circ(0, 0, 1.9, fill)
    c.outline(OL * 0.9, INK)
    return c


def watch():
    c = Cv(12, 12)
    c.rrect(0, -3.6, 1.8, 1.6, 0.5, GOLD)
    c.circ(0, 0, 3.3, GOLD)
    c.circ(0, 0, 2.3, '#103236')
    c.circ(0, 0, 1.9, CYAN)
    c.line([(0, 0), (0, -1.3)], 0.5, INK)
    c.line([(0, 0), (0.9, 0.4)], 0.5, INK)
    c.outline(OL, INK)
    return c


def gun(kind):
    c = Cv(32, 12)
    if kind == 'pistol':
        c.rrect(-0.6, 1.8, 2.6, 4.0, 0.8, '#4a4f60')
        c.rrect(1.6, -0.6, 8.0, 3.0, 1.0, '#6b7187')
        c.rrect(2.0, -1.2, 6.0, 0.8, 0.4, '#9aa0b8')
    elif kind == 'shotgun':
        c.rrect(-3.0, 0.6, 5.0, 3.4, 1.2, '#9a6238')
        c.rrect(4.0, -0.4, 13.0, 3.2, 1.0, '#565c6e')
        c.rrect(3.6, 0.6, 5.0, 3.6, 1.2, '#c98a4e')
        c.rrect(6.0, -1.1, 8.0, 0.8, 0.4, '#8b91a6')
    elif kind == 'rifle':
        c.rrect(-4.0, 0.8, 5.0, 3.2, 1.2, '#9a6238')
        c.rrect(5.0, -0.2, 18.0, 2.4, 0.8, '#565c6e')
        c.rrect(2.4, -2.2, 5.6, 2.2, 1.0, '#343947')
        c.circ(5.2, -2.2, 0.8, '#ff5a4a')
        c.rrect(13.6, -0.2, 2.4, 3.2, 0.8, '#343947')
    elif kind == 'nub':
        c.rrect(1.0, 0, 5.0, 2.8, 1.0, '#565c6e')
        c.circ(3.0, 0, 0.8, ORANGE)
    c.outline(OL, INK)
    return c


def drone():
    c = Cv(28, 24)
    c.line([(-9.5, -3.5), (9.5, -3.5)], 1.6, '#565c6e')
    for x in (-9.5, 9.5):
        c.rrect(x, -4.6, 1.6, 2.8, 0.6, '#343947')
    c.rrect(0, 0.5, 13.0, 11.0, 5.0, '#4a4f60')
    c.rrect(-2.4, -2.6, 4.0, 2.0, 1.0, '#6b7187')
    c.circ(0, 1.0, 3.9, INK)
    c.circ(0, 1.0, 3.1, ORANGE)
    c.circ(0, 1.0, 1.5, INK)
    c.circ(0.9, 0.1, 0.7, '#ffffff')
    c.outline(OL, INK)
    return c


def prop():
    c = Cv(16, 6)
    c.ell(0, 0, 6.6, 1.3, col('#e9edf8', 215))
    c.outline(OL * 0.7, INK)
    return c


def shadow():
    c = Cv(20, 10)
    c.ell(0, 0, 6.6, 2.5, col(INK, 105))
    return c


def bullet(fill, core, length=10.5, width=5.6, canvas=(22, 12)):
    c = Cv(*canvas)
    c.rrect(0, 0, length, width, width / 2, fill)
    c.rrect(length * 0.1, -width * 0.06, length * 0.5, width * 0.36, width * 0.18, core)
    c.outline(OL, INK)
    return c


def orb():
    c = Cv(16, 16)
    c.ring(0, 0, 5.4, 0.7, CYAN)
    c.circ(0, 0, 3.4, CYAN)
    c.circ(-0.6, -0.6, 1.5, '#ffffff')
    c.outline(OL, INK)
    return c


def blob():
    c = Cv(8, 8)
    c.circ(0, 0, 2.6, '#ffffff')
    return c


def main():
    save(bean('#2b2f3a', detail=d_hitman), 'body_hitman')
    save(bean('#e0343c', detail=d_guard), 'body_guard')
    save(bean('#4a4f60', w=13.5, h=14.0, detail=d_vest), 'body_shotgunner')
    save(bean(CREAM, w=10.0, h=14.0, detail=d_sniper), 'body_sniper')
    for k in ('eyes', 'blink', 'shades', 'visor', 'scope'):
        save(eyes(k), k)
    for k in ('fedora', 'hair', 'helmet', 'beret'):
        save(hat(k), 'hat_' + k)
    save(hand(SKIN), 'hand')
    save(hand('#343947'), 'glove')
    save(watch(), 'watch')
    for k in ('pistol', 'shotgun', 'rifle', 'nub'):
        save(gun(k), k)
    save(drone(), 'drone')
    save(prop(), 'prop')
    save(shadow(), 'shadow')
    save(bullet(ORANGE, '#fff1b8'), 'bullet_enemy')
    save(bullet('#ff5a4a', '#ffd6c8', length=14.0, width=4.4, canvas=(26, 12)), 'bullet_sniper')
    save(bullet(CYAN, '#ffffff'), 'bullet_return')
    save(orb(), 'bullet_tag')
    save(blob(), 'blob')
    names = sorted(n for n in os.listdir(OUT) if n.startswith('p_'))
    sheet = Image.new('RGBA', (1000, 330), (87, 102, 166, 255))
    x = y = 6
    rowh = 0
    for n in names:
        im = Image.open(os.path.join(OUT, n))
        if x + im.width > 994:
            x, y, rowh = 6, y + rowh + 6, 0
        sheet.alpha_composite(im, (x, y))
        x += im.width + 6
        rowh = max(rowh, im.height)
    sheet.save(os.path.join(os.path.dirname(__file__), 'sheet_parts.png'))


if __name__ == '__main__':
    main()
