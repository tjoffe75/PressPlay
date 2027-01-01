"""Shows the text in tools/curseforge.md about as it looks on CurseForge: dist/page.html (stdlib only)."""
import html, pathlib, re
ROOT = pathlib.Path(__file__).resolve().parent.parent
text = (ROOT / "tools/curseforge.md").read_text(encoding="utf-8").split("<!-- start -->\n")[1]


def inline(s):
    s = html.escape(s, quote=False)
    s = re.sub(r"!\[(.*?)\]\((.*?)\)", lambda m: f'<img alt="{m[1]}" src="{m[2] if "://" in m[2] else "gallery/" + m[2]}">', s)
    s = re.sub(r"\[(.*?)\]\((.*?)\)", r'<a href="\2">\1</a>', s)
    return re.sub(r"`(.*?)`", r"<code>\1</code>", re.sub(r"\*\*(.*?)\*\*", r"<b>\1</b>", s))


def block(b):
    lines = b.split("\n")
    if b == "---": return "<hr>"
    if b.startswith("## "): return f"<h2>{inline(b[3:])}</h2>"
    if b.startswith("> "): return f"<blockquote>{inline(b[2:])}</blockquote>"
    for mark, tag in ((r"- ", "ul"), (r"\d+\. ", "ol")):
        if re.match(mark, b): return f"<{tag}>" + "".join(f"<li>{inline(re.sub('^' + mark, '', l))}</li>" for l in lines) + f"</{tag}>"
    return f"<p>{inline(b)}</p>"


STYLE = """body{background:#0d0d0d;color:#ccc;font:16px/1.6 Lato,Segoe UI,sans-serif;margin:0}main{max-width:836px;margin:24px auto;padding:0 16px}
img{width:100%;display:block}h2{color:#fff;margin:32px 0 8px}b,a{color:#fff}hr{border:0;border-top:1px solid #333;margin:32px 0}
blockquote{margin:16px 0;padding:12px 16px;border-left:4px solid #f16436;background:#1a1a1a}code{background:#222;padding:2px 6px}"""
body = "\n".join(block(b) for b in re.split(r"\n\n+", text.strip()))
(ROOT / "dist").mkdir(exist_ok=True)
(ROOT / "dist/page.html").write_text(f'<!doctype html><html lang="en"><meta charset="utf-8"><title>PressPlay</title><style>{STYLE}</style>'
    f'<main><img alt="Always prepared" src="gallery/1_ready.png">{body}</main></html>', encoding="utf-8")
