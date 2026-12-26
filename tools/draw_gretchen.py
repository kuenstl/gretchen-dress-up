"""Gretchen herself: body, tail, head, ears, eyes, mouth. The whole dog is 1440x1100, her head 720x760 at (700, 0)."""
from draw_lib import *

DOG = (1440, 1100)
HEAD = (720, 760)


def body():
    leg = lambda x, seed, colour: (
        path(fur([(x - 62, 830), (x + 58, 830), (x + 56, 910), (x + 62, 950), (x + 92, 971), (x + 84, 1005), (x, 1013),
                  (x - 62, 1003), (x - 62, 920)], 11, 32, .5, seed), colour)
        + path(f"M{x + 22} 1001 V981 M{x + 54} 999 V979", "none", LINE, 8))
    far = leg(470, 3, "#6d696c") + leg(1080, 4, "#6d696c")
    torso = [(985, 560), (880, 574), (640, 566), (430, 572), (290, 598), (214, 668), (200, 770), (236, 868), (330, 906), (520, 884),
             (720, 888), (900, 916), (1030, 916), (1130, 860), (1180, 760), (1170, 640), (1150, 520), (1080, 440), (1000, 480)]
    d = fur(torso[::1], 15, 36, -.55, 5)
    saddle = fur([(1010, 480), (1020, 640), (930, 720), (720, 752), (520, 740), (360, 728), (270, 800), (190, 800), (150, 640), (260, 520),
                  (640, 500)], 26, 44, .5, 8)
    inside = (path(saddle, BACK, None)
              + ellipse(640, 926, 470, 70, "#a9a3a0", None) + path(fur([(1010, 640), (1150, 610), (1230, 700), (1190, 880), (1060, 900), (1000, 780)], 26, 40, .5, 9), CREAM, None)
              + hairs([(600, 650, 380, 60), (330, 680, 100, 80)], 80, "#37343a", 168, seed=1)
              + hairs([(600, 640, 380, 60), (330, 690, 100, 80)], 46, "#8d8a92", 168, seed=2)
              + hairs([(640, 820, 330, 50)], 52, "#6b676b", 160, seed=3) + hairs([(700, 860, 300, 40)], 24, "#c4bfbd", 160, seed=5)
              + hairs([(1100, 780, 60, 100)], 24, "#b9803f", 100, seed=4))
    thigh = fur([(250, 760), (306, 710), (400, 730), (432, 820), (396, 900), (316, 906), (256, 860)], 13, 36, -.5, 11)
    near = leg(320, 6, COAT)
    near += path(thigh, COAT, None) + path("M416 756 C448 822 438 866 396 902", "none", LINE, 9)
    near += hairs([(320, 830, 70, 70)], 20, "#6b676b", 120, seed=8) + hairs([(320, 830, 70, 70)], 8, "#c4bfbd", 120, seed=9)
    paw = lambda x, seed: (path(fur([(x - 54, 950), (x + 50, 943), (x + 86, 973), (x + 78, 1000), (x, 1007), (x - 54, 998)], 8, 28, .4, seed), CREAM, None)
                           + path(f"M{x + 22} 1001 V981 M{x + 54} 999 V979", "none", LINE, 8))
    near += paw(320, 21)
    front = leg(960, 7, COAT) + path(fur([(890, 780), (960, 740), (1030, 780), (1022, 900), (960, 930), (900, 900)], 12, 34, -.5, 13), COAT, None)
    front += hairs([(960, 850, 50, 80)], 18, "#6b676b", 100, seed=10) + hairs([(960, 850, 50, 80)], 8, "#c4bfbd", 100, seed=12) + paw(960, 22)
    svg("koerper", *DOG, far + shape(d, COAT, inside) + near + front)


def tail():
    d = fur([(330, 640), (250, 632), (176, 560), (126, 440), (92, 292), (72, 290), (66, 420), (98, 580), (160, 680), (260, 730)][::-1], 17, 36, .5, 14)
    inside = path(fur([(330, 700), (200, 660), (110, 520), (80, 380), (0, 420), (60, 640), (200, 780)][::-1], 16, 40, .5, 15), BACK, None)
    inside += hairs([(90, 420, 24, 90), (170, 620, 60, 40)], 26, "#37343a", lambda x, y: -100 if y < 520 else -130, seed=16)
    svg("schwanz", *DOG, shape(d, "#6d686e", inside))


def head():
    skull = [(360, 226), (460, 240), (540, 300), (556, 390), (520, 470), (496, 540), (430, 590), (360, 604), (290, 590), (224, 540), (200, 470),
             (164, 390), (180, 300), (260, 240)]
    d = fur(skull, 13, 34, .3, 31)
    # Long light hair falls from the parting to both sides.
    crown = fur([(150, 180), (570, 180), (570, 440), (500, 400), (450, 330), (390, 296), (360, 262), (330, 296), (270, 330), (220, 400), (150, 440)], 22, 38, .3, 32)
    falls = lambda x, y: -90 + (x - 360) * .5 if y < 262 else (52 if x > 360 else 128)
    inside = (path(crown, CROWN, None) + hairs([(360, 290, 170, 70)], 44, "#9d8a72", falls, (30, 58), 7, seed=33)
              + hairs([(360, 280, 170, 66)], 40, STRAND, falls, (30, 62), 7, seed=34)
              + hairs([(216, 440, 34, 70)], 16, STRAND, 100, (30, 50), seed=35) + hairs([(504, 440, 34, 70)], 16, STRAND, 80, (30, 50), seed=36))
    out = shape(d, COAT, inside)
    # The beard is what makes a Rauhaardackel.
    beard = [(360, 440), (440, 452), (500, 500), (516, 570), (470, 630), (410, 660), (360, 690), (310, 660), (250, 630), (204, 570), (220, 500), (280, 452)]
    out += path(fur(beard, 22, 38, .15, 37), CREAM)
    out += hairs([(290, 590, 60, 50)], 16, "#b67c43", 115, (20, 40), seed=38) + hairs([(430, 590, 60, 50)], 16, "#b67c43", 65, (20, 40), seed=39)
    out += hairs([(360, 630, 40, 30)], 8, "#b67c43", 90, (18, 34), seed=40)
    # The dark bridge of her nose.
    out += path(fur([(330, 318), (390, 318), (404, 380), (432, 440), (424, 486), (296, 486), (288, 440), (316, 380)], 9, 26, .2, 42), BRIDGE, None)
    out += hairs([(360, 390, 30, 50)], 12, "#6f6663", 95, (18, 30), seed=43)
    out += ellipse(212, 462, 34, 23, "#ee9a86", None, extra='opacity=".55"') + ellipse(508, 462, 34, 23, "#ee9a86", None, extra='opacity=".55"')
    out += path("M302 470 C302 426 418 426 418 470 C418 504 384 524 360 524 C336 524 302 504 302 470Z", "#33211c")
    out += ellipse(336, 456, 20, 10, "#8f7a74", None)
    svg("kopf", *HEAD, out)
    # Neat eyebrows lie above the eyes and the glasses.
    brow = path(fur([(226, 336), (262, 306), (312, 316), (330, 348), (290, 346), (250, 356)], 16, 24, -.3, 41), CROWN, LINE, 9)
    brow += hairs([(276, 332, 34, 12)], 9, STRAND, 150, (18, 32), 6, seed=44)
    svg("brauen", *HEAD, brow + move(brow, 720, 0, 0, 1, -1))


def eyes():
    one = lambda x: circle(x, 388, 31, "#6b4020", None) + circle(x, 387, 23, "#2a1a14", None) + circle(x, 388, 31, "none", "#33211c", 6) + circle(x + 10, 376, 11, "#fff", None) + circle(x - 11, 398, 6, "#fff", None)
    svg("augen_offen", *HEAD, one(282) + one(438))
    closed = lambda x: path(f"M{x - 34} 396 Q{x} 356 {x + 34} 396", "none", LINE, 12)
    svg("augen_zu", *HEAD, closed(282) + closed(438))


def mouth():
    lip = path("M360 524 V552 M286 548 Q322 588 360 552 Q398 588 434 548", "none", LINE, 11)
    svg("mund_zu", *HEAD, lip)
    opened = path("M306 562 Q334 578 360 554 Q386 578 414 562 C412 622 392 650 360 650 C328 650 308 622 306 562Z", "#7c2b2b")
    opened += path("M330 612 C330 588 390 588 390 612 V664 C390 700 330 700 330 664Z", "#ee8d92", LINE, 9) + path("M360 612 V656", "none", "#c9656c", 7)
    svg("mund_offen", *HEAD, opened + lip)


def ears():
    d = fur([(208, 258), (150, 262), (84, 340), (46, 460), (50, 560), (92, 610), (142, 584), (170, 490), (190, 380)][::-1], 19, 40, .45, 51)
    inside = hairs([(112, 440, 46, 130)], 40, "#6b5039", 105, seed=52) + hairs([(112, 440, 46, 130)], 26, STRAND, 105, (26, 50), seed=53)
    left = shape(d, EAR, inside)
    svg("ohr_links", *HEAD, left)
    svg("ohr_rechts", *HEAD, move(left, 720, 0, 0, 1, -1))


def draw():
    for part in (body, tail, head, eyes, mouth, ears):
        part()
