"""Cut static Fredoka weights and add the game's extra symbols (★ → ← ◆ ✓).

Usage: python tools/build_font.py path/to/Fredoka[wdth,wght].ttf
Writes fonts/Fredoka-SemiBold.ttf, used as a fallback for symbols Cubeworks lacks.
"""
import math, pathlib, sys
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
from fontTools.pens.ttGlyphPen import TTGlyphPen

OUT = pathlib.Path(__file__).resolve().parents[1] / "fonts"


def polygon(pen, points):
    pen.moveTo(points[0])
    for p in points[1:]:
        pen.lineTo(p)
    pen.closePath()


def star(cx, cy, outer, inner):
    pts = []
    for i in range(10):
        r = outer if i % 2 == 0 else inner
        a = math.pi / 2 + i * math.pi / 5
        pts.append((round(cx + r * math.cos(a)), round(cy + r * math.sin(a))))
    return pts[::-1]  # clockwise for TrueType


def add_symbols(font):
    cap = font["OS/2"].sCapHeight or 700
    mid = cap // 2
    shapes = {
        0x2605: (900, [star(450, mid, 430, 190)]),
        0x2192: (860, [[(70, mid - 80), (70, mid + 80), (470, mid + 80), (470, mid + 250),
                        (800, mid), (470, mid - 250), (470, mid - 80)][::-1]]),
        0x2190: (860, [[(790, mid - 80), (790, mid + 80), (390, mid + 80), (390, mid + 250),
                        (60, mid), (390, mid - 250), (390, mid - 80)]]),
        0x25C6: (760, [[(380, mid + 330), (710, mid), (380, mid - 330), (50, mid)]]),
        0x2713: (840, [[(60, mid), (180, mid + 120), (320, mid - 30), (690, cap), (800, cap - 110),
                        (320, -60)][::-1]]),
    }
    cmap_tables = [t for t in font["cmap"].tables if t.isUnicode()]
    order = font.getGlyphOrder()
    for code, (advance, contours) in shapes.items():
        name = "uni%04X" % code
        pen = TTGlyphPen(None)
        for c in contours:
            polygon(pen, c)
        glyph = pen.glyph()
        font["glyf"][name] = glyph
        glyph.recalcBounds(font["glyf"])
        font["hmtx"][name] = (advance, glyph.xMin)
        if name not in order:
            order.append(name)
        for t in cmap_tables:
            t.cmap[code] = name
    font.setGlyphOrder(order)
    font["maxp"].numGlyphs = len(order)


def main(source):
    OUT.mkdir(exist_ok=True)
    for weight, label in [(600, "SemiBold")]:
        font = instancer.instantiateVariableFont(TTFont(source), {"wght": weight, "wdth": 100})
        add_symbols(font)
        font.save(OUT / f"Fredoka-{label}.ttf")


if __name__ == "__main__":
    main(sys.argv[1])
