"""Pack-style rules for finished sprites: every PNG in assets/, except assets/ui/. The style is in docs/ART_STYLE.md."""

import json
from pathlib import Path

import numpy as np
from gdrules import Finding
from PIL import Image

SHADOW = (0, 0, 0, 64)


def palette_colours(root: Path) -> set[tuple[int, int, int]]:
    palette = json.loads((root / "art/palette.json").read_text("utf-8"))
    return {tuple(tone) for tones in palette.values() for tone in tones}


def _check_sprite(path: str, image: Image.Image, colours: set[tuple[int, int, int]]) -> list[Finding]:
    # why: comparing each pixel as one number is about 100 times faster than np.unique(..., axis=0)
    distinct = np.unique(np.asarray(image.convert("RGBA")).copy().view(np.uint32))
    pixels = [tuple(map(int, pixel)) for pixel in distinct.view(np.uint8).reshape(-1, 4)]
    visible = [pixel for pixel in pixels if pixel[3] > 0]
    if path.endswith("_shadow.png"):
        if any(pixel != SHADOW for pixel in visible):
            return [Finding(path, 1, "shadow", "A shadow is flat black with alpha 64. Render it with tools/render_sprite.py.")]
        return []
    found = []
    if any(pixel[3] != 255 for pixel in visible):
        found.append(Finding(path, 1, "soft-edge", "Every pixel is solid or empty. Do not resize, blur or smooth a sprite: "
                             "render it again with tools/render_sprite.py. Shadows go in their own _shadow.png."))
    strays = sorted({pixel[:3] for pixel in visible} - colours)
    if strays:
        found.append(Finding(path, 1, "palette", f"{len(strays)} colours are not in art/palette.json, for example {strays[0]}. "
                             "Use a tone from there, or add a shade and lit pair as docs/ART_STYLE.md describes."))
    return found


def check(root: Path) -> list[Finding]:
    colours = palette_colours(root)
    found = []
    for file in sorted((root / "assets").rglob("*.png")):
        path = file.relative_to(root).as_posix()
        if not path.startswith("assets/ui/"):
            with Image.open(file) as image:
                found += _check_sprite(path, image, colours)
    return found
