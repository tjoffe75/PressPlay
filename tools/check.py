"""Every check there is, in one command. Run it before a commit and before a release. About a minute.

Usage: python tools/check.py [--luacheck FILE] [--quick]   --quick leaves out the simulator, while you work.
"""
import argparse, pathlib, shutil, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
ap = argparse.ArgumentParser()
ap.add_argument("--luacheck", default=shutil.which("luacheck") or str(ROOT.parent / "lmtyas/tools/bin/luacheck.exe"))
ap.add_argument("--quick", action="store_true")
a = ap.parse_args()
steps = {
    "how it is built": [sys.executable, "tools/check_rules.py"],
    "the rules work": [sys.executable, "tests/test_rules.py"],
    "luacheck": [a.luacheck, ".", "-q"],
}
if not a.quick: steps["simulator"] = [sys.executable, "tests/run_sim.py"] # last and alone: it measures time too
bad = []
for name, command in steps.items():
    try:
        p = subprocess.run(command, cwd=ROOT, capture_output=True, text=True, encoding="utf-8", errors="replace")
        ok, out = p.returncode == 0, p.stdout + p.stderr
    except OSError as e:
        ok, out = False, str(e)
    lines = [l for l in out.splitlines() if l.strip()]
    print("ok  " if ok else "FAIL", name, "-", f"{sum(l.startswith('ok ') for l in lines)} tests" if name == "simulator" and ok else lines[-1] if ok else "", flush=True)
    for l in lines:
        if ok and l.startswith("look: "): print("    ", l)
    if not ok:
        bad.append(name)
        print("\n".join(l for l in lines if not l.startswith("ok ")))
print("ALL GOOD" if not bad else "NOT GOOD: " + ", ".join(bad))
sys.exit(bool(bad))
