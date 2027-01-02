"""Runs the addon in WoW UI Simulator with a pretend player, a mage unless the test says otherwise.
Usage: python tests/run_sim.py [--sim DIR] [name ...]   Pictures end up in tests/shots."""
import argparse, concurrent.futures, os, pathlib, re, shutil, subprocess, sys, tempfile
ROOT = pathlib.Path(__file__).resolve().parent.parent
ap = argparse.ArgumentParser()
ap.add_argument("--sim", type=pathlib.Path, default=ROOT.parent / "wow-ui-sim-0.1.44/wow-ui-sim-v0.1.44-forever-windows-x86_64")
ap.add_argument("names", nargs="*")
a = ap.parse_args()
shots = ROOT / "tests" / "shots"; shots.mkdir(exist_ok=True)
bad = 0
with tempfile.TemporaryDirectory(prefix="play-") as tmp:
    tmp = pathlib.Path(tmp)
    # "shipped" is what a player gets. "all" also has the test profiles, each made the way a real one is.
    places = {"shipped": tmp / "shipped" / "Interface" / "AddOns", "all": tmp / "all" / "Interface" / "AddOns"}
    for addons in places.values():
        for folder in ROOT.glob("PressPlay*"): shutil.copytree(folder, addons / folder.name)
    drafts = sorted((ROOT / "tests" / "classes").glob("*.lua"))
    tokens = sorted(f.name[10:].upper() for f in ROOT.glob("PressPlay_*")) + [d.stem.upper() for d in drafts]
    for draft in drafts:
        folder = places["all"] / f"PressPlay_{draft.stem}"
        folder.mkdir()
        shutil.copy(draft, folder)
        toc = (ROOT / "PressPlay_Mage" / "PressPlay_Mage.toc").read_text()
        (folder / f"{folder.name}.toc").write_text(toc.replace("Mage.lua\nUI\\Travel.lua", draft.name).replace("Mage", draft.stem))

    def run(job):
        path, token = job
        text = path.read_text()
        name = path.stem[4:] + ("_" + token.lower() if "-- class: each" in text else "")
        addons = places["shipped" if "-- profiles: shipped" in text else "all"]
        # Fonts are looked up here, not through --addons-path.
        env = dict(os.environ, WOW_SIM_ADDONS_PATH=str(addons), WOW_SIM_ADDONS_PATH_EXCLUSIVE="1")
        script = tmp / (name + ".lua")
        # A test with a clock of its own starts Core/Main.lua again: what that waits for from before never comes.
        main = "mainFile = [==[" + (ROOT / "PressPlay/Core/Main.lua").read_text() + "]==]\n" if "mainFile" in text else ""
        script.write_text((ROOT / "tests" / "prelude.lua").read_text() + main + text)
        try:
            p = subprocess.run([str(a.sim / "wow-sim.exe"), "--allow-ui-version-mismatch", "--no-saved-vars", "--class", token,
                "--addons-path", str(addons), "--session-wtf-path", str(tmp / "wtf" / name), "--exec-lua", "@" + str(script),
                "--delay", "700", "screenshot", "--png", "--width", "1366", "--height", "768", "-o", str(shots / (name + ".png")),
                "--dump-tree", "PMResults"], env=env, cwd=tmp, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=150)
        except subprocess.TimeoutExpired:
            return name, False, "timed out", []
        out = p.stdout + p.stderr
        m = re.search(r"PMRESULT passed=\d+ failed=(\d+)[^\n\"]*", out)
        errors = [l for l in out.splitlines() if re.search(r"PressPlay|exec-lua", l) and re.search(r"error|attempt|nil value", l, re.I)]
        ok = bool(m) and m.group(1) == "0" and p.returncode == 0 and not errors
        return name, ok, m.group(0) if m else "no result", errors[:8]

    def classes(path):
        wanted = re.match(r"-- class: (\w+)", path.read_text())
        if not wanted: return ["MAGE"]
        return tokens if wanted.group(1) == "each" else [wanted.group(1)]

    jobs = [(p, token) for p in sorted((ROOT / "tests").glob("sim_*.lua")) if not a.names or p.stem[4:] in a.names for token in classes(p)]
    # The first run alone: after a game update it fills the simulator's cache for the others.
    results = [run(jobs[0])]
    with concurrent.futures.ThreadPoolExecutor(max(2, min(10, (os.cpu_count() or 4) // 2))) as pool:
        results += pool.map(run, jobs[1:])
for name, ok, text, errors in results:
    bad += not ok
    print("ok  " if ok else "FAIL", name, text, *errors, sep="\n     " if not ok else " ")
sys.exit(bool(bad))
