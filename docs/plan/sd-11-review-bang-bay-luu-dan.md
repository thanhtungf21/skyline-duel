# SD-07 · SD-11 — Rà bản nháp hiệu ứng Băng, Bay, Lựu Đạn

Ngày rà: 2026-12-04. Đối tượng rà là biên bản Codex bàn giao kèm script thử và ảnh trong `captures/2026-12-04/vu-khi-gunny41/out/dan/`. Thư mục này không được commit nên chỉ có trên máy đã chụp. Tệp chính là `BAN-GIAO-CLAUDE.md`.

**Trạng thái sau lần rà:** Theo bàn giao hiện tại, người dùng đã duyệt Băng và Lựu Đạn; sprite và hiệu ứng đã tích hợp vào `battle/arena.gd`. Bay đã chuyển sang tia xanh và động tác ném máy bay theo bàn giao riêng. Cần kiểm render Băng/Lựu Đạn trong trận thật sau tích hợp và chơi thử; các ghi chú bên dưới mô tả thời điểm rà bản nháp, không phải trạng thái duyệt hiện tại.

Kết luận: biên bản trung thực, đã tự nêu phần lớn giới hạn và không đổi luật. Rủi ro chính là hai bản thử viết đè cả hàm vẽ đạn. Chép nguyên vào game sẽ làm hỏng hình các loại đạn khác.

## Điểm đã đối chiếu, khớp mã

- Băng: `FREEZE_TURNS = 2`. `_apply_blast` tạo sự kiện `freeze`. Phát có sát thương chạm người thì tạo `thaw` ([match_rules.gd](../../battle/match_rules.gd), `_apply_blast`). Hết lượt bỏ cũng tạo `thaw` (vòng `while frozen[next] > 0`). Ảnh hiện số 1 vì đã trừ một lượt bỏ, giải thích đúng.
- Bay: `_teleport_to` không tìm được chỗ đứng thì gửi sự kiện `teleport` với `from == to`.
- Lựu Đạn: catalog ghi `shots: 1`, nên Pow vẫn chỉ bắn 1 viên. Câu "mỗi ca một viên" trong biên bản đúng.
- `/tmp/skyline_chat_lieu.gd` và `/tmp/skyline_grenade_arena.gd` giống hệt `bang-bay-chat-lieu-arena.gd` và `luu-dan-arena.gd` trong captures. Ảnh đúng là chụp từ code đã bàn giao.

## Lỗi phải sửa trước khi tích hợp

1. **Bản thử Băng/Bay viết đè cả `_draw_projectile`** (`bang-bay-chat-lieu-arena.gd`).
   - Đạn nào không phải Băng (kể cả đạn thường và Hạt nhân) đều bị vẽ thành máy bay giấy.
   - Mất mũi tên ↑ khi đạn bay khỏi màn hình, mất phần cắt theo khung và mất hình đạn riêng của từng vũ khí (`WeaponArt.beam_shot`, `WeaponArt.projectile`).
   - Cách sửa: chỉ thêm nhánh cho Băng và Bay vào hàm gốc `_draw_projectile` trong [arena.gd](../../battle/arena.gd), lấy loại đạn theo từng viên (`flight.ammo`) chứ không theo `match_state.ammo`.
2. **Bản thử Lựu Đạn cũng viết đè `_draw_projectile`** (`luu-dan-arena.gd`). Nó chỉ vẽ đạn `Ammo.NORMAL`, nên Băng, Bay và Hạt nhân bay vô hình, và cũng mất mũi tên ↑. Cách sửa giống mục 1.
3. **Lựu Đạn trong game đã xoay sẵn.** Hàm gốc đã xoay đạn bằng đúng công thức `round_age * 12.0 * signf(velocity.x)` qua `WeaponArt.projectile`. Phần mới thật chỉ là hình cắt từ `luu-dan.png` và lớp chớp, vòng cam, mảnh bụi lúc nổ. Khi tích hợp, chỉ đưa phần chênh này vào [battle_weapon_art.gd](../../equipment/battle_weapon_art.gd).

## Phần kiểm còn yếu

4. **`kiem-luu-dan.gd` không có `assert`, chỉ in kết quả.** Lớp vẽ riêng `EffectLayer` bị tắt (`visible = false`) nên không có tác dụng, và còn đặt màu xanh lơ cho lựu đạn. Cần bỏ lớp đó và thêm `assert` cho số viên đạn và số vụ nổ.
5. **Nhận biết "Bay thất bại" bằng `from != to` là đoán gián tiếp.** Nếu phát Bay thành công nhưng đáp đúng chỗ cũ (bắn sát chân), hiệu ứng sẽ báo nhầm là thất bại. Đề xuất thêm trường `"ok"` vào sự kiện `teleport`. Đây là thay đổi nhỏ ở luật, cần người dùng đồng ý.
6. **Ca Bay thất bại chỉ thử đường "không có mặt đất".** Script xóa hết địa hình (`terrain = []`). Còn thiếu hai đường: bị tường chặn và đè lên đối thủ.
7. **Ảnh `hoan-thien-bay-dap-thuong-960.png` có vòng đáp cạnh P2 nhưng không thấy rõ P1 đứng ở đó.** Bản đồ nhỏ chỉ hiện một chấm. Cần chụp gần hoặc in tọa độ chân của P1 so với `event.to`.
8. **Hình khối băng thử ghi cứng cao 67 px** (`_draw_ice`), không theo khung người truyền vào. Khi đổi kích thước nhân vật, khối băng sẽ lệch.
9. **Ca vỡ băng gọi thẳng `_apply_blast`.** Chưa kiểm vỡ băng qua một phát bắn thật, cũng chưa kiểm hình khi băng tự rã vì hết lượt. Biên bản đã tự ghi điều này.

## Quy trình

10. **Sai thứ tự [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).** Concept máy bay giấy (`bay-may-bay-concept.png`) và hiệu ứng nổ Lựu Đạn (`luu-dan-no-concept.png`) vẫn chờ duyệt, nhưng đã có bản nháp ingame. Câu mở đầu biên bản "Người dùng đã duyệt preview ingame" cần tách rõ: đầu đạn Băng đã duyệt; Bay và hiệu ứng nổ chưa.
11. **Chưa kiểm được các tham chiếu DDTank41** (commit `7fcb55290e4c7aabd6887d3c1ccd2621b5080924`, `Game.Logic/Phy/Object/SimpleBomb.cs`, `BombAction.as`, `GameLiving.as`) vì repo đó không có trên máy rà. Biên bản đã tự ghi rằng đây chỉ là đối chiếu cơ chế, không phải bằng chứng về hình.
12. **Thư mục có nhiều bộ ảnh cũ** (`bay-0-*`, `bang-tia-moi-*`, `vet-moi-*`) mà biên bản không nhắc tới. Cần ghi bộ nào là bản cuối.

## Việc cần làm trước khi tích hợp

- [x] Người dùng duyệt concept máy bay giấy và hiệu ứng nổ Lựu Đạn (cổng A, 2026-12-04).
- [x] Viết lại hai bản thử để chỉ vẽ phần của mình (2026-12-04, xem mục dưới). Khi tích hợp, chuyển phần này thành nhánh trong `_draw_projectile` gốc.
- [x] Sự kiện `teleport` có trường `ok` sau khi sửa luật Bay trên Cầu Vồng. Bản nháp dùng trường này để xử lý cả ca đáp tại chỗ.
- [x] Đưa script thử khỏi `/tmp` và thêm kiểm `PASS/FAIL` cho Lựu Đạn và phân vai vẽ.
- [x] Bổ sung ca Bay bị tường chặn, Bay bị đối thủ chặn, Băng vỡ qua phát bắn thật và tự rã khi hết lượt.
- [x] Kiểm ở 960×540 và 640×360, cả hai hướng bắn, chuyển động thường và giảm. Vòng đáp hiện cùng lúc chân nhân vật tới.
- [x] Người dùng duyệt bản chạy Băng và Lựu Đạn (cổng B), theo bàn giao hiện tại. Bay được duyệt và tích hợp theo phương án tia xanh riêng.
- [ ] Kiểm render Băng và Lựu Đạn trong trận thật sau tích hợp ở 960×540 và 640×360; chơi thử.

## Viết lại hai bản thử (2026-12-04)

Mã game không đổi, vì concept Bay và hiệu ứng nổ Lựu Đạn chưa được duyệt. Hai bản thử trong captures được viết lại như sau:

- **Cách chia việc vẽ.** Mỗi bản thử tách ra các viên đạn của mình, nằm trong khung nhìn. Các viên còn lại trả cho `super._draw_projectile()` vẽ, gồm đạn thường, Hạt nhân, đạn của vũ khí khác và mũi tên ↑ khi đạn ra khỏi khung.
  - `bang-bay-chat-lieu-arena.gd` nhận viên Băng và Bay, kèm vệt bay của loạt đó.
  - `luu-dan-arena.gd` chỉ nhận đạn thường của Lựu Đạn. Vệt bay vẫn do game vẽ, nên vệt cam trang trí cũ đã bỏ.
- **Đổi nhỏ trong bản thử.** Chọn hình theo loại đạn của từng viên (`flight.ammo`), có tính cả tỉ lệ `flight.scale`. Bề ngang khối băng lấy theo khung người. Chiều cao `ICE_HEIGHT` đặt thành hằng số có ghi chú.
- **Script kiểm** nạp bản thử từ captures, không còn dùng `/tmp`.
  - `kiem-ban-thu-viet-lai.gd` kiểm bản thử chỉ vẽ đúng viên của mình. Chạy 7 ca × chuyển động thường/giảm, được 42/42 PASS.
  - `kiem-luu-dan.gd` bỏ lớp `EffectLayer` không dùng, thêm kiểm 1 viên và 1 vụ nổ `grenade`. Chạy 16/16 PASS.
  - `kiem-bang-bay-hoan-thien.gd` và `xem-bay-may-bay.gd` chạy lại, ảnh đã làm mới.
- **Chưa làm:** trường `ok` cho sự kiện `teleport` (mục 5), các ca Bay bị chặn (mục 6), xác minh vị trí P1 tại vòng đáp (mục 7).

## Bản chạy cổng B

`captures/2026-12-04/vu-khi-gunny41/out/dan/ban-duyet/index.html` phát các khung hình Godot lấy từ `ban-chay-duyet.gd`. Có 28 đoạn, gồm 7 ca × 2 hướng bắn × 2 chế độ chuyển động. Mỗi ca có ảnh ở hai kích thước. Hai ca chặn dùng bệ hẹp với hình chữ nhật va chạm thử trên nền Bến Mây. Phát Bay chạy qua luật thật. Bản sao luật bỏ riêng vật cản xác nhận cùng điểm chạm có chỗ đáp.

- **Bay đáp.** Hiện vòng tại `event.to` khi `visual_feet` tới đó. Điểm đáp P1 là (931,56, 621), P2 là (534,22, 621) trong bộ ca này. Bay thất bại giữ nguyên vị trí và không hiện vòng.
- **Băng.** Cùng một phát Băng bỏ lượt thứ nhất của đối thủ. Số lượt còn lại nằm ở cạnh khối băng để dễ đọc cùng nhãn người chơi. Phát thường trúng thực sự tạo `thaw`, trừ HP và hiện mảnh văng. Bỏ lượt để qua lượt bị bỏ thứ hai tạo `thaw` cùng `skip_turn`, hiện vòng tan và giữ HP. Giảm chuyển động dùng vệt mảnh tĩnh hoặc vòng tan tĩnh.
- **Lựu Đạn.** Một quả bay và một vụ nổ, kể cả Pow. Chớp, vòng cam và bụi nằm tại điểm nổ trên sàn. Giảm chuyển động chỉ thêm vòng tĩnh.

Windows chạy `render-review.ps1` cùng thư mục bản thử. Script mở desktop riêng, xuất vào `ban-duyet/`. Godot 4.7.2 đạt 276/276 kiểm tra trong bản chạy, 42/42 phân vai vẽ và 16/16 Lựu Đạn. `match_rules_items` và `ui_smoke` đạt. Đây là kết quả bản nháp trước khi duyệt và tích hợp; trạng thái hiện tại ở đầu trang.
