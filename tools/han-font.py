"""Cuts Noto Serif SC down to the Chinese characters the game uses.
Usage: python3 tools/han-font.py path/to/noto-serif-sc-chinese-simplified-700-normal.woff2
The full font is in the npm package @fontsource/noto-serif-sc. Needs fonttools and brotli."""
import pathlib, sys
from fontTools import subset

root = pathlib.Path(__file__).parent.parent
used = {c for d in ("sim", "ui") for f in (root / d).glob("*.gd") for c in f.read_text() if "\u4e00" <= c <= "\u9fff"}
subset.main([sys.argv[1], "--text=" + "".join(sorted(used)), "--flavor=woff2", f"--output-file={root}/fonts/noto-serif-sc-tiers.woff2"])
print(len(used), "characters")
