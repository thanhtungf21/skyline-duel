# Đồng bộ và bàn giao qua Git

## Luồng nhánh: `main` ← `dev` ← nhánh công việc

- `main` là gốc, chỉ nhận merge từ `dev`. Không push, không commit thẳng lên `main`.
- `dev` được cắt từ `main` và là nhánh tích hợp. Mọi thay đổi đi qua `dev`.
- Mỗi fix hoặc tính năng mới: checkout từ `dev` (`git switch -c <mã-task>/<chủ-đề> origin/dev`), làm xong thì merge hoặc mở PR **vào `dev`**.
- Khi `dev` đã ổn định và người dùng đồng ý, merge `dev` vào `main`.
- **Mặc định merge bằng `git`, không dùng PR và không dùng `gh`.** Khi người dùng đồng ý merge, làm theo [Hợp nhất vào `dev`](#hợp-nhất-vào-dev-không-cần-gh): fast-forward bằng `git push origin HEAD:dev`, hoặc merge trong worktree tạm nếu `dev` có commit mới. Xong thì xóa nhánh công việc (cục bộ và origin) khi người dùng đồng ý. Chỉ mở PR khi người dùng yêu cầu rõ. Khi đó đích (base) là `dev`, không phải `main`.
- Vẫn hỏi người dùng trước mỗi lần commit, push, merge hoặc xóa nhánh.

## Thiết lập lần đầu

Tạo một repository riêng tư rỗng trên dịch vụ Git bạn dùng. Thay giá trị `repo_url` bằng URL của repo đó. Chạy lệnh đẩy nhánh hiện tại nếu đang làm trên một nhánh công việc.

Remote dùng chung hiện tại là `https://github.com/thanhtungf21/skyline-duel.git`, đã cấu hình với tên `origin`. Máy mới chỉ cần làm theo phần tiếp tục trên máy khác.

```sh
repo_url='URL-REPO'
git remote add origin "$repo_url"
git push -u origin main
git push origin main:dev   # tạo nhánh dev từ main, chỉ làm một lần
git push -u origin HEAD
```

Giữ mã nguồn, cấu hình dự án và tài liệu bàn giao trong Git. Cache `.godot/` được tạo lại trên từng máy. Lưu khóa truy cập và thông tin đăng nhập trong cấu hình riêng của thiết bị.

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

> **Hỏi trước khi ghi vào Git.** Agent không tự commit, push, merge hay xóa nhánh. Báo tệp đã đổi và kết quả kiểm thử, chờ người dùng đồng ý cho từng thao tác. Không commit thẳng lên `main` hay `dev`; tạo nhánh công việc từ `dev` trước.

1. Chạy kiểm thử theo [bảng chọn test](#chọn-test-theo-thay-đổi) và ghi kết quả thực tế. Khi đổi màn hoặc HUD, kiểm tra thêm bố cục trong bản render Godot.
2. Cập nhật dòng hạng mục và phần Bàn giao trong [tiến độ](../STATUS.md). Cập nhật điểm tiếp tục và mục **Làm gần đây** trong [bộ nhớ](../../MEMORY.md). Giữ tối đa 5 dòng phiên và chuyển các quyết định còn dùng vào tài liệu tương ứng trước khi dọn.
3. Sau khi người dùng đồng ý, commit phần đã làm cùng kiểm thử và tài liệu trên nhánh công việc. Nếu còn dở, ghi phần đang dở và cách xác minh ở đầu bộ nhớ. Stash và thay đổi chưa commit chỉ có ở máy hiện tại.
4. Trước khi push, nén ảnh theo [mục bên dưới](#nén-ảnh-trước-khi-push). Khi người dùng đồng ý push và đã cấu hình remote, đẩy nhánh với `git push -u origin HEAD` lần đầu hoặc `git push` khi đã có upstream. Kiểm tra `git status -sb`, lấy mã commit bằng `git rev-parse --short HEAD` và đối chiếu ref máy chủ bằng `git ls-remote origin "refs/heads/$(git branch --show-current)"`. Nếu thiếu remote hoặc push gặp lỗi, ghi trạng thái thực tế vào bàn giao và giữ commit cục bộ.
5. Khi đạt tiêu chí nghiệm thu và người dùng đồng ý, hợp nhất nhánh vào `dev` (mục [Hợp nhất vào `dev`](#hợp-nhất-vào-dev-không-cần-gh)). Chỉ khi người dùng đồng ý riêng mới merge `dev` vào `main`. Tiếp tục trên nhánh công việc nếu hạng mục còn dở.

## Chọn test theo thay đổi

Chạy test khớp phần đã sửa, không cần lúc nào cũng chạy hết. Mọi test chạy bằng `godot --headless --path . --script res://tests/<tệp>.gd`.

| Sửa | Chạy | Thời gian |
| --- | --- | --- |
| Hình avatar, món đeo, ngoại hình trong `catalog.json`, `equipment/nv1_avatar.gd`, `equipment/figure_stage.gd` | `avatar_stage`, `avatar_layers`, `bag_hide_slots`, `wardrobe_gender` | vài giây |
| Sảnh, thẻ Nhân vật, Túi, Xưởng, Cửa hàng, Tủ đồ, Phòng chờ, hồ sơ, ví | `ui_smoke_client` và test riêng của màn (`room_*`, `dock_pages`, `admin_tools`…) | khoảng 20 giây |
| Luật trận, Arena, HUD, điều khiển, vũ khí, đạo cụ, phòng tập | `ui_smoke_battle`, `match_rules_items` và test `hud_*` liên quan | khoảng 1,5 phút |
| Dummy trận chibi v2 (`equipment/battle_dummy.gd`, MB-23) | `battle_dummy` (khoảng 2 s), thêm `ui_smoke_battle` khi đổi Arena | |
| Đường vào trận từ Phòng chờ (`ui/hub.gd` → Arena) | cả `ui_smoke_client` và `ui_smoke_battle` | |

Bốn màn Túi, thẻ Nhân vật, Cửa hàng và ghế Phòng chờ cùng vẽ nhân vật qua `FigureStage.draw` → `Nv1.draw`, nên đổi avatar chỉ cần `avatar_stage` cho đường vẽ chung. Hai bộ smoke dùng chung phần dựng ở `tests/support/smoke_base.gd` (thư mục hồ sơ tạm, mở Sảnh, giả lập chuột phím, vào trận từ Phòng).

## Soạn thông điệp commit bằng Caveman

Codex đọc các skill Caveman trong [`.agents/skills`](../../.agents/skills/). Dự án lưu bộ skill từ [JuliusBrussee/caveman tại `41d4d9a`](https://github.com/JuliusBrussee/caveman/tree/41d4d9afb04a62a4ced3285326998b44895493b1/skills) cùng [giấy phép Apache 2.0](../../.agents/skills/CAVEMAN-LICENSE).

Gọi [`$caveman-commit`](../../.agents/skills/caveman-commit/SKILL.md) để soạn tiêu đề Conventional Commits từ diff. Tiêu đề dùng động từ và ưu tiên tối đa 50 ký tự. Việc ghi commit vẫn theo bước duyệt ở trên.

## Nén ảnh trước khi push

Ảnh chụp màn hình và ảnh preview chiếm phần lớn dung lượng repo. Git giữ mọi phiên bản của ảnh, nên ảnh lớn đã push sẽ nằm mãi trong lịch sử.

- Trước khi commit ảnh trong `screenshots/` hoặc `docs/`, chạy `tools/compress_images.py <thư mục ảnh>`. Script giảm ảnh PNG về bảng 256 màu và lưu với tối ưu PNG. Tên và đường dẫn ảnh giữ nguyên, nên liên kết Markdown không đổi. Ảnh chỉ được ghi lại khi nhỏ hơn ít nhất 5%. Ảnh chụp game thường giảm khoảng 70–75%.
- Trước khi commit ảnh vào `screenshots/`, chạy `python3 -I tools/screenshots.py check` để chắc mỗi ảnh có loại trong [sổ đăng ký](../../screenshots/INDEX.md). Xem [quản lý ảnh chụp](screenshots.md).
- Trước khi commit code, test hoặc `equipment/catalog.json`, chạy `python3 -I tools/check_archive_refs.py`. Lệnh trả mã 1 khi code đang chạy nhắc tới `archive/`, `art/archive/` hoặc id món đã lưu trữ. Xem [kho lưu trữ](../../archive/README.md).
- Trước khi push, chạy `tools/compress_images.py --check --since origin/dev`. Lệnh xét ảnh PNG đã thêm hoặc sửa từ `origin/dev` đến `HEAD`, cùng ảnh chưa commit. Lệnh trả mã 1 nếu còn ảnh nén được. Khi đó, bỏ `--check` để nén, sửa commit chưa push rồi chạy lại. Ảnh lớn đã nằm trong commit trước vẫn bị đẩy lên dù commit sau có nén, nên phải sửa chính commit chứa ảnh.
- Không nén asset game trong `art/`, như sprite, atlas và ảnh dùng trong trận, vì cần đủ màu. Script tự bỏ qua `art/`. Chỉ dùng `--allow-art` khi người dùng đồng ý giảm màu cho asset cụ thể.
- Script cần Python 3 và Pillow.


## Mở pull request không cần `gh` (chỉ khi người dùng yêu cầu)

Luồng mặc định là merge bằng `git` ở mục dưới, không cần PR. Mục này chỉ dùng khi người dùng muốn PR. Lệnh `git` chỉ đẩy nhánh lên, không tạo được pull request vì pull request là tính năng của GitHub. Không cần cài `gh`: sau `git push -u origin <nhánh>`, mở link so sánh trên trình duyệt rồi bấm **Create pull request**.

```text
https://github.com/thanhtungf21/skyline-duel/compare/<nhánh-đích>...<nhánh-của-bạn>?expand=1
```

Ví dụ PR vào `dev`: `compare/dev...sd-02/phong-1v1-gon?expand=1`. Khi push nhánh mới, GitHub cũng in sẵn link `pull/new/<nhánh>` nhưng link đó đặt đích là `main`, nên luôn đổi ô **base** thành `dev`. `git request-pull` chỉ in bản tóm tắt để gửi qua thư, không tạo PR trên GitHub.

## Lệnh nào cần GitHub, lệnh nào chỉ cần `git`

| Việc | Công cụ | Ghi chú |
| --- | --- | --- |
| Commit | `git` | Chỉ ghi vào máy hiện tại. |
| Push nhánh | `git` | `git push -u origin <nhánh>`. Đăng nhập GitHub qua Git credential là đủ. |
| Merge vào `dev` (hoặc `dev` vào `main`) | `git` | Làm theo mục bên dưới, không cần PR. |
| Tạo pull request | GitHub | Pull request là tính năng của GitHub, không phải của Git. Dùng link `compare` ở mục trên, hoặc `gh pr create` khi máy đã chạy `gh auth login`. |

Vì vậy commit và push luôn chạy được, còn bước tạo PR báo lỗi khi `gh` chưa đăng nhập. Push qua `git` dùng thông tin đăng nhập lưu trong Git credential, còn `gh` có phiên đăng nhập riêng.

## Hợp nhất vào `dev` không cần `gh`

Chỉ làm khi người dùng đồng ý merge. Các lệnh dưới đây lấy `dev` làm đích. Để merge `dev` vào `main`, thay `dev` bằng `main` và nhánh nguồn bằng `dev`, và chỉ làm khi người dùng đồng ý riêng. Checkout có thể dùng chung với phiên khác, nên không chuyển nhánh và không đụng tệp đang sửa dở.

1. `git fetch origin`, rồi kiểm tra `git merge-base --is-ancestor origin/dev HEAD`.
2. Nếu đúng, tức là nhánh đã chứa toàn bộ `origin/dev`, đẩy thẳng: `git push origin HEAD:dev`. Đây là merge fast-forward, không tạo commit merge.
3. Nếu sai, tức là `dev` có commit mới mà nhánh chưa có, merge trong worktree tạm để không động vào checkout đang dùng:

   ```sh
   git worktree add /tmp/sd-merge origin/dev
   git -C /tmp/sd-merge merge --no-ff <nhánh>
   # chạy kiểm thử trong /tmp/sd-merge nếu cần
   git -C /tmp/sd-merge push origin HEAD:dev
   git worktree remove /tmp/sd-merge
   ```

4. Cập nhật `dev` cục bộ mà không checkout: `git fetch origin dev:dev` (bỏ qua nếu đang đứng trên `dev`, dùng `git pull --ff-only`). Đối chiếu bằng `git ls-remote origin refs/heads/dev`.
5. Xóa nhánh công việc khi người dùng đồng ý: `git branch -d <nhánh>` rồi `git push origin --delete <nhánh>`. Nếu đang đứng trên nhánh đó, `git switch dev` trước; thay đổi chưa commit sẽ đi theo sang `dev`.
