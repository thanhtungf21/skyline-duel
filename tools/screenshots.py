#!/usr/bin/env python3
"""Quản lý ảnh lưu trong repo theo docs/workflow/screenshots.md.

Mọi ảnh trong `screenshots/` phải khớp một dòng trong `screenshots/INDEX.md`, và dòng đó gán loại cho ảnh.
Loại `thiết-kế`, `duyệt`, `chi-tiết` được bảo vệ: công cụ không bao giờ đưa chúng vào danh sách dọn.
Ảnh tạm và ảnh ví dụ nằm ở `captures/` (không commit), xóa lúc nào cũng được.

Lệnh:
  check        Báo ảnh chưa đăng ký, dòng INDEX không khớp ảnh nào, loại sai. Trả mã 1 khi có lỗi.
  list         Liệt kê ảnh kèm loại và số tài liệu đang dẫn link. Lọc bằng --type.
  candidates   Ảnh được phép đề xuất dọn: loại không bảo vệ và không tài liệu nào dẫn link theo tên.
  add SRC DEST --type LOẠI --doc TÀI_LIỆU [--note GHI_CHÚ]
               Chép ảnh (thường từ captures/) vào screenshots/DEST, nén, và đăng ký thư mục vào INDEX nếu chưa có.

Chạy: python3 -I tools/screenshots.py check
"""
import argparse
import fnmatch
import pathlib
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SHOTS = ROOT / "screenshots"
INDEX = SHOTS / "INDEX.md"
IMAGE_SUFFIXES = {".png", ".jpg", ".jpeg", ".webp", ".gif"}
TYPES = {
    "thiết-kế": "Mockup, phương án, preview bố cục hay hình ảnh trước khi làm.",
    "duyệt": "Bản người dùng đã chốt, tờ duyệt, ảnh làm bằng chứng cho quyết định hoặc ADR.",
    "chi-tiết": "Tham chiếu kỹ thuật: atlas, mốc lắp ghép, tờ mẫu, ảnh tổng hợp mà luật hoặc thiết kế dẫn tới.",
    "nghiệm-thu": "Ảnh chạy chứng minh một mốc đã đạt, dẫn từ STATUS, README hoặc kế hoạch.",
    "review": "Ảnh chụp để người dùng review một thay đổi, dọn được sau khi task đóng.",
}
PROTECTED = {"thiết-kế", "duyệt", "chi-tiết"}


def images():
    return sorted(p for p in SHOTS.rglob("*") if p.is_file() and p.suffix.lower() in IMAGE_SUFFIXES)


def rel(path):
    return path.relative_to(SHOTS).as_posix()


def read_index():
    """Dòng bảng dạng | `mẫu` | loại | tài liệu | ghi chú |. Dòng đứng trước thắng khi nhiều mẫu cùng khớp."""
    rows = []
    for number, line in enumerate(INDEX.read_text(encoding="utf-8").splitlines(), 1):
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) >= 2 and cells[0].startswith("`") and cells[0].endswith("`"):
            rows.append({"pattern": cells[0].strip("`"), "type": cells[1], "line": number,
                         "doc": cells[2] if len(cells) > 2 else ""})
    return rows


def classify(path, rows):
    name = rel(path)
    for row in rows:
        if fnmatch.fnmatchcase(name, row["pattern"]):
            return row
    return None


_DOCS = None


def linked_by(path):
    """Tài liệu Markdown nhắc tới tên tệp ảnh, hoặc dẫn link tới cả thư mục con chứa nó (`.../<thư-mục>/)`)."""
    global _DOCS
    if _DOCS is None:
        _DOCS = {d: d.read_text(encoding="utf-8", errors="ignore") for d in ROOT.rglob("*.md")
                 if ".godot" not in d.parts and "captures" not in d.parts and d != INDEX}
    folder = rel(path.parent) + "/" if path.parent != SHOTS else None
    return [d for d, text in _DOCS.items()
            if path.name in text or (folder and ("screenshots/" + folder + ")") in text)]


def cmd_check(_args):
    rows = read_index()
    errors = 0
    for row in rows:
        if row["type"] not in TYPES:
            print(f"LỖI INDEX dòng {row['line']}: loại '{row['type']}' không hợp lệ ({', '.join(TYPES)})")
            errors += 1
    shots = images()
    used = set()
    for path in shots:
        row = classify(path, rows)
        if row is None:
            print(f"LỖI chưa đăng ký: screenshots/{rel(path)}")
            errors += 1
        else:
            used.add(row["line"])
    for row in rows:
        if row["line"] not in used:
            print(f"CẢNH BÁO INDEX dòng {row['line']}: `{row['pattern']}` không khớp ảnh nào")
    print(f"{len(shots)} ảnh, {len(rows)} dòng INDEX, {errors} lỗi")
    return 1 if errors else 0


def cmd_list(args):
    rows = read_index()
    for path in images():
        row = classify(path, rows)
        kind = row["type"] if row else "CHƯA ĐĂNG KÝ"
        if args.type and kind != args.type:
            continue
        print(f"{kind:12} {len(linked_by(path)):2d} link  screenshots/{rel(path)}")
    return 0


def cmd_candidates(_args):
    rows = read_index()
    found = 0
    for path in images():
        row = classify(path, rows)
        if row and row["type"] in PROTECTED:
            continue
        if linked_by(path):
            continue
        kind = row["type"] if row else "chưa đăng ký"
        print(f"{kind:12} {path.stat().st_size // 1024:5d} KB  screenshots/{rel(path)}")
        found += 1
    print(f"{found} ảnh có thể đề xuất dọn. Hỏi người dùng trước khi xóa, không xóa ảnh loại {', '.join(sorted(PROTECTED))}.")
    return 0


def cmd_add(args):
    src = pathlib.Path(args.src).resolve()
    dest = (SHOTS / args.dest).resolve() if not args.dest.startswith("screenshots/") else (ROOT / args.dest).resolve()
    if SHOTS not in dest.parents:
        sys.exit("DEST phải nằm trong screenshots/, dạng <mã-task>/<chủ-đề>/<NN>-<mô-tả>-<rộng>.png")
    if not src.is_file() or src.suffix.lower() not in IMAGE_SUFFIXES:
        sys.exit(f"Không tìm thấy ảnh nguồn: {args.src}")
    if args.type not in TYPES:
        sys.exit(f"Loại phải là một trong: {', '.join(TYPES)}")
    doc = ROOT / args.doc
    if not doc.is_file():
        sys.exit(f"Tài liệu dẫn ảnh phải tồn tại: {args.doc}")
    if dest.exists() and not args.replace:
        sys.exit(f"Đã có {rel(dest)}. Thêm --replace nếu chắc chắn muốn thay ảnh cũ.")
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dest)
    subprocess.run([sys.executable, "-I", str(ROOT / "tools" / "compress_images.py"), str(dest)], check=False)
    rows = read_index()
    row = classify(dest, rows)
    if row is None:
        pattern = f"{rel(dest.parent)}/*"
        with INDEX.open("a", encoding="utf-8") as index:
            index.write(f"| `{pattern}` | {args.type} | {args.doc} | {args.note or ''} |\n")
        print(f"Đã đăng ký `{pattern}` là {args.type} trong screenshots/INDEX.md")
    elif row["type"] != args.type:
        print(f"CẢNH BÁO: ảnh khớp dòng {row['line']} (`{row['pattern']}`, loại {row['type']}), không phải {args.type}. "
              "Thêm dòng riêng lên trên dòng đó trong INDEX nếu cần loại khác.")
    print(f"Đã lưu screenshots/{rel(dest)}. Nhớ dẫn link từ {args.doc}.")
    return 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="command", required=True)
    sub.add_parser("check")
    listing = sub.add_parser("list")
    listing.add_argument("--type", choices=list(TYPES))
    sub.add_parser("candidates")
    add = sub.add_parser("add")
    add.add_argument("src")
    add.add_argument("dest")
    add.add_argument("--type", required=True)
    add.add_argument("--doc", required=True)
    add.add_argument("--note")
    add.add_argument("--replace", action="store_true")
    args = ap.parse_args()
    return {"check": cmd_check, "list": cmd_list, "candidates": cmd_candidates, "add": cmd_add}[args.command](args)


if __name__ == "__main__":
    sys.exit(main())
