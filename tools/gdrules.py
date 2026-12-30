"""Project lint rules that gdlint and the GDScript compiler cannot express.

Each message says what to do instead. To allow one exception, put this on the line or the line above:
    # lint: allow <rule> -- <reason>
"""

import re
from dataclasses import dataclass
from pathlib import Path

LAYERS = {
    "core": {"core"},
    "game": {"core", "game"},
    "ui": {"core", "ui"},
    "app": {"core", "game", "ui", "app"},
}
LAYER_HELP = {
    "core": "core holds pure game rules. Emit a signal or return a value, and let game/, ui/ or app/ react.",
    "game": "game/ may only use core/. Emit a signal and connect it in app/, or move the shared type to core/.",
    "ui": "ui/ may only use core/. Emit a signal and connect it in app/, or move the shared type to core/.",
    "app": "src/ must not depend on tests/ or tools/. Move the shared code into src/.",
}
LAYER_FOLDERS = {f"src/{layer}" for layer in LAYERS}
CORE_BASES = {"RefCounted", "Resource"}
DISTORTION_HELP = ("Every sprite pixel has the same size, so never scale or rotate in game/. Render the size or the turning frames "
                   "with tools/render_sprite.py, and mirror with flip_h.")

# rule, pattern, layers where it is allowed, message
BANNED = [
    ("no-parent-lookup", r"\bget_parent\(|\bget_owner\(|\$\"\.\.|\$\.\.|get_node(?:_or_null)?\(\"(?:\.\.|/root)|\.root\b",
     set(), "Do not reach up the tree. Emit a signal upwards, or take the node through an @export or a method argument."),
    ("no-frame-delay", r"\bprocess_frame\b|\bphysics_frame\b|\bcreate_timer\(\s*0(?:\.0*)?\s*[,)]|\bcall_deferred\b",
     set(), "Do not wait a frame to fix an ordering problem. Await the signal that says the work is done, or pass the "
            "dependency in before add_child()."),
    ("no-global-random", r"(?<!\.)\b(?:randi|randf|randi_range|randf_range|randfn|randomize|seed)\(|\.shuffle\(|\.pick_random\(",
     set(), "Take a RandomNumberGenerator as an argument and draw from it, so a seed reproduces the world."),
    ("no-string-dispatch", r"\b(?:emit_signal|has_method|has_signal|callv?)\(\s*&?\"|\bconnect\(\s*&?\"",
     set(), "Use typed members: my_signal.emit(), my_signal.connect(handler), or a cast to a class_name."),
    ("no-runtime-load", r"(?<![\w.])load\(|\bResourceLoader\b",
     {"app"}, "Use preload(\"res://...\") or an @export. Only app/ loads things at runtime."),
    ("no-raw-input", r"\bis_(?:physical_)?key_pressed\(|\bis_mouse_button_pressed\(|(?<![\w.])KEY_\w+",
     set(), "Add an action to [input] in project.godot and use is_action_pressed(&\"action\")."),
    ("no-scene-change", r"\bchange_scene_to_\w+\(|\breload_current_scene\(",
     {"app"}, "Only app/ switches scenes. Emit a signal and let app/ handle it."),
    ("no-print", r"(?<![\w.])(?:print|prints|printt|print_rich|print_debug|printerr)\(",
     set(), "Use push_error() or push_warning() for real problems, and delete debug output."),
    ("no-warning-ignore", r"@warning_ignore",
     set(), "Fix the type instead: annotate it, or cast with `as` and handle null."),
    ("no-sprite-distortion", r"(?<![\w])(?:scale|rotation|rotation_degrees|skew)\s*[-+*/]?=(?!=)|\b(?:rotate|apply_scale)\(",
     {"core", "ui", "app"}, DISTORTION_HELP),
]
CORE_ENGINE = re.compile(
    r"(?<![\w.])(?:Input|OS|Time|Engine|DisplayServer|RenderingServer|PhysicsServer2D|AudioServer|Node|Node2D|SceneTree|PackedScene)\b"
)
COMMENT_OK = re.compile(r"##|# (?:why|lint|gdlint): ?|#(?:end)?region\b")
ALLOW = re.compile(r"# lint: allow ([\w-]+) -- \S")
STRING_OR_COMMENT = re.compile(
    r'"""(?:\\.|[^\\])*?"""|\'\'\'(?:\\.|[^\\])*?\'\'\'|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|#[^\n]*', re.S
)
SCENE_DISTORTION = re.compile(r"^(?:scale|rotation|skew) = ")
WHOLE_ZOOM = re.compile(r"^zoom = Vector2\(([1-9]\d*), \1\)$")
RES_PATH = re.compile(r"res://[^\"'\s]+")


@dataclass(frozen=True)
class Finding:
    path: str
    line: int
    rule: str
    message: str

    def __str__(self) -> str:
        return f"{self.path}:{self.line}: [{self.rule}] {self.message}"


def _blank(text: str) -> str:
    return re.sub(r"[^\n]", " ", text)


def _split(source: str) -> tuple[str, str, dict[int, str]]:
    """Returns the code without comments, the code without comments and string contents, and comments by line."""
    comments: dict[int, str] = {}

    def visit(match: re.Match[str]) -> str:
        if match[0].startswith("#"):
            comments[source.count("\n", 0, match.start()) + 1] = match[0]
            return _blank(match[0])
        return match[0]

    code = STRING_OR_COMMENT.sub(visit, source)
    bare = STRING_OR_COMMENT.sub(lambda m: m[0][0] + _blank(m[0][1:-1]) + m[0][-1], code)
    return code, bare, comments


def _layer(path: str) -> str:
    parts = path.split("/")
    if parts[0] == "src":
        return parts[1] if len(parts) > 2 and parts[1] in LAYERS else "unknown"
    return parts[0]


def _global_names(root: Path, sources: dict[str, str]) -> dict[str, str]:
    names = {}
    for path, source in sources.items():
        if match := re.search(r"^class_name (\w+)", source, re.M):
            names[match[1]] = path
    project = root / "project.godot"
    if project.exists():
        section = re.search(r"^\[autoload\]\n(.*?)(?=^\[|\Z)", project.read_text("utf-8"), re.M | re.S)
        for name, path in re.findall(r'^(\w+)="\*?res://([^"]+)"', section[1] if section else "", re.M):
            names[name] = path
    return names


def _check_reference(layer: str, target: str) -> str | None:
    target_layer = _layer(target)
    if layer not in LAYERS or target_layer in LAYERS[layer] | {"assets", "addons"}:
        return None
    return f"{layer}/ must not use {target}. {LAYER_HELP[layer]}"


def _check_script(root: Path, path: str, source: str, names: dict[str, str]) -> list[Finding]:
    code, bare, comments = _split(source)
    layer = _layer(path)
    found: list[Finding] = []

    def add(offset: int, rule: str, message: str) -> None:
        found.append(Finding(path, code.count("\n", 0, offset) + 1, rule, message))

    if layer == "unknown":
        add(0, "layer", "Put scripts in src/core, src/game, src/ui or src/app.")
    if layer in LAYERS:
        for match in RES_PATH.finditer(code):
            if message := _check_reference(layer, match[0].removeprefix("res://")):
                add(match.start(), "layer", message)
        for match in re.finditer(r"(?<![\w.$%/])[A-Z]\w*", bare):
            if match[0] in names and (message := _check_reference(layer, names[match[0]])):
                add(match.start(), "layer", message)
        for match in re.finditer(r"uid://", code):
            add(match.start(), "no-uid", "Use the res:// path, so the layer check can see what this depends on.")
        for rule, pattern, allowed, message in BANNED:
            if layer not in allowed:
                for match in re.finditer(pattern, code):
                    if bare[match.start()] != " " or code[match.start()] == " ":
                        add(match.start(), rule, message)
    if layer == "core":
        for match in re.finditer(r"\bextends (\S+)", bare):
            base = match[1].rstrip(":")
            if base not in CORE_BASES and _layer(names.get(base, "")) != "core":
                add(match.start(), "core-is-pure", "core/ classes extend RefCounted or Resource. Put nodes in game/ or ui/.")
        for match in CORE_ENGINE.finditer(bare):
            add(match.start(), "core-is-pure", f"core/ must not use {match[0]}. Pass the value in as an argument.")
        test = path.replace("src/", "tests/", 1).removesuffix(".gd") + "_test.gd"
        if not (root / test).exists():
            add(0, "core-needs-test", f"Add {test}. Every core/ script has a test.")
    if path.startswith("tests/") and path.endswith("_test.gd"):
        stem = path.replace("tests/", "src/", 1).removesuffix("_test.gd")
        if not any((root / (stem + ext)).exists() for ext in (".gd", ".tscn")):
            add(0, "test-mirrors-source", f"Name a test after what it tests: {stem}.gd or .tscn does not exist.")

    why_line = -1
    for line, comment in sorted(comments.items()):
        continues_why = why_line == line - 1
        if comment.startswith("# why:") or continues_why:
            why_line = line
        elif not COMMENT_OK.match(comment):
            found.append(Finding(path, line, "comment", "Delete this comment and let names and types say it. "
                                 "Keep only a non-obvious reason, as `# why: ...`, or API docs, as `## ...`."))
        if "lint: allow" in comment and not ALLOW.match(comment):
            found.append(Finding(path, line, "allow-needs-reason", "Write `# lint: allow <rule> -- <reason>`."))

    def allowed(finding: Finding) -> bool:
        nearby = (ALLOW.match(comments.get(line, "")) for line in (finding.line, finding.line - 1))
        return any(match and match[1] == finding.rule for match in nearby)

    return [finding for finding in found if not allowed(finding)]


def _check_scene(path: str, source: str) -> list[Finding]:
    layer = _layer(path)
    found = []
    for number, line in enumerate(source.splitlines(), 1):
        if line.startswith("[ext_resource") and (match := RES_PATH.search(line)):
            if message := _check_reference(layer, match[0].removeprefix("res://")):
                found.append(Finding(path, number, "layer", message))
        if line.startswith('[sub_resource type="GDScript"'):
            found.append(Finding(path, number, "no-built-in-script", "Save the script as its own .gd file next to the scene."))
        if layer == "game" and SCENE_DISTORTION.match(line):
            found.append(Finding(path, number, "no-sprite-distortion", DISTORTION_HELP))
        if line.startswith("zoom = ") and not WHOLE_ZOOM.match(line):
            found.append(Finding(path, number, "whole-zoom", "Use a whole number, the same for x and y, such as Vector2(2, 2). "
                                 "Otherwise some sprite pixels get wider than others."))
    return found


def _check_doc_paths(root: Path) -> list[Finding]:
    found = []
    for file in [*root.glob("AGENTS.md"), *sorted(root.glob("docs/*.md"))]:
        doc = file.relative_to(root).as_posix()
        for number, line in enumerate(file.read_text("utf-8").splitlines(), 1):
            for path in re.findall(r"`((?:src|tests|tools|docs|assets|art)/[\w./-]+)`", line):
                if not (root / path).exists() and path.rstrip("/") not in LAYER_FOLDERS:
                    found.append(Finding(doc, number, "doc-path", f"{path} does not exist. Update this entry."))
    return found


def check(root: Path) -> list[Finding]:
    def read(pattern: str) -> dict[str, str]:
        return {
            file.relative_to(root).as_posix(): file.read_text("utf-8")
            for top in ("src", "tests")
            for file in sorted((root / top).rglob(pattern))
        }

    scripts = read("*.gd")
    names = _global_names(root, scripts)
    found = [finding for path, source in scripts.items() for finding in _check_script(root, path, source, names)]
    for path, source in (read("*.tscn") | read("*.tres")).items():
        found += _check_scene(path, source)
    return found + _check_doc_paths(root)
