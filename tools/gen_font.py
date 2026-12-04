"""Renders the stroke font into a glyph sheet (assets/gfx/font.png). Run: python tools/gen_font.py"""
import json, os, sys
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from artlib import Cv

HERE = os.path.dirname(__file__)
G = json.load(open(os.path.join(HERE, 'font_glyphs.json')))
PX = 16          # pixels per glyph unit
CW, CHH = 6, 9   # cell size in glyph units (1 unit of padding around the 4 x 6 grid, room for descenders)
COLS = 8
WEIGHT = 0.95

chars = list(G.keys())
rows = (len(chars) + COLS - 1) // COLS
sheet = Image.new('RGBA', (COLS * CW * PX, rows * CHH * PX), (255, 255, 255, 0))
for i, ch in enumerate(chars):
    c = Cv(CW, CHH, origin=(1, 1), u=PX, ss=4)
    for stroke in G[ch]:
        pts = [(stroke[k], stroke[k + 1]) for k in range(0, len(stroke), 2)]
        c.line(pts, WEIGHT, '#ffffff')
    sheet.alpha_composite(c.out(), ((i % COLS) * CW * PX, (i // COLS) * CHH * PX))
# keep RGB white everywhere so filtered edges do not darken
r, g, b, a = sheet.split()
white = Image.new('L', sheet.size, 255)
Image.merge('RGBA', (white, white, white, a)).save(os.path.join(HERE, '..', 'assets', 'gfx', 'font.png'))
print(''.join(chars))
