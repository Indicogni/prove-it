# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
#
# Subset JuliaMono (SIL OFL 1.1, Reserved Font Name "JuliaMono") for the course site and rename it,
# as the OFL requires of a Modified Version: the family becomes "Prove It Mono".
#
#   python site/tools/subset-font.py <JuliaMono-Style.ttf> <out.woff2> <Style>
#
# Needs fonttools and brotli (a virtual environment; never at site build time). See
# site/assets/fonts/README.md for the sources and their SHA-256 values.
import sys
from fontTools import subset
from fontTools.ttLib import TTFont
SRC, OUT, STYLE = sys.argv[1], sys.argv[2], sys.argv[3]
ranges = [(0x20, 0x7E), (0xA0, 0xFF), (0x131, 0x131), (0x152, 0x153), (0x2C6, 0x2C6), (0x2DC, 0x2DC), (0x391, 0x3C9),
          (0x2010, 0x2027), (0x2030, 0x203A), (0x2070, 0x209C), (0x2102, 0x2102), (0x2115, 0x2115), (0x211A, 0x211D), (0x2124, 0x2124),
          (0x2190, 0x21FF), (0x2200, 0x22FF), (0x2308, 0x230B), (0x25A0, 0x25FF), (0x2713, 0x2718), (0x271D, 0x271D),
          (0x27C2, 0x27C2), (0x27E6, 0x27EF), (0x27F6, 0x27F9), (0x2A3F, 0x2A3F),
          # modifier letters (ᶜ complement, ᶠ in ∀ᶠ) and the n-ary operators ⨀ … ⨆ (⨆ supremum): chapters 32 and 35
          (0x1D2C, 0x1D6A), (0x1D9B, 0x1DBF), (0x2A00, 0x2A06)]
unicodes = [u for a, b in ranges for u in range(a, b + 1)]
opts = subset.Options()
opts.flavor = 'woff2'
opts.layout_features = ['kern', 'ccmp', 'mark', 'mkmk']
opts.name_IDs = ['*']
opts.name_legacy = True
opts.notdef_outline = True
opts.hinting = False
opts.desubroutinize = True
font = TTFont(SRC)
s = subset.Subsetter(opts)
s.populate(unicodes=unicodes)
s.subset(font)
FAMILY = 'Prove It Mono'
for rec in font['name'].names:
    nid = rec.nameID
    if nid in (1, 16): rec.string = FAMILY
    elif nid in (2, 17): rec.string = STYLE
    elif nid == 4: rec.string = f'{FAMILY} {STYLE}'
    elif nid == 6: rec.string = f'ProveItMono-{STYLE.replace(" ", "")}'
    elif nid == 3: rec.string = f'ProveItMono-{STYLE.replace(" ", "")}; subset of JuliaMono 0.63.2'
    elif nid in (5,): rec.string = str(rec.toUnicode()) + '; subset for indicogni.com/learn/prove-it'
font.flavor = 'woff2'
font.save(OUT)
print(OUT, len(font.getGlyphOrder()), 'glyphs')
