"""Builds art/meadow_details.blend, the small things that grow and lie on the meadow, from the parts of the pack in the
separate blender-mcp-testing repository. Then render them:

    blender -b --factory-startup --python-exit-code 1 --python tools/blender/build_meadow_details.py -- <folder with tree_lib.py>
    uv run tools/render_sprite.py meadow_details --frames 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16 --cell 48x40 --pivot 24,28

Each frame is one thing: 1 to 6 grass, 7 to 10 flowers, 11 to 14 stones, 15 and 16 what lies in a wood.
"""

import json
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix

ROOT = Path(__file__).resolve().parents[2]
PALETTE = json.loads((ROOT / "art/palette.json").read_text("utf-8"))
sys.path.insert(0, sys.argv[sys.argv.index("--") + 1])

from tree_lib import Tree  # noqa: E402

# The parts of the pack face -Y. This turns them to the camera of the game.
TURN = Matrix.Rotation(math.pi / 4, 4, "Z")


def details() -> list[Tree]:
    made = [Tree(f"detail_{index + 1:02}", 40 + index) for index in range(16)]
    made[0].grass(0, 0, 0.9, 5)
    made[1].grass(0, 0, 1.15, 6)
    made[2].grass(0, 0, 0.75, 4)
    made[3].grass(-0.16, 0, 0.8, 4)
    made[3].grass(0.2, -0.14, 0.6, 3)
    made[4].grass(0, 0, 0.6, 3)
    made[5].grass(0, 0, 1.0, 5, "Turf")
    made[6].flowers([(-0.13, 0.05), (0.12, 0.1), (0.02, -0.14)], ("Bone", "Glow"))
    made[7].flowers([(-0.2, 0.02), (0.03, 0.14), (0.16, -0.06), (-0.04, -0.12)], ("Glow",))
    made[8].flowers([(-0.1, 0.08), (0.14, 0.0)], ("Bone",))
    made[8].grass(0.02, -0.1, 0.7, 3)
    made[9].flowers([(0.0, 0.0), (0.2, 0.08)], ("Cap", "Bone"))
    made[10].stone(0, 0, 0.12)
    made[10].stone(0.24, -0.08, 0.075)
    made[11].stone(0, 0, 0.17, moss=True)
    made[12].stone(0, 0, 0.09)
    made[13].stone(-0.1, 0.04, 0.14)
    made[13].stone(0.13, 0.02, 0.1)
    made[13].stone(0.02, -0.15, 0.07)
    made[14].mushroom(-0.06, 0, 0.9)
    made[14].mushroom(0.12, -0.08, 0.65)
    made[15].fallen([(-0.2, 0.1), (0.05, 0.16), (0.2, -0.04), (-0.06, -0.12)], ["DryGrass", "Bark"], 0.06)
    return made


def material(name: str) -> bpy.types.Material:
    found = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    colour = [(value / 255) ** 2.2 for value in PALETTE[name][1]] + [1]
    found.diffuse_color = colour
    shader = next(node for node in found.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value = colour
    return found


def show(tree: Tree, frame: int, frames: int) -> None:
    for index, (points, faces, name) in enumerate(tree.parts[""]):
        mesh = bpy.data.meshes.new(tree.name)
        mesh.from_pydata([TURN @ point for point in points], [], faces)
        shape = bmesh.new()
        shape.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(shape, faces=shape.faces)
        shape.to_mesh(mesh)
        shape.free()
        mesh.materials.append(material(name))
        part = bpy.data.objects.new(f"{tree.name}_{index}", mesh)
        bpy.context.scene.collection.objects.link(part)
        for other in range(1, frames + 1):
            part.scale = (1, 1, 1) if other == frame else (0, 0, 0)
            part.keyframe_insert("scale", frame=other)


for old in list(bpy.data.objects):
    bpy.data.objects.remove(old, do_unlink=True)
made = details()
for number, tree in enumerate(made, 1):
    show(tree, number, len(made))
bpy.context.scene.frame_start, bpy.context.scene.frame_end = 1, len(made)
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "art/meadow_details.blend"))
