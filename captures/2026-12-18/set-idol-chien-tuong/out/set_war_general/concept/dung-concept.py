"""Dựng concept Chiến Tướng ở canvas nguồn V3 và xuất tờ duyệt SD-11."""
from io import BytesIO
from math import dist
from pathlib import Path

import gi
from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps

gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf

OUT = Path(__file__).resolve().parent
BASE = OUT.parents[4] / "2026-12-17/chibi-v2/out/nv0e-v3"
IDOL = OUT.parents[1] / "set_stage_idol/concept/ghep-nu.png"
SIZE = (1200, 1800)
EYES = ((463, 467, 116, 139), (625, 467, 116, 139))
METAL = "#513125"
BRONZE = "#bd7845"
LIT = "#e8ac65"
GLINT = "#ffe1a0"
SHADE = "#885032"
CLOTH = "#762c38"
RED = "#a53b46"
RED_LIT = "#c75152"
RED_SHADE = "#542331"
RED_INK = "#48232d"
INK = "#342730"
BLACK = "#41333e"
SLATE = "#675060"
SKIN = "#ffc099"
SKIN_SHADE = "#e99177"
SKIN_INK = "#6b3a2e"


def path(d, fill="none", stroke="none", width=8):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>'


def ellipse(x, y, rx, ry, fill, stroke="none", width=8):
    return (f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" '
            f'stroke="{stroke}" stroke-width="{width}"/>')


def mirror(parts):
    return '<g transform="translate(1200 0) scale(-1 1)">' + "".join(parts) + "</g>"


def render(parts):
    svg = ('<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="1800">'
           '<g stroke-linejoin="round" stroke-linecap="round">' + "".join(parts) + "</g></svg>")
    loader = GdkPixbuf.PixbufLoader.new_with_type("svg")
    loader.write(svg.encode())
    loader.close()
    _, png = loader.get_pixbuf().save_to_bufferv("png", [], [])
    return Image.open(BytesIO(png)).convert("RGBA")


def rear_head():
    return [
        path("M381 328 Q429 245 598 246 Q756 246 816 326 L837 494 Q849 579 797 647 "
             "Q744 682 706 649 L488 649 Q429 676 395 637 Q351 610 363 527 Z", "#54414e", "#30222a", 9),
        path("M778 523 Q841 555 841 603 Q841 635 818 649 L840 676 Q795 685 769 646 "
             "Q749 621 746 591 Z", "#54414e", "#30222a", 9),
        path("M789 572 Q822 589 818 616 Q802 605 786 600 Z", SLATE),
        path("M789 580 Q810 581 830 594 L829 610 Q807 603 787 601 Z", RED, RED_INK, 6),
        path("M388 423 Q363 486 379 584 Q388 628 410 641 L435 617 L425 419 Z", SHADE, METAL, 9),
        path("M812 423 Q837 486 821 584 Q812 628 790 641 L765 617 L775 419 Z", SHADE, METAL, 9),
    ]


def face():
    eye = [
        path("M462 516 Q472 487 507 483 Q549 478 571 511 Q580 540 559 568 "
             "Q540 592 503 582 Q468 570 462 539 Z", "#fff2dd"),
        ellipse(524, 532, 34, 47, "#a75d32", "#713d2a", 6),
        path("M496 537 Q506 555 527 556 Q542 556 551 542 Q545 569 526 574 Q505 574 496 552 Z",
             "#edaa4f"),
        ellipse(526, 524, 18, 28, "#3d2830"),
        ellipse(515, 508, 11, 13, "#fff9ed"),
        ellipse(538, 546, 5, 6, "#ffe5a3"),
        path("M464 529 Q464 506 480 494 Q516 465 552 492 Q567 503 571 517", "none", "#50302f", 11),
        path("M482 570 Q512 590 540 580", "none", "#b26751", 5),
        path("M466 450 Q497 425 528 435 Q547 440 568 458 Q565 465 552 462 "
             "Q505 442 471 461 Q463 462 466 450 Z", "#553431"),
    ]
    return [
        path("M444 457 C428 428 395 441 394 471 C390 501 407 547 427 557 L462 552 Z",
             SKIN, SKIN_INK, 9),
        path("M756 457 C772 428 805 441 806 471 C810 501 793 547 773 557 L738 552 Z",
             SKIN, SKIN_INK, 9),
        path("M430 448 Q432 348 487 316 Q539 274 606 278 Q720 278 756 368 Q784 415 772 520 "
             "Q771 579 734 633 Q689 688 620 697 Q603 700 584 697 Q503 690 453 630 "
             "Q422 592 424 532 Q422 484 430 448 Z", SKIN, SKIN_INK, 9),
        path("M755 403 Q778 457 763 536 Q754 592 722 631 Q675 678 615 685 Q545 687 500 658 "
             "Q550 693 584 697 Q604 700 624 695 Q693 681 734 633 Q773 576 772 520 "
             "Q785 438 755 403 Z", "#dc8c70"),
        path("M445 455 Q457 371 500 354 Q541 325 574 333 Q501 357 476 418 Q460 449 451 484 Z", "#ffd3aa"),
        path("M454 580 Q478 565 501 587 Q507 602 489 610 Q467 612 454 598 Z "
             "M748 580 Q724 565 701 587 Q695 602 713 610 Q735 612 748 598 Z", "#ee987e"),
        *eye, mirror(eye),
        path("M595 576 Q592 588 604 591", "none", "#b96852", 6),
        path("M575 629 Q598 647 629 625", "none", SKIN_INK, 8),
        path("M587 654 Q602 658 615 651", "none", "#d87d63", 6),
    ]


def helmet():
    guard = [
        path("M388 388 Q417 397 456 422 L451 473 Q443 500 449 522 L429 585 Q413 576 402 552 "
             "Q376 500 380 444 Z", BRONZE, METAL, 9),
        path("M401 411 Q414 412 436 429 L434 463 Q423 500 426 520 L412 552 Q389 508 390 466 Z", LIT),
        path("M451 473 Q439 503 449 522 L429 585 Q419 580 412 565 L429 520 Q424 487 439 454 Z", SHADE),
        path("M397 440 L401 486 Q403 508 415 528", "none", GLINT, 7),
        path("M447 536 Q454 559 455 593 L440 579 L432 568 Z", BLACK, INK, 7),
    ]
    return [
        # Horsehair tassel sweeps away from the point across the top of the helmet.
        path("M605 181 Q612 124 666 105 Q721 85 772 116 Q813 137 850 121 Q837 157 801 173 "
             "Q828 173 851 161 Q835 196 795 207 Q766 215 738 199 Q760 224 792 231 "
             "Q757 250 719 230 Q676 215 667 177 Q652 190 646 213 Z", RED, RED_INK, 10),
        path("M636 171 Q657 106 725 111 Q761 109 794 134 Q813 142 837 135 Q811 155 783 153 "
             "Q752 150 725 132 Q690 122 662 146 Z", "#df665b"),
        path("M664 164 Q698 128 737 156 Q761 176 799 170 Q769 188 738 173 Q710 160 693 173 "
             "Q724 213 761 228 Q723 234 694 206 Q672 189 664 164 Z", "#7f2837"),
        path("M674 147 Q705 135 733 147 Q764 169 790 168", "none", "#6b2836", 6),
        path("M557 236 Q563 210 580 194 L602 146 Q607 139 613 148 L635 191 Q651 210 651 234 Z",
             LIT, METAL, 9),
        path("M611 152 L631 196 Q650 215 649 231 L611 229 Z", SHADE),
        *guard, mirror(guard),
        path("M367 403 Q371 336 399 297 Q437 237 509 220 Q550 207 600 210 Q649 207 690 220 "
             "Q764 238 802 297 Q831 341 833 403 L796 433 Q720 438 680 415 Q639 409 600 418 "
             "Q561 409 520 415 Q473 438 404 433 Z", BRONZE, METAL, 10),
        path("M386 368 Q398 316 431 284 Q471 245 531 236 Q482 263 456 299 Q434 335 427 376 Z", LIT),
        path("M424 306 Q467 252 520 243 Q482 259 452 294 L435 323 Z", GLINT),
        path("M679 226 Q759 246 801 316 Q821 352 824 397 L777 415 Q760 393 746 355 "
             "Q718 273 679 226 Z", SHADE),
        path("M528 393 Q521 308 576 228 Q590 209 600 209 Q618 220 634 249 Q669 307 671 395 Z",
             LIT, METAL, 8),
        path("M604 219 Q656 273 663 385 L622 384 Q624 282 604 219 Z", BRONZE),
        path("M584 257 Q557 300 555 347 L572 340 Q583 289 602 258 Z", GLINT),
        path("M374 389 Q407 379 463 383 Q500 382 545 370 Q572 361 600 368 "
             "Q628 361 655 370 Q700 382 737 383 Q793 379 826 389 L831 410 L802 439 "
             "Q764 448 726 426 Q670 401 600 429 Q530 401 474 426 Q436 448 398 439 L369 410 Z",
             LIT, METAL, 9),
        path("M785 401 Q808 399 826 393 L826 414 L799 435 Q765 442 726 423 Q669 397 600 425 "
             "L607 409 Q662 388 714 405 Q762 425 785 401 Z", BRONZE),
        path("M389 397 Q448 404 492 387 Q518 380 550 377", "none", GLINT, 9),
        path("M600 333 L639 363 L628 403 L600 419 L571 402 L562 363 Z", SHADE, METAL, 8),
        path("M600 344 L628 366 L600 407 L574 368 Z", LIT),
        path("M600 345 L615 358 L586 378 L575 368 Z", GLINT),
        path("M600 408 L627 366 L624 397 Z", BRONZE),
    ]


def cape():
    return [
        path("M491 742 Q447 735 402 768 Q370 795 364 861 Q367 943 331 993 "
             "Q378 1012 442 1015 L504 984 L696 984 L758 1015 Q822 1012 868 993 "
             "Q833 941 836 861 Q833 796 797 768 Q753 735 709 742 Z", RED_SHADE, RED_INK, 9),
        path("M397 789 Q387 857 387 912 Q385 973 351 991 Q387 1009 430 1009 Q411 963 428 908 Z "
             "M796 792 Q818 857 810 906 Q804 959 851 991 Q808 1008 772 1009 Q790 943 770 896 Z",
             RED),
        path("M394 902 Q389 977 355 992 M807 900 Q814 968 844 993", "none", RED_LIT, 7),
    ]


def boots():
    left = [
        path("M476 1148 Q515 1130 565 1154 L566 1240 Q560 1281 561 1323 L543 1435 Q516 1462 472 1439 "
             "L464 1342 Q468 1303 458 1262 Z", BLACK, INK, 8),
        path("M470 1248 Q495 1256 513 1253 L505 1327 L499 1409 L478 1418 L475 1347 Z", SLATE),
        path("M466 1330 Q503 1317 550 1334 L545 1395 L538 1452 Q564 1497 554 1534 "
             "Q539 1551 513 1556 Q467 1562 424 1554 Q406 1552 401 1536 Q398 1512 412 1495 "
             "Q435 1469 451 1447 L460 1388 Z", "#443541", INK, 8),
        path("M475 1350 Q499 1344 526 1352 L516 1425 Q506 1445 480 1448 L463 1447 Z", "#765667"),
        path("M461 1378 Q495 1383 545 1379 L544 1405 Q510 1415 457 1404 Z", BRONZE, METAL, 7),
        path("M469 1385 Q492 1391 521 1385 L517 1394 L466 1396 Z", LIT),
        path("M418 1501 Q449 1469 479 1477 Q496 1482 511 1499 Q477 1492 450 1504 Q430 1514 415 1517 Z",
             SLATE),
        path("M401 1524 Q460 1542 552 1514 L555 1535 Q539 1551 513 1556 Q467 1562 424 1554 "
             "Q404 1551 401 1536 Z", SHADE, METAL, 7),
        path("M409 1532 Q465 1545 516 1531 L513 1540 Q459 1551 414 1541 Z", LIT),
        path("M460 1450 Q495 1435 527 1452 M442 1471 Q466 1459 499 1464", "none", INK, 7),
    ]
    return ['<g transform="translate(0 -2)">', *left, mirror(left), "</g>"]


def skirt():
    side = [
        path("M506 1039 L564 1051 L551 1155 L520 1293 Q471 1314 420 1289 L434 1172 "
             "Q444 1100 474 1045 Z", RED, RED_INK, 9),
        path("M479 1071 Q500 1071 537 1086 L517 1253 L497 1288 Q469 1297 443 1283 L459 1168 Z", CLOTH),
        path("M473 1050 Q502 1056 553 1069 L526 1182 Q499 1223 451 1218 L431 1198 Q441 1105 473 1050 Z",
             BRONZE, METAL, 9),
        path("M472 1072 Q492 1073 508 1078 L488 1162 Q469 1186 443 1191 Q455 1110 472 1072 Z", LIT),
        path("M446 1180 Q490 1192 524 1158 L521 1186 Q496 1218 452 1218 L434 1198 Z", SHADE),
        path("M450 1128 Q483 1140 538 1119 M440 1171 Q484 1185 529 1154", "none", METAL, 7),
        path("M460 1090 Q483 1095 496 1093 M452 1246 Q479 1255 507 1251", "none", LIT, 6),
    ]
    return [
        path("M488 1029 Q600 1045 712 1029 L748 1126 Q742 1208 721 1253 Q676 1286 600 1272 "
             "Q524 1286 479 1253 L453 1126 Z", RED_SHADE, RED_INK, 8),
        *side, mirror(side),
        path("M550 1055 Q600 1068 650 1055 L667 1203 Q649 1247 600 1277 Q551 1247 533 1203 Z",
             RED, RED_INK, 9),
        path("M560 1077 Q579 1091 601 1089 L601 1240 Q564 1216 557 1200 Z", RED_LIT),
        path("M607 1101 L641 1087 L653 1200 Q637 1240 602 1267 Z", CLOTH),
        path("M548 1187 Q565 1224 600 1249 Q635 1224 652 1187", "none", LIT, 9),
    ]


def torso():
    parts = [
        path("M545 672 Q599 653 655 672 L653 719 Q655 746 693 767 L664 809 L536 809 L507 767 "
             "Q545 746 547 719 Z", SKIN, SKIN_INK, 8),
        path("M549 686 Q598 715 652 686 L649 722 Q600 739 552 720 Z", SKIN_SHADE),
        path("M449 786 Q466 758 543 740 L601 778 L657 740 Q734 756 753 786 L742 906 L716 1041 "
             "Q600 1067 484 1041 L458 906 Z", CLOTH, RED_INK, 9),
        path("M505 767 L545 738 Q572 768 601 780 Q628 769 655 738 L686 758 "
             "Q662 796 603 819 Q543 797 505 767 Z", RED, RED_INK, 8),
        path("M525 759 Q551 785 598 801 Q649 784 671 756", "none", LIT, 8),
        path("M474 803 Q518 784 600 816 Q682 784 726 803 L728 905 L705 1017 Q600 1053 495 1017 "
             "L472 905 Z", BRONZE, METAL, 10),
        path("M482 813 Q529 800 568 814 L549 997 Q522 1002 504 994 L485 896 Z", LIT),
        path("M688 805 L719 809 L720 898 L698 1013 Q661 1029 635 1027 L648 968 Z", SHADE),
    ]
    # Six broad, overlapping scale plates across two visible rows.
    for y, left, breadth in ((910, 489, 222), (966, 498, 204)):
        for index in range(3):
            x = left + round(index * breadth / 3)
            w = round(breadth / 3)
            tone = (LIT, BRONZE, "#aa6038")[index]
            parts.extend([
                path(f"M{x} {y} q{w//2} -9 {w} 0 l-5 33 q-10 14 {-w//2+5} 21 "
                     f"q{-w//2+10} -5 {-w//2} -21 Z", tone, METAL, 7),
                path(f"M{x+10} {y+8} q19 -4 {w-22} 0", "none", "#e9ad6d", 6),
            ])
    parts.extend([
        ellipse(600, 871, 69, 68, LIT, METAL, 10),
        ellipse(600, 871, 56, 56, "#7e493b", "#995c37", 6),
        ellipse(598, 867, 45, 44, "#f4cd8d"),
        path("M638 845 Q647 887 614 904 Q572 916 555 879 Q585 894 610 870 Z", "#9d6245"),
        path("M560 861 Q568 830 598 827 Q621 827 629 840 Q593 833 572 866 Z", "#fff0bc"),
        path("M485 1002 Q600 1018 715 1002 L717 1063 Q598 1083 483 1063 Z", BLACK, METAL, 9),
        path("M490 1014 Q600 1028 710 1014 M490 1051 Q600 1068 710 1051", "none", LIT, 8),
        path("M559 1007 L641 1007 L654 1035 L635 1068 L567 1068 L546 1035 Z", LIT, METAL, 8),
        path("M573 1022 L627 1022 L633 1035 L622 1053 L578 1053 L567 1035 Z", SHADE),
        path("M578 1030 L623 1030 L623 1041 L578 1041 Z", GLINT),
    ])
    return parts


def shoulder():
    return [
        # The outside ear, eye and broad muzzle form the silhouette of the beast.
        path("M496 790 Q466 761 424 762 L391 739 Q375 740 380 759 L388 791 "
             "Q360 813 353 848 L367 887 Q382 909 412 894 L440 883 L471 872 Q499 852 505 824 Z",
             BRONZE, METAL, 9),
        path("M387 759 L424 777 Q453 771 485 795 L476 821 Q443 795 409 809 L374 832 "
             "Q377 812 400 793 Z", LIT),
        path("M370 861 Q395 873 420 840 Q442 826 473 836 Q487 834 500 821 Q498 853 470 872 "
             "L440 883 L411 894 Q381 910 367 887 L359 869 Z", SHADE),
        path("M375 841 Q393 830 420 834 L430 850 Q415 873 390 876 L368 867 Z", LIT, METAL, 7),
        path("M374 844 Q389 837 401 841 L397 854 L382 858 Z", GLINT),
        path("M422 815 Q440 799 467 807 Q454 825 435 826 Z", METAL),
        path("M435 813 L454 809 L444 819 Z", GLINT),
        path("M389 891 Q408 894 421 882 L415 901 Q405 912 400 901 Z", LIT, METAL, 6),
        path("M448 858 Q469 855 483 840", "none", "#e6a260", 6),
    ]


def spear():
    return [
        path("M239 233 L261 233 L261 1535 Q250 1546 239 1536 Z", RED, RED_INK, 8),
        path("M245 250 L245 1525", "none", "#da6b60", 6),
        path("M234 1491 L266 1491 L264 1546 Q250 1555 236 1546 Z", SHADE, METAL, 8),
        path("M233 757 L267 757 L267 855 L233 855 Z", BLACK, INK, 8),
        path("M235 773 L264 786 M235 796 L264 809 M235 819 L264 832", "none", SLATE, 7),
        path("M250 61 Q261 97 289 135 L281 171 Q271 191 263 223 L266 257 L234 257 "
             "L237 223 Q228 191 219 171 L211 135 Q234 104 250 61 Z", LIT, METAL, 9),
        path("M250 75 L250 218 Q244 189 224 163 L221 138 Q238 114 250 75 Z", GLINT),
        path("M253 84 Q266 113 284 137 L276 165 Q261 193 253 219 Z", SHADE),
        path("M230 218 Q250 212 270 218 L270 245 L230 245 Z", BRONZE, METAL, 8),
        path("M237 226 L263 226", "none", GLINT, 6),
    ]


def sword():
    return [
        '<g transform="rotate(-19 765 1060)">',
        path("M743 1058 L787 1058 L781 1345 Q765 1359 748 1345 Z", CLOTH, RED_INK, 9),
        path("M750 1077 L763 1077 L762 1327 L753 1338 Z", RED_LIT),
        path("M744 1298 L783 1298 L782 1345 Q765 1359 747 1343 Z", BRONZE, METAL, 8),
        path("M753 977 L777 977 L779 1060 L751 1060 Z", BLACK, METAL, 8),
        path("M752 1001 L776 1011 M752 1018 L776 1028", "none", LIT, 6),
        path("M746 974 Q763 957 783 974 L777 993 L753 993 Z", LIT, METAL, 8),
        path("M728 1050 Q765 1062 802 1050 L797 1070 Q765 1085 733 1070 Z", LIT, METAL, 8),
        "</g>",
    ]


def arms(with_spear):
    right = [
        path("M727 778 Q781 761 813 815 Q840 868 863 911 Q882 954 860 984 Q830 1016 767 1065 "
             "L720 1012 L790 947 Q754 907 724 857 Z", CLOTH, RED_INK, 9),
        path("M801 818 Q839 886 851 928 Q860 946 851 963 Q829 990 746 1046 L725 1023 L789 969 "
             "Q814 947 799 923 L775 872 Z", RED_SHADE),
        path("M793 952 Q818 965 840 995 L777 1055 L729 1008 Z", BRONZE, METAL, 9),
        path("M787 964 L816 989 L762 1038 L740 1014 Z", LIT),
        path("M810 985 L826 998 L776 1046 L759 1034 Z", SHADE),
        path("M748 1001 L792 1043 L773 1065 L729 1021 Z", LIT, METAL, 8),
    ]
    if with_spear:
        left = [
            path("M446 781 Q410 765 380 808 L331 883 L284 807 L222 831 Q241 903 285 950 "
                 "Q310 983 344 971 Q382 958 430 896 L478 834 Z", RED, RED_INK, 9),
            path("M231 836 L264 821 Q277 898 317 929 Q336 945 379 910 L420 862 L433 892 "
                 "Q376 960 344 971 Q309 983 285 950 Q245 902 231 836 Z", CLOTH),
            path("M226 827 L286 805 L330 894 Q310 922 276 924 Q247 887 226 827 Z", BRONZE, METAL, 9),
            path("M240 831 L266 821 Q283 873 310 897 L280 911 Q252 873 240 831 Z", LIT),
            path("M236 851 Q261 854 303 831", "none", METAL, 7),
        ]
    else:
        left = [
            path("M453 781 Q403 769 382 810 Q357 865 340 916 Q327 949 344 1006 L353 1121 "
                 "L426 1115 Q422 1039 414 976 Q434 919 465 868 L489 836 Z", RED, RED_INK, 9),
            path("M383 834 Q365 896 356 942 Q350 969 369 1001 L378 1114 L355 1114 L345 1009 "
                 "Q328 957 341 922 Q353 875 383 834 Z", CLOTH),
            path("M350 1010 Q378 999 418 1007 L427 1118 Q393 1136 353 1120 Z", BRONZE, METAL, 9),
            path("M359 1019 L384 1012 L392 1113 L362 1113 Z", LIT),
            path("M354 1094 Q384 1103 425 1090 L427 1117 Q396 1134 354 1120 Z", LIT, METAL, 7),
        ]
    return [*left, *right]


def hands(with_spear):
    if with_spear:
        return [
            path("M232 846 Q212 828 214 803 Q213 777 233 765 Q250 755 264 768 "
                 "Q281 767 289 778 Q296 791 284 805 Q284 827 268 834 L272 839 Z",
                 SKIN, SKIN_INK, 9),
            path("M224 817 Q241 828 270 808 L284 805 Q284 827 268 834 L272 839 L234 846 Z", SKIN_SHADE),
            path("M240 775 Q239 789 263 793 M235 794 Q242 805 267 805", "none", "#a86250", 7),
            path("M728 1008 Q747 1018 763 1039 Q759 1056 743 1062 L714 1073 Q691 1078 687 1064 "
                 "Q681 1061 688 1049 L704 1035 Q708 1012 728 1008 Z", SKIN, SKIN_INK, 8),
            path("M691 1055 Q711 1059 729 1045 L751 1035 L763 1039 Q755 1058 741 1063 "
                 "L714 1073 Q699 1077 690 1068 Z", SKIN_SHADE),
            path("M692 1052 Q707 1043 720 1042 M701 1064 Q717 1054 729 1051", "none", "#a86250", 6),
        ]
    return [
        path("M361 1122 Q389 1127 420 1118 Q427 1136 426 1162 Q424 1189 410 1203 "
             "Q399 1208 393 1197 Q382 1205 374 1193 Q361 1190 356 1177 Q349 1152 361 1122 Z",
             SKIN, SKIN_INK, 8),
        path("M358 1151 Q371 1175 397 1173 Q411 1172 425 1160 Q425 1187 410 1203 "
             "Q399 1208 393 1197 Q382 1205 374 1193 Q360 1185 358 1170 Z", SKIN_SHADE),
        path("M373 1163 L382 1194 M391 1165 L398 1191", "none", "#a86250", 6),
        path("M731 1007 Q742 999 761 1001 L782 1008 Q801 1018 798 1030 Q798 1043 783 1047 "
             "L763 1046 Q749 1059 732 1052 L718 1039 Z", SKIN, SKIN_INK, 8),
        path("M727 1033 Q746 1042 762 1034 Q778 1038 796 1028 Q799 1042 783 1047 "
             "L763 1046 Q749 1059 732 1052 L718 1039 Z", SKIN_SHADE),
        path("M753 1024 Q767 1014 788 1019 M764 1037 Q782 1030 794 1032", "none", "#a86250", 6),
    ]


def outfit(with_spear):
    prop = spear() if with_spear else sword()
    animal = shoulder()
    return render([*cape(), *boots(), *skirt(), *arms(with_spear), *torso(),
                   *animal, mirror(animal), *prop, *hands(with_spear)])


def stack(*layers):
    im = Image.new("RGBA", SIZE)
    for layer in layers:
        im.alpha_composite(layer)
    return im


def mask(im):
    return im.getchannel("A").point(lambda a: 255 if a >= 128 else 0)


def font(size, bold=False):
    return ImageFont.truetype("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf", size)


def board(filename, title, items):
    column = 350
    sheet = Image.new("RGBA", (column * len(items), 632), "#eeebef")
    draw = ImageDraw.Draw(sheet)
    draw.text((24, 20), title, fill="#302837", font=font(23, True))
    for i, (label, im) in enumerate(items):
        left = i * column
        draw.rounded_rectangle((left + 10, 67, left + 340, 613), 18, fill="#dad5dd")
        draw.text((left + 24, 81), label, fill="#302837", font=font(15, True))
        ground = 548
        draw.line((left + 29, ground + 1, left + 321, ground + 1), fill="#bbb2c0", width=1)
        sprite = im.resize((column, 525), Image.Resampling.LANCZOS)
        sheet.alpha_composite(sprite, (left, ground - 455))
    sheet.convert("RGB").save(OUT / filename)


def small(items):
    column = 153
    sheet = Image.new("RGBA", (column * len(items), 361), "#eeebef")
    draw = ImageDraw.Draw(sheet)
    for label_y, divisor, title in ((17, 12, "960 × 540 · 1/12"), (202, 18, "640 × 360 · 1/18")):
        draw.text((17, label_y), title, fill="#302837", font=font(17, True))
        for i, (label, im) in enumerate(items):
            left = i * column
            ground = label_y + (153 if divisor == 12 else 122)
            draw.rounded_rectangle((left + 7, label_y + 28, left + column - 7, ground + 9),
                                   10, fill="#948b99")
            sprite = im.resize(tuple(round(n / divisor) for n in SIZE), Image.Resampling.NEAREST)
            sheet.alpha_composite(sprite, (left + (column - sprite.width) // 2, ground - 1560 // divisor))
            draw.text((left + column // 2, ground + 12), label, anchor="mt", fill="#302837", font=font(12))
    sheet.convert("RGB").save(OUT / "thu-nho.png")


def boxes(avatar, layers):
    sheet = Image.new("RGBA", (1550, 1800), "#eeebef")
    sheet.alpha_composite(avatar, (0, 0))
    colors = ["#5855ad", "#c05240", "#488496", "#8d449f"]
    labels = ["Đầu sau", "Áo + thương", "Mặt riêng", "Đầu trước"]
    for layer, color in zip(layers, colors):
        tint = Image.new("RGBA", SIZE, color)
        tint.putalpha(mask(layer).point(lambda a: a // 5))
        sheet.alpha_composite(tint)
    draw = ImageDraw.Draw(sheet)
    annotations = [
        ((20, 716, 1160, 1024), "#973731", "Hộp Áo (20, 716, 1160, 1024)", (852, 689)),
        ((310, 175, 580, 551), "#443485", "Vùng đầu (310, 175, 580, 551)", (317, 148)),
        (EYES[0], "#005368", "", (0, 0)),
        (EYES[1], "#005368", "Cửa sổ mắt nam", (905, 496)),
    ]
    for (x, y, w, h), color, label, pos in annotations:
        draw.rectangle((x, y, x + w - 1, y + h - 1), outline=color, width=3)
        if label:
            draw.text(pos, label, font=font(20), fill=color)
    draw.line((309, 751, 870, 751), fill="#863300", width=2)
    draw.ellipse((592, 743, 608, 759), fill="#863300")
    draw.text((900, 741), "Ổ cổ (600, 751)", font=font(20), fill="#863300")
    draw.line((310, 1560, 884, 1560), fill="#863300", width=3)
    draw.text((905, 1546), "Đế y1560", font=font(20), fill="#863300")
    draw.text((28, 31), "SD-11 · Chiến Tướng · Alpha ≥128", font=font(25, True), fill="#302837")
    for index, (layer, label, color) in enumerate(zip(layers, labels, colors)):
        y = index * 435 + 28
        draw.rounded_rectangle((1207, y, 1534, y + 412), 13, fill="#e4dfe6")
        draw.text((1227, y + 12), label, font=font(21, True), fill=color)
        silhouette = mask(layer).resize((250, 375), Image.Resampling.NEAREST)
        sheet.paste(color, (1246, y + 28), silhouette)
    sheet.convert("RGB").save(OUT / "hop-va-neo.png")


def verify(layers, sword_body, keep):
    rear, body, portrait, fore = layers
    assert all(im.mode == "RGBA" and im.size == SIZE and im.getchannel("A").getextrema() == (0, 255)
               for im in (*layers, sword_body, keep))
    for im in (*layers, sword_body):
        assert not any(g > max(r, b) + 32 for r, g, b, a in im.getdata() if a)
    for body_variant in (body, sword_body):
        assert mask(body_variant).getbbox()[3] - 1 == 1560
    assert mask(render(cape())).getbbox()[3] - 1 <= 1020
    for x, y, w, h in EYES:
        assert not fore.getchannel("A").crop((x, y, x + w, y + h)).getbbox()
    print("Đế hai phương án y1560; hai cửa sổ mắt có 0 px alpha lớp trước.")
    print("Mép dưới áo choàng y", mask(render(cape())).getbbox()[3] - 1)
    y_neck = mask(body).crop((600, 650, 601, 725)).getbbox()[1] + 650
    y_chin = mask(portrait).crop((600, 650, 601, 725)).getbbox()[3] + 649
    assert y_chin - y_neck >= 18
    print("Cổ khuất", y_chin - y_neck, "px ở x600; cằm y", y_chin)
    for name, joints in {
        "Tay thương": ((451, 810), (329, 928), (248, 815)),
        "Tay buông": ((451, 810), (383, 966), (392, 1105)),
        "Tay hông / kiếm": ((746, 810), (857, 938), (752, 1029)),
        "Chân trái": ((533, 1090), (507, 1284), (493, 1439)),
        "Chân phải": ((667, 1090), (693, 1284), (707, 1439)),
    }.items():
        lengths = [round(dist(a, b), 1) for a, b in zip(joints, joints[1:])]
        refs = (196, 156) if name.startswith("Chân") else (170, 139)
        assert all(abs(a - b) <= 12 for a, b in zip(lengths, refs))
        print(name, lengths)


def main():
    rear = render(rear_head())
    body, sword_body = outfit(True), outfit(False)
    portrait, fore = render(face()), render(helmet())
    layers = rear, body, portrait, fore
    first, second = stack(*layers), stack(rear, sword_body, portrait, fore)
    for name, im in zip(("dau-sau", "ao", "mat-rieng", "dau-truoc", "ghep-nam"), (*layers, first)):
        im.save(OUT / f"{name}.png")

    source_hair = Image.new("L", SIZE)
    for part in ("toc-sau", "toc-truoc"):
        alpha = Image.open(BASE / f"{part}-nam.png").convert("RGBA").getchannel("A")
        source_hair = ImageChops.lighter(source_hair, alpha)
    keep = Image.new("RGBA", SIZE, "white")
    keep.putalpha(ImageOps.invert(source_hair.point(lambda a: 255 if a else 0)))
    assert not ImageChops.multiply(keep.getchannel("A"), source_hair).getbbox()
    keep.save(OUT / "mat-na-toc.png")

    default = Image.open(BASE / "ghep-lai-nam.png").convert("RGBA")
    idol = Image.open(IDOL).convert("RGBA")
    board("dao-cu.png", "Chiến Tướng · Hai phương án đạo cụ", [
        ("1 · Thương dựng", first), ("2 · Tay đặt chuôi kiếm", second)])
    board("so-voi-bo-mac-dinh.png", "Chiến Tướng · So chiều cao trên cùng đường đế", [
        ("NV0e V3 · Nam", default), ("Chiến Tướng · Nam", first), ("Idol · Bản micro đã duyệt", idol)])
    small([("NV0e V3 · Nam", default), ("1 · Thương dựng", first),
           ("2 · Chuôi kiếm", second), ("Idol · Micro", idol)])
    boxes(first, layers)
    verify(layers, sword_body, keep)


if __name__ == "__main__":
    main()
