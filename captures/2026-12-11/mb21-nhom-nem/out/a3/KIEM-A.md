# Kiểm MB-21 · Cổng A3

```text
captures/2026-12-11/mb21-nhom-nem/out/a3/than/pilot-nua.png: OK
captures/2026-12-11/mb21-nhom-nem/out/a3/than/pilot-nhom.png: OK
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_ngam_nua-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_ngam_nua-xa.png: OK
  INFO covers nắm: 100%
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_ngam_nua-ngon.png: OK
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_lay_da_1_nhom-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_lay_da_1_nhom-xa.png: OK
  INFO covers nắm: 100%
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_lay_da_1_nhom-ngon.png: OK
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_lay_da_2_nhom-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_lay_da_2_nhom-xa.png: OK
  INFO covers nắm: 100%
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_lay_da_2_nhom-ngon.png: OK
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_nha_nhom-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_nha_nhom-xa.png: OK
  INFO covers nắm: 100%
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_theo_da_nhom-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
captures/2026-12-11/mb21-nhom-nem/out/a3/khung/nem_theo_da_nhom-xa.png: OK
  INFO covers nắm: 100%
```

| Kiểm | Nửa | Nhổm |
| --- | --- | --- |
| Góc gối → gốc cổ | 49.58° | 90.00° |
| Gốc đầu nâng | 1.32 | 10.07 |
| Gốc đầu tiến | -0.75 | -14.07 |
| Pixel chân sai khác | 0.00% | 0.00% |
| Y thấp nhất của thân | 0.28 | 0.25 |
| Y thấp nhất của lu lưng | -2.81 | -1.59 |

Mốc nhả (13.25, -24.25); cách nắm 1.97 đơn vị. Thân nằm có y đáy 0.21; lu lưng ở dáng nằm có y đáy -2.71.

Mốc gối ảnh thân nằm (119, 168.7) px → (-10.07, -0.26); mũi ủng (12, 168.7) px → (-19.92, -0.26). Gối đặt ở cạnh trước dải cổ ủng; thân mới nối vào đường bao quần tại đây.

Đỉnh mũ ở cỡ 960 cao thêm **10 px** (alpha ≥ 128, mặt sàn ngang).

| Dáng | Giao thân–đầu quanh gốc cổ (px ×4) | Lu lưng chồng lên đầu (px ×4) |
| --- | ---: | ---: |
| nam | 127 | 1472 |
| nua | 843 | 1138 |
| nhom | 548 | 153 |

`nem_lay_da_1_nhom`: giao vùng mắt ở ×4, gạch 0 px / lu Pow 0 px.

`nem_lay_da_2_nhom`: giao vùng mắt ở ×4, gạch 0 px / lu Pow 0 px.

Trục đùi 87.04°, trục thân 92.11°, lệch 5.06°.

Mép mặt trong dải cao độ nhả ±1 ở x=5.96. Mốc cách mép 7.29 đơn vị.

| Khung | Nắm rộng tại 640×360 | Gạch chạm nắm | Lu Pow chạm nắm |
| --- | ---: | ---: | ---: |
| `nem_ngam_nua` | 6 px | 22 px | 33 px |
| `nem_lay_da_1_nhom` | 6 px | 22 px | 33 px |
| `nem_lay_da_2_nhom` | 6 px | 21 px | 32 px |
| `nem_nha_nhom` | 7 px | — px | — px |
| `nem_theo_da_nhom` | 7 px | — px | — px |

Tiếp xúc là số pixel alpha chung tại tay cầm, lấy giá trị nhỏ nhất sau khi lật cả hai hướng. Khung nhả và theo đà dùng nắm rỗng.

Bước dời nắm lớn nhất trong cùng thân **3.78 đơn vị** (giới hạn 4).

Rà ảnh ×4 ở hai hướng: nét thân liền qua gối và hông, tay áo nối vào vai, cằm phủ thân. Lu quỳ dựng sau lưng, mép dưới cao hơn sàn và phần trước của cẳng chân vẫn lộ. Các pixel giao ở cột lu lưng nằm sau đầu theo thứ tự lớp, nên lu không che mặt hay mũ. Vải, nút và nếp gối nhìn rõ ở ảnh ×4. Ở bóng 640, thân quỳ thẳng và đuôi ủng còn đọc được.

Thân nửa có biên độ nhỏ vì gốc cổ phải vừa lùi, vừa nâng, đồng thời giữ góc dưới 50° từ gối cố định. Hai hàng tờ nhịp giữ thứ tự và thời lượng V2. Dấu cam là MB-19, tím là V2 và xanh là V3.

[Đối chiếu hai hướng](01-ghep.png) · [Bóng đen ở cỡ 640](kiem/03-bong-640.png) · [Tờ nhịp](02-nhip-lu-gach.png) · [GIF 50 fps](02-nhip-lu-gach.gif).
