"""The one verify command: uv run tools/check.py [--fix]

Runs format, lint, project rules, sprite rules, import, compile and tests. --fix formats the files first.
Steps that do not depend on each other run at the same time. The tests run after them, on their own.
"""

import os
import re
import shutil
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import gdrules
import spriterules

ROOT = Path(__file__).resolve().parent.parent
VERSION = (ROOT / ".godot-version").read_text().strip()
GODOT_TIMEOUT_S = 180
ENGINE_PROBLEM = re.compile(r"^\s*(?:SCRIPT ERROR|USER ERROR|USER WARNING|ERROR|WARNING):", re.M)


def run(*command: str) -> tuple[bool, str]:
    try:
        result = subprocess.run(command, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                stdin=subprocess.DEVNULL, timeout=GODOT_TIMEOUT_S)
    except subprocess.TimeoutExpired as error:
        return False, (error.stdout or b"").decode("utf-8", "replace") + f"\nTimed out after {GODOT_TIMEOUT_S} s."
    return result.returncode == 0, result.stdout.decode("utf-8", "replace")


def find_godot() -> str:
    candidates = [os.environ.get("GODOT"), shutil.which("godot"), shutil.which("godot4"),
                  "/Applications/Godot.app/Contents/MacOS/Godot",
                  rf"C:\Program Files\Godot\Godot_v{VERSION}-stable_win64_console.exe"]
    for candidate in candidates:
        if candidate and Path(candidate).is_file() and run(candidate, "--version")[1].startswith(f"{VERSION}.stable"):
            return candidate
    sys.exit(f"Godot {VERSION} not found. Install it and set GODOT to the full path of its console executable.")


def rules(module) -> tuple[bool, str]:
    findings = module.check(ROOT)
    return not findings, "\n".join(map(str, findings))


def tests(godot: str) -> tuple[bool, str]:
    ok, output = run(godot, "--headless", "--fixed-fps", "60", "--path", ".", "res://tests/support/runner.tscn")
    return ok and not ENGINE_PROBLEM.search(output), output


def timed(step) -> tuple[bool, str, float]:
    start = time.monotonic()
    ok, output = step()
    return ok, output, time.monotonic() - start


def main() -> int:
    godot = find_godot()
    scripts = [str(path.relative_to(ROOT)) for top in ("src", "tests", "tools")
               for path in sorted((ROOT / top).rglob("*.gd"))]
    if "--fix" in sys.argv[1:]:
        print(run("gdformat", *scripts)[1].strip())
    steps = {
        "format": lambda: run("gdformat", "--check", *scripts),
        "gdlint": lambda: run("gdlint", *scripts),
        "project rules": lambda: rules(gdrules),
        "sprite rules": lambda: rules(spriterules),
        "rule tests": lambda: run(sys.executable, "-m", "unittest", "discover", "-s", "tools"),
        "import": lambda: run(godot, "--headless", "--path", ".", "--import"),
        "compile + tests": lambda: tests(godot),
    }
    failed = []
    pool = ThreadPoolExecutor(len(steps))
    # The tests need the finished import, so they wait for the steps before them.
    running = {name: pool.submit(timed, step) for name, step in list(steps.items())[:-1]}
    for name, step in steps.items():
        ok, output, seconds = running[name].result() if name in running else timed(step)
        print(f"{'ok  ' if ok else 'FAIL'} {name} ({seconds:.1f} s)", flush=True)
        if not ok:
            failed.append(name)
            print(output.strip(), flush=True)
    if "format" in failed:
        print("To format the files, run: uv run tools/check.py --fix")
    print(f"FAILED: {', '.join(failed)}" if failed else "All checks passed.")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
