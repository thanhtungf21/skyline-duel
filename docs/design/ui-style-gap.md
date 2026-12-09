# Khung giao diện so với tranh vẽ và concept Gunny

Phân tích ngày 2026-12-09 theo skill `ui-flow` (REVIEW). Câu hỏi của người dùng: vì sao cách trình bày, nét vẽ và hoạt họa của các màn ngoài trận (Sảnh, Túi, Cửa hàng, Xưởng, concept [phòng chờ](room-rework.md)) khác ảnh concept Gunny; do phong cách khác hay do prompt thiết kế.

Ảnh đã so: `tham-chieu/sd-02/04-gunny-phong-cho-tran-don.png`, `tham-chieu/sd-02/05-gunny-phong-khieu-chien.png`, Sảnh `captures/2026-12-07/sanh-ban-do/out/tich-hop/sanh-960-tui.png`, Cửa hàng `captures/2026-12-08/sd16-cua-hang-v3/01-noi-bat-960.png`, Túi `screenshots/sd-15/pha-d/06-tui-dao-cu-960.png`, concept phòng `captures/2026-12-09/phong-cho-concept/`.

## Kết luận ngắn

Không phải do phong cách khác nhau, và **prompt tranh hiện có không sai**. Dự án đang có hai lớp hình làm theo hai cách:

| Lớp | Làm bằng | Ví dụ | Gần concept? |
| --- | --- | --- | --- |
| Tranh vẽ | Ảnh sinh theo prompt + [khóa phong cách](../skills/skyline-equipment-art/prompts/style-lock.md), qua hai cổng duyệt | Tranh Sảnh đảo nổi, chibi, trang bị, icon đạo cụ | Gần: nét viền tối dày, khối tròn, màu bão hòa, có bóng |
| Khung giao diện | Code Godot: `StyleBoxFlat`, `draw_rect`, hằng `BAG_*` ([`ui/equipment.gd`](../../ui/equipment.gd)) | Khung gỗ, tấm giấy, ô, nút, tab của Túi, Cửa hàng, Xưởng, Phòng | Xa: chỉ mượn **màu** của Gunny, không có **chất liệu** |

Khoảng cách nằm ở lớp thứ hai và ở hoạt họa. Chưa có quy trình hay prompt nào cho bộ khung giao diện (UI kit), nên mọi màn ngoài trận dùng hình khối phẳng vẽ bằng code. Concept phòng chờ vừa làm dựng bằng HTML theo cùng hằng `BAG_*`, nên mang đúng khoảng cách đó.

Đếm trong `ui/`: 0 chỗ dùng `NinePatchRect` hay `StyleBoxTexture`; hơn 100 chỗ dùng hình phẳng. Tween: Sảnh 0, Túi 0, menu Sảnh 0, Cửa hàng 3, Phòng 3, HUD trận 12.

## Khác ở đâu

| Mặt | Concept Gunny | Skyline hiện tại | Nguyên nhân |
| --- | --- | --- | --- |
| Chất liệu khung | Gỗ có vân, cạnh vát nổi, đinh tán, góc trang trí, bóng trong lõm vào ô | Màu nâu phẳng, viền vàng 3 px đều, bo góc | Khung vẽ bằng code, không có ảnh khung 9 mảnh |
| Ô và tấm nền | Ô lõm có gradient tối viền trong, tấm nền giấy có hoa văn | Ô kem phẳng viền 2 px | Như trên |
| Độ dày nét | Viền đậm, tối, cùng độ dày với tranh nhân vật | Tranh có nét tối dày, khung chỉ có viền mảnh màu sáng | Khung không theo khóa phong cách của tranh |
| Nút | Nút có hình minh họa (Mời: cờ và dấu cộng; Hủy: nhân vật cầm pháo), mặt nút nổi khối, chữ viền | Nút chữ, gradient nhẹ, biểu tượng tạm (✉ ⇄ ⎋ ♛ trong concept) | Chưa có bộ icon nút; skill icon chỉ phục vụ đạo cụ trận |
| Chữ | Chữ vàng hoặc trắng có viền nâu dày, đổ bóng | Chữ nâu đậm trên giấy, không viền (trừ nhãn Sảnh) | Viền chữ mới dùng ở nhãn Sảnh (Baloo 2 viền nâu), chưa đưa vào theme chung |
| Tranh chủ đề | Tranh VS lớn giữa phòng, nhân vật đầy cảm xúc | Ô màu và dấu "?" | Chưa có tranh chủ đề cho phòng chờ |
| Mật độ | Dày, mọi chỗ trống có trang trí | Thoáng, nhiều mảng phẳng | Ưu tiên đọc được ở 640×360 |
| Hoạt họa | Nút lớn phát sáng lặp, dấu "Chuẩn bị" đóng xuống, nhân vật trong ghế cử động, rương lấp lánh | Gần như tĩnh ngoài trận | Chưa có danh sách chuyển động cho màn ngoài trận |

Điểm Skyline đang hơn và nên giữ: chữ to, đọc được; một nút chính rõ ràng; nhãn giải thích trạng thái; tông màu thống nhất giữa các màn.

## Nên sửa gì

Không cần đổi prompt tranh nhân vật, trang bị hay Sảnh. Cần **thêm** ba thứ đang thiếu:

1. **Brief và prompt UI kit** theo [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau): khung cửa sổ, dải tiêu đề, tấm giấy, ô lõm, tab, nút chính (vàng, xanh, đỏ, kem) đủ bốn trạng thái thường / rê chuột / bấm / khóa, góc trang trí. Mỗi mảnh là ảnh 9 mảnh (9-slice), ghi rõ vùng giãn và lề không giãn. Khóa phong cách dùng chung nét viền và hướng sáng với tranh nhân vật, nhưng khác khóa hiện có ở chỗ: được phép có vân chất liệu, không có chữ, nền trong suốt, kích thước 2x.
2. **Đổi lớp vẽ chung**: hàm `bag_window`, `bag_button`, ô và tab trong `ui/equipment.gd` dùng `StyleBoxTexture` thay `StyleBoxFlat`. Sửa một chỗ thì Túi, Cửa hàng, Xưởng, Cài đặt, Phòng cùng đổi. Chữ tiêu đề và chữ trên nút dùng Baloo 2 có viền như nhãn Sảnh.
3. **Danh sách chuyển động ngoài trận**, mỗi mục 150–300 ms, chỉ dùng scale, vị trí, độ mờ:
   - Nút: rê chuột sáng lên, bấm co lại 0,96.
   - Dấu "Đã chuẩn bị" đóng xuống: scale từ 1,3 về 1.
   - Tìm trận: VS trượt vào từ hai bên; đồng hồ nhảy nhẹ mỗi giây; ba chấm chạy.
   - Đếm ngược: mỗi số phóng to rồi mờ đi.
   - Ghế: người vào thì trượt lên, rời thì mờ đi.
   - Sảnh: công trình nhún nhẹ khi rê chuột.

Ngoài ra cần icon cho các nút Mời, Đổi đội, Rời phòng, Chủ phòng, và tranh VS cho phòng chờ. Hai thứ này đi theo quy trình tranh hiện có.

Chỉ học pattern (chất liệu, cạnh vát, chữ viền, mật độ). Không chép hình, khung hay nhân vật của Gunny.

## Phương án

**Quyết định 2026-12-09:** người dùng chọn 3. Phòng chờ đã làm bằng code ([`ui/room_kit.gd`](../../ui/room_kit.gd), [rework phòng chờ](room-rework.md#đã-làm-2026-12-09)); brief UI kit ở [ui-kit-brief.md](ui-kit-brief.md).

| Phương án | Người chơi thấy gì | Công sức | Rủi ro |
| --- | --- | --- | --- |
| **1 · Làm bằng code trước** | Khung có cạnh vát và bóng trong vẽ bằng code, viền tối dày hơn, chữ có viền, các chuyển động ở trên. Làm cùng đợt viết lại Phòng chờ. | 1–2 phiên | Thấp. Vẫn không có vân gỗ hay trang trí |
| **2 · UI kit bằng tranh** | Khung, ô, nút bằng ảnh 9 mảnh qua hai cổng duyệt, đổi một chỗ là mọi màn đổi theo. | Brief + 2 vòng duyệt + tích hợp, 3–4 phiên | Vừa. Ảnh 9 mảnh phải giãn sạch ở 960 và 640; dễ bị lặp vân |
| **3 · Kết hợp (khuyến nghị)** | Phòng chờ làm theo 1 ngay (chuyển động, chữ viền, viền dày). Song song viết brief UI kit (2). Khi duyệt xong, thay trong `ui/equipment.gd` để mọi màn đổi cùng lúc. | Như 1, cộng 2 chạy song song | Thấp. Phần code ở 1 vẫn dùng được với ảnh của 2 |
