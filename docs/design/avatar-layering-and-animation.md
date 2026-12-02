# Xếp lớp trang bị và hoạt ảnh nhân vật

Rà soát ngày 2026-12-02 trên nhánh `sd-11/xep-lop-hoat-anh` (tách từ `main` ở `ef45a5b`). Phạm vi: cách rig ghép trang bị ở màn Trang bị, sảnh, phòng và trận, cùng các trạng thái hoạt ảnh của nhân vật. Mục 2–3 mô tả hiện trạng trước khi sửa. Người dùng đã chọn phương án B và cắt tóc theo mũ. Phần đã làm và chỗ khác đề xuất ghi ở [mục 9](#9-đã-triển-khai).

Liên quan: [Kế hoạch SD-11](../plan/sd-11-equipment.md#nhân-vật-ghép-lớp) · [Chuẩn bị và bản local](../plan/sd-11-equipment-preparation.md) · [Rig](../../equipment/avatar_rig.gd) · [Danh mục](../../equipment/catalog.json) · [Arena](../../battle/arena.gd)

## 1. Trả lời nhanh

- **Có xếp chồng chưa?** Mới có thứ tự vẽ cố định theo ô, chưa có lớp trước/sau cho từng món. Mỗi món là một ảnh phẳng duy nhất vẽ đè lên các lớp trước. Vì vậy phần trong và vành sau của mũ nằm trên đầu và tóc.
- **Kế hoạch đã có thứ tự lớp chưa?** Có. [SD-11](../plan/sd-11-equipment.md#nhân-vật-ghép-lớp) ghi "cánh → tóc sau → thân/áo → đầu/mặt → mắt/kính → tóc trước → mũ → tay và vũ khí" cùng các neo `head`, `hand`, `back`, `feet`. Mã chưa làm theo: không có tóc sau, mũ sau, neo hay tay riêng.
- **Hoạt ảnh tương tác với trang bị thế nào?** Gần như chưa có. Toàn bộ trang bị di chuyển như một khối. Chỉ vũ khí xoay theo góc ngắm và giật khi bắn. Các trạng thái khác chỉ đổi màu và nghiêng cả người quanh bàn chân.
- **Đã nghiên cứu chưa?** Chưa có tài liệu nghiên cứu hoạt ảnh. Kế hoạch chỉ có một dòng liệt kê bốn tư thế "đứng, ngắm, trúng đòn và gục", không có thời lượng, cách kích hoạt hay cách từng món phản ứng.

## 2. Hiện trạng xếp lớp

Thứ tự vẽ trong `equipment/avatar_rig.gd`:

```
bóng chân → base_body (thân + 2 tay) → shirt → base_head → hair → glasses → hat
→ tay vẽ bằng đường thẳng → weapon → nắm tay tròn
```

Ảnh chụp đối chiếu: [Màn Trang bị](../../screenshots/sd-11/trang-bi-960x540.png) · [Bến Mây](../../screenshots/sd-11/ben-may-960x540.png).

| # | Vấn đề | Nguyên nhân trong mã/ảnh | Người chơi thấy |
| --- | --- | --- | --- |
| L1 | Mặt trong và vành sau của mũ đè lên đầu | Ảnh mũ vẽ góc ba phần tư gồm cả lòng mũ, vành sau, mặt trong tai mũ (Mũ Phi công), mặt dưới vành (Mũ Trinh sát). Rig vẽ cả ảnh sau tóc và kính. | Dải tối của lòng mũ cắt ngang trán, gần chạm mắt. Mũ như dán lên đầu thay vì đội vào. |
| L2 | Tóc chỉ có một lớp | `hair` vẽ một lần sau `base_head`. | Đuôi tóc của Tóc Buộc (P2) nằm trên vai áo thay vì sau đầu và thân. Tóc mai che tai mà không có phần nào nằm sau đầu. |
| L3 | Tóc không đổi khi đội mũ | Không có cờ ẩn/cắt tóc theo mũ. | Phần tóc phía trên vẫn nằm nguyên dưới mũ, các lọn hai bên ló ra theo hình tóc đầy đủ. Mũ bị đội "nổi" trên khối tóc. |
| L4 | Kính nằm trên tóc mái | `glasses` vẽ sau `hair`. | Gọng kính đè lên lọn tóc trước trán. Kính bảo hộ không có quai vòng ra sau đầu. |
| L5 | Ba cánh tay | `base_body` đã có hai tay buông, rig vẽ thêm một tay bằng `draw_line` từ vai tới báng súng. Áo cũng vẽ sẵn tay áo buông. | Hai tay áo buông hai bên cùng một tay màu ghế giơ ra cầm súng. Tay kia không đỡ súng. |
| L6 | Vũ khí và nắm tay đè lên mặt | Vũ khí và nắm tay vẽ cuối cùng, không chia tay gần/xa. | Ở góc 38–45° trong sảnh và màn Trang bị, nòng súng che cằm. Nắm tay tròn hồng nổi trên thân súng. |
| L7 | Không có neo và điểm xoay | Vị trí từng món là `bounds` cố định, đầu chỉ tịnh tiến theo `face_offset`. Nghiêng khi trúng đòn/gục xoay cả người quanh chân. | Không thể cho đầu gật, mũ xóc hay tóc đung đưa riêng. Mỗi mẫu mới phải canh tay `bounds` để khớp đầu. |
| L8 | Màu phủ áp lên mọi lớp | `tint` dùng chung cho thân, đồ và vũ khí. | Khi trúng đòn, cả vũ khí cũng đỏ lên. Khi gục, toàn bộ chuyển xám tức thì. |

Điểm đã đúng: bóng chân dưới cùng, Khiên vẽ sau nhân vật, Băng phủ lên nhân vật, nhãn ghế nằm trên cùng. Một rig dùng chung cho sảnh, phòng, màn Trang bị và trận nên sửa một chỗ sẽ đúng ở mọi nơi.

## 3. Hiện trạng hoạt ảnh

| Trạng thái | Hiện có | Trang bị phản ứng | Mã |
| --- | --- | --- | --- |
| Đứng yên (trận) | Đầu nhấp lên xuống ±1 px, chu kỳ khoảng 1,6 s, lệch pha giữa hai ghế. | Tóc, kính, mũ đi theo đầu như một khối. Thân, áo không thở. | `arena.gd` `bob` |
| Đứng yên (sảnh, phòng, Trang bị) | Không có. Nhân vật đứng tĩnh. | Đổi đồ thì ảnh thay ngay, không có phản hồi. | `lobby.gd`, `hub.gd`, `equipment.gd` gọi rig với `motion = 0` |
| Di chuyển | Không có. Nhân vật trượt trên sàn. | Không. | `move_active` chỉ đổi tọa độ |
| Ngắm | Vũ khí và tay vẽ xoay theo góc của ghế đang ngắm. Ghế chờ giữ 27°. | Chỉ vũ khí. Đầu không nhìn theo nòng. | `angle if current else 27.0` |
| Tích lực | Không có tư thế. | Không. | |
| Bắn | Vũ khí lùi dọc nòng tối đa khoảng 4 px trong 0,18 s, giảm tuyến tính. | Thân, đầu, mũ không giật. | `recoil_time` |
| Trúng đạn / nhận sát thương | Phủ đỏ và nghiêng 0,18 rad quanh chân trong 0,18 s, giảm tuyến tính. Như nhau dù mất 30 hay 400 HP, kể cả tự trúng. | Không bị đẩy lùi, không đổi nét mặt, mũ không xóc. | `hit_time`, `HIT_POSE_DURATION` |
| Bị Băng | Khối băng phủ lên, đầu ngừng nhấp. | Không đổi màu, không co người. | `_draw_ice` |
| Khiên | Vòng tròn màu ghế phía sau. | Không. | `guarding` |
| Bay | Nhân vật xuất hiện ngay ở chỗ mới. HUD ghi "đã bay tới chỗ mới". | Không có cất cánh, bay hay hạ cánh. | event `teleport` |
| +1, +2, x3, Tăng sát thương, Nộ | Chỉ có trên HUD. | Không có tư thế dùng đạo cụ. | |
| Hết máu | Xám và nghiêng 0,82 rad ngay lập tức. Vũ khí biến mất. | Không ngã, không rơi đồ. | `alive` |
| Bắt đầu lượt | Vòng sáng quanh nhãn ghế. | Không. | |
| Thắng / thua | Không có. | Không. | |

Mọi thời gian dùng giảm tuyến tính. Không có ease, overshoot hay chuyển động phụ (tóc, đuôi tóc, vành mũ trễ nhịp sau đầu).

## 4. Tham khảo

| Nguồn | Pattern | Vì sao hiệu quả | Áp dụng |
| --- | --- | --- | --- |
| Gunny / DDTank (7Road), quan sát từ trí nhớ, **chưa xác minh bằng video hay mã** | Nhân vật ghép từ các ô mũ, kính, tóc, mặt, áo, thời trang, cánh, vũ khí. Mặt đổi biểu cảm theo tình huống (bị trúng, máu thấp, thắng). Có tư thế bắn, trúng đòn, gục và thắng. Mỗi món Flash có khung riêng theo từng tư thế. | Biểu cảm và tư thế làm trận đọc được mà không cần nhìn số. Trang bị đi đúng tư thế nên đồ hiếm "đáng tiền". | Học cấu trúc ô và danh sách trạng thái. Không làm khung theo từng món vì 25 món × 10 tư thế vượt sức vẽ hiện tại. Cần quay video Gunny Origin/Mobi để đối chiếu thời lượng trước khi chốt. |
| [ddt3 PR #21](https://github.com/matheus11999/ddt3/pull/21) (bản làm lại, kết quả tìm kiếm mô tả; trang đã trả 404 khi mở) | Tóc dưới mũ dùng lại kiểu tóc đang mặc và bị mũ cắt, "như DDTank", thay cho ảnh tóc riêng khi đội mũ. | Một ảnh tóc dùng được cho mọi mũ. | Mặt nạ cắt tóc theo mũ, xem phương án B. Nguồn thứ cấp nên chỉ dùng làm gợi ý. |
| [Stendhal outfit system](https://deepwiki.com/arianne/stendhal/6.1-outfit-system) | Thứ tự lớp cố định "body, dress, head, mouth, eyes, mask, hair, hat, detail". Một số mũ đánh dấu ẩn hẳn lớp tóc. | Cờ ẩn rẻ, dễ kiểm tra. | Thêm `hides` cho mũ trùm kín (Mũ Phi công). |
| [Wildermyth image layers](https://wildermyth.com/wiki/Image_layers) | Tóc có lớp "behind" với độ sâu thấp hơn đầu. Lớp sắp theo số độ sâu trong nhóm. | Một món tách thành nhiều lớp mà vẫn giữ một mã món. | Tách tóc sau/trước, mũ sau/trước. |
| [Spine slots và draw order](https://esotericsoftware.com/spine-slots), [mix-and-match](https://en.esotericsoftware.com/spine-unity-mix-and-match) | Rãnh (slot) cố định thứ tự vẽ. Món trang bị chỉ là attachment đặt vào rãnh. Mũ dùng hai rãnh trước/sau. Hoạt ảnh chạy trên skin mẫu, đồ thay ảnh mà không đổi hoạt ảnh. | Thêm món mới không phải làm lại hoạt ảnh. | Dựng Node2D theo rãnh với `z_index` cố định và một AnimationPlayer cho mọi bộ đồ. |
| [Hedgewars: thiếu squash & stretch](https://www.hedgewars.org/node/9334), so với Worms | Nhân vật nhún khi đứng, kéo dài khi nhảy, bẹp khi đáp. | Game pháo kích dùng nhân vật nhỏ nên cần chuyển động phóng đại để đọc được. | Nhún thở, bẹp khi trúng và khi đáp sau Bay. |
| ui-ux-pro-max, mục Animation | 150–300 ms cho phản hồi nhỏ, ≤400 ms cho chuyển lớn. Ease-out khi vào, ra nhanh hơn vào. Chuyển động phải có nguyên nhân. Ngắt được giữa chừng. Tôn trọng giảm chuyển động. | | Dùng làm khung thời lượng ở mục 6. |

## 5. Phương án

| | A. Sửa lớp trên rig vẽ tay | B. Rig rãnh bằng Node2D + AnimationPlayer (khuyến nghị) | C. Khung hình theo từng món như Flash |
| --- | --- | --- | --- |
| Người chơi thấy | Mũ đội đúng, tóc sau đầu, hai tay cầm súng. Hoạt ảnh nhích thêm bằng tween trong mã (thở, đẩy lùi, ngã). | Như A, cộng tóc và mũ trễ nhịp, nét mặt đổi, tư thế dùng đạo cụ, Bay có cất/hạ cánh, preview sảnh và Trang bị cũng thở và phản hồi khi đổi đồ. | Giống Gunny nhất. |
| Ảnh cần làm | Tách 25 món + thân: mũ sau/trước, tóc sau/trước/đỉnh, thân không tay, tay gần/xa. | Như A, cộng 4 biểu cảm mắt/miệng cho đầu cơ bản. | 25 món × khoảng 10 tư thế × nhiều khung. |
| Mã | Sửa `avatar_rig.gd` và `catalog.json`. Giữ API `draw_avatar`. | Cảnh `equipment/avatar.tscn` thay `draw_avatar`. Arena, sảnh, phòng, màn Trang bị gắn node thay vì vẽ. Trạng thái nhận từ sự kiện của `MatchRules`, lớp luật không đổi. | Hệ thống tải khung theo món. |
| Công sức | 1–2 ngày | 3–5 ngày | Vượt khả năng hiện tại |
| Rủi ro | Hoạt ảnh tween trong `_draw` khó mở rộng. Muốn thêm cánh và biểu cảm phải làm lại. | `hub.gd` đang vẽ vào `Panel.draw`, phải chuyển sang node con. Smoke test và công cụ chụp cần cập nhật. | Ảnh sinh bằng AI khó giữ đồng nhất giữa các khung. |

**Khuyến nghị B.** Phần tách ảnh của A là bắt buộc trong cả hai phương án nên làm trước. B dùng cùng ảnh đó, đúng với rãnh và neo kế hoạch SD-11 đã ghi, và cho phép thêm cánh, biểu cảm, đồ mới mà không đổi hoạt ảnh.

### Rãnh, độ sâu và quy cách ảnh đề xuất

| `z` | Rãnh | Neo | Ghi chú |
| --- | --- | --- | --- |
| 0 | `wing` | `back` | Để sẵn cho cánh. |
| 10 | `arm_far` + `hand_far` | vai xa | Tay đỡ thân súng, vẽ sau thân. |
| 20 | `hair_back` | `head` | Đuôi tóc, phần gáy. |
| 25 | `hat_back` | `head` | Lòng mũ, vành sau, mặt trong tai mũ. |
| 30 | `body` (không tay) | `body` | |
| 35 | `shirt` | `body` | Áo không kèm tay áo buông. Tay áo vẽ trên `arm_*`. |
| 40 | `head` | cổ | Điểm xoay ở cổ. |
| 45 | `face` | `head` | Mắt, miệng: thường, đau, gục, vui. |
| 50 | `glasses` | `head` | Quai kính bảo hộ nằm ở `hat_back`/`hair_back` nếu có. |
| 55 | `hair_front` | `head` | Mái và tóc mai. |
| 58 | `hair_top` | `head` | Phần đỉnh. Mũ có `hides: ["hair_top"]` thì ẩn. |
| 60 | `hat_front` | `head` | |
| 70 | `weapon` | `hand_near` | Xoay quanh báng, nòng theo `MUZZLE_OFFSET`. |
| 80 | `arm_near` + `hand_near` | vai gần | |

Danh mục thêm cho mỗi `appearance_id`: `layers` (ánh xạ rãnh → vùng ảnh), `anchor`, `offset` và với mũ `hides`. Nếu cắt tóc theo mũ cho đẹp hơn ẩn hẳn, dùng `clip_children` của Godot 4 với mặt nạ đầu trừ vùng mũ. Thử cả hai trên Mũ Mây và Mũ Phi công trước khi chốt.

## 6. Đặc tả hoạt ảnh đề xuất

Nguyên tắc: hoạt ảnh chỉ đọc sự kiện từ `MatchRules` và không làm chậm luồng trận. Lượt tiếp theo không chờ hoạt ảnh quá 0,4 s. Mỗi hoạt ảnh ngắt được khi có sự kiện mới. Có tùy chọn giảm chuyển động: tắt rung màn hình, giảm biên độ đẩy lùi còn một nửa, bỏ chuyển động phụ.

| Trạng thái | Kích hoạt | Thân và đầu | Trang bị | Thời lượng, easing |
| --- | --- | --- | --- | --- |
| Đứng yên | Mặc định | Thân co giãn dọc 1,00–1,02. Đầu trễ khoảng 80 ms. | Đuôi tóc và tai mũ lắc ±3°, trễ sau đầu. | Vòng 1,6 s, sine. Lệch pha theo ghế. Dùng cả ở sảnh và màn Trang bị. |
| Đổi đồ (preview) | Chọn món | Nhún nhẹ. | Món mới bật 0,9→1,0. | 180 ms, ease-out back. |
| Di chuyển | `move_active` ≠ 0 | Lắc người theo bước. | Tóc và mũ xóc theo bước. | Chu kỳ khoảng 0,3 s/bước. |
| Ngắm | Đổi góc | Đầu nghiêng theo khoảng 20% góc ngắm. | Vũ khí, tay gần và tay xa theo góc. | Theo tức thời. |
| Tích lực | Đang giữ | Ngả ra sau 1–2 px theo lực. Rung nhẹ khi trên 90%. | | Theo lực. |
| Bắn | Đạn rời nòng | Thân giật ngược 2–3 px. | Vũ khí giật, mũ nảy 1 px. | Giật 60–80 ms, về 200 ms ease-out. |
| Trúng nhẹ | Mất HP dưới ngưỡng, ví dụ < 15% HP tối đa | Lóe trắng 60 ms rồi đỏ. Bẹp 0,92/1,08. Đẩy lùi 4 px ra xa điểm nổ. Mặt "đau". | Mũ và tóc trễ một nhịp rồi về. Vũ khí không đổi màu. | 250 ms ease-out. |
| Trúng nặng | Mất HP từ ngưỡng trở lên, bạo kích, trúng thẳng | Như trúng nhẹ, đẩy lùi 8 px. Rung màn hình nhẹ. | Mũ bật lên khoảng 6 px rồi rơi lại. | 400 ms. |
| Tự trúng | Sát thương lên chính mình | Như trúng nhẹ hoặc nặng, cộng nét mặt khác để phân biệt. | | |
| Máu thấp | HP < 25% | Mặt mệt. Thở chậm và sâu hơn. | | Vòng 2,2 s. |
| Dùng đạo cụ | Chọn +1, +2, x3, Tăng, Nộ, Khiên | Giơ tay gần lên, vòng sáng màu đạo cụ dưới chân. | Biểu tượng đạo cụ nổi trên đầu. | 300 ms. Bỏ chọn: ngược lại 200 ms. |
| Bị Băng | event `freeze` trúng | Phủ xanh, co người, ngừng thở. | Chuyển động phụ dừng. | Vào 200 ms. Vỡ băng: rung 150 ms rồi về. |
| Bay | event `teleport` | Khom 120 ms → bay theo quỹ đạo đạn → bẹp khi đáp 100 ms. | Tóc và mũ bay ngược hướng di chuyển. | Theo thời gian đạn. |
| Gục | HP về 0 | Ngã ra sau. Mặt "gục". Màu xám dần. | Vũ khí rơi xuống đất, mũ lệch. | 500 ms ease-in, xám dần 300 ms. |
| Bắt đầu lượt | Đổi người ngắm | Nhảy nhẹ 4 px. | | 200 ms. |
| Thắng / thua | Trận kết thúc | Vung vũ khí / ngồi xuống. | | Vòng lặp trên màn kết quả. |

Ngưỡng trúng nhẹ/nặng và biên độ cần thử trên Bến Mây ở 960×540 và 640×360. Nhân vật cao khoảng 60 px nên biên độ dưới 2 px thường không đọc được.

## 7. Thứ tự làm đề xuất

1. **Quy cách ảnh.** Chốt rãnh, neo và khung chuẩn ở mục 5. Tách thân không tay, tay gần/xa, mũ trước/sau, tóc sau/trước/đỉnh cho 5 mẫu mỗi ô. Render tờ mẫu 2 bộ × 2 ghế để duyệt.
2. **Cảnh avatar.** Dựng `avatar.tscn` theo rãnh, nối danh mục mới, thay `draw_avatar` ở màn Trang bị trước, rồi phòng, sảnh, arena. Chạy smoke test và chụp hai kích thước.
3. **Hoạt ảnh lõi.** Đứng yên, ngắm, bắn, trúng nhẹ/nặng, gục, Băng. Nối từ sự kiện trận.
4. **Biểu cảm và đạo cụ.** Bốn nét mặt, dùng đạo cụ, Bay, bắt đầu lượt, thắng/thua, tùy chọn giảm chuyển động.
5. **Đối chiếu Gunny.** Quay video Gunny Origin/Mobi các trạng thái ở mục 3 để chỉnh thời lượng trước mốc chơi thử.

## 8. Còn mở

- Đã chốt: phương án B, cắt tóc theo vành mũ cho mọi mũ.
- Ngưỡng trúng nặng đang tạm đặt 150 HP mỗi vụ nổ. Cân nhắc dùng trúng thẳng/bạo kích khi có SD-11 P6.
- Nút giảm chuyển động trong game: đặt ở menu hướng dẫn hay màn cài đặt.
- Thời lượng hoạt ảnh cần chỉnh lại sau khi quay video Gunny và chơi thử.

## 9. Đã triển khai

Ngày 2026-12-02 trên nhánh `sd-11/xep-lop-hoat-anh`. [Tờ mẫu 42 ô](../../screenshots/sd-11/xep-lop/to-mau-rig.png) · [Trang bị 960×540](../../screenshots/sd-11/xep-lop/trang-bi-960x540.png) · [Bến Mây 960×540](../../screenshots/sd-11/xep-lop/ben-may-960x540.png) · [Bốn màn 640×360](../../screenshots/sd-11/xep-lop/bon-man-640x360.png)

**Tách lớp không vẽ lại ảnh.** Atlas gốc giữ nguyên. Mỗi mục `art` trong [danh mục](../../equipment/catalog.json) khai báo đa giác theo pixel atlas: `back` (lòng mũ, đuôi tóc), `arm` (tay phải của thân và tay áo), `hair_cover` (vùng mũ cắt tóc), `pivot` (gốc đuôi tóc), `shoulder`/`hand` (neo tay của thân) và `joint_color` (màu khớp vai). [`Catalog.layers()`](../../equipment/catalog.gd) cắt ảnh thành mảnh có UV. Rig vẽ từng mảnh bằng tam giác có texture, nên mép cắt luôn khớp ảnh gốc. Mặt `face_hurt`, `face_ko`, `face_happy`, `face_tired` nướng sẵn vào `art/equipment/faces.png` bằng `tools/bake_avatar_faces.py`.

**Thứ tự vẽ thực tế:** bóng → đuôi tóc → thân → áo → vũ khí và khớp vai trong pha tấn công → tay và tay áo → lòng mũ → đầu/mặt → tóc (bị cắt theo vành) → kính → mũ → vòng đạo cụ. Kính nằm trên tóc mái từ ngày 2026-12-02 vì mái dài của Tóc Buộc che mất kính.

**Khác với đề xuất ở mục 5:**

- Rig là đối tượng có trạng thái (`RefCounted`) vẽ lên canvas của màn chứa nó, chưa thành cảnh `Node2D`. Arena cần đặt rig giữa lớp Khiên và lớp Băng trong cùng `_draw`. Sảnh phòng cũng đang vẽ thẻ người chơi bằng `Panel.draw`.
- Không dùng AnimationPlayer. Pose tính từ bộ đếm thời gian và hai lò xo (mũ, đuôi tóc) vì nhiều trạng thái phụ thuộc giá trị lúc chạy: góc ngắm, hướng nổ, lực tích, quỹ đạo Bay. Mọi bộ đồ dùng chung một bộ hoạt ảnh.
- Vị trí nòng vẫn là `MatchRules.MUZZLE_OFFSET` để không đổi đường đạn. Tay cầm súng xoay quanh vai về phía báng và giãn 0,85–1,45 lần. Ở góc gần 90° tay vẫn chưa chạm báng.
- Chỗ tay cũ bị cắt được che bằng khớp vai dạng thanh màu tay áo, giống rig paper-doll thời Flash.
- Chưa có rung màn hình khi trúng nặng. Giảm chuyển động mới đọc `prefers-reduced-motion` trên bản web, chưa có nút trong game.
- Tạm bỏ hoạt ảnh thua riêng. Bên thua đã gục nên dùng tư thế gục.

| Trạng thái | Nguồn kích hoạt trong arena | Đã làm |
| --- | --- | --- |
| Đứng yên | Mặc định, cả sảnh/phòng/Trang bị | Thân thở 1,6 s, đầu trễ nhịp, đuôi tóc lắc. |
| Đổi đồ | `_pick` ở màn Trang bị | Nhún 180 ms, mũ bật. |
| Di chuyển | Chân đổi tọa độ trong pha ngắm | Lắc bước 0,3 s, mũ xóc. |
| Chỉnh góc | Ghế đang ngắm | Đầu ngẩng theo góc, tay buông và đường ngắm chỉ hướng. |
| Tích lực | Bắt đầu giữ lệnh bắn | Nâng vũ khí theo góc, ngả ra sau theo lực và rung khi trên 90%. Hủy tích lực thì hạ tay. |
| Bắn | Sự kiện `launch` của mỗi phát | Giật thân 2,5 px, súng lùi 4 px, 70 + 200 ms rồi hạ tay, kể cả khi đạn còn bay. |
| Trúng nhẹ/nặng | Sự kiện `blast`, `lost` dưới/từ 150 HP | Lóe trắng 60 ms, đỏ dần, đẩy ra xa điểm nổ 4/8 px, bẹp, mặt đau, mũ xóc. |
| Đạo cụ, kỹ năng, Nộ | Chọn món, dùng kỹ năng, bật Nộ | Nhún và vòng sáng màu món dưới chân, 300 ms. |
| Bị Băng | `frozen` | Phủ xanh, ngừng thở, ngừng lò xo. |
| Bay | Sự kiện `teleport` | Khom 120 ms, bay theo cung, bẹp khi đáp 100 ms. Bóng chạy trên mặt đất. |
| Bắt đầu lượt | `active` đổi trong pha ngắm | Nhảy 4 px, 200 ms. |
| Máu thấp | HP ≤ 250 | Mặt mệt. |
| Gục | HP về 0 | Ngã ra sau 500 ms, xám dần, tay buông, mặt gục. |
| Thắng | Trận kết thúc, đối thủ hết máu | Nhảy lặp, mặt vui. |

**Kiểm tra:** `godot --headless --path . --script res://tests/avatar_layers.gd` kiểm tra mọi lớp phủ đúng một lần diện tích ảnh, mọi kiểu tóc còn hiện dưới mọi mũ và mọi tư thế vẽ được. `tools/capture-avatar-sheet.sh <png>` chụp tờ mẫu mọi món và tư thế trên màn hình ảo. Smoke test và kiểm thử đạo cụ vẫn chạy như cũ.

**Hiển thị vũ khí.** Sảnh, phòng, Túi, Cửa hàng và Nhân vật dùng tư thế tay buông dù ô vũ khí có món. Nếu ô trống, trận local dùng Ống gió Mây khi tích lực và bắn để minh họa phát cơ bản. Khi thiết kế thêm nhóm vũ khí, giữ chung mốc bắt đầu tích lực và sự kiện phát đạn, rồi chọn động tác và điểm cầm theo từng nhóm. Gunny PC có cả pháo, lu gạch và phi tiêu để tham khảo khi đặc tả các nhóm sau. [Danh mục vũ khí Gunny PC](https://gunnypc.vnggames.com/thuvien/gioi-thieu-28/vu-khi-trang-bi.html)

## 10. Mũ, tóc và ẩn đồ

Phân tích ngày 2026-12-02 theo yêu cầu "có nên ẩn tóc khi đội mũ" và "thêm cơ chế ẩn mũ, trang trí". [So sánh hiện/ẩn](../../screenshots/sd-11/phoi-do/an-mu-kinh.png) · [8 bộ phối](../../screenshots/sd-11/phoi-do/8-bo-phoi.png)

### Cách ghép đang chạy

| Trường hợp | Quy tắc | Món |
| --- | --- | --- |
| Mũ thường | Cắt phần tóc nằm trên vành mũ. Mái, tóc mai và đuôi tóc vẫn hiện. | Mũ Mây, Mũ Trinh sát, Mũ La bàn, Mũ Thuyền trưởng |
| Mũ trùm kín | Giấu tóc trong lỗ mặt và dưới vỏ mũ. Chỉ còn phần dưới tai mũ và đuôi tóc. | Mũ Phi công |
| Mũ bị ẩn hoặc không đội | Tóc hiện đủ, không cắt. | Mọi kiểu tóc |

Vùng cắt khai báo bằng `hair_cover` cho từng mũ trong [danh mục](../../equipment/catalog.json). Đuôi tóc nằm ở lớp sau nên không bị mũ cắt.

### Tham khảo

| Nguồn | Cách làm | Áp dụng |
| --- | --- | --- |
| DDTank/Gunny, mã server C# trong [bachduyhoang/DDTank](https://github.com/bachduyhoang/DDTank): `UserHideItemHandler.cs`, `GamePlayer.HideEquip`/`EquipShowImp`, `PlayerEquipInventory.cs` | Gói 60 "隐藏装备" gửi cờ ẩn và mã loại đồ. Server đổi mã 13 thành 3 và 15 thành 4, rồi ghi chữ số 1 (hiện) hoặc 2 (ẩn) tại vị trí 10^loại trong số nguyên `PlayerInfo.Hide` và phát lại thuộc tính cho người khác. Chỉ số cộng từ mọi món đang mặc, không xét `Hide`. Ngoại hình gửi dạng chuỗi `Style` ("TemplateID\|Pic" cho từng ô), `Colors` (màu nhuộm từng ô) và `Skin`. Client tự ghép hình. | Ẩn chỉ đổi hình, giữ chỉ số. Cờ ẩn đi cùng bộ đồ để đối thủ thấy giống mình. Mã nguồn không có danh sách tên loại. Theo quy ước DDTank thường gặp, 1 là mũ, 2 là kính, 13 là thời trang, 15 là cánh, nên Gunny cho ẩn mũ, kính, thời trang và cánh nhưng không cho ẩn tóc. Đây là suy luận, chưa đối chiếu trong client. Cách client cắt tóc dưới mũ nằm trong SWF đã biên dịch nên chưa xác minh. |
| [ddt3 PR #21](https://github.com/matheus11999/ddt3/pull/21) (nguồn thứ cấp, trang trả 404) | Tóc dưới mũ dùng lại kiểu tóc đang mặc và bị mũ cắt, mô tả là "như DDTank". | Khớp quy tắc cắt đang dùng. |
| MapleStory: [Meow Hat che hết tóc](https://forums.maplestory.nexon.net/discussion/19974/hair-not-showing-with-meow-hat), [tóc xuyên mũ](https://forums.maplestory.nexon.net/discussion/32584/hair-clipping-through-expansive-knowledge-hat) | Mỗi mũ tự quy định che hết, che một phần hay để tóc xuyên qua. Người chơi phàn nàn khi mũ làm nhân vật trông trọc đầu. | Quy tắc tóc đặt theo từng mũ. Tránh che hết tóc khi ảnh mũ không vẽ kèm viền tóc. |
| FFXIV: [lệnh /displayhead](https://na.finalfantasyxiv.com/lodestone/playguide/db/text_command/43bacd6113d/), [nút dưới chân dung trang bị](https://forum.square-enix.com/ffxiv/threads/403668-Display-headgear-setting) | Một nút ẩn/hiện mũ nằm ngay dưới hình nhân vật ở màn trang bị và lưu theo bộ trang bị. | Đặt công tắc cạnh preview, lưu theo bộ đồ. |
| Guild Wars 2: [Hero panel](https://wiki.guildwars2.com/wiki/Hero_panel), [ẩn vũ khí khi cất](https://wiki.guildwars2.com/wiki/Game_updates/2019-12-03) | Ô đánh dấu cạnh ô mũ, ô vai. Vũ khí chỉ được ẩn khi cất. | Không cho ẩn vũ khí trong trận vì người chơi cần đọc hướng ngắm. |
| [Stendhal outfit](https://deepwiki.com/arianne/stendhal/6.1-outfit-system) | Một số mũ trùm kín được đánh dấu ẩn lớp tóc. | Quy tắc `full` chỉ dành cho mũ trùm kín. |

### Có nên ẩn tóc khi đội mũ?

**Không ẩn toàn bộ theo mặc định.** Giữ cắt theo vành mũ như hiện tại, vì:

1. Tóc là món trang trí người chơi tự chọn và sau này có thể bán. Gunny cũng không có nút ẩn tóc.
2. Nhân vật cao khoảng 60 px trong trận. Mái tóc và đuôi tóc là phần lớn hình dáng của đầu. Giấu hết thì hai bên dễ trông giống nhau.
3. Ảnh so sánh cho thấy Mũ Phi công giấu hết tóc trông như đóng khung, vì lỗ mặt trong ảnh mũ hẹp hơn đầu.

Đề xuất đưa quy tắc thành thuộc tính của từng mũ, người chơi không phải chọn:

- `cut` (mặc định): cắt tóc trên vành, giữ mái, tóc mai và đuôi tóc.
- `full`: chỉ dùng cho mũ trùm kín có vẽ sẵn viền tóc hoặc lỗ mặt rộng. Đuôi tóc vẫn hiện.
- `none`: băng đô, kẹp, mũ nhỏ. Tóc giữ nguyên.

Mũ Phi công nên vẽ lại với lỗ mặt rộng và tai mũ ôm má, rồi chuyển về `cut`.

### Cơ chế ẩn đồ

**Đã làm phần lõi.** `Rig.HIDEABLE` gồm mũ và kính. `Rig.hidden` chứa các ô người chơi muốn ẩn. `Rig.visible_art(slot)` trả về ảnh sau khi áp công tắc. Ẩn chỉ đổi hình và giữ chỉ số. Mũ bị ẩn thì tóc không còn bị cắt. Có ca kiểm thử trong `tests/avatar_layers.gd`.

**Chưa làm, chờ duyệt** vì đụng màn Trang bị và hồ sơ mà phiên khác đang sửa:

- Lưu `hidden_slots` trong từng bộ đồ của hồ sơ. Cấu hình trận mang theo cờ này để đối thủ và màn kết quả thấy đúng.
- Hai công tắc **Ẩn mũ** và **Ẩn kính** ở góc khung preview của màn Trang bị. Có nhãn trạng thái, dùng được bằng bàn phím. Thay đổi nằm trong bản nháp, đi qua Lưu/Hủy như đổi đồ.
- Không cho ẩn áo và vũ khí. Khi có cánh hoặc thời trang thì thêm vào `HIDEABLE`.
- Phòng Công bằng vẫn tôn trọng công tắc ẩn vì chỉ ảnh hưởng hình.

## 11. Khung xương và luật gắn phụ kiện

Triển khai ngày 2026-12-02. Mỗi phụ kiện gắn vào một **xương**, tại một **điểm neo** có tên. Khi xương chuyển động, mọi thứ gắn vào nó đi theo. Món mới chỉ cần khai báo điểm neo trên ảnh của nó, không còn chỉnh tay tọa độ tuyệt đối (`bounds`). Dữ liệu nằm trong `skeleton` của [danh mục](../../equipment/catalog.json). Rig tính tư thế trong [`pose()`](../../equipment/avatar_rig.gd). [Dải chuyển động](../../screenshots/sd-11/phoi-do/chuyen-dong.png)

### Khung xương

Đơn vị là rig unit. Gốc (0, 0) ở giữa hai bàn chân, nhân vật quay sang phải, trục y hướng xuống. Nhân vật cao khoảng 60 đơn vị.

| Xương | Cha | Điểm xoay | Chuyển động |
| --- | --- | --- | --- |
| `root` | | `feet` | Đẩy lùi, nghiêng, bẹp, nhảy, ngã, bay |
| `body` | `root` | `feet` | Thở (co giãn dọc) |
| `head` | `root` | `neck` | Nhấp trễ nhịp, ngẩng theo góc ngắm, lắc đầu |
| `hat` | `head` | `brow` | Lò xo dịch chuyển (≤ 3,5 đv) và nghiêng (≤ 0,16 rad ≈ 9°) |
| `tail` | `head` | `pivot` của kiểu tóc | Lò xo lắc quanh dây buộc |
| `arm` | `body` | `shoulder` | Xoay về báng súng theo góc ngắm, giãn 0,85–1,45 |
| `weapon` | `root` | `muzzle` | Đầu nòng đặt theo `MatchRules.MUZZLE_OFFSET` khi nâng, xoay theo góc và giật khi bắn |

### Điểm neo

Đo trên ảnh đầu và thân cơ bản.

| Neo | Tọa độ | Ý nghĩa |
| --- | --- | --- |
| `feet` | (0, 0) | Giữa hai bàn chân |
| `neck` | (0, −20) | Chân cổ, điểm xoay của đầu |
| `crown` | (−0,37, −48,29) | Đỉnh sọ |
| `brow` | (8,36, −38,58) | Giữa trán phía trước, nơi vành mũ đặt lên |
| `eyes` | (9,46, −32,37) | Điểm giữa hai mắt |
| `nape` | (−11,05, −25,64) | Gáy sau tai, dành cho đồ gắn sau đầu |
| `collar` | (0,05, −23,84) | Giữa cổ áo |
| `shoulder` | (7,93, −20,53) | Vai tay cầm súng |
| `hand` | (9,08, −12,03) | Bàn tay khi buông |
| `muzzle` | (0, 0) trong xương `weapon` | Đầu nòng |

### Luật theo ô

| Ô | Xương | Neo đích | Điểm `anchor` trên ảnh món | Tỉ lệ chuẩn (đv/px) | Khai báo thêm |
| --- | --- | --- | --- | --- | --- |
| Mũ | `hat` | `brow` | Giữa mép dưới băng mũ ở phía trán | 0,099 (≈ 10 px/đv) | `back` (lòng mũ, vành sau), `hair_cover` (vùng cắt tóc) |
| Tóc | `head` | `crown` | Đỉnh khối tóc trên sọ | 0,106 | `back` + `pivot` nếu có đuôi tóc |
| Kính | `head` | `eyes` | Giữa cầu kính | 0,063 | `tint` nếu dùng lại ảnh khác màu |
| Áo | `body` | `collar` | Giữa cổ áo | 0,076 | `arm` (tay áo bên tay cầm súng), `joint_color` |
| Vũ khí | `weapon` | `muzzle` | Tâm miệng nòng | 0,070 | `grip` (chỗ tay cầm) |
| Đầu, mặt | `head` | `neck` | Chân cổ trên ảnh đầu | 0,0647 | |
| Thân | `body` | `feet` | Giữa hai đế giày | 0,0525 | `arm`, `joint_color` |

`Catalog.bounds()` tính vùng ảnh bằng cách đặt điểm `anchor` lên neo đích rồi nhân kích thước vùng ảnh với `scale`. Các đa giác cắt (`back`, `arm`, `hair_cover`) và điểm phụ (`pivot`, `grip`) vẫn khai báo theo pixel trên atlas, nên đi theo món khi món được gắn lại.

### Khi tạo phụ kiện mới

1. Vẽ cùng góc ba phần tư quay phải, cùng tỉ lệ chuẩn của ô (sai lệch quá ±20% thì kiểm thử báo lỗi). Tóc Buộc hiện to hơn các tóc khác 17%; lần vẽ lại sau nên kéo về chuẩn.
2. Dựng và trình bản ghép trên đầu/thân gốc theo [skill thiết kế trang bị](../skills/skyline-equipment-art/SKILL.md). Sau khi duyệt, ghi `region` và đo `anchor` từ vị trí đã duyệt trong bản ghép. Neo theo ô truyền chuyển động, còn mũ đặt cao hay kính đeo thấp giữ độ lệch đã duyệt.
3. Mũ: vẽ `back` bao lòng mũ và vành sau tới mép ảnh. Vẽ `hair_cover` theo mép dưới phần mũ phía trước, nhích lên vài pixel để vết cắt nằm dưới viền mũ. Mũ trùm kín chỉ dùng cắt toàn bộ khi ảnh có lỗ mặt rộng.
4. Tóc có đuôi: `back` bao trọn đuôi và dây buộc, cắt dọc theo viền giữa đuôi và tóc chính để khi lắc không lộ khe. `pivot` đặt ở dây buộc.
5. Vũ khí: `anchor` ở miệng nòng, `grip` ở chuôi cầm.
6. Chạy `tests/avatar_layers.gd`. Bộ này kiểm tra luật gắn, tỉ lệ, lớp phủ đúng một lần, tóc còn hiện dưới mọi mũ, mũ ngồi trên trán khi nảy, kính bám đường mắt khi đầu quay. Riêng Kính Tròn, test đối chiếu vị trí hai tâm tròng với hai tâm mắt đo trên atlas. Sau đó chụp `tools/capture-avatar-sheet.sh` để xem bằng mắt.

### Chuyển động theo xương

| Chuyển động | Đồ đi theo |
| --- | --- |
| Lắc đầu (bắn trượt, ra ngoài sân, tự trúng đạn, Băng trượt hoặc Bay không có chỗ đáp) | Mặt, tóc, kính, mũ, lòng mũ, đường cắt tóc, đuôi tóc |
| Mũ nghiêng và nảy (bắn, trúng, nhảy, đi, đổi đồ, gục, lắc đầu) | Lòng mũ và đường cắt tóc nghiêng cùng mũ quanh `brow` |
| Thở | Thân và áo. Đầu nhấp trễ nhịp |
| Chỉnh góc, tích lực | Đầu ngẩng theo góc. Khi tích lực, tay áo cùng tay xoay về `grip` |
| Đẩy lùi, nhảy, bay | Tay buông đi theo thân. Khi phát đạn rời nòng, vũ khí giật dọc theo hướng bắn |

## 12. Ghép từng món trong Túi

- Ô Mũ, Tóc, Kính, Áo, Quần và Giày lưu theo ID từng món. Khi mặc bộ, danh mục điền các ô thuộc bộ đã chọn và dùng mẫu mặt Nam hoặc Nữ của bộ. Đổi một món giữ mẫu mặt và các ô còn lại. Kính gác trên trán để đọc được hai mắt.
- `equipment/wardrobe_art.gd` đưa từng vùng cắt về mốc cổ, eo, cổ chân và đế giày chung. Áo giữ hai tay trong cùng ảnh với tay áo để cổ tay khớp khi đổi món. Rig tách phần tay áo để thực hiện động tác tấn công. Thân trung tính bổ sung phần quần áo của các ô trống.
- Chính diện và góc ¾ dùng cùng bộ phối. Góc ¾ làm hẹp thân, dịch mặt và giữ chung điểm nối cổ. Tóc Buộc có phần đuôi phía sau được truyền chuyển động riêng.
- Hồ sơ local cũ giữ ngoại hình đã lưu qua ID bộ. Thao tác đổi một món từ bộ cũ chuyển bộ đó sang các ô riêng. Trận tiếp tục dùng bộ hình nhìn ngang của Phi công nam khi mặc nguyên bộ mẫu.
- Nguồn hình thân, mặt và tóc là ảnh tạo từ tờ duyệt ghép từng món. `wardrobe_icons.png` xếp theo năm kiểu bộ nam rồi năm kiểu bộ nữ, mỗi bộ có áo, quần, giày và ô mũ cắt riêng nếu có. Nền xưởng lấy hình tham chiếu từ bản duyệt Trang phục.

## 13. Vẽ lại góc nghiêng và nhịp đứng

`_draw_mixed()` hiện thu ngang, nghiêng sprite qua phép biến đổi và dịch mặt. Cấu hình đó làm mắt, gò má, vai và giày đổi hình cùng lớp phẳng. Mục tiêu của bản mẫu mới là giữ khối đầu và thân, có phần gần và xa rõ khi quay. [Model sheet của Julio Robledo](https://www.clipstudio.net/how-to-draw/archives/164740)

- Vẽ từng hướng chính diện, ¾ và ngang từ cùng tờ mẫu. Lấy mốc ở đỉnh đầu, trục mắt, cổ, hai vai, eo và mặt đất. Góc ¾ thể hiện tự nhiên phần xa bị che. Vành mũ, quai, ve áo, hai tay và giày đi theo phối cảnh của từng hướng. Sảnh mặc định chính diện. Với món thiếu ảnh ¾, hiển thị góc chính diện cho đến khi có lớp được vẽ đúng góc.
- Bộ mặc có áo, quần và giày đồng bộ theo từng hướng. Set có ngoại hình toàn thân và ảnh dành cho từng hướng. Ưu tiên dựng một mẫu trước, đối chiếu cùng bộ phối ở Sảnh, Túi và tư thế đứng trong trận. [Tiêu chí Bộ mặc và Set](../plan/sd-11-equipment.md#đạo-cụ-bộ-mặc-và-set)
- Nhịp thử đứng yên khoảng 3,2 giây, khóa hai đế giày trên sàn, giới hạn thay đổi ở lồng ngực và vai. Chớp mắt nhanh, có khoảng nghỉ thay đổi. Chóp đuôi tóc đáp lại với độ trễ nhẹ. Khi thử đồ, viền ô chọn phản hồi ngay, thân đứng ổn định. Chọn Giảm chuyển động để xem hình tĩnh. [Natural Breathing Loops](https://www.animationmentor.com/blog/tutorial-animate-natural-breathing-loops/) · [Hoạt ảnh nhân vật vẽ tay của Disney](https://www.disneyanimation.com/process/hand-drawn-animation/)
- Đã vẽ lại chính diện và ¾ cho Set Bưu tá Mây nữ bằng ImageGen từ ảnh Set đã duyệt. Atlas chính diện có lớp đầu, đuôi tóc và hai tay riêng. Góc ¾ bật trong Túi khi mặc Set mẫu. Các mẫu thiếu ảnh riêng hiển thị chính diện. Ảnh duyệt `%TEMP%/skyline-review-v2/nhan-vat.png` dùng để đối chiếu mốc. Ảnh Godot ở `%TEMP%/skyline-revised-live-*-goc-34.png`.

## 14. Giữ bò sát đất và nằm bắn

**Bản Godot hiện hành.** Trong trận, mọi bộ hiện có dùng dáng nằm khi chờ, nhận lượt, ngắm, tích lực hoặc bị Băng. Khi đứng yên, thân không nhún. Đầu chỉ lắc rất nhẹ theo nhịp thưa. Nhân vật mới hơi vươn phần thân trên lúc đạn rời nòng, rồi trở về dáng thấp. Sảnh, phòng và Túi vẫn dùng tư thế trình bày từng món. Mẫu Set có dáng riêng trong trận cần duyệt riêng.

Rig trận dùng chung cho Phi công nam, Bưu tá Mây nữ và bộ phối cũ. Đầu và phụ kiện giữ neo của bộ, tay dùng điểm chạm theo pha bò, quần và giày chia hai phía theo hông. Set cũ được chia theo mốc trên atlas hiện có để giữ đúng màu và ngoại hình. Chu kỳ bò lấy quãng x thực đi. Vị trí nòng và vùng va chạm tiếp tục lấy từ lớp luật trận.

SD-05 và SD-11 giữ dáng bò và nằm bắn. Lấy cảm giác trườn thấp kiểu bộ đội làm tham chiếu hình thể cho hoạt ảnh chibi: ngực và hông thấp, một phía chống gần sàn khi phía kia vươn, gối và tay luân phiên tạo nhịp. Dáng nhìn ngang của Gunny giúp đặt độ cao tương đối so với mép bệ. [Minh họa di chuyển của Gunny PC](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/cach-ban.html)

| Trạng thái | Dáng và đồng bộ |
| --- | --- |
| Bắt đầu bò | Hạ trọng tâm xuống dáng thấp rồi chạy chu kỳ. Hướng thân và mặt theo trái/phải. Dùng mốc mặt sàn của mô phỏng làm gốc. |
| Chu kỳ bò | Hai pha đổi bên có điểm tiếp xúc ở khuỷu/tay, gối và mũi giày. Pha tăng theo quãng đường thực đi. Dừng ở dáng thấp khi nhả, chạm vật cản hoặc hết quãng. Một lần lật hướng áp dụng cho rig, neo và thứ tự lớp gần/xa. |
| Nằm tích lực và bắn | Khóa dáng thấp. Vũ khí từ neo lưng hoặc hông chuyển vào tay khi bắt đầu tích lực. Tay cầm bám neo vũ khí, điểm phóng và đường đạn lấy từ mô phỏng. Hết động tác bắn hoặc hủy tích lực, vũ khí về vị trí đeo. |

- **Chuẩn cho Áo và Set.** Một rig chung gồm đầu, thân, hông, tay gần/xa, cẳng tay, bàn tay, đùi, cẳng chân, giày. Cổ áo, thắt lưng, cổ tay, đầu gối và cổ chân dùng cùng điểm nối cho mọi bộ và mọi tư thế. Tay áo theo xương tay, quần theo chân, giày theo bàn chân. Set có thể thay từng lớp hình nhưng phải dùng cùng mốc. Mũ/Nón, Tóc và Kính giữ neo đầu và thứ tự che khuất hiện có.
- **Hồ sơ cũ.** Bộ mặc và Set giữ nguyên ID đã lưu. Dùng dữ liệu cắt lớp cũ khi đủ. Với thân dính tay/chân, bổ sung vùng cắt và neo để gắn vào rig chung, hoặc dùng các mảnh thân trung tính đúng tông khi thiếu dữ liệu. Chuyển động lấy từ rig, tránh duy trì một nhánh bò theo từng outfit.
- **Nghiệm thu sau duyệt.** So Phi công nam, Bưu tá Mây nữ và bộ phối cũ thay Mũ/Tóc/Kính ở cả hai hướng. Kiểm tra bàn tay bám chỗ cầm, chân tay chạm sàn, áo quần giày cùng nhịp, tóc không che mắt, hết quãng ngừng trườn và vũ khí chỉ hiện một lần. Điểm va chạm, vị trí bắn và quãng đi kiểm theo luật hiện hành. Giảm chuyển động giảm rung và giữ dáng thấp rõ ở khoảnh khắc dừng và ngắm.

Tờ nghiên cứu dáng được tạo bằng ImageGen từ hình tham chiếu Phi công nam và Bưu tá Mây nữ. Mỗi hàng đọc từ trái qua phải: chống thấp, nhịp vươn, nằm ngắm, về dáng thấp. Minh họa phụ kiện và vũ khí mẫu để kiểm tra dáng. Khi tích hợp cần đo neo trên sprite thật và giữ đúng một vũ khí qua các trạng thái. [Tờ nghiên cứu](../../screenshots/sd-11/bo-sat-nam-ban-preview.png)
