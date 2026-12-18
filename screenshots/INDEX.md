# Sổ đăng ký ảnh

Mọi ảnh trong `screenshots/` phải khớp một dòng dưới đây. Quy ước đầy đủ ở [quản lý ảnh chụp và ảnh thiết kế](../docs/workflow/screenshots.md). Kiểm tra bằng `python3 -I tools/screenshots.py check`.

- **Được bảo vệ, không xóa:** `thiết-kế`, `duyệt`, `chi-tiết`. Chỉ xóa khi người dùng chỉ đích danh từng tệp.
- **Dọn được khi người dùng đồng ý:** `nghiệm-thu` (khi không còn tài liệu dẫn link), `review` (sau khi task đóng).
- Mẫu theo kiểu glob, tính từ `screenshots/`. Khi nhiều mẫu cùng khớp, **dòng đứng trước thắng**, nên đặt mẫu cụ thể lên trên mẫu chung.

| Mẫu | Loại | Tài liệu dẫn | Ghi chú |
| --- | --- | --- | --- |
| `ben-may.png` | nghiệm-thu | README.md | Trận ở Bến Mây. |
| `hub-ben-may.png` | nghiệm-thu | README.md | Sảnh chọn sân. |
| `sanh-dao-chibi*.png` | thiết-kế | docs/design/hub-and-hud.md | Demo sảnh đảo chibi và bản có ghi chú. |
| `sanh-cach-ve/*` | thiết-kế | docs/design/hub-and-hud.md | Bốn cách vẽ sảnh. |
| `sanh-phuong-an/*` | thiết-kế | docs/design/hub-and-hud.md | Bốn phương án sảnh. |
| `sanh-chibi/*` | nghiệm-thu | docs/STATUS.md | Sảnh chính trong Godot. |
| `hud/*` | nghiệm-thu | docs/STATUS.md | Ảnh HUD đợt đầu. |
| `huong-dan/*` | nghiệm-thu | docs/design/hub-and-hud.md | Menu hướng dẫn. |
| `sd-02-duyet/*` | duyệt | docs/design/gunny-ux-review.md | Ảnh duyệt SD-02. |
| `sd-02/doi-chieu-concept/*` | review | docs/design/hub-and-hud.md | Đối chiếu SD-02/SD-12 với concept 2026-12-14: luồng trận thật (HUD) và Phòng chờ ở 960/640. |
| `sd-02/pha-1-nghiem-thu/*` | nghiệm-thu | docs/design/room-rework.md | Bằng chứng SD-02 pha 1: chờ P2, sẵn sàng, túi khóa, dự chi, lý do khóa. |
| `sd-02/pha-2-nghiem-thu/*` | nghiệm-thu | docs/design/hub-and-hud.md | Bằng chứng SD-02 pha 2 trước/sau: Hiệp trước, HP khi đối thủ ngoài camera, tích lực có hai loại mốc. |
| `sd-02/pha-3-nghiem-thu/*` | nghiệm-thu | docs/design/hub-and-hud.md | Bằng chứng SD-02 pha 3: số lượt, thứ tự lượt ẩn, báo thêm lượt. |
| `sd-02/pha-6-dock-chung/*` | nghiệm-thu | docs/design/hub-and-hud.md | Bằng chứng SD-02 pha 6: dock chung trên Cửa hàng, viền focus, ô khóa có lý do trong Phòng. |
| `sd-02/pha-5-phong-cach/*` | nghiệm-thu | docs/design/room-rework.md | Bằng chứng SD-02 pha 5 đợt 1: ghế theo concept A, thanh thao tác nhanh, thang xám, dòng phản hồi và ô khóa HUD. |
| `sd-02/pha-4-nghiem-thu/*` | nghiệm-thu | docs/design/hub-and-hud.md | Bằng chứng SD-02 pha 4: minimap, camera, đạo cụ và buff. |
| `sd-02/phong-va-tran/*` | nghiệm-thu | README.md | Phòng chọn sân và trận trên Cầu Vồng. |
| `sd-02/*` | thiết-kế | docs/design/hub-and-hud.md | Preview bố cục Sảnh, phòng 1v1, HUD. |
| `sd-04/*` | nghiệm-thu | docs/STATUS.md | Bến Mây 1v1 và phòng tập. |
| `sd-05/*` | nghiệm-thu | docs/STATUS.md | Xuống bục, xuống sàn. |
| `sd-07/*` | nghiệm-thu | docs/STATUS.md | Đạo cụ trận. |
| `sd-08/*/0*-tong-hop.png` | chi-tiết | docs/rules/ballistics.md | Ảnh tổng hợp đạn ba tia. |
| `sd-11/bo-sat-nam-ban-duyet.png` | duyệt | docs/design/avatar-layering-and-animation.md | Tờ sáu khung đã duyệt. |
| `sd-11/xuong-hop-thanh-dung-luyen/*` | duyệt | docs/plan/sd-11-equipment.md | Hợp thành và Dung luyện trong Godot, bản đã duyệt. |
| `sd-11/thumbnail-ao/*` | duyệt | docs/plan/sd-11-equipment.md | Thumbnail áo trước và sau ở Túi, Cửa hàng, Xưởng, bản đã duyệt. |
| `sd-11/sua-vai-ao/*` | duyệt | docs/STATUS.md | Ảnh duyệt vai áo. |
| `sd-11/xep-lop/to-mau-rig.png` | chi-tiết | docs/STATUS.md | Tờ mẫu rig. |
| `sd-11/*preview*.png` | thiết-kế | docs/design/hub-and-hud.md | Preview Túi, Cửa hàng, Xưởng, Nhân vật, bộ sát nam. |
| `sd-11/thu-ghep-tu-the/*` | chi-tiết | docs/design/avatar-layering-and-animation.md | Mốc lắp ghép, ma trận phối. |
| `sd-11/nam-ban-godot/*` | chi-tiết | docs/design/avatar-layering-and-animation.md | Bộ nằm bắn trong Godot. |
| `sd-11/phoi-do/*` | chi-tiết | docs/design/avatar-layering-and-animation.md | Phối đồ, ẩn mũ kính, dải chuyển động. |
| `sd-11/can-lai-ao-co/*` | chi-tiết | MEMORY.md | So sánh trước và sau khi cân lại áo, cổ. |
| `sd-11/trang-bi-trong-tran/*` | nghiệm-thu | docs/plan/sd-11-equipment.md | Ảnh kiểm trong Túi và trận. |
| `sd-11/xep-lop/*` | nghiệm-thu | docs/STATUS.md | Rig xếp lớp trong Godot. |
| `sd-11/nimbus-tich-hop/*` | nghiệm-thu | docs/plan/sd-11-equipment.md | Nimbus đã tích hợp: năm khung avatar × ba mốc, 960 và 640, phóng 2×. |
| `sd-11/nimbus/v3-ba-moc-duyet.png` | duyệt | docs/plan/sd-11-equipment.md | Nimbus cổng A đã duyệt: lam vành rune rộng, lá sao tám cánh, đỏ ấn lục giác, ghép khung avatar thật. |
| `sd-11/nimbus/*` | thiết-kế | docs/design/gunny-reference-sources.md | Sơ đồ minh họa Nimbus DDTank 4.1: ba lớp và năm mốc. Tự dựng từ mã, chưa qua cổng duyệt. |
| `sd-11/ngoai-hinh-ba-vu-khi/*` | nghiệm-thu | docs/plan/sd-11-equipment.md | Ngoại hình Pháo, Lựu Đạn, Sấm Sét đã chốt: đeo lưng, rút, Túi, trận. |
| `sd-11/phong-thu-nho/*` | duyệt | docs/plan/sd-11-equipment.md | Ghế Phòng chờ thu nhân vật và Nimbus còn 85%, mốc +12, trên trước dưới sau, 960 và 640. |
| `sd-11/dan-tia/*` | duyệt | docs/STATUS.md | Đạn tia Pháo, Sấm Sét đã duyệt: thường/Pow, thường/giảm chuyển động, 960/640. |
| `sd-11/chibi-v2/nv0e-can-tay/*` | duyệt | docs/design/chibi-v2.md | NV0e vòng 2 cân tay đã chốt cổng A: chính diện nam nữ ghép đủ lớp và ẩn tóc. |
| `sd-11/chibi-v2/nv2a/*` | duyệt | docs/design/chibi-v2.md | NV2a thân trận đồ nền T3r 0,6 đã duyệt; đầu trong ảnh là đầu tạm NV0b v2, không dùng. |
| `sd-11/chibi-v2/nv0e-ra-v2/*` | review | docs/design/chibi-v2.md | Rà NV0e vòng 2: NV0d, bản ghép, ảnh lệch; nguồn brief vòng 3. |
| `sd-11/chibi-v2/nv2-dau-tran/*` | review | docs/design/chibi-v2.md | Đầu tạm và đầu xám concept B trên thân NV2a, hitbox, cỡ 1×; chờ chọn cỡ trận. |
| `sd-11/chibi-v2/nv2-dummy/*` | review | docs/design/chibi-v2.md | Dummy T3r 0,6 trong Arena thật, hai sân, hai cỡ; chờ thêm hai mức cỡ để chọn. |
| `sd-11/*` | nghiệm-thu | docs/STATUS.md | Ảnh Godot của Túi, Cửa hàng, Nhân vật, trang bị. |
| `sd-12/chi-mang-so-bay/*` | review | docs/plan/sd-12-gunny-mechanics.md | Review GM-9, GM-10. |
| `sd-12/hud-gunny-thiet-ke/*` | thiết-kế | docs/design/gunny-hud-toolbar-analysis.md | Preview HUD gió, góc, bản đồ nhỏ (mô phỏng đè lên HUD). |
| `sd-12/hud-gunny-review/*` | review | docs/design/gunny-hud-toolbar-analysis.md | Bản đã triển khai: số chí mạng, icon đạo cụ, gió, dock xám. |
| `sd-12/cau-vong-duyet/*` | duyệt | docs/design/gunny-hud-toolbar-analysis.md | Sân Cầu Vồng vẽ shader và thanh lực Gunny 4.1. |
| `sd-15/hien-trang/*` | review | docs/plan/sd-15-bag-info-ui.md | Hiện trạng trước SD-15 |
| `sd-15/pha-a/*` | review | docs/plan/sd-15-bag-info-ui.md | Pha A xong A1–A9 |
| `sd-15/pha-b/*` | nghiệm-thu | docs/plan/sd-15-bag-info-ui.md | Pha B tab Nhân vật |
| `sd-15/chot/*` | nghiệm-thu | docs/plan/sd-15-bag-info-ui.md | Tìm không thấy: ô báo rỗng giữa lưới |
| `sd-15/pha-c/*` | nghiệm-thu | docs/plan/sd-15-bag-info-ui.md | C3: tab Đạo cụ nền navy như hai tab kia |
| `sd-15/pha-d/*` | nghiệm-thu | docs/plan/sd-15-bag-info-ui.md | Pha D: Túi, thẻ Nhân vật, Cửa hàng, Xưởng, Cài đặt theme gỗ (D8–D10) |
| `SD-11/hang-vu-khi/*` | duyệt | docs/plan/sd-11-equipment.md | Túi +0/+4/+8/+12, nhân vật 3/4 |
| `SD-11/tay-cam-goc/0[4-6]-*` | nghiệm-thu | docs/plan/sd-11-model-b-migration.md | MB-13 sau tích hợp: ba vũ khí hai hướng ở 960 và 640, dải ngắm 15° → 78° |
| `SD-11/tay-cam-goc/*` | duyệt | docs/plan/sd-11-model-b-migration.md | MB-13: concept cổng A (bản cũ, A, B1, B2) và bản nháp cổng B trước/sau ở 960, 640 |
| `sd-15/chi-so-luoi/0[3-6]-sau-*` | nghiệm-thu | docs/plan/sd-15-bag-info-ui.md | F6 sau khi sửa: lưới mới, xem trước ▲/▼, đồ +12, thẻ Nhân vật có Lực chiến |
| `sd-15/chi-so-luoi/*` | review | docs/plan/sd-15-bag-info-ui.md | F6 trước khi sửa: Nhanh/nhẹn hai dòng, ô số 36 px, LC xám, thẻ Nhân vật tên khác Túi |
| `SD-11/set-cau-thu/*` | nghiệm-thu | docs/design/set-idol-va-cau-thu.md |  |
