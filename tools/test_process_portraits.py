import sys
import tempfile
import unittest
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from process_portraits import make_contact_sheet, process_portrait


class TestProcessPortraits(unittest.TestCase):
    def test_process_portrait_crops_to_320x400_webp(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            src = tmp_path / "raw.png"
            dst = tmp_path / "p00.webp"
            Image.new("RGB", (768, 1024), (200, 160, 120)).save(src)
            w, h = process_portrait(src, dst)
            self.assertEqual((w, h), (320, 400))
            self.assertTrue(dst.exists())
            with Image.open(dst) as im:
                self.assertEqual(im.size, (320, 400))
                self.assertEqual(im.format, "WEBP")
                corner = im.getpixel((2, 397))
                center = im.getpixel((160, 180))
                self.assertLess(sum(corner[:3]), sum(center[:3]))

    def test_make_contact_sheet_grids_images(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            imgs = []
            for i in range(5):
                p = tmp_path / f"p{i:02d}.webp"
                Image.new("RGB", (320, 400), (40 * i, 80, 120)).save(p, "WEBP")
                imgs.append(p)
            out = tmp_path / "sheet.png"
            make_contact_sheet(imgs, out, cols=3, thumb=(160, 200))
            self.assertTrue(out.exists())
            with Image.open(out) as sheet:
                self.assertEqual(sheet.size, (160 * 3, 200 * 2))


if __name__ == "__main__":
    unittest.main()
