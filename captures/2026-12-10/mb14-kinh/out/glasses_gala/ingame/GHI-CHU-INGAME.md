# SD-11 MB-14 · Cổng B Kính Dạ Hội (bản nháp ingame)

Chưa ghi vào `art/` hay `equipment/`. Ảnh chụp chạy trên bản sao dự án trong thư mục tạm: `layers.json` nháp có `glasses_gala` (index 2), và bản sao đổi `GLASSES_IDS` ô số 2 từ `glasses_purple` sang `glasses_gala`. Repo thật chưa đổi.

| Tệp | Nội dung |
| --- | --- |
| `glasses_gala_{side,front}_full.png` | Lớp kính RGBA trên canvas đầu chuẩn, tách bằng so khác biệt với ma-nơ-canh trọc (ngưỡng tổng RGB > 24). |
| `glasses_gala_{side,front}.png` | Ảnh cắt, `scale` 2. |
| `layers_draft.json` | Bảng nháp, ghi bằng `align_to_mannequin.py crop --slot glasses`. |
| `mb14-ingame-chi-tiet.png` | 1920×1080: bốn biểu cảm nam, ngang hai hướng, năm mũ, nữ bốn biểu cảm và Phi công, chính diện ở Túi. |
| `mb14-ingame-trang-thai-960.png`, `-640.png` | Cỡ trận: nằm, bò A/B, chớp, trúng đòn, ngắm Pháo, mũ, HUD. |

## Cắt và đặt vào bảng

| Hướng | origin | size | scale |
| --- | --- | --- | --- |
| side | [548, 708] | [538, 196] | 2 |
| front | [530, 784] | [644, 216] | 2 |

## Nhận xét

- Không hộp trắng; thứ tự tóc, kính, mũ đúng; kính nằm dưới Phi công và Thuyền trưởng.
- Tròng trong suốt, mắt thấy ở thường, chớp, buồn, khóc, nam và nữ.
- Như đã nêu ở Cổng A: dáng cánh ở góc ngang nhạt, đá hồng hầu như không đọc được ở 640×360. Chưa sửa.

## Việc khi tích hợp (sau duyệt)

1. Chép hai ảnh vào `art/equipment/body/chuan/`, mipmap bật, thêm `glasses_gala` (index 2) vào `layers.json`.
2. Đổi `glasses_purple` thành `glasses_gala` (tên "Kính Dạ Hội") trong `catalog.json` (món và `appearance`), `catalog.gd:115`, `ProfileArt.GLASSES_IDS`, `tests/avatar_layers.gd`, `tools/captures/sd11_kinh_hien_tai.gd`.
3. Xóa atlas kính cũ: `ProfileArt.GLASSES`, `FRONT_GLASSES`, `StyleB._draw_side_glasses`, `SIDE_EYE`, `SIDE_EAR`, `FRONT_EYES`; mở MB-9.
4. Chạy `avatar_layers`, `body_fit`, `ui_smoke`.
