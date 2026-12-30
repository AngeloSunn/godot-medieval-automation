# Art style

**Goal:** the pack style. Small low-poly models, turned into pixel sprites with two flat tones per material and light from straight above. It should look like one person made it by hand and had fun. Never over-polished.

This is a short version of the pack style guide in the `docs` folder of the separate `blender-mcp-testing` repository, which has the measurements and the scripts for animated characters. When this file leaves something open, do what these do, all in `results/` there:

- Terrain, rivers, waterfall, bridge: `2026-12-14_claude-opus-5-5_iso-terrain/sprites/iso_terrain_banner.png`
- Things that stand on the ground: `2026-12-12_claude-opus-5-5_iso-camp-props/sprites/pack_style/iso_scene_preview.png`
- Trees: `2026-12-12_claude-opus-5-5_iso-trees/sprites/pack_style/forest_scene.png`

## What makes it look hand-made

- **Three to five big features per object.** A mill reads because of its wheel, its roof and its sacks. If a detail does not read at sprite size, leave it out.
- **Slightly off.** Bent posts, planks of different lengths, stones of different sizes. No perfect symmetry on things that a hand would make, and no random noise either: every dent has a reason.
- **Chunky.** One pixel is 3 cm. Thinner parts break into dots, so beams, ropes and shafts are 6 cm or more.
- **Show how it works.** Water, wheel, cog and millstone are visible and connected, so the player can read a machine from its picture.
- **Places for the eye to rest.** Calm ground, few flowers. Machines and items stand out from it.
- **One joke per object is enough.**

## What gives generated art away, so avoid it

- Image, texture and 3D generators. They are denied in the Claude Code project settings.
- Detail spread evenly over everything, and props at different levels of detail.
- Gradients, glow, gloss, outlines, soft edges, and purple-and-teal lighting.
- Pixels of different sizes next to each other.
- Shapes that repeat exactly: planks in one colour, stones in even rows, one tree copied ten times.
- Generic names, signs and descriptions. Angelo reviews every text the player reads.

Angelo looks at every sprite before it counts as done.

## Technical rules

| | |
|---|---|
| Scale | 34 px per metre for everything. A bigger thing is a bigger model, never a scaled sprite |
| Ground tile | 1 m x 1 m = 48 x 32 px |
| Camera | orthographic, 43 degrees down, turned 45 degrees |
| Colours | `art/palette.json`: one shade and one lit tone per material |
| Light | straight from above: a pixel is lit when it faces up and nothing is above it |
| Shadow | its own `_shadow.png`, flat black, alpha 64. Draw it below everything that stands |

- **New colours** go into the palette, not into one sprite. Dark and saturated, with blue at 0 in greens, browns and oranges. Lit is shade x 1.5 per channel, and x 1.25 for bone and white. No pure white.
- **About 15 to 25 % of the main material is lit.** `tools/render_sprite.py` prints the share. Flat roofs and planks may have more.
- **Moving parts are rendered frames.** A turning wheel is a row of sprites, not a rotated one. Pixels that do not move keep their colour from frame to frame.
- `assets/tiles/ground_placeholder.png` is a stand-in: three flat diamonds in the right size and colours.

## Making a sprite

1. Start Blender: `uv run tools/start_blender.py`. The MCP server is set up in the project.
2. Build at real size in small steps, and look at the result between steps. The front faces -Y, the thing stands on z = 0, and its origin is the bottom centre. Name each material after an entry in the palette.
3. Save the model as `art/<name>.blend`.
4. `uv run tools/render_sprite.py <name>` writes the sprite and its shadow to `assets/sprites/`. Look at the preview it prints. `--views 4` renders a machine that can be turned, `--frames 1,5,9` an animation, and `--help` lists the rest.
5. Look at it in the game with the screenshot tool, next to other sprites. The preview is not proof that it fits.
