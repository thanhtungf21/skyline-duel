# Quy trình phát triển và đồng bộ qua Git

Mã nguồn, tài liệu và [bộ nhớ phiên](../MEMORY.md) đi cùng nhau trong Git. [Tiến độ](STATUS.md) lưu trạng thái hạng mục. Bộ nhớ lưu nhánh, điểm dừng, bước tiếp theo và bằng chứng của các phiên gần nhất.

## Thiết lập lần đầu

Tạo một repository riêng tư rỗng trên dịch vụ Git bạn dùng. Thay giá trị `repo_url` bằng URL của repo đó. Chạy lệnh đẩy nhánh hiện tại nếu đang làm trên một nhánh công việc.

```sh
repo_url='URL-REPO'
git remote add origin "$repo_url"
git push -u origin main
git push -u origin HEAD
```

Giữ mã nguồn, cấu hình dự án và tài liệu bàn giao trong Git. Cache `.godot/` được tạo lại trên từng máy. Lưu khóa truy cập và thông tin đăng nhập trong cấu hình riêng của thiết bị.

## Bắt đầu một hạng mục

1. Đọc [tiến độ](STATUS.md), [kế hoạch](PLAN.md) và [bộ nhớ](../MEMORY.md). Chọn mã task, ghi tiêu chí nghiệm thu và xác định nhánh nền chứa các phụ thuộc cần thiết.
2. Từ cây làm việc sạch, cập nhật nhánh nền nếu đã cấu hình remote. Ví dụ dưới đây dùng `main` cho SD-04.
3. Đọc [guide thiết kế](DESIGN.md) khi sửa giao diện hoặc đồ họa và [luật trận](RULES.md) khi sửa gameplay. Cập nhật tài liệu tương ứng cùng mã.

```sh
git status -sb
git switch main
git pull --ff-only
git switch -c sd-04/phong-tap-ban
```

Nếu chưa cấu hình remote, bỏ qua bước pull. Nếu phụ thuộc chưa hợp nhất vào `main`, lấy nhánh chứa phụ thuộc làm nền và ghi nhánh đó trong bộ nhớ.

## Tiếp tục trên máy khác

Lấy tên nhánh và mã commit từ bàn giao ở máy trước. Khi clone lần đầu, có thể mở thẳng nhánh công việc. Thay `repo_url` và `work_branch` bằng URL và tên nhánh đang bàn giao.

```sh
repo_url='URL-REPO'
work_branch='sd-04/phong-tap-ban'
git clone --branch "$work_branch" "$repo_url" skyline-duel
cd skyline-duel
git status -sb
git log -1 --oneline
```

Nếu đã clone, chạy `git status -sb` để nhận diện thay đổi cục bộ, rồi `git fetch origin`. Nếu máy chưa có nhánh, chạy `git switch --track "origin/$work_branch"`. Nếu nhánh đã có, chạy `git switch "$work_branch"` rồi `git pull --ff-only`. Nếu pull báo phân kỳ, xem `git log --left-right --oneline HEAD...@{upstream}` và giữ cả hai phía thay đổi khi hòa giải.

Đối chiếu commit với bàn giao. Mở `MEMORY.md` và phần Bàn giao trong `docs/STATUS.md` trên chính nhánh vừa lấy. Mở `project.godot` bằng Godot đã dùng để xác minh bản đó. Bản hiện tại được kiểm tra với 4.7.2.

## Kết thúc phiên

1. Chạy kiểm thử phù hợp với thay đổi và ghi kết quả thực tế. Khi đổi sảnh, điều khiển hoặc HUD, chạy `godot --headless --path . --script res://tests/ui_smoke.gd` và kiểm tra bố cục trong bản render Godot.
2. Cập nhật dòng hạng mục và phần Bàn giao trong [tiến độ](STATUS.md). Cập nhật điểm tiếp tục và mục **Làm gần đây** trong [bộ nhớ](../MEMORY.md). Giữ tối đa 5 dòng phiên và chuyển các quyết định còn dùng vào tài liệu tương ứng trước khi dọn.
3. Commit phần đã làm cùng kiểm thử và tài liệu. Nếu còn dở, ghi phần đang dở và cách xác minh ở đầu bộ nhớ. Stash và thay đổi chưa commit chỉ có ở máy hiện tại.
4. Nếu đã cấu hình remote, đẩy nhánh với `git push -u origin HEAD` lần đầu hoặc `git push` khi đã có upstream. Kiểm tra `git status -sb`, lấy mã commit bằng `git rev-parse --short HEAD` và đối chiếu ref máy chủ bằng `git ls-remote origin "refs/heads/$(git branch --show-current)"`. Nếu thiếu remote hoặc push gặp lỗi, ghi trạng thái thực tế vào bàn giao và giữ commit cục bộ.
5. Khi đạt tiêu chí nghiệm thu của hạng mục, hợp nhất nhánh vào `main` và đồng bộ `main` theo quy trình repo. Tiếp tục trên nhánh công việc nếu hạng mục còn dở.
