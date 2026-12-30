"""Runs in headless Blender, started by tools/render_sprite.py: samples a model with one ray per sprite pixel.

Writes, per view, frame and pixel: the material, the upward part of the normal, whether something is straight above,
and whether the ground there lies in shadow. Rendering could not do this: an image filter cannot restore flat tones.
"""

import json
import math
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc

PX_PER_M = 34.0
PITCH = math.radians(43)
SMOOTH = math.cos(math.radians(50))
UP = Vector((0, 0, 1))


class Model:
    """All visible meshes of the current frame in world space."""

    def __init__(self) -> None:
        self.verts, self.tris, self.materials, self.normals, self.names, solid = [], [], [], [], [], []
        graph = bpy.context.evaluated_depsgraph_get()
        for source in bpy.context.scene.objects:
            if source.type != "MESH" or source.hide_render:
                continue
            obj = source.evaluated_get(graph)
            world = obj.matrix_world
            if min(world.to_scale()) < 0.02:
                continue
            mesh = obj.to_mesh()
            base = len(self.verts)
            self.verts += [world @ vert.co for vert in mesh.vertices]
            to_world = world.to_3x3().inverted().transposed()
            faces = [(to_world @ poly.normal).normalized() for poly in mesh.polygons]
            around = {}
            for poly in mesh.polygons:
                for vert in poly.vertices:
                    around.setdefault(vert, []).append(poly.index)
            mesh.calc_loop_triangles()
            for tri in mesh.loop_triangles:
                if not mesh.materials or mesh.materials[tri.material_index] is None:
                    sys.exit(f"{source.name} has a face without a material.")
                name = mesh.materials[tri.material_index].name
                if name not in self.names:
                    self.names.append(name)
                face = faces[tri.polygon_index]
                self.tris.append([base + vert for vert in tri.vertices])
                if not name.startswith("Fire"):
                    solid.append(self.tris[-1])
                self.materials.append(self.names.index(name))
                self.normals.append([
                    sum((faces[i] for i in around[vert] if faces[i].dot(face) > SMOOTH), Vector()).normalized()
                    for vert in tri.vertices
                ])
            obj.to_mesh_clear()
        if not self.tris:
            sys.exit("The file has no visible mesh.")
        self.surface = BVHTree.FromPolygons(self.verts, self.tris)
        self.blockers = BVHTree.FromPolygons(self.verts, solid)


def sample(model: Model, yaw: float, options: dict, out: dict, index: tuple[int, int], names: list[str]) -> None:
    width, height = options["cell"]
    pivot_x, pivot_y = options["pivot"]
    turn = Matrix.Rotation(math.radians(yaw), 3, "Z").inverted()
    right = turn @ Vector((1, 0, 0))
    camera_up = turn @ Vector((0, math.sin(PITCH), math.cos(PITCH)))
    forward = turn @ Vector((0, math.cos(PITCH), -math.sin(PITCH)))
    for y in range(height):
        for x in range(width):
            start = right * ((x + 0.5 - pivot_x) / PX_PER_M) + camera_up * ((pivot_y - y - 0.5) / PX_PER_M) - forward * 50
            hit, normal, tri, _ = model.surface.ray_cast(start, forward)
            if hit is not None and hit.z > -0.02:
                weights = poly_3d_calc([model.verts[vert] for vert in model.tris[tri]], hit)
                smooth = sum((n * w for n, w in zip(model.normals[tri], weights)), Vector()).normalized()
                facing = normal if normal.dot(forward) < 0 else -normal
                out["material"][index][y, x] = names.index(model.names[model.materials[tri]])
                out["up"][index][y, x] = smooth.z
                out["covered"][index][y, x] = model.blockers.ray_cast(hit + facing * 0.004 + UP * 0.012, UP)[0] is not None
            else:
                ground = start + forward * (-start.z / forward.z)
                out["shadow"][index][y, x] = model.blockers.ray_cast(ground + UP * 0.001, UP)[0] is not None


def main() -> None:
    options = json.loads(sys.argv[sys.argv.index("--") + 1])
    width, height = options["cell"]
    shape = (len(options["yaws"]), len(options["frames"]), height, width)
    out = {"material": np.full(shape, -1, np.int16), "up": np.zeros(shape, np.float32),
           "covered": np.zeros(shape, bool), "shadow": np.zeros(shape, bool)}
    names: list[str] = []
    for column, frame in enumerate(options["frames"]):
        bpy.context.scene.frame_set(frame)
        model = Model()
        names += [name for name in model.names if name not in names]
        for row, yaw in enumerate(options["yaws"]):
            sample(model, yaw, options, out, (row, column), names)
    np.savez_compressed(options["out"], names=np.array(names), **out)


main()
