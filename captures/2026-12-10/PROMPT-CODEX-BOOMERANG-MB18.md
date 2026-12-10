# Prompt dán cho Codex: Boomerang A2 và MB-18 cổng B vòng 2

**Cập nhật 2026-12-10:** ba súng của vòng 2 đã qua cổng B (Claude chụp và đo, xem `mb18-tay-ngan/out/b2/GHI-CHU-INGAME.md`). Codex chỉ còn mục 7 (Boomerang) của `BRIEF-B2.md` và A2. Không sửa phần ba súng trong `out/b2/`.

Hai việc độc lập. Có thể dán hai lần ở hai phiên, hoặc một phiên làm lần lượt. Mỗi việc dừng ở điểm dừng của brief.

## 1. Prompt bắt đầu

```
Làm hai việc trong repo skyline-duel (nhánh hiện tại, không đổi nhánh, không commit, không stash).
Đọc AGENTS.md trước.

Việc 1 · Boomerang A2 (cơ chế và hiệu ứng).
Brief: captures/2026-12-10/vu-khi-boomerang/BRIEF.md, đọc mục "Cập nhật 2026-12-10", "A2" và "Ràng buộc".
Kết quả vào captures/2026-12-10/vu-khi-boomerang/out/a2/ (boomerang-dan.png, boomerang-no-ho.png,
boomerang-pow.png) và ghi prompt ảnh vào out/PROMPTS.md. A1 đã chốt (B Thường, B Pow v1).
Đã chốt: bậc đặc biệt 145/145/145/25, nhận qua quay rương; hố Pow bằng hố thường (không pow_crater).
Trình xong thì DỪNG, không làm cổng B của Boomerang trong việc này, không tự ghi duyệt.

Việc 2 · MB-18 P2 cổng B vòng 2 (ba súng và hai Boomerang).
Brief: captures/2026-12-10/mb18-tay-ngan/BRIEF-B2.md (đọc cả mục 7 về Boomerang).
Kết quả vào captures/2026-12-10/mb18-tay-ngan/out/b2/. Không chạy Godot hay xvfb-run (sandbox chặn):
dựng sprite, sửa kịch bản chụp và script đo, ghi lệnh chạy vào out/b2/GHI-CHU-INGAME.md rồi DỪNG.
Không sửa art/, equipment/, battle/, ui/, tests/.

Chung: không chép hình hay tên của game khác; chữ và số trên ảnh vẽ bằng PIL; không tự ghi duyệt.
Khi xong, in danh sách tệp đã tạo và các điểm cần người dùng chọn.
```

## 2. Prompt tiếp tục (khi Codex bị ngắt hoặc làm dở)

```
Tiếp tục công việc dở trong repo skyline-duel. Không làm lại phần đã xong.

1. Đọc AGENTS.md, rồi hai brief:
   - captures/2026-12-10/vu-khi-boomerang/BRIEF.md (mục A2)
   - captures/2026-12-10/mb18-tay-ngan/BRIEF-B2.md
2. Liệt kê tệp hiện có trong captures/2026-12-10/vu-khi-boomerang/out/a2/ và
   captures/2026-12-10/mb18-tay-ngan/out/b2/. So với danh sách đầu ra của từng brief,
   ghi ra: đã xong, làm dở, chưa làm. Tệp có sẵn mà đạt yêu cầu thì giữ nguyên.
3. Làm tiếp từ mục đầu tiên chưa xong, theo thứ tự brief. Mục làm dở thì kiểm lại rồi sửa tiếp,
   không dựng lại từ đầu.
4. Giữ nguyên ràng buộc: không commit, không đổi nhánh, không stash, không chạy Godot hay xvfb-run,
   không sửa art/, equipment/, battle/, ui/, tests/, không tự ghi duyệt.
5. Khi mọi đầu ra của brief đủ thì DỪNG và in: tệp mới tạo lượt này, mục còn thiếu (nếu có),
   điểm cần người dùng chọn.
```

## Trạng thái khi Codex hết usage (2026-12-10, Claude kiểm thư mục)

**Việc 1 · Boomerang A2: chưa bắt đầu.** Chưa có `vu-khi-boomerang/out/a2/`. `out/PROMPTS.md` chỉ có prompt A1.

**Việc 2 · MB-18 cổng B vòng 2: làm dở, mới có ba súng.** Trong `mb18-tay-ngan/out/b2/`:

| Mục brief | Tình trạng |
| --- | --- |
| 1 Điểm phóng Lựu Đạn, Sấm Sét | Có nháp: `tia-ra-nong-nhap.csv`, `muzzle` mới trong `than-cam.json` (cần chụp Godot kiểm) |
| 2 Vá vai thân cầm, ba bộ | Có sprite `pilot-`, `ninja-`, `mannequin-` × `gun`/`throw`/`prone`; `dung-nhap.py` có `sleeve_cutout`; `doi-chieu-tay.png`. Chưa duyệt bằng mắt |
| 3 Dáng nằm, vũ khí lưng | Có `weapon-*-back-*.png`, `prone_masks`, `chong-alpha-nhap.csv` |
| 4 Sửa phép đo thước | `do-ingame.py` có `measure_hud`; chưa chạy trên ảnh Godot |
| 5 Kịch bản chụp | `out/b2/sd11_mb18_p2_ingame.gd` đã có (trùng bản ở `tools/captures/`, chưa có nhánh Boomerang); chưa chụp |
| 6 Script đo | `do-ingame.py` có; chưa chạy |
| **7 Boomerang** | **Chưa làm.** `sprite/` không có tệp boomerang, `than-cam.json` chỉ có `cannon`, `grenade`, `lightning` |
| 8 `GHI-CHU-INGAME.md` | **Chưa có** |

**Còn lại cho Codex:** mục 7 (sprite Boomerang Thường và Pow v1 từ `vu-khi-boomerang/out/a1/nguon/`, thêm vào `than-cam.json`, kịch bản chụp, script đo, `tia-ra-nong-nhap.csv`), mục 8, rà mục 2 bằng mắt, rồi toàn bộ A2 của Boomerang.
**Còn lại cho Claude (sau Codex):** chụp Godot, chạy `do-ingame.py`, báo cổng B.

### Prompt tiếp tục (bản đã chỉnh theo trạng thái trên)

```
Tiếp tục công việc dở trong repo skyline-duel. Không làm lại phần đã xong. Không commit, không đổi nhánh, không stash,
không chạy Godot hay xvfb-run, không sửa art/, equipment/, battle/, ui/, tests/, không tự ghi duyệt.
Đọc AGENTS.md, rồi captures/2026-12-10/PROMPT-CODEX-BOOMERANG-MB18.md mục "Trạng thái khi Codex hết usage".

Thứ tự:
1. Việc 2, mục 7 của captures/2026-12-10/mb18-tay-ngan/BRIEF-B2.md (Boomerang). Mở rộng out/b2/ hiện có:
   thêm sprite Boomerang vào sprite/, thêm khóa boomerang và boomerang_pow vào than-cam.json (nắm đầu một cánh, Thường 80°,
   Pow v1 0,632 H và −27°, điểm phóng (31, −17)), thêm vào dung-nhap.py, do-ingame.py, tia-ra-nong-nhap.csv và kịch bản chụp.
   Đối chiếu số nắm và cỡ với ../out/a-p2/DIEM-PHONG-P2.md.
2. Rà bằng mắt doi-chieu-tay.png và các sprite tay trong out/b2/; chỉ sửa chỗ còn đường nối vai hoặc lệch nét.
3. Viết out/b2/GHI-CHU-INGAME.md (điểm phóng mới, số đo nháp, lệnh chạy, điểm cần người dùng xem, "Chờ người dùng duyệt").
   DỪNG ở đây cho việc 2.
4. Việc 1: A2 theo captures/2026-12-10/vu-khi-boomerang/BRIEF.md (mục "Cập nhật 2026-12-10" và "A2"), ra out/a2/ và ghi
   prompt ảnh vào out/PROMPTS.md. DỪNG sau khi trình.
Cuối cùng in: tệp mới tạo lượt này, mục còn thiếu, điểm cần người dùng chọn.
```

## Sau khi Codex xong

Báo Claude. Claude chạy Godot và đo (`tools/captures/sd11_mb18_p2_ingame.gd`, `out/b2/do-ingame.py`), rồi trình người dùng duyệt cổng B.
