#!/usr/bin/env python3
"""Post-process generated Sword & Fairy portraits into 320x400 WebP assets and QA sheets."""

from __future__ import annotations

import math
import sys
from pathlib import Path
from PIL import Image, ImageDraw

LACQUER = (26, 14, 12)  # #1a0e0c matching Look.INK


def _crop_to_aspect(im: Image.Image, target_w: int, target_h: int) -> Image.Image:
    w, h = im.size
    target_ratio = target_w / target_h
    src_ratio = w / h
    if abs(src_ratio - target_ratio) < 1e-4:
        return im
    if src_ratio < target_ratio:
        # Source is taller (e.g. 3:4 -> 4:5): bias toward top 15% to preserve crown headroom
        new_h = int(round(w / target_ratio))
        slack = max(0, h - new_h)
        top = int(round(slack * 0.15))
        return im.crop((0, top, w, top + new_h))
    # Source is wider: center-crop horizontally
    new_w = int(round(h * target_ratio))
    left = max(0, (w - new_w) // 2)
    return im.crop((left, 0, left + new_w, h))


def _apply_lacquer_vignette(im: Image.Image) -> Image.Image:
    w, h = im.size
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = overlay.load()
    cx, cy = w * 0.5, h * 0.42
    for y in range(h):
        ny = (y - cy) / (h * 0.58)
        bottom_t = max(0.0, (y / h - 0.80) / 0.20)
        for x in range(w):
            nx = (x - cx) / (w * 0.56)
            r = math.hypot(nx, ny)
            edge_t = max(0.0, (r - 0.82) / 0.55)
            alpha = min(0.55, edge_t * edge_t * 0.42 + bottom_t * bottom_t * 0.32)
            if alpha > 0.004:
                px[x, y] = (LACQUER[0], LACQUER[1], LACQUER[2], int(round(alpha * 255)))
    return Image.alpha_composite(im.convert("RGBA"), overlay).convert("RGB")


def process_portrait(
    src: Path,
    dst: Path,
    size: tuple[int, int] = (320, 400),
    quality: int = 88,
) -> tuple[int, int]:
    src = Path(src)
    dst = Path(dst)
    dst.parent.mkdir(parents=True, exist_ok=True)
    with Image.open(src) as raw:
        im = raw.convert("RGB")
        im = _crop_to_aspect(im, size[0], size[1])
        im = im.resize(size, Image.Resampling.LANCZOS)
        im = _apply_lacquer_vignette(im)
        im.save(dst, "WEBP", quality=quality, method=6)
    return size


def make_contact_sheet(
    paths: list[Path],
    out: Path,
    cols: int = 8,
    thumb: tuple[int, int] = (160, 200),
) -> Path:
    out = Path(out)
    out.parent.mkdir(parents=True, exist_ok=True)
    if not paths:
        raise ValueError("paths must not be empty")
    rows = math.ceil(len(paths) / cols)
    sheet = Image.new("RGB", (cols * thumb[0], rows * thumb[1]), LACQUER)
    draw = ImageDraw.Draw(sheet)
    for idx, p in enumerate(paths):
        p = Path(p)
        col = idx % cols
        row = idx // cols
        x0, y0 = col * thumb[0], row * thumb[1]
        with Image.open(p) as im:
            tile = im.convert("RGB").resize(thumb, Image.Resampling.LANCZOS)
        sheet.paste(tile, (x0, y0))
        label = p.stem
        draw.rectangle([x0 + 2, y0 + thumb[1] - 16, x0 + 8 + len(label) * 6, y0 + thumb[1] - 2], fill=(20, 12, 10))
        draw.text((x0 + 5, y0 + thumb[1] - 14), label, fill=(248, 235, 203))
    sheet.save(out, "PNG")
    return out


def split_grid_2x2(
    src: Path,
    dsts: list[Path],
    size: tuple[int, int] = (320, 400),
    quality: int = 88,
    inset: float = 0.025,
) -> list[Path]:
    src = Path(src)
    if len(dsts) != 4:
        raise ValueError("split_grid_2x2 expects exactly 4 destination paths")
    written: list[Path] = []
    with Image.open(src) as raw:
        rgb = raw.convert("RGB")
        w, h = rgb.size
        hw, hh = w // 2, h // 2
        gx, gy = int(round(hw * inset)), int(round(hh * inset))
        boxes = [
            (gx, gy, hw - gx, hh - gy),
            (hw + gx, gy, w - gx, hh - gy),
            (gx, hh + gy, hw - gx, h - gy),
            (hw + gx, hh + gy, w - gx, h - gy),
        ]
        for box, dst in zip(boxes, dsts):
            dst = Path(dst)
            dst.parent.mkdir(parents=True, exist_ok=True)
            cell = rgb.crop(box)
            cell = _crop_to_aspect(cell, size[0], size[1])
            cell = cell.resize(size, Image.Resampling.LANCZOS)
            cell = _apply_lacquer_vignette(cell)
            cell.save(dst, "WEBP", quality=quality, method=6)
            written.append(dst)
    return written


def main(argv: list[str]) -> int:
    if len(argv) < 4:
        print("Usage: process_portraits.py process <src> <dst> | split2x2 <src> <d0> <d1> <d2> <d3> | sheet <out> <dir_or_files...>", file=sys.stderr)
        return 2
    cmd = argv[1]
    if cmd == "process":
        w, h = process_portrait(Path(argv[2]), Path(argv[3]))
        print(f"OK {argv[3]} ({w}x{h})")
        return 0
    if cmd == "split2x2":
        if len(argv) != 7:
            print("Usage: process_portraits.py split2x2 <src> <d0> <d1> <d2> <d3>", file=sys.stderr)
            return 2
        written = split_grid_2x2(Path(argv[2]), [Path(p) for p in argv[3:7]])
        print("OK " + ", ".join(str(p) for p in written))
        return 0
    if cmd == "sheet":
        out = Path(argv[2])
        inputs: list[Path] = []
        for arg in argv[3:]:
            p = Path(arg)
            if p.is_dir():
                inputs.extend(sorted(p.glob("*.webp")))
            else:
                inputs.append(p)
        make_contact_sheet(inputs, out)
        print(f"OK {out} ({len(inputs)} portraits)")
        return 0
    print(f"Unknown command: {cmd}", file=sys.stderr)
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
