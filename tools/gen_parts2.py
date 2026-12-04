"""Second batch of flat cartoon art: new enemies, boss, bullets, pickups, gimmick props, upgrade icons.
Run: python tools/gen_parts2.py"""
import math, os, sys
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from artlib import Cv, col, mix
from gen_parts import bean, bullet, INK, OL, CYAN, ORANGE, SKIN, CREAM, GOLD, OUT

SAVED = []
WHITE = '#ffffff'
RED = '#e0343c'


def save(c, name):
    c.save(os.path.join(OUT, 'p_' + name + '.png'))
    SAVED.append('p_' + name + '.png')


# ---------------------------------------------------------------- bodies
def d_riot(c, w, h):
    c.rrect(0, h * 0.27, w * 0.7, h * 0.34, 1.4, '#4f86d8')
    c.rrect(-w * 0.18, h * 0.2, 2.0, 1.6, 0.5, GOLD)


def d_bomber(c, w, h):
    c.line([(-w * 0.42, h * 0.08), (w * 0.38, h * 0.44)], 1.5, '#3d4622', caps=False)
    for i in range(3):
        t = 0.2 + i * 0.3
        c.circ(-w * 0.42 + t * w * 0.8, h * 0.08 + t * h * 0.36, 0.8, ORANGE)


def d_runner(c, w, h):
    c.rect(-0.5, h * 0.05, 0.5, h * 0.5, INK)
    for sx in (-1, 1):
        c.rect(sx * w * 0.36 - 0.6, h * 0.08, sx * w * 0.36 + 0.6, h * 0.46, WHITE)


def d_medic(c, w, h):
    c.rrect(0, -h * 0.03, w * 0.74, h * 0.2, 1.4, '#bfe6ff')
    c.rect(-0.9, h * 0.16, 0.9, h * 0.42, RED)
    c.rect(-2.4, h * 0.24, 2.4, h * 0.34, RED)


def d_boss(c, w, h):
    for x in (-5.2, -3.4, 3.4, 5.2):
        c.rect(x - 0.25, h * 0.08, x + 0.25, h * 0.5, '#7a45a8')
    c.poly([(-3.2, h * 0.05), (3.2, h * 0.05), (0, h * 0.4)], CREAM)
    c.poly([(-1.1, h * 0.05), (1.1, h * 0.05), (0.7, h * 0.36), (0, h * 0.44), (-0.7, h * 0.36)], GOLD)


# ---------------------------------------------------------------- faces
def eyes(kind):
    c = Cv(12, 6)
    if kind in ('angry', 'boss'):
        for sx in (-1, 1):
            c.ell(sx * 2.0, 0.6, 1.0, 1.3, INK)
            c.circ(sx * 2.0 + 0.3, 0.2, 0.35, WHITE)
            c.line([(sx * 3.4, -1.9), (sx * 0.9, -0.8)], 0.8, INK)
        if kind == 'boss':
            c.ring(2.0, 0.5, 2.1, 0.5, GOLD)
    elif kind == 'goggles':
        c.rect(-4.6, -0.5, 4.6, 0.5, INK)
        for sx in (-1, 1):
            c.circ(sx * 2.1, 0, 2.0, INK)
            c.circ(sx * 2.1, 0, 1.3, ORANGE)
            c.circ(sx * 2.1 + 0.4, -0.4, 0.4, WHITE)
    return c


def hat(kind):
    c = Cv(24, 14)
    if kind == 'riot':
        c.rrect(0, 0.4, 12.4, 7.4, 3.6, '#2f5fb0')
        c.rrect(0, -1.6, 7.0, 1.4, 0.7, '#5d8fe0')
        c.rrect(0, 3.2, 11.0, 2.0, 0.8, '#bfe6ff')
    elif kind == 'bomber':
        c.rrect(0, 0.6, 11.4, 6.4, 3.2, '#6b7a3a')
        c.rrect(0, 3.3, 13.4, 1.8, 0.9, '#55622c')
        c.rrect(-2.4, -1.0, 2.6, 1.4, 0.7, '#8b9a52')
    elif kind == 'headband':
        for i in range(5):
            x = -4.4 + i * 2.2
            c.poly([(x - 1.5, 2.6), (x + 1.5, 2.6), (x + 0.5, -3.2 + abs(i - 2) * 0.9)], '#2b2f3a')
        c.rrect(0, 2.6, 11.0, 2.2, 0.8, RED)
        c.poly([(5.2, 2.0), (8.6, 0.6), (8.2, 3.4)], RED)
    elif kind == 'medic':
        c.rrect(0, 1.0, 10.4, 5.4, 2.2, '#f4f6fb')
        c.rect(-0.7, -0.9, 0.7, 2.9, RED)
        c.rect(-2.0, 0.4, 2.0, 1.6, RED)
    elif kind == 'tophat':
        c.ell(0, 3.4, 8.6, 2.0, '#4a2170')
        c.rrect(0, -1.4, 9.4, 9.0, 1.4, '#5b2a86')
        c.rect(-4.7, 0.8, 4.7, 2.6, GOLD)
        c.ell(0, 3.6, 8.6, 1.3, '#4a2170')
        c.rrect(-2.4, -3.6, 1.4, 3.0, 0.6, '#7a45a8')
    elif kind == 'crown':
        c.poly([(-4.4, 3.0), (-4.8, -1.8), (-2.4, 0.4), (0, -2.8), (2.4, 0.4), (4.8, -1.8), (4.4, 3.0)], GOLD)
        c.rect(-4.4, 1.6, 4.4, 3.0, '#e0a92e')
        c.circ(0, 0.6, 0.9, RED)
    c.outline(OL, INK)
    return c


# ---------------------------------------------------------------- held items
def item(kind):
    c = Cv(32, 12)
    if kind == 'shield':
        c.rrect(4.0, 0, 4.4, 11.0, 2.0, '#2f5fb0')
        c.rrect(4.6, 0, 1.6, 8.0, 0.8, '#5d8fe0')
        c.rrect(4.0, -2.4, 2.6, 2.4, 0.8, '#bfe6ff')
    elif kind == 'launcher':
        c.rrect(0, 1.8, 2.6, 3.6, 0.8, '#3d4622')
        c.rrect(4.0, -0.5, 14.0, 4.4, 1.6, '#6b7a3a')
        c.rrect(10.6, -0.5, 3.0, 5.6, 1.0, '#3d4622')
        c.rrect(1.0, -1.6, 6.0, 0.9, 0.4, '#8b9a52')
    elif kind == 'healgun':
        c.rrect(-0.4, 1.8, 2.6, 3.8, 0.8, '#b9c0d2')
        c.rrect(2.4, -0.5, 8.6, 3.6, 1.2, '#f4f6fb')
        c.rrect(7.6, -0.5, 2.4, 1.6, 0.6, '#3fd67a')
        c.rect(1.6, -0.9, 3.2, -0.1, '#3fd67a')
        c.rect(2.0, -1.3, 2.8, 0.3, '#3fd67a')
    elif kind == 'tommy':
        c.rrect(-4.0, 0.8, 5.0, 3.2, 1.2, '#9a6238')
        c.rrect(5.0, -0.4, 15.0, 3.0, 1.0, '#3a3f4c')
        c.circ(4.4, 2.2, 2.8, '#565c6e')
        c.circ(4.4, 2.2, 1.0, '#8b91a6')
        c.rrect(13.8, -0.4, 4.0, 1.6, 0.6, '#8b91a6')
    elif kind == 'baton':
        c.rrect(0.6, 0, 3.4, 2.4, 1.0, '#565c6e')
        c.rrect(7.0, 0, 10.0, 1.9, 0.9, '#2b2f3a')
        c.rrect(11.0, 0, 1.4, 1.9, 0.5, ORANGE)
    c.outline(OL, INK)
    return c


def watch(case, face, hand=INK):
    c = Cv(12, 12)
    c.rrect(0, -3.6, 1.8, 1.6, 0.5, case)
    c.circ(0, 0, 3.3, case)
    c.circ(0, 0, 2.3, '#1a1a26')
    c.circ(0, 0, 1.9, face)
    c.line([(0, 0), (0, -1.3)], 0.5, hand)
    c.line([(0, 0), (0.9, 0.4)], 0.5, hand)
    c.outline(OL, INK)
    return c


# ---------------------------------------------------------------- bullets
def bomb():
    c = Cv(16, 16)
    c.circ(0, 0.4, 4.6, '#2b2f3a')
    c.rect(-4.6, -0.4, 4.6, 1.2, ORANGE)
    c.circ(-1.6, -1.8, 1.1, '#6b7187')
    c.rrect(0, -4.8, 1.8, 1.8, 0.5, '#8b91a6')
    c.outline(OL, INK)
    c.circ(1.4, -6.4, 1.0, '#fff1b8')
    return c


def banded():
    c = Cv(22, 12)
    c.rrect(0, 0, 10.5, 5.6, 2.8, '#ff4a3a')
    c.rrect(1.2, -0.4, 4.6, 1.8, 0.9, '#ffe27a')
    for x in (-2.6, -0.6):
        c.rect(x, -2.8, x + 1.0, 2.8, '#2b2f3a')
    c.outline(OL, INK)
    return c


def heal_shot():
    c = Cv(16, 16)
    c.circ(0, 0, 3.6, '#3fd67a')
    c.rect(-0.8, -2.2, 0.8, 2.2, WHITE)
    c.rect(-2.2, -0.8, 2.2, 0.8, WHITE)
    c.outline(OL, INK)
    return c


# ---------------------------------------------------------------- pickups
def badge(fill, r=6.0):
    c = Cv(16, 16)
    c.circ(0, 0, r, fill)
    c.ring(0, 0, r - 1.1, 0.7, mix(fill, WHITE, 0.4))
    return c


def pickup(kind):
    if kind == 'wind':
        c = badge('#1fb8b0')
        c.ring(-1.6, 0, 1.7, 1.0, WHITE)
        c.line([(0.2, 0), (4.0, 0)], 1.0, WHITE)
        c.line([(2.4, 0), (2.4, 1.6)], 0.9, WHITE)
        c.line([(3.8, 0), (3.8, 1.6)], 0.9, WHITE)
    elif kind == 'rush':
        c = badge('#ff8a2a')
        for x in (-2.6, 0.6):
            c.line([(x, -2.8), (x + 2.6, 0), (x, 2.8)], 1.3, WHITE)
    elif kind == 'magnet':
        c = badge('#8a52d8')
        c.ring(0, -0.4, 2.6, 1.7, RED, a0=math.pi, a1=2 * math.pi)
        for sx in (-1, 1):
            c.rect(sx * 2.6 - 0.85, -0.4, sx * 2.6 + 0.85, 1.8, RED)
            c.rect(sx * 2.6 - 0.85, 1.8, sx * 2.6 + 0.85, 3.4, WHITE)
    elif kind == 'coin':
        c = Cv(16, 16)
        c.circ(0, 0, 4.4, GOLD)
        c.circ(0, 0, 3.0, '#e0a92e')
        c.rect(-0.6, -1.8, 0.6, 1.8, GOLD)
        c.circ(-1.4, -1.6, 0.8, '#fff3c0')
    c.outline(OL, INK)
    return c


# ---------------------------------------------------------------- gimmick props
def train():
    c = Cv(304, 46)
    for cx in (-99, 0, 99):
        c.rrect(cx, 0, 96, 36, 7, '#ece6d4')
        c.rrect(cx, -11.5, 88, 5, 2, '#fbf7ea')
        c.rect(cx - 48, 8, cx + 48, 12, RED)
        for i in range(5):
            wx = cx - 34 + i * 17
            c.rrect(wx, -1.5, 12, 9, 2, INK)
            c.rrect(wx, -1.5, 10.4, 7.4, 1.4, '#3a5a8c')
            c.rect(wx - 4.4, -4.2, wx - 0.4, -3.2, '#7fb0e8')
    for cx in (-49.5, 49.5):
        c.rect(cx - 2, -10, cx + 2, 10, '#3a3f4c')
    for sy in (-1, 1):
        c.rrect(145, sy * 10, 3.2, 6, 1.2, '#fff1b8')
    c.outline(OL, INK)
    return c


def car_drive():
    c = Cv(66, 36)
    body = '#9a6bff'
    c.rrect(0, 2, 58, 26, 7, mix(body, '#000000', 0.32))
    c.rrect(0, -0.5, 58, 23, 7, body)
    c.rrect(-2, -0.5, 30, 17, 4, INK)
    c.rrect(-2, -0.5, 28, 15, 3, mix(body, WHITE, 0.3))
    c.rrect(-13, -0.5, 5, 14, 2, '#2b3a5c')
    c.rrect(10, -0.5, 6, 14, 2, '#2b3a5c')
    for sy in (-1, 1):
        c.rrect(26.5, -0.5 + sy * 7, 2.4, 4.4, 1, '#fff1b8')
        c.rrect(-27, -0.5 + sy * 7.5, 2.0, 3.6, 0.8, RED)
    c.outline(OL, INK)
    return c


def drop():
    c = Cv(8, 8)
    c.circ(0, 0.8, 1.8, '#8fd8ff')
    c.poly([(-1.5, 0), (1.5, 0), (0, -3.0)], '#8fd8ff')
    c.circ(-0.5, 0.8, 0.6, WHITE)
    return c


def puddle():
    c = Cv(32, 20)
    c.ell(0, 0, 13, 6.5, col('#8fd8ff', 150))
    c.ell(-3, -1.5, 5, 2, col('#d8f4ff', 190))
    return c


def gust():
    c = Cv(48, 10)
    for (y, x0, x1) in ((-2.6, -18, 10), (0, -10, 20), (2.6, -20, 2)):
        c.line([(x0, y), (x1, y)], 1.0, col(WHITE, 200))
    return c


def flame():
    c = Cv(16, 20)
    c.poly([(-4.4, 5), (-5, 0), (-2.4, 1.2), (-1.6, -4.6), (0.6, -1.4), (1.6, -7.6), (5, 0.4), (4.4, 5)], ORANGE)
    c.ell(0, 4.4, 4.4, 2.6, ORANGE)
    c.poly([(-2.2, 5), (-2.2, 1.6), (0, -1.6), (2.4, 2), (2.2, 5)], '#ffe27a')
    c.ell(0, 4.6, 2.2, 1.6, '#ffe27a')
    c.outline(OL, INK)
    return c


def crate():
    c = Cv(28, 28)
    wood = '#c98a4e'
    c.rrect(0, 2, 20, 18, 1.4, mix(wood, '#000000', 0.32))
    c.rrect(0, -0.5, 20, 15, 1.4, wood)
    c.line([(-9, -7), (9, 6)], 1.6, '#a56c38', caps=False)
    c.line([(9, -7), (-9, 6)], 1.6, '#a56c38', caps=False)
    for y in (-7, 6):
        c.rect(-10, y - 1, 10, y + 1, '#e0a868')
    c.outline(OL, INK)
    return c


def warn():
    c = Cv(16, 16)
    c.poly([(0, -5.4), (5.8, 4.6), (-5.8, 4.6)], '#ffd23f')
    c.outline(OL, INK)
    c.rrect(0, -0.6, 1.5, 4.2, 0.6, INK)
    c.circ(0, 3.0, 0.9, INK)
    return c


def spotlight():
    c = Cv(64, 64)
    c.circ(0, 0, 30, col('#fff3c0', 70))
    c.circ(0, 0, 22, col('#fff3c0', 60))
    return c


# ---------------------------------------------------------------- upgrade icons
def heart_shape(c, cx, cy, s, fill):
    c.circ(cx - s * 0.5, cy - s * 0.3, s * 0.56, fill)
    c.circ(cx + s * 0.5, cy - s * 0.3, s * 0.56, fill)
    c.poly([(cx - s * 1.02, cy - s * 0.02), (cx + s * 1.02, cy - s * 0.02), (cx, cy + s * 1.1)], fill)


TIME, SHOT, BODY, RARE, COMBO = '#1fa8b8', '#f0802a', '#e0486a', '#7a45c8', '#e0a92e'


def icon(kind):
    fills = {'quick': TIME, 'long': TIME, 'wide': TIME, 'heavy': SHOT, 'pierce': SHOT, 'split': SHOT, 'homing': SHOT,
             'life': BODY, 'shock': BODY, 'speed': BODY, 'shield': BODY,
             'glass': RARE, 'greed': RARE, 'overclock': RARE, 'vampire': RARE, 'swarm': COMBO, 'storm': COMBO}
    f = fills[kind]
    c = Cv(20, 20)
    c.rrect(0, 0.8, 16, 15.4, 4, mix(f, '#000000', 0.32))
    c.rrect(0, -0.4, 16, 15, 4, f)
    c.rrect(0, -6.2, 11, 1.1, 0.5, mix(f, WHITE, 0.4))
    W = WHITE
    y0 = -0.2
    if kind == 'quick':
        c.poly([(1.4, -5.4 + y0), (-3.4, 0.8 + y0), (-0.4, 0.8 + y0), (-1.6, 5.4 + y0), (3.6, -1.2 + y0), (0.4, -1.2 + y0)], W)
    elif kind == 'long':
        c.poly([(-3.4, -4.6), (3.4, -4.6), (0, 0)], W)
        c.poly([(-3.4, 4.4), (3.4, 4.4), (0, -0.2)], W)
        c.rect(-4.2, -5.4, 4.2, -4.4, W)
        c.rect(-4.2, 4.2, 4.2, 5.2, W)
    elif kind == 'wide':
        c.ring(0, y0, 4.8, 1.1, W)
        c.circ(0, y0, 1.8, W)
    elif kind == 'heavy':
        c.rrect(0, 1.2, 9.4, 6.4, 1.6, W)
        c.ring(0, -2.6, 2.0, 1.1, W)
    elif kind == 'pierce':
        c.line([(-5, y0), (3, y0)], 1.4, W)
        c.poly([(2, -3 + y0), (5.6, y0), (2, 3 + y0)], W)
        c.rect(-1.6, -4.6, -0.4, 4.2, mix(f, '#000000', 0.45))
    elif kind == 'split':
        for a in (-0.6, 0, 0.6):
            c.line([(-4.4, y0), (-4.4 + 9 * math.cos(a), y0 + 9 * math.sin(a))], 1.3, W)
        c.circ(-4.4, y0, 1.5, W)
    elif kind == 'homing':
        c.ring(0, y0, 3.6, 1.0, W)
        for a in range(4):
            dx, dy = math.cos(a * math.pi / 2), math.sin(a * math.pi / 2)
            c.line([(dx * 2.6, y0 + dy * 2.6), (dx * 5.6, y0 + dy * 5.6)], 1.0, W)
        c.circ(0, y0, 0.9, W)
    elif kind == 'life':
        heart_shape(c, 0, -0.8, 4.0, W)
    elif kind == 'shock':
        pts = []
        for i in range(16):
            r = 5.6 if i % 2 == 0 else 2.6
            a = i * math.pi / 8
            pts.append((r * math.cos(a), y0 + r * math.sin(a)))
        c.poly(pts, W)
    elif kind == 'speed':
        for x in (-4.4, -0.6):
            c.line([(x, -3.6 + y0), (x + 3.4, y0), (x, 3.6 + y0)], 1.5, W)
    elif kind == 'shield':
        c.poly([(-4.4, -4.6), (4.4, -4.6), (4.4, 0.4), (0, 5.4), (-4.4, 0.4)], W)
        c.poly([(0, -3.2), (2.8, -3.2), (2.8, 0), (0, 3.4)], mix(f, WHITE, 0.55))
    elif kind == 'glass':
        c.poly([(0, -5.6), (4.8, y0), (0, 5.4), (-4.8, y0)], W)
        c.line([(-1.4, -2.6), (0.6, 0), (-0.8, 2.6)], 0.8, f, caps=False)
    elif kind == 'greed':
        c.circ(0, y0, 5.0, W)
        c.circ(0, y0, 3.4, f)
        c.rect(-0.7, -2.2 + y0, 0.7, 2.2 + y0, W)
    elif kind == 'overclock':
        for i in range(8):
            a = i * math.pi / 4
            c.rrect(4.6 * math.cos(a), y0 + 4.6 * math.sin(a), 2.4, 2.0, 0.4, W, rot=a)
        c.circ(0, y0, 4.0, W)
        c.circ(0, y0, 1.7, f)
    elif kind == 'vampire':
        c.circ(0, 1.4, 3.6, W)
        c.poly([(-3.1, -0.2), (3.1, -0.2), (0, -5.6)], W)
        c.circ(-1.2, 1.8, 1.0, f)
    elif kind == 'swarm':
        for (x, y) in ((0, -3.4), (-3.6, 2.6), (3.6, 2.6)):
            c.circ(x, y + y0, 2.2, W)
    elif kind == 'storm':
        c.ring(0, y0, 5.0, 0.9, W)
        c.poly([(1.0, -3.8 + y0), (-2.4, 0.6 + y0), (-0.2, 0.6 + y0), (-1.0, 3.8 + y0), (2.6, -0.8 + y0), (0.2, -0.8 + y0)], W)
    c.outline(OL, INK)
    return c


def main():
    save(bean('#2f5fb0', w=13.5, h=14.0, detail=d_riot), 'body_shield')
    save(bean('#6b7a3a', w=13.0, h=13.0, detail=d_bomber), 'body_bomber')
    save(bean('#f2c230', w=9.6, h=12.5, detail=d_runner), 'body_runner')
    save(bean('#f4f6fb', w=11.0, h=12.5, detail=d_medic), 'body_medic')
    save(bean('#5b2a86', w=16.0, h=15.5, detail=d_boss), 'body_boss')
    for k in ('angry', 'goggles', 'boss'):
        save(eyes(k), 'eyes_' + k)
    for k in ('riot', 'bomber', 'headband', 'medic', 'tophat', 'crown'):
        save(hat(k), 'hat_' + k)
    for k in ('shield', 'launcher', 'healgun', 'tommy', 'baton'):
        save(item(k), k)
    save(watch('#d5dbe8', '#ff6a5a'), 'watch_silver')
    save(watch('#c9773a', '#b98cff', WHITE), 'watch_bronze')
    save(bomb(), 'bullet_bomb')
    save(banded(), 'bullet_explosive')
    save(bullet(GOLD, '#fff8d0'), 'bullet_gold')
    save(heal_shot(), 'bullet_heal')
    for k in ('wind', 'rush', 'magnet', 'coin'):
        save(pickup(k), 'pk_' + k)
    save(train(), 'train')
    save(car_drive(), 'car')
    save(drop(), 'drop')
    save(puddle(), 'puddle')
    save(gust(), 'gust')
    save(flame(), 'flame')
    save(crate(), 'crate')
    save(warn(), 'warn')
    save(spotlight(), 'spotlight')
    for k in ('quick', 'long', 'wide', 'heavy', 'pierce', 'split', 'homing', 'life', 'shock', 'speed', 'shield',
              'glass', 'greed', 'overclock', 'vampire', 'swarm', 'storm'):
        save(icon(k), 'icon_' + k)
    sheet = Image.new('RGBA', (1280, 620), (87, 102, 166, 255))
    x = y = 8
    rowh = 0
    for n in SAVED:
        im = Image.open(os.path.join(OUT, n))
        if x + im.width > 1272:
            x, y, rowh = 8, y + rowh + 8, 0
        sheet.alpha_composite(im, (x, y))
        x += im.width + 8
        rowh = max(rowh, im.height)
    sheet.save(os.path.join(os.path.dirname(__file__), 'sheet_parts2.png'))


if __name__ == '__main__':
    main()
