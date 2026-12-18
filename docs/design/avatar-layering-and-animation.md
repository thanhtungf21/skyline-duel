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
| DDTank41 `7fcb552`, đọc mã client (2026-12-15) | Vũ khí là một tờ sprite vẽ sẵn trên cùng lưới khung với thân, 114×95 px, chân ở (62, 83) (`ddt/view/character/GameCharacter.as` 173–175, 271–276). Mỗi tư thế lấy một khung riêng: đứng, đi, rút súng, bắn, ném. Client chỉ chép nguyên khung chồng lên, không co giãn, xoay hay dời. Lớp vũ khí luôn vẽ trước, nằm dưới mặt, tóc, áo, mũ (`GameCharacterLoader.drawNormal` 207–227). Tư thế đi theo `ActionType` của viên đạn: 0 là ném, 1 là súng (`PrepareShootAction.as` 74–75). Bay là đạn 3, `ActionType` 0, nên nhân vật luôn chạy tư thế ném, kể cả khi đang cầm súng. Gunny Java `65a65c7` cũng vậy: `throwingActor` ép tư thế ném, tay cầm máy bay giấy (`PhoneCanvas.java` 2912–2918, 3570–3576). | Vị trí đeo do họa sĩ chốt trên ảnh, không có luật số. Đạo cụ đổi tư thế qua viên đạn. | Duyệt chỗ đeo bằng ảnh ghép trên ma-nơ-canh. Chuẩn là nhìn phải, nhìn trái lật tương đương. Bay theo tư thế ném: chờ người dùng chốt ([tiến độ](../STATUS.md#phản-hồi-chơi-thử-2026-12-14)). |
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
| 70 | `weapon` | `hand_near` | Pháo, Lựu Đạn, Sấm Sét: dáng cầm cố định (MB-18 P2), không xoay theo góc. Súng khác xoay quanh nắm tay. Nòng theo [điểm phóng](../rules/ballistics.md#điểm-phóng). |
| 80 | `arm_near` + `hand_near` | vai gần | |

Danh mục thêm cho mỗi `appearance_id`: `layers` (ánh xạ rãnh → vùng ảnh), `anchor`, `offset` và với mũ `hides`. Nếu cắt tóc theo mũ cho đẹp hơn ẩn hẳn, dùng `clip_children` của Godot 4 với mặt nạ đầu trừ vùng mũ. Thử cả hai trên Mũ Mây và Mũ Phi công trước khi chốt.

## 6. Đặc tả hoạt ảnh đề xuất

Nguyên tắc: hoạt ảnh chỉ đọc sự kiện từ `MatchRules` và không làm chậm luồng trận. Lượt tiếp theo không chờ hoạt ảnh quá 0,4 s. Mỗi hoạt ảnh ngắt được khi có sự kiện mới. Có tùy chọn giảm chuyển động: tắt rung màn hình, giảm biên độ đẩy lùi còn một nửa, bỏ chuyển động phụ.

| Trạng thái | Kích hoạt | Thân và đầu | Trang bị | Thời lượng, easing |
| --- | --- | --- | --- | --- |
| Đứng yên | Mặc định | Không thở, không co giãn khung (MB-16). Trong trận: mỗi vòng lắc đầu một lần và nháy mắt hai lần. | Đuôi tóc và tai mũ lắc ±3°, trễ sau đầu. | Vòng 3,6 s theo `STAND` của DDTank: lắc đầu từ 0,6 s trong 0,64 s (hai nhịp, tối đa 0,1 rad), nháy ở 2,36 s và 3,36 s, mỗi lần 0,24 s. Lệch pha theo ghế. |
| Đổi đồ (preview) | Chọn món | Nhún nhẹ. | Món mới bật 0,9→1,0. | 180 ms, ease-out back. |
| Di chuyển | `move_active` ≠ 0 | Lắc người theo bước. | Tóc và mũ xóc theo bước. | Chu kỳ khoảng 0,3 s/bước. |
| Ngắm | Đổi góc | Đầu nghiêng theo khoảng 20% góc ngắm. | Vũ khí, tay gần và tay xa theo góc. | Theo tức thời. |
| Tích lực | Đang giữ | Ngả ra sau 1–2 px theo lực. Rung nhẹ khi trên 90%. | | Theo lực. |
| Bắn | Đạn rời nòng | Thân giật ngược 2–3 px. | Vũ khí giật, mũ nảy 1 px. | Giật 60–80 ms, về 200 ms ease-out. |
| Trúng nhẹ | Mất HP dưới ngưỡng, ví dụ < 15% HP tối đa | Lóe trắng 60 ms rồi đỏ. Đẩy lùi 4 px ra xa điểm nổ, không bẹp khung. Mặt khóc 1,2 s, đầu run nhẹ tắt dần. | Mũ và tóc trễ một nhịp rồi về. Vũ khí không đổi màu. | 250 ms ease-out. |
| Trúng nặng | Mất HP từ ngưỡng trở lên, bạo kích, trúng thẳng | Như trúng nhẹ, đẩy lùi 8 px. Rung màn hình nhẹ. | Mũ bật lên khoảng 6 px rồi rơi lại. | 400 ms. |
| Tự trúng | Sát thương lên chính mình | Như trúng nhẹ hoặc nặng, cộng nét mặt khác để phân biệt. | | |
| Dùng đạo cụ | Chọn +1, +2, x3, Tăng, Nộ, Khiên | Giơ tay gần lên, vòng sáng màu đạo cụ dưới chân. | Biểu tượng đạo cụ nổi trên đầu. | 300 ms. Bỏ chọn: ngược lại 200 ms. |
| Bị Băng | event `freeze` trúng | Phủ xanh, co người, dừng lắc đầu và nháy mắt. | Chuyển động phụ dừng. | Vào 200 ms. Vỡ băng: rung 150 ms rồi về. |
| Bay | event `teleport` | Khom 120 ms → bay theo quỹ đạo đạn → bẹp khi đáp 100 ms. | Tóc và mũ bay ngược hướng di chuyển. | Theo thời gian đạn. |
| Gục | HP về 0 | Ngã ra sau. Mặt "gục". Màu xám dần. | Vũ khí rơi xuống đất, mũ lệch. | 500 ms ease-in, xám dần 300 ms. |
| Rơi (SD-09) | event `fall` sau hố hoặc khi đi vào hố | Kéo dọc nhẹ khi rơi, bẹp 0,9/1,12 khi đáp. Rơi khỏi sân thì đi hết xuống dưới đáy màn. | | Trọng lực 1.800 px/s², 0,12–0,8 s, đáp 120 ms. Hạt nhân trễ 0,2 s sau chớp. |
| Nổ Hạt nhân (SD-07 D7) | event `blast` có `nuclear` | Khựng hình 80 ms, chớp trắng 90 ms, sóng xung kích tới đúng bán kính sát thương, cầu lửa, mây nấm. | Camera rung 9 px giảm dần. | Sóng 450 ms, cầu lửa 600 ms, mây 1,2 s, rung 350 ms. Giảm chuyển động: vòng tĩnh 600 ms, không rung. |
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
- Từ MB-13 (2026-12-10), súng cầm tay xoay quanh nắm tay của luật (`MatchRules.hold_fist`), và nòng trùng [điểm phóng](../rules/ballistics.md#điểm-phóng). Trên thân B, bắp tay và cẳng tay giữ độ dài vẽ, chỉ gập ở khuỷu (`StyleB.arm_joints`). Thân atlas cũ và rig chính diện vẫn kéo giãn tay (`ProfileArt.draw_arm`, `AvatarRig._reach_arm`) cho tới khi bỏ thân cũ (MB-5, MB-7).
- **Từ MB-18 P2 (2026-12-10), Pháo, Lựu Đạn, Sấm Sét giữ dáng cầm cố định** (`hold.pose` trong catalog): tay vẽ liền trong tờ thân cầm súng của áo (Phi công, Nhẫn Giả Gió; `StyleB.HOLD_GUN_SHEETS`, `draw_hold_gun`, ma-nơ-canh `fit/body_hold_gun*.png`), tay ngắn theo T1 (vai → nắm tay 0,45 H), vũ khí vẽ giữa thân và ngón (`BattleAvatar.fixed_pose`, `_draw_fixed_hold`), không ghép IK và không kéo giãn. Điểm phóng là `hold.launch_point`. Góc ngắm hiện ở [thước ngắm](hub-and-hud.md#thước-ngắm-cạnh-nhân-vật-mb-18). Đoạn MB-13 ở trên còn đúng cho năm ống gió và thân cũ tới khi chúng theo P2; khi đó bỏ `StyleB.UPPER_ARM`, `FOREARM`, `HOLD_*`.
- Chỗ tay cũ bị cắt được che bằng khớp vai dạng thanh màu tay áo, giống rig paper-doll thời Flash.
- Chưa có rung màn hình khi trúng nặng. Giảm chuyển động mới đọc `prefers-reduced-motion` trên bản web, chưa có nút trong game.
- Tạm bỏ hoạt ảnh thua riêng. Bên thua đã gục nên dùng tư thế gục.

| Trạng thái | Nguồn kích hoạt trong arena | Đã làm |
| --- | --- | --- |
| Đứng yên | Mặc định | Trận: vòng 3,6 s lắc đầu một lần, nháy mắt hai lần, không thở. Sảnh, Trang bị: hình chính diện đứng yên. |
| Đổi đồ | `_pick` ở màn Trang bị | Nhún 180 ms, mũ bật. |
| Di chuyển | Chân đổi tọa độ trong pha ngắm | Lắc bước 0,3 s, mũ xóc. |
| Chỉnh góc | Ghế đang ngắm | Đầu ngẩng theo góc, tay buông và đường ngắm chỉ hướng. |
| Tích lực | Bắt đầu giữ lệnh bắn | Nâng vũ khí theo góc, ngả ra sau theo lực và rung khi trên 90%. Hủy tích lực thì hạ tay. |
| Bắn | Sự kiện `launch` của mỗi phát | Giật thân 2,5 px, súng lùi 4 px, 70 + 200 ms rồi hạ tay, kể cả khi đạn còn bay. |
| Trúng nhẹ/nặng | Sự kiện `blast`, `lost` dưới/từ 150 HP | Lóe trắng 60 ms, đỏ dần, đẩy ra xa điểm nổ 4/8 px, mặt khóc 1,2 s, đầu run, mũ xóc. Không bẹp khung. |
| Đạo cụ, kỹ năng, Nộ | Chọn món, dùng kỹ năng, bật Nộ | Nhún và vòng sáng màu món dưới chân, 300 ms. |
| Bị Băng | `frozen` | Phủ xanh, dừng lắc đầu, nháy mắt và lò xo. |
| Bay | Sự kiện `teleport` | Khom 120 ms, bay theo cung, bẹp khi đáp 100 ms. Bóng chạy trên mặt đất. |
| Bắt đầu lượt | `active` đổi trong pha ngắm | Nhảy 4 px, 200 ms. |
| Gục | HP về 0 | Ngã ra sau 500 ms, xám dần, tay buông, mặt gục. |
| Thắng | Trận kết thúc, đối thủ hết máu | Nhảy lặp, mặt vui. |

**Kiểm tra:** `godot --headless --path . --script res://tests/avatar_layers.gd` kiểm tra mọi lớp phủ đúng một lần diện tích ảnh, mọi kiểu tóc còn hiện dưới mọi mũ và mọi tư thế vẽ được. `tools/capture-avatar-sheet.sh <png>` chụp tờ mẫu mọi món và tư thế trên màn hình ảo. Smoke test và kiểm thử đạo cụ vẫn chạy như cũ.

**Hiển thị vũ khí.** Sảnh, phòng, Túi, Cửa hàng và Nhân vật dùng tư thế tay buông dù ô vũ khí có món. Nếu ô trống, trận local dùng Ống gió Mây khi tích lực và bắn để minh họa phát cơ bản. Khi thiết kế thêm nhóm vũ khí, giữ chung mốc bắt đầu tích lực và sự kiện phát đạn, rồi chọn động tác và điểm cầm theo từng nhóm. Gunny PC có cả pháo, lu gạch và phi tiêu để tham khảo khi đặc tả các nhóm sau. [Danh mục vũ khí Gunny PC](https://gunnypc.vnggames.com/thuvien/gioi-thieu-28/vu-khi-trang-bi.html)

## 10. Mũ, tóc và ẩn đồ

Phân tích ngày 2026-12-02 theo yêu cầu "có nên ẩn tóc khi đội mũ" và "thêm cơ chế ẩn mũ, trang trí". [So sánh hiện/ẩn](../../screenshots/sd-11/phoi-do/an-mu-kinh.png) · [8 bộ phối](../../screenshots/sd-11/phoi-do/8-bo-phoi.png)

Trên model B, Tóc Nâu cúp và Vuốt xanh có lớp riêng cho hai góc và hai lớp tóc dưới mũ Phi công. Icon cắt từ lớp chính diện mà avatar dùng. [Tọa độ và vùng cắt chung](body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b)

<details>
<summary>Brief tạo hình tóc model B</summary>

Theo [prompt phụ kiện](../skills/skyline-equipment-art/prompts/accessory.md#phong-cách-b-vẽ-trên-ma-nơ-canh), dựng riêng từng góc trên ma-nơ-canh chuẩn, giữ điểm tham chiếu và kích thước đầu. Nâu cúp dùng nâu ấm, mái quét lệch và ôm gọn gáy. Góc ngang rút lọn phía xa lên trên mũi. Vuốt xanh có mái xanh đậm vuốt lên, gáy ngắn. Vùng che tai theo kiểu tóc. Dùng cùng gốc khi đặt lớp tóc và khi cắt theo vành mũ Phi công.

</details>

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

**Đã làm (SD-11, 2026-12-16).** `Rig.HIDEABLE` gồm mũ, kính, Set (`outfit`) và cánh. `Rig.hidden` chứa các ô người chơi muốn ẩn. `Rig.visible_art(slot)` trả về ảnh sau khi áp công tắc. Ẩn chỉ đổi hình, giữ chỉ số và Lực chiến. Mũ bị ẩn thì tóc không còn bị cắt.

- Công tắc là bốn ô tích Mũ, Kính, Set, Cánh ở khối Ẩn của Túi ([SD-15 Pha F](../plan/sd-15-bag-info-ui.md#f3--công-tắc-ẩn-sd-11)). Bấm là lưu ngay vào `hidden_slots` của hồ sơ.
- Ẩn Mũ không ẩn mũ đi kèm Set: Set là một thiết kế trọn bộ. Ẩn Set thì hiện áo, tóc, mũ, kính bên dưới; chưa mặc áo thì hiện áo mặc định.
- Cờ giữ cả khi ô trống, nên món mặc sau đó bị ẩn ngay.
- Áp cho Túi, thẻ Nhân vật, ghế Phòng chờ, chân dung HUD và nhân vật trong trận (`fighter_hidden` đi từ Phòng sang trận). Phòng thử đồ ở Cửa hàng không áp. Phòng Công bằng vẫn tôn trọng công tắc vì chỉ ảnh hưởng hình.
- Không cho ẩn áo và vũ khí.
- Test: `tests/bag_hide_slots.gd`.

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
| `weapon` | `root` | `muzzle` | Chuôi đặt trên nắm tay của luật, nòng trùng [điểm phóng](../rules/ballistics.md#điểm-phóng), giật khi bắn. Xoay theo góc chỉ với súng chưa có dáng cố định; Pháo, Lựu Đạn, Sấm Sét giữ nghiêng 9°/15°/15° |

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

## 13. Nghiên cứu góc nghiêng và nhịp đứng

Bản thử góc ¾ trong phần này đã được gỡ khỏi Túi. Preview hiện xem chính diện.

`_draw_mixed()` hiện thu ngang, nghiêng sprite qua phép biến đổi và dịch mặt. Cấu hình đó làm mắt, gò má, vai và giày đổi hình cùng lớp phẳng. Mục tiêu của bản mẫu mới là giữ khối đầu và thân, có phần gần và xa rõ khi quay. [Model sheet của Julio Robledo](https://www.clipstudio.net/how-to-draw/archives/164740)

- Vẽ từng hướng chính diện, ¾ và ngang từ cùng tờ mẫu. Lấy mốc ở đỉnh đầu, trục mắt, cổ, hai vai, eo và mặt đất. Góc ¾ thể hiện tự nhiên phần xa bị che. Vành mũ, quai, ve áo, hai tay và giày đi theo phối cảnh của từng hướng. Sảnh mặc định chính diện. Với món thiếu ảnh ¾, hiển thị góc chính diện cho đến khi có lớp được vẽ đúng góc.
- Bộ mặc có áo, quần và giày đồng bộ theo từng hướng. Set có ngoại hình toàn thân và ảnh dành cho từng hướng. Ưu tiên dựng một mẫu trước, đối chiếu cùng bộ phối ở Sảnh, Túi và tư thế đứng trong trận. [Tiêu chí Bộ mặc và Set](../plan/sd-11-equipment.md#đạo-cụ-bộ-mặc-và-set)
- Nhịp thử đứng yên khoảng 3,2 giây, khóa hai đế giày trên sàn, giới hạn thay đổi ở lồng ngực và vai. Chớp mắt nhanh, có khoảng nghỉ thay đổi. Chóp đuôi tóc đáp lại với độ trễ nhẹ. Khi thử đồ, viền ô chọn phản hồi ngay, thân đứng ổn định. Chọn Giảm chuyển động để xem hình tĩnh. [Natural Breathing Loops](https://www.animationmentor.com/blog/tutorial-animate-natural-breathing-loops/) · [Hoạt ảnh nhân vật vẽ tay của Disney](https://www.disneyanimation.com/process/hand-drawn-animation/)
- Đã vẽ lại chính diện và ¾ cho Set Bưu tá Mây nữ bằng ImageGen từ ảnh Set đã duyệt. Atlas chính diện có lớp đầu, đuôi tóc và hai tay riêng. Góc ¾ bật trong Túi khi mặc Set mẫu. Các mẫu thiếu ảnh riêng hiển thị chính diện. Ảnh duyệt `%TEMP%/skyline-review-v2/nhan-vat.png` dùng để đối chiếu mốc. Ảnh Godot ở `%TEMP%/skyline-revised-live-*-goc-34.png`.

## 14. Giữ bò sát đất và nằm bắn

**Đã duyệt thiết kế SD-05 · SD-11.** Sáu khung Phi công nam nhìn ngang gồm nằm úp chờ, bò nhịp A và B, rút súng qua vai, bắn và cất về lưng. Đầu chibi giữ tỷ lệ lớn, ngực và hông giữ thấp. Hai pha bò đổi tay chống và chân đẩy, giữ một Ống gió Mây trên dây đeo sau lưng. Khi bắt đầu tấn công, súng đi theo tay qua vai, phía lưng trống trong pha bắn, có chớp nòng và giật nhẹ rồi về đúng dây đeo. Ảnh tĩnh dùng để duyệt dáng, thứ tự chuyển động và điểm tiếp xúc. Nhịp bò chậm và thời lượng chuyển pha sẽ được kiểm tra trong Godot. [Tờ sáu khung đã duyệt](../../screenshots/sd-11/bo-sat-nam-ban-duyet.png)

**Bản thử 2026-12-03 chưa đạt nghiệm thu hình ảnh.** Bốn ảnh làm đối chứng cho sai lệch đầu, chân và vị trí đeo. Kiểm thử logic của đợt này đã chạy, còn hình ảnh cần dựng lại dựa trên [khung mẫu tối thiểu](#16-khung-mẫu-tối-thiểu-cho-trang-phục-trong-trận). [Phi công và Ống gió Mây](../../screenshots/sd-11/nam-ban-godot/phi-cong-ong-gio-may.png) · [Bưu tá Mây và Pháo](../../screenshots/sd-11/nam-ban-godot/buu-ta-may-phao.png) · [Trinh sát và Sấm Sét](../../screenshots/sd-11/nam-ban-godot/trinh-sat-sam-set.png) · [Thuyền trưởng và Tủ Thuốc](../../screenshots/sd-11/nam-ban-godot/thuyen-truong-tu-thuoc.png)

Tờ mẫu tạo bằng ImageGen từ tờ nghiên cứu Phi công Skyline. Chỉ dẫn dựng hình gồm góc ngang phải, giữ cùng nhân vật và một Ống gió Mây qua sáu khung, làm rõ chân gần gập ở nhịp B và nòng đi chéo qua vai ở khung rút. [Tờ nghiên cứu gốc](../../screenshots/sd-11/bo-sat-nam-ban-preview.png)

**Tư thế hiển thị.** Trong trận, mọi bộ hiện có dùng dáng nằm khi chờ, nhận lượt, ngắm, tích lực hoặc bị Băng. Khi nằm chờ, đầu chỉ lắc rất nhẹ theo nhịp thưa. Nhân vật hơi vươn phần thân trên lúc đạn rời nòng, rồi trở về dáng thấp. Sảnh, phòng và Túi dùng tư thế trình bày từng món. Mẫu Set có dáng riêng trong trận cần duyệt riêng.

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

### Ghi chú triển khai dáng đã duyệt

1. **Dựng khung nằm nhìn ngang bằng rig chung.** Đặt mốc mặt đất và nối cổ, vai, khuỷu, cổ tay, hông, gối, cổ chân theo tờ duyệt. Dựng dáng chờ và hai pha bò đổi bên với tay chống và chân đẩy chéo nhau. Lấy quãng đi thực để tiến pha rồi hạ về dáng chờ khi nhả hướng hoặc bị chặn. Dùng cùng rig khi đổi hướng. Kiểm tra các chi tiết bất đối xứng khi lật hình.
2. **Chuyển một vũ khí giữa neo lưng và neo cầm.** Khi chờ, chỉnh góc hoặc bò, vũ khí bám lưng và hai tay rảnh. Bắt đầu giữ lực thì dừng bò và đưa vũ khí qua vai. Tay cầm đi theo điểm nắm, tay còn lại chống sàn rồi đỡ vũ khí theo mẫu. Khi có sự kiện phóng đạn, chạy giật và chớp nòng theo góc đã khóa. Loạt nhiều phát giật theo từng lần phóng, cất sau động tác cuối. Khi hủy tích lực hoặc mất quyền tấn công, đưa vũ khí về lưng theo trạng thái trận. Phần hiển thị đọc điểm phóng và sự kiện từ luật; rig không điều khiển va chạm, quãng đi hoặc thời điểm phát đạn.
3. **Đổi trang phục bằng dữ liệu món.** Một ID Áo cung cấp toàn bộ hình từ cổ xuống và đi qua cùng các khớp, điểm cầm và hoạt ảnh ở mọi tư thế. Đội thiết kế vẽ hoặc xuất các lớp thân, tay gần/xa, bàn tay hay găng, phần dưới và giày theo mẫu chính diện và ngang. Áo theo dáng chuẩn chỉ cần thay các lớp hình. Tà dài, váy, giáp cứng hoặc cổ áo cao đến vùng đeo súng có thể cần lớp gần/xa, chỉnh hình theo pha hoặc độ lệch neo lưng có khai báo. Mũ, tóc và kính tiếp tục bám đầu. Set có thể thay đầu và thân, vẫn cấp đủ lớp cho cùng rig. Giữ ID và ánh xạ hồ sơ cũ trong lúc chuyển dữ liệu.
4. **Duyệt qua một lần đổi đồ thực.** Dùng cùng Phi công để đối chiếu tờ sáu khung rồi thay một Áo theo dáng chuẩn, một Áo có tà/giáp và một bộ phụ kiện đầu phối trộn. Xem chính diện trong Túi và cả hai hướng trong trận ở 960×540 và 640×360. Kiểm tay/chân chạm sàn, mắt đọc rõ, điểm cầm khớp, chi tiết tay áo hoặc găng còn nguyên khi bắn và luôn chỉ thấy một vũ khí. Kiểm hủy lực, bị chặn, hết quãng và loạt nhiều phát. Chạy `tests/avatar_layers.gd` và `tests/ui_smoke.gd` khi tích hợp.

## 15. Rà soát Áo trọn bộ và phụ kiện đầu

**SD-11 · Đề xuất thiết kế để duyệt.** Áo thay toàn bộ hình từ cổ xuống, gồm thân, tay áo, bàn tay hoặc găng, phần dưới và giày. Một ID Áo chọn đủ các lớp. Cổ, vai, khuỷu, cổ tay, hông, gối, cổ chân và mặt đất là mốc của khung. Cổ áo chồng nhẹ dưới cằm. Set là lớp ưu tiên có thể thay cả đầu và thân, giữ bộ phối bên dưới để khôi phục khi tháo.

- Hiện `Catalog.clothing_parts()` chọn áo, quần và giày, còn `_draw_mixed()` có thể đặt ảnh áo cũ lên thân trung tính. Dáng nằm xoay thân, tách chân theo vùng cắt và chuyển động theo nhịp bò. Đường vẽ vũ khí riêng thay tay áo bằng hình vẽ theo màu trong pha cầm. Chuẩn mới cần giữ tay áo, găng và cổ tay của đúng món trong toàn bộ động tác.
- Đồ đầu ở khung ghép dùng mặt và tóc chính diện, nhưng mũ/kính cũ được đưa vào khung chữ nhật riêng, bỏ qua neo và vùng che tóc trong danh mục cũ. Kính đi theo biến đổi mũ và dịch lên 3,7 đơn vị rig khi có mũ. Set dựng sẵn gộp đồ vào lớp đầu. Ba bản render bộ phối dùng đồ rời để thấy cách ghép hiện tại.
- Dùng chung dữ liệu bộ phối và bộ ghép lớp. Preview hiển thị chính diện. Trận chọn hướng chiến đấu và hoạt ảnh theo trạng thái trận. Mắt, tai, chân tóc, đỉnh sọ và gáy là mốc riêng theo mẫu đầu và hướng. Mũ có điểm đeo, tâm xoay, lớp trước/sau và vùng che tóc. Tóc có lớp mái, lớp sau và mốc buộc nếu cần. Kính đeo mắt bám cầu kính và tai, kính gác trán bám trán, kính tích hợp đi cùng mũ. Hai hướng trận dùng cùng mốc quy chiếu và xét chi tiết bất đối xứng.
- Dùng chung các động tác đứng, nằm chờ, bò, tích lực, bắn và hồi về. Tay áo đi theo tay tới điểm cầm, đầu và phụ kiện cùng đi theo đầu. Áo ôm dùng biến đổi chung. Tà áo, váy hoặc giáp cứng có lớp gần/xa và chỉnh hình riêng ở tư thế cần thiết. Ánh xạ ID cũ vào dữ liệu mới theo từng đợt sau khi đối chiếu hình.
- **Tiêu chí nghiệm thu.** Thay một Áo đổi đủ hình từ cổ đến giày, giữ đầu và đồ đầu đã chọn. Mũ, tóc và kính khớp mốc ở từng hướng hỗ trợ, đọc được mắt theo thiết kế, kính đeo mắt giữ vị trí khi đội hoặc tháo mũ. Kiểm tra một bộ phối trộn bằng cả preview và trận, hai hướng, gồm nằm chờ, hai pha bò, tích lực, bắn và hồi về, ở 960×540 và 640×360. Ở các pha chạm đất và cầm vũ khí, tay áo, bàn tay và giày phải khớp. Hồ sơ cũ, chỉ số, va chạm và điểm phóng đạn theo quy tắc hiện hành.

Gunny PC công bố Áo Học sinh và mắt theo ô riêng, Hoàng Phục có giáp nam và váy nữ, còn Áo dài/Nón lá là hình nhận diện trong Thế Giới Chiến. Hướng dẫn bắn có ảnh nhân vật sát bệ khi di chuyển và lấy lực. Các nguồn cho thấy cách phân vai trang phục và hình trên sân, còn quy cách cắt sprite và chuyển động của từng mẫu cần tư liệu trực tiếp. [Áo Học sinh](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/su-kien-20-11-mot-ve-di-tuoi-tho.html) · [Hoàng Phục](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/top-2013-cac-bo-trang-phuc-gay-bao-2013.html) · [Thế Giới Chiến](https://gunnypc.vnggames.com/su-kien-2020/gunny-ii-dai-chien-guild/the-gioi-chien-1641.html) · [Cách bắn](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/cach-ban.html)

## 16. Khung mẫu tối thiểu cho trang phục trong trận

**Đối chiếu SD-05 · SD-11.** Ảnh duyệt cho thấy đầu nghiêng nhẹ, một mắt, tai và má nối tự nhiên với cổ. Tóc, chụp tai và kính ôm cùng đường cong sọ. Trong bản thử, Phi công lấy đầu từ atlas ngang cũ, các mẫu còn lại dùng đường viền mặt vẽ bằng code và tóc chính diện đã cắt. Mũ/kính được đặt bằng khung chữ nhật cố định, kính gác trán đi theo đầu kể cả khi hình đang đeo trên mũ. Các lớp vì thế thiếu mốc tiếp xúc lấy từ ảnh duyệt. Chân trong bản thử được chia theo đường ngang quy ước từ sprite đứng rồi gập bằng góc quay. Điểm gối do vùng cắt quyết định, đế chân chưa có mốc tì riêng ở hai nhịp. [Ảnh duyệt](../../screenshots/sd-11/bo-sat-nam-ban-duyet.png) · [Đầu và phụ kiện hiện tại](../../equipment/avatar_rig.gd) · [Vùng cắt quần](../../equipment/wardrobe_art.gd)

### Tờ nguồn để đội hình ảnh tách lớp

Khởi đầu bằng một Phi công và Ống gió Mây. Dựng ba hình ngang phải ở khung 01, 02 và 03 trên cùng khổ ảnh, cùng đường sàn và cùng tỷ lệ đầu. Trục mặt đất làm gốc chung. Đánh dấu cổ, vai, khuỷu, cổ tay, hông, gối và đế giày. Tô gần/xa bằng hai màu tạm để kiểm danh tính của tay và chân qua hai nhịp. Đầu cổ có thể nhích trong phạm vi ghi trên tờ mốc. Trình bản ghép cạnh ảnh duyệt cùng tỷ lệ trước khi tách hình xuất game.

| Phần cần dựng | Lớp hình và điểm cần giao |
| --- | --- |
| Đầu ngang | Một đầu nền vẽ bám đường sọ, tai, mắt, má và cằm Phi công đã duyệt. Chốt mốc cổ để xoay đầu và mốc sọ, chân tóc, trán, mắt, tai để gắn phụ kiện. Dùng cùng đầu qua sáu khung, truyền chuyển động từ mốc cổ. |
| Tóc, mũ và kính | Tóc sau, mái trước, mũ sau nếu có chụp tai, mũ trước, kính hoặc chi tiết liền mũ. Vẽ vùng tóc bị mũ che và những đoạn tóc còn thấy dưới vành. Bản Phi công đầu tiên giữ kính trên mũ như một cụm. Bước thử tiếp theo dùng thêm một kính rời đeo mắt để kiểm cầu kính và gọng tai. |
| Áo từ cổ xuống | Thân/hông, tay gần, tay xa, chân gần, chân xa và đai sau lưng. Ở bản tối thiểu, dùng một hình chân gồm quần và giày cho từng bên ở từng dáng để giữ liền gối và đế. Tay gồm tay áo và bàn tay hoặc găng. Chỉ tách thêm đoạn theo khớp nếu một chi tiết cần đi riêng. |
| Vũ khí | Một sprite riêng và các điểm móc lưng, tay cầm, tay đỡ và miệng nòng. Khung rút và cất có vị trí trung gian qua vai để sau này giữ lộ mắt. Súng có thể đi trước tay đỡ và sau bàn tay gần ở cùng một khung, theo thứ tự lớp đã duyệt. |

Ảnh duyệt là ảnh ghép hoàn chỉnh. Khi tháo mũ, đổi tóc hoặc đưa tay ra trước, vùng da, tóc hay vai từng bị che cần vẽ bù trên lớp gốc. Cắt alpha chỉ dùng cho phần nhìn thấy rõ và giữ được viền. Preview chính diện có bộ lớp cùng ID món và mốc riêng theo đầu chính diện. Trận dùng bộ lớp ngang phải rồi lật toàn bộ mốc và lớp cho hướng trái. Đồ bất đối xứng có thể khai báo hình trái riêng.

### Quy tắc vai áo và vũ khí

- **Tay cầm chibi.** Vẽ một nắm tròn hoặc bầu nhẹ, một mảng màu có viền, gắn với cổ tay áo và chồng nhẹ lên tay cầm. Tay có thể khuất sau vũ khí. Dùng neo nắm để ghép lớp. Bỏ chi tiết từng ngón và mảnh ngón rời. [Luật hiển thị](../rules/architecture.md#tay-cầm-vũ-khí-của-nhân-vật-chibi)

- **Sprite Áo gốc.** Xuất thân từ cổ đến giày với cả hai vai và khớp tay nguyên vẹn. Vẽ đủ đường viền và chi tiết ở những chỗ vũ khí che trong ảnh mẫu. Giữ mốc cổ, hai vai và đường đế giày theo khung chuẩn. Cầu vai, giáp và dây đeo thuộc thiết kế áo có thể bất đối xứng theo mẫu duyệt.
- **Sprite vũ khí.** Xuất riêng để gắn vào neo lưng hoặc tay theo tư thế. Khi preview ẩn vũ khí, chỉ ẩn lớp vũ khí và giữ nguyên hình áo. Vùng che khi ghép phải giữ đủ đường viền vai ở trạng thái tháo vũ khí.
- **Cầm súng ở góc ngang 2D.** Khi nâng, ngắm, bắn, giật và hạ súng, tay gần máy quay nắm báng, tay xa khuất sau thân và súng. Khi súng đeo lưng, tay rời báng. Rig dùng lớp tay áo của trang phục đang mặc và lật tư thế khi đổi hướng. [Quy tắc và prompt vũ khí](../skills/skyline-equipment-art/prompts/weapon.md#quy-tắc-tay-cầm-súng-ở-góc-ngang-2d)
- **Nghiệm thu mỗi mẫu Áo.** Đối chiếu sprite gốc với render chính diện trong Túi, lấy tâm cổ làm mốc. Kiểm cả hai đường vai và chi tiết cầu vai với vũ khí ẩn, ở 960×540 và 640×360. Trong trận, kiểm cùng bộ ở hai hướng, nhất là lúc vũ khí rời vai và lúc cất về lưng. Đối chiếu các khác biệt hai bên với mẫu duyệt.

### Chốt nhịp và điều kiện ghép vừa

- **01 nằm chờ.** Ngực/hông thấp, hai cẳng tay ở trước, súng sau lưng. **02 nhịp A.** Tay gần vươn, tay xa tì, chân xa co đẩy, chân gần duỗi. **03 nhịp B.** Tay xa vươn, tay gần tì, chân gần co đẩy, chân xa duỗi. Đây là quy ước triển khai để làm rõ các phần khuất trong ảnh. Kiểm hai khuỷu, hai gối và đế đang tì bằng mốc riêng. Chuyển pha theo quãng đi thực, kiểm cả đoạn chậm giữa hai tư thế và lúc về nằm chờ.
- **04–06.** Sau khi ba dáng trên khớp, thêm rút, bắn và cất. Tay gần đi theo mốc cầm. Tay xa tì khi bò và khuất ở góc ngang cầm súng. Mốc vũ khí và điểm tiếp xúc có thể đổi theo tư thế, còn hình nòng tại phát bắn khớp điểm phóng của mô phỏng.
- **Khi thêm món.** Một món khai báo khung đầu hoặc thân và hướng nhìn tương thích, lớp, mốc đeo, vùng che và biến thể theo dáng nếu có. Mũ kiểm khít sọ và chừa vùng mắt. Tóc tuân vùng trống dưới vành. Kính liền mũ mặc cùng mũ, kính gác trán bám trán, kính đeo mắt bám cầu kính và tai. Với mũ/kính cùng chiếm một vùng, món khai báo quy tắc ưu tiên hoặc dùng lớp thay thế đã duyệt. Tà áo, giáp cứng và tóc dài có thể cần hình bổ sung khi bò hoặc rút vũ khí.
- **Mốc nghiệm thu.** Trình ba khung Phi công cạnh tờ duyệt và một vòng bò chậm có ký hiệu gần/xa. Sau đó đổi riêng một Áo, rồi thử tóc trần, thêm mũ, thêm kính, tháo mũ, và lật hướng. Chỉ nhân ra bộ khác sau khi thấy đầu khớp tỷ lệ, đế đang tì không trượt hay xuyên, mũ/kính giữ điểm tiếp xúc trong chuyển động, và mắt đọc được ở 960×540 lẫn 640×360. Kiểm thử hình học dùng mốc đo từ tờ duyệt độc lập với dữ liệu neo của món.

### Bản thử đổi Áo, Tóc và Kính trong Godot

`tools/wardrobe_pose_preview.gd` vẽ chồng các lớp thực, dùng một đầu ngang và cùng mốc qua nằm chờ, bò A và bò B. Tờ so sánh có bộ gốc và ba hàng lần lượt đổi Tóc, Kính hoặc Áo. Tờ mốc lắp ghép đổi cả ba ô và lật cùng bộ phối sang hai hướng. Bản thử dùng đầu không đội mũ để thấy rõ tiếp xúc của tóc và kính. Đây là công cụ duyệt riêng, chưa nối vào trận. [Tờ đổi từng món](../../screenshots/sd-11/thu-ghep-tu-the/doi-trang-phuc.png) · [Điểm lắp ghép và lật hướng](../../screenshots/sd-11/thu-ghep-tu-the/moc-lap-ghep.png)

- **Áo** thay trọn bộ từ cổ đến đế, gồm thân, tay áo, tay hoặc găng, quần và giày. Một ID Áo có một hình thân cho mỗi tư thế. Đặt tâm cổ áo lên mốc nối đầu và đế tì lên đường sàn. Bản thử dùng cùng tỷ lệ ngang cho hai Áo và căn cao độ theo hai mốc đó. Khi vẽ atlas sản xuất, xuất hình cùng khổ, tỷ lệ và hệ mốc để giữ đường nét của món.
- **Tóc** đặt theo đỉnh sọ; mỗi kiểu có thể khai báo tỷ lệ và độ lệch riêng, với vùng cho mắt và tai. **Kính** khai báo tâm tròng và điểm gọng qua tai. Khung thử dùng hai điểm này để tính phép gắn và kiểm alpha tại tâm tròng. Kiểm thêm vùng mặt và viền tóc bằng ảnh đã ghép. Các mẫu mũ, vùng che tóc do mũ và các pha rút, bắn, cất súng là các ca duyệt tiếp theo.
- Hai atlas nguyên bản tạo bằng ImageGen dựa trên tờ sáu khung đã duyệt. Chỉ dẫn atlas Áo là hai bộ Phi công và Chỉ huy không đầu, không phụ kiện, mỗi bộ có ba dáng cùng tỷ lệ và chân đổi bên. Chỉ dẫn atlas đầu là một đầu ngang trơn, hai kiểu tóc tách da, hai gọng kính trong suốt và một Ống gió Mây tách riêng. [Atlas Áo](../../art/equipment/profile/atlas-ao.png) · [Atlas đầu và phụ kiện](../../art/equipment/profile/atlas-dau.png)

### Bản tùy biến với ba mẫu mỗi nhóm

Mở bằng `godot --path . --script res://tools/wardrobe_pose_preview.gd`. Bốn ô đổi độc lập trên cùng đầu, có ba tư thế tĩnh và hai hướng. Ô Mũ có thêm lựa chọn Tháo mũ. Khi đội, mũ giới hạn vùng tóc lộ dưới vành. Kính đeo mắt vẫn bám mắt và tai, kính gác trán đi liền Mũ Phi công. [Ba mẫu mỗi nhóm](../../screenshots/sd-11/thu-ghep-tu-the/mau-avatar.png) · [Ma trận phối mũ, tóc và kính](../../screenshots/sd-11/thu-ghep-tu-the/kiem-mu-toc-kinh.png) · [Giao diện 960×540](../../screenshots/sd-11/thu-ghep-tu-the/tuy-bien-960.png) · [Giao diện 640×360](../../screenshots/sd-11/thu-ghep-tu-the/tuy-bien-640.png)

| Nhóm | Ba mẫu |
| --- | --- |
| Áo, trọn bộ từ cổ xuống | Phi công, Chỉ huy, Trinh sát |
| Tóc | Nâu rối, Xanh vuốt, Bạc xéo |
| Kính | Tròn vàng, Vuông xanh, Góc tím |
| Mũ | Phi công, Bưu tá, Chỉ huy |

Hai atlas bổ sung tạo bằng ImageGen tích hợp. Chỉ dẫn atlas Áo lấy ba dáng hàng Phi công làm mốc cho bộ Trinh sát xanh rêu, gồm cổ áo, tay/găng, quần và giày. Chỉ dẫn atlas phụ kiện lấy đường cong của mẫu đầu ngang làm chuẩn cho ba mũ nhìn phải, tóc bạc xéo và một kính tím chừa trong suốt ở lòng tròng. [Atlas Trinh sát](../../art/equipment/profile/atlas-ao-trinh-sat.png) · [Atlas phụ kiện](../../art/equipment/profile/atlas-phu-kien.png)

Xác minh dữ liệu bằng `godot --headless --path . --script res://tools/wardrobe_pose_preview.gd -- --verify`. Để chụp, truyền hai đường dẫn PNG tuyệt đối cho hai tờ mẫu, hoặc bốn đường dẫn để xuất thêm giao diện ở 960×540 và 640×360. Chạy trong [màn hình ảo](../workflow/screen-capture.md). Điều kiện duyệt avatar là cổ nối liền, đế tì đúng sàn, mắt đọc được, vành mũ ôm tóc, thay riêng một ô giữ nguyên các ô còn lại và lật đúng toàn bộ lớp ghép. Bản này kiểm ba dáng chọn tay. Lượt gameplay kiểm tiếp chuyển động bò và rút, bắn, cất.

### Rà prompt tham chiếu Gunny PC

VNG xác nhận Nón, Tóc, Áo, Kính là các nhóm thời trang có thể phối và lưu trong Túi. Ba kiểu lưu là ba bộ phối ưa thích, độc lập với giới hạn ba mẫu mỗi nhóm của demo Skyline Duel. Bản Ảo Hóa cho chọn từng món hiển thị khi thi đấu và giữ thuộc tính của đồ đang mặc. Tài liệu công khai mô tả hành vi người chơi. Cấu trúc atlas, skeleton, lớp che tóc và cách biến dạng khớp của client Gunny PC chưa được xác minh. Nằm úp, bò A/B và mang Ống gió sau lưng theo tờ tư thế Skyline Duel. [Phụ kiện Thời Trang](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/huong-dan-phu-kien-thoi-trang-gunnypc.html) · [Ảo Hóa Trang Phục](https://gunnypc.zing.vn/su-kien/phien-ban-moi-dai-tiec-sinh-nhat-16-tuoi/ao-hoa-trang-phuc.html) · [Cách bắn](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/cach-ban.html)

- Dùng cùng ID và bộ phối đã lưu. Icon, chính diện trong Túi và nhìn ngang trong trận là ba mục đích sử dụng tài nguyên. Chọn cách xuất ảnh theo góc nhìn và điểm neo. Bước gameplay đầu giữ `Profile`, `Catalog` và lớp mô phỏng trận, rồi cho Set và đồ rời dùng cùng quy tắc chọn lớp ngoại hình. Áo thay toàn bộ từ cổ xuống. Set phủ cả đầu và thân bằng ID riêng. Khi không mặc Set, Mũ, Tóc và Kính đổi từng món.
- Giữ rig và atlas hiện có để thử một Phi công với Ống gió. Đầu nhìn ngang dùng các mốc từ bản phối, Áo dùng hình theo tư thế khi xoay sprite đứng làm sai hình, tay gần và xa cần lớp riêng ở các pha cầm vũ khí. Bổ sung dữ liệu vùng che theo Mũ, vị trí đeo và thứ tự lớp theo hướng hoặc tư thế, cùng điểm đeo, nắm, đỡ và đầu nòng của vũ khí. Vị trí phóng và thời điểm phát đạn do luật trận quyết định. Thử skeleton biến dạng cho trang phục phức tạp sau khi một mẫu cho thấy lợi ích cụ thể.
- Duyệt bằng công cụ phối hiện có. Kiểm một bộ mặc xuyên suốt sáu pha theo hai hướng ở kích thước chơi, đổi riêng từng ô và kiểm hủy tích lực, trúng đòn, Băng và Bay theo phạm vi các trạng thái đã chạy. Thêm kiểm dữ liệu theo mẫu, tư thế và mốc bắt buộc. Khi thiếu hình trận, báo thiếu ngay trong preview và dùng hình mặc định hợp lệ nếu hồ sơ cũ cần hiển thị. Giữ ba mẫu mỗi nhóm cho demo. Công cụ nhập/xuất đầy đủ, tóc dài, tà áo, cánh, pet và Ảo Hóa ngoại hình là các hạng mục riêng.

### Tích hợp ba mẫu vào Túi và trận

`equipment/profile_avatar_art.gd` dùng chung vùng ảnh, mốc trên đầu ngang và quy tắc che tóc với công cụ phối. Đầu chính diện lấy từ `wardrobe_faces.png`. Hai atlas bổ sung tạo bằng ImageGen tích hợp. Chỉ dẫn cho atlas chính diện là ba hàng Phi công, Chỉ huy và Trinh sát, mỗi hàng gồm thân không đầu, tóc, kính và mũ tách rời. Bản sửa vai đã duyệt thay vùng thân của ba Áo bằng sprite đã vẽ bù trong atlas chính diện. Godot vẽ trọn vùng thân theo mốc cổ và đế giày. Phần vai phục hồi dùng ImageGen tích hợp với ba thân gốc làm tham chiếu. Chỉ dẫn yêu cầu bỏ ống gió, phục hồi dây đeo và đường vải của Phi công, cầu vai vàng của Chỉ huy và đường may vai của Trinh sát, đồng thời giữ hướng dây chéo. Bản ghép lấy phần vai mới và giữ lại hình thân gốc, mốc cổ cùng mốc đế. Icon lấy từ vùng áo hoặc phụ kiện đã đo. [Ảnh duyệt vai áo](../../screenshots/sd-11/sua-vai-ao/so-sanh-vai-ao.png)

Chỉ dẫn cho atlas cầm vũ khí là thân nằm bỏ tay, tay áo trên và cẳng tay có bàn tay nắm cho mỗi bộ. Hai đoạn tay được đặt theo vai, khuỷu và điểm nắm của hoạt cảnh hiện có. [Chính diện](../../art/equipment/profile/atlas-chinh-dien.png) · [Cầm vũ khí](../../art/equipment/profile/atlas-cam-vu-khi.png)

Hai nhịp bò chọn theo quãng đường thật và đổi khung theo nhịp. Tay cầm vũ khí chuyển về điểm đeo khi hồi sau phát. Tờ chi tiết đọc từ trái sang phải, hàng trên gồm nằm chờ, bò A và bò B, hàng dưới gồm rút, bắn và cất. Ba bộ đã lưu qua Túi rồi được tải sang sân Bến Mây. [Kế hoạch và danh sách món tái sử dụng](../plan/sd-11-equipment.md#áo-trọn-thân-và-phụ-kiện-dùng-chung-giữa-túi-và-trận)

Khi cân lại tỷ lệ áo, giữ đế giày trên cùng đường sàn rồi tăng bề ngang vai và chiều cao thân. Chính diện dịch đầu và cả lớp phụ kiện theo cổ áo. Góc ngang dùng mốc nối đầu và cổ áo riêng, kéo theo vùng che tóc, điểm vai và điểm đeo vũ khí. Thêm nét mũi và miệng trên lớp mặt để dùng chung giữa ba Áo, cả hai hướng nhìn và các pha trong trận. [So sánh ba mẫu](../../screenshots/sd-11/can-lai-ao-co/so-sanh-avatar.png) · [Cận cảnh gameplay](../../screenshots/sd-11/can-lai-ao-co/01-sau-pha.png)

## 17. Đối chiếu trang phục và hoạt ảnh DDTank 4.1

Đọc client Flash của `pnkl1999/DDTank41` tại `7fcb552`. Kết quả mô tả cách client yêu cầu tài nguyên và chạy hành động từ mã nguồn. Chưa chạy client Flash hoặc đối chiếu toàn bộ ảnh trang bị trên máy chủ tài nguyên.

### DDTank 4.1 ghép và diễn hoạt thế nào

- **Trang phục.** Các bộ nạp ảnh dùng cùng `Style` và `Colors`, lấy lớp theo ID mẫu. Đường dẫn có biến thể `icon_*`, `show.png` và `game.png`, cùng lựa chọn nam/nữ theo mẫu. Tóc có biến thể theo kiểu đội mũ. Client trận ghép các lớp từ áo, mặt, tóc, kính và mũ. Set có nhánh bitmap thường và thấp máu. Cánh và hoạt ảnh vũ khí chạy như `MovieClip` riêng. [Đường dẫn ảnh](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/manager/PathManager.as#L194-L259) · [Bộ nạp ảnh sảnh](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/ShowCharacterLoader.as#L25-L63) · [Bộ nạp ảnh trận](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/GameCharacterLoader.as#L51-L92)
- **Biến thể màu.** `BaseLayer` tải các lớp ảnh khai báo trong `Property8`, sau đó áp màu lên các lớp có giá trị tương ứng trong `Colors`. Một mẫu có lớp nhận màu có thể dùng chung hình cho nhiều phối màu. Mẫu đổi phom cần hình áo theo các tư thế mà lớp áo xuất hiện. Số hình gốc do họa sĩ vẽ cho từng mẫu chưa xác định được từ mã bộ nạp. [Nạp và tô màu lớp](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/BaseLayer.as#L79-L154)
- **Khung hình.** `GameCharacter` đọc ô 114 × 95 px trong lưới 3 hàng × 13 cột. Các hành động chọn ô theo chuỗi chỉ số. `WALK` và `WALK_LACK_HP` dùng năm chỉ số 1–5, mỗi chỉ số lặp hai nhịp. Các trạng thái đứng, thấp máu, trúng đòn, bắn và ném có chuỗi riêng. Lưới 39 ô là bố cục bộ hiển thị, số hình riêng cần vẽ cho mỗi món phụ thuộc vào lớp và hành động liên quan. [Kích thước lưới](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/GameCharacter.as#L271-L290) · [Cắt ô](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/BaseCharacter.as#L274-L289) · [Chuỗi hành động](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/GameCharacter.as#L35-L85)
- **Di chuyển.** Client nhận phím trái/phải hoặc A/D. Trong lượt, client tìm điểm bước hợp lệ trên địa hình, cập nhật vị trí, phát vòng `walk`, rồi gửi vị trí theo nhịp và khi dừng. Năng lượng giảm theo quãng dịch ngang với hệ số của client. Gặp mép không có mặt đứng, action chuyển sang xử lý rơi. Máy khách khác dùng `PlayerWalkAction` để diễn bước tới vị trí nhận được. [Đi cục bộ](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/SelfPlayerWalkAction.as#L46-L120) · [Năng lượng](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/model/LocalPlayer.as#L189-L198) · [Đi từ vị trí đồng bộ](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/PlayerWalkAction.as#L66-L108)
- **Bắn.** Client gửi điểm phát, lực và góc. Khi nhận sự kiện bắn, nó chạy `PrepareShootAction` rồi `ShootBombAction`. Loại đạn chọn nhánh rút súng hoặc chuẩn bị ném, tiếp theo là bắn hoặc ném, rồi cất. Clip vũ khí đồng bộ nhãn `start`, `shot`, `end`. Action trình diễn tạo đạn từ dữ liệu phát bắn nhận được. [Gửi phát bắn](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GameLocalPlayer.as#L371-L403) · [Chuẩn bị](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/PrepareShootAction.as#L71-L90) · [Bắn và cất](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/ShootBombAction.as#L49-L116)

### Bộ hình cần giao cho một áo Skyline Duel

| Phần | Hình và mốc cần chuẩn bị |
| --- | --- |
| **Túi và sảnh** | Thân chính diện từ cổ đến giày, đủ hai vai, tay và chân. Có ảnh hoặc vùng cắt làm icon. Dựng bản ghép mặc thử cùng đầu, tóc, mũ, kính đang có. |
| **Thân trong trận** | Ba dáng nhìn ngang phải gồm nằm chờ, bò A và bò B. Giữ chung đường sàn và mốc cổ. Đánh dấu vai, khuỷu, cổ tay, hông, gối và điểm tì giày. Vẽ bù các vùng sẽ lộ khi tay và vũ khí đổi chỗ. |
| **Tư thế cầm vũ khí** | Một thân nằm dành cho ngắm và bắn, cùng lớp tay áo trên và cẳng tay/bàn tay tách đủ để ghép tay gần và tay xa. Giữ điểm nắm và vai qua rút, giữ lực, giật và cất. |
| **Đồ đầu, phụ kiện và vũ khí** | Với áo lẻ, dùng lại đầu và các món đang mặc. Nếu thiết kế thêm món, giao lớp trước/sau, điểm neo và vùng che tương ứng. Vũ khí riêng cần điểm đeo, nắm, đỡ và miệng nòng. Bản lật hướng dùng chung hình trừ khi họa tiết hay cấu tạo lệch bên cần hình riêng. |

Ba dáng đất và thân cầm là **bốn hình nguồn của thân trong trận** theo pipeline hiện có. Rút, giữ lực, bắn giật và cất là các pha cần duyệt trong bản chạy. Góc ¾ hữu ích để duyệt concept hoặc mở rộng nếu có yêu cầu. Kiểm cả hai hướng, ít nhất hai bộ phối có và không mũ, và độ đọc ở 960×540 lẫn 640×360. Với món bán hoặc có chỉ số, brief cần tên/ID, bộ nam hoặc nữ, màu và chi tiết chính, chỉ số và giá. [Mẫu brief áo](../skills/skyline-equipment-art/prompts/outfit.md) · [Quy trình duyệt](../workflow/asset-requests.md)

Với áo cùng phom, có thể dùng các hình thân đã căn làm mẫu để đổi màu hoặc họa tiết trên từng hình nguồn. Áo có vai giáp, tà hoặc váy đổi đường viền như Tù trưởng cần chỉnh vùng nhìn thấy ở từng dáng. Cổ, điểm gắn tay, phụ kiện đầu, logic vũ khí và phép xoay theo dốc dùng chung. Bản local còn cần khai báo mẫu trong `ProfileArt.KITS`, khai báo các vùng ảnh và mốc của atlas, rồi kiểm bộ quần/giày tương ứng qua `Catalog.playable_loadout()`. Thêm mục vào catalog đơn lẻ chưa đủ để dùng hình mới trong trận. [Bộ hình và mốc](../../equipment/profile_avatar_art.gd) · [Bộ lọc áo và bộ phối](../../equipment/catalog.gd#L94-L126) · [Brief Tù trưởng](shirt-chieftain-brief.md)

**Luồng đang chạy.** Skyline Duel chỉ cho bò khi ngắm, trước khi giữ lực. Lớp luật kiểm tra mặt đỡ và vật cản, trừ thể lực theo quãng dịch hợp lệ. Rig chọn nhịp bò theo quãng thực đi được. Giữ bắn đưa vũ khí từ điểm đeo qua vai đến tay, nhả gọi luật phát đạn. Sự kiện `launch` bật giật và hiệu ứng ở đúng ghế bắn. Loạt còn viên giữ vũ khí sẵn sàng, hết thì cất. Điểm xuất phát đạn lấy từ lớp luật. [Luật đi và bắn](../../battle/match_rules.gd) · [Đấu nối sự kiện](../../battle/arena.gd) · [Rig trận](../../equipment/battle_avatar.gd)

### Dáng nửa và quỳ khi ném (MB-21)

Vẽ từ sau ra trước theo thứ tự vật đeo lưng, tay xa, thân, vật cầm, tay gần, ngón, hiệu ứng tay rồi đầu. Gốc cổ đặt lại theo dáng, đầu vẫn dùng lớp tóc, kính và mũ đang mặc. Lu Gạch đòn thường đeo lu sau lưng và cầm viên gạch. Đòn Pow giữ cả lu trên tay. Búa Minotaur, Boomerang và Pháo ở tay trong lúc lấy đà, ẩn khi ném và hiện lại lúc thu tay.

Trong hai khung lấy đà quỳ, mặc định vật cầm ở dưới lớp đầu để giữ rõ mặt. `hold.hand.kneel_over_head` có thể đưa vật cầm lên trên đầu, còn `kneel_wind_up_grip` đặt điểm cầm riêng. Dáng nằm vẫn đọc `over_head`. Vũ khí đeo có thể ghi đè `kneel_back_mount` và `kneel_back_angle`. Lu Pow dùng điểm bám riêng trên ảnh lu ở dáng nửa để giữ tay tại tâm nắm V3. Vệt vung và vệt chém tím dịch theo chênh lệch mốc ném hai dáng. [Số đo MB-21](body-size-chuan.md#dáng-quỳ-mb-21)

Khi chạm đất, `AvatarRig.GROUND_SINK` hạ thân, đầu, tay và vũ khí **2,0 đơn vị dọc theo pháp tuyến dốc**. Bóng dùng điểm tiếp đất gốc. Thân bay hoặc đang rơi giữ độ cao hoạt ảnh. Vùng va chạm, chân theo luật, HP, huy hiệu và vùng chặn thước ngắm giữ mốc cũ. [Điểm phóng theo dốc](../rules/ballistics.md#điểm-phóng)

Đo alpha thân Phi công ở ngưỡng 50% trên Cầu Vồng hai ghế (dốc ±12,91°), Sân Thượng và Bến Mây (bệ phẳng). Số âm là phần ảnh chìm qua mép đất, tính bằng đơn vị trận.

| Sân | Điểm thấp nhất, nằm/quỳ tại 2,0 | Điểm thấp nhất, nằm/quỳ tại 0,75 | Khe trung vị, nằm/quỳ tại 0,75 |
| --- | --- | --- | --- |
| Cầu Vồng, hai ghế | −1,09 / −1,30 | 0,18 / −0,03 | 1,07 / 0,46 |
| Sân Thượng và Bến Mây | −1,94 / −2,19 | −0,69 / −0,94 | 0,06 / −0,44 |

Mức 2,0 vẫn dùng theo brief. Có thể thử mức chung 0,75 để giữ phần chìm dưới 1 đơn vị. Ở mức này dáng nằm trên Cầu Vồng còn hở trung vị 1,07 đơn vị, vượt mục tiêu 0,5.

## 18. Nhân vật trên dốc Cầu Vồng

Ở bản mở màn trước khi sửa, phần thân nằm ngang trong khi mặt vòm nghiêng. Tại hai vị trí xuất phát, chân luật ở `y = 330`, bề mặt ngay tâm ở `y = 333`. Lấy bề mặt ở hai điểm cách tâm 30 đơn vị cho chênh khoảng 15 px, tương ứng dốc khoảng 14°. Hộp chặn đi tựa vào mặt cao nhất trong bề rộng 28 px. Hình thân dài hơn vùng đỡ đó, nên phần về phía dốc thấp thấy hở. [Hình học Cầu Vồng](../../battle/duel_map.gd) · [Mặt đỡ trong luật trận](../../battle/match_rules.gd) · [Biến đổi nhân vật](../../equipment/avatar_rig.gd)

Kích thước nhìn thấy còn tùy đường vẽ. Các bộ nam có ảnh nhìn ngang riêng qua `ProfileArt` dùng hệ số 0,24 và mốc cổ/đế theo atlas. Các bộ phối ngoài danh sách đó, gồm bộ nữ, đi qua rig ghép chung. Cả hai dùng cùng hitbox **28 × 42** trong luật. So kích thước từ dáng, tâm cổ và vùng alpha khi cùng điều kiện phối. Ô **114 × 95** của DDTank là kích thước khung atlas, cần biết phần ảnh hữu hình và tỉ lệ lúc vẽ mới đối chiếu được kích thước trong trận. [Điều kiện chọn atlas](../../equipment/profile_avatar_art.gd) · [Hai nhánh vẽ](../../equipment/battle_avatar.gd) · [Khung DDTank](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/GameCharacter.as#L271-L286)

| Cơ chế | DDTank 4.1 | Skyline Duel trước khi sửa |
| --- | --- | --- |
| **Đứng và đi trên dốc** | Khi đổi vị trí, client lấy mẫu đất hai bên quanh chân rồi xoay container nhân vật theo `calcObjectAngle()`. Đi qua action bước; gặp mép thì chuyển action rơi. [Xoay nhân vật](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GamePlayer.as#L551-L558) · [Lấy mẫu đất](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/phy/object/PhysicalObj.as#L127-L199) · [Đi và rơi](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/SelfPlayerWalkAction.as#L64-L120) | Đã đi lên vòm và cập nhật độ cao theo mặt đỡ, giữ nhịp bò bằng quãng đi thật. Hình thân, tay và điểm tì chưa lấy độ dốc tại vị trí đứng. |
| **Ngắm và bắn** | Client tính `calcBombAngle()` từ độ nghiêng thân và góc súng, rồi gửi góc đã tính. Thân và clip vũ khí chạy pha chuẩn bị, bắn/ném và thu. [Góc bắn](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/model/LocalPlayer.as#L237-L240) · [Gửi góc](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GameLocalPlayer.as#L393-L402) · [Pha bắn](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/ShootBombAction.as#L49-L116) | Góc bắn theo phương ngang của sân. Hiện đã có rút khi giữ lực, giật theo sự kiện `launch` và cất sau loạt. Với bộ dùng atlas nhìn ngang, bước chuyển sang thân cầm hiện đổi hình nguồn ở ngưỡng rút, đồng thời dùng tỷ lệ ngang riêng. Đây là chỗ cần đo độ nhảy của cổ/tay khi thu nhỏ hoặc lên dốc. |

### Mặt đỡ trong bản local

Luật lấy bảy điểm quanh chân từ địa hình hiện tại. Trên mặt dốc đều, luật căn đáy hộp trúng đạn 28 × 42 theo đường dốc và giữ đáy trên các cột va chạm. Rig atlas và rig ghép lớp dùng cùng gốc và độ nghiêng đó. Vết cắt làm dữ liệu mặt đỡ được tính lại. Gặp mặt đỡ gián đoạn hoặc bậc đột ngột, luật dùng tư thế ngang tại chân. Hộp chặn đi và Bay vẫn dùng kích thước và luật leo bậc 7 px hiện hành.

Thân, tay, đồ đầu và đồ đeo xoay cùng gốc mặt đỡ. Đích tay khi bắn được đổi từ tọa độ sân về tọa độ rig sau khi xoay và lật hướng, nên nòng vẫn chung điểm với đường ngắm và đạn, còn nhịp bò vẫn tính theo quãng đi thật. Các bộ mới cần duyệt riêng tỷ lệ hữu hình, nhất là chiều dài phần thân và độ cao đầu. [Luật trận](../../battle/match_rules.gd) · [Rig trận](../../equipment/battle_avatar.gd)

### Dùng chung hoạt ảnh cho trang phục mới

DDTank 4.1 dùng chung logic **đi, chuẩn bị, bắn hoặc ném, thu vũ khí**. Thay đồ vẫn chạy dãy khung của cùng action vì các lớp bitmap tuân theo lưới khung chung. Vũ khí có đoạn hoạt ảnh riêng, đồng bộ với nhân vật ở các mốc `start`, `shot`, `end`. Nhờ vậy thêm trang phục tương thích chủ yếu là làm đúng hình cho các khung. Một kiểu hành động mới hoặc bộ có dáng khác chuẩn vẫn cần thêm hình, mốc và kiểm tra xuyên lớp. [Dãy khung nhân vật DDTank](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/GameCharacter.as#L43-L75) · [Chuẩn bị](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/PrepareShootAction.as#L71-L91) · [Bắn và thu](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/ShootBombAction.as#L49-L116)

Với Skyline, cùng rig thì một áo mới chỉ cần hình đúng tư thế và quy cách gắn. Nếu dựng rig mới, giữ chung đầu vào **mặt đỡ, hướng nhìn, quãng đi, góc ngắm theo sân, điểm phát và sự kiện phóng đạn**. Mỗi rig cung cấp các mốc **gốc tì đất, cổ, vai, khuỷu, hai tay, chỗ đeo lưng** và thứ tự lớp. Khi đó rig tự đổi đích tay từ tọa độ sân về xương, còn áo đổi hình và vùng che. Tay áo hoặc tà dài có thể cần lớp hoặc khung riêng. Cấu hình trang bị hiện tại vẫn chọn atlas qua danh sách bộ phối và dùng hình thân riêng khi rút vũ khí, nên rig mới cần khai báo và thử tương thích với các món cũ. [Khung mẫu tối thiểu](#16-khung-mẫu-tối-thiểu-cho-trang-phục-trong-trận) · [Danh sách bộ phối atlas](../../equipment/profile_avatar_art.gd) · [Bộ lọc trang bị trong bản local](../../equipment/catalog.gd)

### Hoạt ảnh tay ném dùng chung

Gunny 4.1 có dãy khung bitmap chung cho chuẩn bị ném `SHOWTHROWS`, ném `THROWS` và thu tay `HIDETHROWS`. Client ghép các lớp nhân vật theo chỉ số của dãy khung. Loại đạn chọn ném hay bắn, clip vũ khí đồng bộ qua `start`, `shot`, `end`. [Khung ném](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/GameCharacter.as#L49-L65) · [Ghép khung khi chạy](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/GameCharacter.as#L293-L325)

Lựu Đạn dùng tay gần để lấy ở hông, đưa tay về sau lấy đà rồi ngắm. Vật ném chuyển sang tay khi tay tới hông. Lúc `launch`, tay ở đúng điểm phát trong tọa độ sân. Tay trống theo đà rồi hạ về điểm chống đất, hoặc trở lại tư thế sẵn sàng nếu loạt còn phát. Tay xa giữ điểm chống. Nhả nhanh vẫn bắn ngay và bắt đầu từ tư thế nhả. Các mảnh tay, cẳng tay, mốc gắn và hình thân lấy từ bộ áo đang mặc. Pháo vẫn dùng hai điểm nắm và đỡ, còn Phi Tiêu và nhóm hộp dùng cách ra đòn hiện hành. [Động tác và điểm nhả](../../equipment/battle_avatar.gd) · [Cách tính khuỷu](../../equipment/profile_avatar_art.gd#L238-L255)

Nghiệm thu SD-11 gồm Lựu Đạn với Phi công và Trinh sát, hai hướng trên Cầu Vồng, nhả nhanh trên sân phẳng và đối chứng cầm Pháo. Lúc `launch`, viên đạn khớp bàn tay hoặc miệng nòng. Cẳng tay giữ nối với khuỷu và tay áo che đúng lớp.

### Cất vũ khí khi nghỉ

Trong Gunny 4.1, cuối cú đánh chuyển sang `HIDEGUN` hoặc `HIDETHROWS` và gọi nhãn `end`. Bộ điều khiển ẩn clip khi rời hành động bắn, và đầu lượt cho nhân vật về `standAction` rồi gỡ clip. Skyline áp dụng cùng thứ tự ra đòn, thu tay, về tư thế nghỉ. Sau khi ném, tay trống hạ về đất và món đeo hông hiện lại ở tư thế nghỉ. Pháo giữ chuyển động thu về chốt đeo lưng của Skyline. [Pha thu vũ khí](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/ShootBombAction.as#L76-L116) · [Dọn clip đầu lượt](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GamePlayer.as#L918-L929)

### Đứng yên và trúng đòn trong trận (MB-16)

Người dùng chốt ngày 2026-12-10: bỏ thở, hoạt ảnh trong trận chỉ phân biệt còn sống hay đã gục và giống nhau cho mọi nhân vật; máu thấp không có dáng hay mặt riêng. Khung vẽ sẵn (thân, đầu B, atlas) chỉ được dời, xoay và co đều; không co giãn không đều ở bất kỳ trạng thái nào. `tests/avatar_layers.gd` kiểm tỷ lệ trục của khung B khi đứng yên, bò, trúng nặng, bạo kích và cầm vũ khí.

DDTank 4.1 làm cùng cách: `STAND` là vòng 90 khung (3,6 s ở 25 khung/giây), thân đứng một khung, lắc đầu một lần (khung 6→9→6) và nhắm mắt hai lần; mỗi nhân vật bắt đầu ở chỉ số ngẫu nhiên. Mất máu gọi `CRY`: 30 khung (1,2 s), ba khung khóc luân phiên, không biến dạng thân. [Dãy khung](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/GameCharacter.as#L31-L83) · [Chọn dãy khi hết vòng](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/GameCharacter.as#L293-L368) · [Khóc khi mất máu](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GamePlayer.as#L639-L650)

- **Đứng yên.** Vòng 3,6 s lệch pha theo ghế (`phase`). Lắc đầu bắt đầu ở 0,6 s, dài 0,64 s: hai nhịp qua lại, biên độ tối đa 0,1 rad quanh cổ, vào và ra êm. Nháy mắt ở 2,36 s và 3,36 s, mỗi lần 0,24 s. Không lắc đầu khi đang cầm vũ khí hoặc bị Băng; không nháy khi đang khóc, bị Băng hoặc bật Giảm chuyển động.
- **Trúng đòn.** Thân trượt theo mặt đất về phía bị đẩy (khoảng 3 px với đòn nhẹ, 6 px với đòn nặng), đầu ngửa ra sau, nháy trắng rồi màu đau. Mặt khóc giữ 1,2 s sau mỗi lần trúng (khung `cry` của đầu B, mặt đau của atlas và rig ghép lớp), đầu run 7 nhịp/giây, biên độ 0,035 rad tắt dần. Bạo kích đẩy mạnh hơn đòn nặng 1,4 lần. Đang cầm vũ khí thì thân atlas không trượt, để tay rời vẫn nằm đúng trên báng.
- **Hướng chính diện** (Phòng chờ, Trang bị) chỉ nhận dời và xoay của gốc thân (`AvatarRig.front_actor`).

[Đứng yên và trúng đòn](../../equipment/avatar_rig.gd) · [Áp vào thân nằm](../../equipment/battle_avatar.gd) · [Mặt đau trên atlas](../../equipment/profile_avatar_art.gd) · [Kịch bản chụp](../../tools/captures/sd11_dung_yen_trung_don.gd)

### Tỷ lệ nhân vật và sân

| Mốc so | Gunny 4.1, Cầu Vồng 1021 | Skyline Duel, Cầu Vồng |
| --- | --- | --- |
| Kích thước sân trong hệ tọa độ luật | 1500 × 825, đọc từ hai số đầu trong `fore.map` và `dead.map` | 1440 × 810 từ SD-12 GM-11, trước đó 960 × 540 |
| Khung nhìn logic | 1000 × 600, camera cuộn và có zoom | 960 × 540, camera cuộn từ GM-11 |
| Hộp va chạm người chơi | Hộp mặc định phía server 30 × 30, rộng 2,0% sân | Hộp 28 × 42, rộng 1,9% sân (2,9% trên sân cũ) |

Render riêng bộ Phi công nằm chờ với Lựu Đạn trên nền trong suốt, tỉ lệ 1:1 và ẩn bóng, có vùng ảnh hữu hình khoảng 67 × 45 px. Ô 114 × 95 của Gunny chứa cả vùng trong suốt, nên cần ảnh client cùng tư thế và mức zoom để so chính xác phần nhân vật nhìn thấy. Tỷ lệ hộp theo chiều rộng sân đã khác. Sân Skyline hẹp hơn so với người chơi, nên thu sprite riêng chỉ đổi cảm giác nhìn, còn đổi tầm bò và tầm bắn theo bề rộng sân là một thay đổi cân bằng. GM-11 chọn mở rộng sân và giữ cỡ nhân vật. [GM-11](../plan/sd-12-gunny-mechanics.md#gm-11--sân-rộng-camera-lực-tuyến-tính-và-bản-đồ-nhỏ-10-ô) [Header sân 1021](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Fighting.Service/bin/Debug/net48/map/1021/fore.map) · [Cách giải mã header](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Maps/Tile.cs#L89-L103) · [Hộp người chơi Gunny](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L414-L419) · [Camera Gunny](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/map/MapView.as#L169-L196) · [Sân Skyline](../../battle/duel_map.gd) · [Hộp Skyline](../../battle/match_rules.gd)

## Prompt tách lớp NV1

<details>
<summary>Áo Tay đua, Áo Cổ động viên, phụ kiện và tóc sau NV1</summary>

### NV1 · Prompt tách lớp cổng B

Các nguồn PNG được dựng bằng ImageGen tích hợp từ concept NV1 đã duyệt và NV0e V3. Hai mẫu nối cổ được ghép bằng script từ các lớp này.

### Áo và đạo cụ

Edit the referenced approved Skyline Duel concept drawings into a two-column transparent game sprite extraction proof, 1536x1024 canvas. LEFT column: faithfully reproduce the entire seated red/black male rider body from the first reference, including gloves and the whole red naked motorcycle round light / exposed engine / wheels, no head no hair no glasses no helmet. Retain a short skin neck, back of neck and visible top of collar. RIGHT: faithfully reproduce the complete jumping female cheer body from the lower-left of second reference, with the cream/teal/coral top and pleated skirt with shorts, both pom-poms, socks and shoes; remove her head and both long hair layers entirely, leave only a short neck and no detached pixels from the hair. Match pose, equipment silhouette, outfit color and size relationships, no identity or design changes. Two separate objects centered in their respective halves with a completely empty transparent gutter and a 35 pixel transparent outer clearance. Real transparent RGBA background, no ground shadows, no letters, no borders, no templates; every pixel around the solid objects transparent. The two neck sockets are level vertically and centered above their torsos; important that no part of the head remains. These are avatar clothing layers.

### Phụ kiện và Mặt

Create a transparent 3-column by 2-row sprite sheet with 6 separate objects for THIS exact approved original Skyline Duel racing and cheerleader character. Precise front-on appearance matching reference, with generous transparent gutters, no text, no background. Top row left: only chestnut undercut FRONT hair including swept-up crown, amber highlights and very short cropped side hair, transparent face opening, no skin and no eyes. Top center: only the front-on charcoal black wraparound sunglasses, neutral reflection, complete both lenses and arms, no skin nor hair. Top right: only the helmet depicted in first reference, frontal black and crimson fullface helmet with dark opaque visor and small gold wing badge, no hair or neck, true red/black rather than teal. Bottom left: only detached female cheerful open mouth with upper white teeth, pink tongue and dark mouth interior, no skin. Bottom center: one flat teal star sticker for cheek, no face. Bottom right: one flat coral heart sticker for cheek, no face. True alpha background. No stand, no cast shadow, no lines separating panels. Top three head accessory silhouettes large within each cell with gutters; bottom three centered. This is PNG sprite extraction, not character illustrations.

### Tóc sau nữ

Transparent PNG of a single BACK HAIR layer for the exact front-facing chestnut long wavy female chibi from the given original Skyline Duel NV0e V3 reference. The output is ONLY the hair that falls BEHIND her body: a single continuous warm copper hair curtain, moderately wide shoulder-length waves on both sides, attached at the upper head behind the ears and ending just below the shoulders. Keep the outer outline and color of her long default hair, slim at temples and widening into two flared curls. Paint the center and side under the arms as uninterrupted hair (there will be a separate body in front). There must be zero face, neck, skin, ears, clothing, shoulders, arms, bangs, eyes, stickers or props in the layer, and no cutout slots for arms or clothing. True alpha around the one silhouette. Warm medium chestnut and gentle orange highlights, same smooth thick stylized illustrated game contour as source. No canvas graphics, labels, or background. Output is a compositing layer, dark copper, not a new haircut.

</details>

## Prompt Set trọn

<details>
<summary>Set Cầu Thủ · dáng Chạm bóng (SD-11, cổng A và B 2026-12-18)</summary>

### Set Cầu Thủ · ImageGen tích hợp

Một lớp trọn `set_soccer_striker.png` cắt theo alpha từ `set.png` đã duyệt, không tách món. Bản đủ của cả hai dáng ở [PROMPTS.md](../../captures/2026-12-18/set-idol-chien-tuong/out/PROMPTS.md#sd-11--set-cầu-thủ--cổng-a).

#### Phác 1 · Chạm bóng

```text
Chibi game avatar, big head small body, full character in a dynamic action pose, matching the attached approved
Idol set for line weight, face style, eye style and shading. Dark brown outlines that follow the material, thicker
outer outline than inner lines, flat cel shading with two to three tones, light from the upper left, medium saturation.
Whole character inside a 1200x1800 canvas, lowest foot contact on one ground line, head the same size as the
attached default character.
No text, no numbers, no letters, no logos, no sponsor marks, no cast shadow on the background, no speed lines,
no loose light effects. Solid #00ff00 background for keying; never use that green on the character.
Original design: must not resemble any real person, club, national team kit, or existing game character.

The first attached PROJECT reference is the approved Idol line and color style only. The second PROJECT reference is the default male avatar for head size and chibi proportions only. Draw an all-new original male soccer striker, not either attached character. Full-body clean 2D hand-drawn game sprite, isolated and surrounded by uninterrupted solid flat pure green. Use crisp thin warm material-colored contour ink like the examples (about 8–10 px on a 1200px-wide final sheet), with thinner interior lines. Use large expressive brown eyes and broad facial shapes matching the project, soft rounded cheeks, furrowed brows, and small open shouting mouth. Short swept-back chestnut hair in a few large spikes. A clearly white sports headband across forehead with small fabric tails streaming behind. Blue short-sleeved crewneck football shirt, exactly TWO clearly separated bold diagonal white fabric bands running parallel from shoulder to opposite hip, white neck and sleeve cuffs, single plain golden yellow captain armband above one sleeve cuff. White football shorts with blue binding. High blue socks with shin guards. Burnt orange football cleats with dark stud soles, no marks. Classic black pentagon and white football. Original blue and orange color blocking, broad folds, limited 2-3 color value steps, intentional polished anime expression. No labels or decorations. Generous margin, especially horizontally. Show all limbs. Skull excluding swept hair and ears is roughly 30% of the height of the grounded figure, very chibi. Fixed flat camera three-quarter view, ZERO perspective foreshortening that makes the kicking boot huge.

OPTION 1, BALL CONTACT. Facing toward the viewer's RIGHT in three-quarter view. Both eyes clearly visible. Lean upper body slightly back toward left, curl both eyebrows, shouting. The foot planted near the lower center has a slightly bent knee and its full orange sole is at the lowest ground baseline. Other leg extends clearly diagonally down and right from the hips, in front of the body and apart from the support leg. TIP of that orange kicking boot visibly touches left edge of the ball, which is near lower right and no lower than the support shoe. Two legs anatomically clean and separate. Two arms out for balance with hands distinct, leading arm toward the right and trailing arm to the left, safely within the margins. Make the right-going diagonal kick unmistakable.
```


#### Chạm bóng · Bỏ đường sàn

```text
Edit this exact artwork without redrawing the character. Erase only the straight brown horizontal ground line under the boy and ball. Replace the line with the same solid #00ff00 green around the artwork, including the space between the grounded orange shoe and the ball and the sections to the left of the shoe and right of the ball. Preserve every contour of the ball and the dark studs under the grounded orange shoe, so both bottom silhouettes are clean, complete and separate from the background. Keep the exact pose, position, canvas size, illustration style, spacing, full appearance and details, especially the contact between the extended orange cleat and ball. No baseline, no ground, no shadow, pure solid green for extraction.
```


#### Hai dáng · Nới sọc áo

Dùng từng ảnh đã sửa ở bước trên để nới hai sọc trắng và mảng lam giữa chúng. Hai ảnh kết quả là phác nguồn của các tờ duyệt.

```text
Make a localized edit to the supplied original game sprite, changing only the two parallel white diagonal sash stripes on the blue jersey. Keep the entire remaining illustration as pixel-identical as possible, including the pose, outlines, hair, expression, framing, bright green backing, boots and ball. The two diagonal white stripes should remain in the same backslash direction from upper left to lower right, but make the WHITE stripes each approximately 1.6 times as broad and the royal BLUE gap separating them approximately 2 times as broad. This is a bold three-band pattern, so it stays distinct in a tiny game icon. Keep the center of the group of bands near where it currently is, and keep them following the shape and cel shadows of the jersey, gracefully clipping each stripe only at an existing jersey seam. Do not add any stripe or marking to anything else. Pure green background, no baseline, no ground or shadow.
```

</details>
