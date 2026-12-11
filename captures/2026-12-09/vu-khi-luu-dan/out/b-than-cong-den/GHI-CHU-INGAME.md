# Cổng B · Thần công đen xám · Bản nháp ingame

Chạy trên **bản sao dự án** (không sửa `art/`, `equipment/`, `battle/` thật). Thay đổi nằm trong [ban-va-nhap.patch](ban-va-nhap.patch), sprite ở [sprite/](sprite/). Ảnh chụp Godot ở [ingame/](ingame/), trên sân **Cầu Vồng** (sân mặc định): 960×540 và 640×360, thường và giảm chuyển động, quay phải và quay trái. Tờ cắt nhịp: [b-nhip-960.png](b-nhip-960.png).

## Đã dựng thử

- Sprite thần công trong suốt 330×201, vẽ từ script concept A1. Icon 45° cùng nguồn.
- `grenade` đổi từ kiểu `hip` (ném) sang `barrel` (nâng súng): đeo lưng bằng dây, rút, ngắm 45–78°, giật.
- Chỉ một tay gần nắm báng (cờ `one_hand`, tay xa không vẽ). Tay áo vẫn theo trang phục vì dùng đường vẽ tay chung.
- Nhịp 0,23 / 0,13 / 0,20 s (nâng / nhả / hạ) theo A2.
- Bom thường: viên sắt xoay (giảm chuyển động: đứng yên). Pow: ngư lôi, mũi theo vận tốc, cả khi giảm chuyển động. Chớp nòng cam. Vệt bom xanh nhạt.
- Số liệu, đường đạn, nổ, hố: không đổi.

## Lệch so với concept

| Mục | Concept | Bản nháp | Cần chọn |
| --- | --- | --- | --- |
| Miệng nòng và điểm phóng | Nòng cao hơn điểm phóng 31 đơn vị, nối 120 ms | Miệng nòng **ghim đúng điểm phóng** như Pháo, không có đoạn nối | Chấp nhận, hay vẫn muốn dáng vác vai cao và đoạn nối 120 ms |
| Cỡ trong trận | 1,73H | Cạnh dài 28 đơn vị, ngắn hơn Pháo một chút về thân nhưng nòng to hơn | Chỉnh cỡ bằng kéo thả khi tích hợp |
| Vệt Pow | Vàng cam | Vẫn xanh nhạt như bom: `flight_trail` chưa biết Pow | Thêm cờ Pow vào vệt khi tích hợp |
| Nổ | Chớp, mảnh, bụi riêng cho hai đạn | Dùng nổ Lựu Đạn cũ cho cả hai | Làm lại khi tích hợp |
| Viền vàng +ST | Có | Chưa dựng | Làm khi tích hợp |

## Nhận xét

- Ngắm 45° và 78° đọc rõ ở cả hai kích thước: nòng lên đúng hướng, tay bám báng. Nằm nghỉ, thân súng lộ sau lưng và dây đeo thấy rõ.
- Chưa tinh chỉnh `hand` bằng công cụ kéo thả: số hiện tại là mốc tính từ script concept.
- Chưa kiểm: va chạm sát người bắn, lực thấp, +1/+2/×3 và bộ đồ khác Phi công B.

## Khi tích hợp (sau khi duyệt)

Áp patch, tăng `catalog_revision`, thay `art/equipment/arsenal/grenade.png`, thêm `icons/grenade.png`, chỉnh `weapon_fit.json` bằng kéo thả, chạy `ui_smoke`, `avatar_layers`, `match_rules_items`.

## Cập nhật sau tích hợp (2026-12-09)

Đã làm: vệt Pow màu cam (cờ `pow_shot` vào `flight_trail`), nổ riêng cho ngư lôi (`_draw_torpedo_blast`: cầu lửa, vòng sốc, tia lửa; giảm chuyển động giữ một vòng và tia ngắn), viền vàng +ST quanh bom (`bomb(..., boosted)`). Ảnh: [b-dan-960.png](b-dan-960.png), [b-no-960.png](b-no-960.png), [tich-hop/](tich-hop/). Nổ chụp bằng vụ nổ dựng sẵn cạnh người bắn vì điểm rơi thật nằm ngoài khung camera.

## Kiểm +1/+2/×3 và bộ đồ khác (2026-12-09)

Kịch bản: `tools/captures/sd11_than_cong_kiem_tra.gd`. Ảnh: [kiem-tra/](kiem-tra/), [b-volley-960.png](b-volley-960.png).

- **+1, +2, ×3, ×3 + ST** trên Cầu Vồng: nhiều bom bay đúng nhịp, ×3 xòe ba hướng, viền +ST hiện trên từng bom. Giữa các lần nhả của +1/+2 súng ở trên tay, sau viên cuối trở về lưng.
- **Bộ đồ** (đeo lưng, ngắm 45°, ngắm 78°, giật; quay phải và quay trái): Phi công nam, Thuyền trưởng, Trinh sát, Nhẫn Giả Gió có tay áo đổi theo bộ đồ, một tay nắm báng, tay xa không hiện, nòng lên đúng hướng. Phi công nữ, Thợ máy và bộ Áo mặc định cũng nắm báng đúng.
- **Còn lệch (thân cũ, chưa phải model B):** Thợ máy, Phi công nữ, Áo mặc định có cánh tay gần duỗi thẳng và dài khi ngắm 78°, và khi nghỉ thần công cao hơn đỉnh đầu. Chưa so với Pháo trên cùng thân nên chưa biết do thần công hay do thân cũ.
- Chưa kiểm: va chạm sát người bắn, lực thấp.
