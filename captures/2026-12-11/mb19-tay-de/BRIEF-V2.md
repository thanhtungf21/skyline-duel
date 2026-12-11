# Brief: MB-19 bản 2 · lớp tay đè cho Phi công với Pháo (ném) và Sấm Sét (bắn)

Làm lại lớp tay MB-19 theo **hợp đồng lớp tay mới**. Bản 1 (`out/`) làm theo brief cũ: dựng tay bằng hình tròn và dải màu trong Pillow ở cỡ game, không vẽ trên canvas hợp đồng, không chạy `fit_check`. Claude đã đặt các lớp của bản 1 lên canvas hợp đồng và chạy `fit_check`: **không lớp gần hay xa nào đạt** (0/22).

| Lệch | Số đo bản 1 (`review/codex-vs-hop-dong.png`) |
| --- | --- |
| Tay áo bắt đầu giữa ngực, không từ vai | `tay áo` phủ 66–75% ở các khung ngắm, bắn, rút (cần ≥ 98%) |
| Tay xa đặt trước tay gần, ôm nòng ở x ≈ 20 | Tay xa: `nắm` 37–74%, `WARN ngoài nắm` 10–31% ở mọi khung |
| Khung nghỉ khác hợp đồng | `chong_cam` gần: `nắm` 0% |
| Lấy đà cao và lùi hơn mốc | `nem_lay_da_1` gần: `nắm` 36%, `tay áo` 11% |
| Dải khung và mốc ném tự đặt | 3 khung rút, mốc ném (16,45; −8,3) thay vì 11 khung và mốc (21,4; −8,6) của `hand.json` |

**Giữ từ bản 1:** tách vải và da để tô theo bảng màu, hàng Pow, cách dựng tờ nhịp và GIF, khung của script đo. Bản 1 giữ nguyên để so, không xóa.

Bản này **thu hẹp phạm vi** còn một bộ và hai vũ khí để chốt tay trước. Bốn vũ khí còn lại và ba bộ khác làm sau khi người dùng duyệt bản này.

## Đọc trước

- [Hợp đồng lớp tay](../../../docs/design/body-size-chuan.md#hợp-đồng-lớp-tay-mb-19): canvas, mốc 11 khung, kích thước, cách kiểm.
- [Kế hoạch MB-19](../../../docs/plan/sd-11-model-b-migration.md#mb-19--lớp-tay-đè-theo-cơ-chế-ném-và-bắn): thứ tự lớp, dải khung, hiệu ứng.
- [Mẫu brief lớp tay](../../../docs/skills/skyline-equipment-art/prompts/hand-layer-brief.md): quy tắc chung.
- `docs/skills/skyline-equipment-art/prompts/style-lock.md`.

Bộ kiểm `art/equipment/body/chuan/fit/hand/` (`hand.json`, `mannequin.png`, `mau/`, `guides/`, `tong-quan.png`) chỉ đọc. Thấy số đo cần đổi thì ghi đề xuất vào `KIEM-A.md`.

## Phạm vi

| Mục | Giá trị |
| --- | --- |
| Bộ trang phục | Phi công, thân số 0. Tờ thân cầm `art/equipment/body/chuan/body_hold.png` (bỏ tay khi cắt). Bảng màu vải lấy từ tờ này. |
| Đầu ghép | Đầu B nam (`head_side.png`), tóc mặc định. Màu da lấy từ đầu B. |
| Vũ khí ném | **Pháo** `weapon_cannon`. Ảnh `captures/2026-12-10/mb18-tay-ngan/out/b2/sprite/weapon-cannon.png`; `grip` (111,30; 114,10) theo `catalog.json` mục `art`. Đổi từ bắn sang ném. |
| Vũ khí bắn | **Sấm Sét** `weapon_lightning`. Ảnh `.../b2/sprite/weapon-lightning.png`; `grip` (111,65; 86,8). Tính lại `launch_point` (đầu nòng ở khung giật). |
| Pow | Có. Pháo Pow vung có quầng sáng ở nắm khi lấy đà. Sấm Sét Pow có 3 tia ở chớp nòng. |
| Kết quả | `captures/2026-12-11/mb19-tay-de/v2/` (gọi tắt `v2/`) |

- **Không được:** sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`; commit, đổi nhánh hoặc stash.
- **Không chạy Godot hay xvfb.** Ghi lệnh vào `v2/b/GHI-CHU-INGAME.md`.
- Được thay `tools/captures/sd11_mb19_tay_de.gd` bằng bản mới.

## Hai cổng và điểm dừng

Người dùng chỉ duyệt bản cuối.

1. **Cổng A, concept** (`v2/a/`): làm xong rồi tự kiểm theo tiêu chí A. Đạt thì sang cổng B, không chờ duyệt. Chưa đạt thì sửa trong cổng A, không sang B.
2. **Cổng B, nháp ingame** (`v2/b/`): dựng sprite, kịch bản chụp và script đo, rồi **dừng**. Claude chụp, đo và trình người dùng. Không tự ghi duyệt.
3. **Tích hợp:** brief riêng, sau khi người dùng duyệt.

## Cổng A

1. **Khung tay** (`v2/a/khung/`):
   - Vẽ đủ 11 khung của `hand.json`: `chong_cam`, `ban_rut`, `ban_ngam`, `ban_giat`, `ban_giu`, `nem_rut`, `nem_ngam`, `nem_lay_da_1`, `nem_lay_da_2`, `nem_nha`, `nem_theo_da`. Phần thu dùng lại khung theo `strips` trong `hand.json`, không vẽ thêm.
   - Mỗi khung có `<khung>-gan.png`, `<khung>-xa.png` và `<khung>-ngon.png`. Ba khung `chong_cam`, `nem_nha` và `nem_theo_da` không có `ngon`, tổng cộng 30 lớp.
   - Thêm mặt nạ vải `<khung>-gan-vai.png` và `<khung>-xa-vai.png`, phần trắng là vải.
   - Canvas 1480×1000, nền trong suốt. **Vẽ chồng lên `mannequin.png` và `mau/<khung>-<lớp>.png`**, rồi chỉ giữ nét vẽ mới (`fit_check --over-mannequin` dùng được).
   - Giữ vai, khuỷu và tâm nắm đúng mốc trong `guides/<khung>.png`. Được đổi nếp tay áo, cổ tay áo và độ bầu của nắm.
   - **Vẽ như minh họa** theo khóa phong cách: viền nâu đậm, vải ba sắc, nắm có khối sáng tối. Không dựng bằng hình tròn và dải màu. Ảnh ImageGen lệch khung thì căn bằng `tools/align_to_mannequin.py align`, không kéo giãn.
   - Tay áo bắt đầu từ vai. Tay xa nằm dưới thân, chỉ phần nắm và cổ tay lộ ra trước ngực.
   - `ngon` là mảng mép nắm ôm qua chuôi, có viền, không vạch ngón.
2. **Tự kiểm** (`v2/a/kiem/`): chạy lệnh sau cho từng lớp và lưu ảnh preview.

   ```sh
   python3 tools/fit_check.py v2/a/khung/<khung>-<lớp>.png \
     --fit art/equipment/body/chuan/fit/hand/hand.json \
     --kind hand_<khung>_<lớp> --preview v2/a/kiem/<khung>-<lớp>.png
   ```

3. **Bảng màu** (`v2/a/bang-mau.json`): ba màu vải (nền, bóng, viền) của Phi công và màu da của đầu B.
4. **Tờ ghép** (`v2/a/01-ghep.png`):
   - Phi công ở `nem_ngam` cầm Pháo và ở `ban_ngam` cầm Sấm Sét, hai hướng.
   - Có ô ×4 chỗ cầm.
5. **Tờ nhịp** (`v2/a/02-nhip-phao.png` và `03-nhip-sam-set.png`, kèm GIF cùng tên), có hàng Thường và hàng Pow:
   - **Pháo:** rút → ngắm → lấy đà 1, 2 (Pháo đi theo nắm, xoay ngược 30–60°) → nhả (vệt vung 3 nét cung trắng mờ trong 2 khung, Pháo ẩn khỏi tay, đạn sinh tại mốc ném (21,4; −8,6)) → theo đà → thu (Pháo hiện lại ở lưng).
   - **Sấm Sét:** rút → ngắm → giật (nắm và súng lùi 0,06 H theo trục nòng, chớp điện trắng-xanh tại đầu nòng trong 2 khung) → giữ (trả nửa độ giật) → thu.
   - Thời lượng lấy từ `hand.json`.
6. **`v2/a/KIEM-A.md`:** chép nguyên bảng `fit_check` của 30 lớp, kèm từng tiêu chí A dưới đây và kết quả.

**Tiêu chí A:**

- 30 lớp không có `FAIL` hay `WARN`. `nắm` phủ ít nhất 98%. Lớp gần có `tay áo` phủ ít nhất 98%.
- Nắm rộng ít nhất 6 px ở 640×360.
- Lòng tay chạm chuôi của Pháo và Sấm Sét ở cả hai hướng.
- Tay áo khớp nét và màu với thân Phi công. Không có đường nối ở vai.

## Cổng B

7. **Sprite** (`v2/b/sprite/`):
   - 30 lớp tay và mặt nạ vải, thu ×0,5 (21,742 px mỗi đơn vị trận, chân tại (174, 457)).
   - Thân cầm không tay của Phi công, gốc cắt giữ `HOLD_ORIGIN`.
   - Pháo và Sấm Sét, Thường và Pow.
   - `v2/b/than-tay.json` ghi rect, mốc và bảng màu.
8. **Kịch bản** `tools/captures/sd11_mb19_tay_de.gd` (bản sao trong `v2/b/`):
   - Tô vải theo bảng màu trong Godot.
   - Thứ tự vẽ: tay xa, thân, vũ khí, tay gần, ngón, đầu.
   - **Tờ ngắm:** 960 và 640, hai hướng, góc 15°/45°/78°, có ô ×4.
   - **Dải khung:** đủ hai cơ chế, có Pow.
   - **Đường bay:** 20 bước, đánh dấu điểm phóng.
   - Thước ngắm cung có kim.
9. **Script đo** `v2/b/do-ingame.py`, dựa trên `out/b/do-ingame.py`. Đo các mục:
   - Số đo tay theo H.
   - 0 px khác dáng giữa ba góc.
   - Lòng tay chạm chuôi.
   - Đường bay không cắt vũ khí sau điểm phóng và không chạm sàn.
   - Thước ngắm 0 px chồng nhân vật.
10. **`v2/b/GHI-CHU-INGAME.md`** ghi các mục:
    - `launch_point` mới của Sấm Sét và mốc ném chung.
    - Thời lượng từng khung.
    - Lệnh chạy cho Claude (như dưới).
    - Điểm người dùng cần xem.
    - Dòng "Chờ người dùng duyệt".

## Lệnh chạy cho Claude

```sh
mb19="$PWD/captures/2026-12-11/mb19-tay-de/v2/b"
export SKYLINE_XVFB="$HOME/.local/opt/xvfb"
CAPTURE_TIMEOUT=900 tools/capture-script.sh res://tools/captures/sd11_mb19_tay_de.gd "$mb19" &&
python3 "$mb19/do-ingame.py" --out "$mb19"
```

## Tham chiếu

- Ảnh DDTank `tham-chieu/sd-11/04`–`06`: chỉ dùng tham khảo tỉ lệ và nhịp, không chép hình.
- Ảnh cầm tay Gunny `captures/gunny-vu-khi-tham-khao/01-phao/cam-tay.png` và `09-sam-set/cam-tay.png`: chỉ dùng tham khảo cách vật xoay.
- Bản 1 và ảnh so: `out/a/`, `review/codex-vs-hop-dong.png`.
