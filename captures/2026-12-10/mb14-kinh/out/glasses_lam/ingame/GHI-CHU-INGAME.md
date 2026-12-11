# SD-11 MB-14 · Cổng B Kính Lam (bản nháp ingame)

Chưa ghi vào `art/` hay `equipment/`. Ảnh chụp chạy trên bản sao dự án trong thư mục tạm: bảng `layers.json` nháp có thêm `glasses_lam` (index 1) và hai ảnh cắt. Repo thật chưa đổi.

| Tệp | Nội dung |
| --- | --- |
| `glasses_lam_{side,front}_full.png` | Lớp kính RGBA trên canvas đầu chuẩn, tách bằng so khác biệt với ma-nơ-canh trọc (ngưỡng tổng RGB > 24). |
| `glasses_lam_{side,front}.png` | Ảnh cắt, `scale` 2 như tóc và Kính Tròn. |
| `layers_draft.json` | Bảng nháp, ghi bằng `align_to_mannequin.py crop --slot glasses`. |
| `mb14-ingame-chi-tiet.png` | 1920×1080: bốn biểu cảm nam, ngang hai hướng, năm mũ, nữ bốn biểu cảm và Phi công, chính diện ở Túi. |
| `mb14-ingame-trang-thai-960.png`, `-640.png` | Cỡ trận: nằm, bò A/B, chớp, trúng đòn, ngắm Pháo, mũ, HUD. |

## Cắt và đặt vào bảng

| Hướng | origin | size | scale |
| --- | --- | --- | --- |
| side | [548, 696] | [536, 214] | 2 |
| front | [508, 776] | [688, 232] | 2 |

## Nhận xét khi nhìn ảnh

- Không hộp trắng; kính vẽ giữa tóc và mũ, dưới Phi công và Thuyền trưởng đúng thứ tự.
- Tròng trong suốt, mắt thấy ở thường, chớp, buồn, khóc, nam và nữ.
- Chưa so từng pixel với concept; cần người dùng nhìn viền và độ dày gọng ở 640×360.

## Việc khi tích hợp (sau duyệt)

1. Chép hai ảnh vào `art/equipment/body/chuan/`, mipmap bật, thêm mục `glasses_lam` vào `layers.json`.
2. Chạy `avatar_layers`, `body_fit`, `ui_smoke`; chụp trước/sau so với bản nháp.
