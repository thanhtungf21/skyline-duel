# SD-05 — Cấu hình demo và dữ liệu triển khai gameplay

**Trạng thái** — Kế hoạch áp dụng thiết kế [SD-08 đến SD-10](sd-08-gunny-core-systems.md), ngày 2026-12-02. G22 đã chạy trong 1v1 cục bộ. Tên tài nguyên, cấu hình trận đã khóa và hợp đồng dữ liệu bên dưới là thiết kế triển khai. [Điểm khởi tạo hiện tại](../../battle/arena.gd) · [Luật mở trận hiện hành](../rules/match-flow.md)

## Bản demo mặc định

| Mục | Cài đặt mặc định |
| --- | --- |
| Người chơi | Hai người thật dùng chung máy theo lượt. P1 và P2 là hai ghế khách của trận. Bên đang ngắm nhận điều khiển. |
| Phòng | **Đấu 1v1 · Chỉ số thật · Đạo cụ bật**. Công bằng là lựa chọn thứ hai, dùng chỉ số chuẩn và 1.000 HP; P1 dùng vũ khí đang trang bị trong Túi, P2 dùng Sấm Sét, cả hai giữ cơ chế gốc của vũ khí. Người tổ chức có thể tắt đạo cụ cho cả hai để so đối chứng. [Ba vũ khí demo](sd-11-equipment.md#ba-vũ-khí-chính-của-demo) |
| Sân | **Cầu Vồng** mặc định trong phòng 1v1 mới, Phòng tập mới và khi mở cảnh trận trực tiếp. Hai ghế xuất phát ở hai sườn vòm và quay vào giữa. Bến Mây và Mái nhà hoàng hôn vẫn chọn được trong phòng. |
| Chỉ số ban đầu | Mỗi người HP **1.000/1.000**, thể lực **240/240**, Nộ **0/100**, Delay **0**, ATK/DEF/AGI **0**. Góc ngắm ban đầu 45°, chưa tích lực. Khiên, Băng, miễn Băng, Tăng sát thương, Nộ đã bật và lựa chọn đạn đều ở trạng thái trống. |
| Tài nguyên | Vũ khí chuẩn **220** sát thương nền, bán kính nổ **82**, bán kính hố **34** khi bật phá địa hình. Di chuyển **180** mỗi pha ngắm. Mỗi người có **1 Băng và 1 Bay** khi đạo cụ bật. Chi phí và hệ số lấy từ luật gói cùng bản. |
| Khai cuộc | Hai người cùng AGI nên seed bốc thăm người mở trận với cơ hội ngang nhau. Người được chọn hưởng lợi thế đi trước. Đạn thường trúng thẳng ở lượt 1 gây đủ **220 HP** với cấu hình mặc định (G22). Trận thường sinh seed mới. Fixture chơi thử cân bằng khóa seed và có cặp ván đảo ghế. |
| Chơi lại | Giữ sân, chế độ và tùy chọn đạo cụ của phòng. Tạo trận mới, có seed mới, phục hồi mặt nạ gốc, HP, tài nguyên và các trạng thái ban đầu. |
| Phòng tập | P1 người tập, P2 bia cố định. Khi vào mặc định tắt kỹ năng, giữ gió cho tới khi chủ động đổi, bắn liên tiếp. Đặt lại bia cũng đặt lại địa hình. |
| Sau SD-06 | Giữ nguyên mặc định Công bằng khi vào phòng bằng mã. Hai ghế do máy chủ cấp cho hai kết nối. Chế độ Chỉ số thật dùng danh mục bộ mẫu trên máy chủ. |

Luồng demo vào trận từ sảnh hiện có. Bản web đầu phục vụ chơi thử local và Phòng tập. Phòng bằng mã dùng cùng cấu hình mặc định khi tới mốc SD-06. [Phòng hiện tại](../../ui/hub.gd) · [Điểm chân trên sân](../../battle/duel_map.gd)

## Mô hình dữ liệu

| Dữ liệu | Quyền sở hữu và vòng đời | Nội dung |
| --- | --- | --- |
| **Danh mục tĩnh** | Tài nguyên đóng gói trong repo và export, chỉ đọc khi chạy. Dùng Godot Resource có kiểu cho bộ thông số và preset. | `ruleset_id` mang phiên bản luật, đồng hồ và giới hạn, Delay, ma trận và giá món, vũ khí chuẩn, các bộ chỉ số. Mỗi phiên bản sân có `map_id`, `map_revision`, mặt nạ gốc hoặc hình học đối chứng, điểm xuất phát và đáy bất hoại nếu có. |
| **Cấu hình phòng** | Có thể đổi trước trận. Local giữ trong phiên chơi. PvP do chủ phòng chỉnh theo quyền máy chủ. | Chế độ, sân, bật/tắt đạo cụ, Công bằng/Chỉ số thật và ID bộ mẫu từng ghế. |
| **Cấu hình trận đã khóa** | Sao chép khi vào trận. Local dựng từ cấu hình phòng, online do máy chủ dựng. Giữ nguyên trong một trận. | Seed, bộ luật, sân và phiên bản, tùy chọn đạo cụ, hai ghế, chỉ số đã tra và vũ khí đã tra. |
| **Trạng thái trận** | Mỗi trận sở hữu bản riêng. Local do `MatchRules` giữ. Online do máy chủ giữ, client nhận ảnh chụp. | Lượt, pha, người hiện tại và vừa được chọn, Delay, mẫu gió, hạn ngắm, HP hiện tại/tối đa, vị trí chân, thể lực và quãng đường còn lại, Nộ, Khiên, Băng, miễn Băng, số lần dùng, lựa chọn ngắm, đợt và viên đang bay, chuỗi hố, kết quả. |
| **Sự kiện và số liệu chơi thử** | Tuổi thọ theo trận. Sự kiện có số thứ tự, ảnh chụp gắn với số sự kiện mới nhất. Có thể ghi JSONL cho buổi chơi thử. | Mở trận, chuyển/bỏ lượt, nhả, phóng đợt, va chạm, HP thực mất, khoét hố, rơi, hết giờ, nối lại, kết quả. Chỉ ghi ghế và ID phiên thử cho báo cáo cân bằng. |

### Mẫu cấu hình trận

Cấu hình minh họa dưới đây là một ca đối chứng chọn rõ sân Bến Mây của SD-09. Tài nguyên tĩnh tra theo ID và phiên bản, số liệu trong `fighters` là phần đã tra của trận để có thể hiển thị và tái hiện. ID và tên tệp sẽ được đối chiếu với tổ chức tài nguyên thực tế khi triển khai.

```json
{
  "schema_version": 1,
  "ruleset_id": "duel_demo_v1",
  "map_id": "skyport",
  "map_revision": 2,
  "seed": 1,
  "mode": "duel",
  "stats_mode": "fair",
  "items_enabled": true,
  "fighters": [
    {"slot": 0, "preset_id": "balanced", "weapon_id": "standard", "attack": 0, "defence": 0, "agility": 0, "max_hp": 1000},
    {"slot": 1, "preset_id": "balanced", "weapon_id": "standard", "attack": 0, "defence": 0, "agility": 0, "max_hp": 1000}
  ]
}
```

Bộ luật và sân tra cùng phiên bản trên server và bản web. Thể lực tối đa tính từ cấu hình đã khóa. HP, Delay và hố có bản riêng theo trận. Bản local chạy bằng tài nguyên đóng gói cùng bản web, không cần tài khoản, kho đồ hay cơ sở dữ liệu. Sau SD-06, máy chủ phát cấu hình trận cho client. Client gửi **ID lựa chọn**, máy chủ xác thực ID và tra số liệu.

Tách phiên bản định dạng (`schema_version`) khỏi phiên bản cân bằng (`ruleset_id`) và hình học (`map_revision`). Thay hệ số hoặc giá đạo cụ dùng ID bộ luật mới. Sửa mặt nạ hoặc vị trí xuất phát dùng bản sân mới. Trận đã mở tiếp tục dùng bộ đã khóa. Bản phát lại hoặc dữ liệu chơi thử luôn ghi đủ ba giá trị để biết trận đã chạy với cấu hình nào.

### Trạng thái khi kết nối lại

- Ảnh chụp gồm phiên bản bộ luật và sân, thứ tự sự kiện đã áp dụng, trạng thái cần vẽ, thời gian máy chủ/hạn ngắm và danh sách hố theo thứ tự. Nếu đang bay, kèm góc/lực/gió của loạt, chỉ số đợt, số đợt chờ, cùng ID, vị trí, vận tốc, loại và hệ số các viên đang bay. Máy chủ tiếp tục giữ mô phỏng và trạng thái RNG.
- Client nạp mặt nạ gốc đúng phiên bản, áp lại từng hố, rồi gắn HP, vị trí và đạn theo ảnh chụp. Sau đó chỉ nhận sự kiện mới hơn số thứ tự của ảnh chụp. Sự kiện tới trùng không áp lần hai. Mất đoạn thì xin ảnh chụp mới.
- Lệnh gồm ID trận, số lượt, ID lệnh và nội dung thao tác. Máy chủ xác định ghế từ kết nối, kiểm tra pha và thời điểm nhận. Lệnh đi, bật kỹ năng, chọn món, nhả bắn, bỏ lượt và đầu hàng đi qua cùng quy tắc kiểm tra với local. HP, Delay, thời gian, seed, chỉ số và kết quả nằm ở phía luật. [Kế hoạch mạng](sd-06-room-pvp.md)
- Mỗi hố truyền tâm và bán kính theo đơn vị ô lưới, cùng ID vụ nổ và số thứ tự sự kiện. Với ô 2 px, hố chuẩn 34 px có bán kính 17 ô. Máy chủ dùng cùng giá trị đã quy đổi để khoét và phát sự kiện, tránh hai phía tự làm tròn điểm nổ theo cách khác nhau.

## Trình tự đưa vào game

| Bước | Thay đổi dự kiến trong Godot | Kiểm chứng |
| --- | --- | --- |
| **1. SD-05 và SD-08** | Tách việc dựng cấu hình trận khỏi `arena.gd` kể cả đường chơi lại. `hub.gd` gửi lựa chọn đã xác thực, `MatchRules` giữ đồng hồ, tính Delay, chọn người và xử lượt bị bỏ. Dùng đồng hồ có thể cấp thời gian xác định trong test. Tách việc bốc thăm lượt đầu khỏi chuỗi gió để đổi AGI không vô tình đổi gió. HUD đọc dự báo, hạn lượt và lý do kết thúc từ luật. | Cùng seed lặp lại cùng thứ tự, có fixture cho mỗi ghế mở trận, trúng thẳng bằng đạn thường ở lượt 1 gây 220 HP. Kiểm tra ngắm đúng hạn, Băng + Khiên, hết giới hạn ở lượt bị bỏ, hồi tài nguyên và kết quả. Smoke test và render 960×540/640×360 khi đưa HUD mới vào. |
| **2. SD-09** | Ban đầu `duel_map.gd` cung cấp hình học đối chứng. Nguyên mẫu Bến Mây thử hố tròn. Sau đó chuyển các truy vấn va chạm, mặt đứng, Bay, render và minimap sang mặt nạ. `MatchRules` xử vụ nổ, hố và rơi theo thứ tự đã duyệt. | Viên sau đổi đường vì hố. Một/hai người rơi, hố sát mép, Bay tới hố, đặt lại sân và hash mặt nạ sau phát lại. Kiểm tra cập nhật hố trên bản web. |
| **3. SD-10 và SD-07** | Thêm danh mục ba bộ mẫu và cấu hình đã khóa. `_apply_blast()` đọc vũ khí và chỉ số đã tra. Hồi thể lực và thanh HUD dùng mức của từng người. Tích hợp Nộ, x3 và ma trận theo thiết kế. Chơi thử giá đang có trước khi đổi theo dữ liệu. | Mặc định 220/1.000/240, bộ Công trúng thẳng gây 253 HP ngay cả khi mở trận và có 870 HP, bộ Nhanh có 246 thể lực và 950 HP. Khóa Nộ/x3 hai chiều, tự trúng dừng ở 1 HP. Tái đấu không mang theo số lần dùng hoặc hố từ trận trước. |
| **4. SD-05 bước 6 và SD-06** | Khóa phiên bản cấu hình, ảnh chụp và sự kiện sau mốc local. Dùng cùng lớp luật trên máy chủ headless và bản local. Client vẽ theo kết quả được máy chủ xác nhận. | Hai thiết bị cùng lượt/HP/địa hình/kết quả, kể cả nối lại giữa ngắm hoặc giữa loạt. Kiểm tra lệnh trùng, cũ và tới sát hạn. |

## Dữ liệu cần thu trong mốc chơi thử 2

- Theo trận ghi phiên bản bộ luật, sân, seed, ghế và người mở trận, cấu hình đạo cụ/chỉ số, lượt trên HUD, số pha thật sự được ngắm, thời lượng và lý do kết thúc.
- Theo lượt ghi Delay trước/sau, chi phí, lựa chọn khi nhả, người kế, số lượt đi liền, HP mất theo viên và theo loạt, số tia gây sát thương và thời điểm đối thủ được đáp trả.
- Theo hiệu ứng ghi số lần bỏ do Băng, phá băng hoặc tự tan, bỏ chủ động lấy Nộ, Bay thành công, số hố và số pha rơi. So theo sân, ghế và người mở trận.
- Dùng cặp ván đảo ghế trên cùng nhóm seed, bật/tắt đạo cụ, thay từng tham số khi so biến thể. Dùng dữ liệu đó để quyết định hệ số Delay, giá món và độ rộng hố. [Mốc chơi thử của dự án](README.md#mốc-chơi-thử)
