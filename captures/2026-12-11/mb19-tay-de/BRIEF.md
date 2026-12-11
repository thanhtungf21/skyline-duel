# Brief: MB-19 · Lớp tay đè theo cơ chế ném và bắn

Quyết định, đối chiếu DDTank và tiêu chí nằm ở [kế hoạch model B, mục MB-19](../../../docs/plan/sd-11-model-b-migration.md#mb-19--lớp-tay-đè-theo-cơ-chế-ném-và-bắn). **Hợp đồng pixel** (canvas, mốc từng khung, ma-nơ-canh, tay mẫu, cách kiểm) nằm ở [hợp đồng lớp tay](../../../docs/design/body-size-chuan.md#hợp-đồng-lớp-tay-mb-19). Đọc cả hai trước khi làm. Brief này chỉ ghi việc cần làm, đầu ra và điểm dừng.

**Bộ kiểm:** `art/equipment/body/chuan/fit/hand/`. Gồm `hand.json`, `mannequin.png`, tay mẫu xám `mau/<khung>-<gan|xa|ngon>.png`, ảnh hướng dẫn `guides/<khung>.png` và `tong-quan.png`. Không sửa thư mục này. Nếu thấy số đo cần đổi, ghi đề xuất vào `out/a/KIEM-A.md`.

## Phạm vi

- **Sáu vũ khí:**
  - Bắn: Sấm Sét (mẫu), Lựu Đạn.
  - Ném: Pháo (mẫu, đổi từ bắn sang ném), Lu Gạch, Boomerang (Thường và Pow v1), Búa Minotaur.
- **Bốn thân:** ma-nơ-canh, Phi công, Nhẫn Giả Gió (nam B), và một bộ nữ B (đầu nữ F2, tóc T1).
- **Chỉ thay tay và nhịp ném hoặc bắn.**
  - Hình vũ khí, đạn, nổ, hố và Pow của Boomerang và Minotaur đã duyệt. Dùng nguyên ảnh nguồn ở `captures/2026-12-10/vu-khi-boomerang/out/a2/` và `captures/2026-12-10/vu-khi-lu-gach-minotaur/out/minotaur/`.
  - Lu Gạch dùng ảnh đã duyệt ở `out/lu-gach/`.
- Ghi kết quả vào `captures/2026-12-11/mb19-tay-de/out/`. Được tạo `tools/captures/sd11_mb19_tay_de.gd`.
- **Không được:** sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`; commit, đổi nhánh hoặc stash.

**Sandbox chặn màn hình ảo: không chạy Godot hay xvfb-run.** Ghi lệnh chạy vào `out/b/GHI-CHU-INGAME.md` rồi dừng. Claude chạy chụp và đo.

## Hai cổng và điểm dừng

Người dùng chỉ duyệt bản cuối (quyết định ngày 2026-12-11). Vẫn làm đủ hai cổng, nhưng chỉ dừng chờ người dùng ở cổng B.

1. **Cổng A, concept** (`out/a/`): dựng xong rồi **tự kiểm** theo tiêu chí A bên dưới. Ghi kết quả vào `out/a/KIEM-A.md`. Đạt thì làm tiếp cổng B, không chờ duyệt. Không đạt thì sửa trong cổng A.
2. **Cổng B, nháp ingame** (`out/b/`): dựng sprite, viết kịch bản chụp và script đo, rồi **dừng**. Claude chụp, đo và trình người dùng. Không tự ghi duyệt.
3. **Tích hợp** vào `art/`, `equipment/`, `battle/`: làm theo brief riêng, sau khi người dùng duyệt cổng B.

## Việc phải làm

### Cổng A · concept

1. **Tờ tỉ lệ tay** (`out/a/01-ti-le.png`):
   - Đặt tay T1 hiện tại, tay MB-19 và hình bóng DDTank (`tham-chieu/sd-11/04`, chỉ dùng hình bóng để so tỉ lệ) cạnh nhau, cùng H = 33 px, phóng ×4.
   - Ghi số đo: vai đến tâm nắm, đường kính nắm, độ dày cẳng tay.
2. **Bộ khung tay đè** (`out/a/khung/<khung>-<gan|xa|ngon>.png` và tờ ghép `out/a/02-khung-tay.png`):
   - Vẽ đủ 11 khung trong `hand.json`: `chong_cam`, bốn khung `ban_*`, sáu khung `nem_*`. Phần thu dùng lại khung theo chiều ngược.
   - Vẽ trên canvas 1480×1000 của hợp đồng, **chồng lên `mannequin.png` và tay mẫu `mau/`**. Giữ vai, tâm nắm và khuỷu ở đúng mốc. Được đổi hình khối nếp tay áo, ngón và găng.
   - Ảnh ImageGen sai khung thì căn về ma-nơ-canh bằng `tools/align_to_mannequin.py align`, rồi tách lớp. Không kéo giãn cho vừa.
   - Vẽ tay áo bằng thang xám chuẩn để tô theo bảng màu. Vẽ nắm tay bằng màu da.
3. **Bảng màu tay áo** (`out/a/bang-mau.json`):
   - Ba màu (nền, bóng, viền) cho mỗi bộ: ma-nơ-canh, Phi công, Nhẫn Giả Gió, bộ nữ.
   - Lấy màu từ tờ thân hiện có. Màu da lấy từ đầu B nam và đầu nữ F2.
4. **Tờ ghép** (`out/a/03-ghep.png`):
   - Bốn thân × hai cơ chế ở khung ngắm, hai hướng.
   - Có sáu vũ khí đặt `grip` vào mốc nắm.
5. **Tờ nhịp hai mẫu** (`out/a/04-nhip-phao.png`, `out/a/05-nhip-sam-set.png`, kèm GIF cùng tên):
   - Pháo: từ rút đến thu, có vệt vung khi nhả.
   - Sấm Sét: có độ giật và chớp nòng.
   - Có thêm hàng Pow.
6. **Hai nhịp riêng đã duyệt** gắn vào khung ném (`out/a/06-boomerang-minotaur.png`):
   - Boomerang bung cánh ở khung lấy đà.
   - Minotaur giơ búa ở khung lấy đà, chém tím ở khung nhả.

**Tiêu chí A (tự kiểm):**

- Mỗi lớp chạy `tools/fit_check.py <ảnh> --fit art/equipment/body/chuan/fit/hand/hand.json --kind hand_<khung>_<gan|xa|ngon> --preview out/a/kiem/<khung>-<lớp>.png`. Kết quả phải không có `FAIL` hay `WARN`, `nắm` phủ ít nhất 98%, và với lớp gần `tay áo` phủ ít nhất 98%. Chép bảng kết quả vào `out/a/KIEM-A.md`.
- Nắm rộng ít nhất 6 px ở 640×360.
- Tay áo khớp nét và màu với thân của cả bốn bộ. Không còn đường nối ở vai.
- Lòng tay chạm chuôi của cả sáu vũ khí.
- Cùng một khung tay dùng được cho cả nam và nữ.

### Cổng B · nháp ingame

7. **Sprite** (`out/b/sprite/`):
   - Thân cầm không tay cho bốn bộ, cắt từ tờ thân cầm hiện có. Gốc cắt giữ `HOLD_ORIGIN`.
   - Khung tay đè xám cho hai cơ chế, thu ×0,5 từ canvas hợp đồng (21,742 px mỗi đơn vị trận, chân tại (174, 457)).
   - Sáu vũ khí, mỗi món có `grip` đặt vào tâm nắm gần của khung.
   - Thân Nhẫn Giả Gió và bộ nữ giữ hình bóng ma-nơ-canh, chỉ khác màu và họa tiết ([luật cỡ thân trong trận](../../../docs/design/body-size-chuan.md#avatar-co-giãn-trong-trận-cố-định-chốt-2026-12-11)).
   - `out/b/than-tay.json` ghi rect, mốc và bảng màu.
8. **Kịch bản chụp** `tools/captures/sd11_mb19_tay_de.gd` (bản sao trong `out/b/`):
   - Tô tay áo theo bảng màu trong Godot, không dùng ảnh đã tô sẵn.
   - **Tờ ngắm:** 960 và 640, bốn bộ, hai hướng, ba góc 15°/45°/78°. Có ô ×4 chỗ cầm.
   - **Dải khung:** đủ các khung của hai cơ chế. Mỗi vũ khí một hàng. Có Pow.
   - **Đường bay:** 20 bước ở 15°, 45°, 78°, đánh dấu điểm phóng.
   - Thước ngắm cung có kim, như MB-18.
9. **Script đo** `out/b/do-ingame.py`, dựa trên `captures/2026-12-10/mb18-tay-ngan/out/b2/do-ingame.py`. Đo các mục sau:
   - Số đo tay theo H.
   - 0 px khác biệt dáng ngắm giữa ba góc.
   - Lòng tay chạm chuôi.
   - Đường bay không cắt alpha vũ khí sau điểm phóng và không chạm sàn trong 20 bước.
   - Thước ngắm 0 px chồng nhân vật.
   - Vùng đầu chỉ ghi số để tham khảo, không tính là lỗi.
10. **`out/b/GHI-CHU-INGAME.md`:**
    - Điểm phóng mới: đầu nòng của Sấm Sét và Lựu Đạn, mốc ném chung.
    - Thời lượng từng khung.
    - Lệnh chạy cho Claude.
    - Điểm người dùng cần xem.
    - Ghi "Chờ người dùng duyệt".

## Lệnh chạy dự kiến cho Claude

```sh
mb19="$PWD/captures/2026-12-11/mb19-tay-de/out/b"
export SKYLINE_XVFB="$HOME/.local/opt/xvfb"
CAPTURE_TIMEOUT=900 tools/capture-script.sh res://tools/captures/sd11_mb19_tay_de.gd "$mb19" &&
python3 "$mb19/do-ingame.py" --out "$mb19"
```

## Tham chiếu

- [Concept T1 P2](../../2026-12-10/mb18-tay-ngan/out/a-p2/02-vat-nem-t1.png). Dùng để giữ nét và chất liệu, không giữ tỉ lệ.
- Ảnh DDTank `tham-chieu/sd-11/04`–`06` và Gunny Java `tham-chieu/sd-11/10`: chỉ dùng để tham khảo tỉ lệ và nhịp, không chép hình.
- Ảnh cầm tay Gunny ở `captures/gunny-vu-khi-tham-khao/01-phao/cam-tay.png` và `09-sam-set/cam-tay.png`: chỉ dùng để tham khảo cách vật xoay khi ném, không đưa vào `art/`.
- [Mẫu prompt vũ khí](../../../docs/skills/skyline-equipment-art/prompts/weapon.md), `prompts/style-lock.md`.
