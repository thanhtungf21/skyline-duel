#!/usr/bin/env python3
"""Lưu ảnh người dùng gửi trong chat Claude Code vào tham-chieu/ để đối chiếu (tham-chieu/README.md).

Ảnh dán vào chat không thành tệp riêng; Claude Code giữ nó dạng base64 trong transcript phiên
(~/.claude/projects/<thư-mục-dự-án>/<phiên>.jsonl). Lệnh chỉ lấy ảnh nằm trong tin nhắn của người dùng,
bỏ ảnh do công cụ trả về (ảnh chụp, ảnh Read).

Lệnh:
  list [--session TỆP] [--all]   Liệt kê ảnh người dùng gửi: số thứ tự, giờ, loại, cỡ, câu kèm theo.
                                 Mặc định là phiên mới nhất của dự án này; --all quét mọi phiên.
  save SỐ ĐÍCH [--session TỆP] [--all]
                                 Ghi ảnh số SỐ (theo `list` cùng tham số) ra tham-chieu/ĐÍCH, ĐÍCH dạng
                                 <mã-task>/<NN>-<mô-tả>, không dấu. Đuôi tệp lấy theo loại ảnh. Không ghi đè.

Sau đó thêm một dòng vào bảng trong tham-chieu/README.md.
"""
import argparse
import base64
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
STORE = ROOT / "tham-chieu"
SUFFIX = {"image/png": ".png", "image/jpeg": ".jpg", "image/webp": ".webp", "image/gif": ".gif"}


def project_dir():
    return pathlib.Path.home() / ".claude" / "projects" / str(ROOT).replace("/", "-")


def sessions(args):
    if args.session:
        return [pathlib.Path(args.session)]
    found = sorted(project_dir().glob("*.jsonl"), key=lambda p: p.stat().st_mtime, reverse=True)
    if not found:
        sys.exit(f"Không thấy transcript trong {project_dir()}")
    return found if getattr(args, "all", False) else found[:1]


def user_images(path):
    """(giờ, loại, base64, câu kèm theo) cho mỗi ảnh nằm thẳng trong tin nhắn người dùng."""
    for line in path.open(encoding="utf-8"):
        try:
            entry = json.loads(line)
        except json.JSONDecodeError:
            continue
        if entry.get("type") != "user" or entry.get("isMeta"):
            continue
        content = entry.get("message", {}).get("content")
        if not isinstance(content, list):
            continue
        text = " ".join(part.get("text", "") for part in content if part.get("type") == "text").strip()
        for part in content:
            source = part.get("source", {}) if part.get("type") == "image" else {}
            if source.get("type") == "base64":
                yield entry.get("timestamp", ""), source.get("media_type", ""), source.get("data", ""), text


def listing(args):
    paths = sessions(args)
    number = 0
    for path in paths:
        for stamp, media, data, text in user_images(path):
            number += 1
            size = len(data) * 3 // 4
            print(f"{number:3d}  {stamp[:19]}  {media:10s}  {size // 1024:5d} KB  {path.stem[:8]}  {text[:70]}")
    if number == 0:
        print("Không có ảnh người dùng gửi trong " + ", ".join(p.name for p in paths))


def save(args):
    images = [image for path in sessions(args) for image in user_images(path)]
    if not 1 <= args.number <= len(images):
        sys.exit(f"Số ảnh phải từ 1 đến {len(images)}")
    _, media, data, _ = images[args.number - 1]
    dest = (STORE / args.dest).resolve()
    if STORE.resolve() not in dest.parents:
        sys.exit("ĐÍCH phải nằm trong tham-chieu/, dạng <mã-task>/<NN>-<mô-tả>")
    dest = dest.with_suffix(SUFFIX.get(media, ".png"))
    if dest.exists():
        sys.exit(f"Đã có {dest.relative_to(ROOT)}; chọn tên khác.")
    dest.parent.mkdir(parents=True, exist_ok=True)
    (STORE / ".gdignore").touch()
    dest.write_bytes(base64.b64decode(data))
    print(f"Đã ghi {dest.relative_to(ROOT)}. Thêm dòng vào tham-chieu/README.md.")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="command", required=True)
    show = sub.add_parser("list")
    show.add_argument("--session")
    show.add_argument("--all", action="store_true")
    keep = sub.add_parser("save")
    keep.add_argument("number", type=int)
    keep.add_argument("dest")
    keep.add_argument("--session")
    keep.add_argument("--all", action="store_true")
    args = ap.parse_args()
    listing(args) if args.command == "list" else save(args)


if __name__ == "__main__":
    main()
