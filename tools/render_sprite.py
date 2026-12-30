"""Turn a Blender model into pack-style sprites: uv run tools/render_sprite.py <name> [--views 1|4|8] [--frames 1,5,9]

Reads art/<name>.blend. Writes assets/sprites/<name>.png and <name>_shadow.png, with one row per view and one column per
frame, and an enlarged preview to .screenshots/sprites/<name>.png. The style is in docs/ART_STYLE.md.
"""

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIT = 0.62
# The front of the model (-Y) points to the lower left with one view. With more, the rows start at the right and go clockwise.
YAWS = {1: [-45], 4: [45, -45, -135, -225], 8: [90 - 45 * row for row in range(8)]}
PREVIEW_GROUND = (122, 142, 84, 255)
PREVIEW_ZOOM = 4


def find_blender() -> str:
    exe = os.environ.get("BLENDER_EXE")
    if exe and Path(exe).is_file():
        return exe
    installs = [*Path("C:/Program Files/Blender Foundation").glob("Blender */blender.exe"),
                *Path("/Applications").glob("Blender*.app/Contents/MacOS/Blender")]

    def version(path: Path) -> tuple[int, ...]:
        match = re.search(r"Blender (\d+)\.(\d+)", str(path))
        return tuple(map(int, match.groups())) if match else (0, 0)

    found = str(max(installs, key=version)) if installs else shutil.which("blender")
    return found or sys.exit("Blender not found: set BLENDER_EXE.")


def sample(source: Path, options: dict) -> dict:
    import numpy as np

    with tempfile.TemporaryDirectory() as folder:
        out = Path(folder) / "samples.npz"
        command = [find_blender(), "-b", "--factory-startup", str(source), "--python-exit-code", "1",
                   "--python", str(ROOT / "tools/blender/sample_sprite.py"), "--", json.dumps(options | {"out": str(out)})]
        result = subprocess.run(command, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=600)
        if result.returncode != 0 or not out.exists():
            sys.exit(f"{(result.stdout + result.stderr)[-3000:]}\nSampling {source.name} failed.")
        with np.load(out) as data:
            return {key: data[key] for key in data.files}


def two_tones(samples: dict, palette: dict):
    """Returns the sprites and which of their pixels are lit. Single stray pixels take the tone around them."""
    import numpy as np

    material = samples["material"]
    lit = (samples["up"] > LIT) & ~samples["covered"]
    around = [(dy, dx) for dy in (-1, 0, 1) for dx in (-1, 0, 1) if dy or dx]
    for _ in range(2):
        total, same = np.zeros(lit.shape, int), np.zeros(lit.shape, int)
        for step in around:
            is_same_material = np.roll(material, step, (2, 3)) == material
            total += is_same_material
            same += is_same_material & (np.roll(lit, step, (2, 3)) == lit)
        lit = np.where((same <= 1) & (total >= 4), ~lit, lit)
    sprites = np.zeros((*lit.shape, 4), np.uint8)
    for index, name in enumerate(samples["names"]):
        for tone in (0, 1):
            sprites[(material == index) & (lit == bool(tone))] = (*palette[str(name)][tone], 255)
    return sprites, lit


def main() -> int:
    parser = argparse.ArgumentParser(description="Turn a Blender model into pack-style sprites.")
    parser.add_argument("name", help="file name in art/, without .blend")
    parser.add_argument("--views", type=int, choices=sorted(YAWS), default=1,
                        help="1: front to the lower left. 4: SE SW NW NE. 8: E SE S SW W NW N NE")
    parser.add_argument("--frames", default="1", help="Blender frames to sample, e.g. 1,5,9")
    parser.add_argument("--cell", default="192x192", help="size of one sprite in pixels")
    parser.add_argument("--pivot", default="96,120", help="pixel of the model's origin inside the cell")
    options = parser.parse_args()
    source = ROOT / "art" / f"{options.name}.blend"
    if not source.is_file():
        sys.exit(f"{source} does not exist. Save the model there first.")

    import numpy as np
    from PIL import Image

    width, height = map(int, options.cell.split("x"))
    pivot = list(map(int, options.pivot.split(",")))
    samples = sample(source, {"cell": [width, height], "pivot": pivot, "yaws": YAWS[options.views],
                              "frames": list(map(int, options.frames.split(",")))})
    palette = json.loads((ROOT / "art/palette.json").read_text("utf-8"))
    if unknown := [str(name) for name in samples["names"] if str(name) not in palette]:
        sys.exit(f"Materials without tones: {', '.join(unknown)}. Rename them to a material in art/palette.json, or add a pair there.")
    sprites, lit = two_tones(samples, palette)
    shadows = np.zeros_like(sprites)
    shadows[samples["shadow"]] = (0, 0, 0, 64)

    used = (sprites[..., 3] > 0) | samples["shadow"]
    if used[:, :, [0, -1]].any() or used[:, :, :, [0, -1]].any():
        sys.exit("The model or its shadow is cut off at the edge. Use a larger --cell and move the --pivot. Never shrink the model.")

    def sheet(cells):
        return Image.fromarray(np.concatenate([np.concatenate(list(row), 1) for row in cells], 0))

    folder, previews = ROOT / "assets/sprites", ROOT / ".screenshots/sprites"
    folder.mkdir(parents=True, exist_ok=True)
    previews.mkdir(parents=True, exist_ok=True)
    body, shadow = sheet(sprites), sheet(shadows)
    body.save(folder / f"{options.name}.png")
    shadow.save(folder / f"{options.name}_shadow.png")
    preview = Image.new("RGBA", body.size, PREVIEW_GROUND)
    preview.alpha_composite(shadow)
    preview.alpha_composite(body)
    preview.resize((body.width * PREVIEW_ZOOM, body.height * PREVIEW_ZOOM), Image.NEAREST).save(previews / f"{options.name}.png")

    solid = sprites[..., 3] > 0
    for index, name in enumerate(samples["names"]):
        share = lit[solid & (samples["material"] == index)]
        print(f"{name:12} {share.size:6} px, {100 * share.mean() if share.size else 0:3.0f} % lit")
    print(f"sprite   assets/sprites/{options.name}.png, {body.width} x {body.height} px")
    print(f"offset   {width // 2 - pivot[0]}, {height // 2 - pivot[1]} (for a centred Sprite2D, so that its position is the model's origin)")
    print(f"preview  {(previews / f'{options.name}.png').as_posix()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
