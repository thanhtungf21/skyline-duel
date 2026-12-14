# Brief: thiết kế bóng bay thưởng đạo cụ trong trận

Người dùng muốn có bóng bay thưởng đạo cụ trong trận 1v1. Quả bóng hiện tại trên sân Cầu Vồng quá to, che đạn và nội dung trận, lại chỉ là hình nền, không có tác dụng. Đợt này thiết kế lại hình bóng và trình cơ chế để duyệt. **Chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/`. Mọi kết quả ghi vào `captures/2026-12-14/bong-bay-thuong/out/`.

**Qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.
1. Cổng A · Concept: đủ các tờ ở mục 3. Sửa theo góp ý cho tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A đã duyệt.

## 1. Đọc trước

- `docs/design/bong-bay-thuong-dao-cu.md`: hiện trạng, cách DDTank41 làm, cơ chế đề xuất, các điểm chờ chốt
- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/skills/skyline-item-icon/SKILL.md`: biểu tượng đạo cụ trong bóng phải đọc được ở 19 px, cùng bộ icon `art/items/illustrated/`
- `battle/rainbow_art.gd` (`_balloon`): bóng trang trí hiện tại, để so
- `docs/rules/health-and-skills.md` mục Đạo cụ: các món có thể thưởng
- Ảnh trận để đặt thử: chạy `tools/capture-script.sh res://tools/captures/sd11_sam_set_hien_trang.gd` (Bến Mây) và `res://tools/captures/sd11_phao_sam_set_pow.gd` (Cầu Vồng)

Tham khảo DDTank41 (`7fcb552`) chỉ để học cách làm: hộp 30×30 lơ lửng trên đường bay cũ, nhặt khi đạn bay xuyên qua, có skin theo mùa (hộp vàng, đèn lồng). **Không chép hình, tên, bố cục của DDTank hay Gunny.**

## 1b. Ảnh tham khảo hộp thưởng Gunny/DDTank

Học kích thước, độ đọc và nhịp hoạt cảnh. Không chép hình.

| Mục | Nguồn (DDTank41 `7fcb552`, clone tại `../DDTank41`) | Ghi chú |
| --- | --- | --- |
| Hộp đứng yên | `Source Flash/FlashSV1/ui/vietnam/swf/game.swf`, lớp `asset.game.simpleBoxPicAsset` (ảnh nhiều khung, `setFrame` chọn skin) | Căn giữa khung va chạm 30×30 |
| Hoạt cảnh nhặt | cùng `game.swf`, lớp `asset.game.pickBoxAsset` (xóa sau khi chạy xong) | Kèm tiếng `018` |
| Hộp hồn | `asset.game.GhostBox1…`, `asset.game.GhostBoxDie` | Chỉ để so, chưa dùng |
| Mã | `Source Flash/src/game/objects/SimpleBox.as` (`creatMovie`, `die`, `setCollideRect`), `Game.Logic/Phy/Object/Box.cs` | Khung 30×30, hộp hồn 16×16 |

Ảnh đã xuất, đã ghi vào [sổ ảnh tham chiếu](../../../tham-chieu/README.md): `tham-chieu/sd-07/hop-thuong-gunny/01…04` (xem từng tệp trước khi vẽ).

Số đo và nhịp đo được từ ảnh (nguồn `gameii.swf`, không phải `game.swf`):

| Mục | Gunny/DDTank | Dùng cho Skyline |
| --- | --- | --- |
| Hộp là gì | Rương mở màu vàng đỏ, không phải bóng bay. Các skin theo mùa: chuông Noel, bánh ú, đèn lồng. | Skyline vẽ **bóng bay riêng**, chỉ học cỡ và nhịp, không chép rương |
| Cỡ hình | Hộp vàng 58×54 px, rương đỏ 50×50 px, khung va chạm 30×30. Hình to gần **gấp đôi** khung va chạm (≈ 1,9×). | Cỡ hình trên sân đề xuất 30–44 px, khung nhặt 30×30. Concept ghi số đo chốt |
| Xuất hiện | 32 khung: ~14 khung đầu sao lấp lánh nở rộng, vầng sáng trắng phồng dần che kín, rồi rương hiện ra từ vầng sáng; 18 khung sau nhấp sáng viền vàng liên tục. | Pha nở tại chỗ của phương án A: tia sáng → vầng sáng → bóng hiện. Nhấp sáng viền làm pha lơ lửng |
| Nhặt | `pickBoxAsset` 19 khung, tờ 200×186 px, to hơn hộp ≈ 3,4×. | Vụ nổ to hơn bóng, nhưng giới hạn trong vùng không che HUD |
| Hiệu ứng phụ | `boxEffect` 3 khung 87×69 px. | Tham khảo tia sáng |

Chỉ học bố cục nhịp, cỡ, thứ tự lớp sáng. Không chép hình ảnh rương, chuông, đèn lồng.

## 2. Món

| Mục | Bóng bay thưởng |
| --- | --- |
| Tên, `id` dự kiến | Bóng thưởng, `reward_balloon` |
| Vai trò | Vật phẩm lơ lửng trên sân. Đạn bay xuyên qua thì người bắn được 1 lần dùng miễn thể lực của một đạo cụ (+1, +2, ×3, +20%, +30%). |
| Cỡ trên sân | Khung nhặt 30×30, giống Gunny/DDTank (`Box.cs` `Rectangle(-15,-15,30,30)`, hình căn giữa khung). Bóng đường kính khoảng 22 px; cả dây và hộp treo ≤ 30–44 px cao. Đo lại theo ảnh tham khảo ở mục 1b rồi ghi số đo chốt. Nhân vật 28×42 để so. |
| Đọc được | Nhận ra ngay là vật nhặt được, khác hẳn mây và trang trí nền. Thấy rõ trên cả 5 sân: trời sáng Cầu Vồng, Bến Mây, Sân thượng, Tàu trời, Đền Gió. |
| Phong cách | Khớp style-lock của dự án: viền tối khoảng 1,5 px màn hình ở 1080p, khối màu phẳng có một mảng sáng, cùng tông với icon đạo cụ đã có |
| Sửa món cũ? | Bóng trang trí trên Cầu Vồng: đề xuất thu nhỏ ≤ 12 px bán kính và đẩy lên cao khỏi tầm bay, hoặc bỏ. Trình cả hai cách. |

## 3. Cổng A · Concept (`out/concept/`)

| Tờ | Nội dung |
| --- | --- |
| A1 · Hình bóng | 3 phương án hình (ví dụ bóng tròn có hộp quà treo, bóng kèm dù nhỏ, bóng hình ngôi sao). Mỗi phương án ở cỡ lớn ×4 và cỡ trận ×1, nền trời sáng và nền tối. |
| A2 · Trạng thái | **Đã chốt phương án A.** Xuất hiện: nở tại chỗ (scale 0 → 1,15 → 1 trong ~280 ms, easing out-back, vòng sáng lan rồi tắt, 4–5 khung). Lơ lửng: nhún 2–3 px, chu kỳ ~1,6 s, dây đung đưa nhẹ, **đứng yên, không trôi theo gió**. **Không có** hết hạn, nhấp nháy hay bay đi: bóng tồn tại đến khi có người nhặt, như Gunny gốc. |
| A3 · Bị nhặt | Đạn xuyên qua: bóng nổ, biểu tượng đạo cụ bay vào ô trên thanh đạo cụ, chữ "+ <tên món>", ô đạo cụ sáng viền vàng khi đang miễn thể lực. 4–5 khung. |
| A4 · Đặt trong trận | Ảnh trận 960×540 và 640×360 trên Cầu Vồng và Bến Mây, có cả nhân vật và đường đạn, cạnh ảnh bóng trang trí hiện tại. Đo và ghi rõ bóng mới chiếm bao nhiêu px so với nhân vật. |
| A5 · Bản đồ nhỏ | Chấm bóng trên bản đồ nhỏ, phân biệt với chấm người chơi |
| A6 · Cơ chế | Một tờ sơ đồ: chỗ sinh (điểm trên đường bay lượt trước, cách người ≥ 120 px, cách đất ≥ 60 px), khung nhặt 30×30, đạn xuyên qua, thưởng, tồn tại đến khi có người nhặt. Ghi các điểm chờ chốt trong tài liệu thiết kế. |

Yêu cầu chung:
- Nhãn, thước, số đo vẽ đè bằng script, không để AI tự vẽ chữ số.
- Biểu tượng đạo cụ trong bóng (nếu có) dùng lại icon `art/items/illustrated/`, không vẽ icon mới.
- Không vẽ đè lên vùng HUD.

**Dừng ở đây**, trình người dùng các tờ A1–A6 và chờ duyệt.

## 4. Cổng B · Bản nháp ingame (`out/ingame/`)

Chỉ làm sau khi cổng A được duyệt:
- Sprite nền trong suốt tách từ concept đã duyệt: bóng, các khung nổ, chấm bản đồ nhỏ.
- Dựng thử trong Godot bằng một kịch bản chụp trong `out/ingame/`. Không sửa `battle/` hay `ui/`; vẽ chồng lên ảnh trận từ kịch bản có sẵn.
- Chụp 960×540 và 640×360 trên Cầu Vồng và Bến Mây. Ghi chỗ lệch so với concept.

**Dừng**, trình và chờ duyệt. Claude tích hợp luật (`battle/match_rules.gd`) và hình sau khi người dùng chốt cơ chế.

## 5. Cổng A đã duyệt, sửa rồi làm cổng B

Cổng A duyệt ngày 2026-12-14 với các quyết định: dáng **Giọt tím** 22×40 px, sinh 35%, bảng thưởng +1/+2/×3/+20%/+30%, **bỏ** bóng trang trí Cầu Vồng. Làm theo thứ tự:

1. **Sửa concept** (cùng thư mục `out/concept/`, dựng lại bằng `dung_to.py`):
   - A4 ô "SO CỠ ×3": hộp quà đang tách khỏi bóng và không có dây. Vẽ nguyên hình như A1 (bóng, dây, gói liền).
   - A4 ở 640×360 (bóng ≈15×27 px) và sân tối, sân tím (Sân thượng): thêm ảnh cắt ×1 trên Bến Mây, Sân thượng, Tàu trời để chứng minh độc được. Nếu bóng chìm, đề xuất chỉnh (viền sáng mảnh hoặc đổi tông tím) và vẽ lại A1 cho bản sửa.
   - A5: dấu bóng gần màu chấm P2. Đổi màu hoặc thêm viền để khác hẳn P2, thử ở 7×7 px (640×360).
   - A4: bỏ phương án "thu nhỏ bóng trang trí" khỏi các tờ chính, chỉ giữ ảnh so sánh hiện tại và bỏ.
2. **Cổng B** theo mục 4, dùng Giọt tím đã sửa. Làm đủ sprite nền trong suốt (bóng, các khung nở, các khung nổ, dấu bản đồ nhỏ), kịch bản chụp trong `out/ingame/` và ảnh 960×540, 640×360 trên Cầu Vồng (đã bỏ bóng nền) và Bến Mây. Hoạt ảnh nở tại chỗ phải đúng A2: 280 ms, tia → vầng sáng → bóng, vượt 1,15 rồi 1,00. Lơ lửng nhún ±2,5 px mỗi 1,6 s, khung nhặt đứng yên.
3. **Dừng** sau cổng B, trình người dùng và chờ duyệt. Không sửa `art/`, `battle/`, `ui/`, `equipment/`.


## 6. Sửa cổng B sau lượt rà 2026-12-14

Cổng A giữ nguyên, không sửa concept. Bản nháp cổng B chưa duyệt. Sửa bốn mục dưới đây trong `out/ingame/` (và `out/source/` nếu phải chụp lại nền), rồi dựng lại bằng các lệnh ở mục Dựng lại của `out/ingame/README.md`. Phạm vi như cũ: không sửa `art/`, `battle/`, `ui/`, `equipment/`.

1. **Lỗi chặn: ảnh nhận thưởng Bến Mây chụp sai lượt.** `render/ben-may-960-nhan-thuong.png` chụp lúc HUD đã sang lượt P2: có đồng hồ 20, nút "Bỏ lượt" và chữ "Đến lượt P2!". Dòng "+ Tăng sát thương 30%" đè lên chữ "Đến lượt P2!". Ô +30% viền vàng hiện trên HUD lượt P2, trong khi người bắn là P1.
   - Chụp lại nền ở mốc nhận thưởng (khoảng 420 ms sau khi đạn vào khung), **trước khi đạn chạm tháp và trước khi chuyển lượt**. Nếu đạn chạm tháp sớm hơn 420 ms, giữ trận ở lượt P1 (chặn chuyển lượt trong kịch bản chụp nguồn), không đổi điểm bắn.
   - Kiểm cả bản 640 và hai sân: ảnh nhận thưởng phải là HUD lượt P1, không có banner đổi lượt, không có chữ nào khác đè lên dòng thưởng.
2. **Vầng sáng mốc 118 ms trông như vết tối.** Trong `sprites/xuat-hien.png` (cột 3) và lớp `tia-va-vang.png`, đĩa sau thân bóng là màu xám mờ, trên nền trời đọc thành bóng tối. Đổi sang màu kem sáng (tông `#FFF4CF`), mờ dần ra mép (gradient tỏa tròn) hoặc trộn cộng sáng trong Godot. Trên nền trời xanh, vầng phải sáng hơn nền. Giữ nguyên nhịp 280 ms và thứ tự tia → vầng → thân.
3. **Vụ nổ quá nhỏ và xỉn màu.** Trong `sprites/bung-no.png`, vòng nổ chỉ khoảng 40 px ở 960×540, ngang cỡ bóng. Từ khung 3 trở đi, vòng vàng mờ thành xám, và ở mốc 55 ms trên tờ B2 gần như không thấy.
   - Phóng vòng nổ lớn nhất lên **36–44 px ở 960×540** (khoảng 1,6–2 lần bề ngang bóng), tia lấp lánh vươn xa hơn vòng.
   - Giữ màu vàng và tím bão hòa đến khung cuối. Chỉ giảm alpha, không pha xám, không trộn về màu nền.
   - Vẫn kết thúc ở 120 ms. Vụ nổ không chạm vùng HUD ở cả hai cỡ.
4. **Viền vàng ô thưởng quá mảnh.** Viền ô +30% chỉ khoảng 1 px, ở cỡ 1× khó thấy. Icon trong ô vẫn tối như ô bị khóa.
   - Viền vàng **2 px** ở 960×540 kèm quầng sáng vàng nhẹ 2–3 px ra ngoài ô.
   - Icon trong ô đó sáng lên bằng màu gốc, không bị làm tối. Các ô khác giữ nguyên.
   - Kiểm lại ở 640×360 xem viền còn thấy rõ không.

Sau khi sửa:
- Dựng lại tờ B2 và tám ảnh trận ở `render/`, cùng các ảnh cắt `render/moc/` bị ảnh hưởng.
- Cập nhật `out/ingame/README.md`: ngày, mục "Khác với concept" và một mục "Sửa sau lượt rà 1" ghi bốn thay đổi kèm số đo mới (cỡ vòng nổ, độ dày viền, màu vầng sáng).

**Dừng** sau khi sửa. Trình lại cổng B cho người dùng và chờ duyệt. Chưa tích hợp.
