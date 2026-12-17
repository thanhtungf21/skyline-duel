# Brief NV0d: Set gốc chính diện avatar trên skeleton A1 (SD-11 · MB-22)

Người dùng (2026-12-17) duyệt cả hai bản phác NV0c (`out/nv0c/phac-chinh-dien-{nam,nu}.png`) và giao Claude chuẩn hóa
chiều cao. Claude dựng **skeleton avatar A1** từ hai bản đó: nam và nữ chung mốc dọc của bản nam (đế 1,72H), nữ chỉ
khác bề ngang. A1 là thân dưới lớp đồ mỏng.

Vòng này vẽ **chính diện avatar mặc bộ đồ nền** (ngoại hình khi không trang bị) trên A1. **Chỉ chính diện avatar**:
không đầu ngang, không dáng trận (thân trận xử lý sau), không chân dung, không biểu cảm.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. Không xóa hay ghi đè tệp trong
`out/nv0/`, `out/nv0b/`, `out/nv0b-v2/`, `out/nv0c/`, `nv0b/`, `nv0c/`. Kết quả ghi vào
**`captures/2026-12-17/chibi-v2/out/nv0d/`**.

**Chỉ có cổng A.** Trình xong thì **dừng chờ duyệt**.

## 1. Đọc trước

| Tệp | Dùng làm |
| --- | --- |
| `nv0c/khung/khung-avatar-A1-{nam,nu}.png` | **Khung vẽ**: ma-nơ-canh A1, đặt đè 1:1 lên canvas |
| `nv0c/khung/khung-avatar-A1-{nam,nu}-guide.png` | Mốc dọc có tên |
| `nv0c/khung/khung-avatar-A1-{nam,nu}-chong-phac.png` | A1 đặt trên bản phác đã duyệt: thấy thân nằm trong đồ ra sao |
| `nv0c/khung/so-do-A1.json` | Số đo và tọa độ khớp (px) |
| `nv0c/dung-khung-avatar.py` | Script dựng A1 (đọc phần docstring) |
| `out/nv0c/phac-chinh-dien-{nam,nu}.png` | **Mốc mặt, tóc, nét, tô, tư thế, bàn tay**. Mặt và tóc lấy từ đây |
| `out/nv0b/set-goc.png` | Bảng màu đồ nền đã chốt (giữ hex) |

Chỉ dùng ảnh của dự án làm nguồn. Không đưa ảnh Gunny hay ảnh trong `tham-chieu/` vào ImageGen.

## 2. Vẽ gì

| Tệp | Nội dung |
| --- | --- |
| `chinh-dien-nam-ao-phong.png` | Nam: áo phông + quần short |
| `chinh-dien-nam-ba-lo.png` | Nam: áo ba lỗ + quần short. Trùng khít bản áo phông ở mọi chỗ trừ áo |
| `chinh-dien-nu.png` | Nữ: áo phông + váy ngắn có quần trong |

Bộ đồ nền: đơn giản, sạch, ít chi tiết để trang bị nổi bật khi mặc lên. Kín đáo, nhân vật là thiếu niên.

| | Nam | Nữ |
| --- | --- | --- |
| Áo | (a) áo phông cổ tròn tay ngắn, (b) áo ba lỗ. Kem trắng, viền cổ và gấu tay (hoặc viền nách) mòng két, huy hiệu cánh vàng nhỏ trên ngực trái | Áo phông cổ tròn tay ngắn, kem trắng, viền cổ và gấu tay san hô, huy hiệu cánh vàng nhỏ |
| Dưới | Quần short ngang trên gối, xanh mòng két đậm, đai lưng nâu khóa vàng nhỏ | Váy ngắn xếp ly ngang giữa đùi, xanh mòng két, có quần short bó bên trong cùng màu |
| Chân | Giày thể thao trơn, đế kem, thân mòng két | Như nam, dây giày san hô |
| Tóc | Tóc ngắn nâu hạt dẻ, kiểu tóc như phần lộ dưới mũ trong bản phác nam, vẽ trọn (không mũ) | Tóc dài nâu hạt dẻ, gợn sóng như bản phác nữ, vẽ trọn (không mũ) |
| Mặt | Như bản phác nam: mắt hổ phách, cười nhẹ | Như bản phác nữ: mắt mòng két, mi, cười nhẹ |

Không mũ, không kính, không vạt tai lông: đầu để trần cho thấy tóc. Tai lộ hoặc bị tóc che theo kiểu tóc.

## 3. Số đo phải giữ (A1)

Canvas **1200 × 1800**, nền trong suốt, tâm x 600, **H = 500 px**. Mốc dọc chung cho nam và nữ:

| Mốc | y (px) | Theo H từ cằm |
| --- | ---: | ---: |
| Đỉnh sọ (dưới tóc) | 200 | −1,00 |
| Đường mắt | 550 | −0,30 |
| Cằm | 700 | 0 |
| Đáy cổ | 750 | 0,10 |
| Mỏm vai | 795 | 0,19 |
| Khuỷu | 965 | 0,53 |
| Eo | 1010 | 0,62 |
| Cổ tay | 1115 | 0,83 |
| Đáy quần | 1140 | 0,88 |
| Đầu ngón tay | 1230 | 1,06 |
| Gối | 1295 | 1,19 |
| Cổ chân | 1450 | 1,50 |
| Đế giày | 1560 | 1,72 |

Bản nữ phác cao hơn (đế 1,82H). **Vẽ nữ theo đế 1560** như nam: rút ở đùi và cẳng chân, giữ đầu, thân, tay.

Bề ngang và tọa độ khớp lấy trong `so-do-A1.json` (`khop_px`). Nữ hẹp vai, hẹp eo, hông bằng nam.

**Dáng:**

- Tư thế như bản phác: đứng thẳng, chân hơi tách, mũi giày hơi chếch ra, tay buông hơi xòe, khuỷu hơi cong, bàn tay thả
  lỏng có ngón cái, lòng tay hướng vào đùi.
- Vai: dốc mềm liền từ cổ xuống đầu vai tròn. Không vai vuông, không nhún. Đây là chỗ người dùng xem đầu tiên.
- Đồ ôm theo thân A1: áo phông dày vải vừa phải, không phồng như bomber. Tay áo phông ôm theo dốc vai, gấu tay giữa
  cánh tay trên. Đồ không làm khớp lệch khỏi A1.
- Áo, quần, váy, tóc được phép ra ngoài ma-nơ-canh theo độ dày vải và tóc, nhưng tay, chân, cổ, đầu da thịt phải nằm
  trên ma-nơ-canh.

Lệch mốc cho phép sau khi căn: **≤ 0,03H (15 px)**. Căn bằng co giãn đều và tịnh tiến, không kéo méo.

**Phong cách:** như bản phác NV0c: nét nâu sẫm theo vật liệu, tô cel hai đến ba tông, viền ngoài đậm hơn nét trong.
Bản vẽ sạch nét, sẵn để rà.

## 4. Ghi chú bắt buộc

- `out/nv0d/GHI-CHU-CONG-A.md`: bảng mốc đo trên từng ảnh so với A1 (lệch px), bề ngang vai, eo, hông; cặp nam
  áo phông và ba lỗ trùng khít (lệch ≤ 4 px ngoài vùng áo); hex dùng; chỗ phải tự quyết.
- `out/nv0d/PROMPTS.md`: prompt đầy đủ từng ảnh.

## 5. Điểm dừng

Trình 3 ảnh và 2 tệp ghi chú, rồi **dừng**. Không vẽ tiếp đầu ngang, dáng trận, biểu cảm, trang phục khác. Sau khi
người dùng duyệt, Claude ghép thử lên các màn đang dùng (thẻ Nhân vật, Túi, ghế Phòng) làm cổng B trong `captures/`.
