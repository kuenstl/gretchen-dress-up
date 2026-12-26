"""Helpers for tools/draw_art.py: the outline style, rough fur, and patterns for clothes."""
import math
import random
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "art_source"
LINE = "#4b2a1e"
RED, DARK_RED, WHITE, YELLOW = "#d8453b", "#a3352f", "#fffdf6", "#ffd95a"
GREEN, DARK_GREEN, LEAF = "#4c8a4a", "#2f6a35", "#74ab62"
WOOD, DARK_WOOD, LIGHT_WOOD = "#a4683a", "#6b4226", "#e2ad6e"
PINK, VIOLET, SKY, STEEL = "#f19bb4", "#9a6fc0", "#a9dcee", "#c9d3d8"
# The colours of the real Gretchen: slate back, silver sides, reddish beard and paws, light shaggy head.
BACK, COAT, CREAM, EAR = "#57535a", "#8f8b8c", "#dfa871", "#9a7a5c"
CROWN, STRAND, BRIDGE = "#c9b79f", "#efe5d6", "#403938"

_ids = 0


def svg(name, width, height, body):
    (OUT / f"{name}.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">\n'
        f'<g stroke-linecap="round" stroke-linejoin="round">\n{body}\n</g>\n</svg>\n')


def path(d, fill="none", stroke=LINE, width=11, extra=""):
    line = f' stroke="{stroke}" stroke-width="{width}"' if stroke else ""
    return f'<path d="{d}" fill="{fill}"{line} {extra}/>'


def circle(x, y, r, fill="none", stroke=LINE, width=11, extra=""):
    return ellipse(x, y, r, r, fill, stroke, width, extra)


def ellipse(x, y, rx, ry, fill="none", stroke=LINE, width=11, extra=""):
    line = f' stroke="{stroke}" stroke-width="{width}"' if stroke else ""
    return f'<ellipse cx="{x:g}" cy="{y:g}" rx="{rx:g}" ry="{ry:g}" fill="{fill}"{line} {extra}/>'


def rect(x, y, w, h, fill="none", stroke=LINE, width=11, r=0):
    line = f' stroke="{stroke}" stroke-width="{width}"' if stroke else ""
    return f'<rect x="{x:g}" y="{y:g}" width="{w:g}" height="{h:g}" rx="{r:g}" fill="{fill}"{line}/>'


def move(body, x=0, y=0, turn=0, scale=1, sx=None):
    size = f"{sx if sx is not None else scale} {scale}"
    return f'<g transform="translate({x:g} {y:g}) rotate({turn:g}) scale({size})">{body}</g>'


def shape(d, fill, inside="", width=11, stroke=LINE):
    """A filled shape with a pattern that ends exactly at its edge, and the outline on top."""
    global _ids
    _ids += 1
    clip = f"c{_ids}"
    return (f'<clipPath id="{clip}"><path d="{d}"/></clipPath>{path(d, fill, None)}'
            f'<g clip-path="url(#{clip})">{inside}</g>{path(d, "none", stroke, width)}')


def heart(x, y, size, fill=RED, stroke=LINE, width=8):
    s = size / 100
    d = (f"M{x:g} {y + 45 * s:g} C{x - 95 * s:g} {y - 20 * s:g} {x - 40 * s:g} {y - 75 * s:g} {x:g} {y - 25 * s:g} "
         f"C{x + 40 * s:g} {y - 75 * s:g} {x + 95 * s:g} {y - 20 * s:g} {x:g} {y + 45 * s:g}Z")
    return path(d, fill, stroke, width)


def flower(x, y, r, petals=WHITE, middle=YELLOW, count=6, width=6):
    out = ""
    for i in range(count):
        a = math.tau * i / count
        out += circle(x + math.cos(a) * r * .62, y + math.sin(a) * r * .62, r * .42, petals, LINE, width)
    return out + circle(x, y, r * .36, middle, LINE, width)


def star(x, y, r, fill=YELLOW, stroke=LINE, width=8, points=5, inner=.48, turn=-90):
    d = ""
    for i in range(points * 2):
        a = math.radians(turn + 180 * i / points)
        k = r if i % 2 == 0 else r * inner
        d += f"{'L' if d else 'M'}{x + math.cos(a) * k:.1f} {y + math.sin(a) * k:.1f}"
    return path(d + "Z", fill, stroke, width)


def bow(x, y, scale=1.0, fill=RED, dark=DARK_RED, turn=0, dots=False, tails=False):
    body = ""
    if tails:
        body += path("M-8 8 L-52 104 L-18 92 L4 116 L12 10Z M8 8 L52 104 L18 92 L-4 116 L-12 10Z", fill)
    body += path("M0 0 C-30 -62 -104 -62 -100 -4 C-98 48 -34 44 0 0Z M0 0 C30 -62 104 -62 100 -4 C98 48 34 44 0 0Z", fill)
    if dots:
        for dx, dy in [(-74, -22), (-56, 14), (-82, 12), (74, -22), (56, 14), (82, 12), (-46, -20), (46, -20)]:
            body += circle(dx, dy, 7, WHITE, None)
    else:
        body += path("M-72 -14 Q-50 -10 -34 -4 M72 -14 Q50 -10 34 -4", "none", dark, 8)
    return move(body + circle(0, 0, 22, fill), x, y, turn, scale)


def curve(points, closed=True, steps=24):
    """Smooth line through the points (Catmull-Rom), as many small points."""
    n = len(points)
    out = []
    for i in range(n if closed else n - 1):
        def at(k):
            return points[k % n] if closed else points[min(max(k, 0), n - 1)]
        p0, p1, p2, p3 = at(i - 1), at(i), at(i + 1), at(i + 2)
        for s in range(steps):
            t = s / steps
            out.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)
                             for a, b, c, d in zip(p0[:2], p1[:2], p2[:2], p3[:2])))
    if not closed:
        out.append(points[-1][:2])
    return out


def smooth(points, closed=True):
    dots = curve(points, closed)
    return "M" + "L".join(f"{x:.1f} {y:.1f}" for x, y in dots) + ("Z" if closed else "")


def fur(points, length=16, gap=36, lean=.7, seed=1, closed=True, wild=.35):
    """An outline of little tufts of hair. Clockwise points, so the tufts point outwards. lean > 0 follows the line."""
    rng = random.Random(seed)
    dots = curve(points, closed)
    if closed:
        dots.append(dots[0])
    # Even steps along the line.
    lengths = [0.0]
    for a, b in zip(dots, dots[1:]):
        lengths.append(lengths[-1] + math.dist(a, b))
    count = max(3, round(lengths[-1] / gap))
    marks, k = [], 0
    for i in range(count + 1):
        goal = lengths[-1] * i / count
        while k < len(lengths) - 2 and lengths[k + 1] < goal:
            k += 1
        t = (goal - lengths[k]) / max(lengths[k + 1] - lengths[k], 1e-6)
        marks.append((dots[k][0] + (dots[k + 1][0] - dots[k][0]) * t, dots[k][1] + (dots[k + 1][1] - dots[k][1]) * t))
    d = f"M{marks[0][0]:.1f} {marks[0][1]:.1f}"
    for a, b in zip(marks, marks[1:]):
        dx, dy = b[0] - a[0], b[1] - a[1]
        size = math.hypot(dx, dy) or 1
        tx, ty = dx / size, dy / size
        reach = length * rng.uniform(1 - wild, 1 + wild)
        push = gap * (.5 + lean * rng.uniform(.6, 1.1))
        tip = (a[0] + tx * push + ty * reach, a[1] + ty * push - tx * reach)
        mid = (a[0] + tx * push * .35 + ty * reach * .95, a[1] + ty * push * .35 - tx * reach * .95)
        back = (b[0] + ty * reach * .25, b[1] - tx * reach * .25)
        d += (f"Q{mid[0]:.1f} {mid[1]:.1f} {tip[0]:.1f} {tip[1]:.1f}Q{back[0]:.1f} {back[1]:.1f} {b[0]:.1f} {b[1]:.1f}")
    return d + ("Z" if closed else "")


def hairs(area, count, colour, angle, length=(18, 34), width=6, seed=1):
    """Short bent hairs inside a list of ellipses (x, y, rx, ry). angle in degrees, or a function of x and y."""
    rng = random.Random(seed)
    d = ""
    for _ in range(count):
        x, y, rx, ry = rng.choice(area)
        a, r = rng.uniform(0, math.tau), math.sqrt(rng.random())
        px, py = x + math.cos(a) * rx * r, y + math.sin(a) * ry * r
        turn = math.radians((angle(px, py) if callable(angle) else angle) + rng.uniform(-16, 16))
        size = rng.uniform(*length)
        ex, ey = px + math.cos(turn) * size, py + math.sin(turn) * size
        bend = size * .22
        d += f"M{px:.1f} {py:.1f}Q{(px + ex) / 2 - math.sin(turn) * bend:.1f} {(py + ey) / 2 + math.cos(turn) * bend:.1f} {ex:.1f} {ey:.1f}"
    return path(d, "none", colour, width)
