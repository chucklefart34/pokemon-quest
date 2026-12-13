"""Build Cubeworks, the game's voxel block font, from the pixel art below.

Every pixel is a 100-unit block. Strokes are two blocks wide like the toy
models, outer corners are bevelled like the finished cubes, and lowercase is
drawn as five-block small capitals.

Usage: python tools/build_block_font.py   (writes fonts/Cubeworks.ttf)
"""
import pathlib
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from shapely.geometry import box
from shapely.geometry.polygon import orient
from shapely.ops import unary_union

PX = 100
BEVEL = 24
GAP = 80  # space after each glyph
CAP = 7

# (rows top to bottom, rows below baseline)
G = {}
def glyph(chars, art, below=0, top=None):
    rows = [r for r in art.strip("\n").split("\n")]
    for ch in chars:
        G[ch] = (rows, below, len(rows) - below if top is None else top)

CAPS = """
A
.####.
##..##
##..##
######
##..##
##..##
##..##
B
#####.
##..##
##..##
#####.
##..##
##..##
#####.
C
.####.
##..##
##....
##....
##....
##..##
.####.
D
####..
##.##.
##..##
##..##
##..##
##.##.
####..
E
######
##....
##....
#####.
##....
##....
######
F
######
##....
##....
#####.
##....
##....
##....
G
.####.
##..##
##....
##.###
##..##
##..##
.#####
H
##..##
##..##
##..##
######
##..##
##..##
##..##
I
######
..##..
..##..
..##..
..##..
..##..
######
J
...###
....##
....##
....##
##..##
##..##
.####.
K
##..##
##.##.
####..
###...
####..
##.##.
##..##
L
##....
##....
##....
##....
##....
##....
######
M
##...##
###.###
#######
##.#.##
##...##
##...##
##...##
N
##..##
###.##
######
##.###
##..##
##..##
##..##
O
.####.
##..##
##..##
##..##
##..##
##..##
.####.
P
#####.
##..##
##..##
#####.
##....
##....
##....
Q
.####.
##..##
##..##
##..##
##.###
##.##.
.##.##
R
#####.
##..##
##..##
#####.
####..
##.##.
##..##
S
.####.
##..##
##....
.####.
....##
##..##
.####.
T
######
..##..
..##..
..##..
..##..
..##..
..##..
U
##..##
##..##
##..##
##..##
##..##
##..##
.####.
V
##..##
##..##
##..##
##..##
.####.
.####.
..##..
W
##...##
##...##
##...##
##.#.##
#######
###.###
##...##
X
##..##
##..##
.####.
..##..
.####.
##..##
##..##
Y
##..##
##..##
.####.
..##..
..##..
..##..
..##..
Z
######
....##
...##.
..##..
.##...
##....
######
0
.####.
##..##
##.###
######
###.##
##..##
.####.
1
..##..
.###..
..##..
..##..
..##..
..##..
.####.
2
.####.
##..##
....##
..###.
.##...
##....
######
3
.####.
##..##
....##
..###.
....##
##..##
.####.
4
...###
..####
.##.##
##..##
######
....##
....##
5
######
##....
#####.
....##
....##
##..##
.####.
6
.####.
##....
##....
#####.
##..##
##..##
.####.
7
######
....##
...##.
..##..
..##..
..##..
..##..
8
.####.
##..##
##..##
.####.
##..##
##..##
.####.
9
.####.
##..##
##..##
.#####
....##
...##.
.###..
"""

SMALL = """
a
.####.
##..##
######
##..##
##..##
b
#####.
##..##
#####.
##..##
#####.
c
.#####
##....
##....
##....
.#####
d
####..
##.##.
##..##
##.##.
####..
e
######
##....
#####.
##....
######
f
######
##....
#####.
##....
##....
g
.#####
##....
##.###
##..##
.####.
h
##..##
##..##
######
##..##
##..##
i
####
.##.
.##.
.##.
####
j
..###
...##
...##
##.##
.###.
k
##..##
##.##.
####..
##.##.
##..##
l
##....
##....
##....
##....
######
m
##...##
###.###
##.#.##
##...##
##...##
n
##..##
###.##
######
##.###
##..##
o
.####.
##..##
##..##
##..##
.####.
p
#####.
##..##
#####.
##....
##....
q
.####.
##..##
##.###
##.##.
.##.##
r
#####.
##..##
#####.
##.##.
##..##
s
.#####
##....
.####.
....##
#####.
t
######
..##..
..##..
..##..
..##..
u
##..##
##..##
##..##
##..##
.####.
v
##..##
##..##
##..##
.####.
..##..
w
##...##
##...##
##.#.##
#######
.##.##.
x
##..##
.####.
..##..
.####.
##..##
y
##..##
##..##
.####.
..##..
..##..
z
######
...##.
..##..
.##...
######
"""

def parse(block):
    lines = block.strip("\n").split("\n")
    i = 0
    while i < len(lines):
        ch = lines[i]
        rows = []
        i += 1
        while i < len(lines) and len(lines[i]) > 1:
            rows.append(lines[i])
            i += 1
        G[ch] = (rows, 0, len(rows))

parse(CAPS)
parse(SMALL)

E = "......."
glyph(".", "##\n##")
glyph(",", "##\n##\n.#", 1)
glyph("!", "##\n##\n##\n##\n##\n..\n##")
glyph("?", ".####.\n##..##\n....##\n..###.\n..##..\n......\n..##..")
glyph(":", "##\n##\n..\n..\n##\n##")
glyph(";", "##\n##\n..\n..\n##\n##\n.#", 1)
glyph("-−‐", "####\n....\n....\n....")
glyph("–", "#####\n.....\n.....\n.....")
glyph("—", "#######\n.......\n.......\n.......")
glyph("_", "######")
glyph("+", "..##..\n..##..\n######\n..##..\n..##..\n......", 0, 6)
glyph("=", "######\n......\n######\n......\n......", 0, 5)
glyph("/", "....##\n...##.\n...##.\n..##..\n.##...\n.##...\n##....")
glyph("\\", "##....\n.##...\n.##...\n..##..\n...##.\n...##.\n....##")
glyph("%", "##..##\n##.##.\n...##.\n..##..\n.##...\n.##.##\n##..##")
glyph("(", ".##\n##.\n##.\n##.\n##.\n##.\n.##")
glyph(")", "##.\n.##\n.##\n.##\n.##\n.##\n##.")
glyph("[", "###\n##.\n##.\n##.\n##.\n##.\n###")
glyph("]", "###\n.##\n.##\n.##\n.##\n.##\n###")
glyph("#", ".#.#.\n#####\n.#.#.\n#####\n.#.#.\n.....", 0, 6)
glyph("'’", "##\n##\n.#\n..\n..\n..\n..")
glyph("\"", "##.##\n##.##\n.....\n.....\n.....\n.....\n.....", 0, 7)
glyph("*", "#.#.#\n.###.\n#####\n.###.\n#.#.#\n.....\n.....", 0, 7)
glyph("<‹", "..##\n.##.\n##..\n.##.\n..##\n....")
glyph(">›", "##..\n.##.\n..##\n.##.\n##..\n....")
glyph("&", ".###..\n##.##.\n.###..\n####.#\n##.###\n##.##.\n.##.##")
glyph("$", "..##..\n.#####\n##.#..\n.####.\n..#.##\n#####.\n..##..")
glyph("@", ".#####.\n##...##\n##.####\n##.##.#\n##.####\n##.....\n.#####.")
glyph("•", ".##.\n####\n####\n.##.\n....\n....")
glyph("·", "##\n##\n..\n..\n..")
glyph("×", "##..##\n.####.\n..##..\n.####.\n##..##\n......")
glyph("→", "....#..\n....##.\n#######\n....##.\n....#..\n.......")
glyph("←", "..#....\n.##....\n#######\n.##....\n..#....\n.......")
glyph("★", "...#...\n..###..\n#######\n.#####.\n..###..\n.##.##.\n##...##")
glyph("◆", "..#..\n.###.\n#####\n.###.\n..#..\n.....")
glyph("✓", "......##\n.....##.\n##..##..\n.####...\n..##....\n........")
glyph("…", "##.##.##\n##.##.##")
glyph("é", "...##.\n..##..\n######\n##....\n#####.\n##....\n######")
glyph("|", "##\n##\n##\n##\n##\n##\n##\n##", 1)
glyph("~", ".##..#\n#..##.\n......\n......", 0, 5)
glyph("^", "..##..\n.####.\n##..##\n......\n......\n......\n......", 0, 7)

def outline(rows, below, top):
    cells = []
    for r, line in enumerate(rows):
        for c, v in enumerate(line):
            if v == "#":
                y = (top - 1 - r) * PX
                cells.append(box(c * PX, y, (c + 1) * PX, y + PX))
    shape = unary_union(cells)
    shape = shape.buffer(-BEVEL, join_style="mitre").buffer(BEVEL, join_style="bevel")
    polys = list(shape.geoms) if hasattr(shape, "geoms") else [shape]
    width = max(len(r) for r in rows)
    return polys, width


def draw(polys):
    pen = TTGlyphPen(None)
    for p in polys:
        p = orient(p, sign=-1.0)  # clockwise outer rings for TrueType
        for ring in [p.exterior] + list(p.interiors):
            pts = [(round(x), round(y)) for x, y in list(ring.coords)[:-1]]
            pen.moveTo(pts[0])
            for q in pts[1:]:
                pen.lineTo(q)
            pen.closePath()
    return pen.glyph()


def main():
    order = [".notdef", "space"]
    glyphs = {".notdef": TTGlyphPen(None).glyph(), "space": TTGlyphPen(None).glyph()}
    metrics = {".notdef": (400, 0), "space": (320, 0)}
    cmap = {32: "space", 0xA0: "space"}
    for ch, (rows, below, top) in G.items():
        name = "uni%04X" % ord(ch)
        polys, width = outline(rows, below, top)
        glyphs[name] = draw(polys)
        metrics[name] = (width * PX + GAP, 0)
        cmap[ord(ch)] = name
        order.append(name)
    fb = FontBuilder(1000, isTTF=True)
    fb.setupGlyphOrder(order)
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs)
    for name, g in glyphs.items():
        g.recalcBounds(fb.font["glyf"])
        metrics[name] = (metrics[name][0], getattr(g, "xMin", 0))
    fb.setupHorizontalMetrics(metrics)
    fb.setupHorizontalHeader(ascent=880, descent=-220)
    fb.setupNameTable({"familyName": "Cubeworks", "styleName": "Regular",
                       "uniqueFontIdentifier": "Cubeworks-Regular", "fullName": "Cubeworks",
                       "psName": "Cubeworks-Regular", "version": "Version 1.0"})
    fb.setupOS2(sTypoAscender=880, sTypoDescender=-220, usWinAscent=900, usWinDescent=240,
                sCapHeight=700, sxHeight=500)
    fb.setupPost()
    out = pathlib.Path(__file__).resolve().parents[1] / "fonts" / "Cubeworks.ttf"
    fb.save(out)
    print(out, len(order), "glyphs")


if __name__ == "__main__":
    main()
