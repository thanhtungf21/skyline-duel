# Đồng bộ và bàn giao qua Git

Mã nguồn và [tiến độ](STATUS.md) đi cùng nhau trong Git. Mỗi khi chuyển thiết bị, dùng đúng nhánh đang làm và mở mục Bàn giao ở commit mới nhất.

## Thiết lập lần đầu

Tạo một repository Git riêng tư rỗng trên dịch vụ bạn dùng. Từ máy chứa dự án hiện tại, thay `<URL-REPO>` bằng URL của repository đó.

```sh
git remote add origin <URL-REPO>
git push -u origin main
```

Trên máy thứ hai, clone rồi mở `project.godot` bằng Godot 4. Bản hiện tại được kiểm tra với 4.7.2.

```sh
git clone <URL-REPO> skyline-duel
cd skyline-duel
```

## Bắt đầu và tiếp tục một task

Cho task mới, cập nhật `main` rồi tạo nhánh gắn với mã task. Ví dụ cho SD-04:

```sh
git switch main
git pull --ff-only
git switch -c sd-04/phong-tap-ban
```

Khi tiếp tục trên máy khác, dùng `git fetch origin`. Nếu nhánh chưa có trên máy, chạy `git switch --track origin/sd-04/phong-tap-ban`. Nếu đã có nhánh cục bộ, chạy `git switch sd-04/phong-tap-ban` rồi `git pull --ff-only`. Nếu pull báo nhánh đã phân kỳ, giữ cả hai phía thay đổi và xem `git status` cùng lịch sử trước khi hợp nhất.

## Kết thúc phiên

1. Chạy `godot --headless --path . --script res://tests/ui_smoke.gd` và thử thao tác vừa thay đổi. Với giao diện, xem cả màn chơi ở tỷ lệ thực tế.
2. Cập nhật đúng một dòng của task trong [tiến độ](STATUS.md). Trong mục Bàn giao, ghi phần đã chạy được, bước tiếp theo và nơi bắt đầu, kiểm thử đã chạy, cùng vướng mắc nếu có.
3. Commit mã, test và tài liệu đi kèm. Đẩy nhánh với `git push -u origin HEAD` ở lần đầu và `git push` ở các lần sau. Kiểm tra `git status -sb` trước khi chuyển máy.
4. Khi đã đạt tiêu chí nghiệm thu, hợp nhất nhánh vào `main`. Thiết bị khác dùng `git switch main` và `git pull --ff-only` để nhận phiên bản đã hợp nhất.

Cache `.godot/` được tạo lại trên từng thiết bị. Giữ tệp cấu hình và mã nguồn trong repository, khóa truy cập dịch vụ trong phần cấu hình riêng của từng máy.
