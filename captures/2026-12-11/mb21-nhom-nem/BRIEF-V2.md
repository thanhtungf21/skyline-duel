# Brief V2: MB-21 · Nhổm từ đầu gối 60°, đầu nâng 6–7 · Lu Gạch · Phi công · Cầu Vồng

Sửa lại [BRIEF.md](BRIEF.md) (V1). Mọi mục không nhắc ở đây giữ như V1: phạm vi, nhịp, hai cổng, Cảnh thử
chuẩn, quy tắc không được làm. Bản V1 giữ nguyên ở `out/a/` và `out/b/` để so. **Không sửa, không xóa.**
Bản mới ghi vào `out/a2/` và `out/b2/`.

## Vì sao làm lại

Người dùng xem bản V1 (`out/a/01-ghep.png`, `out/a/02-nhip-lu-gach.png`):

| Bản V1 | Vấn đề |
| --- | --- |
| Xoay quanh hông, trục ngực 45° | Thân nhấc lên nằm khuất sau đầu. Ở cỡ 960, ba khung ngắm, lấy đà và nhả gần giống khi nằm |
| Gốc đầu nâng 3,77 (nửa 2,07) | Dưới mức 4–8 của V1, đầu gần như đứng yên nên không thấy nhổm |

Người dùng chốt:

- **Dựng người từ mốc đầu gối, không phải hông.** Cẳng chân và bàn chân giữ nằm trên sàn. Đùi, hông, bụng,
  ngực đi lên cùng nhau.
- **Đỉnh 60°.**
- **Gốc đầu nâng 6–7 đơn vị** so với khi nằm.

## Tham chiếu dáng

Xem dáng quỳ chống gối của nam và nữ trong DDTank 4.1, dòng game cùng họ Gunny (người dùng gọi là hoạt ảnh Gunny):

- `tham-chieu/sd-11/06-ddtank41-nam-nu-phong-to.png`: hàng trên là dáng dựng, hàng dưới là dáng nằm, nam và nữ.
- `tham-chieu/sd-11/04-ddtank41-nhan-vat-nam-sprite.png`, `05-ddtank41-nhan-vat-nu-sprite.png`: đủ dải khung.

Những gì học từ tham chiếu:

1. Cẳng chân và mũi chân nằm sát sàn. Gối là điểm tựa, đùi đi lên từ gối.
2. Đầu ngồi thẳng trên vai, cằm sát ngực. Đầu lên cao rõ, không trượt ra sau.
3. Hai nắm tay đưa ra trước mặt, dưới cằm.

Chỉ học dáng và điểm tựa. **Không chép nét, màu, mặt hay trang phục.** Tham chiếu dựng đứng gần 90°. Bản này
chỉ lên 60°, để đầu không đụng thanh HP và dáng vẫn đọc là nằm nhổm.

## Thông số mới (thay hàng "Góc nhổm" của V1)

| Mục | V1 | V2 |
| --- | --- | --- |
| Điểm xoay | Hông (−8,75; −4,13) | **Đầu gối.** Đo trên `hand/pilot/torso.png` rồi ghi số. Gối chạm sàn (y từ −0,5 đến +0,5) |
| Góc đo | Trục ngực | **Đường gối → gốc cổ**, so với phương ngang |
| Thân nhổm | 45° | **60° ± 3°** |
| Thân nửa | 20–25° (đo 22,6°) | **30° ± 3°** |
| Gốc đầu nâng so với nằm | nửa 2,07, nhổm 3,77 | **nửa 3–4, nhổm 6–7** |
| Gốc đầu tiến/lùi | ≤ 2 về sau | Không lùi quá 2. Được tiến tối đa 4 |
| Phần giữ nguyên như thân nằm | Chân sau hông | **Cẳng chân, bàn chân phía sau gối.** Lệch ≤ 2% điểm ảnh |
| Mốc ném nhổm | (25,25; −13,0), khung y từ −22 đến −12 | Đo lại. **x ≥ 18, y từ −26 đến −14**, trước mặt, dưới cằm hoặc ngang miệng |

Đùi là phần mới phải vẽ. Đùi nối liền gối và hông, không có đường gãy ở gối. Nếu không thể đạt cả 60° lẫn
gốc đầu 6–7 thì giữ **gốc đầu 6–7** và ghi rõ góc đạt được vào `KIEM-A.md`. Không tự hạ mức nâng đầu.

## Thanh HP và khung chọn

Đầu lên cao hơn V1 nên phải kiểm khoảng hở:

- Đo khoảng hở giữa đỉnh mũ ở thân nhổm và đáy thanh HP, ở cả hai dốc chỗ đứng Cầu Vồng.
- **Nếu chạm thanh HP: không hạ đầu.** Ghi mức cần nâng thanh HP (đơn vị và px game) vào
  `GHI-CHU-INGAME.md`, mục việc khi tích hợp. Thanh HP là phần của `ui/`/`battle/`, chỉ đổi lúc tích hợp.

## Lu đeo lưng

Lưng dựng 60° nên lu xoay theo lưng:

- Đề xuất mốc lưng mới và góc lu cho hai thân trong `de-xuat-fit.json`.
- Lu không cắm sàn (y ≤ +0,5), không chồng lên mặt hay mũ. Ở cỡ 960 vẫn thấy lu.

## Cổng A2 (`out/a2/`)

Làm đủ các mục 1–8 của Cổng A ở V1, thay số theo bảng trên:

1. Ma-nơ-canh dẫn `nua` và `nhom`, xoay quanh gối.
2. Vẽ lại hai thân không tay, theo khóa phong cách như V1. Đùi vẽ mới, không xoay ảnh cũ.
3. Vẽ lại 13 lớp tay. Tay áo bắt từ vai mới. Nắm ở `nem_nha_nhom` nằm trước mặt.
4. `de-xuat-fit.json`, `nhip.json` (nhịp giữ như V1).
5. `fit_check` cho 15 ảnh. Lưu ảnh preview vào `out/a2/kiem/`.
6. `01-ghep.png` thêm **một cột V1 nhổm 45°** cạnh V2 nhổm 60° để so. Cỡ ×4 và 960, hai hướng.
7. `02-nhip-lu-gach.png` và `.gif`: hàng Thường và Pow.
8. `KIEM-A.md`: bảng `fit_check` và từng tiêu chí A2.

**Tiêu chí A2** (thay các dòng tương ứng của Tiêu chí A V1; các dòng khác giữ nguyên):

- Góc gối → gốc cổ: nhổm 60° ± 3°, nửa 30° ± 3°.
- Gốc đầu nâng: nhổm 6–7, nửa 3–4. Không lùi quá 2.
- Cẳng chân sau gối lệch ≤ 2% so với thân nằm. Gối và mũi chân chạm sàn.
- Không có đường nối ở gối, hông, vai và cổ. Cằm che kín gốc cổ ở cả ba thân.
- Lu lưng và thân không cắm sàn. Lu không chồng lên mặt.
- Mốc ném nhổm: x ≥ 18, y từ −26 đến −14. Nắm ở `nem_nha_nhom` cách mốc ≤ 2.
- **Đọc được ở cỡ 960:** ở thân nhổm, đỉnh mũ cao hơn khi nằm ≥ 6 px game. Ghi số đo.

Đạt thì sang B2, không chờ duyệt. Chưa đạt thì sửa trong A2.

## Cổng B2 (`out/b2/`)

Làm như Cổng B của V1, mục 9–12, với sprite và số mới:

- `out/b2/sprite/`, `out/b2/nhom.json`.
- Cập nhật `tools/captures/sd11_mb21_nhom_nem.gd` để đọc từ `out/b2/`, giữ bản sao trong `out/b2/`.
  Đường ra ảnh chụp: `out/b2/`.
- `out/b2/do-ingame.py`: đủ 7 mục của Cảnh thử chuẩn. Thêm 2 mục:
  - khoảng hở mũ với thanh HP;
  - mức đổi điểm chạm so với V1 (25,25; −13,0) và MB-19 (21,4; −8,6) ở góc 20°, 45°, 70°.
- `out/b2/GHI-CHU-INGAME.md`:
  - lệnh chạy cho Claude;
  - danh sách việc khi tích hợp. Thêm mục nâng thanh HP nếu có;
  - dòng "Chờ người dùng duyệt".

**Dừng sau B2.** Không chạy Godot hay xvfb. Claude chụp, đo và trình người dùng.

## Không được

Giữ như V1:

- Không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`.
- Không commit, đổi nhánh hay stash.
- Không sửa, không xóa `out/a/` và `out/b/`.
