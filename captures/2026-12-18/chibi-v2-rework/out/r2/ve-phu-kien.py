"""Original accessory curves on the unshifted NV0e V3 canvas."""
from io import BytesIO

import gi
from PIL import Image

gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf

SIZE = (1200, 1800)
INK = "#331d17"
CHESTNUT = "#874530"
DARK = "#5b3025"
LIGHT = "#bc7956"
GLINT = "#d39369"
HAT_INK = "#35251d"
LEATHER = "#895031"
CREAM = "#eaca94"


def path(d, color, ink="none", width=9, opacity=1):
    return (f'<path d="{d}" fill="{color}" stroke="{ink}" stroke-width="{width}" '
            f'stroke-linejoin="round" stroke-linecap="round" opacity="{opacity}"/>')


def ellipse(x, y, rx, ry, color, ink="none", width=9, opacity=1):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{color}" stroke="{ink}" stroke-width="{width}" opacity="{opacity}"/>'


def group(parts, transform):
    return f'<g transform="{transform}">{"".join(parts)}</g>'


def raster(*parts):
    svg = '<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="1800">' + "".join(parts) + "</svg>"
    loader = GdkPixbuf.PixbufLoader.new_with_type("svg")
    loader.write(svg.encode())
    loader.close()
    ok, png = loader.get_pixbuf().save_to_bufferv("png", [], [])
    assert ok
    return Image.open(BytesIO(png)).convert("RGBA")


def short(sex):
    if sex == "nam":
        lower_edge = (
            "Q 766 480 750 459 Q 719 440 683 436 "
            "Q 680 448 688 459 Q 658 455 636 442 Q 606 482 596 500 "
            "Q 603 472 588 449 Q 567 459 533 459 Q 542 450 543 443 "
            "Q 501 464 463 455 Q 450 454 447 477 Q 446 503 430 528 Z"
        )
    else:
        lower_edge = (
            "Q 775 476 769 435 Q 723 429 686 427 "
            "Q 679 432 688 438 Q 659 437 638 428 Q 597 447 598 477 "
            "Q 601 452 586 431 Q 563 440 530 438 Q 540 434 539 429 "
            "Q 490 441 451 437 Q 422 431 426 470 Q 427 503 430 528 Z"
        )
    return {"toc-truoc": raster(
        path("M 430 528 Q 404 492 395 455 Q 371 434 375 383 Q 361 350 380 308 "
             "Q 387 254 436 224 Q 427 220 416 218 Q 467 184 527 196 Q 515 182 495 178 "
             "Q 557 150 613 176 Q 662 170 694 196 Q 746 195 780 243 Q 818 271 819 319 "
             "Q 839 362 823 412 Q 813 467 769 526 " + lower_edge, CHESTNUT, INK, 9),
        path("M 630 192 Q 745 195 791 284 Q 830 348 815 410 Q 804 465 771 509 "
             "Q 810 433 697 416 Q 720 356 692 281 Q 677 224 630 192 Z", DARK),
        path("M 392 365 Q 380 292 458 241 Q 515 203 593 208 Q 560 217 531 241 "
             "Q 444 259 392 365 Z", LIGHT),
        path("M 399 386 Q 451 273 595 245 Q 667 228 700 259 Q 644 257 581 297 "
             "Q 490 312 399 386 Z", LIGHT),
        path("M 429 357 Q 478 284 593 274 Q 539 293 514 312 Q 471 323 429 357 Z", GLINT),
        path("M 412 412 Q 455 390 484 351 Q 543 327 597 314 Q 539 388 454 415 Z", "#a96245"),
        path("M 396 383 Q 462 327 529 316 Q 598 297 627 272 "
             "M 454 416 Q 534 404 585 360 M 696 257 Q 730 296 724 346 "
             "M 750 350 Q 778 388 784 434", "none", "#47261c", 5))}


def bob(sex):
    back = [
        path("M 453 376 Q 397 431 386 560 Q 382 665 344 772 Q 335 818 362 857 "
             "Q 397 909 505 914 Q 535 882 585 876 Q 638 875 696 916 Q 796 901 839 854 "
             "Q 869 823 853 778 Q 817 666 818 563 Q 812 445 750 380 Z", DARK, INK, 9),
        path("M 402 565 Q 413 682 365 791 Q 360 842 410 868 Q 447 885 492 879 "
             "Q 421 852 420 792 Q 449 676 438 586 Z", CHESTNUT),
        path("M 771 546 Q 789 680 831 785 Q 842 831 796 858 Q 755 882 711 876 "
             "Q 771 844 770 787 Q 730 655 734 575 Z", "#713b2b"),
        path("M 381 802 Q 396 853 465 862 M 818 802 Q 803 847 744 862", "none", "#46251e", 6),
    ]
    if sex == "nu":
        fringe = (
            "Q 777 578 773 439 Q 709 422 670 347 Q 651 402 623 432 "
            "Q 611 460 592 480 Q 598 451 585 431 Q 553 441 513 432 Q 484 440 427 436 "
            "Q 426 476 428 521 Q 430 575 430 604 "
        )
    else:
        fringe = (
            "Q 760 573 758 458 Q 711 437 674 366 Q 653 416 624 449 "
            "Q 605 477 589 485 Q 595 463 583 453 Q 547 459 504 448 Q 469 459 439 454 "
            "Q 433 489 439 531 Q 443 576 440 604 "
        )
    shell = (
        "M 442 610 Q 443 650 455 707 Q 470 757 497 772 "
        "Q 457 804 408 781 Q 372 763 369 719 Q 355 630 356 537 Q 354 476 365 413 "
        "Q 364 320 404 259 Q 468 163 591 164 Q 690 154 756 218 Q 823 273 831 379 "
        "Q 851 467 846 561 Q 846 646 833 727 Q 826 775 788 793 Q 735 813 706 776 "
        "Q 748 761 754 708 Q 771 654 769 616 " + fringe + "Q 431 611 442 610 Z"
    )
    return {"toc-sau": raster(*back), "toc-truoc": raster(
        path(shell, CHESTNUT, INK, 9),
        path("M 676 198 Q 778 224 804 349 Q 824 435 824 511 Q 830 650 809 738 "
             "Q 790 786 729 777 Q 767 752 776 696 Q 800 640 782 580 Q 786 503 778 446 "
             "Q 714 408 683 348 Q 706 270 676 198 Z", DARK),
        path("M 379 419 Q 378 297 454 232 Q 543 159 641 205 Q 581 210 516 257 "
             "Q 438 286 379 419 Z", LIGHT),
        path("M 389 394 Q 459 249 620 237 Q 650 240 667 257 Q 591 272 535 322 "
             "Q 458 337 389 394 Z", "#a96549"),
        path("M 411 345 Q 482 251 600 258 Q 545 274 507 306 Q 467 314 411 345 Z", GLINT),
        path("M 380 518 Q 376 629 393 703 Q 403 751 455 760 Q 421 725 415 662 "
             "Q 400 574 407 487 Z", "#af694c"),
        path("M 409 475 Q 397 558 408 641 Q 411 720 444 752 "
             "M 411 382 Q 478 331 553 316 M 678 216 Q 707 273 689 321 "
             "M 801 490 Q 817 562 799 641 Q 792 727 766 752", "none", "#4a271e", 5))}


def aviator(sex):
    drop = 0 if sex == "nu" else 18
    back = [
        path("M 371 320 Q 343 391 354 489 Q 352 564 374 616 Q 402 664 453 639 "
             "Q 596 665 747 639 Q 798 664 826 616 Q 848 564 846 489 Q 857 391 829 320 Z",
             "#61402c", HAT_INK, 10),
        path("M 360 452 Q 359 537 372 579 Q 384 626 426 633 "
             "Q 397 603 397 526 L 398 453 Z", "#b0794c"),
        path("M 840 452 Q 841 537 828 579 Q 816 626 774 633 "
             "Q 803 603 803 526 L 802 453 Z", "#98623e"),
        path("M 366 505 Q 364 555 391 595 M 834 505 Q 836 555 809 595",
             "none", "#4a3023", 6),
    ]
    crown = path(
        f"M 352 {427+drop} Q 341 341 370 271 Q 399 208 474 176 Q 526 149 596 149 "
        "Q 675 149 728 176 Q 803 206 829 274 "
        f"Q 854 342 848 {427+drop} Q 821 {444+drop} 760 {441+drop} "
        f"Q 650 {434+drop} 600 {440+drop} Q 546 {434+drop} 440 {441+drop} Q 377 {444+drop} 352 {427+drop} Z",
        LEATHER, HAT_INK, 10,
    )
    goggles = [
        path("M 394 282 Q 480 249 549 257 L 651 257 Q 726 249 806 282 "
             "L 814 327 Q 744 314 650 317 L 550 317 Q 456 314 386 327 Z", "#62422f", HAT_INK, 8),
        path("M 550 264 Q 600 237 650 264 L 653 307 Q 600 282 547 307 Z", "#dea754", HAT_INK, 8),
    ]
    for x in (500, 700):
        goggles += [
            ellipse(x, 281, 83, 68, "#d9a458", HAT_INK, 9),
            ellipse(x, 281, 62, 48, "#376e82", "#624023", 6),
            path(f"M {x-57} 287 Q {x-48} 238 {x+23} 241 Q {x+43} 246 {x+49} 254 "
                 f"Q {x-19} 260 {x-56} 296 Z", "#75b5bd"),
            path(f"M {x-39} 307 Q {x+15} 319 {x+55} 286 Q {x+49} 322 {x+11} 325 "
                 f"Q {x-24} 324 {x-39} 307 Z", "#274d64"),
        ]
    brim = group([
        path("M 353 391 Q 412 399 464 391 Q 558 374 600 382 "
             "Q 645 374 738 391 Q 802 400 847 391 L 847 425 "
             "Q 810 443 761 440 Q 654 425 600 441 Q 543 425 440 440 Q 390 443 353 425 Z",
             CREAM, HAT_INK, 10),
        path("M 362 399 Q 420 407 470 399 Q 541 383 586 389 "
             "Q 498 402 463 415 Q 412 423 362 412 Z", "#f8e2b7"),
        path("M 605 432 Q 661 416 754 428 Q 803 435 840 417 "
             "L 840 425 Q 794 445 747 435 Q 653 425 605 438 Z", "#bd8b59"),
    ], f"translate(0 {drop})")
    front = raster(crown,
        path("M 366 373 Q 366 243 490 183 Q 529 163 579 159 Q 516 177 464 224 "
             "Q 410 278 400 365 Z", "#b9774b"),
        path("M 635 157 Q 740 171 800 244 Q 837 292 840 391 L 801 398 Q 794 261 669 197 Z", "#6d422c"),
        path("M 590 169 Q 610 182 626 216 M 420 349 Q 412 378 410 393 "
             "M 779 348 Q 790 371 791 391", "none", "#513125", 6),
        *goggles, brim)
    return {"non-sau": raster(*back), "non-truoc": front}


def rounds(sex):
    # Separate ellipses and bridge so the measured open lens excludes the metal.
    x_left, x_right = (521, 680) if sex == "nam" else (517, 684)
    center = 549 if sex == "nam" else 533
    rx = 72 if sex == "nam" else 79
    ry = 72 if sex == "nam" else 78
    ear_left, ear_right = (435, 760) if sex == "nam" else (442, 750)
    ear_y = 532 if sex == "nam" else 542
    bridge = 553 if sex == "nam" else 549
    ink = "#634126"
    frames = [
        path(f"M {x_left-rx+3} {center-8} Q {ear_left+5} {ear_y-10} {ear_left} {ear_y} "
             f"M {x_right+rx-3} {center-8} Q {ear_right-5} {ear_y-10} {ear_right} {ear_y}",
             "none", ink, 18),
        path(f"M {x_left+rx-4} {bridge} Q 600 {bridge-13} {x_right-rx+4} {bridge}",
             "none", ink, 18),
    ]
    lenses = []
    for cx in (x_left, x_right):
        lenses.append(ellipse(cx, center, rx, ry, "#d9f1e9", opacity=0.09))
        frames += [
            ellipse(cx, center, rx, ry, "none", ink, 18),
            path(f"M {cx-rx+6} {center-11} A {rx-6} {ry-7} 0 0 1 {cx+10} {center-ry+8}",
                 "none", "#aa7841", 4),
        ]
    return {"kinh": raster(*lenses, *frames)}, raster(*frames)
