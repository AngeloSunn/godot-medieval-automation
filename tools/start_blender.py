"""Open Blender (GUI) with the MCP for Blender add-on and wait until its server listens.

    uv run tools/start_blender.py            # start if needed, wait up to 90 s
    uv run tools/start_blender.py --status   # only report whether the server is reachable

The add-on auto-starts its socket server when Blender loads (Scene "Auto-Start Server",
default on). `--addons blender_mcp` makes sure the add-on is enabled for this session even
if it isn't enabled in the saved preferences. Blender keeps running after this script exits;
its console output goes to .blender_session.log in the repo root.
"""

from __future__ import annotations

import os
import socket
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from render_sprite import ROOT, find_blender  # noqa: E402

HOST = os.environ.get("BLENDER_HOST", "127.0.0.1")
PORT = int(os.environ.get("BLENDER_PORT", "9876"))
TIMEOUT_S = 90


def listening() -> bool:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.settimeout(0.3)
        return s.connect_ex((HOST, PORT)) == 0


def main():
    if listening():
        print(f"Blender MCP server already listening on {HOST}:{PORT}")
        return
    if "--status" in sys.argv:
        raise SystemExit(f"Blender MCP server NOT reachable on {HOST}:{PORT}")

    blender = find_blender()
    log_path = os.path.join(ROOT, ".blender_session.log")
    log = open(log_path, "w", encoding="utf-8", errors="replace")
    flags = 0
    if os.name == "nt":
        flags = subprocess.DETACHED_PROCESS | subprocess.CREATE_NEW_PROCESS_GROUP
    proc = subprocess.Popen(
        [blender, "--addons", "blender_mcp"],
        stdout=log, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL,
        cwd=ROOT, creationflags=flags, close_fds=True,
    )
    print(f"Started {blender} (pid {proc.pid}), waiting for {HOST}:{PORT} …")

    deadline = time.time() + TIMEOUT_S
    while time.time() < deadline:
        if listening():
            print(f"Blender MCP server listening on {HOST}:{PORT}")
            return
        if proc.poll() is not None:
            raise SystemExit(f"Blender exited early (code {proc.returncode}); see {log_path}")
        time.sleep(1)
    raise SystemExit(f"Timed out after {TIMEOUT_S} s; Blender is running but the server is not "
                     f"listening. Check the 'MCP for Blender' tab (N panel) and {log_path}")


if __name__ == "__main__":
    main()
