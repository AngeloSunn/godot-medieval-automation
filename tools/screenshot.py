"""Save screenshots of the running game: uv run tools/screenshot.py [--scene PATH] [--at 0.5,2] [--size 1920x1080]

Opens a real window for a moment, because headless Godot renders nothing. Prints the path of each image.
"""

import argparse
import re
import sys

from check import ENGINE_PROBLEM, ROOT, find_godot, run

FOLDER = ROOT / ".screenshots"


def matching(pattern: str):
    def parse(text: str) -> str:
        if not re.fullmatch(pattern, text):
            raise argparse.ArgumentTypeError(f"unexpected value {text!r}")
        return text

    return parse


def main() -> int:
    parser = argparse.ArgumentParser(description="Save screenshots of the running game.")
    parser.add_argument("--scene", default="", help="res:// path of the scene to run (default: the main scene)")
    parser.add_argument("--at", default="1", type=matching(r"\d+(\.\d+)?(,\d+(\.\d+)?)*"),
                        help="seconds after the scene starts, in rising order, e.g. 0.5,2")
    parser.add_argument("--size", default="1920x1080", type=matching(r"[1-9]\d*x[1-9]\d*"), help="window size")
    parser.add_argument("--name", default="shot", type=matching(r"[\w-]+"), help="start of the file names")
    options = parser.parse_args()

    godot = find_godot()
    imported, output = run(godot, "--headless", "--path", ".", "--import")
    if not imported:
        print(output)
        return 1
    FOLDER.mkdir(exist_ok=True)
    out = (FOLDER / options.name).as_posix()
    ok, output = run(godot, "--path", ".", "-s", "tools/screenshot.gd", "--",
                     f"scene={options.scene}", f"at={options.at}", f"size={options.size}", f"out={out}")
    print(output.strip())
    if ENGINE_PROBLEM.search(output):
        print("FAILED: the engine reported a problem, see above.")
        return 1
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
