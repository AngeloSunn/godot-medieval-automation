# Medieval Automation

A 2D isometric automation game in Godot 4.7 (GDScript, Forward+). The heart of the game is moving items on rivers: the player uses natural streams or carves new channels, and flowing water also powers machines, for example a wheel that turns a cog that drives a mill. Placed machines do most of the work, with some workers alongside.

Read `docs/ART_STYLE.md` before making or changing anything the player sees.

## Commands

- Verify: `uv run tools/check.py` (format, lint, project and sprite rules, compile, tests; add `--fix` to format). **Run it before you finish, and fix what it reports.** Its messages say what to do instead.
- Look: `uv run tools/screenshot.py --at 0.5,2` runs the game and saves images to `.screenshots/` (`--scene res://...` for one scene, `--help` for the rest). **After any visual change, take a screenshot and look at it.**
- Draw: `uv run tools/render_sprite.py <name>` turns `art/<name>.blend` into a sprite.
- Play: open the project in the Godot editor and press F5. `.godot-version` has the exact version.

## Where things go

| Folder | Holds |
|---|---|
| `src/core/` | Game rules and state (water flow, items, machines), as plain data and logic without nodes |
| `src/game/` | The world on screen: ground, rivers, buildings, camera, player input |
| `src/ui/` | HUD and menus |
| `src/app/` | The main scene, startup, saving, and connecting `game/` to `ui/` |
| `tests/` | Mirrors `src/`: `src/core/<name>.gd` is tested by `tests/core/<name>_test.gd` |
| `art/` | Blender sources and the palette. The rendered sprites go to `assets/sprites/` |
| `assets/`, `addons/` | Art and audio, and third-party code |

A scene and its script sit next to each other, in a folder named after the thing.

## Decisions that need judgment

- Ask before adding game mechanics that were not requested.
- Decide the outcome in `core/`, then show it in `game/`. If a rule can only be tested by starting a scene, it is in the wrong layer.
- Values a designer would tune are `@export`s or `.tres` resources, not constants in code.
- Read `docs/FEATURES.md` before changing something the player sees. Update it in the same change.
- When a workaround seems necessary, fix the cause. A `# lint: allow` needs a reason that will still hold in a year.
- When you repeat a review comment, turn it into a rule in `tools/gdrules.py`, with a test in `tools/test_gdrules.py`.
- Shared test helpers and object factories go in `tests/support/`.
