# Kiểm MB-21 · Cổng A2

```text
captures/2026-12-11/mb21-nhom-nem/out/a2/than/pilot-nua.png: OK
captures/2026-12-11/mb21-nhom-nem/out/a2/than/pilot-nhom.png: OK
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_ngam_nua-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_ngam_nua-xa.png: OK
  INFO covers nắm: 100%
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_ngam_nua-ngon.png: OK
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_lay_da_1_nhom-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_lay_da_1_nhom-xa.png: OK
  INFO covers nắm: 100%
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_lay_da_1_nhom-ngon.png: OK
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_lay_da_2_nhom-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_lay_da_2_nhom-xa.png: OK
  INFO covers nắm: 100%
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_lay_da_2_nhom-ngon.png: OK
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_nha_nhom-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_nha_nhom-xa.png: OK
  INFO covers nắm: 100%
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_theo_da_nhom-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
captures/2026-12-11/mb21-nhom-nem/out/a2/khung/nem_theo_da_nhom-xa.png: OK
  INFO covers nắm: 100%
```

| Kiểm | Nửa | Nhổm |
| --- | --- | --- |
| Góc gối → gốc cổ | 50.62° | 59.80° |
| Gốc đầu nâng | 3.25 | 6.50 |
| Gốc đầu tiến | 0.35 | -1.96 |
| Pixel chân sai khác | 0.00% | 0.00% |
| Y thấp nhất của thân | 0.30 | 0.28 |
| Y thấp nhất của lu lưng | -4.53 | -7.73 |

Mốc nhả (23.5, -16.65); cách nắm 1.69 đơn vị. Thân nằm có y đáy 0.21; lu lưng ở dáng nằm có y đáy -2.71.

Mốc gối ảnh thân nằm (119, 168.7) px → (-10.07, -0.26); mũi ủng (12, 168.7) px → (-19.92, -0.26). Gối đặt ở cạnh trước dải cổ ủng; thân mới nối vào đường bao quần tại đây.

**Ngoại lệ góc nửa.** Góc đo 50.62° giữ độ nâng 3,25. Với gối cố định và cổ tiến tối đa 4 (x tối đa 8), kể cả mức nâng thấp nhất 3, góc nhỏ nhất là 43.78°. Muốn đạt 33° với cổ đã nâng 3, cần x ≥ 16.60. Giữ điểm tì, độ nâng và độ dời ngang theo ưu tiên của brief.

Đỉnh mũ ở cỡ 960 cao thêm **7 px** (alpha ≥ 128, mặt sàn ngang).

| Khung | Nắm rộng tại 640×360 | Gạch chạm nắm | Lu Pow chạm nắm |
| --- | ---: | ---: | ---: |
| `nem_ngam_nua` | 7 px | 21 px | 33 px |
| `nem_lay_da_1_nhom` | 6 px | 20 px | 34 px |
| `nem_lay_da_2_nhom` | 7 px | 23 px | 35 px |
| `nem_nha_nhom` | 6 px | — px | — px |
| `nem_theo_da_nhom` | 7 px | — px | — px |

Tiếp xúc là số pixel alpha chung tại tay cầm, lấy giá trị nhỏ nhất sau khi lật cả hai hướng. Khung nhả và theo đà dùng nắm rỗng.

Rà tờ ghép ×4 ở hai hướng: viền ngoài chạy liền qua gối và hông, tay áo lên từ vai, cằm phủ cổ ở cả ba thân. Lu đọc được ở cỡ 960 và nằm sau đầu, mặt thoáng cả hai khung lấy đà Thường/Pow. Đường chấm cam là mốc MB-19, dấu xanh là mốc V2.
