"""Dựng các lớp concept ở tọa độ V3 và xuất các tờ duyệt SD-11."""
from io import BytesIO
from math import dist
from pathlib import Path

import gi
from PIL import Image, ImageChops, ImageDraw, ImageFont

gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf

OUT = Path(__file__).resolve().parent
BASE = OUT.parents[4] / "2026-12-17/chibi-v2/out/nv0e-v3"
SIZE = (1200, 1800)
INK = "#473332"
HAIR = "#594558"
BLACK = "#24232e"
CREAM = "#fff4db"
GOLD = "#c19155"
SKIN = "#f7bc9d"
EYES = {
    "nam": ((463, 467, 116, 139), (625, 467, 116, 139)),
    "nu": ((436, 444, 141, 160), (622, 444, 141, 160)),
}


def p(d, fill="none", stroke="none", w=8):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{w}"/>'


def render(parts):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="1800"><g stroke-linejoin="round" stroke-linecap="round">{"".join(parts)}</g></svg>'
    loader = GdkPixbuf.PixbufLoader.new_with_type("svg")
    loader.write(svg.encode())
    loader.close()
    _, png = loader.get_pixbuf().save_to_bufferv("png", [], [])
    return Image.open(BytesIO(png)).convert("RGBA")


def back():
    return render([
        p("M427 348 C393 388 378 459 379 517 C376 601 388 627 358 680 "
          "C329 727 308 773 338 821 C365 861 306 875 310 921 C317 966 356 979 391 963 "
          "C389 997 425 1028 483 1012 C523 1000 531 964 568 975 "
          "C649 995 667 1022 735 1009 C774 1001 795 974 803 949 "
          "C828 974 875 952 886 919 C890 890 848 878 868 834 C901 767 852 720 828 673 "
          "C793 603 848 546 824 464 C813 391 731 357 685 364 Z", "#c1a8cb", HAIR, 9),
        p("M428 458 C409 542 426 612 392 680 C362 732 350 773 378 819 C405 867 356 898 343 922 "
          "C375 913 417 854 405 813 C395 760 433 720 456 664 Z", "#f1dce9"),
        p("M419 772 C394 836 427 870 387 923 C365 954 372 967 391 963 "
          "C389 997 425 1028 483 1012 C453 991 457 959 475 936 C503 897 473 842 477 797 Z", "#94789f"),
        p("M772 473 C802 526 768 599 799 662 C817 707 858 746 850 782 C849 814 818 842 840 883 "
          "C846 900 860 913 870 918 C834 920 805 870 813 824 C820 785 805 754 771 724 C733 696 723 608 741 547 Z", "#eddbea"),
        p("M721 674 C730 736 788 766 785 810 C780 869 747 897 766 940 "
          "C776 958 791 956 803 949 C795 982 760 1009 735 1009 C681 1014 664 998 640 987 Z", "#997fa8"),
        p("M405 681 C370 737 365 776 390 823 C404 852 387 887 355 912 M795 660 C834 738 877 772 837 836 "
          "M783 820 C765 873 740 907 766 940", "none", "#785e82", 6),
    ])


def front():
    return render([
        # Far ear pad and band sit on the hair silhouette.
        p("M386 481 C371 395 396 298 460 234 C512 180 577 172 622 176 C708 176 774 223 808 297 "
          "C834 346 843 408 839 521 L811 535 C822 436 808 343 766 281 C724 217 662 199 602 200 "
          "C497 199 406 284 406 418 L415 478 Z", "#bac0cc", "#514b59", 9),
        p("M402 333 C419 270 459 223 518 199 C575 177 640 179 696 198",
          "none", "#f6f6f2", 8),
        # Mái lệch draws up above the protected eyebrow/eye windows.
        p("M383 406 C367 327 401 270 461 231 C519 194 588 186 653 205 C720 206 780 255 802 323 "
          "C826 376 809 456 804 512 C800 555 799 599 808 634 C822 682 827 731 785 777 "
          "C768 795 751 815 753 836 C717 817 719 773 746 730 C768 691 747 662 746 638 "
          "C748 624 769 615 773 603 C766 564 769 515 772 465 C773 402 742 342 685 319 "
          "C664 371 637 418 589 460 C598 429 606 404 601 381 C553 418 486 441 430 433 "
          "C429 484 430 538 425 586 C420 611 428 642 449 658 C406 664 379 628 382 581 C382 541 391 487 389 455 "
          "C369 444 350 423 348 400 C361 407 373 409 383 406 Z", "#eee0e3", HAIR, 9),
        p("M349 400 C401 434 457 375 518 333 C576 292 640 276 685 319 C664 371 637 418 589 460 "
          "C603 428 621 389 616 367 C650 350 663 325 665 316 C612 325 555 404 474 423 C407 443 371 431 349 400 Z", "#b69ac1"),
        p("M411 327 C462 252 536 223 595 220 C627 220 654 223 678 245 "
          "C588 226 514 277 454 330 C430 350 403 367 392 363 Z", "#fff4ec"),
        p("M373 415 C456 409 516 322 605 306 C624 302 653 302 669 312 C615 314 580 347 542 371 "
          "C484 408 417 440 373 415 Z", "#fff6ef"),
        p("M391 455 C406 450 419 442 430 433 C429 491 429 548 419 588 C417 612 428 642 447 656 "
          "C414 646 399 626 401 597 C412 547 404 488 391 455 Z", "#aa90b6"),
        p("M685 319 C729 327 768 366 785 419 C803 483 781 554 791 616 C811 669 818 729 776 767 "
          "C760 785 751 816 753 836 C725 817 735 773 756 744 C786 703 775 672 763 634 "
          "C767 604 770 561 772 520 C776 466 776 376 685 319 Z", "#ae94bc"),
        p("M777 637 C804 684 810 719 776 757 C768 767 753 788 750 804 "
          "C747 777 765 748 774 729 C793 693 779 662 777 637 Z", "#fff1eb"),
        p("M386 405 C458 399 504 337 553 312 C605 285 656 281 685 319 "
          "M685 319 C713 278 678 233 650 210 M784 377 C801 422 803 464 795 504", "none", "#8f729a", 6),
        # Tie and bow placed beside the crown band.
        p("M781 302 C766 290 761 269 754 251 C776 244 793 249 814 267 C842 247 867 252 887 265 "
          "C889 286 883 306 867 315 L880 343 L849 336 L836 364 L810 311 C798 317 788 310 781 302 Z",
          "#c4a7d8", HAIR, 8),
        p("M768 258 C784 255 797 266 808 278 L805 289 C787 286 777 274 768 258 "
          "M826 275 C844 261 869 262 878 269 C864 272 854 284 826 288 Z", "#f0dbf5"),
        p("M808 271 Q817 268 826 278 L828 296 Q815 304 805 296 L803 284 Z", "#e6cbec", HAIR, 6),
        # Headset cups entirely lateral to x763 at eye height.
        p("M807 477 C833 471 851 492 853 521 C855 563 841 608 816 617 C794 625 768 607 769 574 "
          "C768 526 783 487 807 477 Z", "#6b687b", "#453d50", 9),
        p("M815 486 C839 492 839 541 826 576 C819 597 806 609 794 602 C776 592 776 559 788 526 C795 503 803 491 815 486 Z",
          "#d9dbe4", "#514c60", 6),
        p("M813 495 C824 497 821 530 810 560 C802 584 796 588 789 583 C786 560 800 510 813 495 Z", "#fff8ed"),
        p("M806 594 C791 622 746 638 673 646", "none", "#453d50", 23),
        p("M807 591 C791 619 746 635 673 643", "none", "#bfc3cf", 11),
        p("M678 627 Q692 625 698 639 Q700 654 685 660 L652 664 Q630 663 629 648 Q630 637 646 633 Z",
          "#646176", "#453d50", 7),
        p("M644 642 Q668 632 687 633", "none", "#d9dbe4", 5),
    ])


def legs():
    parts = []
    for mirrored in (False, True):
        group = [
            p("M471 1162 C470 1201 479 1244 484 1273 C493 1304 479 1324 484 1364 "
              "L496 1471 Q523 1490 554 1465 L569 1365 C573 1333 563 1307 575 1271 L590 1166 Z",
              SKIN, "#743f32"),
            p("M472 1209 Q529 1226 582 1207 L576 1254 Q526 1260 481 1244 Z", "#d98f7d"),
            p("M486 1268 Q535 1291 577 1268 C565 1308 573 1333 569 1365 L554 1465 "
              "Q524 1484 495 1464 L483 1365 C480 1327 493 1308 486 1268 Z", BLACK, INK),
            p("M497 1295 Q517 1302 535 1302 C529 1347 519 1392 519 1445 L504 1457 "
              "C499 1402 486 1355 497 1295 Z", "#47444f"),
            p("M488 1287 Q528 1307 570 1289", "none", "#655d6b", 6),
            p("M478 1397 Q520 1384 559 1398 L568 1456 C576 1477 589 1498 591 1517 "
              "L590 1537 C580 1557 488 1566 456 1546 C446 1537 450 1516 456 1496 "
              "L477 1447 Z", CREAM, INK, 8),
            p("M557 1412 L565 1459 C574 1478 583 1498 585 1515 C567 1533 535 1541 515 1538 "
              "Q553 1526 549 1506 L533 1474 L534 1431 Z", "#c8bac4"),
            p("M453 1515 Q501 1538 590 1514 L590 1538 C580 1557 488 1566 456 1546 Q448 1538 453 1515 Z",
              "#d4c4be", INK, 7),
            p("M461 1523 Q511 1541 581 1524 L581 1532 Q506 1547 463 1533 Z", "#fff6e3"),
            p("M480 1410 Q512 1422 558 1408 L561 1434 Q511 1445 479 1432 Z", "#d1b58b", "#73544a", 5),
            p("M462 1506 Q503 1479 548 1504 M493 1452 L550 1464 M489 1473 L546 1480", "none", "#786976", 6),
        ]
        if mirrored:
            parts.append('<g transform="translate(1200 0) scale(-1 1)">' + "".join(group) + "</g>")
        else:
            parts.extend(group)
    return parts


def skirt():
    return [
        p("M489 1011 Q601 1028 710 1011 C729 1070 759 1146 779 1193 "
          "C745 1214 714 1224 682 1214 C654 1233 621 1230 598 1225 C566 1233 543 1231 516 1216 "
          "C482 1221 451 1211 421 1192 C440 1141 475 1070 489 1011 Z", BLACK, INK, 9),
        p("M504 1046 L548 1047 L515 1210 Q482 1219 459 1206 Z M565 1050 L609 1051 L620 1226 "
          "Q579 1233 549 1224 Z M628 1049 L678 1047 L717 1215 Q700 1221 681 1213 Z", "#494552"),
        p("M435 1153 Q477 1174 526 1176 Q593 1195 669 1182 Q725 1179 764 1155 "
          "L777 1185 Q736 1206 676 1207 Q608 1220 520 1208 Q468 1203 423 1183 Z", "#c1c4d1"),
        p("M478 1172 Q502 1178 525 1178 L519 1204 L467 1195 Z M563 1186 Q596 1191 616 1187 "
          "L618 1212 L557 1211 Z M680 1183 Q698 1181 712 1178 L721 1200 L684 1206 Z", "#e8e5e4"),
        p("M549 1047 L516 1216 M610 1047 L620 1227 M665 1043 L681 1213 M705 1043 L722 1216",
          "none", "#2e2731", 6),
        p("M486 1012 Q600 1027 714 1011 L718 1058 Q612 1078 481 1056 Z", "#393442", INK, 8),
        p("M570 1026 L630 1026 L630 1060 L570 1060 Z", "#ddd6db", "#6a5360", 6),
        p("M581 1036 L619 1036 L619 1050 L581 1050 Z", "#897888"),
    ]


def torso():
    return [
        p("M552 676 Q600 665 648 676 L647 713 Q646 738 679 752 L660 819 L538 819 L521 753 "
          "Q552 741 552 713 Z", SKIN, "#6b3a2e", 8),
        p("M556 689 Q598 711 644 689 L644 713 Q605 738 556 720 Z", "#d98c78"),
        p("M506 754 L550 741 Q599 791 652 740 L702 753 L714 1019 Q603 1053 486 1019 Z",
          BLACK, INK, 8),
        p("M540 844 Q603 867 659 838 L647 980 Q606 998 554 984 Z", "#43404b"),
        p("M591 1005 C561 935 560 813 546 742 C499 736 448 756 420 773 "
          "L463 867 C479 924 471 985 483 1023 Q517 1034 591 1024 Z", CREAM, INK, 8),
        p("M610 1005 C639 932 638 813 654 742 C701 736 752 756 780 773 "
          "L737 867 C721 924 729 985 717 1023 Q683 1034 610 1024 Z", CREAM, INK, 8),
        p("M474 868 C492 910 481 981 495 1018 L581 1020 L570 986 Q524 1004 508 973 L513 859 Z "
          "M727 859 C710 932 729 984 714 1019 L619 1020 L633 988 C673 998 691 965 700 896 Z", "#c6bac3"),
        p("M501 768 L540 744 Q555 808 558 859 L589 992 L518 923 L529 864 L502 848 Z "
          "M699 768 L660 744 Q645 808 642 859 L611 992 L682 923 L671 864 L698 848 Z",
          "#f6ead7", "#77554e", 7),
        p("M518 797 L546 821 L557 874 L578 961 L536 920 L544 866 L518 846 Z "
          "M682 797 L654 821 L643 874 L622 961 L664 920 L656 866 L682 846 Z", "#c6c0cf"),
        p("M518 797 L553 856 L518 846 Z M544 867 L562 899 L536 920 Z M682 797 L648 858 L682 846 Z "
          "M656 867 L638 899 L664 920 Z", "#fff9e9"),
        p("M536 922 L555 904 L577 957 Z M664 922 L645 904 L623 957 Z", "#978b9f"),
        p("M505 774 L507 847 L534 863 L523 919 L587 992 L582 1019 M695 774 L693 847 L666 863 "
          "L677 919 L613 992 L618 1019 M489 1011 Q523 1024 575 1013 M625 1013 Q677 1024 711 1011",
          "none", GOLD, 10),
    ]


def sleeves(point):
    right = [
        p("M734 754 Q773 750 788 782 C807 816 839 879 869 918 Q887 949 862 977 "
          "L740 1059 L700 1003 Q749 969 799 934 L735 861 L698 823 Z", CREAM, INK, 8),
        p("M750 819 C784 851 808 911 826 928 Q835 939 819 952 L725 1026 L740 1059 "
          "L862 977 Q887 949 869 918 Q821 868 784 796 Z", "#c7bbc4"),
        p("M710 771 Q735 749 771 751 L817 805 L771 827 L729 813 Z", CREAM, INK, 8),
        p("M727 776 L770 760 L800 801 L770 811 Z", "#e4cfbc"),
        p("M738 770 L767 755 L792 784 L771 777 Z", "#fff9ee"),
        p("M715 772 L769 756 L808 802 M756 1044 L723 990", "none", GOLD, 10),
        p("M722 1004 Q696 997 680 1015 L663 1030 Q657 1042 674 1045 "
          "L683 1043 Q671 1057 684 1064 Q690 1073 702 1066 Q710 1074 721 1066 L746 1044 Z",
          SKIN, "#6b3a2e", 8),
        p("M735 1040 L711 1061 L697 1065 L680 1053 L694 1045 L712 1042 Z", "#df917f"),
        p("M687 1042 Q698 1032 708 1029 M687 1058 L706 1049", "none", "#985447", 5),
    ]
    left = [
        p("M445 752 Q409 756 394 790 L362 865 L352 765 L297 773 "
          "C294 825 298 900 307 943 Q318 982 350 974 C387 970 429 905 457 866 L500 826 Z",
          CREAM, INK, 8),
        p("M301 785 L319 783 C315 837 320 915 338 938 C354 958 394 907 430 849 "
          "L443 882 C415 922 379 967 350 974 Q318 982 307 943 C299 904 295 826 301 785 Z", "#c7bbc4"),
        p("M490 771 Q465 749 429 751 L383 805 L429 827 L471 813 Z", CREAM, INK, 8),
        p("M470 774 L431 759 L397 801 L430 815 Z", "#e4cfbc"),
        p("M415 787 L432 756 L465 770 L438 774 Z", "#fff9ee"),
        p("M484 772 L431 756 L392 802 M300 806 L354 797", "none", GOLD, 10),
    ]
    if point:
        left += [
            p("M300 773 C296 751 284 742 281 722 Q280 710 289 704 Q298 698 307 708 "
              "L306 635 Q305 619 317 618 Q332 617 333 635 L340 699 Q354 692 361 708 "
              "Q379 705 383 720 L383 745 Q376 767 353 779 L351 792 L300 791 Z",
              SKIN, "#6b3a2e", 8),
            p("M362 723 Q377 722 376 739 Q368 762 343 771 L345 788 L329 787 L331 757 Z", "#df917f"),
            p("M308 709 L323 724 M339 701 L343 717 M360 710 L364 722", "none", "#985447", 5),
        ]
    else:
        left += [
            p("M300 784 Q282 758 292 730 L318 702 L352 710 Q362 719 362 738 "
              "L348 775 L349 794 L301 797 Z", SKIN, "#6b3a2e", 8),
            p("M303 674 L343 669 L352 758 Q354 773 338 777 L325 778 Q312 778 310 764 Z", "#494655", INK, 8),
            p("M295 672 C280 658 276 637 284 620 C294 594 326 589 345 603 C367 619 368 646 351 670 "
              "Q322 687 295 672 Z", "#b9b7c6", INK, 8),
            p("M287 632 Q318 642 361 620 M286 645 Q320 657 361 632 M296 663 Q326 669 352 652",
              "none", "#777080", 5),
            p("M296 618 Q311 603 332 605", "none", "#f0e7e9", 6),
            p("M296 755 Q290 742 307 735 Q292 726 306 717 Q295 708 314 701 "
              "L332 702 Q343 706 340 715 L348 727 Q349 733 340 738 Q351 744 342 752 "
              "L320 762 Q303 767 296 755 Z", SKIN, "#6b3a2e", 7),
            p("M307 735 Q319 730 338 730 M308 717 Q325 711 340 715", "none", "#985447", 5),
        ]
    return right + left


def outfit(point=False):
    return render(legs() + skirt() + torso() + sleeves(point))


def original(name, sex):
    return Image.open(BASE / f"{name}-{sex}.png").convert("RGBA")


def head(sex):
    im = Image.new("RGBA", SIZE)
    for part in ("dau-tron", "mieng-ma", "mat-trang", "mat-trong", "mat-sang", "long-may"):
        layer = original(part, sex)
        if part == "mat-trong":
            rgb = (255, 159, 15) if sex == "nam" else (6, 245, 224)
            gray = layer.getchannel("R")
            layer = Image.merge("RGBA", tuple(gray.point([round(v * k / 255) for v in range(256)])
                                            for k in rgb) + (layer.getchannel("A"),))
        im.alpha_composite(layer)
    return im


def stack(*parts):
    result = Image.new("RGBA", SIZE)
    for part in parts:
        result.alpha_composite(part)
    return result


def font(size, bold=False):
    face = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    return ImageFont.truetype(face, size)


def panel(file, title, items):
    w = 350
    board = Image.new("RGB", (w * len(items), 649), "#eeebef")
    draw = ImageDraw.Draw(board)
    draw.text((24, 21), title, fill="#292437", font=font(24, True))
    for i, (label, im) in enumerate(items):
        x = i * w
        draw.rounded_rectangle((x + 10, 70, x + w - 10, 631), radius=20, fill="#d9d5dd")
        draw.text((x + 24, 87), label, fill="#292437", font=font(16, True))
        sprite = im.resize((w, 525), Image.Resampling.LANCZOS)
        board.paste(sprite, (x, 83), sprite)
    board.save(OUT / file)


def small(items):
    board = Image.new("RGB", (660, 365), "#eeebef")
    draw = ImageDraw.Draw(board)
    for y, divisor, title in ((21, 12, "960 × 540 · 1/12"), (204, 18, "640 × 360 · 1/18")):
        draw.text((19, y), title, fill="#292437", font=font(17, True))
        for index, (label, im) in enumerate(items):
            x = index * 165
            draw.rounded_rectangle((x + 7, y + 29, x + 157, y + (155 if divisor == 12 else 137)),
                                   10, fill="#817b87")
            sprite = im.resize(tuple(round(n / divisor) for n in SIZE), Image.Resampling.NEAREST)
            board.paste(sprite, (x + (165 - sprite.width) // 2, y + (19 if divisor == 12 else 37)), sprite)
            draw.text((x + 82, y + (158 if divisor == 12 else 139)), label, anchor="mt",
                      fill="#292437", font=font(12))
    board.save(OUT / "thu-nho.png")


def mask(im):
    return im.getchannel("A").point(lambda a: 255 if a >= 128 else 0)


def boxes(im, parts):
    board = Image.new("RGB", SIZE, "#e8e4eb")
    board.paste(im, (0, 0), im)
    colors = ("#6765b8", "#c65b41", "#a04abc")
    for layer, color in zip(parts, colors):
        tint = Image.new("RGB", SIZE, color)
        board.paste(tint, (0, 0), mask(layer).point(lambda value: value * 65 // 255))
    draw = ImageDraw.Draw(board)
    for (x, y, w, h), color, label in (
        ((20, 716, 1160, 1024), "#973731", "Hộp Áo (20, 716, 1160, 1024)"),
        ((310, 175, 580, 551), "#443485", "Vùng đầu (310, 175, 580, 551)"),
    ):
        draw.rectangle((x, y, x + w - 1, y + h - 1), outline=color, width=4)
        label_x = x + 8 if x > 20 else 860
        draw.text((label_x, y - 28), label, font=font(20), fill=color)
    for sex, color in (("nam", "#005368"), ("nu", "#176d42")):
        for x, y, w, h in EYES[sex]:
            draw.rectangle((x, y, x + w - 1, y + h - 1), outline=color, width=3)
        draw.text((910, 520 if sex == "nam" else 553), f"Cửa sổ mắt {sex}", font=font(20), fill=color)
    draw.line((310, 751, 887, 751), fill="#863300", width=2)
    draw.ellipse((592, 743, 608, 759), fill="#863300")
    draw.text((900, 741), "Ổ cổ (600, 751)", font=font(20), fill="#863300")
    draw.line((320, 1560, 879, 1560), fill="#863300", width=3)
    draw.text((900, 1546), "Đế y1560", font=font(20), fill="#863300")
    draw.text((28, 32), "Alpha ≥128", font=font(25, True), fill="#292437")
    for i, (label, color) in enumerate(zip(("Đầu sau", "Áo", "Đầu trước"), ("#8383e0", "#e68f77", "#a363c5"))):
        x = 28 + i * 180
        draw.rectangle((x, 78, x + 26, 104), fill=color)
        draw.text((x + 35, 79), label, font=font(20), fill="#292437")
    sheet = Image.new("RGB", (1560, 1800), "#e8e4eb")
    sheet.paste(board, (0, 0))
    legend = ImageDraw.Draw(sheet)
    for i, (label, layer, color) in enumerate(zip(("Đầu sau", "Áo", "Đầu trước"), parts, colors)):
        y = i * 570
        legend.text((1225, y + 30), label, font=font(24, True), fill="#292437")
        silhouette = mask(layer).resize((360, 540), Image.Resampling.NEAREST)
        sheet.paste(color, (1200, y + 40, 1560, y + 580), silhouette)
    sheet.save(OUT / "hop-va-neo.png")


def verify(parts, point, heads, fits, pointing):
    _, body, fore = parts
    for name, im in zip(("dau-sau", "ao", "dau-truoc"), parts):
        assert im.mode == "RGBA" and im.size == SIZE and im.getchannel("A").getextrema() == (0, 255)
        assert not any(g > max(r, b) + 32 for r, g, b, a in im.getdata() if a)
        print(name, "alpha box", mask(im).getbbox())
    for im in (body, point):
        sole = mask(im).getbbox()[3] - 1
        print("Đế", sole)
        assert abs(sole - 1560) <= 2
    neck_top = mask(body).crop((600, 650, 601, 731)).getbbox()[1] + 650
    for sex, chin in (("nam", 702), ("nu", 701)):
        assert chin - neck_top >= 18
        for x, y, w, h in EYES[sex]:
            rect = (x, y, x + w, y + h)
            assert not fore.getchannel("A").crop(rect).getbbox(), (sex, rect)
            source = heads[sex].crop(rect)
            opaque = source.getchannel("A").point(lambda a: 255 if a == 255 else 0)
            previews = (fits[sex], pointing) if sex == "nu" else (fits[sex],)
            for preview in previews:
                diff = ImageChops.difference(preview.crop(rect), source)
                assert not Image.composite(diff, Image.new("RGBA", diff.size), opaque).getbbox(alpha_only=False)
        print(sex, "cửa sổ mắt: 0 alpha lớp trước, pixel mặt đặc trùng nguồn",
              "· cổ khuất trên trục x600:", chin - neck_top, "px")
    for name, joints in {
        "Tay micro": ((459, 806), (344, 925), (326, 769)),
        "Tay chỉ": ((459, 806), (344, 925), (326, 769)),
        "Tay hông": ((740, 806), (834, 943), (707, 1035)),
        "Chân T": ((534, 1091), (530, 1294), (524, 1440)),
        "Chân P": ((666, 1091), (670, 1294), (675, 1441)),
    }.items():
        lengths = [round(dist(a, b), 1) for a, b in zip(joints, joints[1:])]
        refs = (203, 147) if name.startswith("Chân") else (166, 157)
        assert all(abs(a - b) <= 12 for a, b in zip(lengths, refs))
        print(name, joints, lengths)


def main():
    rear, front_layer = back(), front()
    body, point = outfit(), outfit(point=True)
    for filename, im in (("dau-sau", rear), ("ao", body), ("dau-truoc", front_layer)):
        im.save(OUT / f"{filename}.png")
    base_hair = Image.new("L", SIZE)
    for sex in EYES:
        for part in ("toc-sau", "toc-truoc"):
            base_hair = ImageChops.lighter(base_hair, original(part, sex).getchannel("A"))
    keep = base_hair.point(lambda a: 0 if a else 255)
    hair_mask = Image.new("RGBA", SIZE, "white")
    hair_mask.putalpha(keep)
    hair_mask.save(OUT / "mat-na-toc.png")

    heads = {sex: head(sex) for sex in EYES}
    fits = {sex: stack(rear, body, im, front_layer) for sex, im in heads.items()}
    pointing = stack(rear, point, heads["nu"], front_layer)
    for sex, im in fits.items():
        im.save(OUT / f"ghep-{sex}.png")
    defaults = {sex: original("ghep-lai", sex) for sex in EYES}
    panel("dao-cu.png", "Set Idol Sân Khấu  ·  Hai phương án", [
        ("1 · Cầm micro", fits["nu"]), ("2 · Chỉ lên trời", pointing)])
    panel("so-voi-bo-mac-dinh.png", "Set Idol Sân Khấu  ·  So tỷ lệ với NV0e V3", [
        ("Idol · khung nữ", fits["nu"]), ("NV0e V3 · nữ", defaults["nu"]),
        ("NV0e V3 · nam", defaults["nam"]), ("Idol · khung nam", fits["nam"])])
    small([("Idol · micro", fits["nu"]), ("Idol · chỉ tay", pointing),
           ("NV0e V3 · nữ", defaults["nu"]), ("NV0e V3 · nam", defaults["nam"])])
    boxes(fits["nu"], (rear, body, front_layer))
    verify((rear, body, front_layer), point, heads, fits, pointing)


if __name__ == "__main__":
    main()
