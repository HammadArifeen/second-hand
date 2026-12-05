"""Gold, silver and bronze leaderboard medals (assets/gfx/p_medal_1..3.png), flat cartoon style.
Run: python tools/gen_medals.py"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from artlib import Cv, mix
from gen_parts import INK, OL, OUT

WHITE = '#ffffff'
METALS = {
    1: ('#ffcf4a', '#e09a1c', '#d8343c'),
    2: ('#dfe6f2', '#9aa7bd', '#3a78d8'),
    3: ('#e59a5a', '#a8592a', '#2fa56a'),
}

# stroke paths for the digits 1, 2, 3 in a 2.6 x 3.6 box centred on the disc
DIGITS = {
    1: [[(-0.6, -1.0), (0.3, -1.8), (0.3, 1.8)], [(-0.7, 1.8), (1.3, 1.8)]],
    2: [[(-1.1, -1.0), (-0.6, -1.7), (0.6, -1.7), (1.1, -1.0), (1.1, -0.4), (-1.1, 1.8), (1.2, 1.8)]],
    3: [[(-1.1, -1.7), (1.1, -1.7), (0.0, -0.2), (0.7, -0.2), (1.2, 0.4), (1.2, 1.1), (0.6, 1.8), (-0.6, 1.8), (-1.2, 1.2)]],
}


def medal(n):
    face, rim, ribbon = METALS[n]
    c = Cv(16, 20, origin=(8, 9))
    # ribbon: two straps meeting behind the disc
    dark = mix(ribbon, INK, 0.3)
    c.poly([(-4.6, -8.6), (-1.6, -8.6), (1.4, -1.0), (-1.6, -1.0)], ribbon)
    c.poly([(4.6, -8.6), (1.6, -8.6), (-1.4, -1.0), (1.6, -1.0)], dark)
    c.rect(-0.35, -8.6, 0.35, -2.0, mix(ribbon, WHITE, 0.35))
    # disc
    c.circ(0, 3.2, 5.6, rim)
    c.circ(0, 3.2, 4.5, face)
    c.ring(0, 3.2, 3.7, 0.45, mix(face, WHITE, 0.45))
    c.ell(-1.8, 1.0, 1.1, 0.7, mix(face, WHITE, 0.6), rot=-0.6)
    for path in DIGITS[n]:
        c.line([(x, y + 3.3) for x, y in path], 0.75, rim)
    c.outline(OL, INK)
    return c


def main():
    for n in METALS:
        medal(n).save(os.path.join(OUT, 'p_medal_%d.png' % n))
        print('p_medal_%d.png' % n)


if __name__ == '__main__':
    main()
