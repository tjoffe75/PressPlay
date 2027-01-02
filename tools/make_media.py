"""Draws the addon's pictures (32-bit TGA). The logo is made in tools/icon. Usage: python tools/make_media.py"""
import math, pathlib, struct
OUT = pathlib.Path(__file__).resolve().parent.parent / "PressPlay" / "Media"
SS = 3

def write(name, size, shade):
    rows = bytearray()
    for y in range(size):
        for x in range(size):
            r = g = b = a = 0.0
            for j in range(SS):
                for i in range(SS):
                    px = ((x + (i + .5) / SS) / size) * 2 - 1
                    py = 1 - ((y + (j + .5) / SS) / size) * 2
                    c = shade(px, py)
                    if c:
                        r += c[0]; g += c[1]; b += c[2]; a += 1
            k = a or 1
            rows += bytes(int(round(v)) for v in (255 * b / k, 255 * g / k, 255 * r / k, 255 * a / SS ** 2))
    head = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, size, size, 32, 0x28)
    (OUT / (name + ".tga")).write_bytes(head + rows)

WHITE = (1, 1, 1)
def disc(x, y): return WHITE if math.hypot(x, y) <= .985 else None
def arc(n, r=.9, half=.055, gap=.085):
    def f(x, y):
        d = math.hypot(x, y)
        t = math.atan2(x, y) % (2 * math.pi)        # clockwise from the top
        if abs(d - r) > half: return None
        if n == 1: return WHITE
        return WHITE if gap <= t <= 2 * math.pi / n - gap else None
    return f
def arcs(x, y):
    """Two arcs in nine parts, left and right of the character. Shown 3:2, so y is made that much less."""
    y *= 2 / 3; a = math.degrees(math.atan2(y, abs(x)))
    top = math.degrees(math.asin(2 / 3 / .96))
    return WHITE if abs(math.hypot(x, y) - .95) <= .035 and abs(a) <= top and .6 < (a + top) % (2 * top / 9) else None
def seg(px, py, ax, ay, bx, by):
    t = max(0, min(1, ((px-ax)*(bx-ax)+(py-ay)*(by-ay)) / ((bx-ax)**2+(by-ay)**2)))
    return math.hypot(px-ax-t*(bx-ax), py-ay-t*(by-ay))
def check(x, y): return WHITE if min(seg(x,y,-.6,-.05,-.18,-.47), seg(x,y,-.18,-.47,.62,.45)) <= .1 else None
def travel(x, y):
    t = math.atan2(x, y) % (2 * math.pi); d = math.hypot(x, y)
    if d < .14: return WHITE
    return WHITE if t > math.pi / 2 and (abs(d-.82) < .085 or abs(d-.46) < .085) else None
def rounded(size, r, inner=None):
    """A box with round corners, drawn edge to edge. With inner: only an edge that thick."""
    def outside(x, y, k):
        px, py, half = abs(x) * size / 2, abs(y) * size / 2, size / 2 - k
        rr = max(r - k, 0)
        qx, qy = max(px - (half - rr), 0), max(py - (half - rr), 0)
        return px > half or py > half or math.hypot(qx, qy) > rr
    return lambda x, y: WHITE if not outside(x, y, 0) and (inner is None or outside(x, y, inner)) else None
def cross(x, y): return WHITE if min(seg(x,y,-.7,-.7,.7,.7), seg(x,y,-.7,.7,.7,-.7)) <= .12 else None
def down(x, y): return WHITE if min(seg(x,y,-.75,.35,0,-.4), seg(x,y,0,-.4,.75,.35)) <= .13 else None
def pencil(x, y):
    """Lying from the top right to the point at the bottom left."""
    along, across = (-x - y) / math.sqrt(2), abs(x - y) / math.sqrt(2)
    if -1.1 <= along <= -.78 or -.66 <= along <= .55: return WHITE if across <= .27 else None
    return WHITE if .55 < along <= 1.1 and across <= .27 * (1.1 - along) / .55 else None
def soft(name, size, alpha):
    """A white picture with a smooth alpha."""
    rows = bytearray()
    for y in range(size):
        for x in range(size):
            a = alpha(((x + .5) / size) * 2 - 1, ((y + .5) / size) * 2 - 1)
            rows += bytes((255, 255, 255, int(round(255 * max(0, min(1, a))))))
    (OUT / (name + ".tga")).write_bytes(struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, size, size, 32, 0x28) + rows)
def shadow(x, y):
    px, py = max(abs(x) * 32 - 8, 0), max(abs(y) * 32 - 8, 0)
    return .5 * max(0, 1 - math.hypot(px, py) / 24) ** 2 if px or py else .5
OUT.mkdir(exist_ok=True)
write("disc", 128, disc)
for n in range(1, 9): write(f"ring{n}", 256, arc(n))
write("gauge", 128, arc(1, .88, .1)); write("arcs", 256, arcs)
write("check", 64, check); write("travel", 64, travel)
write("cross", 64, cross); write("pencil", 32, pencil); write("down", 32, down)
for r in (6, 10, 16): write(f"round{r}", 2 * r + 4, rounded(2 * r + 4, r))
write("edge10", 24, rounded(24, 10, 2))
write("edge6", 16, rounded(16, 6, 1.5))
soft("shadow24", 64, shadow)
soft("glow", 64, lambda x, y: .6 * max(0, 1 - math.hypot(x, y)) ** .8)
