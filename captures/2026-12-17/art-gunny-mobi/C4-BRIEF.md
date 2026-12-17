# Brief C4: bộ khung cửa sổ theo khóa phong cách v2 (SD-02)

Bộ khung cửa sổ (UI kit) đã định ở `docs/design/ui-kit-brief.md` theo theme gỗ. C4 vẽ bộ đó theo phong cách v2
để Phòng chờ, rồi Túi, Cửa hàng, Xưởng cùng chất liệu với Sảnh mới. Lộ trình ở `docs/design/art-gunny-mobi.md`.

**Chỉ bắt đầu khi C2 đã duyệt cả hai cổng.** Dùng lại hình nút, ổ khóa, tooltip đã duyệt ở C2, không vẽ lại.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `docs/`. Mọi kết quả ghi vào
`captures/2026-12-17/art-gunny-mobi/out/c4/`.

**Qua hai cổng duyệt.** Làm từng màn: Phòng chờ trước. Túi, Cửa hàng, Xưởng làm sau khi Phòng chờ đã qua cổng A.

## 1. Đọc trước

- `docs/design/ui-kit-brief.md`: bảng mảnh, kích thước 2x, lề không giãn, prompt theo mảnh
- `out/c0/style-lock-v2.md`, ghi chú duyệt C0 và C2, `out/c2/ingame/pieces/`
- `docs/design/room-rework.md`, `ui/hub.gd`, `ui/room_kit.gd`, `ui/wood_kit.gd`: Phòng chờ đang vẽ bằng code
- Ảnh Phòng chờ hiện tại: `tools/capture-ui.sh res://ui/hub.tscn <đường dẫn tuyệt đối>.png`

## 2. Đổi so với `ui-kit-brief.md`

| Mục | Theo `ui-kit-brief.md` | C4 |
| --- | --- | --- |
| Danh sách mảnh, kích thước, lề | Giữ | Giữ |
| Chất liệu | Gỗ có vân, viền vàng | Theo v2: gỗ bóng hơn, viền kim loại vàng có điểm bóng, góc trang trí vàng |
| Màu | Hằng `BAG_*`, màu đội `#2f8a86`, `#d9702a` | Lấy bảng màu v2 ở C0. Giữ hai màu đội để nhận ra đội |
| Nút lớn, ổ khóa, tooltip | Vẽ mới | Dùng mảnh đã duyệt của C2 |

## 3. Cổng A · Concept (`out/c4/<màn>/concept/`)

- `to-manh.png`: mảnh của màn đó, đủ trạng thái, nhãn do script vẽ.
- `ghep-1920.png`, `ghep-960.png`, `ghep-640.png`: dựng lại màn đó bằng mảnh mới theo bố cục hiện tại (Phòng chờ:
  `ui/hub.gd` dòng 53–107), chữ bằng font dự án.
- `so-sanh-cu-moi.png`, `PROMPTS.md`.

Trình xong thì **dừng**.

## 4. Cổng B · Bản nháp ingame (`out/c4/<màn>/ingame/`)

- `pieces/*.png`, `margins.json` như C2.
- Cảnh preview tạm dựng màn đó bằng `StyleBoxTexture`, chụp 960×540 và 640×360, kèm kiểm giãn (cửa sổ hẹp nhất và
  rộng nhất màn đó dùng). Không sửa `ui/`.
- `GHI-CHU-INGAME.md`: hàm nào trong `room_kit.gd`, `wood_kit.gd`, `equipment.gd` cần đổi sang `StyleBoxTexture`.

Trình xong thì **dừng**. Sau đó Claude thay vào Theme chung.

## 5. Ràng buộc

- Không chép khung của Gunny Mobi, DDTank hay game khác.
- Không commit. Không sửa ngoài `captures/2026-12-17/art-gunny-mobi/out/c4/`.
