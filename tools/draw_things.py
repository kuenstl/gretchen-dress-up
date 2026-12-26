"""Tools for the bath, dirt and foam, presents, places and buttons."""
import math
import random
import re

from draw_lib import *

SCREEN = (1920, 1200)


def tools():
    """All tools are 320x400, handle down, and they work at their upper left or at the top."""
    s = (320, 400)
    grip = lambda c, y=210: path(f"M138 {y} H182 L190 372 Q160 392 130 372Z", c)
    pins = "".join(circle(x, y, 6, LINE, None) for y in range(58, 180, 27) for x in range(100 + (y // 27 % 2) * 14, 236, 28))
    svg("buerste", *s, grip(RED) + path("M160 16 C236 16 256 66 252 124 C248 184 210 218 160 218 C110 218 72 184 68 124 C64 66 84 16 160 16Z", RED)
        + path("M160 38 C216 38 230 76 228 122 C224 168 196 194 160 194 C124 194 96 168 92 122 C90 76 104 38 160 38Z", "#ffd9d2", LINE, 8) + pins + circle(160, 350, 9, WHITE, LINE, 7))
    teeth = "".join(path(f"M{x} 30 V126", "none", LINE, 17) + path(f"M{x} 30 V126", "none", "#5fb0c0", 5) for x in range(50, 290, 24))
    svg("kamm", *s, teeth + path("M30 116 H290 V176 Q290 190 270 190 H50 Q30 190 30 176Z", "#5fb0c0") + path("M60 146 H250", "none", "#a8dbe4", 11) + grip("#5fb0c0", 190))
    holes = "".join(circle(x, y, 7, LINE, None) for x, y in [(70, 90), (112, 78), (160, 74), (208, 78), (250, 90), (94, 112), (138, 104), (182, 104), (226, 112)])
    svg("brause", *s, path("M178 380 C150 330 150 250 160 180", "none", LINE, 62) + path("M178 380 C150 330 150 250 160 180", "none", STEEL, 40)
        + shape("M40 100 C40 40 280 40 280 100 C280 150 230 196 160 196 C90 196 40 150 40 100Z", STEEL, path("M40 100 C80 146 240 146 280 100 V40 H40Z", "#eef3f5", None)) + holes)
    svg("shampoo", *s, path("M70 170 C70 130 250 130 250 170 V340 Q250 384 206 384 H114 Q70 384 70 340Z", "#8fc97a") + path("M126 146 V106 H194 V146Z", WHITE) + path("M108 60 H212 V110 H108Z", WHITE)
        + path("M108 76 H60 Q44 76 44 96", "none", LINE, 34) + path("M108 76 H60 Q44 76 44 96", "none", WHITE, 14) + rect(92, 210, 136, 122, WHITE, LINE, 9, 18)
        + move(ellipse(0, 12, 24, 20, LINE, None) + circle(-28, -10, 11, LINE, None) + circle(-10, -26, 11, LINE, None) + circle(12, -26, 11, LINE, None) + circle(30, -8, 11, LINE, None), 160, 272, 0, 1.1))
    svg("handtuch", *s, shape("M40 70 C90 40 130 84 170 60 C210 40 250 70 284 60 L276 330 C230 360 200 320 160 344 C120 364 80 330 44 344Z", WHITE,
        path("M20 116 C90 90 130 134 170 110 C210 90 250 120 300 108 M20 296 C90 280 120 316 160 296 C200 276 230 310 300 288", "none", RED, 26)) + path("M110 130 C104 190 112 230 106 284 M210 120 C216 180 208 230 214 280", "none", "#d9d2c4", 9) + heart(160, 212, 70, RED))
    svg("foehn", *s, path("M150 190 L240 200 L226 362 Q196 386 162 364Z", "#e9608a") + circle(196, 270, 15, WHITE, LINE, 8) + shape("M46 60 L130 44 C250 30 300 70 300 124 C300 180 250 218 130 200 L46 184Z", PINK, path("M40 170 C140 190 260 190 310 130 V230 H40Z", "#d9789a", None))
        + path("M24 52 H60 V192 H24Z", "#5a6a72") + circle(224, 122, 34, WHITE, LINE, 9) + path("M206 122 H242 M224 104 V140", "none", "#d9789a", 9))
    svg("schere", *s, path("M176 210 L104 30 C86 60 92 130 148 226Z", STEEL) + path("M144 210 L216 30 C234 60 228 130 172 226Z", "#eef3f5") + path("M150 214 C140 250 130 270 120 280 M170 214 C180 250 190 270 200 280", "none", LINE, 34)
        + "".join(ellipse(x, 322, 44, 54, "none", LINE, 40) + ellipse(x, 322, 44, 54, "none", RED, 18) for x in (100, 220)) + circle(160, 204, 12, YELLOW, LINE, 7))
    svg("leckerli", *s, move(shape("M-70 -34 C-120 -80 -150 -20 -112 0 C-150 20 -120 80 -70 34 H70 C120 80 150 20 112 0 C150 -20 120 -80 70 -34Z", "#d99a5b", path("M-80 -14 H60", "none", "#f0c48c", 12))
        + "".join(circle(x, y, 6, DARK_WOOD, None) for x, y in [(-40, 10), (0, 16), (40, 8), (20, -12)]), 160, 200, -28, 1.05))


def care():
    """Small things on her fur. They are scattered by the game."""
    rng = random.Random(5)
    edge = "M22 112 C14 84 8 60 22 30 C34 50 40 58 46 66 C44 40 52 20 72 6 C76 30 80 46 86 62 C94 46 108 34 128 28 C124 56 130 84 120 112"
    for name, main, light, dark in (("zottel_dunkel", BACK, "#8d8a92", "#37343a"), ("zottel_silber", COAT, "#c4bfbd", "#6b676b"), ("zottel_rot", CREAM, "#f8d9b4", "#b67c43"), ("zottel_kopf", CROWN, STRAND, "#9d8a72"), ("zottel_ohr", EAR, "#cdb394", "#6b5039")):
        tuft = path(edge + " C110 142 34 142 22 118Z", main, None) + path(edge, "none", LINE, 9)
        # The lower edge has no line, so the tuft grows out of the fur.
        tuft += path("M40 104 C36 84 34 70 32 58 M72 104 C70 74 72 50 74 32 M104 104 C108 84 112 70 116 52", "none", dark, 6) + path("M56 110 C54 96 54 88 54 80 M90 110 C92 96 94 88 96 80", "none", light, 6)
        svg(name, 144, 144, tuft)
    for i, seed in enumerate((3, 8, 12), 1):
        rng.seed(seed)
        points = []
        for k in range(11):
            a = math.tau * k / 11
            r = rng.uniform(66, 84) if k % 2 else rng.uniform(54, 62)
            points.append((100 + math.cos(a) * r, 100 + math.sin(a) * r))
        blot = path(smooth(points), "#5a4632", "#443322", 7) + ellipse(82, 80, 20, 11, "#7a624a", None)
        blot += "".join(circle(100 + math.cos(a) * 88, 100 + math.sin(a) * 88, rng.uniform(5, 9), "#5a4632", None) for a in (rng.uniform(0, 6) for _ in range(3)))
        svg(f"gatsch_{i}", 200, 200, blot)
    bubble = lambda x, y, r: circle(x, y, r, "#ffffff", "#a9cfdc", 6) + path(f"M{x - r * .5:.0f} {y - r * .1:.0f} Q{x - r * .4:.0f} {y - r * .55:.0f} {x:.0f} {y - r * .55:.0f}", "none", "#d5ecf3", 7)
    svg("schaum_1", 200, 200, bubble(64, 118, 46) + bubble(140, 124, 42) + bubble(100, 74, 50) + bubble(100, 134, 36))
    svg("schaum_2", 200, 200, bubble(130, 84, 44) + bubble(70, 88, 38) + bubble(100, 130, 48) + bubble(56, 136, 24))
    svg("seifenblase", 120, 120, circle(60, 60, 50, "#dff4fa", "#a9cfdc", 6, 'fill-opacity=".45"') + path("M32 52 Q36 30 58 26", "none", "#fff", 9))
    svg("tropfen", 80, 110, path("M40 10 C54 40 70 52 70 72 A30 30 0 0 1 10 72 C10 52 26 40 40 10Z", "#8fd0e6", "#4f8fa8", 7) + path("M26 74 Q28 86 40 88", "none", "#fff", 7))
    svg("blatt_1", 160, 160, path("M80 148 V60", "none", LINE, 20) + path("M80 128 C20 130 10 70 40 30 C60 40 72 30 80 8 C88 30 100 40 120 30 C150 70 140 130 80 128Z", "#d98a3a") + path("M80 128 V44 M80 100 L52 74 M80 100 L108 74", "none", "#8a4f1c", 7))
    svg("blatt_2", 160, 160, path("M34 140 C30 60 80 16 140 20 C146 90 100 136 34 140Z", "#8aa648") + path("M24 150 C60 110 90 80 124 40 M70 100 L66 70 M92 76 L118 80", "none", "#566e24", 7))
    spikes = "".join(path(f"M80 80 L{80 + math.cos(a) * 68:.0f} {80 + math.sin(a) * 68:.0f}", "none", LINE, 9) for a in [math.tau * k / 16 for k in range(16)])
    svg("klette", 160, 160, spikes + circle(80, 80, 42, "#7f8a4a") + "".join(path(f"M{x} {y} l8 8 l8 -8", "none", "#525b2a", 6) for x, y in [(58, 62), (82, 62), (70, 84), (94, 84), (54, 98), (80, 102)]))
    svg("zweigerl", 180, 160, path("M20 134 C70 100 110 70 160 26 M84 92 L80 46 M112 68 L146 78", "none", LINE, 26) + path("M20 134 C70 100 110 70 160 26 M84 92 L80 46 M112 68 L146 78", "none", WOOD, 9))
    svg("herz", 120, 120, heart(60, 70, 88, "#ee6f86", LINE, 8))
    svg("funkeln", 128, 128, path("M64 8 C70 46 82 58 120 64 C82 70 70 82 64 120 C58 82 46 70 8 64 C46 58 58 46 64 8Z", YELLOW, LINE, 8))
    svg("schein", 128, 128, path("M64 14 C68 50 78 60 114 64 C78 68 68 78 64 114 C60 78 50 68 14 64 C50 60 60 50 64 14Z", "#fff", None))
    svg("luft", 200, 60, path("M14 30 C50 6 80 54 116 30 S170 14 186 26", "none", "#fff", 12, 'opacity=".9"'))
    svg("haarschnipsel", 80, 50, path("M10 12 C24 20 30 34 28 42 M34 8 C46 18 52 30 50 42 M58 10 C68 18 72 28 72 38", "none", "#9d8a72", 9))
    # Hair that has grown too long, on the head picture.
    long_ = path(fur([(214, 330), (270, 296), (336, 322), (344, 400), (320, 448), (276, 456), (232, 440), (212, 390)], 20, 30, .2, 91), CROWN, LINE, 9)
    long_ += hairs([(278, 372, 44, 52)], 18, STRAND, 98, (30, 54), 7, seed=92) + hairs([(278, 372, 44, 52)], 12, "#9d8a72", 98, (28, 48), seed=95)
    svg("franse_links", 720, 760, long_)
    svg("franse_rechts", 720, 760, move(long_, 720, 0, 0, 1, -1))
    beard = path(fur([(300, 620), (420, 620), (450, 680), (420, 736), (366, 744), (310, 738), (272, 684)], 14, 30, .2, 93), CREAM, LINE, 10) + path("M296 640 C300 606 420 606 424 640Z", CREAM, None)
    beard += hairs([(360, 670, 50, 34)], 18, "#b67c43", 90, (26, 46), seed=94)
    svg("franse_bart", 720, 760, beard)


def presents():
    svg("packerl", 420, 420, shape("M50 170 H370 V384 H50Z", RED, "".join(circle(x + (y // 52 % 2) * 34, y, 10, WHITE, None) for y in range(196, 400, 52) for x in range(40, 400, 68)) + path("M210 160 V400", "none", LINE, 70) + path("M210 160 V400", "none", GREEN, 50)))
    svg("packerl_deckel", 420, 420, shape("M30 110 H390 V186 H30Z", RED, path("M210 90 V200", "none", LINE, 70) + path("M210 90 V200", "none", GREEN, 50)) + bow(210, 92, 1.15, GREEN, DARK_GREEN))


def scene(name, body):
    svg(name, *SCREEN, body)


FLAG = path("M0 0 V-190", "none", LINE, 11) + '<rect x="5" y="-188" width="130" height="84" fill="#fff"/>' + path("M5 -188 H135 V-160 H5Z M5 -132 H135 V-104 H5Z", RED, None) + rect(5, -188, 130, 84, "none", LINE, 7)


def mountains(y, snow=True, colour="#7fa6a8", dark="#6d9396"):
    out = path(f"M-20 {y} L240 {y - 330} L330 {y - 240} L560 {y - 500} L830 {y - 190} L1010 {y - 380} L1240 {y - 120} L1480 {y - 440} L1700 {y - 210} L1830 {y - 330} L1960 {y - 190} V{y + 40} H-20Z", colour, None)
    out += path(f"M560 {y - 500} L830 {y - 190} L760 {y} H620Z M1480 {y - 440} L1700 {y - 210} L1640 {y} H1500Z M240 {y - 330} L330 {y - 240} L300 {y} H250Z", dark, None)
    if snow:
        out += path(f"M560 {y - 500} L474 {y - 402} L510 {y - 372} L548 {y - 412} L584 {y - 366} L622 {y - 408} L646 {y - 400}Z M1480 {y - 440} L1398 {y - 330} L1440 {y - 306} L1474 {y - 344} L1508 {y - 304} L1540 {y - 336} L1570 {y - 346}Z M1010 {y - 380} L950 {y - 314} L984 {y - 292} L1012 {y - 320} L1040 {y - 294} L1070 {y - 312}Z", "#fff", None)
    return out


def tree(x, y, size=1.0, snow=False):
    c = "#3f7a4a"
    body = path("M-16 0 H16 V-50 H-16Z", WOOD, LINE, 9)
    for w, top_, low in ((104, -190, -40), (84, -270, -130), (60, -340, -210)):
        body += path(f"M0 {top_ - 20} L{w} {low} Q0 {low + 24} {-w} {low}Z", c, LINE, 9)
        if snow:
            body += path(f"M0 {top_ - 14} L{w * .52:.0f} {top_ + (low - top_) * .46:.0f} L{w * .2:.0f} {top_ + (low - top_) * .36:.0f} L0 {top_ + (low - top_) * .5:.0f} L{-w * .2:.0f} {top_ + (low - top_) * .36:.0f} L{-w * .52:.0f} {top_ + (low - top_) * .46:.0f}Z", "#fff", None)
    return move(body, x, y, 0, size)


def hut(x, y, size=1.0, snow=False):
    body = path("M-130 0 V-120 H130 V0Z", WOOD) + path("M-122 -40 H122 M-122 -80 H122", "none", DARK_WOOD, 6) + path("M-170 -110 L0 -230 L170 -110Z", "#fff" if snow else DARK_WOOD)
    for wx in (-76, 76):
        body += rect(wx - 28, -92, 56, 50, "#ffe9a0", LINE, 8) + path(f"M{wx} -92 V-42", "none", LINE, 6) + path(f"M{wx - 34} -34 H{wx + 34}", "none", RED, 16)
    return move(body + path("M-22 0 V-74 H22 V0Z", GREEN, LINE, 8) + heart(0, -44, 24, WHITE, None), x, y, 0, size)


def snowflakes(count, height, seed):
    rng = random.Random(seed)
    return "".join(circle(rng.uniform(0, 1920), rng.uniform(0, height), rng.uniform(5, 14), "#fff", None) for _ in range(count))


def places():
    # --- Her room
    wall = rect(0, 0, 1920, 850, "#f8d773", None) + "".join(path(f"M{x} 0 V850", "none", "#f3cb5c", 26) for x in range(60, 1920, 120))
    wood = rect(0, 850, 1920, 350, LIGHT_WOOD, None) + "".join(path(f"M0 {y} H1920", "none", "#cf9455", 6) for y in (930, 1020, 1112)) + "".join(path(f"M{x} {y} v{h}", "none", "#cf9455", 6) for x, y, h in [(300, 856, 74), (900, 930, 90), (1500, 856, 74), (500, 1020, 92), (1300, 1020, 92), (200, 1112, 88), (1000, 1112, 88), (1700, 930, 90)])
    board = rect(-10, 812, 1940, 44, WHITE, LINE, 9)
    window = rect(130, 150, 470, 380, SKY, None) + f'<svg x="130" y="150" width="470" height="380" viewBox="380 160 900 728">{mountains(720)}<rect x="0" y="690" width="1920" height="300" fill="#7cb95a"/></svg>'
    window += rect(130, 150, 470, 380, "none", WHITE, 30) + path("M365 150 V530 M130 340 H600", "none", WHITE, 16) + rect(112, 132, 506, 416, "none", LINE, 9)
    window += path("M90 110 H640 V150 H90Z", WOOD) + shape("M100 140 C110 300 110 440 90 560 H190 C230 420 230 280 224 140Z", RED, "".join(circle(x + (y // 50 % 2) * 26, y, 8, WHITE, None) for y in range(170, 580, 50) for x in range(90, 240, 52))) + shape("M630 140 C620 300 620 440 640 560 H540 C500 420 500 280 506 140Z", RED, "".join(circle(x + (y // 50 % 2) * 26, y, 8, WHITE, None) for y in range(170, 580, 50) for x in range(490, 650, 52)))
    pic = lambda x, y, inner: rect(x, y, 210, 170, WHITE, LINE, 10) + rect(x + 20, y + 20, 170, 130, SKY, LINE, 7) + inner
    pictures = pic(740, 250, f'<svg x="760" y="270" width="170" height="130" viewBox="1210 190 170 130">{path("M1200 330 L1280 220 L1400 330Z", "#7fa6a8", None)}{path("M1200 330 V300 Q1290 270 1400 300 V330Z", "#7cb95a", None)}</svg>') + pic(1090, 270, heart(1195, 358, 80))
    basket = path("M1290 890 C1290 760 1350 730 1450 724 H1690 C1790 730 1850 760 1850 890Z", "#b97b45") + ellipse(1570, 780, 230, 52, "#f4d7dd") + shape("M1284 800 C1360 850 1780 850 1856 800 V880 Q1846 926 1790 930 H1350 Q1294 926 1284 880Z", WOOD, "".join(path(f"M{x} 790 l60 150 M{x + 60} 790 l-60 150", "none", "#c98a50", 9) for x in range(1250, 1880, 60))) + rect(1478, 852, 184, 58, WHITE, LINE, 8, 14) + move(ellipse(0, 12, 24, 20, LINE, None) + circle(-28, -10, 11, LINE, None) + circle(-10, -26, 11, LINE, None) + circle(12, -26, 11, LINE, None) + circle(30, -8, 11, LINE, None), 1570, 884, 0, .8)
    rug = ellipse(800, 1050, 640, 116, GREEN) + ellipse(800, 1050, 590, 96, "none", LEAF, 14) + ellipse(800, 1050, 540, 78, "none", WHITE, 7, 'stroke-dasharray="26 26"')
    ball = shape("M1690 1080 m-60 0 a60 60 0 1 0 120 0 a60 60 0 1 0 -120 0Z", RED, path("M1610 1080 H1770", "none", WHITE, 34))
    scene("ort_zimmer", wall + pictures + window + board + wood + move(basket, 60, 210, 0, .76) + rug + ball)

    # --- The bathroom
    tiles = rect(0, 0, 1920, 860, "#e9f4ef", None) + "".join(rect(x, y, 150, 134, "#cfe9dc" if (x // 160 * 7 + y // 144 * 3) % 5 else "#bfe0d0", None, 0, 10) for y in range(6, 860, 144) for x in range(4, 1920, 160))
    border = path("M0 142 H1920", "none", RED, 22)
    floor = rect(0, 860, 1920, 340, "#a9c9bd", None) + "".join(path(f"M{960 + (x - 960) * .62:.0f} 860 L{x} 1200", "none", "#92b5a8", 7) for x in range(-1200, 3200, 200)) + path("M0 960 H1920 M0 1080 H1920", "none", "#92b5a8", 7) + path("M0 860 H1920", "none", LINE, 9)
    rail = path("M1530 300 H1870", "none", LINE, 24) + path("M1530 300 H1870", "none", STEEL, 9) + shape("M1580 296 H1720 V560 H1580Z", WHITE, path("M1570 500 H1740", "none", RED, 34)) + shape("M1740 296 H1836 V500 H1740Z", LEAF, path("M1730 450 H1850", "none", WHITE, 20))
    scene("ort_bad", tiles + border + floor + move(rail, -1490))
    tub = shape("M40 60 H1480 C1470 200 1420 300 1330 312 H190 C100 300 50 200 40 60Z", WHITE, path("M30 280 C400 330 1100 330 1490 280 V330 H30Z", "#dfe8e6", None) + path("M100 120 C110 190 140 240 180 260", "none", "#dfe8e6", 14))
    tub = path("M300 300 L260 360 M1220 300 L1260 360", "none", LINE, 58) + path("M300 300 L260 360 M1220 300 L1260 360", "none", YELLOW, 34) + tub + rect(16, 24, 1488, 56, WHITE, LINE, 11, 28) + "".join(heart(x, 122, 48, RED) for x in (520, 760, 1000))
    svg("wanne", 1520, 400, tub)

    # --- Outside
    sky = rect(0, 0, 1920, 1200, SKY, None)
    cloud = lambda x, y, k: move(path("M-120 30 C-160 30 -160 -30 -110 -34 C-100 -90 -20 -100 6 -60 C50 -96 120 -60 110 -20 C160 -16 156 30 116 30Z", "#fff", None), x, y, 0, k)
    grass = path("M0 760 C400 680 900 760 1300 710 S1760 700 1920 730 V1200 H0Z", "#8cc868", None) + path("M0 860 C500 800 1300 880 1920 820 V1200 H0Z", "#7cb95a", None)
    blades = path("".join(f"M{x} {y} l-8 -26 M{x} {y} l2 -34 M{x} {y} l14 -24" for x, y in [(90, 960), (300, 1130), (560, 1170), (820, 1140), (1160, 1165), (1420, 1120), (1660, 1010), (1840, 1140), (1780, 900)]), "none", "#5d9a40", 7)
    blooms = "".join(flower(x, y, r, c, m, 6, 5) for x, y, r, c, m in [(150, 1080, 30, WHITE, YELLOW), (420, 1150, 26, PINK, YELLOW), (700, 1160, 28, YELLOW, WHITE), (1040, 1150, 26, WHITE, YELLOW), (1300, 1160, 30, PINK, YELLOW), (1560, 1100, 28, WHITE, YELLOW), (1790, 1060, 30, YELLOW, WHITE), (60, 900, 20, PINK, YELLOW), (1860, 930, 20, WHITE, YELLOW), (1700, 860, 16, PINK, YELLOW)])
    scene("ort_wiese", sky + circle(1650, 170, 84, YELLOW, None) + cloud(330, 170, 1.2) + cloud(1180, 130, .9) + mountains(760) + grass + hut(1560, 830, 1.0) + tree(150, 800, .9) + tree(290, 780, .7) + tree(1810, 800, .8) + blades + blooms)

    snow_ = path("M0 760 C400 690 900 770 1300 720 S1760 710 1920 740 V1200 H0Z", "#eaf4f8", None) + path("M0 880 C500 820 1300 900 1920 840 V1200 H0Z", "#fff", None)
    flakes = snowflakes(60, 800, 2)
    man = circle(0, 0, 96, "#fff") + circle(0, -140, 72, "#fff") + circle(0, -248, 54, "#fff") + path("M-48 -292 H48 M-34 -296 V-360 H34 V-296Z", "#3b3230") + circle(-18, -258, 6, LINE, None) + circle(18, -258, 6, LINE, None) + path("M0 -246 L52 -236 L0 -230Z", "#f08a3a", LINE, 7) + path("M-20 -218 Q0 -206 20 -218", "none", LINE, 7) + path("M-52 -200 Q0 -176 52 -200", "none", LINE, 38) + path("M-52 -200 Q0 -176 52 -200", "none", RED, 18) + path("M-70 -150 L-140 -210 M70 -150 L140 -200", "none", LINE, 12) + "".join(circle(0, y, 8, LINE, None) for y in (-160, -126, -20, 20))
    scene("ort_schnee", rect(0, 0, 1920, 1200, "#a8c9e0", None) + mountains(770, True, "#c9dbe6", "#b4cbd9") + snow_ + tree(160, 830, 1.1, True) + tree(330, 800, .8, True) + tree(1800, 820, 1.0, True) + hut(1460, 800, .8, True) + move(man, 1700, 1010, 0, .95) + flakes)

    waves = path("".join(f"M{x} {y} q22 -16 44 0 t44 0" for x, y in [(120, 760), (420, 800), (860, 750), (1240, 790), (1560, 760), (1720, 820), (640, 830), (260, 850), (1040, 850)]), "none", "#fff", 8, 'opacity=".8"')
    pier = rect(-20, 900, 1960, 320, LIGHT_WOOD, None) + "".join(path(f"M{960 + (x - 960) * .8:.0f} 900 L{x} 1200", "none", "#b97f45", 9) for x in range(-560, 2500, 150)) + path("M-20 900 H1940", "none", LINE, 11)
    boat = path("M-170 0 H170 L120 70 H-120Z", RED) + path("M-160 24 H160", "none", WHITE, 14) + path("M0 -8 V-250", "none", LINE, 13) + path("M16 -240 L150 -40 H16Z", WHITE) + path("M-16 -210 L-120 -40 H-16Z", WHITE)
    duck = path("M-70 0 C-70 50 70 50 80 -10 C60 0 40 -6 30 -20 C40 -70 -20 -80 -26 -36 C-28 -16 -50 -26 -70 0Z", YELLOW) + circle(2, -44, 6, LINE, None) + path("M26 -42 L62 -36 L28 -24Z", "#f08a3a", LINE, 7)
    post = path("M-24 0 V-130 H24 V0Z", WOOD) + path("M-30 -130 H30", "none", RED, 26)
    scene("ort_see", sky + circle(240, 160, 84, YELLOW, None) + cloud(700, 140, 1.1) + cloud(1500, 200, 1.2) + mountains(620) + path("M0 620 C300 560 600 610 900 590 S1600 560 1920 610 V700 H0Z", "#6fae5c", None) + tree(1330, 640, .5) + tree(1420, 640, .4) + hut(1580, 640, .55)
        + rect(0, 640, 1920, 300, "#6cc0d8", None) + waves + move(boat, 420, 730, 0, .8) + move(duck, 1250, 830, 0, .8) + pier + move(post, 90, 930, 0, 1.2) + move(post, 1830, 930, 0, 1.2))

    wheel = "".join(path(f"M0 0 L{math.cos(a) * 340:.0f} {math.sin(a) * 340:.0f}", "none", "#8e3a34", 7) for a in [math.tau * k / 24 for k in range(24)])
    wheel = circle(0, 0, 340, "none", LINE, 30) + circle(0, 0, 340, "none", RED, 13) + circle(0, 0, 250, "none", "#8e3a34", 9) + wheel + circle(0, 0, 34, YELLOW)
    for k in range(12):
        a = math.tau * (k + .5) / 12
        x, y = math.cos(a) * 340, math.sin(a) * 340
        wheel += rect(x - 42, y - 24, 84, 60, RED, LINE, 9, 8) + rect(x - 28, y - 10, 24, 22, "#ffe9a0", LINE, 5) + rect(x + 4, y - 10, 24, 22, "#ffe9a0", LINE, 5)
    legs = path("M0 0 L-190 470 M0 0 L190 470", "none", LINE, 40) + path("M0 0 L-190 470 M0 0 L190 470", "none", STEEL, 20)
    stall = path("M-150 0 V-190 H150 V0Z", WHITE) + path("M-150 0 V-80 H150 V0Z", GREEN) + shape("M-180 -190 L-150 -270 H150 L180 -190 Q150 -160 120 -190 Q90 -160 60 -190 Q30 -160 0 -190 Q-30 -160 -60 -190 Q-90 -160 -120 -190 Q-150 -160 -180 -190Z", WHITE, "".join(path(f"M{x} -290 V-150", "none", RED, 34) for x in range(-150, 190, 68))) + heart(0, -124, 52, "#9a5a34")
    chest = lambda x, y, k: move(path("M-20 0 H20 V-120 H-20Z", WOOD, LINE, 9) + path(smooth([(0, -330), (90, -300), (140, -210), (90, -120), (0, -100), (-90, -120), (-140, -210), (-90, -300)]), "#6fae5c", LINE, 10) + "".join(path(f"M{px} {py} v-34 M{px - 12} {py - 8} h24", "none", "#fff", 11) for px, py in [(-60, -200), (0, -250), (60, -190), (10, -150)]), x, y, 0, k)
    balloons = "".join(path(f"M{x} {y + 50} Q{x + 6} {y + 120} 1500 700", "none", LINE, 5) + ellipse(x, y, 42, 52, c, LINE, 9) for x, y, c in [(1440, 470, RED), (1510, 430, YELLOW), (1576, 480, GREEN)])
    pave = rect(0, 830, 1920, 370, "#e8d6b4", None) + path("M0 830 H1920", "none", LINE, 9) + "".join(ellipse((i * 431) % 1920, 870 + (i * 97) % 310, 26, 9, "#d5bf96", None) for i in range(34))
    scene("ort_prater", rect(0, 0, 1920, 1200, "#bfe3ee", None) + cloud(200, 170, 1.1) + cloud(1250, 120, .9) + path("M0 720 C300 660 700 700 1000 670 S1700 650 1920 700 V840 H0Z", "#8cc868", None) + move(legs + wheel, 620, 384, 0, 1) + chest(110, 836, 1.3) + chest(1130, 836, 1.05) + move(stall, 1500, 834, 0, 1.2) + move(balloons, 0, 20) + chest(1830, 836, 1.3) + pave)

    night = rect(0, 0, 1920, 1200, "#34466e", None) + "".join(circle((i * 353) % 1920, (i * 149) % 460, 4 + i % 3 * 2, "#fff4c8", None) for i in range(46))
    house = lambda x, w, h, c: path(f"M{x} 830 V{830 - h} L{x + w / 2} {830 - h - 110} L{x + w} {830 - h} V830Z", c) + "".join(rect(x + w * .18 + i * w * .37, 830 - h + 30 + j * 120, w * .26, 70, "#ffe08a", LINE, 7, 6) for i in range(2) for j in range(2)) + path(f"M{x - 10} {830 - h} L{x + w / 2} {830 - h - 118} L{x + w + 10} {830 - h}", "none", "#fff", 22)
    shop = lambda c: path("M-160 0 V-200 H160 V0Z", WOOD) + rect(-126, -176, 252, 100, "#ffe08a", LINE, 8) + path("M-170 0 V-76 H170 V0Z", c) + path("M-200 -196 L0 -300 L200 -196Z", "#fff")
    toys = "".join(circle(x, -102, 18, c, LINE, 6) for x, c in ((-96, RED), (-54, GREEN), (54, YELLOW), (96, RED))) + heart(0, -104, 46, "#9a5a34", LINE, 7)
    lights = path("M-20 210 Q240 330 480 220 T960 220 T1440 220 T1940 210", "none", LINE, 8) + "".join(circle(x, y, 17, c, LINE, 6) for x, y, c in [(i * 120 + 60, 254 + (24 if i % 4 in (1, 2) and i % 8 < 4 else -30 if i % 8 >= 4 else 0), [YELLOW, RED, WHITE, GREEN][i % 4]) for i in range(16)])
    big = tree(0, 0, 1.9) + "".join(circle(x, y, 19, c, LINE, 6) for x, y, c in [(-100, -140, RED), (0, -110, YELLOW), (96, -150, RED), (-60, -270, YELLOW), (56, -300, RED), (0, -390, WHITE), (-30, -500, RED), (34, -470, YELLOW)]) + star(0, -690, 62)
    ground = path("M0 830 C500 800 1300 850 1920 820 V1200 H0Z", "#eaf2f8", None) + path("M0 960 C500 920 1300 990 1920 940 V1200 H0Z", "#fff", None)
    scene("ort_markt", night + house(40, 260, 300, "#d9a05a") + house(300, 230, 240, "#c97b6a") + house(1080, 260, 330, "#d9a05a") + house(1690, 260, 280, "#c97b6a") + ground + move(shop(RED) + toys, 480, 880, 0, 1.15) + move(shop(GREEN) + toys, 1500, 880, 0, 1.15) + move(big, 990, 890, 0, .98)
        + snowflakes(70, 1200, 3))


def symbols():
    s = (256, 256)
    g = lambda name, body: svg(f"symbol_{name}", *s, body)
    g("haus", path("M50 124 V222 H206 V124 L128 48Z", "#fff", LINE, 13) + path("M24 134 L128 34 L232 134", "none", LINE, 34) + path("M24 134 L128 34 L232 134", "none", RED, 16) + rect(104, 150, 48, 72, LIGHT_WOOD, LINE, 10, 8))
    g("vorlesen", path("M30 100 H78 L136 48 V208 L78 156 H30Z", WHITE, LINE, 13) + path("M168 96 Q190 128 168 160 M196 68 Q236 128 196 188", "none", LINE, 14))
    g("zurueck", path("M224 100 H128 V48 L32 128 L128 208 V156 H224Z", WHITE, LINE, 14))
    g("weiter", path("M32 100 H128 V48 L224 128 L128 208 V156 H32Z", WHITE, LINE, 14))
    g("wanne", path("M66 116 V64 Q66 34 96 34 Q124 34 124 60", "none", LINE, 30) + path("M66 116 V64 Q66 34 96 34 Q124 34 124 60", "none", STEEL, 9) + circle(160, 84, 24, "#fff", "#7fb6c8", 8) + circle(200, 98, 17, "#fff", "#7fb6c8", 8) + circle(128, 98, 15, "#fff", "#7fb6c8", 8) + path("M76 208 L66 232 M180 208 L190 232", "none", LINE, 20) + path("M26 118 H230 C228 178 206 212 176 212 H80 C50 212 28 178 26 118Z", WHITE, LINE, 13) + heart(128, 164, 46, RED, LINE, 8))
    g("kasten", rect(40, 26, 176, 196, WOOD, LINE, 13, 12) + rect(58, 46, 66, 156, LIGHT_WOOD, LINE, 9) + rect(132, 46, 66, 156, LIGHT_WOOD, LINE, 9) + heart(91, 96, 38, RED, LINE, 7) + heart(165, 96, 38, RED, LINE, 7) + circle(112, 134, 7, YELLOW, LINE, 6) + circle(144, 134, 7, YELLOW, LINE, 6) + path("M62 222 V238 M194 222 V238", "none", LINE, 18))
    g("album", path("M40 40 H200 Q216 40 216 56 V216 H56 Q40 216 40 200Z", RED, LINE, 13) + rect(76, 74, 112, 100, WHITE, LINE, 9) + path("M84 166 L118 118 L140 144 L156 128 L180 166Z", LEAF, LINE, 7) + circle(158, 100, 10, YELLOW, LINE, 6))
    g("foto", path("M92 74 L108 44 H164 L180 74Z", STEEL, LINE, 12) + rect(28, 72, 200, 140, WHITE, LINE, 13, 24) + path("M34 114 H222", "none", RED, 16) + circle(134, 146, 48, "#5a6a72", LINE, 12) + circle(134, 146, 26, SKY, LINE, 8) + circle(200, 96, 9, YELLOW, LINE, 6))
    g("fertig", path("M50 134 L104 190 L208 70", "none", LINE, 52) + path("M50 134 L104 190 L208 70", "none", "#6dbb4a", 28))
    g("erwachsene", circle(94, 70, 38, "#f3c39c", LINE, 11) + path("M34 226 C34 150 60 126 94 126 C128 126 154 150 154 226Z", GREEN, LINE, 12) + circle(178, 124, 28, "#f3c39c", LINE, 11) + path("M132 226 C132 180 150 164 178 164 C206 164 226 180 226 226Z", RED, LINE, 12))
    g("kopf", shape("M46 172 C46 70 210 70 210 172Z", RED, path("M88 90 V180 M128 70 V180 M168 90 V180", "none", DARK_RED, 7), 12) + rect(32, 160, 192, 46, WHITE, LINE, 12, 20) + circle(128, 70, 26, WHITE, LINE, 11))
    g("brille", path("M26 104 L14 84 M230 104 L242 84 M112 122 Q128 108 144 122", "none", LINE, 15) + circle(70, 134, 46, "#3a4a55", LINE, 13) + circle(186, 134, 46, "#3a4a55", LINE, 13) + path("M52 138 L72 112 M168 138 L188 112", "none", "#fff", 9))
    g("hals", bow(128, 124, 1.12, RED, DARK_RED, 0, dots=True))
    g("koerper", shape("M84 40 Q128 74 172 40 L236 82 L206 128 L184 114 V218 H72 V114 L50 128 L20 82Z", GREEN, path("M60 150 H200", "none", WHITE, 20), 13) + heart(128, 112, 44, WHITE, LINE, 7))
    g("pfoten", path("M70 36 H160 L154 140 C214 146 234 170 230 206 H64 C56 150 64 90 70 36Z", "#4f9fb0", LINE, 13) + path("M56 204 H238 V226 H56Z", "#33707e", LINE, 10) + path("M74 66 H156", "none", WHITE, 14))
    g("ort", rect(24, 40, 208, 176, SKY, LINE, 13, 14) + f'<svg x="30" y="46" width="196" height="164" viewBox="30 46 196 164">{path("M20 180 L92 84 L140 150 L170 118 L240 190 V220 H20Z", "#7fa6a8", None)}{path("M92 84 L70 114 L84 122 L94 112 L106 122 L114 114Z", "#fff", None)}{path("M20 176 Q120 140 240 180 V220 H20Z", "#7cb95a", None)}</svg>' + circle(188, 82, 17, YELLOW, LINE, 8) + rect(24, 40, 208, 176, "none", LINE, 13, 14))
    g("ausziehen", path("M128 108 V80 C128 62 160 66 156 44 C152 24 116 22 110 46", "none", LINE, 15) + path("M128 104 L226 180 Q236 200 214 202 H42 Q20 200 30 180Z", WHITE, LINE, 14))
    hand = "M100 236 C70 200 44 170 34 142 C32 122 56 118 68 134 L92 160 V44 C92 14 132 14 132 44 V116 C140 104 164 106 166 122 C176 112 198 116 200 132 C212 126 228 134 226 150 C226 190 214 214 200 236Z"
    g("hand", path(hand, "#f3c39c", LINE, 12) + path("M106 40 V56", "none", "#ffe6d2", 9))
    g("streicheln", move(path(hand, "#f3c39c", LINE, 14), 50, 52, 0, .8) + heart(62, 60, 72, "#ee6f86", LINE, 10))


def app():

    def inner(name):
        global_ids = (OUT / f"{name}.svg").read_text().split("\n", 1)[1].rsplit("</svg>", 1)[0]
        return re.sub(r'(id="|url\(#)(c\d+)', rf"\1{name}\2", global_ids)
    face = "".join(inner(n) for n in ("kopf", "augen_offen", "mund_offen", "brauen", "ohr_links", "ohr_rechts", "mascherl_kopf"))
    svg("app_symbol", 512, 512, rect(0, 0, 512, 512, RED, None, 0, 96) + rect(0, 171, 512, 170, "#fff", None) + move(face, -6, -78, 0, .73))
    svg("app_symbol_vordergrund", 432, 432, move(face, 58, 14, 0, .44))
    svg("app_symbol_hintergrund", 432, 432, rect(0, 0, 432, 432, RED, None) + rect(0, 144, 432, 144, "#fff", None))


def draw():
    for part in (tools, care, presents, places, symbols, app):
        part()
