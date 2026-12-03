# Hướng dẫn thiết kế

Skyline Duel là game bắn tọa độ 2D theo lượt. Người chơi đọc sân và gió, chọn góc, lấy lực, quan sát điểm rơi rồi điều chỉnh ở lượt sau. Mỗi chỉ báo trên màn hình cần phục vụ một bước trong vòng chơi đó.

## Các chủ đề

- [Sảnh và HUD](hub-and-hud.md) — Bố cục, cách hiển thị trạng thái và điều khiển.
- [Đối chiếu luồng chơi Gunny](gunny-ux-review.md) — Sảnh, phòng, thao tác, HUD và kết quả ở Gunny PC/Mobi so với Skyline Duel.
- [Thiết kế gameplay 1v1 đã duyệt](../plan/sd-08-gunny-core-systems.md) · [Cấu hình demo và dữ liệu](../plan/sd-05-demo-data.md).
- [Review gameplay 1v1](gameplay-review-1v1.md) — Bản đối chiếu luật cũ với Gunny PC/DDTank và căn cứ của các quyết định cân bằng.
- [Nhân vật và bản đồ](characters-and-arena.md) — Cấu tạo chibi, điểm đặt chân và nòng, các lớp sân.
- [Quy tắc chỉ số vũ khí mới](../plan/sd-11-equipment.md#bốn-thuộc-tính-vũ-khí-theo-gunny-wow) — Ngân sách bốn thuộc tính, vai trò và các mốc cường hóa.
- [Xếp lớp trang bị và hoạt ảnh nhân vật](avatar-layering-and-animation.md) — Rà soát lớp trước/sau của mũ, tóc, tay, vũ khí và các trạng thái hoạt ảnh; phương án rig rãnh và đặc tả thời lượng.
- [Skill thiết kế trang bị Skyline Duel](../skills/skyline-equipment-art/SKILL.md) — Duyệt preview, đo vị trí đeo theo concept và đối chiếu cùng bộ phối trong Godot.
- [Quy trình triển khai](implementation.md) — Từ tiêu chí nghiệm thu đến smoke test và ảnh bàn giao.
- [Tham chiếu thiết kế](references.md) — Nguồn đối chiếu đã dùng cho SD-02.
- [Nguồn tham khảo Gunny và hướng styling](gunny-reference-sources.md) — DDTank41, Gunny Java, bộ Gunny 3.8 và hướng dẫn tra mã bằng Codex hoặc Claude. Có đối chiếu sân Cầu Vồng, số chí mạng và biểu tượng đạo cụ.
- [Thanh công cụ, gió và bản đồ nhỏ so với Gunny](gunny-hud-toolbar-analysis.md) — Cách Gunny làm thanh lực, mặt số góc, gió, thanh dưới và bản đồ nhỏ; khoảng cách với HUD hiện tại và ba phương án.
