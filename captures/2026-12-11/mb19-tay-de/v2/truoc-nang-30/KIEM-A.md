# MB-19 v2 · Kiểm cổng A

Các phép đo tự động đạt.

- Kiểm đúng 30 lớp từ `kinds` của `hand.json`. Đối chiếu vùng nắm và tay áo đến ngưỡng 98% bằng mặt nạ; mảng mép nắm dùng kiểm vị trí của kind `ngon`.
- Nắm gần ở 640×360: `chong_cam` 6 px, `ban_rut` 6 px, `ban_ngam` 6 px, `ban_giat` 6 px, `ban_giu` 7 px, `nem_rut` 6 px, `nem_ngam` 6 px, `nem_lay_da_1` 7 px, `nem_lay_da_2` 6 px, `nem_nha` 6 px, `nem_theo_da` 7 px.
- Đếm phần hai mặt nạ nắm và chuôi cùng có alpha ≥ 128 trên tờ ngắm.

| Vũ khí | Hướng | Chiều rộng tờ | Pixel tiếp xúc |
| --- | --- | ---: | ---: |
| `cannon` | Trái | 640 | 29 |
| `cannon` | Trái | 960 | 70 |
| `cannon` | Phải | 640 | 29 |
| `cannon` | Phải | 960 | 70 |
| `lightning` | Trái | 640 | 16 |
| `lightning` | Trái | 960 | 47 |
| `lightning` | Phải | 640 | 16 |
| `lightning` | Phải | 960 | 47 |

- Rà tờ [ghép ×4](01-ghep.png) ở hai hướng. Đã nối mảng thân và vai bằng màu lấy từ tờ Phi công, bỏ nét chặn ở chân vai. Tay xa ở dưới thân, chỉ lộ mép cổ tay và nắm. Không thấy khe hở ở vai.
- Giữ đúng thứ tự lớp, đầu che phần tay và Pháo nằm phía sau gò má khi lấy đà. Xem [nhịp Pháo](02-nhip-phao.png) và [nhịp Sấm Sét](03-nhip-sam-set.png).
- [Tờ chồng ma-nơ-canh và tay mẫu](kiem-nen/) và [ảnh fit_check](kiem/) dùng đúng canvas hợp đồng. Nét mới là các đường Bézier riêng. Pillow dùng ghép, tách mặt nạ và đổi kích thước.

## Nhật ký fit_check

```text
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/chong_cam-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/chong_cam-xa.png: OK
  INFO covers nắm: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_rut-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_rut-xa.png: OK
  INFO covers nắm: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_rut-ngon.png: OK
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_ngam-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_ngam-xa.png: OK
  INFO covers nắm: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_ngam-ngon.png: OK
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_giat-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_giat-xa.png: OK
  INFO covers nắm: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_giat-ngon.png: OK
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_giu-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_giu-xa.png: OK
  INFO covers nắm: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/ban_giu-ngon.png: OK
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_rut-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_rut-xa.png: OK
  INFO covers nắm: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_rut-ngon.png: OK
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_ngam-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_ngam-xa.png: OK
  INFO covers nắm: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_ngam-ngon.png: OK
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_lay_da_1-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_lay_da_1-xa.png: OK
  INFO covers nắm: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_lay_da_1-ngon.png: OK
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_lay_da_2-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_lay_da_2-xa.png: OK
  INFO covers nắm: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_lay_da_2-ngon.png: OK
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_nha-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_nha-xa.png: OK
  INFO covers nắm: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_theo_da-gan.png: OK
  INFO covers nắm: 100%
  INFO covers tay áo: 100%
/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb19-tay-de/v2/a/khung/nem_theo_da-xa.png: OK
  INFO covers nắm: 100%
```
