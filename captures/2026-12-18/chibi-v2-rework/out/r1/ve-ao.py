"""Hand-drawn Bézier paths for the front-facing pilot jacket concept."""
from io import BytesIO

import gi
from PIL import Image

gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf

SIZE = (1200, 1800)
TEAL_INK = "#192f35"
LEATHER_INK = "#3d271f"
CREAM_INK = "#634232"
SKIN_INK = "#6b3a2e"


def path(d, fill, ink="none", width=8):
    return (f'<path d="{d}" fill="{fill}" stroke="{ink}" stroke-width="{width}" '
            'stroke-linejoin="round" stroke-linecap="round"/>')


def band(x, y, width, height, radius, fill, ink, stroke=8):
    return (f'<rect x="{x}" y="{y}" width="{width}" height="{height}" rx="{radius}" '
            f'fill="{fill}" stroke="{ink}" stroke-width="{stroke}"/>')


def costume(sex):
    female = sex == "nu"
    # Two standing patterns. Sleeve bends and cuffs follow each V3 elbow and wrist.
    shoulder = 449 if female else 434
    elbow = 426 if female else 391
    wrist = 399 if female else 386
    cuff = 1124 if female else 1109
    hand_end = 1228 if female else 1222
    waist = 493 if female else 473
    hip = 446 if female else 453
    knee = 530 if female else 522
    ankle = 524 if female else 511
    ankle_y = 1440 if female else 1442

    left_sleeve = [
        path(f"M {shoulder+47} 766 Q {shoulder-18} 777 {elbow-44} 930 "
             f"C {elbow-50} 974 {wrist-44} {cuff-79} {wrist-43} {cuff-19} "
             f"Q {wrist-7} {cuff+12} {wrist+41} {cuff-13} "
             f"C {wrist+50} {cuff-65} {elbow+54} 984 {elbow+53} 956 "
             f"Q {shoulder+54} 876 {shoulder+63} 803 Z", "#337e83", TEAL_INK),
        path(f"M {shoulder+34} 782 Q {shoulder-10} 820 {elbow-25} 938 "
             f"Q {elbow-33} 975 {wrist-33} {cuff-46} "
             f"Q {wrist-16} {cuff-70} {elbow-4} 945 Q {shoulder+6} 855 {shoulder+49} 794 Z",
             "#4e9493"),
        path(f"M {shoulder+64} 810 Q {elbow+57} 933 {elbow+26} 1000 "
             f"Q {wrist+18} {cuff-62} {wrist+17} {cuff-20} L {wrist+39} {cuff-15} "
             f"Q {wrist+45} {cuff-65} {elbow+49} 955 Z", "#24585e"),
        path(f"M {elbow-39} 964 Q {elbow-19} 972 {elbow-6} 987", "none", "#23494e", 5),
        path(f"M {wrist-30} {cuff-2} Q {wrist-43} {cuff+34} {wrist-35} {hand_end-31} "
             f"C {wrist-23} {hand_end+6} {wrist+18} {hand_end+12} {wrist+28} {hand_end-14} "
             f"Q {wrist+38} {hand_end-34} {wrist+21} {cuff+38} "
             f"Q {wrist+19} {cuff+1} {wrist+18} {cuff-3} Z", "#efb18d", SKIN_INK),
        path(f"M {wrist+17} {cuff+12} Q {wrist+2} {cuff+38} {wrist+12} {hand_end-28} "
             f"Q {wrist+18} {hand_end-5} {wrist-1} {hand_end-4} Q {wrist+27} {hand_end+6} "
             f"{wrist+27} {hand_end-25} Q {wrist+30} {hand_end-49} {wrist+17} {cuff+12} Z", "#cf8b70"),
        path(f"M {wrist-45} {cuff-35} Q {wrist-6} {cuff-15} {wrist+43} {cuff-35} "
             f"L {wrist+36} {cuff+13} Q {wrist-2} {cuff+27} {wrist-43} {cuff+9} Z",
             "#f0d59d", CREAM_INK),
        path(f"M {wrist-41} {cuff-5} Q {wrist} {cuff+11} {wrist+37} {cuff-4} "
             f"L {wrist+33} {cuff+11} Q {wrist-6} {cuff+23} {wrist-39} {cuff+7} Z", "#d8ad75"),
    ]

    # Wide cuffs and rounded boots share the material of the harness.
    boot = [
        path(f"M {ankle-57} {ankle_y-25} Q {ankle} {ankle_y-12} {ankle+56} {ankle_y-26} "
             f"L {ankle+54} 1476 Q {ankle+53} 1490 {ankle+70} 1505 Q {ankle+80} 1521 {ankle+73} 1541 "
             f"C {ankle+63} 1562 {ankle-66} 1563 {ankle-87} 1545 Q {ankle-95} 1535 {ankle-87} 1517 "
             f"Q {ankle-82} 1499 {ankle-64} 1491 Z", "#935530", LEATHER_INK),
        path(f"M {ankle-87} 1526 Q {ankle-50} 1549 {ankle+28} 1539 Q {ankle+60} 1537 {ankle+73} 1526 "
             f"L {ankle+72} 1540 C {ankle+58} 1557 {ankle-65} 1557 {ankle-84} 1542 Z", "#613b29"),
        path(f"M {ankle-79} 1520 Q {ankle-65} 1489 {ankle-23} 1490 "
             f"Q {ankle+17} 1496 {ankle+22} 1523 Q {ankle-27} 1533 {ankle-79} 1520 Z", "#ac6b40"),
    ]
    trousers = [
        path(f"M {hip} 1068 Q 600 1079 {1200-hip} 1068 Q {1200-hip+10} 1168 {1200-knee+52} 1294 "
             f"L {1200-ankle+56} {ankle_y+3} Q {1200-ankle} {ankle_y+20} {1200-ankle-52} {ankle_y+1} "
             f"Q 611 1338 616 1220 Q 611 1177 600 1162 Q 589 1177 584 1220 "
             f"Q 589 1338 {ankle+52} {ankle_y+1} Q {ankle} {ankle_y+20} {ankle-56} {ankle_y+3} "
             f"L {knee-52} 1294 Q {hip-10} 1168 {hip} 1068 Z", "#326d73", TEAL_INK),
        path(f"M {hip+10} 1110 Q {hip+42} 1148 566 1166 Q {knee+12} 1285 {ankle+9} {ankle_y-5} "
             f"Q {ankle-23} {ankle_y-3} {ankle-49} {ankle_y-13} Q {knee-52} 1300 {hip+10} 1110 Z",
             "#438485"),
        path(f"M 600 1139 Q 627 1159 635 1253 Q {1200-knee-10} 1323 {1200-ankle-12} {ankle_y-2} "
             f"L {1200-ankle-47} {ankle_y-2} Q 615 1344 619 1227 Q 610 1187 600 1165 Z", "#23575f"),
        path(f"M {knee-45} 1284 Q {knee-23} 1296 {knee+4} 1289 M {1200-knee-4} 1289 "
             f"Q {1200-knee+19} 1296 {1200-knee+43} 1285", "none", "#254f56", 5),
    ]
    boot_top = path(f"M {ankle-57} 1407 Q {ankle} 1420 {ankle+53} 1407 "
                    f"Q {ankle+63} 1422 {ankle+55} 1458 Q {ankle+9} 1474 {ankle-56} 1460 "
                    f"Q {ankle-67} 1441 {ankle-57} 1407 Z", "#ecd09b", CREAM_INK)
    jacket = [
        # The flat neck tab starts at y716 and is under the unshifted V3 neck.
        path("M 553 716 H 647 V 774 H 553 Z", "#d9a381"),
        path(f"M 554 751 Q 493 752 {shoulder+3} 772 Q {shoulder-13} 790 {shoulder-3} 841 "
             f"Q {waist-2} 934 {waist-7} 988 Q {waist-22} 1036 {hip+3} 1095 "
             f"Q 600 1131 {1197-hip} 1095 Q {1222-waist} 1036 {1207-waist} 988 "
             f"Q {1202-waist} 934 {1203-shoulder} 841 Q {1213-shoulder} 790 {1197-shoulder} 772 "
             "Q 707 752 646 751 Z", "#3c8588", TEAL_INK),
        path(f"M 609 778 Q 682 774 {1192-shoulder} 789 "
             f"Q {1191-waist} 940 {1202-waist} 1007 Q {1220-waist} 1051 {1194-hip} 1092 "
             f"Q 656 1111 604 1110 Z", "#2d6a71"),
        path(f"M 473 811 Q 486 844 506 854 Q 551 868 582 854 "
             f"Q 561 877 522 887 Q {waist+20} 930 {waist+13} 987 "
             f"Q {waist-1} 878 473 811 Z", "#539a99"),
        path(f"M {hip+15} 1021 Q 600 1050 {1185-hip} 1021 L {1193-hip} 1091 "
             "Q 600 1123 " + f"{hip+7} 1091 Z", "#24585f"),
        path("M 599 802 C 595 882 600 979 601 1050", "none", "#1d454b", 6),
        path("M 586 839 Q 584 942 590 992", "none", "#58999a", 5),
    ]

    strap_x = 483 if female else 471
    strap = path(f"M {strap_x} 789 L {strap_x+47} 797 Q {strap_x+82} 901 546 1051 "
                "L 499 1049 Q 504 933 " + f"{strap_x} 789 Z", "#925334", LEATHER_INK, 7)
    strap_light = path(f"M {strap_x+12} 804 Q 522 909 512 1017 Q 528 915 {strap_x+30} 808 Z", "#b27947")
    belt = path(f"M {hip+13} 1019 Q 595 1045 {1187-hip} 1019 L {1196-hip} 1071 "
                f"Q 600 1105 {hip+4} 1071 Z", "#895032", LEATHER_INK)
    belt_high = path(f"M {hip+20} 1028 Q 598 1053 {1180-hip} 1028 L {1181-hip} 1042 "
                     f"Q 600 1066 {hip+18} 1042 Z", "#ad7244")
    # Broad, shallow scallops keep the fleece edge attached at both shoulders.
    fur = [
        path("M 551 731 Q 557 724 571 726 Q 568 755 598 784 "
             "Q 610 806 595 821 Q 577 838 556 822 Q 535 842 514 825 "
             "Q 487 828 480 809 Q 454 816 446 795 Q 438 780 454 769 "
             "Q 496 743 551 731 Z", "#f3d9a5", CREAM_INK, 8),
        path("M 452 783 Q 478 781 495 779 Q 510 803 539 799 Q 559 812 580 803 Q 590 801 600 803 "
             "Q 599 824 578 826 Q 565 829 556 817 Q 532 839 516 821 Q 486 824 483 804 "
             "Q 459 813 452 793 Z", "#d9b178"),
        path("M 465 771 Q 500 749 550 739 Q 527 753 506 767 Q 480 783 465 783 Z", "#ffedc6"),
    ]
    wing = "M 633 886 Q 643 881 650 892 Q 665 884 679 881 Q 681 891 674 897 Q 679 900 673 906 Q 664 912 650 914 Q 640 928 630 914 Q 613 912 607 904 Q 604 898 610 896 Q 602 890 605 883 Q 621 886 633 892 Z"
    wing = f'<g transform="translate(4,-162) scale(1,1.18)">{path(wing, "#e4ab58", "#614126", 5)}</g>'

    def mirror(parts):
        return '<g transform="translate(1200 0) scale(-1 1)">' + "".join(parts).replace("#4e9493", "#387a7e").replace("#ac6b40", "#a3653d") + '</g>'

    return "".join([
        '<g transform="translate(0,-1)">', *boot, mirror(boot), "</g>", *trousers, boot_top, mirror([boot_top]),
        *left_sleeve, mirror(left_sleeve), *jacket,
        strap, strap_light, mirror([strap, strap_light]), belt, belt_high,
        band(562, 1019, 76, 66, 15, "#d8a056", LEATHER_INK),
        band(578, 1035, 44, 32, 6, "#70422c", "#754d2e", 4),
        path("M 572 1031 Q 572 1026 584 1026 H 614", "none", "#f8d48e", 5), wing,
        *fur, mirror(fur),
    ])


def render(sex):
    width, height = SIZE
    source = f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}">{costume(sex)}</svg>'
    loader = GdkPixbuf.PixbufLoader.new_with_type("svg")
    loader.write(source.encode())
    loader.close()
    success, data = loader.get_pixbuf().save_to_bufferv("png", [], [])
    assert success
    return Image.open(BytesIO(data)).convert("RGBA")
