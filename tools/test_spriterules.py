import json
import tempfile
import unittest
from pathlib import Path

from PIL import Image
from spriterules import check


def rules(name: str, *pixels: tuple[int, int, int, int]) -> list[str]:
    with tempfile.TemporaryDirectory() as folder:
        root = Path(folder)
        (root / "art").mkdir()
        (root / "art/palette.json").write_text(json.dumps({"Wood": [[95, 63, 0], [139, 94, 0]]}), "utf-8")
        (root / name).parent.mkdir(parents=True)
        image = Image.new("RGBA", (len(pixels), 1))
        for x, pixel in enumerate(pixels):
            image.putpixel((x, 0), pixel)
        image.save(root / name)
        return [finding.rule for finding in check(root)]


class SpriteRulesTest(unittest.TestCase):
    def test_sprites_use_palette_tones_and_hard_edges(self) -> None:
        sprite = "assets/sprites/mill.png"
        self.assertEqual(rules(sprite, (95, 63, 0, 255), (139, 94, 0, 255), (0, 0, 0, 0)), [])
        self.assertEqual(rules(sprite, (96, 63, 0, 255)), ["palette"])
        self.assertEqual(rules(sprite, (95, 63, 0, 128)), ["soft-edge"])

    def test_shadows_are_flat(self) -> None:
        shadow = "assets/sprites/mill_shadow.png"
        self.assertEqual(rules(shadow, (0, 0, 0, 64), (0, 0, 0, 0)), [])
        self.assertEqual(rules(shadow, (0, 0, 0, 40)), ["shadow"])

    def test_ui_is_free(self) -> None:
        self.assertEqual(rules("assets/ui/button.png", (1, 2, 3, 40)), [])


if __name__ == "__main__":
    unittest.main()
