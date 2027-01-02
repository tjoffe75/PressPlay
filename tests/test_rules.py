"""Breaks each rule of tools/check_rules.py on purpose, in a copy, and sees that it is found.

Usage: python tests/test_rules.py
"""
import os, pathlib, shutil, sys, tempfile
ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import check_rules

# what is added to which file, and a word from the answer. None: nothing may be found.
BREAKS = [
    ("PressPlay/UI/Move.lua", "if InCombatLockdown() then return end", "Combat.Locked"),
    ("PressPlay/UI/SmallButtons.lua", 'b:SetAttribute("type1", "spell")', "Secure.Set"),
    ("PressPlay_Mage/UI/Travel.lua", 'b:SetAttribute("type1", "spell")', "Secure.Set"),
    ("PressPlay/UI/LookBar.lua", "t:SetVertexColor(1, 0, 0)", "Style.Paint"),
    ("PressPlay/UI/Settings.lua", 'local a = C_UnitAuras.GetPlayerAuraBySpellID(1)', "Core/Game.lua"),
    ("PressPlay/UI/BigButton.lua", 'f:SetScript("OnUpdate", go)', "every frame"),
    ("PressPlay/Core/GroupBuffs.lua", 'if class == "PRIEST" then go() end', "names a class"),
    ("PressPlay/Core/Needs.lua", "f:SetAlpha(1)", "nothing in Core draws"),
    ("PressPlay/Core/Copy.lua", 'local t = "Cast Arcane Intellect" -- x', "names a class"),
    ("PressPlay/Core/Copy.lua", "-- such as Polymorph, for a mage", None),
    ("PressPlay/Core/Copy.lua", 'local damage, image = "--", "x" -- a mage', None),
    ("PressPlay/Core/Trade.lua", "local x\n" * 600, "split it"),
    ("PressPlay/Core/Trade.lua", "local x\n" * 400, None), # only worth a look, see below
    ("PressPlay/Core/Trade.lua", "-- words\n\n" * 600, None),
    ("PressPlay/PressPlay.toc", "UI\\Gone.lua", "not there"),
    ("PressPlay/UI/Forgotten.lua", "local x", "never loaded"),
    ("PressPlay_Nobody/Priest.lua", "local x", "no .toc"),
    ("README.md", "someone" + "@" + "gmail.com", "private"),
]
SWAPS = [
    ("PressPlay_Mage/PressPlay_Mage.toc", "@project-version@", "v1", "the tag fills it in"),
    ("PressPlay_Mage/PressPlay_Mage.toc", "## Interface: ", "## Interface: 9", "same Interface"),
    ("PressPlay_Mage/PressPlay_Mage.toc", "## LoadOnDemand: 1", "", "LoadOnDemand"),
    (".pkgmeta", "  PressPlay/PressPlay_Mage: PressPlay_Mage", "", "no line for"),
]
bad = []


def expect(copy, name, text, word):
    path = copy / name
    old = path.read_text(encoding="utf-8") if path.exists() else None
    path.parent.mkdir(exist_ok=True)
    path.write_text(text(old or ""), encoding="utf-8")
    found = check_rules.check(copy)
    if (len(found) != 0) if word is None else not any(word in f for f in found):
        bad.append(f"{name}, want {word!r}: {found}")
    if old is not None: path.write_text(old, encoding="utf-8")
    else:
        path.unlink()
        if not any(path.parent.iterdir()): path.parent.rmdir()


with tempfile.TemporaryDirectory(prefix="play-rules-") as tmp:
    copy = pathlib.Path(tmp) / "play"
    shutil.copytree(ROOT, copy, ignore=shutil.ignore_patterns(".git", "dist", "shots", "Media", "__pycache__", "*.png", ".release"))
    if check_rules.check(copy): bad.append(f"the copy is not clean: {check_rules.check(copy)}")
    for name, line, word in BREAKS: expect(copy, name, lambda old, line=line: old + "\n" + line + "\n", word)
    for name, a, b, word in SWAPS:
        if a not in (copy / name).read_text(encoding="utf-8"): bad.append(f"{name}: {a!r} is not there to change")
        expect(copy, name, lambda old, a=a, b=b: old.replace(a, b), word)
    long = copy / "PressPlay/Core/Trade.lua"
    long.write_text("local x\n" * 400, encoding="utf-8")
    if not any("Trade.lua" in note for note in check_rules.notes(copy)): bad.append("a long file is not told about")
    (copy / "PressPlay/big.tga").write_bytes(os.urandom(200 * 1024))
    if not any("download" in note for note in check_rules.notes(copy)): bad.append("a big download is not told about")
print(f"rules are found: {len(BREAKS) + len(SWAPS) - len(bad)} of {len(BREAKS) + len(SWAPS)}", *bad, sep="\n  ")
sys.exit(bool(bad))
