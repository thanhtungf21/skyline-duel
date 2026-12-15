# Bóng bay thưởng đạo cụ

Rà ngày 2026-12-14. Tài liệu này ghi hiện trạng, cách DDTank41 và gunny-online làm, cơ chế đã chốt cho Skyline và brief giao vẽ. **Đã tích hợp 2026-12-14** sau khi duyệt cổng B, xem [mục Tích hợp](#tích-hợp-2026-12-14). Luật chi tiết ở [Bóng thưởng](../rules/health-and-skills.md#bóng-thưởng-sd-07-q7).

## Hiện trạng trong Skyline

Phần này ghi hiện trạng trước khi tích hợp. Ba quả bóng trang trí đã bỏ. **Trước đó Skyline chưa có bóng bay thưởng.** Ba quả bóng trên sân Cầu Vồng chỉ là hình nền, vẽ trong [`battle/rainbow_art.gd`](../../battle/rainbow_art.gd) (`_draw_back`, `_balloon`). Đạn bay xuyên qua và không có gì xảy ra.

| Bóng | Tâm (tọa độ trang trí 960×540) | Bán kính trên sân (×1,5) | Cao cả dây và hũ |
| --- | --- | --- | --- |
| Vàng | (236, 196) | 33 px | khoảng 140 px |
| Hồng | (694, 160) | 24 px | khoảng 100 px |
| Xanh ngọc | (812, 250) | 16,5 px | khoảng 70 px |

Nhân vật rộng 28 px, cao 42 px. Bóng vàng rộng gấp 2,4 lần người và nằm ngay tầm bay của đạn, nên che đạn và vệt (xem `captures/2026-12-14/sam-set-hien-trang/` của phiên trước, ảnh `01-thuong-bay`). Người chơi dễ tưởng đây là vật phẩm nhặt được.

## DDTank41: hộp thưởng trong trận

Repo [`7fcb552`](https://github.com/pnkl1999/DDTank41/tree/7fcb55290e4c7aabd6887d3c1ccd2621b5080924). Đường dẫn bắt đầu từ `Game.Logic/`.

| Mục | Cách làm | Nguồn |
| --- | --- | --- |
| Khi nào sinh | Mỗi lần đổi lượt, chỉ khi lượt trước gây sát thương (`CurrentTurnTotalDamage > 0`). Tỉ lệ và vật phẩm lấy từ bảng rơi trong cơ sở dữ liệu theo loại phòng. | `BaseGame.CreateBox` L692, `DropInventory.BoxDrop` L51 |
| Số lượng | Ngẫu nhiên 1–2 hộp. Có trần `số người + 2` nhưng mã đặt sai chỗ nên thực tế không chặn. | `BaseGame.CreateBox` |
| Vị trí | Lấy mẫu đường bay của các phát bắn lượt trước, mỗi 0,4 giây một điểm, rồi xáo trộn và đặt hộp lơ lửng tại đó. Hộp luôn nằm ở chỗ đạn bay tới được. | `SimpleBomb.StartMoving` L560-566 |
| Thời gian tồn tại | Không giới hạn, đến khi có người nhặt | `Box.LiveCount` không dùng |
| Cách nhặt | **Đạn bay xuyên qua hộp**, không phải vụ nổ. Đạn không dừng lại. Người bắn được thưởng, kể cả khi bắn bằng +1/+2 hay ba tia. | `Box.CollidedByObject`, `Living.PickBox` L1524 |
| Phần thưởng | Đạo cụ trận vào túi trận 3 ô (không lưu sau trận), hoặc vàng, xu, danh vọng. Túi đầy thì báo. Nhặt không tốn thể lực. | `Player.OpenBox` L2052, `GamePlayer.cs` L1131 |
| Kích thước | Khung va chạm 30×30, bằng bề ngang nhân vật (30×30) | `Phy/Object/Box.cs` L50 |
| Hình và cảm giác | Đứng yên, không rơi. Có chấm trên bản đồ nhỏ. Lúc nhặt phát tiếng `018` và hoạt cảnh nổ hộp, đạo cụ hiện vào thanh đạo cụ. Có skin theo mùa: hộp vàng, đèn lồng, bánh trung thu, chuông Noel. | `Source Flash/src/game/objects/SimpleBox.as` |
| Chống gian lận | Máy chủ quyết định ai nhặt. Client chỉ mở được hộp đã ghi tên mình, mỗi hộp một lần. | `Player.OpenBox`, `PickCommand` |

Người chơi đã chết thấy "hộp hồn" riêng: khung 16×16, nhặt bằng cách bay qua, thưởng điểm tâm linh. Phần này dành cho chế độ đội, chưa cần.

## gunny-online: không có

Repo [`65a65c7`](https://github.com/khang001108/gunny-online-main/tree/65a65c7c599a550249f15be5bfb136cac5163145) không có vật phẩm nhặt trên sân. Đạo cụ trận là bộ cố định mỗi người (`kit={0,1,2}` trong `backend/src/Battle.java` quanh L148). Thưởng chỉ có sau trận: lật thẻ PvP (`PvpCardReward.java`), thưởng ải và đá. DDTank41 là nguồn tham khảo duy nhất cho tính năng này.

## Đề xuất cơ chế cho Skyline (1v1)

Giữ ý chính của DDTank: thưởng người bắn chuẩn, đặt ở chỗ đạn tới được. Thêm giới hạn để sân không bị rối.

| Mục | Đề xuất | Lý do |
| --- | --- | --- |
| Sinh | Đầu lượt, 35% nếu lượt trước có sát thương. Tối đa **1 bóng** trên sân. | 1v1 sân nhỏ. Một bóng đủ tạo lựa chọn "bắn người hay bắn bóng". |
| Vị trí | Một điểm trên đường bay lượt trước, cách mỗi nhân vật ≥ 120 px, cách mặt đất ≥ 60 px, không nằm trong khối địa hình | Tới được, không che người |
| Kích thước | Khung nhặt 30×30 như DDTank. Hình: tham khảo hộp DDTank/Gunny, nằm gọn trong khung 30×30 (`asset.game.simpleBoxPicAsset` căn giữa khung va chạm). Đề xuất bóng khoảng 22 px, cả dây và hộp ≤ 30–44 px cao; đo từ ảnh xuất: hộp vàng 58×54 px, rương đỏ 50×50 px, to gần gấp đôi khung va chạm 30×30 ([ảnh tham chiếu](../../tham-chieu/sd-07/hop-thuong-gunny/01-hop-vang-32-khung-x3-khung-do-30x30.png)) | Nhỏ hơn người, không che đạn |
| Cách nhặt | Đạn **xuyên qua** khung nhặt (kể cả +1, +2, tia bên của ×3, đạn Pow). Đạn đi tiếp. Nổ gần không tính. Đạn Bay và Băng không nhặt. | Thưởng ngắm chuẩn, không đổi đường đạn |
| Thưởng | 1 lượt dùng **miễn thể lực** của một đạo cụ ngẫu nhiên trong +1, +2, ×3, +20%, +30%. Hiện thành ô sáng trên thanh đạo cụ, giữ tối đa 1. Dùng ở lượt kế của người nhặt. | Thanh đạo cụ đã có sẵn, không cần túi mới |
| Tồn tại | **Đã chốt 2026-12-14: như Gunny gốc, không giới hạn lượt**, đến khi có người nhặt. Sân vẫn chỉ có tối đa 1 bóng nên không đầy. | Giữ cơ chế gốc |
| Gió | **Đã chốt 2026-12-14: đứng yên như Gunny gốc, không trôi theo gió.** Chỉ nhún tại chỗ 2–3 px (hoạt ảnh, không đổi vị trí va chạm). | Khung nhặt cố định, ngắm đoán được |
| Hiển thị | Chấm trên bản đồ nhỏ. Lúc nhặt: bóng nổ, biểu tượng đạo cụ bay vào ô và chữ "+ <tên món>" | Người chơi biết mình được gì |
| Luật nằm ở | `battle/match_rules.gd`: sinh, vị trí, va chạm, thưởng, dùng hạt giống ngẫu nhiên của trận để chạy lại được | Giữ luật độc lập giao diện, mạng |

Bóng trang trí trên Cầu Vồng nên thu nhỏ còn ≤ 12 px bán kính và đẩy lên cao khỏi tầm bay, hoặc bỏ đi, để không nhầm với bóng thưởng. Việc này làm cùng đợt.

**Hoạt ảnh đã chốt 2026-12-14 (phương án A, nở tại chỗ):** xuất hiện nở tại chỗ (scale 0 → 1,15 → 1, ~280 ms, out-back, kèm vòng sáng); lơ lửng nhún ±2–3 px chu kỳ 1,6 s, khung nhặt đứng yên; bị nhặt thì nổ ~120 ms (Gunny: `asset.game.pickBoxAsset`), icon bay vào ô thanh đạo cụ ~300 ms, chữ "+ tên món". Gunny gốc xuất hiện bằng 14 khung: sao lấp lánh, vầng sáng trắng phồng dần, rồi hộp hiện ra; sau đó nhấp sáng viền. Skyline học thứ tự này cho pha nở. Không có pha nhấp nháy sắp hết hạn hay bay đi vì bóng không hết hạn.

**Đã chốt 2026-12-14 (duyệt cổng A, theo đề xuất):**

| Mục | Quyết định |
| --- | --- |
| Dáng bóng | **Giọt tím** 22×40 px (thân, dây, gói treo) |
| Sinh | 35% đầu lượt nếu lượt trước có sát thương, tối đa 1 bóng trên sân |
| Bảng thưởng | +1, +2, ×3, +20%, +30%, mỗi món 1 lượt miễn thể lực; trọng số đều nhau (chưa cân) |
| Đứng yên, tồn tại | Đứng yên như Gunny gốc, không hết hạn |
| Bóng trang trí Cầu Vồng | **Bỏ** để không nhầm với bóng thưởng |

Cổng A còn ba lỗi Codex phải sửa trước khi sang cổng B: hộp tách khỏi bóng ở ô so cỡ A4, bóng khó đọc ở 640×360 trên nền tối và tím, dấu bản đồ nhỏ gần màu chấm P2. Chi tiết trong [BRIEF](../../captures/2026-12-14/bong-bay-thuong/BRIEF.md#5-cổng-a-đã-duyệt-sửa-rồi-làm-cổng-b). Luật (`match_rules.gd`) và hình chỉ tích hợp sau cổng B.

## Brief giao vẽ và thiết kế

Brief đầy đủ cho Codex: [`captures/2026-12-14/bong-bay-thuong/BRIEF.md`](../../captures/2026-12-14/bong-bay-thuong/BRIEF.md). Brief đi theo [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau) và dừng ở cổng A.

## Tích hợp 2026-12-14

Người dùng duyệt cổng B lần 2 ([bản nháp](../../captures/2026-12-14/bong-bay-thuong/out/ingame/README.md)).

| Phần | Tệp | Ghi chú |
| --- | --- | --- |
| Luật | `battle/match_rules.gd` | Sinh, chỗ, nhặt, món miễn phí. Ca kiểm `_check_reward_balloon` trong `tests/match_rules_items.gd` |
| Hình trên sân | `battle/reward_balloon_fx.gd`, `art/items/reward_balloon/` | Ba atlas cổng B (`balloon`, `balloon_flare`, `balloon_burst`), ô 256 px vẽ 64 đơn vị sân. Nở 280 ms, nhún ±2,5 px mỗi 1,6 s, nổ 120 ms. Vẽ sau địa hình, trước nhân vật và đạn |
| HUD | `ui/match_hud.gd` | Viền vàng 2 px kèm quầng 2,5 px quanh ô miễn phí, icon sáng màu gốc, tooltip "Miễn thể lực 1 lần nhờ bóng thưởng". Icon bay 300 ms sau vụ nổ, dòng "+ tên món" 1,6 s. Dấu bản đồ nhỏ hình thoi tím viền chàm, tâm trắng, vẽ vector |
| Sân Cầu Vồng | `battle/rainbow_art.gd` | Bỏ ba bóng trang trí và hàm `_balloon` |
| Arena | `battle/arena.gd` | Nhận `balloon_spawn`, `balloon_pickup`, ghi "P_ nhặt bóng thưởng" vào dòng kết quả |

Ảnh nghiệm thu chụp bằng `tools/captures/sd07_bong_bay_thuong.gd`, cùng phát bắn và điểm nhặt với cổng B, ở Cầu Vồng và Bến Mây, 960×540 và 640×360.

Khác cổng B: dấu bản đồ nhỏ vẽ vector thay cho PNG 10 và 7 px; bóng biến mất ngay khi đạn vào khung, vụ nổ bắt đầu cùng lúc; dòng thưởng hiện từ lúc nhặt chứ không đợi icon đáp.

SD-02 pha 4.4 (2026-12-15): ô thưởng bị món khác khóa chỉ hiện ổ khóa, viền vàng hiện lại khi hết khóa; Chơi lại xóa dòng thưởng còn bay. [Ghi chú](hub-and-hud.md#hồi-quy-bóng-thưởng-trên-hud-mới-sd-02-pha-44-2026-12-15)

Còn chờ chơi thử: tỉ lệ 35%, bảng thưởng đều nhau và chỗ đặt dòng thưởng khi gần dòng "Đang chờ điểm rơi…".
