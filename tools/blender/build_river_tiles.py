"""Builds the river and channel tiles as models and saves them to art/river_tiles.blend. After a change, run both:

    blender -b --factory-startup --python-exit-code 1 --python tools/blender/build_river_tiles.py
    uv run tools/render_sprite.py river_tiles --tiles --views 4 --frames 1,2,3,4,5,6,7,8,9,10

One tile is 1 m x 1 m. The water sinks by about one pixel from frame to frame: high in 1, middle in 4, low in 7, dry in 10.
The game mixes the frames within a tile, so that the surface slopes from one level to the next.
"""

import json
import math
import random
from pathlib import Path

import bpy
from mathutils import Vector, noise

ROOT = Path(__file__).resolve().parent.parent.parent
PALETTE = json.loads((ROOT / "art/palette.json").read_text("utf-8"))

STEP = 0.025
REACH = 36
DEPTH = 0.36
BED = 0.17
BANK = 0.34
RIM = {"channel": 0.42, "river": 0.475}
WATER_LEVELS = tuple(-0.05 - 0.0333 * step for step in range(9))
FRAMES = len(WATER_LEVELS) + 1
# Which sides are open, as quarter turns from +X. The order of the names is the order of the rows in the sheet.
SHAPES = {"0_pond": (), "1_end": (0,), "2_straight": (0, 2), "3_straight": (0, 2), "4_bend": (0, 1),
          "5_tee": (0, 1, 2), "6_cross": (0, 1, 2, 3)}
KINDS = ("channel", "river")
TURN = [Vector((1, 0)), Vector((0, 1)), Vector((-1, 0)), Vector((0, -1))]


def material(name: str) -> bpy.types.Material:
    found = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    red, green, blue = PALETTE[name][1] if name in PALETTE else (122, 142, 84)
    colour = [(value / 255) ** 2.2 for value in (red, green, blue)] + [1]
    found.diffuse_color = colour
    shader = next(node for node in found.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value = colour
    return found


class Tile:
    def __init__(self, kind: str, shape: str, place: Vector) -> None:
        self.kind, self.arms = kind, SHAPES[shape]
        self.seed = Vector((hash_of(kind + shape) % 97, hash_of(shape) % 89, 0))
        self.root = bpy.data.objects.new(f"{kind}_{shape}", None)
        self.root.location = place
        bpy.context.scene.collection.objects.link(self.root)

    def wobble(self, x: float, y: float, size: float, strength: float) -> float:
        """Uneven edges, but none at the border of the tile, where it has to meet the next one."""
        inside = min(max((0.5 - max(abs(x), abs(y))) / 0.2, 0), 1)
        return noise.noise(Vector((x, y, 0)) / size + self.seed) * strength * inside

    def distance(self, x: float, y: float) -> float:
        """From the middle of the bed. Where arms meet, the inner corners are round."""
        point, nearest = Vector((x, y)), [Vector((x, y)).length]
        for arm in self.arms:
            along = max(point.dot(TURN[arm]), 0)
            nearest.append((point - TURN[arm] * along).length)
        soft = 0.045
        return -soft * math.log(sum(math.exp(-value / soft) for value in nearest)) + soft * math.log(max(len(self.arms), 1))

    def shape_at(self, x: float, y: float) -> float:
        rough, size = (0.11, 0.30) if self.kind == "river" else (0.05, 0.24)
        return self.distance(x, y) + self.wobble(x, y, size, rough)

    def along(self, x: float, y: float) -> float:
        """A place along the bank, so that its blocks stand side by side. It differs on both sides of the bed."""
        point = Vector((x, y))
        arm = max(self.arms, key=lambda side: point.dot(TURN[side]), default=None)
        if arm is None or point.dot(TURN[arm]) < 0.12:
            return math.atan2(y, x) * 0.32 + 20
        across = point.dot(TURN[(arm + 1) % 4])
        return point.dot(TURN[arm]) + arm * 3 + (10 if across > 0 else 0)

    def ground(self) -> None:
        def height(x: float, y: float) -> float:
            d = self.shape_at(x, y)
            rise = min(max((d - BED) / (BANK - BED), 0), 1)
            lip = 0.02 if self.kind == "channel" and BANK < d < RIM[self.kind] else 0
            return -DEPTH * (1 - rise) + lip

        def name(x: float, y: float) -> str:
            d = self.shape_at(x, y)
            patch = noise.noise(Vector((x, y, 3)) / 0.09 + self.seed)
            if d < BED + 0.02:
                return "Path" if patch > -0.15 else "PathDeep"
            if d < BANK:
                block = math.floor(self.along(x, y) / 0.26)
                tone = random.Random(block * 7 + hash_of(self.root.name)).random()
                if self.kind == "river" and tone > 0.86:
                    return "RockDark"
                return "Soil" if tone > 0.5 else "SoilDark"
            edge = d + self.wobble(x, y, 0.10, 0.07)
            if edge < RIM[self.kind]:
                if self.kind == "river":
                    return "Turf"
                return "SoilLight" if patch > 0.1 else "Path"
            return "Holdout"

        self.grid("Ground", height, name, lambda x, y: True)

    def water(self, index: int, level: float) -> bpy.types.Object:
        """Deep water in the middle narrows to nothing until frame 4, and the next tone until frame 7. So where the
        level changes, the darker tone ends in a tongue."""
        middle, edge = ("WaterDeep", "Water") if index < 3 else ("Water", "WaterLight")
        width = BED + (level + DEPTH) / DEPTH * (BANK - BED)
        core = [width - 0.10, 0.15, 0.08, 1, 0.14, 0.07, -1, -1, -1][index]
        # why: the bed is flat, so the last water would otherwise end as a straight line across it
        reach = {7: 0.13, 8: 0.07}.get(index, width + 0.05)

        def name(x: float, y: float) -> str:
            return middle if self.distance(x, y) + self.wobble(x, y, 0.16, 0.14) < core else edge

        return self.grid(f"Water{index + 1}", lambda x, y: level, name, lambda x, y: self.shape_at(x, y) < reach)

    def grid(self, title: str, height, name, is_part) -> bpy.types.Object:
        verts, faces, names, index = [], [], [], {}

        def corner(i: int, j: int) -> int:
            if (i, j) not in index:
                index[i, j] = len(verts)
                verts.append((i * STEP, j * STEP, height(i * STEP, j * STEP)))
            return index[i, j]

        for i in range(-REACH, REACH):
            for j in range(-REACH, REACH):
                x, y = (i + 0.5) * STEP, (j + 0.5) * STEP
                if is_part(x, y):
                    faces.append((corner(i, j), corner(i + 1, j), corner(i + 1, j + 1), corner(i, j + 1)))
                    names.append(name(x, y))
        return self.add(title, verts, faces, names)

    def stones(self) -> None:
        """Pebbles on the bed. They stick out of low water and lie open in a dry bed."""
        rng = random.Random(hash_of(self.root.name))
        verts, faces, names, spots = [], [], [], []
        for _ in range(12):
            x, y, size = rng.uniform(-0.42, 0.42), rng.uniform(-0.42, 0.42), rng.uniform(0.055, 0.10)
            if self.shape_at(x, y) > BED or any(math.dist((x, y), spot) < 0.24 for spot in spots):
                continue
            spots.append((x, y))
            base, sides = len(verts), 6
            turn = rng.uniform(0, 1)
            for ring, spread in ((0, 1.0), (1, 0.65)):
                for k in range(sides):
                    angle = math.tau * (k / sides) + turn
                    out = size * spread * rng.uniform(0.85, 1.15)
                    verts.append((x + math.cos(angle) * out, y + math.sin(angle) * out * 0.8, -DEPTH - 0.01 + ring * size * 1.5))
            for k in range(sides):
                after = (k + 1) % sides
                faces.append((base + k, base + after, base + sides + after, base + sides + k))
            faces.append(tuple(base + sides + k for k in range(sides)))
            names += [rng.choice(("Rock", "Rock", "RockLight"))] * (sides + 1)
        self.add("Stones", verts, faces, names)

    def add(self, title: str, verts: list, faces: list, names: list[str]) -> bpy.types.Object:
        mesh = bpy.data.meshes.new(f"{self.root.name}_{title}")
        mesh.from_pydata(verts, [], faces)
        used = sorted(set(names))
        for entry in used:
            mesh.materials.append(material(entry))
        mesh.polygons.foreach_set("material_index", [used.index(entry) for entry in names])
        obj = bpy.data.objects.new(mesh.name, mesh)
        obj.parent = self.root
        bpy.context.scene.collection.objects.link(obj)
        return obj


def hash_of(text: str) -> int:
    return sum(ord(letter) * 31**place for place, letter in enumerate(text)) % 10007


def show_only_at(obj: bpy.types.Object, frame: int) -> None:
    for at in range(1, FRAMES + 1):
        obj.scale = (1, 1, 1) if at == frame else (0, 0, 0)
        obj.keyframe_insert("scale", frame=at)


def build() -> None:
    for row, kind in enumerate(KINDS):
        for column, shape in enumerate(SHAPES):
            tile = Tile(kind, shape, Vector((column * 2, -row * 2, 0)))
            tile.ground()
            tile.stones()
            for index, level in enumerate(WATER_LEVELS):
                show_only_at(tile.water(index, level), index + 1)
    bpy.context.scene.frame_start, bpy.context.scene.frame_end = 1, FRAMES
    bpy.context.scene.frame_set(1)


bpy.ops.wm.read_homefile(use_empty=True, use_factory_startup=True)
build()
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "art/river_tiles.blend"))
