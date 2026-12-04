"""Generates every sprite for Second Hand into assets/gfx. Run: python tools/gen_art.py"""
import math, os, sys
from PIL import Image, ImageFilter
sys.path.insert(0, os.path.dirname(__file__))
from artlib import Cv, col, mix

OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'gfx')
os.makedirs(OUT, exist_ok=True)

INK = '#0a0c12'
CYAN = '#3df0e0'
CYAN_HI = '#c8fff8'
ORANGE = '#ff8a2a'
SKIN = '#dba57f'
SKIN_SH = '#b98463'
CREAM = '#f1ead9'
GOLD = '#f2c75c'

CH = 48  # character canvas in units


def save(cv, name):
    cv.save(os.path.join(OUT, name + '.png'))


def feet(c, frame, shoe='#0e0f14', spread=3.2):
    pos = {0: ((2.2, -spread), (2.2, spread)),
           1: ((5.2, -spread), (-3.6, spread)),
           2: ((-3.6, -spread), (5.2, spread))}[frame]
    for (x, y) in pos:
        c.ell(x, y, 2.9, 1.9, shoe)
        c.ell(x + 0.6, y - 0.3, 1.6, 0.8, mix(shoe, '#ffffff', 0.18))


def arm(c, sx, sy, hx, hy, width, sleeve, hand=SKIN, cuff=None, bend=1.6):
    side = 1 if sy > 0 else -1
    ex, ey = (sx + hx) / 2 + 0.6, (sy + hy) / 2 + side * bend
    c.line([(sx, sy), (ex, ey), (hx, hy)], width, mix(sleeve, '#000000', 0.22))
    c.line([(sx + 0.3, sy - side * 0.2), (ex, ey - side * 0.3), (hx - 0.4, hy)], width * 0.5, sleeve)
    if cuff:
        c.circ(hx - 0.6, hy, width / 2 + 0.05, cuff)
    c.circ(hx + 0.5, hy, width / 2 - 0.25, hand)


# ---------------------------------------------------------------- hitman
def hitman(frame):
    c = Cv(CH, CH)
    suit, suit_hi, suit_lo = '#2d313c', '#3e4352', '#1d2029'
    sway = {0: 0.0, 1: 0.6, 2: -0.6}[frame]
    feet(c, frame)
    # left arm with suppressed pistol
    c.rrect(9.2, -5.4 - sway * 0.3, 7.5, 1.5, 0.5, '#15171c')
    c.rrect(11.6, -5.4 - sway * 0.3, 4.2, 1.9, 0.7, '#3a3d47')
    c.rrect(11.6, -5.75 - sway * 0.3, 3.6, 0.5, 0.2, '#5b5f6c')
    arm(c, 0.2, -6.6, 5.2 + sway, -5.4 - sway * 0.3, 3.3, suit, cuff=CREAM)
    # right arm holding the pocket watch
    hx, hy = 5.6 - sway, 5.0
    c.line([(1.5, 2.5), (3.4, 5.2), (hx + 2.0, hy + 0.2)], 0.45, GOLD)
    arm(c, 0.2, 6.6, hx, hy, 3.3, suit, cuff=CREAM)
    c.circ(hx + 2.6, hy + 0.1, 2.25, '#a8842f')
    c.circ(hx + 2.6, hy + 0.1, 1.95, GOLD)
    c.circ(hx + 2.6, hy + 0.1, 1.45, '#0e2a2c')
    c.circ(hx + 2.6, hy + 0.1, 1.2, CYAN)
    c.line([(hx + 2.6, hy + 0.1), (hx + 2.6, hy - 0.8)], 0.3, '#0e2a2c')
    c.line([(hx + 2.6, hy + 0.1), (hx + 3.2, hy + 0.3)], 0.3, '#0e2a2c')
    # torso
    c.ell(0, 0, 4.8, 8.4, suit_lo)
    c.ell(0.3, 0, 4.3, 7.9, suit)
    c.ell(0.9, 0, 3.0, 6.6, suit_hi)
    c.ell(-0.4, 0, 3.2, 6.9, suit)
    # shirt + tie
    c.poly([(2.0, -2.0), (4.9, 0), (2.0, 2.0)], CREAM)
    c.poly([(2.4, -0.55), (4.7, 0), (2.4, 0.55)], CYAN)
    c.line([(2.0, -2.2), (4.6, -0.4)], 0.55, suit_lo)
    c.line([(2.0, 2.2), (4.6, 0.4)], 0.55, suit_lo)
    # fedora
    c.ell(0.5, 0, 5.7, 5.5, '#5d6272')
    c.ell(0.8, 0, 5.2, 5.0, '#a9aebd')
    c.ell(0.2, 0, 5.0, 4.8, '#8e94a5')
    c.ell(0.0, 0, 3.95, 3.65, '#1c8f88')
    c.ell(0.0, 0, 3.8, 3.5, CYAN)
    c.ell(-0.1, 0, 3.2, 2.9, '#7b8192')
    c.ell(0.4, 0, 2.7, 2.4, '#b9bece')
    c.ell(-0.2, 0, 2.6, 2.3, '#a2a8b8')
    c.ell(0.9, 0, 1.5, 0.75, '#858b9c')
    c.ell(-1.3, 0, 0.9, 1.3, '#8f95a6')
    c.ell(0.6, -1.4, 0.9, 0.4, '#d3d7e2', rot=0.4)
    c.outline(0.55, INK)
    return c


# ---------------------------------------------------------------- guards
def guard(frame):
    c = Cv(CH, CH)
    jk, jk_hi, jk_lo = '#8d2c3a', '#a93a4a', '#64202b'
    sway = {0: 0.0, 1: 0.5, 2: -0.5}[frame]
    feet(c, frame)
    # pistol, two-handed
    c.rrect(11.0, 0, 6.0, 1.8, 0.5, '#15171c')
    c.rrect(11.4, -0.45, 4.6, 0.5, 0.2, '#555965')
    arm(c, 0.4, -6.2, 7.6 + sway * 0.4, -1.0, 3.2, jk, cuff=CREAM)
    arm(c, 0.4, 6.2, 7.6 - sway * 0.4, 1.0, 3.2, jk, cuff=CREAM)
    c.ell(0, 0, 4.6, 8.0, jk_lo)
    c.ell(0.3, 0, 4.1, 7.5, jk)
    c.ell(0.9, 0, 2.8, 6.2, jk_hi)
    c.ell(-0.4, 0, 3.0, 6.5, jk)
    c.poly([(2.0, -1.8), (4.7, 0), (2.0, 1.8)], CREAM)
    c.poly([(2.4, -0.5), (4.5, 0), (2.4, 0.5)], '#15171c')
    # head
    c.circ(0.9, 0, 3.9, SKIN_SH)
    c.circ(1.1, 0, 3.6, SKIN)
    c.ell(-0.3, 0, 3.3, 3.75, '#2a1c16')
    c.ell(-0.8, 0, 2.6, 3.2, '#3a2820')
    c.line([(3.5, -2.0), (3.9, 0), (3.5, 2.0)], 1.0, '#0d0e12')
    c.circ(0.6, 3.6, 0.55, '#d8dbe2')
    c.outline(0.55, INK)
    return c


def shotgunner(frame):
    c = Cv(CH, CH)
    vest, vest_hi, vest_lo = '#3b414b', '#4c535f', '#262a31'
    sway = {0: 0.0, 1: 0.5, 2: -0.5}[frame]
    feet(c, frame, shoe='#1b1d22', spread=3.6)
    # shotgun
    c.rrect(11.5, 0.6, 12.0, 2.0, 0.6, '#15171c')
    c.rrect(10.2, 0.6, 4.4, 2.6, 0.8, '#7c5230')
    c.rrect(10.2, 0.2, 3.8, 0.6, 0.2, '#a06d42')
    c.rrect(15.6, 0.2, 3.4, 0.45, 0.2, '#555965')
    arm(c, 0.4, -6.8, 10.0 + sway * 0.4, -0.4, 3.6, '#2b2f37', hand='#1a1c21')
    arm(c, 0.4, 6.8, 6.4 - sway * 0.4, 1.6, 3.6, '#2b2f37', hand='#1a1c21')
    c.ell(0, 0, 5.3, 8.9, vest_lo)
    c.ell(0.3, 0, 4.8, 8.4, vest)
    c.ell(0.9, 0, 3.3, 6.8, vest_hi)
    c.ell(-0.4, 0, 3.5, 7.2, vest)
    for y in (-6.3, 6.3):
        c.line([(-2.2, y), (2.6, y)], 1.1, ORANGE)
    c.rrect(2.6, 0, 1.6, 5.0, 0.5, vest_lo)
    # helmet
    c.circ(0.7, 0, 4.2, '#17191e')
    c.circ(0.9, 0, 3.9, '#2a2d35')
    c.circ(0.2, 0, 3.3, '#343842')
    c.line([(-3.0, 0), (3.6, 0)], 1.0, ORANGE)
    c.line([(3.6, -2.2), (4.3, 0), (3.6, 2.2)], 1.1, '#7fd0ff')
    c.ell(1.0, -1.6, 1.0, 0.5, '#565b68', rot=0.5)
    c.outline(0.55, INK)
    return c


def sniper():
    c = Cv(CH, CH)
    st, st_hi, st_lo = '#d6cdb9', '#ece5d5', '#a79f8d'
    feet(c, 0, shoe='#2a2018')
    # rifle
    c.rrect(13.0, 0.8, 16.0, 1.3, 0.4, '#15171c')
    c.rrect(8.0, 0.8, 6.0, 2.2, 0.7, '#5c3d24')
    c.rrect(11.5, 0.8, 4.5, 1.9, 0.9, '#2c3038')
    c.circ(13.4, 0.8, 0.9, '#7fd0ff')
    c.rrect(20.2, 0.8, 2.0, 1.8, 0.5, '#33363f')
    arm(c, 0.4, -6.2, 11.0, 0.0, 3.2, st, hand='#1a1c21')
    arm(c, 0.4, 6.2, 6.0, 1.9, 3.2, st, hand='#1a1c21')
    c.ell(0, 0, 4.6, 8.0, st_lo)
    c.ell(0.3, 0, 4.1, 7.5, st)
    c.ell(0.9, 0, 2.8, 6.2, st_hi)
    c.ell(-0.4, 0, 3.0, 6.5, st)
    c.poly([(2.0, -1.8), (4.7, 0), (2.0, 1.8)], '#23252e')
    c.poly([(2.4, -0.5), (4.5, 0), (2.4, 0.5)], '#c2303a')
    # head with beret
    c.circ(1.2, 0, 3.6, SKIN)
    c.ell(-0.2, 0.3, 4.3, 4.0, '#7a1a22')
    c.ell(0.0, 0.2, 3.9, 3.6, '#b3262e')
    c.ell(0.6, -0.6, 2.4, 2.0, '#cf3a40')
    c.circ(-0.6, 0.6, 0.6, '#7a1a22')
    c.line([(3.9, -1.6), (4.3, 0), (3.9, 1.6)], 0.9, '#0d0e12')
    c.outline(0.55, INK)
    return c


def drone_body():
    c = Cv(CH, CH)
    arm_c, arm_hi = '#2b2e36', '#454954'
    R = 8.6
    for sx in (-1, 1):
        for sy in (-1, 1):
            c.line([(0, 0), (sx * R, sy * R)], 2.2, arm_c)
            c.line([(sx * 2, sy * 2 - 0.4), (sx * R, sy * R - 0.4)], 0.6, arm_hi)
            c.ring(sx * R, sy * R, 4.6, 0.9, '#3d414c')
            c.circ(sx * R, sy * R, 1.5, '#1b1d23')
    # gun nubs on four sides
    for a in range(4):
        ang = a * math.pi / 2
        c.rrect(6.0 * math.cos(ang), 6.0 * math.sin(ang), 4.0, 1.7, 0.5, '#15171c', rot=ang)
    c.rrect(0, 0, 10.5, 10.5, 3.0, '#1d1f25')
    c.rrect(0, 0, 9.5, 9.5, 2.6, '#3c4049')
    c.rrect(0.3, -0.3, 8.0, 8.0, 2.2, '#4a4f5a')
    c.rrect(-0.2, 0.2, 7.6, 7.6, 2.0, '#40444e')
    c.circ(0, 0, 3.1, '#15171c')
    c.circ(0, 0, 2.5, '#c94a10')
    c.circ(0, 0, 2.0, ORANGE)
    c.circ(0.4, -0.4, 1.0, '#ffd08a')
    c.poly([(3.4, -0.8), (4.8, 0), (3.4, 0.8)], ORANGE)
    c.outline(0.55, INK)
    return c


def drone_rotor():
    c = Cv(12, 12)
    d = c.blank()
    d.circ(0, 0, 4.2, col('#cfd6e6', 60))
    c.comp(d)
    for a in (0.0, math.pi):
        b = c.blank()
        pts = [(0, 0)]
        for i in range(13):
            t = a - 0.55 + 1.1 * i / 12.0
            pts.append((4.1 * math.cos(t), 4.1 * math.sin(t)))
        b.poly(pts, col('#e8eefc', 120))
        c.comp(b)
    c.blur(0.25)
    c.circ(0, 0, 0.9, '#1b1d23')
    return c


# ---------------------------------------------------------------- bullets & fx
def bullet(core_hi, core, halo, length=9.0, width=3.2, w=24, h=16):
    c = Cv(w, h)
    c.rrect(0, 0, length, width, width / 2, core)
    c.rrect(length * 0.08, 0, length * 0.66, width * 0.52, width * 0.26, core_hi)
    g = c.blank()
    g.rrect(0, 0, length + 1.0, width + 1.0, (width + 1.0) / 2, halo)
    g.blur(1.5)
    g2 = c.blank()
    g2.rrect(0, 0, length, width, width / 2, halo)
    g2.blur(0.5)
    base = c.blank()
    base.comp(g, 0.75)
    base.comp(g2, 0.9)
    base.comp(c)
    return base


def bullet_tag():
    c = Cv(16, 16)
    g = c.blank()
    g.circ(0, 0, 3.6, CYAN)
    g.blur(1.6)
    c.comp(g, 0.7)
    c.ring(0, 0, 4.4, 0.55, CYAN)
    for i in range(4):
        a = i * math.pi / 2
        c.line([(3.4 * math.cos(a), 3.4 * math.sin(a)), (4.4 * math.cos(a), 4.4 * math.sin(a))], 0.55, CYAN_HI)
    c.circ(0, 0, 2.3, CYAN)
    c.circ(0, 0, 1.4, '#ffffff')
    return c


def soft_glow(size=32):
    c = Cv(size, size)
    px = c.im.load()
    n = c.im.size[0]
    for y in range(n):
        for x in range(n):
            dx, dy = (x + 0.5) / n * 2 - 1, (y + 0.5) / n * 2 - 1
            d = math.sqrt(dx * dx + dy * dy)
            a = max(0.0, 1.0 - d)
            px[x, y] = (255, 255, 255, int(255 * a * a))
    return c


def ring_tex(size=64, width=0.9):
    c = Cv(size, size)
    g = c.blank()
    g.ring(0, 0, size / 2 - 3, width * 2.2, '#ffffff')
    g.blur(0.8)
    c.comp(g, 0.5)
    c.ring(0, 0, size / 2 - 3, width, '#ffffff')
    return c


def ring_ticks(size=64):
    c = Cv(size, size)
    R = size / 2 - 3
    g = c.blank()
    g.ring(0, 0, R, 1.6, '#ffffff')
    g.blur(0.9)
    c.comp(g, 0.45)
    c.ring(0, 0, R, 0.5, '#ffffff')
    for i in range(60):
        a = i * math.pi / 30
        l = 3.2 if i % 5 == 0 else 1.4
        w = 0.6 if i % 5 == 0 else 0.35
        c.line([((R - l) * math.cos(a), (R - l) * math.sin(a)), (R * math.cos(a), R * math.sin(a))], w, '#ffffff')
    return c


def spark():
    c = Cv(4, 12)
    c.poly([(0, -5), (0.9, 0), (0, 5), (-0.9, 0)], '#ffffff')
    c.blur(0.1)
    return c


def dot():
    c = Cv(8, 8)
    c.circ(0, 0, 2.6, '#ffffff')
    c.blur(0.35)
    return c


def shard():
    c = Cv(8, 8)
    c.poly([(-2.6, -1.2), (2.8, -0.4), (1.0, 2.2), (-1.8, 1.4)], '#ffffff')
    return c


def muzzle():
    c = Cv(24, 24)
    g = c.blank()
    g.circ(0, 0, 5, '#ff9a3a')
    g.blur(2.0)
    c.comp(g, 0.8)
    pts = []
    for i in range(16):
        a = i * math.pi / 8
        r = (9.5 if i % 4 == 0 else 6.0) if i % 2 == 0 else 2.2
        pts.append((r * math.cos(a), r * math.sin(a)))
    c.poly(pts, '#ffd27a')
    c.circ(0, 0, 2.6, '#fffbe6')
    c.blur(0.15)
    return c


def shadow():
    c = Cv(32, 32)
    c.ell(0, 0, 9, 9, col('#000000', 150))
    c.blur(2.2)
    return c


def heart(fill, hi, empty=False):
    c = Cv(14, 14)
    pts = []
    for i in range(80):
        t = 2 * math.pi * i / 80
        x = 16 * math.sin(t) ** 3
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        pts.append((x * 0.29, y * 0.29 - 0.5))
    if empty:
        c.poly(pts, col('#ffffff', 40))
        c.line(pts + [pts[0]], 0.7, col(fill, 150), caps=False)
    else:
        c.poly(pts, fill)
        c.ell(-2.1, -2.2, 1.3, 0.8, hi, rot=-0.6)
        c.outline(0.6, INK)
    return c


def rewind_icon():
    c = Cv(24, 24)
    g = c.blank()
    g.circ(0, 0, 8.5, CYAN)
    g.blur(2.5)
    c.comp(g, 0.45)
    c.circ(0, 0, 9.0, '#0b2426')
    c.ring(0, 0, 9.0, 1.0, CYAN)
    c.ring(0, 0, 5.6, 1.5, CYAN_HI, a0=math.radians(-200), a1=math.radians(60))
    a = math.radians(-200)
    tx, ty = 5.6 * math.cos(a), 5.6 * math.sin(a)
    c.poly([(tx - 2.6, ty + 0.6), (tx + 2.4, ty + 0.2), (tx + 0.2, ty + 3.9)], CYAN_HI)
    c.line([(0, 0), (0, -3.2)], 0.9, CYAN_HI)
    c.line([(0, 0), (2.2, 1.2)], 0.9, CYAN_HI)
    return c


def reticle():
    c = Cv(40, 40)
    red = '#ff5a4a'
    g = c.blank()
    g.ring(0, 0, 13, 2.4, red)
    g.blur(1.2)
    c.comp(g, 0.5)
    for i in range(4):
        a0 = i * math.pi / 2 + 0.25
        c.ring(0, 0, 13, 1.1, red, a0=a0, a1=a0 + math.pi / 2 - 0.5)
        a = i * math.pi / 2
        c.line([(9.5 * math.cos(a), 9.5 * math.sin(a)), (16.5 * math.cos(a), 16.5 * math.sin(a))], 1.1, red)
    c.circ(0, 0, 1.3, red)
    return c


def watch_face():
    """HUD watch body. The gauge arc and hand are drawn in code on top. Centre of dial = canvas centre + (0, 4)."""
    c = Cv(48, 56)
    cy = 4
    # crown + loop
    c.ring(0, cy - 23.5, 3.0, 1.1, '#a8842f')
    c.rrect(0, cy - 19.6, 5.0, 4.0, 1.0, '#a8842f')
    c.rrect(0, cy - 19.9, 4.0, 3.0, 0.8, GOLD)
    c.circ(0, cy, 19.0, '#7a5f20')
    c.circ(0, cy, 18.4, GOLD)
    c.circ(-0.6, cy - 0.6, 17.2, '#ffe08a')
    c.circ(0.3, cy + 0.3, 17.0, GOLD)
    c.circ(0, cy, 15.6, '#7a5f20')
    c.circ(0, cy, 15.0, '#0d1016')
    c.circ(0, cy, 14.4, '#141923')
    for i in range(60):
        a = i * math.pi / 30 - math.pi / 2
        l, w, cl = (2.6, 0.7, '#cfd6e6') if i % 5 == 0 else (1.1, 0.35, '#5a6272')
        c.line([((13.6 - l) * math.cos(a), cy + (13.6 - l) * math.sin(a)), (13.6 * math.cos(a), cy + 13.6 * math.sin(a))], w, cl)
    hl = c.blank()
    hl.ell(-5, cy - 7, 8, 4, col('#ffffff', 26), rot=-0.6)
    c.comp(hl)
    c.outline(0.6, INK)
    return c


# ---------------------------------------------------------------- upgrade icons (white line art)
def icon(draw):
    c = Cv(20, 20)
    draw(c)
    return c

W = '#ffffff'

def i_quick(c):
    c.ring(0, 0.5, 6.2, 1.2, W)
    c.rrect(0, -7.4, 3, 1.8, 0.5, W)
    c.line([(0, 0.5), (0, -3.4)], 1.2, W)
    c.line([(0, 0.5), (3.0, 2.2)], 1.2, W)

def i_long(c):
    c.line([(-4.5, -7), (4.5, -7)], 1.3, W)
    c.line([(-4.5, 7), (4.5, 7)], 1.3, W)
    c.line([(-3.8, -7), (-3.8, -4), (0, 0), (3.8, -4), (3.8, -7)], 1.2, W)
    c.line([(-3.8, 7), (-3.8, 4), (0, 0), (3.8, 4), (3.8, 7)], 1.2, W)
    c.poly([(-2.6, 6.4), (0, 2.6), (2.6, 6.4)], W)

def i_wide(c):
    c.circ(0, 0, 1.8, W)
    c.ring(0, 0, 4.6, 1.1, W)
    c.ring(0, 0, 7.8, 1.1, W, a0=-0.9, a1=0.9)
    c.ring(0, 0, 7.8, 1.1, W, a0=math.pi - 0.9, a1=math.pi + 0.9)

def i_pierce(c):
    c.rrect(-1.5, 0, 2.2, 13, 0.8, W)
    c.line([(-8, 0), (6.5, 0)], 1.3, W)
    c.poly([(4.6, -2.8), (8.6, 0), (4.6, 2.8)], W)

def i_split(c):
    c.line([(-8, 0), (-2, 0)], 1.3, W)
    c.line([(-2, 0), (5, -4.6)], 1.3, W)
    c.line([(-2, 0), (5, 4.6)], 1.3, W)
    c.poly([(3.2, -6.6), (8.2, -6.0), (5.8, -1.8)], W)
    c.poly([(3.2, 6.6), (8.2, 6.0), (5.8, 1.8)], W)

def i_heavy(c):
    c.rrect(-1.0, 0, 11, 6.4, 3.2, W)
    c.poly([(2.5, -3.2), (8.6, 0), (2.5, 3.2)], W)
    c.rrect(-5.6, 0, 1.4, 6.4, 0.3, col('#000000', 0))

def i_homing(c):
    c.ring(4.2, -3.8, 3.2, 1.1, W)
    c.circ(4.2, -3.8, 1.0, W)
    c.ring(-1.5, -2.0, 6.5, 1.2, W, a0=math.radians(70), a1=math.radians(185))
    c.poly([(-8.6, -4.6), (-5.0, -1.0), (-9.2, 0.6)], W)

def i_life(c):
    h = heart(W, W)
    pts = []
    for i in range(80):
        t = 2 * math.pi * i / 80
        x = 16 * math.sin(t) ** 3
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        pts.append((x * 0.42 - 1.2, y * 0.42 + 0.6))
    c.poly(pts, W)
    c.line([(6.4, -8), (6.4, -3.6)], 1.2, W)
    c.line([(4.2, -5.8), (8.6, -5.8)], 1.2, W)

def i_shock(c):
    c.circ(0, 0, 2.2, W)
    for i in range(8):
        a = i * math.pi / 4
        c.line([(4.6 * math.cos(a), 4.6 * math.sin(a)), (8.2 * math.cos(a), 8.2 * math.sin(a))], 1.2, W)

def i_speed(c):
    for x in (-5.5, -0.5, 4.5):
        c.line([(x - 2, -5.5), (x + 2.5, 0), (x - 2, 5.5)], 1.4, W)

def i_shield(c):
    c.line([(0, -8), (6.4, -5.4), (6.0, 1.5), (0, 8), (-6.0, 1.5), (-6.4, -5.4), (0, -8)], 1.3, W)
    c.line([(-2.6, 0), (-0.4, 2.4), (3.2, -2.6)], 1.3, W)


def project_icon():
    c = Cv(16, 16, u=4)
    c.circ(0, 0, 7.6, '#0d1016')
    c.ring(0, 0, 6.6, 0.9, CYAN)
    for i in range(12):
        a = i * math.pi / 6
        c.line([(5.0 * math.cos(a), 5.0 * math.sin(a)), (5.9 * math.cos(a), 5.9 * math.sin(a))], 0.45, CYAN_HI)
    c.circ(0, 0, 3.9, '#444856')
    c.circ(0, 0, 2.9, CYAN)
    c.circ(0, 0, 2.4, '#4a4e5c')
    c.line([(-1.3, 0), (1.5, 0)], 0.55, '#33363f')
    return c


def main():
    for f in range(3):
        save(hitman(f), 'hitman_%d' % f)
        save(guard(f), 'guard_%d' % f)
        save(shotgunner(f), 'shotgunner_%d' % f)
    save(sniper(), 'sniper_0')
    save(drone_body(), 'drone_body')
    save(drone_rotor(), 'drone_rotor')
    save(bullet('#fff6d8', '#ffb347', '#ff7a1a'), 'bullet_enemy')
    save(bullet('#ffffff', '#ff6a5a', '#ff2a3a', length=12.0, width=2.6, w=28), 'bullet_sniper')
    save(bullet('#ffffff', CYAN, '#1ad0c0'), 'bullet_return')
    save(bullet_tag(), 'bullet_tag')
    save(soft_glow(), 'glow')
    save(ring_tex(), 'ring')
    save(ring_ticks(), 'ring_ticks')
    save(spark(), 'spark')
    save(dot(), 'dot')
    save(shard(), 'shard')
    save(muzzle(), 'muzzle')
    save(shadow(), 'shadow')
    save(heart(CREAM, '#ffffff'), 'heart')
    save(heart(CREAM, '#ffffff', empty=True), 'heart_empty')
    save(rewind_icon(), 'rewind')
    save(reticle(), 'reticle')
    save(watch_face(), 'watch')
    for name, fn in (('quick', i_quick), ('long', i_long), ('wide', i_wide), ('pierce', i_pierce),
                     ('split', i_split), ('heavy', i_heavy), ('homing', i_homing), ('life', i_life),
                     ('shock', i_shock), ('speed', i_speed), ('shield', i_shield)):
        save(icon(fn), 'icon_' + name)
    project_icon().out().save(os.path.join(OUT, '..', '..', 'icon.png'))

    # contact sheet for review
    names = sorted(n for n in os.listdir(OUT) if n.endswith('.png'))
    ims = [Image.open(os.path.join(OUT, n)) for n in names]
    sheet = Image.new('RGBA', (1600, 1000), (52, 58, 74, 255))
    x = y = 8
    rowh = 0
    for im in ims:
        if x + im.width > 1592:
            x, y, rowh = 8, y + rowh + 8, 0
        sheet.alpha_composite(im, (x, y))
        x += im.width + 8
        rowh = max(rowh, im.height)
    sheet.crop((0, 0, 1600, y + rowh + 8)).save(os.path.join(os.path.dirname(__file__), 'sheet_gfx.png'))


if __name__ == '__main__':
    main()
