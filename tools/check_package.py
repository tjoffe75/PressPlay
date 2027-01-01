"""Checks the zip the packager made: every folder of the addon, whole, and nothing else.

Usage: python tools/check_package.py [zip]   Without one it takes the newest in .release.
"""
import pathlib
import re
import sys
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
ALSO = {"PressPlay/LICENSE", "PressPlay/CHANGELOG.md"}
TEXT = {".lua", ".xml", ".toc", ".txt"}


def same(name, packed, ours):
    """The packager changes line endings in text and fills in the version."""
    if pathlib.PurePath(name).suffix in TEXT:
        packed, ours = (re.sub(rb"(?m)^## Version:.*$", b"", d.replace(b"\r\n", b"\n")) for d in (packed, ours))
    return packed == ours


def check(path):
    wanted = {p.relative_to(ROOT).as_posix(): p for folder in ROOT.glob("PressPlay*") if folder.is_dir()
              for p in folder.rglob("*") if p.is_file()}
    with zipfile.ZipFile(path) as z:
        packed = {n: z.read(n) for n in z.namelist() if not n.endswith("/")}
    errors = [f"missing: {n}" for n in sorted((wanted.keys() | ALSO) - packed.keys())]
    errors += [f"should not be there: {n}" for n in sorted(packed.keys() - wanted.keys() - ALSO)]
    errors += [f"changed: {n}" for n in sorted(wanted.keys() & packed.keys()) if not same(n, packed[n], wanted[n].read_bytes())]
    errors += [f"no version: {n}" for n, d in packed.items() if n.endswith(".toc") and b"@project-version@" in d]
    print(f"{path.name}: {len(packed)} files, {len(errors)} errors", *errors, sep="\n  ")
    return not errors


if __name__ == "__main__":
    zips = [pathlib.Path(a) for a in sys.argv[1:]] or sorted((ROOT / ".release").glob("*.zip"), key=lambda p: p.stat().st_mtime)
    sys.exit(0 if zips and check(zips[-1]) else 1)
