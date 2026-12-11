# SD-11 MB-14 · Cổng B Kính Tròn (bản nháp ingame)

Chưa ghi vào `art/` hay `equipment/`. Ảnh chụp chạy trên **bản sao dự án** trong thư mục tạm, nơi `StyleB` được vá để vẽ Kính Tròn mới (`item` kính số 0). Repo thật chưa đổi, trừ `tools/align_to_mannequin.py` thêm `glasses` vào `--slot`.

## Tệp

| Tệp | Nội dung |
| --- | --- |
| `glasses_round_side_full.png`, `glasses_round_front_full.png` | Lớp kính RGBA nền trong suốt, cùng canvas đầu chuẩn (1479×1464, 1705×1625). Tách bằng so khác biệt giữa concept đã duyệt và ma-nơ-canh trọc (ngưỡng tổng RGB > 24), nên chỉ có gọng. |
| `glasses_round_side.png`, `glasses_round_front.png` | Ảnh cắt, thu nửa (`scale` 2, như tóc). |
| `layers_draft.json` | Bảng lớp nháp, mục `glasses` mới (cùng cấu trúc `hair`, `hat`), ghi bằng `align_to_mannequin.py crop --slot glasses`. |
| `mb14-ingame-chi-tiet.png` | 1920×1080: bốn biểu cảm nam, ngang hai hướng, năm mũ, đầu nữ bốn biểu cảm và Phi công, chính diện ở Túi (nam, nữ, Phi công). |
| `mb14-ingame-trang-thai-960.png`, `-640.png` | Cỡ trận: nằm, bò A/B, chớp, trúng đòn, ngắm Pháo hai hướng (nam và nữ), mũ, chân dung HUD. |
| `mb14_ingame.gd` | Kịch bản chụp (chạy trong bản sao đã vá). |

## `fit_check`

Cả hai đạt: ngang `OK` (che tai 11%, che mặt 24%), chính diện `OK` (tai 13%, mặt 24%).

## Cắt và đặt vào bảng

| Hướng | `origin` | `size` | `scale` |
| --- | --- | --- | --- |
| side | [548, 676] | [534, 254] | 2 |
| front | [504, 752] | [698, 280] | 2 |

Kính vẽ giữa tóc và mũ, đúng thứ tự cũ. Không cần neo mắt hay tai riêng: ảnh nằm trên canvas đầu chuẩn nên tự khớp.

## So với concept

- Khớp mắt ở thường, chớp, buồn, khóc, cả đầu nam và nữ. Tròng trong suốt, thấy mắt.
- Gọng nằm trên tóc và dưới mũ Phi công, Thuyền trưởng, Bưu tá, Mào Tù Trưởng, Mũ Mây.
- Cỡ 640×360: tròng và bản lề đọc được ở cỡ nằm; gọng càng là nét mảnh nhất nhưng còn thấy.
- Chưa so từng pixel với concept; cắt thu nửa như tóc B (`scale` 2). Cần người dùng nhìn viền ở cỡ chi tiết.

## Việc khi tích hợp

1. Chép `glasses_round_*.png` vào `art/equipment/body/chuan/`, thêm mục `glasses` vào `layers.json`, bật mipmap cho hai ảnh (`mipmaps/generate=true`, `fix_alpha_border=true` như ảnh tóc; mặc định nhập mới là tắt).
2. `HeadLayers`: thêm lớp `glasses` (`index` 1 cho Tròn; hiện `GLASSES_IDS` đánh số 0 cho Tròn).
3. `StyleB.draw_head` và `front_layers` vẽ kính qua đường chung, giữ thứ tự tóc → kính → mũ. Dùng `preload`/bảng đã nạp, không `load()` lúc vẽ (lần chụp đầu ra hộp trắng vì lý do này).
4. Kính Lam, Kính Tím vẫn dùng atlas cũ tới khi làm xong cổng của chúng; chỉ xóa `GLASSES`, `FRONT_GLASSES`, `_draw_side_glasses`, `SIDE_EYE`, `SIDE_EAR`, `FRONT_EYES` khi cả ba xong.
5. Chạy `avatar_layers`, `body_fit`, `ui_smoke`.
