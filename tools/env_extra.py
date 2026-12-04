"""Extra static detail for the flat environments: dimmed scenery in the side margins,
wall decoration and flat floor decals (no outlines or shadows, so they never read as cover)."""
import math
from artlib import mix

INK = '#14121f'
SIDES = (0, 325)          # x of the left / right margin columns (59 wide)
MW = 59


def dim(c, t=0.6):
    return mix(c, '#0b0b14', t)


def dk(e, t=0.14):
    return mix(e.floor, '#000000', t)


def lt(e, t=0.14):
    return mix(e.floor, '#ffffff', t)


def wall_windows(e, glass, n=9, w=16):
    c = e.c
    step = 256.0 / n
    for i in range(n):
        cx = 64 + step * (i + 0.5)
        c.rrect(cx, 12.2, w, 5.4, 1, INK)
        c.rrect(cx, 12.2, w - 1.6, 3.8, 0.6, glass)
        c.rect(cx - 0.4, 10.3, cx + 0.4, 14.1, INK)


# ------------------------------------------------------------------ office
def margin_office(c, floor):
    for x0 in SIDES:
        c.rect(x0, 0, x0 + MW, 256, dim('#4d5d9c', 0.55))
        for y in range(6, 250, 62):
            c.rect(x0 + 3, y, x0 + MW - 3, y + 2.4, dim('#9aa2b8'))
            c.rect(x0 + 3, y, x0 + 5.4, y + 44, dim('#9aa2b8'))
            c.rrect(x0 + 31, y + 14, 44, 15, 2, dim('#d39a58'))
            c.rrect(x0 + 24, y + 12, 12, 7, 1, dim('#6fe0f0', 0.35))
            c.rrect(x0 + 42, y + 13, 7, 9, 0.6, dim('#f6efdc'))
            c.circ(x0 + 31, y + 33, 7, dim('#3a3f4c'))


def decals_office(e):
    c = e.c
    wall_windows(e, '#9fd8ff')
    paper = lt(e, 0.55)
    for (x, y, r) in ((156, 44, 0.3), (206, 196, -0.5), (290, 120, 0.9), (84, 122, -0.2), (236, 222, 0.4), (300, 214, 1.2)):
        c.rrect(x, y, 5.4, 7, 0.5, paper, rot=r)
        c.rrect(x, y - 1, 3.4, 0.7, 0.2, dk(e, 0.1), rot=r)
    c.circ(170, 208, 5, dk(e, 0.12))
    c.circ(173, 211, 2.6, dk(e, 0.12))
    cable = dk(e, 0.3)
    c.line([(150, 70), (156, 88), (148, 100), (160, 112)], 1.0, cable)
    c.line([(284, 164), (292, 150), (286, 138)], 1.0, cable)
    for (x, y) in ((80, 228), (304, 30)):
        c.rrect(x, y, 14, 8, 1, dk(e, 0.22))
        for i in range(4):
            c.rect(x - 5.4 + i * 3, y - 2.6, x - 4.2 + i * 3, y + 2.6, dk(e, 0.4))
    # rug tassels
    for i in range(12):
        x = 148 + i * 8
        c.rect(x - 0.6, 94.5, x + 0.6, 97, '#6577c2')
        c.rect(x - 0.6, 159, x + 0.6, 161.5, '#6577c2')


# ------------------------------------------------------------------ rooftop
def margin_rooftop(c, floor):
    cols = ('#c95f47', '#7d869b', '#d9b24a', '#4f8fa8', '#8a6bb0')
    for x0 in SIDES:
        c.rect(x0, 0, x0 + MW, 256, dim('#3a3f4c', 0.5))
        c.rect(x0 + 21, 0, x0 + 38, 256, dim('#565c6e', 0.55))
        for y in range(4, 256, 18):
            c.rect(x0 + 29, y, x0 + 30, y + 9, dim('#ffd23f', 0.45))
        k = 0
        for side_x in (x0 + 1, x0 + 41):
            y = -6
            while y < 256:
                h = (34, 46, 28, 52)[k % 4]
                col_ = cols[k % 5]
                c.rrect(side_x + 8.5, y + h / 2.0, 17, h - 4, 1.5, dim(col_))
                for wy in range(int(y) + 6, int(y + h) - 6, 7):
                    for wx in (side_x + 4, side_x + 10):
                        c.rect(wx, wy, wx + 3, wy + 3.4, dim('#ffe9a0' if (wx + wy + k) % 3 else '#3a3f4c', 0.45))
                y += h
                k += 1


def decals_rooftop(e):
    c = e.c
    for i in range(16):
        x = 64 + i * 16
        c.rect(x + 7, 9.5, x + 9, 16, '#8b93a6')
    c.rect(63, 10.6, 321, 11.8, '#8b93a6')
    wet = lt(e, 0.16)
    for (x, y, rx, ry) in ((150, 206, 13, 5), (296, 110, 9, 4), (84, 108, 8, 5), (216, 34, 10, 4)):
        c.ell(x, y, rx, ry, wet)
        c.ell(x - rx * 0.3, y - ry * 0.3, rx * 0.35, ry * 0.3, lt(e, 0.3))
    crack = dk(e, 0.28)
    c.line([(70, 210), (82, 218), (80, 230), (92, 236)], 0.7, crack)
    c.line([(310, 60), (300, 72), (306, 84)], 0.7, crack)
    c.line([(170, 60), (178, 66), (176, 74)], 0.7, crack)
    pipe = '#8b93a6'
    c.rect(136, 62, 238, 65, dk(e, 0.3))
    c.rect(136, 60, 238, 63.4, pipe)
    for x in (150, 186, 222):
        c.rect(x, 59.4, x + 2.4, 64, '#aab2c4')
    for (x, y) in ((70, 24), (314, 24), (70, 232), (314, 232)):
        c.circ(x, y, 2.4, '#2c5a5f')


# ------------------------------------------------------------------ garage
def margin_garage(c, floor):
    cars = ('#e0453c', '#3f8fe0', '#f2b83a', '#3fae62', '#e9edf8', '#9a6bff')
    k = 0
    for x0 in SIDES:
        c.rect(x0, 0, x0 + MW, 256, dim('#5c6272', 0.55))
        for y in range(2, 256, 36):
            c.rect(x0 + 6, y, x0 + MW - 6, y + 1.4, dim('#ffd23f', 0.5))
            if (k * 7 + 3) % 5 != 0:
                col_ = cars[k % 6]
                c.rrect(x0 + 30, y + 19, 40, 22, 6, dim(col_))
                c.rrect(x0 + 30, y + 19, 20, 16, 3, dim(mix(col_, '#ffffff', 0.3)))
                c.rrect(x0 + 21, y + 19, 4, 13, 1.4, dim('#2b3a5c'))
                c.rrect(x0 + 39, y + 19, 4, 13, 1.4, dim('#2b3a5c'))
            k += 1


def decals_garage(e):
    c = e.c
    for i in range(8):
        x = 64 + i * 32
        c.rect(x, 9.5, x + 16, 16, '#2b2f3a')
    oil = dk(e, 0.3)
    for (x, y, r) in ((84, 100, 6), (88, 104, 3.4), (300, 150, 5), (296, 196, 4), (170, 190, 3)):
        c.circ(x, y, r, oil)
    tyre = dk(e, 0.2)
    for off in (0, 9):
        pts = [(140 + off + 18 * math.sin(i * 0.22), 150 + i * 5) for i in range(18)]
        c.line(pts, 1.6, tyre)
    grate = dk(e, 0.4)
    for (x, y) in ((192, 100), (192, 186)):
        c.rrect(x, y, 14, 7, 1, grate)
        for i in range(5):
            c.rect(x - 5.6 + i * 2.6, y - 2.4, x - 4.6 + i * 2.6, y + 2.4, e.floor)
    num = mix(e.floor, '#ffffff', 0.3)
    for i, y in enumerate(range(18 + 12, 240, 34)):
        for x in (72, 304):
            c.rrect(x + 4, y + 6, 8, 2, 0.6, num)
            if i % 2:
                c.rrect(x + 4, y + 10, 8, 2, 0.6, num)


# ------------------------------------------------------------------ club
def margin_club(c, floor):
    for x0 in SIDES:
        c.rect(x0, 0, x0 + MW, 256, dim('#6a3f8f', 0.6))
        for j in range(8):
            for i in range(2):
                if (i + j) % 2 == 0:
                    c.rect(x0 + i * 30, j * 32, x0 + i * 30 + 30, j * 32 + 32, dim('#7648a0', 0.58))
        for y in (52, 128, 204):
            c.circ(x0 + 30, y, 10, dim('#2b2238', 0.3))
            c.circ(x0 + 30, y, 8.4, dim('#ff4fa8', 0.55))
            c.circ(x0 + 27, y - 2, 1.8, dim('#3dd6d8', 0.4))
            c.circ(x0 + 33, y + 2, 1.8, dim('#ffd23f', 0.4))


def decals_club(e):
    c = e.c
    for i in range(16):
        x = 68 + i * 16
        c.rrect(x + 4, 12.4, 9, 4, 1, ('#ff4fa8', '#3dd6d8', '#ffd23f', '#9a6bff')[i % 4])
    conf = ('#ff5fb0', '#3dd6d8', '#ffd23f', '#f6efdc')
    pts = ((80, 80), (92, 210), (120, 98), (130, 222), (150, 70), (250, 84), (270, 210), (300, 96), (306, 226),
           (236, 222), (160, 212), (110, 66), (284, 72), (312, 150), (72, 150), (200, 76), (220, 216))
    for i, (x, y) in enumerate(pts):
        c.rrect(x, y, 2.6, 1.3, 0.4, conf[i % 4], rot=i * 0.9)
    c.ell(136, 60, 7, 3.4, dk(e, 0.2))
    c.ell(258, 226, 6, 3, dk(e, 0.2))
    cable = '#2b2238'
    c.line([(108, 52), (112, 62), (150, 64), (160, 50)], 1.1, cable)
    c.line([(276, 52), (272, 62), (234, 64), (224, 50)], 1.1, cable)


# ------------------------------------------------------------------ subway
def margin_subway(c, floor):
    for x0 in SIDES:
        c.rect(x0, 0, x0 + MW, 256, dim('#7d8fa0', 0.6))
        for y in range(0, 256, 16):
            c.rect(x0, y, x0 + MW, y + 0.8, dim('#5a6a78', 0.6))
        c.rect(x0, 100, x0 + MW, 156, dim('#ffd23f', 0.62))
        c.rect(x0, 106, x0 + MW, 150, '#0d0d16')
        for y in (119, 137):
            c.rect(x0, y - 1, x0 + MW, y + 1, dim('#c3c7d2', 0.62))
        for x in range(x0 + 4, x0 + MW, 12):
            c.rect(x, 113, x + 4, 143, dim('#6b4a34', 0.6))
        for y in (40, 210):
            c.rrect(x0 + 30, y, 34, 10, 2, dim('#d39a58'))
        c.rrect(x0 + 30, 72, 12, 12, 1.5, dim('#dfe3ec'))
        c.rrect(x0 + 30, 180, 12, 12, 1.5, dim('#dfe3ec'))


def decals_subway(e):
    c = e.c
    for i in range(4):
        x = 80 + i * 68
        c.rrect(x + 10, 12.4, 26, 5, 1, INK)
        c.rrect(x + 10, 12.4, 24.4, 3.4, 0.6, ('#3f8fe0', '#e0453c', '#3fae62', '#ffd23f')[i])
        c.rect(x + 2, 11.9, x + 12, 12.9, '#f6efdc')
    bump = lt(e, 0.2)
    for y in (94, 97, 159, 162):
        for x in range(68, 320, 6):
            c.circ(x, y, 0.9, bump)
    gum = dk(e, 0.22)
    for (x, y) in ((90, 40), (150, 70), (232, 48), (300, 86), (84, 220), (160, 172), (244, 222), (300, 226), (212, 176)):
        c.circ(x, y, 1.3, gum)
    arrow = lt(e, 0.22)
    for (x, y, s) in ((150, 84, 1), (236, 84, 1), (150, 172, -1), (250, 228, -1)):
        c.rect(x - 1.4, y - 5 * s, x + 1.4, y + 4 * s, arrow)
        c.poly([(x - 4.4, y + 3 * s), (x + 4.4, y + 3 * s), (x, y + 9 * s)], arrow)
    c.rrect(300, 44, 9, 9, 4.5, '#3a3f4c')
    c.rrect(300, 44, 6, 6, 3, '#565c6e')


# ------------------------------------------------------------------ kitchen
def margin_kitchen(c, floor):
    for x0 in SIDES:
        c.rect(x0, 0, x0 + MW, 256, dim('#a56c38', 0.6))
        for x in range(x0, x0 + MW, 10):
            c.rect(x, 0, x + 0.8, 256, dim('#7a4c24', 0.6))
        for y in (40, 128, 216):
            c.circ(x0 + 30, y, 15, dim('#2b2238', 0.2))
            c.circ(x0 + 30, y, 13.4, dim('#f4f6fb'))
            for (dx, dy) in ((-6, -4), (6, 4)):
                c.circ(x0 + 30 + dx, y + dy, 3.6, dim('#dfe4ee', 0.5))
                c.circ(x0 + 30 + dx, y + dy, 1.8, dim(('#e0453c', '#ffd23f')[dx > 0], 0.5))
            c.circ(x0 + 30, y, 1.8, dim('#ff8a2a', 0.45))


def decals_kitchen(e):
    c = e.c
    for i in range(5):
        x = 150 + i * 22
        c.rect(x + 3.4, 9.5, x + 4.6, 13, '#3a3f4c')
        if i % 2 == 0:
            c.circ(x + 4, 13.4, 2.8, INK)
            c.circ(x + 4, 13.4, 2.0, '#8b93a6')
        else:
            c.rrect(x + 4, 13.6, 2.6, 4.4, 1, '#e9edf8')
    c.rrect(88, 12.4, 30, 5, 1, INK)
    c.rrect(88, 12.4, 28.4, 3.4, 0.6, '#3fae62')
    c.rrect(192, 152, 60, 20, 3, '#3a3f4c')
    c.rrect(192, 152, 56, 16, 2, '#565c6e')
    for i in range(7):
        c.rect(168 + i * 8, 145, 169.4 + i * 8, 159, '#3a3f4c')
    c.circ(118, 110, 4.4, dk(e, 0.4))
    c.circ(118, 110, 3.2, dk(e, 0.2))
    for a in range(4):
        dx, dy = math.cos(a * math.pi / 4), math.sin(a * math.pi / 4)
        c.line([(118 - dx * 2.8, 110 - dy * 2.8), (118 + dx * 2.8, 110 + dy * 2.8)], 0.5, dk(e, 0.4), caps=False)
    for (x, y, rx, ry, f) in ((150, 64, 7, 3.4, '#e0453c'), (240, 150, 5, 3, '#ffd23f'), (296, 110, 6, 3, '#f4f6fb')):
        c.ell(x, y, rx, ry, mix(e.floor, f, 0.55))
        c.circ(x + rx * 0.9, y + ry * 0.8, 1.2, mix(e.floor, f, 0.55))
    for (x, y) in ((84, 90), (86, 128), (300, 224)):
        c.rrect(x, y, 3, 1.2, 0.5, '#f6efdc', rot=0.6)


# ------------------------------------------------------------------ casino
def margin_casino(c, floor):
    for x0 in SIDES:
        c.rect(x0, 0, x0 + MW, 256, dim('#a63a48', 0.62))
        for y in range(8, 250, 30):
            for dx in (16, 43):
                c.rrect(x0 + dx, y + 10, 18, 20, 2.4, dim('#6a3f8f', 0.5))
                c.rrect(x0 + dx, y + 6, 13, 7, 1, dim('#f6efdc', 0.5))
                c.circ(x0 + dx, y + 15, 1.6, dim('#ffd23f', 0.4))


def decals_casino(e):
    c = e.c
    for i in range(32):
        c.circ(68 + i * 8, 13, 1.3, '#ffd23f' if i % 2 else '#ff8a5a')
    chips = ('#e0453c', '#ffd23f', '#3f8fe0', '#f6efdc')
    for i, (x, y) in enumerate(((84, 110), (88, 113), (170, 96), (214, 190), (218, 187), (300, 120), (160, 220), (296, 212), (76, 208))):
        c.circ(x, y, 1.9, mix(chips[i % 4], '#000000', 0.25))
        c.circ(x, y - 0.4, 1.5, chips[i % 4])
    for i, (x, y, r) in enumerate(((180, 60, 0.4), (206, 150, -0.7), (304, 100, 1.1), (140, 206, 0.2))):
        c.rrect(x, y, 4, 5.6, 0.6, '#f6efdc', rot=r)
        c.circ(x, y, 0.9, '#e0453c' if i % 2 else '#2b2f3a')
    c.circ(192, 128, 26, '#b24553')
    c.ring(192, 128, 26, 1.4, '#ffd23f')
    c.ring(192, 128, 18, 1.0, '#ffd23f')
    pts = []
    for i in range(10):
        r = 12 if i % 2 == 0 else 5
        a = -math.pi / 2 + i * math.pi / 5
        pts.append((192 + r * math.cos(a), 128 + r * math.sin(a)))
    c.poly(pts, '#ffd23f')


# ------------------------------------------------------------------ docks
def margin_docks(c, floor):
    for x0 in SIDES:
        c.rect(x0, 0, x0 + MW, 256, dim('#2f8fc8', 0.5))
        for j in range(22):
            for i in range(3):
                x = x0 + 6 + i * 20 + (8 if j % 2 else 0)
                y = 6 + j * 12
                c.line([(x, y), (x + 4, y - 1.4), (x + 8, y)], 0.9, dim('#8fd8ff', 0.45))
        edge = x0 + MW - 6 if x0 == 0 else x0
        c.rect(edge, 0, edge + 6, 256, dim('#a56c38', 0.5))
        for y in range(0, 256, 12):
            c.rect(edge, y, edge + 6, y + 0.8, dim('#6b4a34', 0.5))
        for y in (40, 128, 216):
            c.circ(edge + 3, y, 2.6, dim('#e9edf8', 0.4))


def decals_docks(e):
    c = e.c
    for i in range(16):
        x = 64 + i * 16
        c.poly([(x, 16), (x + 5, 16), (x + 11, 9.5), (x + 6, 9.5)], INK)
    tyre = dk(e, 0.2)
    for off in (0, 10):
        c.line([(70, 126 + off), (150, 124 + off), (176, 150 + off)], 1.6, tyre)
        c.line([(206, 150 + off), (240, 128 + off), (318, 126 + off)], 1.6, tyre)
    rope = '#c9a66b'
    for (x, y) in ((172, 44), (300, 150), (150, 222)):
        c.ring(x, y, 4.4, 1.5, mix(e.floor, rope, 0.8))
        c.ring(x, y, 2.0, 1.2, mix(e.floor, rope, 0.8))
    num = lt(e, 0.3)
    for (x, y) in ((72, 70), (300, 20), (72, 224)):
        c.rrect(x + 5, y, 10, 2, 0.5, num)
        c.rrect(x + 5, y + 4, 6, 2, 0.5, num)
    for (x, y, r) in ((200, 60, 5), (204, 64, 2.6), (130, 136, 4), (276, 140, 3)):
        c.circ(x, y, r, dk(e, 0.22))
    for (x, y) in ((210, 222), (216, 220), (212, 216)):
        c.rrect(x, y, 3.4, 1.4, 0.5, '#f6efdc', rot=x * 0.3)
