# Brief V3: MB-21 · Quỳ thẳng 90° như DDTank · Lu Gạch · Phi công · Cầu Vồng

Sửa tiếp [BRIEF-V2.md](BRIEF-V2.md), V2 sửa từ [BRIEF.md](BRIEF.md). Những gì V3 không nhắc tới giữ theo V2,
rồi theo V1: phạm vi, Cảnh thử chuẩn và các điều không được làm.

- Bản V1 (`out/a`, `out/b`) và V2 (`out/a2`, `out/b2`) giữ nguyên để so. **Không sửa, không xóa.**
- Bản mới ghi vào `out/a3/` và `out/b3/`.

## Vì sao làm lại

V2 dựng người từ gối lên 59,8°, đầu nâng 6,5 đơn vị. B2 đạt mốc ném, đường bay và đối xứng. Ảnh chụp ở
`out/b2/gif/`, số đo trong mục "Kết quả chụp của Claude" của `out/b2/GHI-CHU-INGAME.md`.

Người dùng so với tham chiếu và chốt **quỳ thẳng 90° như DDTank 4.1**: dáng này đọc rõ hơn 60°.

## Tham chiếu dáng

- `tham-chieu/sd-11/06-ddtank41-nam-nu-phong-to.png`, hàng trên: dáng quỳ của nam và nữ.
- `tham-chieu/sd-11/04-ddtank41-nhan-vat-nam-sprite.png`, `05-ddtank41-nhan-vat-nu-sprite.png`.

Học theo tham chiếu:

1. Cẳng chân và mu bàn chân nằm sát sàn, duỗi ra sau gối. Gối là điểm tì.
2. Đùi và thân dựng gần thẳng đứng trên gối. Hông chỉ gập nhẹ.
3. Đầu ngồi thẳng trên vai, ngay trên gối. Cằm sát ngực.
4. Hai nắm tay đưa ra trước ngực, dưới cằm.

Chỉ học dáng và điểm tì. **Không chép nét, màu, mặt hay trang phục.**

## Thông số V3

| Mục | V2 (đã đo) | V3 |
| --- | --- | --- |
| Điểm xoay | Gối (−10,07; −0,26) | Giữ gối này. Gối và mũi ủng chạm sàn (y từ −0,5 đến +0,5) |
| Góc gối → gốc cổ | 59,8° | **90° ± 3°**: gốc cổ thẳng trên gối |
| Hông | Liền một cung với đùi | Đùi gần thẳng đứng. Thân và đùi lệch nhau ≤ 15° |
| Thân quỳ, gốc đầu so với khi nằm | Nâng 6,5, tiến 2 | **Nâng ≥ 9.** Lùi theo hình học, khoảng 14. Được lùi tối đa 16 |
| Thân nửa (khung ngắm, thu 1) | 50,6° | **45° ± 5°**. Ghi độ nâng và độ dời đầu đo được |
| Cẳng chân, bàn chân sau gối | Lệch 0% | Lệch ≤ 2% điểm ảnh so với thân nằm |
| Đầu | Lớp Phi công nam, nghiêng ≤ 6° | Giữ nguyên. Đầu thẳng, không ngửa ra sau |
| Mốc ném | (23,5; −16,65) | **Đo lại.** Mốc phải ở trước mặt, khoảng ngang cằm đến miệng, và cách mép mặt ≥ 2 đơn vị theo hướng ném. Cách nắm ở `nem_nha_nhom` ≤ 2 |

Ước lượng theo thân V2 (đoạn gối → gốc cổ dài khoảng 24 đơn vị):

- ở 90°, gốc cổ ở khoảng (−10; −24);
- đầu nâng khoảng 9,8 và lùi khoảng 14 so với khi nằm.

Đây chỉ là số để định hướng. Đo trên ảnh vẽ thật rồi ghi vào `KIEM-A.md`. Nếu vẽ dáng quỳ đẹp mà đầu lên
quá 12 thì ghi số đo, không tự ép đầu xuống.

## Chuyển dáng

Từ nằm sang quỳ, đầu đi một quãng khoảng 17 đơn vị, chỉ trong khung ngắm và khung lấy đà. Không thể giữ mức
≤ 4 đơn vị mỗi khung như V1.

- **Bỏ giới hạn 4 đơn vị ở hai lần đổi thân** (nằm → nửa và nửa → quỳ). DDTank cũng đổi dáng ngay.
- Trong cùng một thân, giữ mức ≤ 4 như cũ.
- Khung nửa phải nằm **giữa** hai dáng: đầu đã lên và đã lùi một phần. Không nhảy thẳng từ nằm sang quỳ.
- Thời lượng giữ như V2. Không thêm khung.
- `do-ingame.py` báo riêng bước dời ở mỗi lần đổi thân. Hai lần này không tính là trượt.

## Lu đeo lưng

Lưng dựng thẳng nên lu đeo gần thẳng đứng sau lưng, trên bắp chân:

- Đề xuất mốc lưng và góc lu cho thân nửa và thân quỳ.
- Lu không cắm sàn, không chồng lên mặt và mũ. Lu không che hết cẳng chân, để vẫn thấy dáng quỳ.

## Thanh HP, huy hiệu, khung chọn

Mũ sẽ cao hơn V2 khoảng 3 đơn vị. V2 đã chồng thanh HP 2 đơn vị, nên V3 dự kiến chồng khoảng 5.

- **Không hạ đầu.** `do-ingame.py` đo ở cả hai ghế:
  - khoảng hở với thanh HP;
  - khoảng hở với huy hiệu P1/P2;
  - mức cần nâng thanh HP và huy hiệu, tính bằng đơn vị và px ở 960 và 640.
- Mục 6 (độ đọc) của V2 trượt vì khung chọn `ACTOR_RECT`, kể cả ở dáng nằm cũ. Ở V3, so khung bao mỗi
  thân với khung của dáng nằm thật. Ghi mức cần nới `ACTOR_RECT` để làm khi tích hợp.
- Các con số trên ghi vào danh sách việc khi tích hợp trong `GHI-CHU-INGAME.md`.

## Cổng A3 (`out/a3/`)

Làm các mục 1–8 của Cổng A (V1) với số mới:

1. Ma-nơ-canh dẫn cho thân `nua` (45°) và `nhom` (quỳ 90°), xoay quanh gối. Pillow chỉ dùng để dựng ảnh dẫn.
2. **Vẽ lại hai thân không tay** theo khóa phong cách: viền nâu đậm, vải ba sắc, giữ nút áo. Vẽ mới đùi
   dựng đứng và nếp ở gối. Không xoay ảnh V2. Kèm mặt nạ vải.
3. **Vẽ lại 13 lớp tay.** Tay áo bắt từ vai mới. Ở thân quỳ, tay đưa ra trước ngực.
   - Ở hai khung lấy đà: vật cầm không che mắt.
   - Ở `nem_nha_nhom`: nắm ở trước mặt.
4. `de-xuat-fit.json`, `nhip.json`. Tên khung, tên thân và nhịp giữ như V2, để script chụp dùng lại được.
5. `fit_check` cho 15 ảnh. Lưu ảnh preview vào `out/a3/kiem/`.
6. `01-ghep.png`: 5 cột:
   - Nằm;
   - V3 nửa;
   - V2 nhổm 60°;
   - V3 quỳ 90°;
   - tham chiếu DDTank (cắt từ ảnh 06, cùng chiều cao đầu, chỉ để so dáng).
   
   Cỡ ×4 và 960, hai hướng.
7. `02-nhip-lu-gach.png` và `.gif`: hàng Thường và hàng Pow.
8. `KIEM-A.md`: chép bảng `fit_check`, rồi ghi kết quả từng tiêu chí A3.

**Tiêu chí A3.** Thay các dòng tương ứng của V1 và V2. Các dòng không nhắc giữ nguyên.

- Góc gối → gốc cổ: quỳ 90° ± 3°, nửa 45° ± 5°.
- Gốc đầu khi quỳ nâng ≥ 9 và lùi ≤ 16.
- Cẳng chân sau gối lệch ≤ 2%. Gối và mũi ủng chạm sàn.
- Không có đường nối ở gối, hông, vai và cổ. Cằm che kín gốc cổ ở cả ba thân.
- Lu lưng và thân không cắm sàn. Lu không chồng lên mặt.
- Mốc ném ở trước mặt, theo bảng thông số. Nắm ở `nem_nha_nhom` cách mốc ≤ 2.
- Ở cỡ 960, đỉnh mũ của thân quỳ cao hơn khi nằm ≥ 9 px game.
- Nhìn bóng đen ở cỡ 640, thấy rõ dáng quỳ: thân dựng đứng, cẳng chân nằm.

Đạt thì sang B3, không chờ duyệt. Chưa đạt thì sửa trong A3.

## Cổng B3 (`out/b3/`)

Làm như Cổng B (V1), các mục 9–12:

- `out/b3/sprite/`, `out/b3/nhom.json`.
- Sửa `tools/captures/sd11_mb21_nhom_nem.gd` để đọc ảnh và ghi kết quả ở `out/b3/`. Để bản sao trong `out/b3/`.
  - **Giữ cách sửa của Claude ở V2**: gán qua biến cục bộ `live_bodies`/`live_frames`. GDScript không cho gán
    thẳng `HAND.DATA.data.bodies[...]`, vì đó là chuỗi `const`.
  - Được chạy lệnh kiểm cú pháp, không cần màn hình:
    `godot --headless --path . --check-only --script res://tools/captures/sd11_mb21_nhom_nem.gd`.
- `out/b3/do-ingame.py`: đủ 9 mục của V2, kèm các thay đổi đã nêu ở mục Chuyển dáng và mục Thanh HP:
  - bước dời ở lần đổi thân báo riêng;
  - khoảng hở với huy hiệu;
  - mức nới `ACTOR_RECT`.
  
  Điểm chạm so với ba mốc: V2 (23,5; −16,65), V1 (25,25; −13,0) và MB-19 (21,4; −8,6). So ở góc 20°, 45°,
  70°. Ở góc 70°, kiểm kỹ đạn không cắt mặt và mũ.
- `out/b3/GHI-CHU-INGAME.md`:
  - lệnh chạy cho Claude;
  - danh sách việc khi tích hợp: nâng thanh HP và huy hiệu, nới `ACTOR_RECT`, `hand_layer.json`,
    `hold.hand.launch_point`, test cần đổi số;
  - dòng "Chờ người dùng duyệt".

**Dừng sau B3.** Chỉ được chạy `--check-only`. Không chụp, không chạy xvfb. Claude chụp, đo và trình người dùng.

## Không được

- Không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`.
- Không commit, không đổi nhánh, không stash.
- Không sửa, không xóa `out/a`, `out/b`, `out/a2`, `out/b2`.
