# Quản lý ảnh chụp và ảnh thiết kế

Ảnh trong repo chia làm hai nơi để không xóa nhầm: ảnh tạm nằm ngoài Git, ảnh lưu lâu nằm trong `screenshots/` và có loại đăng ký trong [sổ đăng ký ảnh](../../screenshots/INDEX.md). Cách chạy Godot trên màn hình ảo ở [trang chụp render](screen-capture.md).

## Hai nơi lưu

| Nơi | Dùng cho | Git | Xóa |
| --- | --- | --- | --- |
| `captures/` | Ảnh tạm, ảnh ví dụ, ảnh kiểm nháp, mọi ảnh vừa chụp. Kèm tệp chữ của đợt: brief, prompt, ghi chú duyệt, script dựng tờ | Ảnh không commit (`.gitignore`). Tệp `.md`, `.txt`, `.py`, `.gd`, `.json` được commit để máy khác có đủ brief và prompt. Có `.gdignore` để Godot không nhập. | Ảnh xóa lúc nào cũng được. Tệp chữ chỉ xóa khi đợt đã xong và không tài liệu nào dẫn link |
| `screenshots/` | Ảnh cần giữ: thiết kế, duyệt, chi tiết, nghiệm thu, review | Commit, nén trước khi commit | Theo loại, xem bảng dưới |

Ảnh asset game ở `art/` không thuộc trang này và không bao giờ bị dọn hay nén theo quy trình ảnh chụp.

## Loại ảnh trong `screenshots/`

| Loại | Gồm | Dọn |
| --- | --- | --- |
| `thiết-kế` | Mockup, phương án, preview bố cục hay hình ảnh trước khi làm | **Bảo vệ.** Chỉ xóa khi người dùng chỉ đích danh từng tệp. |
| `duyệt` | Bản người dùng đã chốt, tờ duyệt, ảnh làm bằng chứng cho quyết định hoặc ADR | **Bảo vệ.** |
| `chi-tiết` | Tham chiếu kỹ thuật: atlas, mốc lắp ghép, tờ mẫu, ảnh tổng hợp mà luật hoặc thiết kế dẫn tới | **Bảo vệ.** |
| `nghiệm-thu` | Ảnh chạy chứng minh một mốc đã đạt, dẫn từ STATUS, README hoặc kế hoạch | Khi không còn tài liệu dẫn link và người dùng đồng ý. |
| `review` | Ảnh chụp để người dùng review một thay đổi | Sau khi task đóng và người dùng đồng ý. |

## Ảnh người dùng gửi

Ảnh người dùng gửi kèm yêu cầu phân tích hoặc làm theo (concept, ảnh chụp game khác, bảng số liệu, ảnh mẫu) phải được lưu để đối chiếu về sau, kể cả khi chỉ dùng một lần.

| Nơi | Git | Xóa |
| --- | --- | --- |
| `tham-chieu/<mã-task>/<NN>-<mô-tả>.<đuôi>` | Ảnh không commit (nhiều ảnh là ảnh chụp game khác). Sổ [`tham-chieu/README.md`](../../tham-chieu/README.md) có commit. | **Không dọn.** Chỉ xóa khi người dùng chỉ đích danh từng tệp. |

1. Ngay trong lượt nhận ảnh, trước khi phân tích: `python3 -I tools/chat_images.py list` liệt kê ảnh người dùng gửi trong phiên (ảnh nằm dạng base64 trong transcript Claude Code, ảnh do công cụ trả về bị bỏ qua). Thêm `--all` để tìm ở phiên cũ.
2. `python3 -I tools/chat_images.py save <số> <mã-task>/<NN>-<mô-tả>` ghi ảnh vào `tham-chieu/`. Tên không dấu, mô tả nội dung ảnh (ví dụ `sd-16/01-gunny-cua-hang`). Lệnh không ghi đè.
3. Thêm một dòng vào bảng trong `tham-chieu/README.md`: ảnh, ngày gửi, yêu cầu tóm tắt, tài liệu dùng ảnh. Ảnh gửi lại trùng thì ghi thêm ngày vào dòng cũ.
4. Tài liệu phân tích hay kế hoạch dẫn tới ảnh bằng đường dẫn `tham-chieu/...`.

Ảnh người dùng gửi dưới dạng tệp trên máy thì chép thẳng vào `tham-chieu/<mã-task>/` theo cùng cách đặt tên. Ảnh do Skyline tự làm (concept, tờ duyệt) vẫn theo các loại trong `screenshots/` ở trên.

## Đặt tên và vị trí

- Đường dẫn: `screenshots/<mã-task>/<chủ-đề>/<NN>-<mô-tả>-<rộng>.png`, ví dụ `screenshots/sd-12/chi-mang-so-bay/02-chi-mang-dang-bung-960.png`. Chữ thường, gạch ngang, tiếng Việt không dấu. `NN` giữ thứ tự xem, `<rộng>` là 960 hoặc 640 khi có hai kích thước.
- Mỗi thư mục chủ đề chỉ chứa một loại. Ảnh thiết kế và ảnh nghiệm thu của cùng task để ở hai thư mục chủ đề khác nhau.
- Mỗi ảnh phải được một tài liệu dẫn link, theo tên tệp hoặc theo thư mục chủ đề.

## Chụp và đưa ảnh vào kho

1. Viết kịch bản chụp trong `tools/captures/`, nhận thư mục ra qua tham số dòng lệnh đầu tiên. [Mẫu](../../tools/captures/sd12_crit_numbers.gd) dựng trạng thái bằng phát bắn thật rồi lưu ảnh ở 960×540 và 640×360.
2. Chạy `tools/capture-script.sh res://tools/captures/<kịch-bản>.gd`. Ảnh ra `captures/<ngày>/`. Máy không cài Xvfb thì đặt `SKYLINE_XVFB` trỏ tới gói giải nén, Godot ngoài PATH thì đặt `GODOT_BIN`.
3. Xem ảnh. Chỉ đưa vào kho ảnh cần giữ:

   ```sh
   python3 -I tools/screenshots.py add captures/2026-12-03/02-chi-mang-dang-bung-960.png \
       sd-12/chi-mang-so-bay/02-chi-mang-dang-bung-960.png --type review --doc docs/plan/sd-12-gunny-mechanics.md
   ```

   Lệnh chép ảnh, nén, và thêm dòng đăng ký cho thư mục chủ đề nếu chưa có. Lệnh từ chối ghi đè ảnh đã có nếu thiếu `--replace`.
4. Dẫn link từ tài liệu đã khai. Chạy `python3 -I tools/screenshots.py check` trước khi commit.

## Dọn ảnh

- Ảnh tạm: xóa ảnh trong `captures/`. Giữ tệp chữ (brief, prompt) nếu tài liệu còn dẫn link.
- Ảnh trong kho: chạy `python3 -I tools/screenshots.py candidates`. Lệnh chỉ liệt kê ảnh không được bảo vệ và không tài liệu nào dẫn link. Đưa danh sách cho người dùng duyệt rồi mới `git rm`. Không dựa vào việc "không có link" để xóa ảnh loại bảo vệ.
- Sau khi xóa, quét link ảnh trong mọi `.md` và chạy `check`. Lịch sử Git vẫn giữ ảnh đã xóa.

## Sổ đăng ký

[`screenshots/INDEX.md`](../../screenshots/INDEX.md) là bảng `| mẫu | loại | tài liệu dẫn | ghi chú |`. Mẫu theo kiểu glob tính từ `screenshots/`. Khi nhiều mẫu cùng khớp, dòng đứng trước thắng, nên mẫu cụ thể đặt trên mẫu chung. `check` báo lỗi khi có ảnh chưa đăng ký hoặc loại không hợp lệ, và cảnh báo dòng không còn khớp ảnh nào.
