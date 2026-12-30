# Features

What the player can do, and how to tell that it still works. The check fails when a path listed here does not exist.

Copy this entry for each new feature:

    ## Name
    - **Reach it:** what the player does to get there
    - **Expected:** what the player sees and hears, including the edge cases
    - **Code:** the files that own it
    - **Verify:** the automated test, and the screenshot command with what it should show

## See the ground

- **Reach it:** launch the game.
- **Expected:** a meadow of light and dark diamonds, with a straight strip of water from the upper left to the lower right. Nothing moves yet. The ground looks the same at every window size: a bigger window shows more of it, and each sprite pixel is exactly 2 x 2 screen pixels.
- **Code:** `src/app/main.tscn`, `src/game/ground/ground.tscn`, `src/game/ground/ground_tiles.tres`
- **Verify:** `tests/app/main_test.gd`. `uv run tools/screenshot.py --at 0.5` shows the meadow and the water, without gaps between the diamonds.
