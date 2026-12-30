import tempfile
import unittest
from pathlib import Path

from gdrules import check


def rules(files: dict[str, str]) -> list[str]:
    with tempfile.TemporaryDirectory() as folder:
        root = Path(folder)
        for name, text in files.items():
            (root / name).parent.mkdir(parents=True, exist_ok=True)
            (root / name).write_text(text, "utf-8")
        return [finding.rule for finding in check(root)]


class LayerTest(unittest.TestCase):
    def test_class_name_reference_across_layers(self) -> None:
        hud = {"src/ui/hud.gd": "class_name Hud\nextends Control\n"}
        self.assertEqual(rules(hud | {"src/game/a.gd": "var hud: Hud\n"}), ["layer"])
        self.assertEqual(rules(hud | {"src/app/a.gd": "var hud: Hud\n"}), [])
        self.assertEqual(rules(hud | {"src/game/a.gd": 'var a: Node = $Hud\nvar b: String = "Hud"\n'}), [])

    def test_path_reference_across_layers(self) -> None:
        self.assertEqual(rules({"src/ui/a.gd": 'const A = preload("res://src/game/b.tscn")\n'}), ["layer"])
        self.assertEqual(rules({"src/ui/a.tscn": '[ext_resource path="res://src/game/b.gd" id="1"]\n'}), ["layer"])
        self.assertEqual(rules({"src/ui/a.gd": 'const A = preload("res://assets/b.png")\n'}), [])

    def test_autoload_reference_across_layers(self) -> None:
        project = {"project.godot": '[autoload]\n\nFlow="*res://src/app/flow.gd"\n\n[display]\n'}
        self.assertEqual(rules(project | {"src/game/a.gd": "func f() -> void:\n\tFlow.go()\n"}), ["layer"])

    def test_script_outside_a_layer(self) -> None:
        self.assertEqual(rules({"src/a.gd": "extends Node\n"}), ["layer"])
        self.assertEqual(rules({"src/utils/a.gd": "extends Node\n"}), ["layer"])


class CoreTest(unittest.TestCase):
    def test_core_is_pure_and_tested(self) -> None:
        test = {"tests/core/a_test.gd": "extends TestCase\n"}
        self.assertEqual(rules(test | {"src/core/a.gd": "extends RefCounted\n"}), [])
        self.assertIn("core-is-pure", rules(test | {"src/core/a.gd": "extends Node3D\n"}))
        self.assertEqual(rules(test | {"src/core/a.gd": "var t: int = Time.get_ticks_msec()\n"}), ["core-is-pure"])
        self.assertEqual(rules({"src/core/a.gd": "extends RefCounted\n"}), ["core-needs-test"])

    def test_test_mirrors_source(self) -> None:
        self.assertEqual(rules({"tests/game/gone_test.gd": "extends TestCase\n"}), ["test-mirrors-source"])


class BannedApiTest(unittest.TestCase):
    def test_banned_calls(self) -> None:
        cases = {
            "get_parent().queue_free()": "no-parent-lookup",
            'get_node("../Mill").hide()': "no-parent-lookup",
            '$"../Mill".hide()': "no-parent-lookup",
            "get_tree().root.add_child(a)": "no-parent-lookup",
            "await get_tree().process_frame": "no-frame-delay",
            "await get_tree().create_timer(0.0).timeout": "no-frame-delay",
            "flow.call_deferred()": "no-frame-delay",
            "items.shuffle()": "no-global-random",
            "var i: int = randi_range(0, 3)": "no-global-random",
            'emit_signal("arrived")': "no-string-dispatch",
            'var a: Resource = load("res://assets/a.tres")': "no-runtime-load",
            "Input.is_key_pressed(k)": "no-raw-input",
            "get_tree().change_scene_to_packed(a)": "no-scene-change",
            "print(a)": "no-print",
            '@warning_ignore("unsafe_cast")': "no-warning-ignore",
        }
        for line, rule in cases.items():
            with self.subTest(line):
                self.assertEqual(rules({"src/game/a.gd": f"func f() -> void:\n\t{line}\n"}), [rule])

    def test_approved_calls(self) -> None:
        for line in (
            "var i: int = rng.randi_range(0, 3)",
            "await get_tree().create_timer(0.5).timeout",
            'const A = preload("res://assets/a.tres")',
            'push_error("do not print() or randi() here")',
            "arrived.emit()",
        ):
            with self.subTest(line):
                self.assertEqual(rules({"src/game/a.gd": f"func f() -> void:\n\t{line}\n"}), [])


class SpriteDistortionTest(unittest.TestCase):
    def test_game_never_scales_or_rotates(self) -> None:
        for line in ("scale = Vector2(2.0, 2.0)", "wheel.rotation += delta", "wheel.rotate(delta)"):
            code = f"func f() -> void:\n\t{line}\n"
            with self.subTest(line):
                self.assertEqual(rules({"src/game/a.gd": code}), ["no-sprite-distortion"])
                self.assertEqual(rules({"src/ui/a.gd": code}), [])
        self.assertEqual(rules({"src/game/a.gd": "func f() -> bool:\n\treturn wheel.rotation == 0.0\n"}), [])

    def test_scenes(self) -> None:
        scene = '[node name="Wheel" type="Sprite2D"]\nposition = Vector2(1, 2)\n{}\n'
        self.assertEqual(rules({"src/game/a.tscn": scene.format("scale = Vector2(2, 2)")}), ["no-sprite-distortion"])
        self.assertEqual(rules({"src/game/a.tscn": scene.format("flip_h = true")}), [])

    def test_camera_zoom_is_whole(self) -> None:
        camera = '[node name="Camera" type="Camera2D"]\nzoom = Vector2({})\n'
        self.assertEqual(rules({"src/app/a.tscn": camera.format("2, 2")}), [])
        for zoom in ("1.5, 1.5", "2, 3", "0.5, 0.5"):
            with self.subTest(zoom):
                self.assertEqual(rules({"src/app/a.tscn": camera.format(zoom)}), ["whole-zoom"])


class CommentTest(unittest.TestCase):
    def test_comment_policy(self) -> None:
        self.assertEqual(rules({"src/game/a.gd": "# moves the item\nvar a: int\n"}), ["comment"])
        self.assertEqual(rules({"src/game/a.gd": "## Docs.\n# why: Jolt sleeps\n# early here\nvar a: int\n"}), [])
        self.assertEqual(rules({"src/game/a.gd": 'var a: String = "# text"\n'}), [])

    def test_allow_needs_a_reason(self) -> None:
        code = "func f() -> void:\n\t{}\n\tget_parent()\n"
        self.assertEqual(rules({"src/game/a.gd": code.format("# lint: allow no-parent-lookup -- engine API")}), [])
        self.assertIn("allow-needs-reason", rules({"src/game/a.gd": code.format("# lint: allow no-parent-lookup")}))


class DocsTest(unittest.TestCase):
    def test_doc_paths_exist(self) -> None:
        self.assertEqual(rules({"docs/FEATURES.md": "Code: `src/game/gone.gd`\n"}), ["doc-path"])
        self.assertEqual(rules({"AGENTS.md": "Rules go to `src/core/`\n"}), [])


if __name__ == "__main__":
    unittest.main()
