# Features

What the player can do, and how to tell that it still works. The check fails when a path listed here does not exist.

Copy this entry for each new feature:

    ## Name
    - **Reach it:** what the player does to get there
    - **Expected:** what the player sees and hears, including the edge cases
    - **Code:** the files that own it
    - **Verify:** the automated test, and the screenshot command with what it should show

`src/app/showcase/showcase.tscn` is a whole settlement at work, to show the game to others:
`uv run tools/screenshot.py --scene res://src/app/showcase/showcase.tscn --at 1,20`

The times of all screenshots are game time. Every movement changes its picture 12 times per second, see `src/game/beat.gd`: water, items, people and machines together.

`tests/lineup/water_levels.tscn` is the game with ready-made channels:
`uv run tools/screenshot.py --scene res://tests/lineup/water_levels.tscn --at 0.5,1`

`tests/lineup/floating_logs.tscn` is the game after logs have drifted for 40 seconds:
`uv run tools/screenshot.py --scene res://tests/lineup/floating_logs.tscn --at 0.3,1.3`

`tests/lineup/sawmills.tscn` is the game with five sawmills after 45 seconds of work, and a sixth in the hand, with the grid around it:
`uv run tools/screenshot.py --scene res://tests/lineup/sawmills.tscn --at 0.3,0.6`

`tests/lineup/woodcutters.tscn` is the game after four woodcutters and two sawmills have worked for 48 seconds:
`uv run tools/screenshot.py --scene res://tests/lineup/woodcutters.tscn --at 0.3,0.6`

`tests/lineup/storehouses.tscn` is the game after two woodcutters, a sawmill and four storehouses have worked for 70 seconds:
`uv run tools/screenshot.py --scene res://tests/lineup/storehouses.tscn --at 0.3`

`tests/lineup/mills.tscn` is the game after four grain fields, three mills and two storehouses have worked for 75 seconds:
`uv run tools/screenshot.py --scene res://tests/lineup/mills.tscn --at 0.3,0.6`

## Show a settlement at work

- **Reach it:** run `src/app/showcase/showcase.tscn`, in the editor with F6.
- **Expected:** a settlement after about three minutes of work, on a map of its own. Each trade has its own place with open meadow around it. The first view shows a hamlet with a hut, a sawmill and a storehouse at the upper left, a sawmill with a storehouse at the upper right, two fields at the lower left and a mill with a storehouse at the lower right. The camp of two woodcutters is above the first view, a second mill with a storehouse to the lower right of it. The hamlet lives from a channel, which runs dry behind it. It can be played on like any other map. After some minutes the storehouses are full, and goods drift past or pile up in the channel.
- **Code:** `src/app/showcase/showcase.gd` has the places of the buildings and channels, `src/app/showcase/showcase.tscn` the rivers and trees. `World.let_pass` lets the time before the start go by.
- **Verify:** `tests/app/showcase/showcase_test.gd`

## See the map

- **Reach it:** launch the game.
- **Expected:** a meadow in large, soft patches of three greens, with grass, flowers and stones in loose groups, two rivers and several woods of pines and oaks. The big one has two bends and passes the middle, the small one is at the lower left. Light strokes drift downstream. The grass is lusher along water and darker below trees, and the earth is bare around buildings. Trails wear in where woodcutters and farmers walk, and grow over when nobody uses them. No cells can be seen. The ground looks the same at every window size: a bigger window shows more of it, and each sprite pixel is exactly 2 x 2 screen pixels.
- **Code:** `src/app/main.tscn`, `src/game/world/world.tscn` with the course and strength of each river, `src/game/ground/ground.gd` with `src/game/ground/meadow.gdshader`, `src/game/ground/land_map.gd` and `src/game/ground/meadow_details.gd`, `src/game/water/water_layer.gd`, `src/game/water/flow_lines.gd`. `src/core/trails.gd` decides where the ground is worn, `src/core/trail_settings.tres` how fast. The grass, flowers and stones come from `tools/blender/build_meadow_details.py`, which has the commands at its top.
- **Verify:** `tests/app/main_test.gd`, `tests/core/trails_test.gd`. `uv run tools/screenshot.py --at 0.5` shows both rivers. The showcase shows bare earth and trails.

## Dig and close channels

- **Reach it:** hold the left mouse button and drag to dig. Hold the right one and drag to close channels again.
- **Expected:** a white outline marks the cell under the mouse. While digging, closing, or holding a building, a faint grid shows the cells around it and fades out after five of them. A fast drag leaves no gaps. Channels have a rim of raw earth, rivers have one of grass. Rivers cannot be closed. Grown trees stop a channel. Digging through a stump or a young tree clears it for good. Nothing can be dug below a building, and closing over a building tears it down.
- **Code:** `src/game/world/world.gd`, `src/game/ground/build_grid.gd`, `src/core/grid_line.gd`, the actions `dig` and `fill_in` in `project.godot`
- **Verify:** `tests/game/world/world_test.gd`, `tests/core/grid_line_test.gd`

## Read the water level

- **Reach it:** dig a channel from a river, and make it longer or add branches.
- **Expected:** water stands high, in the middle or low in its bed, or the bed is dry with pebbles. From one level to the next the surface slopes over the length of a cell, without a step, and at a dry bed the water thins out over the ground. Less water is also lighter, and has fewer and slower strokes. A channel takes 30 % of the water of its river, loses 1 unit per cell, and shares the rest evenly at each fork, so long and branched channels run dry at their ends. The river has less water after each channel, and can run dry too. A channel between two rivers is fed by the greater one. One that rejoins its river brings its water back. At a dead end the water just stops.
- **Code:** `src/core/water_map.gd` decides, `src/core/water_settings.tres` has the amounts to tune, `src/core/river_course.gd` describes a river. `src/game/water/water_layer.gdshader` draws the slopes: the sheet has ten heights of the water, and each pixel picks one. The pictures come from `tools/blender/build_river_tiles.py`, `art/river_tiles.blend` and `assets/tiles/river_tiles.png`.
- **Verify:** `tests/core/water_map_test.gd`, `tests/game/water/water_layer_test.gd`. The lineup shows a long channel at the top right that falls from high to low, a comb of branches at the right whose last ones are dry, a bypass in the middle, and a channel into the small river at the left.

## Let items drift

- **Reach it:** build a woodcutter's hut, which lets logs slide into the water.
- **Expected:** an item is as big in the water as in the hands, on the slide, in the machine and on the crane. None is longer than the river is wide. Water sprays up where an item falls in, and a little where one is pulled out. The log drifts as fast as the strokes around it, turns with the bends, and lies lower in lower water. Two logs fit into a cell, and they never overlap. Where the water ends they pile up, and a full channel blocks those behind. At a fork logs take turns between the ways, and skip a full one, so a blocked branch does not stop the river. Where two streams meet, they take turns too. At the mouth of a river logs leave the map. In a dry bed they lie still until the water returns. Closing a channel buries what lies in it, which also clears a jam. When a flow turns around, the logs turn back with it.
- **Code:** `src/core/floating_items.gd` decides, `src/core/flow_path.gd` is the way through a cell, `src/core/water_settings.tres` has the speeds, `src/game/items/item_layer.gd` and `src/game/water/splash_layer.gd` show it. The splash comes from `art/splash.blend` with `uv run tools/render_sprite.py splash --frames 1,2,3,4,5,6,7,8,9,10,11,12 --cell 80x80 --pivot 40,52 --no-shadow`, six frames for a great one and six for a small one. The log comes from `art/log.blend` with `uv run tools/render_sprite.py log --views 8 --cell 48x48 --pivot 24,26 --no-shadow`.
- **Verify:** `tests/core/floating_items_test.gd`, `tests/core/flow_path_test.gd`, `tests/game/items/item_layer_test.gd`, `tests/game/water/splash_layer_test.gd`, `tests/game/world/world_test.gd`. The lineup shows logs on the way in the big river and at the top right, and four logs in a row at the dead end left of the middle.

## Saw logs into planks

- **Reach it:** press 2, or click on the wheel in the build bar, to take a sawmill in the hand, move it next to a river or channel, and click to build. R turns it when more than one side fits. A right click or 2 puts it away. A right click on a finished sawmill tears it down. What it cost comes back, the log in the saw is lost, and one on the hook drifts on.
- **Expected:** the sawmill in the hand is see-through, turns to the water by itself, and is reddish where it cannot stand or while there are too few planks. It needs 3 x 2 free cells without grown trees, and water in front of its middle that no other building uses. The wheel turns with the flow, faster in faster water, and takes no water away. It needs at least the middle level: in low water or a dry bed everything stands still. A sawyer stands at its near end, where they are always seen. They pull a passing log out of the water with a boat hook, carry it to the saw, lay it on the carriage and wait for 3 seconds. Then they take the two planks, carry them back and throw them in one after the other. Only then do they look for the next log, so the others drift past. They start nothing while the wheel stands still. When the water is full of items, they hold the plank until there is room.
- **Code:** `src/core/mill.gd`, `src/core/works.gd`, `src/core/mill_hand.gd` and `src/core/settlement.gd` decide, `src/core/sawmill_settings.tres` has the values to tune. `src/game/mill/mill_view.gd`, `src/game/mill/sawmill_view.tscn`, `src/game/people/mill_hand_view.gd`, `src/game/people/sawyer_view.tscn` and `src/game/building/building_layer.gd` show it, `src/game/building/build_tool.gd` is the one in the hand. The actions are `build_sawmill` and `turn_building` in `project.godot`. The pictures come from `art/sawmill.blend` with `uv run tools/render_sprite.py sawmill --views 4 --mirror --frames 1,2,3,4,5,6,7,8,9,10,11,12 --cell 176x176 --pivot 88,116 --below 0.24`, from `art/sawyer.blend` with `uv run tools/render_sprite.py sawyer --views 8 --frames 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56 --cell 128x128 --pivot 64,84`, and from `art/plank.blend` with `uv run tools/render_sprite.py plank --views 8 --cell 48x48 --pivot 24,26 --no-shadow`.
- **Verify:** `tests/core/mill_test.gd`, `tests/core/works_test.gd`, `tests/core/mill_hand_test.gd`, `tests/core/settlement_test.gd`, `tests/game/mill/mill_view_test.gd`, `tests/game/people/mill_hand_view_test.gd`, `tests/game/world/world_test.gd`. The lineup shows a sawmill on each side of the water, with planks downstream of them. The one at the lower right stands at low water, and its wheel is the same in both pictures.

## Fell trees with a woodcutter

- **Reach it:** press 1, or click on the axe in the build bar, to take a woodcutter's hut in the hand, move it next to a river or channel near trees, and click to build. It is turned, put away and torn down like a sawmill.
- **Expected:** while the hut is in the hand, white corners mark the grown trees in its reach of 8 cells. The mouse points at the landing with the log slide, which is always at the near end of the hut. The woodcutter walks around water, buildings and trees to the nearest grown tree, fells it with strokes from the side, carries the log home on the shoulder and lays it on the upper end of the slide. The log slides down and splashes into the water. No two of them take the same tree. Each tree stands a little off the middle of its cell, always at the same place, and the woodcutter steps right up to its trunk. The kinds of trees follow no order. The tree falls away from the woodcutter and leaves a stump, then a young tree, and after about 90 seconds a grown one. Without a tree in reach the woodcutter waits at home. While the water at the slide is full, the log waits at its lower end, and the woodcutter holds the next one. When a new channel is in the way they go around it, and when there is no way they stand and wait for one.
- **Code:** `src/core/worker.gd`, `src/core/woodcutter.gd`, `src/core/woodcutter_hut.gd`, `src/core/chute.gd`, `src/core/forest.gd` and `src/core/land.gd` decide. `src/core/woodcutter_settings.tres` and `src/core/forest_settings.tres` have the values to tune. `src/game/people/worker_view.gd`, `src/game/people/woodcutter_view.tscn`, `src/game/woodcutter_hut/woodcutter_hut_view.gd` and `src/game/forest/tree_layer.gd` show it. The places of the trees are in `src/game/world/world.tscn`, and the action is `build_woodcutter_hut` in `project.godot`.
- **Pictures:**
  - `art/woodcutter_hut.blend`: `uv run tools/render_sprite.py woodcutter_hut --views 4 --mirror --cell 176x176 --pivot 88,116 --below 0.1`
  - `art/log_slide.blend`: `uv run tools/render_sprite.py log_slide --views 4 --mirror --frames 1,2,3,4,5,6,7,8,9,10,11 --cell 176x176 --pivot 88,116 --below 0.1`. Empty, and then ten frames of a log on its way down.
  - `art/woodcutter.blend`: `uv run tools/render_sprite.py woodcutter --views 8 --frames 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43 --cell 128x128 --pivot 64,84`. Twelve frames each to walk, carry and chop, six to throw, one to stand. The hands are empty after four frames of the throw.
  - The trees come from the pack with `tools/blender/build_trees.py`, which has the commands at its top.
- **Verify:** `tests/core/woodcutter_test.gd`, `tests/core/woodcutter_hut_test.gd`, `tests/core/chute_test.gd`, `tests/core/forest_test.gd`, `tests/core/land_test.gd`, `tests/game/people/worker_view_test.gd`, `tests/game/forest/tree_layer_test.gd`. The lineup shows a hut on each side of the water, stumps, planks from two sawmills, and a fifth hut in the hand with its marks.

## Grow grain on a field

- **Reach it:** press 4, or click on the sheaf in the build bar, and place a grain field at a river or channel. The mouse points at the landing.
- **Expected:** the field needs 3 x 3 free cells. The landing in the middle of its front reaches out over the water, and grain grows on the other eight cells: stubble, sprouts, green blades, and gold when it is ripe, which takes 60 seconds. The first cells of a new field are ripe after half of that. Grain grows while there is any water beside the landing, and takes none away. When the bed is dry it stops, and goes on when the water returns. The farmer waits on the landing until a cell is ripe, wades to the nearest one, reaps it with a scythe, carries the sheaf back and throws it into the water. When the water is full, they hold the sheaf.
- **Code:** `src/core/grain_field.gd`, `src/core/crops.gd`, `src/core/worker.gd` and `src/core/farmer.gd` decide. `src/core/grain_field_settings.tres` and `src/core/farmer_settings.tres` have the values to tune. `src/game/grain_field/grain_field_view.gd` and `src/game/people/farmer_view.tscn` show it, and the action is `build_grain_field` in `project.godot`.
- **Pictures:**
  - `art/grain_field.blend`: `uv run tools/render_sprite.py grain_field --views 4 --cell 192x160 --pivot 96,80 --below 0.24`
  - `art/scarecrow.blend`: `uv run tools/render_sprite.py scarecrow --cell 96x96 --pivot 48,76`
  - `art/grain.blend`: `uv run tools/render_sprite.py grain --frames 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24 --cell 64x80 --pivot 32,56 --no-shadow`. For each of three variants the four stages, each as the plants behind and in front of the middle of a cell, so that people can stand between them.
  - `art/farmer.blend`: `uv run tools/render_sprite.py farmer --views 8 --frames 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43 --cell 128x128 --pivot 64,84`. The columns are those of the woodcutter.
  - `art/sheaf.blend`: `uv run tools/render_sprite.py sheaf --views 8 --cell 48x48 --pivot 24,26 --no-shadow`
- **Verify:** `tests/core/grain_field_test.gd`, `tests/core/crops_test.gd`, `tests/core/farmer_test.gd`, `tests/core/worker_test.gd`, `tests/game/grain_field/grain_field_view_test.gd`, `tests/game/people/worker_view_test.gd`. The lineup shows a field on each side of the water, with grain in all stages and a crow on each scarecrow.

## Grind grain into flour

- **Reach it:** press 5, or click on the millstone in the build bar, and place a mill at the water below a grain field.
- **Expected:** the mill works like a sawmill, but its stones need the high water level, so a long or branched channel does not drive it. The wheel turns a cog, the cog turns the upper stone. A miller's helper works like the sawyer: they hook a sheaf, throw it into the hopper, wait for 4 seconds, and bring one barrel of flour back to the water. While it works the hopper is full of grain and flour runs into the barrel below. The miller sleeps through all of it at the door.
- **Code:** `src/core/mill.gd` decides, `src/core/grain_mill_settings.tres` has the values to tune, `src/game/mill/mill_view.gd`, `src/game/mill/grain_mill_view.tscn` and `src/game/people/miller_view.tscn` show it, and the action is `build_grain_mill` in `project.godot`.
- **Pictures:**
  - `art/grain_mill.blend`: `uv run tools/render_sprite.py grain_mill --views 4 --mirror --frames 1,2,3,4,5,6,7,8,9,10,11,12 --cell 176x176 --pivot 88,116 --below 0.24`
  - `art/miller.blend`: `uv run tools/render_sprite.py miller --views 8 --frames 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56 --cell 128x128 --pivot 64,84`. The columns are those of the sawyer: twelve frames each to carry in, carry out and pull, six each to load, take and throw, one to wait and one to watch.
  - `art/flour_barrel.blend`: `uv run tools/render_sprite.py flour_barrel --views 8 --cell 48x48 --pivot 24,26 --no-shadow`
- **Verify:** `tests/core/mill_test.gd`, `tests/core/mill_settings_test.gd`, `tests/core/settlement_test.gd`, `tests/game/mill/mill_view_test.gd`. The lineup shows barrels downstream of two mills. The third one, at the end of the channel at the top, stands still.

## Move over the map

- **Reach it:** hold W, A, S, D or the arrow keys, drag with the middle mouse button, or swipe with two fingers on a trackpad.
- **Expected:** the map moves smoothly, and its pixels stay sharp. The middle of the screen never leaves the map. Beyond the edge it is dark green. When the map moves below a mouse that stands still, the marked cell, the building in the hand and a channel that is being dug follow.
- **Code:** `src/game/camera/map_camera.gd`, the actions `move_left`, `move_right`, `move_up`, `move_down` and `drag_map` in `project.godot`
- **Verify:** `tests/game/camera/map_camera_test.gd`, `tests/game/world/world_test.gd`

## Store goods and build with planks

- **Reach it:** press 3, or click on the house in the build bar, and place a storehouse at the water below a sawmill or a mill.
- **Expected:** the crane lifts passing planks and barrels of flour out of the water, one every 1.25 seconds. The stack of planks and the group of barrels each grow in four steps. Logs and sheaves drift past, and so do planks or flour when the 40 places for them are full. The numbers at the upper left count all planks and all flour. Flour has no use yet. The game starts with 20. A woodcutter's hut costs 4, a sawmill 8, a storehouse 6, a grain field 3 and a mill 10. The start pays for one each of the first three. The build bar shows the key, the picture and the price, with a red price and a pale picture while there are too few planks. The building in the hand has a bright frame. Tearing a building down gives back its price, and a storehouse also gives back what lies in it, so nobody gets stuck.
- **Code:** `src/core/storehouse.gd` and `src/core/settlement.gd` decide. `src/core/settlement_settings.tres` has the prices and the start, `src/core/storehouse_settings.tres` the room and the speed. `src/game/storehouse/storehouse_view.gd` shows it, `src/ui/hud/hud.tscn` and `src/ui/hud/build_button.tscn` are the counter and the bar, and `src/app/main.gd` connects them. The actions are `build_woodcutter_hut`, `build_sawmill` and `build_storehouse` in `project.godot`.
- **Pictures:**
  - `art/storehouse.blend`: `uv run tools/render_sprite.py storehouse --views 4 --mirror --frames 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50 --cell 176x176 --pivot 88,116 --below 0.1`. For each of five stacks six frames of the crane, and the four with a load once more with a barrel.
  - `art/storehouse_barrels.blend`: `uv run tools/render_sprite.py storehouse_barrels --views 4 --mirror --frames 1,2,3,4 --cell 176x176 --pivot 88,116 --no-shadow`
  - `art/build_icons.blend`: `uv run tools/render_sprite.py build_icons --frames 1,2,3,4,5 --cell 56x60 --pivot 28,40 --no-shadow`
- **Verify:** `tests/core/storehouse_test.gd`, `tests/core/settlement_test.gd`, `tests/game/storehouse/storehouse_view_test.gd`, `tests/ui/hud/hud_test.gd`, `tests/app/main_test.gd`. The lineup shows a storehouse on each side of the water, with stacks of different heights.
