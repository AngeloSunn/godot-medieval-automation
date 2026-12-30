"""Builds art/tree_<name>.blend from the trees of the pack in the separate blender-mcp-testing repository:

    blender -b --factory-startup --python tools/blender/build_trees.py -- <path to iso_trees.blend>

Then, for each name:

    uv run tools/render_sprite.py tree_<name> --frames 1,2,3,4,5,6,7,8,9,10,11 --cell 256x128 --pivot 128,96

Frame 1 is the grown tree, 2 to 5 its fall to the right of the screen, 6 to 9 to the left, 10 the stump, and
11 the young tree.
"""

import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

ROOT = Path(__file__).resolve().parents[2]
# name: grown tree, what lies around it, what falls with it, young tree
TREES = {
    "pine_a": ("Pine_Medium_A", ["Grass", "Stones"], ["Cones"], "Pine_Small_A"),
    "pine_b": ("Pine_Medium_B", ["Grass", "Stones"], [], "Pine_Small_B"),
    "pine_c": ("Pine_Medium_C", ["Grass", "Mushrooms"], ["Cones"], "Pine_Small_A"),
    "oak_a": ("Oak_Medium_A", ["Grass", "Mushrooms"], [], "Oak_Small_B"),
    "oak_b": ("Oak_Medium_B", ["Grass", "Flowers"], [], "Oak_Small_B"),
}
CUT = 0.3
FALL = (10, 36, 68, 86)
FRAMES = 11
# With one view, the right of the screen is this way in the model.
FALL_TO = Vector((1, 1, 0)).normalized()


def show_in(obj: bpy.types.Object, frames: range) -> None:
    for frame in range(1, FRAMES + 1):
        obj.scale = (1, 1, 1) if frame in frames else (0, 0, 0)
        obj.keyframe_insert("scale", frame=frame)


def cut(tree: bpy.types.Object, keep_top: bool, wood: bpy.types.Material) -> bpy.types.Object:
    part = tree.copy()
    part.data = tree.data.copy()
    part.data.materials.append(wood)
    bpy.context.scene.collection.objects.link(part)
    mesh = bmesh.new()
    mesh.from_mesh(part.data)
    result = bmesh.ops.bisect_plane(
        mesh, geom=[*mesh.verts, *mesh.edges, *mesh.faces], plane_co=(0, 0, CUT), plane_no=(0, 0, 1),
        clear_inner=keep_top, clear_outer=not keep_top)
    rim = [edge for edge in result["geom_cut"] if isinstance(edge, bmesh.types.BMEdge)]
    for face in bmesh.ops.contextual_create(mesh, geom=rim)["faces"]:
        face.material_index = len(part.data.materials) - 1
        if (face.normal.z > 0) == keep_top:
            face.normal_flip()
    mesh.to_mesh(part.data)
    mesh.free()
    return part


def build(name: str, source: str) -> None:
    grown, around, falling, young = TREES[name]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    wanted = [grown, young, *(f"{grown}_{part}" for part in around + falling)]
    with bpy.data.libraries.load(source) as (_, target):
        target.objects = wanted
    objects = {obj.name: obj for obj in target.objects}
    for obj in objects.values():
        obj.parent = None
        obj.matrix_world = Matrix.Identity(4)
        bpy.context.scene.collection.objects.link(obj)
    wood = bpy.data.materials.new("PlankLight")
    top, stump = cut(objects[grown], True, wood), cut(objects[grown], False, wood)
    top.name, stump.name = "Top", "Stump"
    bpy.data.objects.remove(objects.pop(grown))
    hinge = bpy.data.objects.new("Hinge", None)
    bpy.context.scene.collection.objects.link(hinge)
    hinge.location = (0, 0, CUT)
    hinge.rotation_mode = "AXIS_ANGLE"
    for part in [top, *(objects[f"{grown}_{part}"] for part in falling)]:
        part.parent = hinge
        part.location = (0, 0, -CUT)
    for frame, angle in enumerate((0, *FALL, *(-angle for angle in FALL), 0, 0), 1):
        hinge.rotation_axis_angle = (math.radians(angle), *Vector((0, 0, 1)).cross(FALL_TO))
        hinge.keyframe_insert("rotation_axis_angle", frame=frame)
    show_in(hinge, range(1, 10))
    show_in(stump, range(1, 11))
    show_in(objects[young], range(11, 12))
    scene = bpy.context.scene
    scene.frame_start, scene.frame_end = 1, FRAMES
    scene.frame_set(1)
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / f"art/tree_{name}.blend"))


for tree_name in TREES:
    build(tree_name, sys.argv[sys.argv.index("--") + 1])
