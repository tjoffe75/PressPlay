"""Pictures for the CurseForge page: the addon's own windows, drawn by WoW UI Simulator on an empty stage.

Usage: python tools/gallery.py [name ...]   Every scene in tools/gallery becomes dist/gallery/NAME.png
(1920 x 1080). A scene is played by a mage, unless it begins with a line such as -- class: PRIEST. Look at them before use. They show the real addon, but are not taken in the game.
"""
import concurrent.futures, os, pathlib, re, shutil, subprocess, sys, tempfile
ROOT = pathlib.Path(__file__).resolve().parent.parent
SIM = ROOT.parent / "wow-ui-sim-0.1.44/wow-ui-sim-v0.1.44-forever-windows-x86_64/wow-sim.exe"
SCENES, OUT = ROOT / "tools" / "gallery", ROOT / "dist" / "gallery"
OUT.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory(prefix="play-gallery-") as tmp:
    tmp = pathlib.Path(tmp)
    addons = tmp / "Interface" / "AddOns"
    for folder in ROOT.glob("PressPlay*"): shutil.copytree(folder, addons / folder.name)
    for back in (SCENES / "back").glob("*.png"): shutil.copy(back, addons / "PressPlay" / "Media")
    env = dict(os.environ, WOW_SIM_ADDONS_PATH=str(addons), WOW_SIM_ADDONS_PATH_EXCLUSIVE="1")

    def draw(path):
        wanted = re.match(r"-- class: (\w+)", path.read_text(encoding="utf-8"))
        token = wanted.group(1) if wanted else "MAGE"
        script, shot = tmp / path.name, OUT / (path.stem + ".png")
        parts = [ROOT / "tests" / "prelude.lua", SCENES / "stage.lua", path]
        script.write_text("\n".join(p.read_text(encoding="utf-8") for p in parts), encoding="utf-8")
        shot.unlink(missing_ok=True)
        p = subprocess.run([str(SIM), "--allow-ui-version-mismatch", "--no-saved-vars", "--class", token, "--addons-path", str(addons),
            "--session-wtf-path", str(tmp / path.stem), "--exec-lua", "@" + str(script), "--delay", "700", "screenshot", "--png",
            "--width", "1920", "--height", "1080", "-o", str(shot)], env=env, cwd=tmp, capture_output=True, text=True,
            encoding="utf-8", errors="replace", timeout=150)
        errors = [l for l in (p.stdout + p.stderr).splitlines() if re.search(r"Lua error|attempt to|PressPlay.*error", l) and not l.rstrip().endswith("loading: 0")]
        return path.stem, shot.is_file() and p.returncode == 0 and not errors, errors[:5]

    scenes = [p for p in sorted(SCENES.glob("*.lua")) if p.name != "stage.lua" and (not sys.argv[1:] or p.stem in sys.argv[1:])]
    with concurrent.futures.ThreadPoolExecutor(4) as pool: results = list(pool.map(draw, scenes))
for name, ok, errors in results: print("ok  " if ok else "FAIL", name, *errors, sep="\n     " if errors else " ")
sys.exit(not all(ok for _, ok, _ in results))
