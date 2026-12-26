"""Her clothes. Body, neck and paws are drawn on the whole dog (1440x1100), hats and glasses on the head picture (720x760),
so every piece sits right without any numbers in the game."""
from draw_lib import *

DOG = (1440, 1100)
HEAD = (720, 760)
PAWS = (470, 320, 1080, 960)

TORSO = ("M440 552 C600 538 780 540 900 552 L1000 470 L1150 470 C1192 600 1206 760 1142 868 C1100 920 1040 930 980 926 "
         "C850 915 640 898 452 902 C474 790 468 660 440 552Z")
FAR_SLEEVE = "M1036 850 L1152 840 L1150 918 L1036 918Z"
NEAR_SLEEVE = "M886 772 C900 728 1020 728 1036 772 L1032 918 L888 918Z"
SKIRT = ("M610 546 C480 536 300 560 196 630 C140 720 120 820 130 900 Q165 936 200 906 Q240 942 280 910 Q320 946 360 914 Q400 948 440 916 "
         "Q480 950 520 916 Q560 948 600 914 Q625 934 650 910 C664 800 660 660 610 546Z")


def top(fill, inside="", sleeve="", hem="", far=None):
    """Something with sleeves. sleeve is a pattern for the near sleeve, hem the colour of all edges."""
    edge = (path("M440 552 C468 660 474 790 452 902", "none", LINE, 62) + path("M440 552 C468 660 474 790 452 902", "none", hem, 42)) if hem else ""
    cuff = lambda x1, x2: path(f"M{x1} 902 H{x2}", "none", LINE, 54) + path(f"M{x1} 902 H{x2}", "none", hem, 34) if hem else ""
    return (shape(FAR_SLEEVE, far or fill, cuff(1000, 1180)) + shape(TORSO, fill, inside + edge)
            + shape(NEAR_SLEEVE, fill, (sleeve or inside) + cuff(860, 1060)))


def buttons(points, fill=YELLOW, r=15):
    return "".join(circle(x, y, r, fill, LINE, 7) for x, y in points)


def body_clothes():
    stripes = "".join(path(f"M{x} 460 C{x + 34} 640 {x + 34} 800 {x} 960", "none", RED, 34) for x in range(520, 1240, 84))
    svg("leiberl", *DOG, top(WHITE, stripes, "".join(path(f"M860 {y} H1060", "none", RED, 26) for y in (790, 850)), RED))

    knit = "".join(path(f"M{x} {y} l14 16 l14 -16", "none", "#3d7540", 6) for y in range(570, 930, 44) for x in range(480 + (y // 44 % 2) * 26, 1200, 52))
    hearts = "".join(heart(x, 724, 58, WHITE, None) for x in range(540, 900, 92))
    band = path("M440 670 C640 660 860 664 1220 680", "none", RED, 16) + path("M440 782 C640 776 860 784 1220 790", "none", RED, 16)
    svg("pullover", *DOG, top(GREEN, knit + band + hearts, knit, RED))

    coat = ("M330 566 C540 536 780 538 900 552 L1000 470 L1150 470 C1192 600 1206 760 1142 868 C1100 920 1040 930 980 926 "
            "C780 930 560 940 330 936 C300 900 296 640 330 566Z")
    seam = path("M560 540 C580 680 580 820 566 960", "none", "#d99a1f", 8) + path("M320 900 C560 906 780 896 1000 892", "none", "#d99a1f", 8)
    pocket = path("M640 740 H790 V850 H640Z", YELLOW, LINE, 9) + path("M632 736 H798 V774 H632Z", "#ffe998", LINE, 9)
    rain = "#ffcf3d"
    svg("regenmantel", *DOG, shape(FAR_SLEEVE, "#e9b52a") + shape(coat, rain, seam) + pocket + shape(NEAR_SLEEVE, rain, path("M870 896 H1050", "none", "#d99a1f", 8))
        + buttons([(1118, 730), (1112, 800), (1084, 868)], WHITE, 14) + buttons([(715, 756)], WHITE, 11))

    dots = "".join(flower(x + (y // 62 % 2) * 34, y, 15, WHITE, YELLOW, 5, 0) for y in range(600, 930, 62) for x in range(150, 660, 70))
    apron = shape("M610 556 C520 548 430 556 380 580 C330 700 320 800 330 886 Q370 916 410 890 Q450 920 490 892 Q530 920 570 892 Q610 916 646 886 C660 780 650 660 610 556Z",
                  "#f8e3e8", "".join(path(f"M{x} 560 C{x - 18} 680 {x - 24} 800 {x - 20} 930", "none", PINK, 10) for x in range(420, 660, 46)))
    blouse = lambda d: shape(d, WHITE, "")
    puff = "M896 906 C850 880 846 780 900 760 C940 746 990 746 1022 760 C1076 780 1072 880 1026 906 C990 920 930 920 896 906Z"
    bodice = shape("M610 546 C700 538 800 540 900 552 L1000 470 L1150 470 C1192 600 1206 760 1142 868 C1100 920 1040 930 980 926 C860 914 740 908 648 908 C664 800 660 660 610 546Z",
                   DARK_GREEN, path("M700 540 C726 680 726 800 706 920 M800 540 C826 680 826 800 806 930", "none", LEAF, 8)
                   + path("M1210 640 C1130 720 1040 730 900 640 L980 460 H1210Z", WHITE))
    lace = path("M1070 780 L1120 812 M1120 780 L1070 812 M1062 836 L1108 864 M1110 832 L1066 868", "none", WHITE, 9)
    svg("dirndl", *DOG, blouse("M1030 840 L1150 820 L1156 880 L1036 890Z") + shape(SKIRT, RED, dots) + apron + bodice + lace + blouse(puff)
        + path("M930 776 C920 820 922 860 930 890 M992 776 C1002 820 1000 860 992 890", "none", "#d9d2c4", 8) + path("M896 904 Q960 926 1026 904", "none", RED, 12) + bow(630, 590, .62, "#f8e3e8", PINK, 80, tails=True))

    checks = "".join(path(f"M{x} 440 V960", "none", "#e58a80", 16) for x in range(620, 1240, 62)) + "".join(path(f"M430 {y} H1240", "none", "#e58a80", 16) for y in range(500, 960, 62))
    shorts = ("M600 546 C480 536 320 556 226 626 C196 700 200 790 244 880 L246 924 L414 924 L436 880 L446 904 L566 904 L560 890 L640 900 C664 790 654 650 600 546Z")
    sewing = path("M250 896 H414 M452 880 H560", "none", "#e8c98a", 7, 'stroke-dasharray="12 12"') + path("M590 540 C640 660 650 790 628 910", "none", "#e8c98a", 7, 'stroke-dasharray="12 12"')
    braces = path("M600 604 C720 590 820 590 930 640", "none", LINE, 58) + path("M600 604 C720 590 820 590 930 640", "none", "#8a5a35", 38)
    braces += path("M640 826 C780 816 900 820 1000 760", "none", LINE, 58) + path("M640 826 C780 816 900 820 1000 760", "none", "#8a5a35", 38)
    cross = path("M770 594 C800 670 800 750 780 822", "none", LINE, 72) + path("M770 594 C800 670 800 750 780 822", "none", GREEN, 52) + heart(794, 712, 48, RED)
    svg("lederhose", *DOG, top(WHITE, checks, checks, WHITE) + shape(shorts, "#8a5a35", sewing) + braces + cross
        + path("M330 660 C380 640 430 640 470 660 L462 740 C420 756 380 756 336 740Z", "#9d6b42", LINE, 9) + heart(400, 700, 50, GREEN) + buttons([(622, 606), (640, 826)], YELLOW, 16))

    loden = "#8b9691"
    svg("janker", *DOG, top(loden, hairs([(800, 720, 340, 160)], 70, "#7a8580", 100, (14, 26), 5, 71), hairs([(960, 830, 60, 70)], 14, "#7a8580", 100, (14, 26), 5, 72), DARK_GREEN)
        + shape("M610 730 H770 V850 H610Z", loden, path("M600 740 H780", "none", DARK_GREEN, 44)) + buttons([(690, 756)], "#e8d3ac", 13)
        + path("M1166 690 C1150 780 1120 850 1066 922", "none", LINE, 42) + path("M1166 690 C1150 780 1120 850 1066 922", "none", DARK_GREEN, 22)
        + buttons([(1108, 740), (1090, 806), (1056, 864)], "#e8d3ac", 14))

    cape = ("M1000 560 C820 520 560 500 380 520 C260 540 150 600 60 720 C96 730 110 750 104 790 C150 780 176 800 180 840 C230 820 262 836 280 880 "
            "C330 850 366 860 392 900 C520 880 760 860 1010 740Z")
    folds = path("M900 560 C660 570 380 640 190 830 M960 640 C760 660 540 740 400 890", "none", DARK_RED, 12)
    svg("umhang", *DOG, shape(cape, RED, folds) + star(590, 690, 96) + path("M1000 556 C960 650 980 720 1080 768 C1120 760 1160 740 1190 700", "none", LINE, 48)
        + path("M1000 556 C960 650 980 720 1080 768 C1120 760 1160 740 1190 700", "none", YELLOW, 26) + circle(1090, 764, 34, YELLOW))

    black = "#3b3230"
    bee = "".join(path(f"M{x} 460 C{x + 40} 640 {x + 40} 800 {x} 960", "none", black, 62) for x in range(580, 1200, 144))
    wing = lambda x, turn, size: move(shape("M0 0 C-150 -80 -170 -300 -40 -320 C90 -330 110 -110 0 0Z", "#e8f6fb", path("M-14 -40 C-50 -120 -60 -200 -40 -260 M-6 -60 C20 -130 20 -190 0 -230", "none", "#a9cfdc", 9)), x, 580, turn, size)
    svg("bienenkostuem", *DOG, wing(640, -34, .9) + wing(690, 8, 1) + top("#ffcf3d", bee, path("M860 800 H1060", "none", black, 46), black) + "")

    tiers = "".join(path(f"M100 {y} " + "".join(f"q35 34 70 0 " for _ in range(9)), "none", c, 26) for y, c in ((690, WHITE), (800, WHITE)))
    sparkle = "".join(star(x, y, 20, YELLOW, None) for x, y in [(240, 740), (340, 646), (420, 748), (540, 664), (560, 768), (220, 866), (360, 856), (490, 862), (606, 850)])
    bodice2 = ("M610 546 C700 538 800 540 900 552 L1000 470 L1150 470 C1192 600 1206 760 1142 868 C1100 920 1040 930 980 926 C860 914 740 908 648 908 C664 800 660 660 610 546Z")
    svg("prinzessinnenkleid", *DOG, shape("M1030 840 L1150 820 L1156 880 L1036 890Z", "#f7bfd0") + shape(SKIRT, PINK, tiers + sparkle)
        + shape(bodice2, VIOLET, path("M680 520 L980 940 M790 520 L1090 940 M900 520 L1200 940 M980 520 L680 940 M1090 520 L790 940 M1200 520 L900 940", "none", "#b48ad6", 8))
        + shape(puff, PINK, path("M920 770 C908 820 910 860 920 900 M960 760 V910 M1002 770 C1014 820 1012 860 1002 900", "none", "#d9789a", 8)) + path("M612 552 C660 660 664 800 650 904", "none", LINE, 46)
        + path("M612 552 C660 660 664 800 650 904", "none", YELLOW, 24) + bow(640, 600, .75, YELLOW, "#d99a1f", 80))


ROUND_NECK = "M866 588 C880 700 980 762 1062 762 C1110 762 1146 742 1170 706"


def neck():
    band = lambda fill, w=44: path(ROUND_NECK, "none", LINE, w) + path(ROUND_NECK, "none", fill, w - 22)
    svg("halsband", *DOG, band(RED) + "".join(circle(x, y, 7, WHITE, None) for x, y in [(904, 676), (946, 720), (1004, 750), (1130, 748)])
        + circle(1066, 782, 20, "none", STEEL, 10) + heart(1066, 846, 112, YELLOW, LINE, 10) + path("M1040 830 Q1046 818 1058 822", "none", "#fff4c8", 8))
    dots = "".join(circle(x + (y // 44 % 2) * 28, y, 9, WHITE, None) for y in range(600, 960, 44) for x in range(860, 1230, 56))
    svg("halstuch", *DOG, shape("M866 580 C880 660 940 720 1062 722 C1130 722 1176 690 1202 650 C1206 720 1190 760 1160 792 C1130 850 1090 900 1050 940 C1000 880 930 830 896 764 C872 710 860 640 866 580Z", RED, dots)
        + path("M884 640 C920 730 1000 764 1062 764 C1130 764 1172 736 1200 696", "none", DARK_RED, 8))
    fringe = "".join(path(f"M{x} 980 V1010", "none", LINE, 9) for x in range(884, 960, 18))
    end = shape("M880 740 L970 760 L962 984 L874 980Z", GREEN, "".join(path(f"M850 {y} H1000", "none", WHITE, 24) for y in (800, 866, 932)))
    marks = "".join(path(d, "none", WHITE, 24) for d in ("M880 640 L936 610", "M914 716 L960 664", "M984 772 L1002 706", "M1070 784 L1068 716", "M1150 760 L1126 702"))
    wrap = "M850 580 C870 560 900 560 912 590 C930 660 1000 712 1070 712 C1120 712 1160 690 1190 640 C1216 680 1220 720 1190 750 C1150 786 1100 794 1060 792 C960 790 860 700 850 580Z"
    svg("schal", *DOG, fringe + end + shape(wrap, GREEN, marks))
    svg("mascherl", *DOG, band(DARK_RED, 40) + bow(1064, 776, 1.25, RED, DARK_RED, 0, dots=True))
    beads = ""
    line = curve([(870, 600), (896, 690), (966, 748), (1062, 768), (1126, 752), (1164, 716)], False, 40)
    for low, r in ((0, 19), (48, 22)):
        for i in range(0, len(line), 13 if low else 12):
            x, y = line[i]
            beads += circle(x, y + low, r, "#fbeef2" if low else WHITE, LINE, 7) + circle(x - 6, y + low - 6, 5, "#fff", None)
    svg("perlenkette", *DOG, beads + heart(1062, 850, 70, PINK))
    bell = path("M1010 806 C1010 786 1112 786 1112 806 L1146 926 H976Z", "#e0b04a") + path("M976 926 H1146 V946 H976Z", "#c9952f") + circle(1061, 962, 20, "#8a5a35")
    svg("kuhglocke", *DOG, band("#8a5a35", 62) + "".join(flower(x, y, 17, WHITE, RED, 6, 0) for x, y in [(892, 672), (940, 724), (1004, 754), (1122, 752)])
        + path("M1044 800 V770 H1078 V800", "none", LINE, 12) + bell + flower(1061, 868, 34, WHITE, YELLOW, 6, 5) + path("M1010 830 L1000 880", "none", "#f7dc96", 10))


def paws():
    def pairs(one):
        return "".join(move(one, x) for x in PAWS)
    sock = "M-68 880 L64 880 L62 938 C112 946 116 1022 82 1024 L-60 1024 C-78 1000 -68 940 -68 880Z"
    svg("socken", *DOG, pairs(shape(sock, RED, path("M-90 930 H130 M-90 972 H130", "none", WHITE, 18)) + shape("M-76 866 H72 V904 H-76Z", WHITE, path("M-50 866 V904 M-22 866 V904 M6 866 V904 M34 866 V904", "none", "#d9d2c4", 7))))
    boot = "M-72 838 C-30 850 30 850 70 838 L66 930 C122 938 126 1010 108 1016 L-70 1016 C-78 960 -76 900 -72 838Z"
    svg("gummistiefel", *DOG, pairs(shape(boot, "#4f9fb0", path("M-90 876 C-30 890 30 890 90 876", "none", WHITE, 14) + path("M36 960 C70 958 88 970 92 990", "none", "#a8d8e2", 10))
                                    + shape("M-78 1006 H114 V1030 H-78Z", "#33707e", "", 9)))
    shoe = "M-66 926 C-30 940 20 938 58 922 C76 952 124 954 118 1006 L-66 1006 C-76 980 -74 950 -66 926Z"
    laces = path("M30 940 L56 962 M52 936 L36 966 M58 958 L82 972 M78 950 L62 980", "none", WHITE, 8)
    svg("turnschuhe", *DOG, pairs(shape(shoe, PINK, path("M80 940 C70 970 90 1000 130 1000 V920Z", WHITE, None)) + laces + star(-16, 972, 24, YELLOW, LINE, 6) + shape("M-74 998 H122 V1026 H-74Z", WHITE, path("M-80 1012 H130", "none", RED, 7), 9)))
    slipper = "M-62 950 C-30 910 60 920 106 958 C134 984 124 1024 96 1026 L-60 1026 C-80 1010 -78 974 -62 950Z"
    ear = path("M0 0 C-22 -30 -20 -78 2 -82 C24 -78 24 -30 0 0Z", WHITE, LINE, 9) + path("M1 -18 V-58", "none", PINK, 10)
    svg("patschen", *DOG, pairs(move(ear, 26, 938, -14) + move(ear, 58, 944, 16) + path(slipper, WHITE) + circle(56, 972, 7, LINE, None) + circle(92, 976, 7, LINE, None)
                                + path("M70 990 l8 8 l8 -8Z", PINK, LINE, 6) + path("M-60 1010 H112", "none", "#d9d2c4", 8)))
    haferl = "M-66 936 C-30 950 20 948 60 928 C92 944 126 960 118 1008 L-66 1008 C-76 984 -74 956 -66 936Z"
    svg("haferlschuhe", *DOG, pairs(shape("M-68 860 L64 860 L62 960 H-66Z", WHITE, path("M-46 860 V960 M-22 860 V960 M2 860 V960 M26 860 V960 M50 860 V960", "none", "#d9d2c4", 8) + path("M-80 866 H80", "none", GREEN, 20))
                                    + shape(haferl, "#8a5a35", path("M-80 990 C0 996 60 990 130 976", "none", "#6b4226", 8)) + path("M36 944 L62 964 M60 940 L44 970 M66 956 L88 974", "none", YELLOW, 8)
                                    + shape("M-74 1000 H122 V1026 H-74Z", "#4b2f1e", "", 8)))


def hats():
    knit = "".join(path(f"M{x} 60 V300", "none", DARK_RED, 8) for x in range(180, 560, 38))
    svg("haube", *HEAD, shape("M150 280 C150 130 250 76 360 76 C470 76 570 130 570 280Z", RED, knit)
        + shape("M140 236 C280 214 440 214 580 236 C596 250 596 290 580 304 C440 282 280 282 140 304 C124 290 124 250 140 236Z", WHITE, "".join(path(f"M{x} 210 V310", "none", "#d9d2c4", 7) for x in range(166, 580, 32)))
        + path(fur([(360, 24), (404, 40), (412, 84), (360, 104), (308, 84), (316, 40)], 10, 22, .3, 81), WHITE))
    weave = "".join(path(f"M40 {y} Q360 {y + 60} 680 {y}", "none", "#d9ae5c", 7) for y in range(90, 330, 24))
    svg("strohhut", *HEAD, shape("M36 250 C120 196 600 196 684 250 C700 290 560 306 360 304 C160 306 20 290 36 250Z", "#f2d08a", weave)
        + shape("M196 238 C196 60 524 60 524 238 C440 262 280 262 196 238Z", "#f2d08a", weave + path("M180 218 C280 246 440 246 540 218", "none", RED, 44))
        + flower(470, 214, 42, WHITE, YELLOW, 7) + flower(528, 226, 28, PINK, YELLOW, 6))
    svg("mascherl_kopf", *HEAD, bow(500, 232, 1.05, RED, DARK_RED, 18, dots=True))
    tuft = path("M0 0 C-60 -60 -74 -120 -56 -168 C-40 -190 40 -190 56 -168 C74 -120 60 -60 0 0Z", "#5b4030") + path("M-54 -164 C-40 -186 40 -186 54 -164", "none", "#f3e6cd", 14)
    tuft += path("M0 -20 V-140 M-12 -40 L-34 -140 M12 -40 L34 -140", "none", "#8d6a4c", 7) + path("M-14 6 H14 V-22 H-14Z", YELLOW, LINE, 8)
    svg("steirerhut", *HEAD, move(tuft, 520, 196, 24, .85) + shape("M206 250 C190 130 230 74 300 78 C340 82 380 82 420 78 C490 74 530 130 514 250Z", "#5c7a55", path("M300 80 C330 130 390 130 420 80", "none", DARK_GREEN, 12)
        + path("M190 226 C290 250 430 250 530 226", "none", DARK_GREEN, 46)) + shape("M92 262 C190 226 530 226 628 262 C640 292 520 304 360 304 C200 304 80 292 92 262Z", "#5c7a55", path("M110 284 C240 304 480 304 610 284", "none", DARK_GREEN, 10)))
    row = curve([(156, 292), (220, 244), (296, 220), (360, 214), (424, 220), (500, 244), (564, 292)], False, 20)
    wreath = path("M" + "L".join(f"{x:.0f} {y:.0f}" for x, y in row), "none", LINE, 34) + path("M" + "L".join(f"{x:.0f} {y:.0f}" for x, y in row), "none", GREEN, 14)
    for i, (x, y) in enumerate(row[4::9]):
        wreath += path(f"M{x:.0f} {y:.0f} q{-26 if i % 2 else 26} -52 {-44 if i % 2 else 44} -46 q4 40 {44 if i % 2 else -44} 46Z", LEAF, LINE, 8)
    colours = [WHITE, PINK, YELLOW, WHITE, RED, WHITE, YELLOW, PINK, WHITE]
    for i, colour in enumerate(colours):
        x, y = row[round(i * (len(row) - 1) / 8)]
        wreath += flower(x, y - 4, 40 if i % 2 == 0 else 33, colour, WHITE if colour == YELLOW else YELLOW, 6)
    svg("blumenkranz", *HEAD, wreath)
    svg("krone", *HEAD, shape("M196 270 L166 96 L268 176 L360 60 L452 176 L554 96 L524 270 C440 296 280 296 196 270Z", YELLOW, path("M180 262 C280 290 440 290 540 262", "none", "#e9a92c", 40))
        + circle(166, 92, 20, RED) + circle(360, 54, 24, RED) + circle(554, 92, 20, RED) + heart(360, 198, 66, RED) + circle(264, 224, 17, "#4f9fb0", LINE, 8) + circle(456, 224, 17, "#4f9fb0", LINE, 8))
    svg("kochhaube", *HEAD, path("M206 210 C110 200 110 86 214 86 C244 16 476 16 506 86 C610 86 610 200 514 210Z", WHITE) + path("M280 120 C276 150 280 180 288 206 M440 120 C444 150 440 180 432 206 M360 104 V206", "none", "#d9d2c4", 9)
        + shape("M196 200 C300 180 420 180 524 200 L534 290 C420 268 300 268 186 290Z", WHITE, path("M170 276 C300 252 420 252 550 276", "none", RED, 18)))
    svg("zipfelhaube", *HEAD, shape("M156 270 C170 110 300 40 430 50 C560 58 640 120 660 226 C600 180 560 176 540 190 C566 216 566 246 566 270Z", RED, path("M250 230 C290 150 380 110 470 130", "none", DARK_RED, 11))
        + path(fur([(140, 262), (250, 232), (360, 224), (470, 232), (580, 262), (584, 304), (470, 284), (360, 278), (250, 284), (136, 304)], 9, 28, .3, 82), WHITE)
        + path(fur([(660, 206), (700, 226), (700, 270), (660, 290), (622, 268), (624, 226)], 8, 20, .3, 83), WHITE))


def glasses():
    left, right = 282, 438
    arms = lambda c: path(f"M{left - 60} 372 L170 348 M{right + 60} 372 L550 348", "none", LINE, 26) + path(f"M{left - 60} 372 L170 348 M{right + 60} 372 L550 348", "none", c, 8)
    bridge = lambda c: path("M334 372 Q360 350 386 372", "none", LINE, 26) + path("M334 372 Q360 350 386 372", "none", c, 8)
    shine = lambda x: path(f"M{x - 26} 388 L{x - 4} 356 M{x - 4} 400 L{x + 20} 362", "none", "#fff", 9, 'opacity=".75"')
    lens = lambda x, s: f"M{x - 64 * s} 346 C{x - 40 * s} 334 {x + 34 * s} 334 {x + 54 * s} 350 C{x + 60 * s} 420 {x + 28 * s} 446 {x - 8 * s} 444 C{x - 48 * s} 442 {x - 70 * s} 410 {x - 64 * s} 346Z"
    pair = lambda one: one(left) + one(right)
    svg("sonnenbrille", *HEAD, arms(RED) + bridge(RED) + "".join(path(lens(x, s), "#3a4a55", LINE, 30) + path(lens(x, s), "none", RED, 12) for x, s in ((left, 1), (right, -1))) + pair(shine))
    round_ = lambda x: circle(x, 388, 56, "#dff2f7", None, extra='opacity=".45"') + circle(x, 388, 56, "none", LINE, 26) + circle(x, 388, 56, "none", "#4f9fb0", 9)
    svg("brille", *HEAD, arms("#4f9fb0") + bridge("#4f9fb0") + pair(round_))
    svg("herzbrille", *HEAD, arms(PINK) + bridge(PINK) + pair(lambda x: heart(x, 398, 150, "#e9608a", LINE, 30) + heart(x, 398, 150, "none", "#ffd3e0", 11) + shine(x)))
    svg("sternbrille", *HEAD, arms(YELLOW) + bridge(YELLOW) + pair(lambda x: star(x, 392, 84, "#6a4fa0", LINE, 30, inner=.56) + star(x, 392, 84, "none", YELLOW, 11, inner=.56) + path(f"M{x - 18} 396 L{x} 366", "none", "#fff", 9, 'opacity=".75"')))
    strap = path("M200 382 L120 352 M520 382 L600 352", "none", LINE, 60) + path("M200 382 L120 352 M520 382 L600 352", "none", RED, 38)
    visor = "M200 350 C240 316 480 316 520 350 C540 400 520 446 470 448 C420 450 400 418 360 418 C320 418 300 450 250 448 C200 446 180 400 200 350Z"
    svg("schibrille", *HEAD, strap + shape(visor, "#f0a03a", path("M170 420 C280 380 440 380 560 330 V300 H170Z", "#ffd070", None) + path("M250 420 L300 350 M286 424 L330 362", "none", "#fff", 12, 'opacity=".8"'), 34) + path(visor, "none", WHITE, 13))
    mask = "M206 340 C240 322 480 322 514 340 C534 400 520 446 480 450 C430 452 400 424 360 424 C320 424 290 452 240 450 C200 446 186 400 206 340Z"
    pipe = path("M560 460 C612 450 616 400 612 340 V120", "none", LINE, 52) + path("M560 460 C612 450 616 400 612 340 V120", "none", YELLOW, 30) + path("M612 150 V120", "none", RED, 30)
    svg("taucherbrille", *HEAD, pipe + path("M200 382 L120 360 M520 382 L600 360", "none", LINE, 48) + path("M200 382 L120 360 M520 382 L600 360", "none", "#3b3230", 26)
        + path(mask, "#bfe6f2", LINE, 36, 'fill-opacity=".55"') + path(mask, "none", YELLOW, 14) + path("M240 412 L282 350", "none", "#fff", 11, 'opacity=".8"'))


def draw():
    for part in (body_clothes, neck, paws, hats, glasses):
        part()
