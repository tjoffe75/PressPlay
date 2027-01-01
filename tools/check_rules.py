"""Checks that the code keeps to how PressPlay is built (see CLAUDE.md). Takes a second and needs nothing installed.

Usage: python tools/check_rules.py   A rule that must be broken gets a line in EXCEPTIONS, with the reason.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
CLASSES = "mage|priest|warlock|druid|paladin|shaman|hunter|rogue|warrior"
SPELLS = "polymorph|intellect|conjure|teleport|portal"
# What may only be written in some files: pattern, where it is allowed, why.
ONLY_IN = [
    (r"\bInCombatLockdown\b", {"Core/Combat.lua"}, "ask Combat.Locked instead"),
    (r"SecureActionButtonTemplate|:SetAttribute\(", {"UI/Secure.lua"}, "use Secure.Create and Secure.Set"),
    (r":Set(TextColor|VertexColor|ColorTexture|BackdropColor)\(", {"UI/Style.lua"}, "ask for a color by name with Style.Paint"),
    (r"\bC_UnitAuras\b|\bUnitBuff\b|\bIsPlayerSpell\b", {"Core/Needs.lua", "Core/Group.lua", "UI/Hold.lua"}, "ask through Needs.api"),
    (r"[\"']OnUpdate[\"']", {"UI/Minimap.lua"}, "it runs on every frame; use an event or a ticker"),
]
# file: text on the line, why
EXCEPTIONS = {
    "PressPlay/Core/DB.lua": ("s.classes = { MAGE = old }", "moves the settings of the first version"),
    "PressPlay/UI/SettingsLook.lua": ("back:SetVertexColor(unpack(colors[part]))", "shows a theme that is not the one in use"),
    "PressPlay/UI/Widgets.lua": ("t:SetColorTexture(1, 1, 1)", "white, and painted by name right after"),
}
LINES = 320 # a file that grows past this has more than one job
PRIVATE = re.compile(r"[\w.+-]+@(gmail|hotmail|outlook|live|icloud|yahoo)\.\w+", re.I)
TEXT = {".lua", ".xml", ".toc", ".md", ".py", ".yml", ".txt"}


def code(line):
    """The line without its comment. A -- inside a text is no comment."""
    return re.sub(r"(\"(?:\\.|[^\"\\])*\"|'(?:\\.|[^'\\])*')|--.*", lambda m: m.group(1) or "", line)


def check_line(name, short, shared, line):
    for pattern, places, instead in ONLY_IN:
        if re.search(pattern, line) and not (shared and short in places):
            yield instead
    if shared and re.search(rf"(?<![a-z])({CLASSES}|{SPELLS})", line, re.I):
        yield "the shared part names a class or its spells; put it in the folder of the class"


def check_code(root, folder):
    shared = folder.name == "PressPlay"
    for path in sorted(folder.rglob("*.lua")):
        name, short = path.relative_to(root).as_posix(), path.relative_to(folder).as_posix()
        lines = path.read_text(encoding="utf-8").splitlines()
        if len(lines) > LINES:
            yield f"{name}: {len(lines)} lines, at most {LINES}; split it by what it does"
        for i, line in enumerate(lines, 1):
            if name in EXCEPTIONS and EXCEPTIONS[name][0] in line:
                continue
            for what in check_line(name, short, shared, code(line)):
                yield f"{name}:{i}: {what}"


def check_folder(root, folder, pkgmeta, interface):
    toc = folder / f"{folder.name}.toc"
    if not toc.is_file():
        yield f"{folder.name}: no .toc"
        return
    text = toc.read_text(encoding="utf-8")
    listed = {l.strip().replace("\\", "/") for l in text.splitlines() if l.strip() and not l.startswith("#")}
    there = {p.relative_to(folder).as_posix() for p in folder.rglob("*.lua")}
    yield from (f"{toc.name}: {f} is not there" for f in sorted(listed - there) if f.endswith(".lua"))
    yield from (f"{toc.name}: {f} is never loaded" for f in sorted(there - listed))
    if "## Version: @project-version@" not in text:
        yield f"{toc.name}: the version must be @project-version@, the tag fills it in"
    if re.findall(r"## Interface: (.+)", text) != interface:
        yield f"{toc.name}: not the same Interface as PressPlay.toc"
    if f"PressPlay/{folder.name}: {folder.name}" not in pkgmeta:
        yield f".pkgmeta: no line for {folder.name}"
    if folder.name != "PressPlay" and not re.search(r"## LoadOnDemand: 1", text):
        yield f"{toc.name}: a class must be LoadOnDemand, or everyone loads it"


def check(root):
    folders = sorted(p for p in root.glob("PressPlay*") if p.is_dir())
    pkgmeta = (root / ".pkgmeta").read_text(encoding="utf-8")
    interface = re.findall(r"## Interface: (.+)", (root / "PressPlay/PressPlay.toc").read_text(encoding="utf-8"))
    errors = []
    for folder in folders:
        errors += [*check_code(root, folder), *check_folder(root, folder, pkgmeta, interface)]
    places = [*folders, root / "tests", root / "tools", root / ".github"]
    files = [p for place in places for p in place.rglob("*")] + list(root.glob("*.*"))
    for path in files:
        if path.is_file() and path.suffix in TEXT and PRIVATE.search(path.read_text(encoding="utf-8", errors="replace")):
            errors.append(f"{path.relative_to(root).as_posix()}: a private e-mail address")
    return errors


if __name__ == "__main__":
    found = check(ROOT)
    print(f"rules: {len(found)} errors", *found, sep="\n  ")
    sys.exit(bool(found))
