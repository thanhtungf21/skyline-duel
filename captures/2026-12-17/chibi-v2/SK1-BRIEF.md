# Brief SK1: Codex phân tích skeleton từ avatar và concept đã duyệt (SD-11 · MB-22)

Người dùng giao (2026-12-17): **Codex tự phân tích skeleton** từ các ảnh đã duyệt, người dùng xem và duyệt. Duyệt xong
thì áp vào game theo kế hoạch ở mục 4 (Claude hoặc Codex làm).

Chạy được ngay, không cần chờ NV0e vòng 2. Mốc đầu lấy tạm từ `out/nv0e/GHI-CHU-CONG-A.md`; khi NV0e vòng 2 duyệt chỉ
đo lại mốc đầu.

Đợt này **chỉ phân tích, chưa sửa game**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. Không ghi đè tệp
trong `out/` đã có. Kết quả ghi vào **`captures/2026-12-17/chibi-v2/out/sk1/`**. Trình xong thì **dừng chờ duyệt**.

## 1. Nguồn đã duyệt

| Tệp | Là gì |
| --- | --- |
| `out/nv0d/chinh-dien-nam-ao-phong.png`, `chinh-dien-nam-ba-lo.png`, `chinh-dien-nu.png` | **Avatar mặc định đã duyệt.** Chuẩn của thân avatar. Ghi chú duyệt: giữ ảnh dù vai hẹp hơn A1, skeleton sửa theo ảnh |
| `out/nv0c/phac-chinh-dien-{nam,nu}.png` | Phác chính diện đã duyệt |
| `out/nv0/dang-tran-nam-B.png`, `out/nv0/dang-tran-nu.png` | **Concept dáng trận đã duyệt** (thân cân đối, không chibi) |
| `out/nv0/chan-dung-{nam,nu}-B.png` | Mặt B đã chốt |
| `nv0c/khung/so-do-A1.json`, `khung-avatar-A1-*.png` | Skeleton A1 do Claude dựng. **Chỉ để đối chiếu**, sai chỗ nào so với ảnh duyệt thì theo ảnh |
| `out/nv0e/GHI-CHU-CONG-A.md` | Mốc đầu tạm |

Luật đã chốt, đọc ở `docs/design/chibi-v2.md` mục "Quyết định đã chốt":

- **Avatar và trận theo hai luật khác nhau.**
  - **Avatar:** đầu cố định (đúng chỗ, cỡ NV0d, nhìn thẳng). Mỗi Áo mang dáng riêng tùy ý từ cổ xuống. Tay và đạo cụ không lấn vùng đầu.
  - **Trận:** đơn giản nhất: hình bóng và màu trang phục, tóc, nón thay dễ, biểu cảm chung của trận, dáng theo rig trận.
- Ô ngoại hình: Áo (cổ xuống, kể cả giày), Nón, Kính, Tóc, Mặt (chỉ avatar), Mắt (nhuộm tròng, cả trận), Cánh, Set
  (vẽ trọn), Vũ khí (trận). Nón che kín mặt thì ẩn Tóc, Mặt, Mắt, Kính.

Code hiện có để đọc (không sửa): `equipment/avatar_rig.gd`, `equipment/catalog.json`,
`art/equipment/body/chuan/layers.json`, `battle/arena.gd`, `battle/match_rules.gd` (`hold_fist`, điểm phóng),
`docs/design/avatar-layering-and-animation.md`, `docs/design/body-size-chuan.md`.

Chỉ dùng ảnh của dự án. Không đưa ảnh Gunny hay `tham-chieu/` vào ImageGen.

## 2. Skeleton avatar

Đo trực tiếp trên ba ảnh NV0d (canvas 1200 × 1800).

- **Khớp:** đỉnh sọ, cằm, cổ, hai vai, khuỷu, cổ tay, đầu ngón, hông, đáy quần, gối, cổ chân, đế. Tọa độ px, mỗi giới.
- **Độ dài xương:** vai–khuỷu, khuỷu–cổ tay, hông–gối, gối–cổ chân. Đây là độ dài phải giữ khi Áo tạo dáng.
- **Neo đầu** cho Nón, Kính, Tóc, Mặt, Mắt: đỉnh sọ, chân tóc giữa trán, tâm hai tròng, sống mũi, miệng, đỉnh và dái tai,
  mép trên mày.
- **Thứ tự lớp chính diện**, đủ các ô, kể cả Cánh, Set, mũ che mặt.
- **Vùng vẽ tối đa** (hộp px) cho Nón, Kính, Tóc, Cánh, Áo, và **vùng đầu cấm** cho tay và đạo cụ của Áo.
- So với A1: bảng lệch từng mốc. Đề xuất A1 sửa thành gì.

## 3. Skeleton trận

Đo trên concept dáng trận đã duyệt, rồi đối chiếu rig đang chạy trong game.

- **Xương và độ dài** của thân trận, tính theo H (sọ tới cằm). Tỉ lệ đầu : thân của trận.
- **Dáng trận hiện có** (quỳ chờ, bò A, bò B, nằm cầm, thân cầm súng): mỗi dáng là bộ góc xoay các khớp. Dáng nào concept
  chưa có thì đề xuất.
- **Lớp của trận theo luật đơn giản**: thân và Áo (hình bóng, màu), tóc trước và sau, nón trước và sau, mặt chung (thường,
  chớp, khóc, buồn), mắt nhuộm, vũ khí, cánh. Món nào bỏ ở trận (đạo cụ dính Áo, Mặt, Kính nếu quá nhỏ): ghi rõ.
- Đo cỡ thật ở 960 × 540 và 640 × 360 (nhân vật cao bao nhiêu px; mũ, kính, mắt còn đọc được không).
- Đối chiếu với rig hiện tại: `FIGHTER_SIZE`, mốc cổ, nắm tay cầm súng `hold_fist`, điểm phóng, hitbox. Chỗ nào phải đổi,
  chỗ nào giữ.
- Hoạt cảnh (dùng đạo cụ, bắn, ngồi, nằm, trúng đòn, thắng): skeleton này đủ khung chưa, cần thêm khung nào.

## 4. Kế hoạch áp vào game

Viết các bước để sau khi duyệt, Claude hoặc Codex làm theo một lượt, không phải hỏi lại:

- Tệp nào đổi: `avatar_rig.gd`, `catalog.json` (gộp `shirt`, `pants`, `boots` vào Áo; neo chính diện; cờ ẩn ô của mũ che
  mặt; Set), `layers.json`, `arena.gd`, ảnh trong `art/equipment/`.
- Thứ tự làm, cái gì làm trước để game không gãy giữa chừng.
- Test phải chạy: `avatar_layers`, `art_density`, `art_import`, `ui_smoke`, và ảnh chụp ở các màn đang dùng (thẻ Nhân
  vật, Túi, ghế Phòng, trận).
- Rủi ro và cách lùi.

## 5. Nộp

| Tệp | Nội dung |
| --- | --- |
| `out/sk1/PHAN-TICH.md` | Toàn bộ phân tích mục 2–4, bằng bảng |
| `out/sk1/skeleton-avatar.json` | Khớp, độ dài xương, neo đầu, thứ tự lớp, vùng vẽ, mỗi giới |
| `out/sk1/skeleton-tran.json` | Xương, độ dài, góc từng dáng trận |
| `out/sk1/chong-avatar-{nam,nu}.png` | Xương và neo vẽ đè lên ảnh NV0d (vẽ bằng script, không để AI vẽ số) |
| `out/sk1/chong-tran-{nam,nu}.png` | Xương vẽ đè lên concept dáng trận |
| `out/sk1/vung-ve-avatar.png` | Các hộp vùng vẽ và vùng đầu cấm trên NV0d |
| `out/sk1/co-that-tran.png` | Nhân vật ở cỡ chơi 960 × 540 và 640 × 360 |
| `out/sk1/PROMPTS.md` | Script, thao tác đã dùng |

## 6. Điểm dừng

Trình rồi **dừng**. Người dùng duyệt skeleton avatar, skeleton trận và kế hoạch mục 4. Sau đó mới vẽ món (NV1) trên
skeleton đã duyệt và áp vào game.
