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
| Cell | 1 m x 1 m = 48 x 32 px |
| Camera | orthographic, 43 degrees down, turned 45 degrees |
| Colours | `art/palette.json`: one shade and one lit tone per material |
| Light | straight from above: a pixel is lit when it faces up and nothing is above it |
| Shadow | its own `_shadow.png`, flat black, alpha 64. Draw it below everything that stands: `z_index = -1` on the shadow |

- **New colours** go into the palette, not into one sprite. Dark and saturated, with blue at 0 in greens, browns and oranges. Lit is shade x 1.5 per channel, and x 1.25 for bone and white. No pure white.
- **About 15 to 25 % of the main material is lit.** `tools/render_sprite.py` prints the share. Flat roofs and planks may have more.
- **Moving parts are rendered frames.** A turning wheel is a row of sprites, not a rotated one. Pixels that do not move keep their colour from frame to frame. Everything on the map changes its picture on the same beat, 12 times per second, so a movement that takes a second has 12 frames, or 6 that stay for two beats.
- **The meadow** has no tiles. `src/game/ground/meadow.gdshader` gives each pixel one flat colour of the palette. A patch of another colour has a reason: water, a wood, a building or a trail.
- **Items** are 0.5 m long and narrower than low water, or 0.3 m wide if they are round. An item is the same model at the same size wherever it shows: `art/log.blend`, `art/plank.blend`, `art/sheaf.blend` and `art/flour_barrel.blend`.
- **River tiles** are models too, one top-level object per tile, rendered with `--tiles`. What they leave to the ground below has the material `Holdout`. Their edges are only uneven inside the tile, so that neighbours meet. To change the rivers, edit `tools/blender/build_river_tiles.py` and run the two commands at its top.
- **People** are 1.7 m tall with big heads, hands and boots, and have eight views. A tool leads with its edge. What they hold never vanishes: it leaves the hands in the same frame in which it appears in the water, on the slide or in the machine. A machine keeps the near end of its floor free for the person who works there.
- **What a person or an item passes stays visible.** A tall building has its open side at +x in the model, and `--mirror` keeps that side at the near end in all four views.
- **Flat things that people walk on**, such as the soil of a field, are drawn below all shadows: `z_index = -2`. Plants that people wade through are cut into a half behind them and a half in front.
- **Trees** come from the pack. `tools/blender/build_trees.py` cuts them into a stump and a part that falls.
- **Water** has four levels. It gets lighter and narrower as it falls, and shows more of the bank.

## Interface

- Its pixels are as big as those of the world: the layer is enlarged by 2, and everything in it is drawn at 1.
- Dark wood panels with iron nails, in colours of the palette. They are in `assets/ui/` and `src/ui/theme.tres`.
- The font is Public Pixel by GGBotNet (CC0), at size 8 or a multiple of it.
- Pictures and numbers before words. Buttons show their key.

## Making a sprite

1. Start Blender: `uv run tools/start_blender.py`. The MCP server is set up in the project.
2. Build at real size in small steps, and look at the result between steps. The front faces -Y, the thing stands on z = 0, and its origin is the bottom centre. Name each material after an entry in the palette.
3. Save the model as `art/<name>.blend`.
4. `uv run tools/render_sprite.py <name>` writes the sprite and its shadow to `assets/sprites/`. Look at the preview it prints. `--views 4` renders a machine that can be turned, `--frames 1,5,9` an animation, `--tiles` ground tiles, `--below 0.24` keeps what hangs that many metres below the ground, such as a wheel in the water, and `--help` lists the rest.
5. Look at it in the game with the screenshot tool, next to other sprites. The preview is not proof that it fits.
