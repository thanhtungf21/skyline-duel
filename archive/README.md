# Kho lưu trữ code và dữ liệu

Code, dữ liệu catalog, test, kịch bản chụp và công cụ bị thay nhưng giữ lại để tra cứu. Ảnh lưu ở [`art/archive/`](../art/archive/README.md). Godot bỏ qua thư mục này (`.gdignore`).

## Quy tắc

- Không đọc, nạp, preload hay sao chép từ `archive/` và `art/archive/` khi người dùng chưa yêu cầu.
- Không dùng lại id món đã lưu trữ trong code, test, công cụ hay `equipment/catalog.json`.
- Mỗi đợt nằm ở `archive/<chủ-đề>/<đợt>/` với `README.md` ghi: thay bởi gì, commit trước khi lưu trữ, cách khôi phục. Id món đã gỡ ghi vào `archived_ids.txt` cùng thư mục, mỗi dòng một id, `#` mở chú thích.
- `python3 -I tools/check_archive_refs.py` báo lỗi khi code, test hay công cụ đang chạy nhắc tới đường dẫn lưu trữ hoặc id trong `archived_ids.txt`. Chú thích trong `.gd`, `.py` không tính.

## Đợt

| Thư mục | Nội dung | Ngày | Lý do |
| --- | --- | --- | --- |
| [`avatar-cu/a3/`](avatar-cu/a3/README.md) | 21 món avatar và 34 mảnh Set: đoạn catalog, code, ca test, sáu kịch bản chụp. Ảnh ở `art/archive/avatar-cu/a3/` | 2026-12-18 | SD-11 MB-22 A3: món ẩn hoặc lệch chuẩn chibi v2, không vẽ lại (Q2, Q3) |
