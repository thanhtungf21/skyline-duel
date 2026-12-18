# SD-11 — Trang bị, ngoại hình và chỉ số nâng cao

**Trạng thái** — Đã có bản Trang bị local P1–P2 với năm mẫu mỗi ô. Chỉ số trong trận đi sau [SD-10](sd-10-stats.md), phần lưu trữ online đi sau [SD-06](sd-06-room-pvp.md), theo [lộ trình](README.md#lộ-trình-tới-phát-hành).

Mục tiêu: người chơi sở hữu vật phẩm, mặc lên nhân vật, xem trước trước khi lưu và thấy đúng bộ đồ trong trận. Vũ khí và đồ chỉ số đổi số liệu trận qua cấu hình đã khóa. Lớp luật `battle/match_rules.gd` chỉ đọc số đã tra, không biết vật phẩm nào. Chỉ lấy cấu trúc cơ chế của game pháo kích kiểu Gunny. Tên, hình và số liệu là của Skyline Duel.

[Kế hoạch chuẩn bị triển khai](sd-11-equipment-preparation.md) ghi quy cách rig đề xuất, bộ hình mẫu, các điểm tích hợp và đầu ra cần có trước từng mốc.

## Hiện trạng liên quan

| Có sẵn | Nơi ghi | Dùng cho SD-11 |
| --- | --- | --- |
| Bốn chỉ số `attack`, `defence`, `agility`, `max_hp` và công thức G21 | [SD-10](sd-10-stats.md#chỉ-số-và-công-thức-triển-khai) | Trang bị cộng vào bốn chỉ số này, không đổi luật trận. |
| Vũ khí mang `base_damage`, `blast_radius`, `crater_radius` | [SD-10](sd-10-stats.md#chỉ-số-và-công-thức-triển-khai) | Vũ khí vừa đổi hình vừa đổi luật. |
| Cấu hình trận đã khóa với `fighters[]` gồm ID bộ mẫu, vũ khí và chỉ số đã tra | [Mô hình dữ liệu](sd-05-demo-data.md#mô-hình-dữ-liệu) | Thay ID bộ mẫu bằng ảnh chụp bộ đồ. |
| Client gửi ID lựa chọn, máy chủ xác thực và tra số liệu | [SD-05](sd-05-demo-data.md#mẫu-cấu-hình-trận), [SD-06](sd-06-room-pvp.md) | Áp nguyên tắc này cho kho đồ và bộ đồ. |
| Chibi ghép ảnh theo ô trang bị | [Rig chibi](../../equipment/avatar_rig.gd) | Sảnh, phòng, màn Trang bị, trận và kết quả dùng chung bộ vẽ. |
| G17 (Hộ giáp) và G10 (xuyên Phòng thủ) đang hoãn. G18 (chí mạng) đã làm ở GM-9 | [SD-10 §6](sd-10-stats.md#6-câu-hỏi-bổ-sung), [SD-08](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt) | Mở lại theo thứ tự ở [chỉ số nâng cao](#chỉ-số-nâng-cao-xuyên-giáp-và-bạo-kích). |
| Bản local không cần tài khoản, kho đồ hay cơ sở dữ liệu | [SD-05](sd-05-demo-data.md#mẫu-cấu-hình-trận) | Giai đoạn đầu lưu hồ sơ cục bộ, chỉ dùng offline. |

## Nhóm đồ và ô

| Nhóm | Ô dự kiến | Ảnh hưởng | Áp ở chế độ |
| --- | --- | --- | --- |
| **Vũ khí** | 1 ô | Cấu hình sát thương nền, bán kính nổ và bán kính hố. Ba vũ khí dự kiến là chuẩn, tập trung và khoét rộng. | Chỉ số thật dùng cấu hình của vũ khí đã chọn. Bản Công bằng đầu tiên dùng `standard` cho cả hai ghế. |
| **Đồ chỉ số** | Giáp gồm mũ ×1 và áo ×1. Phụ kiện gồm nhẫn ×2, vòng tay ×1, dây chuyền ×1. | Giáp đổi ngoại hình. Chỉ số dùng ATK, DEF, AGI, HP và các chỉ số nâng cao theo từng mốc. | Giáp hiện trong cả hai chế độ. Chỉ số trang bị áp dụng ở **Chỉ số thật**. |
| **Trang trí** | Kính, tóc, mặt, cánh | Chỉ đổi ngoại hình, trừ kính: kính cũng có chỉ số slot và Hợp thành được (2026-12-10). | Mọi chế độ. |

| Nhóm | Ô | Vai trò hoặc ví dụ | Mốc |
| --- | --- | --- | --- |
| Giáp | Mũ | Giáp đầu, ví dụ Mũ Mây. Có thể tăng DEF. | Ngoại hình P1, chỉ số trong trận P3 |
| Giáp | Áo | Giáp thân, ví dụ Áo phi công. Có thể tăng DEF hoặc HP. | Ngoại hình P1, chỉ số trong trận P3 |
| Phụ kiện chỉ số | Nhẫn ×2 | Thiên về ATK, về sau có thể thêm Xuyên phòng thủ. | P3 trở đi |
| Phụ kiện chỉ số | Vòng tay | Thiên về DEF hoặc AGI. | P3 trở đi |
| Phụ kiện chỉ số | Dây chuyền | Thiên về HP, về sau có thể thêm May mắn. | P3 trở đi |
| Trang trí | Kính | Kính gọng tròn. | Bản đầu |
| Trang trí | Tóc | Tóc buộc, tóc ngắn. | Bản đầu |
| Trang trí | Mặt | Mặt cười, vệt sơn má. | Mở rộng |
| Trang trí | Cánh | Cánh vải, cánh mây. | Mở rộng |

Chỉ số thật là mặc định, dùng bộ đồ đã xác thực, tính một lần khi tạo trận. Phòng Công bằng dùng chỉ số chuẩn cho hai ghế, giữ ngoại hình và đặc tính gốc của vũ khí demo được chọn, không cộng cường hóa. Đạo cụ SD-07 như Băng và Bay vẫn có ngân sách và số lần dùng riêng trong từng trận. [Cấu hình demo](sd-05-demo-data.md#bản-demo-mặc-định)

Trong Chỉ số thật, ba vũ khí nên tạo ba cách ngắm. Vũ khí chuẩn làm mốc, vũ khí tập trung đổi bán kính nổ lấy sát thương khi trúng sát tâm, còn vũ khí khoét rộng đổi sát thương trực tiếp lấy khả năng phá chỗ đứng. Cần SD-09 để đo giá trị của vũ khí khoét rộng. Đồ chỉ số nên tạo lựa chọn tương tự giữa Công, Phòng thủ, Nhanh và HP theo ngân sách SD-10. Trước khi thêm cường hóa, thử bộ hoàn chỉnh để xem mỗi cách phối thay đổi số phát cần trúng và lợi thế đi trước ra sao. [Chỉ số SD-10](sd-10-stats.md)

## Mô hình dữ liệu

```mermaid
flowchart LR
    C["Danh mục theo phiên bản"] --> R["resolve()"]
    I["Kho đồ của tài khoản"] --> V["Kiểm tra bộ đồ"]
    L["Bộ đồ đã lưu"] --> V
    V --> R
    R --> S["Cấu hình trận đã khóa"]
    S -->|"Chỉ số, cấu hình đạn"| M["MatchRules"]
    S -->|"ID ngoại hình"| A["AvatarRig"]
```

| Lớp | Quyền sở hữu | Nội dung |
| --- | --- | --- |
| **Danh mục tĩnh** | JSON trong repo, có `catalog_revision`, đóng gói cùng bản web và máy chủ. Chỉ đọc khi chạy. | `item_id`, nhóm, loại ô, chỉ số gốc hoặc cấu hình vũ khí, ID ngoại hình. Cấp yêu cầu, cường hóa và thời hạn mặc định thêm khi mở các cơ chế đó. |
| **Vật phẩm người chơi** | Hồ sơ `user://` trong local. Máy chủ là nguồn dữ liệu online. | Mỗi món trang bị có một UUID `instance_id`, tham chiếu `item_id`, thuộc một chủ, có nguồn và thời điểm nhận. Cường hóa, ngọc và hạn dùng cụ thể là thuộc tính của từng món khi mở P7. |
| **Bộ đồ** | Cùng chủ với vật phẩm. | Ánh xạ ô → `instance_id`, có thể lưu nhiều bộ. |
| **Ảnh chụp trong trận** | Thuộc cấu hình trận đã khóa. | Ngoại hình theo ô, chỉ số và vũ khí đã tra, `catalog_revision`. Không đổi trong trận. |

JSON dùng được cho cả Godot và backend. Godot nạp vào dữ liệu có kiểu và ánh xạ `appearance_id` sang ảnh, lớp và điểm neo trong manifest tài nguyên. Kiểm tra ID trùng, loại ô, giá trị chỉ số và tham chiếu asset khi dựng bản phát hành. ID giữ ổn định suốt vòng đời món. Tăng `catalog_revision` khi đổi định nghĩa, lưu các bản phát hành đã dùng và đánh dấu món ngừng cấp để người đang sở hữu vẫn tra được. Giá và điều kiện bán thuộc danh sách bán hàng ở P7.

```json
{
  "catalog_revision": 7,
  "items": [
    {"item_id": "weapon_standard", "kind": "weapon", "slot_type": "weapon",
     "weapon_id": "standard", "appearance_id": "weapon_standard"},
    {"item_id": "ring_ember_01", "kind": "stat_gear", "slot_type": "ring",
     "stats": {"attack": 30}},
    {"item_id": "hat_cloud_cap", "kind": "stat_gear", "slot_type": "hat",
     "stats": {"defence": 10}, "appearance_id": "hat_cloud_cap"},
    {"item_id": "shirt_pilot", "kind": "stat_gear", "slot_type": "shirt",
     "stats": {"max_hp": 40}, "appearance_id": "shirt_pilot"},
    {"item_id": "glasses_round", "kind": "cosmetic", "slot_type": "glasses",
     "appearance_id": "glasses_round"}
  ]
}
```

Các trị số JSON dùng để minh họa định dạng. Hai người có thể cùng sở hữu `hat_cloud_cap`, mỗi người có UUID món riêng. Một bộ đồ lưu ô `hat` → UUID chiếc mũ đã nhận. Với hai ô `ring_1` và `ring_2`, cả hai nhận loại `ring` nhưng cần hai UUID khác nhau. Cùng một món có thể xuất hiện trong nhiều bộ đã lưu. Bản đầu, mỗi món trang bị có số lượng một và gắn với tài khoản.

Hàm thuần `resolve(base, items, catalog, ruleset, stats_mode)` nhận các món đã kiểm tra, cộng chỉ số, áp giới hạn, tra vũ khí và trả về phần ngoại hình cùng thông số trận. Màn Trang bị dùng hàm này để so chênh lệch. Godot headless dùng cùng bộ phân giải để khóa trận online. Nếu sau này backend cần tính bản xem trước riêng, dùng fixture chung cho Công bằng và Chỉ số thật để đối chiếu kết quả. Trong `fighters[]` của SD-05, lưu kết quả đã tính để nối lại và xem lịch sử theo cấu hình gốc:

```json
{"slot": 0, "catalog_revision": 7,
 "weapon": {"id": "standard", "base_damage": 220, "blast_radius": 82, "crater_radius": 34},
 "attack": 0, "defence": 0, "agility": 0, "max_hp": 1000, "max_stamina": 240,
 "appearance": {"hat": "hat_cloud_cap", "weapon": "weapon_standard"}}
```

Thêm trường vào `fighters[]` thì tăng `schema_version` của cấu hình trận. Đổi hệ số hoặc giới hạn chỉ số thì dùng `ruleset_id` mới. `MatchRules` chỉ nhận phần thông số cần mô phỏng. Hiện `ui/hub.gd` mới truyền sân và tùy chọn trận sang arena, còn sát thương và bán kính nổ là hằng số trong lớp luật. Nối cấu hình vũ khí và chỉ số ở P3 sau khi có dữ liệu SD-10. [Quy ước phiên bản](sd-05-demo-data.md#mẫu-cấu-hình-trận) · [Tạo trận hiện tại](../../ui/hub.gd) · [Lớp luật](../../battle/match_rules.gd)

## Mở rộng danh mục và kho đồ

Rà soát ngày 2026-12-02 trên nhánh `sd-11/xep-lop-hoat-anh`. Tách ba quy mô khi thiết kế và đo: số định nghĩa trong danh mục toàn game, số món một tài khoản sở hữu và số bộ phối người chơi lưu. Một bộ do game phát hành có thể tham chiếu danh sách `item_id`. Bộ người chơi mặc hoặc lưu tham chiếu các `instance_id` thuộc tài khoản đó. Số tổ hợp có thể phối tăng theo số mẫu ở mỗi ô, còn rig mỗi nhân vật chỉ vẽ các lớp đang mặc.

| Phần | Hiện tại | Đề xuất khi mở rộng |
| --- | --- | --- |
| Danh mục | JSON đóng gói, tra nhanh qua bảng theo `item_id`. Bộ mặc định chọn theo vị trí trong danh sách. | Giữ ID ổn định, khai báo bộ mặc định theo ID. Sinh dữ liệu phát hành từ nguồn biên tập, kiểm tra ID trùng, sai ô, ngân sách chỉ số, tham chiếu ảnh và điểm neo. Giữ phiên bản cũ và đánh dấu món ngừng cấp để vẫn đọc được món đã sở hữu. |
| Màn Trang bị | Năm thẻ mỗi ô và một thẻ tháo. Món thứ sáu chiếm thẻ tháo, món thứ bảy gây truy cập ngoài mảng. Danh sách hiện lấy từ danh mục, còn quyền sở hữu được kiểm tra khi lưu. | Lấy kho làm nguồn của màn mặc đồ, tra danh mục để hiện tên và chỉ số. Lọc theo ô, tìm theo tên, sắp xếp ổn định và phân trang hoặc tái sử dụng các thẻ đang thấy. Tách nút tháo. Chọn theo `instance_id` để hai món cùng mẫu vẫn phân biệt được. |
| Hình ảnh | Sáu atlas được nạp sẵn, vùng ảnh được chọn theo `appearance_id`. | Giữ rig và ID ngoại hình. Chia atlas thành các trang theo nhóm, tách ảnh nhỏ dùng trong kho, nạp theo phần đang xem và giới hạn bộ nhớ đệm. Kiểm tra các món có nhiều lớp, nhiều tư thế trên rig chung. |
| Hồ sơ local | Hồ sơ mới cấp mọi mẫu đang có. Hồ sơ cũ giữ danh sách đã lưu. Nạp và lưu đọc hoặc ghi cả JSON. Khi lưu, hai bản cùng `item_id` bị dồn về một UUID theo cách lập bảng tra hiện tại. | Khai báo gói khởi đầu riêng. Giữ bộ nháp theo UUID và đọc hồ sơ v1 bằng các UUID hiện có. Áp dụng thay đổi cấu trúc bằng migration có phiên bản. Kho local tiếp tục phục vụ chơi offline. |
| Kho online | P5 có thiết kế dữ liệu và luồng lưu. | API trả kho theo tài khoản với cursor ổn định khi phân trang. Dùng index theo chủ và trường sắp xếp chính. Máy chủ xác thực từng UUID, lưu theo phiên bản bộ đồ và khóa thông số lúc vào trận. |

**Chuyển người chơi từ local lên online.** Tạo tài khoản và cấp gói khởi đầu từ máy chủ. Nếu cần giữ ngoại hình từ bản thử local, đọc bộ đang mặc như gợi ý rồi áp lại các mẫu mà tài khoản online đã được cấp. Món, tiền và tiến trình online do máy chủ cấp theo các nghiệp vụ đã xác thực.

**Cân bằng và kiểm tra phát hành.** Dùng ngân sách chỉ số và trần theo bộ luật. Mô phỏng các nhóm phối đồ và tổ hợp dồn chỉ số, nhất là hai nhẫn cùng loại và các mốc làm đổi số phát cần để hạ đối thủ. Với nội dung số lượng lớn, thử mẫu đại diện cho từng ô, ngoại hình nhiều lớp và tổ hợp dễ che nhau thay vì kiểm tra tay mọi cách phối.

**Tiêu chí đề xuất trước khi phát hành kho lớn.** Tải thử danh mục 5.000 định nghĩa và một kho có 1.000 món, gồm nhiều bản cùng mẫu. Tìm, lọc, mở trang tiếp theo, mặc đúng UUID, đổi/lưu bộ và mở lại hồ sơ. Đo thời gian mở kho, đổi bộ lọc, kích thước tải đầu và bộ nhớ ảnh trên web cấu hình thấp để đặt ngưỡng cho bản phát hành. Ở P5, kiểm tra thêm hai thiết bị cùng sửa bộ đồ, gửi lại lệnh sau mất phản hồi, món đã ngừng cấp vẫn đọc được và trận nối lại dùng cấu hình đã khóa.

Đã xác minh giới hạn thẻ thứ sáu và thứ bảy bằng Godot headless 4.7.2 với dữ liệu bổ sung trong bộ nhớ. Chưa đo tải ở quy mô đề xuất. [Màn Trang bị](../../ui/equipment.gd) · [Danh mục](../../equipment/catalog.gd) · [Hồ sơ local](../../equipment/profile.gd) · [Hồ sơ online](#p5--hồ-sơ-và-kho-đồ-theo-tài-khoản)

## Nhân vật ghép lớp

Dùng [rig chibi](../../equipment/avatar_rig.gd) ghép ảnh 2D trên canvas của từng màn. Arena gọi rig giữa lớp Khiên và lớp Băng để đặt đúng lớp hiệu ứng. Thứ tự lớp, cách tách lớp bằng đa giác, cắt tóc theo mũ và bộ hoạt ảnh đã triển khai ghi ở [Xếp lớp và hoạt ảnh](../design/avatar-layering-and-animation.md#9-đã-triển-khai).

- **Thứ tự lớp** từ sau ra trước: cánh → tóc sau → thân/áo → đầu/mặt → mắt/kính → tóc trước → mũ → tay và vũ khí.
- **Điểm neo**: đã chốt thành khung xương `root/body/head/hat/tail/arm/weapon` với các neo `feet`, `neck`, `crown`, `brow`, `eyes`, `nape`, `collar`, `shoulder`, `hand`, `muzzle`. Mỗi món khai báo một điểm `anchor` trên ảnh và `scale`, rig đặt điểm đó lên neo của ô. [Luật gắn phụ kiện](../design/avatar-layering-and-animation.md#11-khung-xương-và-luật-gắn-phụ-kiện)
- **Tư thế**: đứng, ngắm, trúng đòn và gục. Rig dùng cùng mốc chân, lật theo ghế, nhún phần đầu và xoay các lớp khi trúng đòn hoặc gục.
- **Màu ghế P1/P2** đặt ở vòng dưới chân hoặc viền, không nhuộm cả bộ đồ. Món có `tint_mask` cho phép nhuộm.
- **Một rig dùng chung** cho sảnh, thẻ P1/P2 trong phòng, màn Trang bị, trận và màn kết quả. Sảnh đặt rig thành phần tử riêng trên nền đảo `art/lobby_chibi.webp`.
- Arena vẽ bằng ảnh chụp bộ đồ của từng ghế. Cấu hình đạn và điểm phóng đến từ lớp luật.
- Ảnh nằm trong atlas theo ô. Danh mục trỏ vùng ảnh và vị trí vẽ trên rig.

Cần chốt khung chuẩn, tọa độ các neo, thứ tự lớp, quy ước tên `res://items/<slot>/<id>.png` và bộ ảnh để thử rig. [Quy cách đề xuất và bộ hình mẫu](sd-11-equipment-preparation.md#e3-và-p1--chốt-quy-cách-bằng-bộ-hình-mẫu)

### Bộ nam, bộ nữ và phụ kiện có hoạt cảnh

Mẫu chính diện và bố cục Túi 1440×810 đã được duyệt. Bản trang phục local có năm chủ đề Phi công, Trinh sát, Bưu tá Mây, Thợ máy và Thuyền trưởng, mỗi chủ đề có một bộ nam và một bộ nữ. Mở **Túi → Bộ đồ**, chọn **Mặc** để thử và **Lưu bộ đồ** để mang vào trận. Hồ sơ local mới và cũ đều nhận đủ mười bộ. Ô Bộ đồ là lớp ngoại hình toàn thân. Áo, mũ, tóc và kính riêng vẫn được lưu bên dưới, hiện trở lại khi tháo bộ. Điểm trang bị vẫn đến từ bộ đồ có chỉ số.

Hai atlas [bộ nam](../../art/equipment/outfits_male.png) và [bộ nữ](../../art/equipment/outfits_female.png) dùng ImageGen tích hợp để tách nền từ hai tờ mẫu đã duyệt. Prompt dùng cùng mô tả: “Production game sprite alpha extraction based on the approved Skyline Duel artwork in this image. Preserve exactly its five original full-body character illustrations, frontal standing, full eyes, two visible hands, and all boots. Match each approved outfit, face, hair, colors, silhouette, linework and order. Every figure must be a self-contained isolated clean transparent alpha cutout. Remove all text, decorative plates, header and floor contact shadows, and remove all background completely. Do not redraw design details. Keep the five figures in one straight horizontal row, feet on the same baseline, plenty of transparent space separating them, perfectly distinct images with no overlaps or fragments between them. Leave moderate uniform empty margins, don't crop hats, hands or feet. Output the actual transparent PNG for in-game sprite atlas; use landscape with maximum width.” Các vùng atlas được làm sạch alpha rời, đo mốc chân, cổ, vai và tay trên mỗi bộ. Đầu và tay nâng vũ khí xoay theo rig. Đuôi tóc Trinh sát nữ có lớp sau riêng và dùng chuyển động tóc trễ của rig.

| Phụ kiện | Neo và lớp ghép | Hoạt cảnh đề xuất |
| --- | --- | --- |
| Cánh vải | Neo lưng theo thân. Hai cánh xoay tại hai gốc riêng sau áo, tay và tóc sau. | Gập khi đứng và tích lực, hé theo nhịp bước, mở rõ khi Bay, khép lại khi đáp. Khi trúng đòn, cụp nhanh một nhịp rồi về tư thế chờ. |
| Tóc giả | Dùng ô tóc. Mái theo đầu và vùng cắt của mũ. Đuôi có khớp ở gáy hoặc dây buộc, vẽ sau thân. | Tóc ngắn đứng yên theo đầu. Đuôi tóc dài trễ khi bước hoặc quay, văng nhẹ theo hướng trúng rồi dịu xuống. Giới hạn biên độ để đuôi và mái tránh vùng mắt, kính và tay. |
| Pet Chim Mây | Slot đồng hành riêng, có vị trí vẽ tính từ chân chủ và cập nhật độc lập theo hướng nhìn. | Chớp mắt khi chờ, nhảy theo ngoài mép thân, rút về sau khi chủ tích lực, nhảy mừng một nhịp khi thắng. Khi đổi hướng, đi vòng phía sau chủ trước khi chọn chỗ đứng mới. |

Trong Túi, điều khiển **Đứng yên**, **Di chuyển** và **Phản ứng** phát thử trên bộ đồ đang chỉnh, cho cả góc chính diện và góc ¾. Trong trận, rig nhận trạng thái di chuyển và sự kiện đã có. Băng giữ phụ kiện ở tư thế ổn định, gục ưu tiên cánh gập và tóc lắng xuống, thắng phát phản ứng pet một lần. Cài đặt giảm chuyển động giữ tư thế chính và bỏ nhịp lặp. Phụ kiện thuộc phần hiển thị, dùng cùng va chạm, điểm phóng và chỉ số đã khóa của trận.

Kiểm tra cả hai mẫu thân khi đi, tấn công, trúng đòn và dừng lại. Bản này có chuyển động đuôi tóc trong bộ Trinh sát nữ. Cánh, pet và bố cục desktop rộng thuộc các lượt triển khai sau.

## Áo trọn thân và phụ kiện dùng chung giữa Túi và trận

SD-05 · SD-11. Dùng một ID, cùng bộ phối đã lưu và hình phù hợp với hai góc nhìn. Ô Áo thay thân, tay áo, tay hoặc găng, quần và giày từ cổ xuống. Set phủ lên cả đầu và thân, xem [Set](#đạo-cụ-bộ-mặc-và-set). Áo có mốc cổ, vai, tay và đế tì, ba dáng nằm chờ và bò A/B, cùng lớp tay khi rút, bắn và cất. Kính đeo mắt ghép theo tâm tròng và gọng qua tai. Kính gác trán đi cùng Mũ Phi công. Mũ khai báo vị trí đeo và vùng tóc lộ dưới vành. [Chuẩn thiết kế](../design/avatar-layering-and-animation.md#rà-prompt-tham-chiếu-gunny-pc)

Mốc nghiệm thu local dùng ba mẫu mỗi nhóm và ba bộ phối lấy theo seed để chụp lại được. Mặc cùng bộ qua Túi và trận. Kiểm cả hai hướng, hai nhịp bò, chuyển từ đeo lưng sang cầm và khôi phục sau phát bắn. Luật trận giữ quyền quyết định điểm phóng, va chạm và thời điểm phát đạn.

| Nhóm | Mẫu đã nối và nguồn dùng lại |
| --- | --- |
| Áo | Phi công (`shirt_pilot`), Chỉ huy (`shirt_commander`), Trinh sát (`shirt_utility`, tên trong Túi là Áo Dã ngoại). Dùng lại chín sprite đã duyệt cho nằm chờ và bò A/B. Thêm thân và hai đoạn tay theo màu áo để cầm vũ khí. |
| Mũ | Phi công, Bưu tá Mây, Chỉ huy (ID của Mũ Thuyền trưởng). Dùng lại sprite ngang, mốc đỉnh sọ và vùng tóc lộ của bản avatar. Kính gác trán được vẽ liền mũ Phi công. |
| Kính | Kính Tròn, Kính Lam và Kính Tím. Dùng lại ba gọng ngang và điểm tâm tròng/gọng tai. Kính Lam vẫn lấy qua chế tạo. |
| Tóc | Tóc Ngắn nâu, Vuốt xanh, Bạc xéo. Dùng lại ba sprite ngang. Bạc xéo có ID mới và được cấp khi mở hồ sơ cũ. |
| Vũ khí | Tái dùng atlas và các nhóm hoạt cảnh vũ khí hiện có. Ba bộ chụp thử dùng Sấm Sét, Pháo và Ống gió Mây. |

Ba bộ dùng `seed 271203`, mỗi mẫu trong từng nhóm xuất hiện một lần. Để thêm món theo cùng chuẩn, khai báo ID và vùng atlas ở `equipment/profile_avatar_art.gd`, đo mốc với đúng khung đầu/thân và thử cùng bộ đã lưu trên cả hai góc trước khi chấp nhận. [Ảnh kiểm trong Túi và trận](../../screenshots/sd-11/trang-bi-trong-tran/) · [Chi tiết atlas và hoạt cảnh](../design/avatar-layering-and-animation.md#tích-hợp-ba-mẫu-vào-túi-và-trận)

Túi, Cửa hàng và Xưởng chỉ cho chọn các mẫu đã có hình cho hai góc. Giữ hai Set Phi công nam và Trinh sát nam. Các ID khác có cùng hình đã chuyển chuẩn vẫn được nhận diện theo món gốc. Hồ sơ cũ giữ ID món, quyền sở hữu và nâng cấp đã lưu, còn bộ đang mặc bỏ qua các mục chưa tương thích. Khi thiếu Áo hợp lệ, hai góc cùng dùng hình thân Phi công mặc định mà không cấp cộng chỉ số. Ứng dụng chặn mua, gia hạn, cường hóa và lưu trang bị đối với các mẫu đã rút khỏi danh sách. Vũ khí và đạo cụ theo danh sách hiện có.

Chuột phải vào món trong Túi để mặc nhanh vào bản thử. Bấm lại món đang mặc giữ nguyên món đó. Áo thay cùng lúc thân, quần và giày. Nút **Lưu trang bị** xác nhận bộ đang thử. Mốc duyệt hình mới gồm vai và thân áo cân với đầu, cổ áo khớp dưới cằm, mũi và miệng đọc được, và đế giày giữ đúng đường sàn khi dùng chung bộ qua Túi và trận. [Ảnh trước và sau](../../screenshots/sd-11/can-lai-ao-co/so-sanh-avatar.png) · [Cận cảnh trong trận](../../screenshots/sd-11/can-lai-ao-co/02-sau-pha.png)

Ba Áo Phi công, Chỉ huy và Trinh sát đã phục hồi phần vai bị ống gió che trên atlas chính diện. Áo mới dùng cùng tiêu chí đối chiếu khi ẩn vũ khí và khi rút, cất trong trận. [Quy tắc vai áo và vũ khí](../design/avatar-layering-and-animation.md#quy-tắc-vai-áo-và-vũ-khí) · [Ảnh duyệt](../../screenshots/sd-11/sua-vai-ao/so-sanh-vai-ao.png)

## Chín vũ khí cơ bản và cách đeo trong trận

Bản thử SD-05 · SD-11 trên Bến Mây dùng bộ Phi công nam nhìn ngang đã duyệt về tư thế bò. Dây đeo phân theo hình dáng. Pháo, Phi Tiêu và Sấm Sét nằm chéo qua lưng. Lựu Đạn móc quai hông. Lu Gạch, Tủ Thuốc, Túi Vũ Khí, Tivi Tủ Lạnh và Giỏ Đồ nằm sát giữa lưng như kiện đeo. Các món che sau thân, dây và khóa đi qua lớp áo. Mỗi nhịp bò có vị trí đeo riêng và lật cùng hướng nhìn. Giữ nút bắn chuyển từ đeo sang thao tác cầm, thả sinh đạn hoặc tia, rồi cất lại. Bản thử dùng cơ chế giữ–thả của Gunny. Ảnh minh họa và tài liệu Gunny đã tra không công bố thông số rig hay vị trí móc, nên sơ đồ dây đeo và sprite dưới đây do Skyline Duel thiết kế. [Cách bắn Gunny PC](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/cach-ban.html) · [Vũ khí Gunny PC](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/vu-khi.html) · [Bảng trang bị Gunny PC](https://gunnypc.vnggames.com/gioi-thieu-2020/gioi-thieu-28/vu-khi-trang-bi.html)

Các vũ khí local có sát thương gốc 220 ở +0, riêng Pháo là 225 theo bảng WOW Gunny. Bán kính hố tính theo pixel trong hệ tọa độ sân. [Bảng WOW](https://gunnypc.vnggames.com/gioi-thieu-2020/gioi-thieu-28/vu-khi-trang-bi.html)

| Vũ khí | Góc | ST gốc | Hố | Pow |
| --- | --- | ---: | ---: | --- |
| Lu Gạch | 20–75° | 220 | hình thang: miệng 56, đáy 42, sâu 24 | ×1,38 |
| Lựu Đạn | 45–78° | 220 | 47 | ×1,5 (từ 2026-12-10, trước ×1,24) |
| Pháo | 20–65° | 225 | 17 | Ba viên, mỗi viên 0,40 × 1,5, trúng đủ ×1,8 |
| Phi Tiêu | 15–64° | 220 | 18 | ×1,38 |
| Tủ Thuốc | 20–63° | 220 | 22 | ×1,31 |
| Túi Vũ Khí | 25–70° | 220 | 27 | ×1,31 |
| Sấm Sét | 20–65° | 220 | 24 | Ba tia, mỗi tia 0,40 × 1,49 (trúng đủ ×1,79), bỏ qua 65% phần giáp |
| Tivi Tủ Lạnh | 50–76° | 220 | 39 | ×1,32 |
| Giỏ Đồ | 25–70° | 220 | 25 | Ba tia, mỗi tia 0,52 × 1,40 (trúng đủ ×2,18) |

- Bản local dùng cùng điểm phóng và hướng đã khóa trong loạt. Pow lấy thanh Nộ, ba tia chia hệ số mỗi viên. Công, Thủ, Nhanh và May lấy từ [bảng thuộc tính đã tích hợp](#bốn-thuộc-tính-vũ-khí-theo-gunny-wow). Chí mạng nhân 1,4 và dùng RNG riêng với gió.

- Lựu Đạn và các món cơ bản khoét bệ, trụ của Bến Mây và vật chắn của Mái nhà hoàng hôn. Hố dùng chung dữ liệu cho va chạm, cao độ đứng và minimap. Từ SD-09 (2026-12-04), sàn chính Bến Mây khoét xuyên được trong 1v1 và người chơi rơi khi hết mặt đỡ. Sàn Mái nhà, Cầu Vồng và phòng tập vẫn chịu lực. [Luật rơi](../rules/match-flow.md#rơi-sau-vụ-nổ-sd-09)
- Tiêu chí nghiệm thu gồm đủ chín món chọn được cho hai ghế, duyệt vùng tiếp xúc dây/áo và tay/vũ khí ở cả hai hướng, khớp góc và hướng phóng, test theo seed cho Nhanh và chí mạng, thấy được khác biệt độ khoét giữa Pháo và Lựu Đạn. Xem lại giá trị trên cả hai kích thước HUD và nhiều bộ đồ. Danh mục v5 đã giữ ID các món cũ và cấp thêm chín mẫu vào Túi. Phòng 1v1 chốt loại vũ khí mỗi ghế khi vào trận. Phòng tập dùng lựa chọn của P1. Hai chế độ chỉ số dự kiến ở trên vẫn thuộc SD-10.
- Nguồn sprite là ImageGen, mỗi món là một PNG trong suốt vẽ riêng cho dự án. Prompt chung yêu cầu một vật thể 2D chibi góc ngang hoặc hơi ba phần tư quay phải, viền xanh đen, đổ sáng ấm, nhìn rõ ở 24 px, nền alpha, không chữ. Mô tả hình lần lượt là lu đất nung và gạch, quả lựu hạt mầm, pháo đồ chơi tráng men, bó phi tiêu tím, túi cứu thương, túi dụng cụ khóa đồng, trượng tia sét, CRT xanh bạc hà ghép tủ lạnh và giỏ mây đựng trái cây. Các sprite đã duyệt nằm trong thư mục [arsenal](../../art/equipment/arsenal). Bộ Phi công nam dùng atlas nhìn ngang, các bộ còn lại dùng tư thế ghép lớp của rig trang phục.

### Demo Pháo với bộ Phi công nam

Gunny PC cho chỉnh góc, giữ để lấy lực rồi thả để bắn. WOW-Pháo thiên công, góc thấp, đào kém và có Pow ba tia. VNG cũng minh họa đạn thường, ba tia và Pow riêng cho Bánh Kem, một ví dụ về cách nhận ra món qua hình viên đạn và hiệu ứng. Tài liệu công khai xác nhận thao tác và vai trò. Dây đeo, vị trí tay và hoạt ảnh rút dưới đây là phương án của Skyline Duel. [Cách bắn](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/cach-ban.html) · [WOW-Pháo](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/vu-khi.html) · [Hiệu ứng đạn Bánh Kem](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/gioi-thieu-vu-khi-banh-kem.html)

| Pha | Chi tiết cần duyệt |
| --- | --- |
| Chờ và bò | Pháo xanh có miệng nòng viền cam, chiều dài mục tiêu khoảng 85% bề ngang đầu. Đeo chéo sát lưng, đầu nòng sát vai, báng vào chốt hông, dây chạy qua áo. Khi bò, Pháo đi theo trục vai–hông và lật cùng hướng nhân vật. Giữ khe với mũ và để hai tay tự do. |
| Rút và tích lực | Khi bắt đầu giữ nút bắn, tay gần nắm báng ở hông, đưa Pháo vòng ngoài thân. Tay xa đỡ dưới nòng, hai khuỷu hạ theo dáng nằm. Dùng cùng kích thước sprite qua các pha, xoay theo báng và giữ nòng dưới đường mắt. |
| Khai hỏa và cất | Miệng nòng, chớp cam và hướng viên đạn trùng nhau. Một viên xanh–cam có đuôi gió ngắn trong phát thường. Pháo giật nhẹ cùng hai tay, rồi đi ngược đường rút về chốt hông. |
| Va chạm | Chớp và bụi xuất hiện tại điểm chạm, sau đó lộ vết lõm nông trên địa hình khoét được. Dùng vị trí va chạm thật cho cả hiệu ứng lẫn vết. |

Người dùng đã duyệt concept Pháo gồm storyboard ImageGen dựa trên atlas Phi công và sprite hiện có, cùng ảnh mô phỏng trên khung Bến Mây 960×540. Khi dựng bản chạy thử, kiểm tra tỷ lệ và khoảng hở đầu nòng với mũ ở hai hướng, điểm tiếp xúc của hai tay, khớp nòng với đạn và đường trả về chốt ở 960×540 và 640×360.

### Tám storyboard theo mẫu Pháo đã duyệt

Mỗi tờ có sáu khung đeo, bò trái, rút, tích lực, ra đòn và va chạm. Dùng cùng bộ Phi công nam, bố cục Pháo đã duyệt và PNG gốc của từng món làm tham chiếu ImageGen. Ảnh tỷ lệ chơi minh họa Lựu Đạn ra đòn và Lu Gạch khi bò, ghép trên ảnh chụp Bến Mây. Các số và trạng thái HUD là của ảnh tham chiếu. Độ lớn vết va chạm trong storyboard thể hiện vai trò tương đối.

| Món | Vị trí đeo và thao tác | Đạn và va chạm |
| --- | --- | --- |
| Lu Gạch | Đế ôm lu sát lưng dưới. Kéo dây lu qua hông, đỡ đáy rồi đặt cạnh tay. | Ném một viên gạch, bụi đất nung và vết lõm vừa. |
| Lựu Đạn | Treo chéo lưng bằng dây (thay móc hông từ 2026-12-04). Một tay lấy quả, tay kia chống đất. | Quả hạt xanh bay cung cao. Hố sâu nhất nhóm, đất văng từ mép. |
| Phi Tiêu | Bao ngắn đeo chéo, che đầu nhọn và chừa phần lông tím để rút. | Rút và ném một phi tiêu, để lại vết nhỏ hình chữ V. |
| Tủ Thuốc | Túi ép vào lưng dưới bằng đai bản rộng. Nắm quai, đỡ đáy rồi đặt xuống mở nắp. | Viên nang màu hổ phách, chớp nhẹ và vết nông. |
| Túi Vũ Khí | Túi xanh có khóa đồng gắn vào đai. Kéo qua hông rồi mở ở cạnh người. | Ném món nhỏ hình tròn có ngôi sao, tia tím-vàng khi chạm. |
| Sấm Sét | Súng ngắn đeo chéo lưng, nòng hướng sau, lật theo trục nòng để báng quay vào thân (thay trượng từ 2026-12-04). Tay gần nắm báng, tay xa đỡ nòng. | Khung Pow minh họa ba viên điện tỏa từ chạc trượng, để lại vết sẫm. |
| Tivi Tủ Lạnh | Hai đai chéo giữ máy ở lưng. Nắm quai trên, đỡ đáy rồi đặt máy trước người. | Đạn vuông cyan đi từ màn hình theo góc cao, vết khoét lớn thứ hai nhóm. |
| Giỏ Đồ | Đế đỡ đáy giỏ ở lưng dưới. Cầm quai, đỡ đáy rồi đặt xuống để lấy trái cây. | Khung Pow minh họa táo, nho và cam tỏa ba đường, với vết nông và chớp nhiều màu. |

Đã duyệt tám storyboard và tích hợp cùng Pháo vào trận local. Rig dùng sprite gốc của từng món và hai điểm đặt tay theo pha. Bộ Phi công dùng atlas nhìn ngang, tách phần cẳng tay khi ra đòn để ghép tay theo món. Các bộ còn lại lấy khớp vai và màu tay áo từ trang phục đã chọn. Kích thước trong trận dùng rig unit và giữ theo từng món khi đổi từ đeo sang cầm. Lựu Đạn và Tivi dùng tư thế quỳ thấp, Pháo và Sấm Sét dùng hai tay, Phi Tiêu giữ bao trên lưng. Khi nhả phát, hiệu ứng bắt đầu từ vị trí phóng do luật trả về.

Mỗi đường đạn có mã nhánh để chuỗi hình và màu đi theo đúng viên khi một viên đã chạm. Đạn Băng và Bay vẫn dùng hiệu ứng riêng. Kích thước và biên hố bám dữ liệu địa hình của luật, còn tia, bụi, mảnh văng và màu mép hố thuộc phần hiển thị. Trên Bến Mây và Mái nhà, mép khoét dùng màu vật liệu của bản đồ. Điểm va chạm và bán kính không phụ thuộc sprite.

### Rà hiệu ứng bắn và đọc vũ khí ở kích thước chơi

Rà ngày 2026-12-04 trên Godot 4.7.2. Đã xem Túi Vũ khí, phòng 1v1 và render chờ, rút, giữ lực, phóng, bay và chạm của Súng chuẩn cùng chín món trên Bến Mây. Kiểm thêm Pháo, Lựu Đạn, Phi Tiêu, Sấm Sét và Giỏ Đồ bắn trái trên Cầu Vồng, gồm Pow của hai món cuối. Ảnh kiểm tạm ở cả hai kích thước đã dọn.

| Pha | Skyline hiện tại | Đề xuất SD-11 |
| --- | --- | --- |
| Nhìn món trong Túi và trận | Túi phân biệt tốt bằng hình, tên và khoảng góc. Chi tiết Sấm Sét hiện góc và chỉ số, còn thông tin Pow và bán kính hố nằm ở tooltip của dòng sát thương. HUD trận có tên món, minimap và trạng thái đang bay. | Đưa **Pow 3 tia** và đặc tính hố ra thẻ chi tiết khi có chỗ. Giữ HUD gọn, cải thiện khả năng theo dấu đạn trên sân trước khi thêm chỉ báo. [Chi tiết Túi](../../ui/equipment.gd#L779-L802) |
| Rút, cầm và nhả | Lựu Đạn đã lấy ở hông và theo đà bằng tay không. Phi Tiêu giữ bao trên lưng. Pháo và trượng dùng hai tay, Tivi có chân tì, nhóm Lu/Tủ/Túi/Giỏ dùng chung động tác đưa kiện ra trước. Các nhóm dùng cùng nhịp rút 0,20 s, giữ ra đòn 0,10 s và thu 0,20 s. Phi Tiêu và vật lấy từ kiện đang hiện cạnh tay khi giữ lực rồi chuyển ngay đến điểm phát chung khi nhả. | Thử ba nhịp riêng cho bắn có độ giật, ném tay và lấy đạn từ vật đeo. Căn điểm phát nhìn thấy của Phi Tiêu và nhóm kiện tại khung nhả. Làm rõ tay đỡ nòng của Pháo trước khi tinh chỉnh từng món. [Rig](../../equipment/battle_avatar.gd#L57-L116) · [Tay ném và nhóm kiện](../../equipment/battle_avatar.gd#L223-L313) |
| Bay | Trên khung 640×360, phần lớn đầu đạn chỉ khoảng 5–10 px. Hình phi tiêu, gạch và Tivi đã có nét riêng. Pháo, Sấm Sét, Túi Vũ Khí và Giỏ Đồ đều dùng lõi tròn. Phần lớn vệt là nét mảnh cùng cách vẽ, riêng Tivi dùng điểm vuông. Đầu đạn cập nhật theo bước luật 25 Hz. Trong ca Giỏ Đồ Pow bắn cao, ba chỉ báo giống nhau nằm sát dải Tiếp. | Ưu tiên viền tương phản và phân biệt bằng hình/chuyển động. Lựu Đạn lăn xoay, Phi Tiêu bám hướng bay, Pháo có đuôi khói ngắn, Sấm Sét có vệt gãy điện, Tivi có điểm ảnh, Giỏ Đồ Pow giữ ba hình quả riêng. Nếu cần, nội suy vị trí vẽ giữa hai mẫu hợp lệ. Dời hoặc gom chỉ báo ngoài khung của loạt x3/Pow để chừa khoảng cho HUD. [Vệt và chỉ báo](../../battle/arena.gd#L1115-L1149) · [Hình đầu đạn](../../equipment/battle_weapon_art.gd#L70-L128) |
| Chớp và chạm | Các phát thường dùng chung hình chớp ba tia ngắn tại điểm phóng, kể cả Lựu Đạn, Phi Tiêu và các món ném từ kiện. Va chạm đã có bụi đất, hạt vuông cho Tivi và tia dấu cộng hoặc chấm tròn theo nhóm. | Pháo chớp cam và giật về vai. Vật ném dùng vệt theo đà tay ở khung nhả. Sấm Sét phóng hồ quang, Tivi nháy ở màn hình. Thử nổ khác nhau theo vật liệu, rồi mới thêm âm thanh riêng nếu làm tiếp. Băng và Bay tiếp tục đọc theo chức năng của đạn đặc biệt. [Phát sự kiện và chớp](../../battle/arena.gd#L619-L652) · [Hiệu ứng va chạm](../../equipment/battle_weapon_art.gd#L131-L165) |

**Đối chiếu DDTank41 `7fcb552`.** `PrepareShootAction.doPrepareToShootAction()` lấy `ActionType` của mẫu đạn để chọn chuẩn bị ném hoặc nâng súng, đồng bộ clip qua `start`. `ShootBombAction` chọn khung bắn/ném, phát `shot`, tạo đạn và phát tiếng bắn, rồi thu theo `end`. `BallList.xml` giải nén zlib có các trường `FlyingPartical`, `BombPartical`, `SpinV`, `SpinVA`, `ShootSound` và `BombSound`. Ví dụ mẫu 73 có kiểu ném và `SpinV=90`, `SpinVA=0.96`. `SimpleBomb` tách hình đạn, clip nổ và hiệu ứng bay. `updatePosition()` xoay hình theo hướng chuyển động và cộng độ xoay của mẫu. `stopMoving()` gỡ nguồn hạt khi dừng. Đây là đối chiếu mã và cấu hình của bản ghim. [Chuẩn bị](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/PrepareShootAction.as#L71-L91) · [Bắn và thu](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/ShootBombAction.as#L49-L116) · [Mẫu đạn](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Tank.Request/BallList.xml) · [Hiệu ứng bay](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/SimpleBomb.as#L154-L182) · [Xoay và dừng](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/SimpleBomb.as#L356-L380)

**Phạm vi prototype đề xuất.** Thử Pháo, Lựu Đạn và Sấm Sét để so độ giật, ném tay và phát điện, có một ca Giỏ Đồ Pow để so khả năng đọc ba viên. Dùng sự kiện `launch` và `blast` cho thời điểm hiển thị. Giữ luật đạn, va chạm, hố, sát thương và nhịp lượt theo cùng seed và chuỗi lệnh. Thay đổi độ xòe x3/Pow thuộc SD-12 sau GM-13, cần đo riêng.

**Tiêu chí nghiệm thu nếu triển khai.** Nhận ra ba kiểu đạn bằng hình và chuyển động ở 640×360, kể cả khi giảm chuyển động. Điểm nhả ở tay, nòng hoặc trượng khớp điểm phóng của luật trong hai hướng trên sân phẳng và dốc. Nhả nhanh, hủy tích lực, +1/+2 và loạt x3/Pow đều trả vũ khí về vị trí nghỉ đúng lúc. Thử Băng và Bay để kiểm tra độ rõ của đạn đặc biệt. Dấu ngoài khung không che HUD. Duyệt preview trước khi đổi hình, điểm neo hoặc lớp. Chạy kiểm thử rig, HUD và luật trận.

### Bản thử Pháo, Lựu Đạn và Sấm Sét

Rà vòng đầu ngày 2026-12-04 trên bản sao Godot. Pháo nâng bằng hai tay, giật về vai sau chớp cam và để lại khói xám. Lựu Đạn lấy ở hông, giữ quả ở điểm nhả, tay theo đà và quả xoay khi bay. Sấm Sét đưa trượng vòng ngoài tay, tụ điện ở đầu trượng, phóng hồ quang và có vệt điện cho từng viên Pow. Sau lần xem đầu ở 640×360, đã tăng độ rõ của khói và tách đường nâng trượng khỏi đường nâng Pháo.

Đã xem ở 960×540 và 640×360 trên Bến Mây, bắn trái trên dốc Cầu Vồng, Pow Sấm Sét và một phát Lựu Đạn nhả nhanh ở chế độ giảm chuyển động. Ba phát đối chiếu cùng góc/lực khớp điểm chạm, HP và dữ liệu hố. `avatar_layers`, `ui_smoke` và `match_rules_items` đạt trên bản thử.

Ảnh, GIF, kịch bản chụp và bản vá dùng để duyệt là tệp tạm và đã dọn.

**Sấm Sét · vòng chỉnh 2.** Tia vàng đậm có lõi vàng sáng và viền nâu sẫm để đọc được trên nền mây. Đường gấp và tia nhánh đổi hình 12 lần/giây khi tụ, phóng, bay và chạm. Tia bám điểm phát, mẫu quỹ đạo và điểm chạm. Giảm chuyển động dùng đường gấp cố định. Ảnh và GIF ở thư mục con `sam-set-v2/`.

### Ba vũ khí chính của demo

**Quyết định ngày 2026-12-04.** Hoàn thiện ba vũ khí đại diện trước để chốt mức chất lượng chung cho cả danh mục. Pháo làm mẫu bắn có độ giật, Lựu Đạn làm mẫu ném tay, Sấm Sét làm mẫu tụ và phóng điện. *Từ 2026-12-18, dáng cầm lấy chuẩn khác: Sấm Sét cho món bắn, Lu Gạch cho món ném, Pháo là món ném ([dáng niệm lực](../design/vu-khi-gunny.md#dáng-niệm-lực-chuẩn-sấm-sét-và-lu-gạch-người-dùng-chốt-2026-12-18)).* Bản demo tập trung vào ba món này trong suốt đợt chơi thử. Những món khác chờ đợt hoàn thiện tổng thể.

Demo dùng **Pháo, Lựu Đạn và Sấm Sét**. Phòng Chỉ số thật và Phòng tập cho chọn các món demo đủ điều kiện sở hữu. Phòng Công bằng cho cả hai ghế chọn ba món, áp dụng chỉ số chuẩn và 1.000 HP nhưng giữ đặc tính gốc vũ khí. Hồ sơ đang lưu vũ khí ẩn hoặc ô trống dùng Pháo khi vào demo. Túi, Cửa hàng và Xưởng chỉ hiện các vũ khí trong danh sách demo. Việc ẩn giữ nguyên bản ghi sở hữu, món đã lưu, cấp cường hóa và động tác từng món trong mã.

**Ngoại hình ba vũ khí demo · chốt 2026-12-04.** Pháo là ống pháo hoa đỏ, Lựu Đạn là quả xanh có chốt cam, Sấm Sét là súng ngắn. Cả ba đeo chéo lưng. Sấm Sét lật theo trục nòng khi đeo và xoay về khi rút. Pháo và Sấm Sét rút qua một điểm trước ngực để không bị đầu che, rồi cầm bằng hai tay (nắm báng, đỡ nòng). Lựu Đạn lấy từ lưng bằng tay ném. Sprite cắt từ bản preview đã duyệt vào [arsenal](../../art/equipment/arsenal), nên icon Túi, Cửa hàng và đạn Lựu Đạn cũng dùng hình mới. Thông số đeo, rút và tay nằm ở `ITEMS` trong [battle_weapon_art.gd](../../equipment/battle_weapon_art.gd). Hiệu ứng Lựu Đạn đã duyệt và tích hợp; kiểm render trận thật còn lại theo [bàn giao](../STATUS.md). [Đeo, rút, ngắm, bắn](../../screenshots/sd-11/ngoai-hinh-ba-vu-khi/)

**Pow Pháo · chốt 2026-12-04, đã đổi luật 2026-12-09.** Pow của Pháo bắn **3 viên** (`shots: 3`), dùng chung cơ chế ba tia với Sấm Sét: mỗi viên mang 0,52 sát thương, hố ×0,7. Hệ số Pow hạ từ 1,64 xuống **1,5** để cả ba viên trúng thì tối đa khoảng ×2,34, ngang Sấm Sét (×2,32, chưa tính xuyên giáp). Cần chơi thử cân bằng. Pow Sấm Sét cần rà lại độ chồng của bó tia và cú chạm nhỏ, nhạt đã ghi trong lần rà trận thật. Pháo và Sấm Sét có thêm viền +ST trên đạn và nổ Pow riêng (`WeaponArt.pow_impact`).

**Cân bằng Pow A + C · chốt 2026-12-10.** Pow ba viên mạnh gần gấp đôi Pow Lựu Đạn (Skyline ×2,3, DDTank ×1,38). Sửa: phần mỗi viên thành trường `pow_shot_scale` trong `combat`, Pháo và Sấm Sét đặt 0,40 (mặc định `MatchRules.POW_SHOT_SCALE` 0,52 từng áp cho Giỏ Đồ; 2026-12-17 Giỏ Đồ đặt 0,357143, tức 0,5 mỗi viên với `pow` 1,4, theo DDTank41 `bombconfig` 7020 đạn 411 Power 0,5 × 3 viên, tổng ×1,5 thay ×2,18). Pow Lựu Đạn từ ×1,24 lên ×1,5. Ước tính Pow trúng đủ vào người cầm Lựu Đạn (chỉ số vũ khí +0, chí mạng trung bình): Lựu Đạn 294, Pháo 426, Sấm Sét 428, tức ×1,45. Tooltip Túi ghi phần mỗi viên và tổng khi trúng đủ. Cùng ngày thêm trường `pow_crater` cho Pow một viên: Lựu Đạn ×1,2 (hố 47 thành 56, DDTank Radii 65 so với 55), món khác giữ hố thường. Phân tích: [Rà ba vũ khí](../design/vu-khi-gunny.md#rà-pháo-lựu-đạn-sấm-sét-theo-dữ-liệu-gunny-2026-12-10).

**Sấm Sét v2 · chốt 2026-12-14, đang làm trên nhánh `sd-11/sam-set-v2`.** Làm lại đầu đạn, vệt tia, nổ và hố theo phương án B (đối chiếu DDTank41 và gunny-online ở [mục 10](../design/so-sanh-co-che-tran-ddtank-gunny.md)). Phát thường xanh lam, Pow vàng. Hai cổng duyệt đã qua: concept v2 và hố cháy nứt (cổng A), bản nháp trong trận (cổng B), ghi ở `captures/2026-12-14/sam-set-pow-b/README.md`.

- **Hình.** Vệt là chuỗi hạt sáng cộng màu nhả mỗi 0,03 s: phát thường sống 0,5 s, cỡ 1 → 0,4; Pow sống 0,3 s, cỡ 1,2 → 0,8 (DDTank41 `partical.xml` emitter 6 và 16). Có sợi điện chạy qua các hạt. Đầu đạn là cầu plasma, 4 tia nhấp nháy đổi khung mỗi 4 tick (gunny-online bullet9). Pow to 1,4 lần, có 5 tia và vòng tích điện. Nổ gồm chớp, sóng vòng và tia điện bò mặt đất; Pow thêm sét giáng từ trên xuống từng điểm rơi. Hố có viền cháy gợn nhẹ và vết nứt đen hình tia sét, giữ suốt trận. Muội quanh hố mờ sau 1 lượt; Pow có than hồng mờ dần trong 2 lượt. Rung màn 2 px trong 0,12 s với phát thường, 4 px trong 0,2 s với Pow.
- **Luật.** Thêm trường `pow_radius` trong `combat`: khi Nộ, bán kính sát thương nhân hệ số này. Sấm Sét đặt 1,18 (82 → 97 px mỗi viên), giống DDTank41 nơi Pow 151 có Radii 65 so với 55 của phát thường. Hố mỗi viên Pow vẫn ×0,7 (17 px), vì mặt nạ 151 của DDTank41 cũng nhỏ hơn mặt nạ 141. Hố nông theo [GM-16](sd-12-gunny-mechanics.md#gm-16--hố-nông-theo-mặt-nạ-ddtank41).
- **Nghiệm thu.** Test: Pow Sấm Sét có `radius` 82 × 1,18 trong sự kiện `blast`, phát thường giữ 82; vũ khí không đặt `pow_radius` giữ 82 khi Pow. Ảnh trong trận thật ở 960×540 và 640×360: bay, chạm, nổ giữa, nổ cuối, hố, sau 1 lượt, cho cả phát thường và Pow. `ui_smoke` đạt.

**Chờ hoàn thiện sau demo.** Súng chuẩn và các kiểu ống gió, Lu Gạch, Phi Tiêu, Tủ Thuốc, Túi Vũ Khí, Tivi Tủ Lạnh và Giỏ Đồ.

**Nghiệm thu phạm vi demo.** Ba món xuất hiện trong Túi và cả hai ghế Công bằng; Chỉ số thật tôn trọng sở hữu P1. Hồ sơ có món ẩn vào trận bằng Pháo và vẫn giữ bản ghi cũ. Cả hai ghế Công bằng dùng đúng vũ khí đã chọn với chỉ số nhân vật chuẩn. Hiệu ứng đã duyệt xuất hiện qua lối vào trận thường ở 960×540 và 640×360. [Danh sách demo](../../equipment/catalog.gd) · [Luật phòng](../rules/match-flow.md)

#### Chuẩn nghiệm thu khi mở lại vũ khí

- **Cầm và ra đòn.** Đối chiếu với món demo cùng kiểu. Duyệt tư thế đeo, rút, giữ lực, nhả và cất ở cả hai hướng, trên sân phẳng và dốc. Tay, nòng hoặc đầu phát khớp điểm phóng do luật trả về ngay cả khi nhả nhanh.
- **Đạn bay và va chạm.** Nhận ra viên đạn nhờ hình, vệt và chuyển động ở 640×360 và 960×540. Vệt bám quỹ đạo, hiệu ứng chạm bám điểm va chạm. Khi tắt bớt chuyển động, vẫn đọc được viên đạn. Với Giỏ Đồ Pow, kiểm cả ba viên và dấu báo ngoài khung.
- **Luồng trận và lưu đồ.** Kiểm hủy tích lực, +1/+2, x3/Pow, Băng và Bay theo trường hợp áp dụng. Đối chiếu điểm chạm, HP và hố với cùng seed và lệnh khi công việc chỉ sửa phần hiển thị. Chạy kiểm thử rig, UI và luật trận.
- **Mở lại món đã đạt.** Duyệt render trước, sau đó bật món trong danh sách và kiểm luồng chọn, trang bị, rèn, vào trận và đọc hồ sơ cũ.

## Màn Trang bị và xem trước

- **Bố cục**: bên trái là nhân vật lớn, các ô đồ xếp quanh. Bên phải là túi đồ chia tab Vũ khí, Chỉ số và Trang trí, có bộ lọc. Áo và mũ nằm trong tab Chỉ số. Bên dưới là bảng chỉ số hiện tại → sau khi thay, tăng màu xanh, giảm màu đỏ.
- **Trạng thái**: `committed_loadout` (đã lưu) và `draft_loadout` (đang thử). Nhân vật vẽ theo bản nháp. Chênh lệch tính bằng `resolve(draft) − resolve(committed)`. **Lưu** gửi bản nháp, **Hủy** bỏ bản nháp.
- **Thử đồ chưa sở hữu** trong cửa hàng chỉ để xem, không lưu.
- **Xem trong trận**: đổi tư thế ngắm hoặc bắn thử để thấy vũ khí, có thể thêm khung trận thu nhỏ.
- Khi làm giao diện, chạy skill `ui-flow`, `tests/ui_smoke.gd` và kiểm tra render ở 960×540 và 640×360 theo [AGENTS.md](../../AGENTS.md).
- Bố cục Túi và tab Nhân vật hiện tại theo [SD-15](sd-15-bag-info-ui.md).

### Preview ghép từng món và Túi rộng

Đã triển khai SD-11 trong Godot. Nghiệm thu bằng luồng Sảnh → Túi, đổi tab giữ nháp, lưu rồi tải lại bộ phối và vũ khí, mở phòng từ chi tiết đạo cụ và kiểm tra bố cục thực tế ở bốn kích thước bên dưới.

Tham khảo rương Thời trang riêng, thao tác mặc từng vật phẩm và công dụng của các loại đạo cụ từ Gunny PC. Hướng dẫn Launcher 3 trình bày cách phóng lớn cửa sổ qua DPI của Windows. Mốc 1600×900 là đề xuất cho Skyline Duel, tiếp nối concept 1440×810, từ viewport hiện hành 960×540. Giữ khung 16:9, thiết kế lại kích thước ô và tỷ trọng cột. Dùng bố cục gọn khi vùng khả dụng dưới 1280×720. [Túi đồ Gunny](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/mot-so-thay-doi-giao-dien-trong-phien-ban-suc-manh-thoi-trang.html) · [Mở lớn cửa sổ](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/huong-dan-mo-lon-man-hinh-game-gunny-launcher-3.html)

| Phần | Tiêu chí duyệt |
| --- | --- |
| Ghép thời trang | Nam và nữ giữ cùng tỷ lệ trong từng hàng dáng gốc, đổi áo, phối từng món, mặc cả bộ. Đổi áo giữ quần, giày và mặt. Tay nối đúng cổ tay áo, quần nối giày ở cổ chân, cổ nằm trong cổ áo và tóc sau không che mắt. |
| Bộ đồ và từng ô | Mặc bộ điền các món theo bộ. Sau đó có thể thay riêng mũ, tóc, kính, áo, quần hoặc giày. Khi đổi một món, giữ các ô khác. Khung thử chính diện và góc ¾ dùng cùng bộ phối nháp. Lưu và hoàn tác dùng trạng thái nháp hiện có. |
| Tab Trang phục | Sân thử chiếm khoảng một phần ba bề rộng để nhìn trọn người. Lưới có tìm kiếm và lọc theo nhóm. Bấm thẻ xem chi tiết, mặc hoặc tháo từ ô tương ứng. |
| Tab Vũ khí và Đạo cụ | Vũ khí có tab riêng. Đạo cụ liệt kê +1, +2, ×3, Băng và Bay cùng chi phí thể lực, điều kiện phòng và giới hạn theo luật trận. Chuyển tab giữ bộ phối đang thử. |
| Kích thước | Xem bản 1600×900 và 1280×720 sau khi tích hợp. Kiểm tra bố cục gọn ở 960×540 và 640×360, avatar đọc được mắt, cổ và tay, nút lưu và ô đang xem không che nhau. |

Ảnh được duyệt dùng atlas Phi công, Trinh sát, Bưu tá Mây, Thợ máy và bản Túi trước làm tham chiếu. Từ ảnh duyệt, ImageGen tạo nền xưởng khí cầu, hai mặt nhìn thẳng, atlas năm kiểu tóc và thân mặc áo lót trung tính. Atlas mười bộ gốc cung cấp phần áo, quần, giày và mũ Bưu tá Mây. [Quy cách lớp](../design/avatar-layering-and-animation.md#12-ghép-từng-món-trong-túi)

Vũ khí và Đạo cụ có 10 cột × 6 hàng nhìn thấy ở 1600×900 và 1280×720, cùng kích thước ô với Trang phục. Lưới rộng có 8 cột ở 960×540 và 6 cột ở 640×360. Cửa sổ desktop mở mặc định 1600×900, dùng hệ tọa độ 960×540 của các scene hiện có. Vũ khí có chín món Cơ bản và một bộ lọc Ống gió cho kho cũ. Nguyên liệu mở từ chân trang. Đạo cụ lấy thông tin và chi phí từ luật trận hiện hành, nút Mở phòng đấu dẫn đến phòng 1v1.

### Đạo cụ, Bộ mặc và Set

Đã tích hợp bản duyệt sau commit `daa62ae`. Ảnh duyệt ở `%TEMP%/skyline-review-v2/`, ảnh Godot ở `%TEMP%/skyline-revised-live-*.png`. Lưới Đạo cụ dùng cỡ ô và số cột của bản Túi rộng.

| Phần | Thiết kế và tiêu chí nghiệm thu |
| --- | --- |
| Đạo cụ | Đọc vật phẩm sở hữu và số lượng từ hồ sơ. Tìm và lọc theo Tất cả, Cường hóa, Nhiệm vụ, Nguyên liệu. Mảnh kính chuyển vào nhóm Nguyên liệu. Chi tiết cho biết công dụng và mở nơi sử dụng phù hợp, ví dụ Xưởng. Đá cường hóa và vật phẩm nhiệm vụ trong ảnh là mẫu cho nhóm kho. Bản chạy lấy vật phẩm từ danh mục và hồ sơ. |
| Hỗ trợ trận | Gọi nhóm +1, +2, ×3, Băng và Bay là Hỗ trợ trận trong phòng và HUD. Hành động đi qua luồng trận theo SD-07, dùng thể lực trận. Tab Đạo cụ của Túi chỉ đọc kho sở hữu. |
| Bộ mặc | Hiện một ô và một món bao gồm áo, quần, giày. Mặc, tháo, thử và lưu ba phần cùng một thao tác. Mũ, Tóc và Kính tiếp tục là ba ô độc lập của bộ phối cơ sở. |
| Set | Dùng một ID ngoại hình hoàn chỉnh đã vẽ sẵn, gồm mặt, tóc, phụ kiện và toàn bộ trang phục. Áp dụng một lớp ngoại hình trên bộ cơ sở. Tháo Set, hoàn tác hoặc tải lại lấy đúng bộ đã lưu bên dưới. Chỉ số mặc cơ sở và lựa chọn vũ khí vẫn lấy từ các ô tương ứng. Chọn một Set khác thay lớp ngoại hình đang dùng. Đổi Áo, Mũ, Tóc hoặc Kính khi đang mặc Set chỉ đổi đồ bên dưới, Set giữ nguyên. Theo Set của DDTank 4.1 (`pnkl1999/DDTank41` · `7fcb552`, `BaseCharacterLoader.drawCharacter`), mũ, tóc, kính đang mặc bị che nhưng vẫn lưu và vẫn tính chỉ số. Đầu của từng Set khai ở `ProfileArt.SET_HEADS`: Phi công tóc ngắn và mũ Phi công, Trinh sát tóc ngắn, Thuyền trưởng tóc vuốt và tạm chưa đội mũ đến khi hình mũ được duyệt. **Rà 2026-12-10:** chỉ Set Phi công và Nhẫn Giả Gió đạt (thân model B đủ đứng, nằm, bò, cầm; đầu riêng). Set Thuyền trưởng và Trinh sát còn thân atlas cũ, tay duỗi dài khi bắn và không có đầu riêng, nên ẩn bằng `Catalog.HIDDEN_SETS` chờ làm lại; bản đã sở hữu vẫn lưu. |
| Hồ sơ cũ | Giữ bộ phối đã lưu trong giai đoạn chuyển tiếp, kể cả ba phần đến từ các bộ khác nhau. Chỉ thay cả ba phần khi người chơi chọn Bộ mặc mới. Chuyển ID outfit gốc thành Set khi hồ sơ biểu diễn ngoại hình phủ toàn thân. Với bộ phối đã tách lớp, giữ hình đang mặc khi tải lại. |
| Ví | Hiện Vàng, Xu và Xu khóa. Gỡ các lối vào nạp và đổi Xu mô phỏng khỏi client. Khoản cộng 100.000 mỗi loại ngày 2026-12-02 được ghi một lần vào sổ của hồ sơ chơi thử local. |

Gunny PC mô tả Set Quần Áo là lớp hóa trang che ngoại hình đang mặc. Skyline Duel áp dụng cách phủ toàn thân cho Set, đồng thời gom áo, quần và giày vào một Bộ mặc cơ sở. [Thời trang Gunny PC](https://gunnypc.vnggames.com/gioi-thieu-2020/gioi-thieu-28/thoi-trang.html)

### Duyệt hồ sơ nhân vật và Áo trọn bộ

Áo dùng đủ lớp hình từ cổ xuống trên cùng rig. Chốt đầu nhìn ngang, lớp gần/xa và chuẩn ghép mũ, tóc, kính trên một Phi công trước. Sau đó dùng một Áo thay thế và một kính đeo mắt để nghiệm thu cách thay món. [Khung mẫu và quy trình thử đổi đồ](../design/avatar-layering-and-animation.md#16-khung-mẫu-tối-thiểu-cho-trang-phục-trong-trận)

Đã tích hợp luồng Túi và Cửa hàng. Giá áo đang bán giữ theo danh mục. Hình xem thử và thẻ hàng hiển thị cả bộ. Một giao dịch cấp đủ các mảnh còn thiếu. Các kiểu ống gió vẫn dùng ID ngoại hình đã sở hữu. Khi đọc hồ sơ cũ, nâng cấp của Súng chuẩn lấy XP và bậc cao nhất theo từng thuộc tính từ các kiểu đã có. Xưởng và tính chỉ số trận dùng chung mục Súng chuẩn.

Bản bố cục mới nhất theo ảnh Túi người dùng gửi. Thanh tab trên cùng, bên trái là hồ sơ với năm ô quanh nhân vật và hai hàng chỉ số bên dưới. Bên phải là lưới kho 8 cột × 5 hàng, tìm kiếm và bộ lọc ở trên, chi tiết món và nút Lưu ở chân lưới. Ô trống và ô đã chọn phân biệt bằng nền và viền. Dùng đồ mẫu có sẵn của Skyline Duel trong bản render. [Túi nhân vật theo ảnh tham chiếu](../../screenshots/sd-11/tui-nhan-vat-theo-mau-preview.png)

Túi nhân vật đặt người mặc ở giữa cột trái, các ô **Mũ/Nón**, **Áo**, **Tóc**, **Kính**, **Set trang bị** xếp hai bên, chỉ số và Lưu ở dưới. Cột phải là kho của ô đang chọn, có tên món và hành động mặc hoặc tháo. Ảnh tham khảo Gunny PC đặt hình người mặc và ô thời trang cạnh lưới sở hữu. Skyline còn dùng các tab Trang phục, Vũ khí, Đạo cụ trong luồng Túi. [Túi Gunny PC](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/mot-so-thay-doi-giao-dien-trong-phien-ban-suc-manh-thoi-trang.html)

- **Áo** là tên hiển thị của một món trọn bộ gồm áo, quần và giày theo quyết định trước. Cửa hàng có một thẻ, một giá và một giao dịch cho cả bộ. Xem thử, mua, mặc và tháo đều áp dụng trọn bộ. Cửa hàng gộp các mục áo, quần và giày lẻ vào nhóm Áo. Kho cũ giữ quyền sở hữu và bộ đang mặc khi nâng dữ liệu. Kiểm tra lúc tích hợp rằng một giao dịch thiếu số dư hoặc bị phát lại không cấp một phần bộ hoặc thu thêm tiền.
- **Set trang bị** là lớp ngoại hình toàn thân. Khi mặc, hồ sơ vẫn giữ bộ phối cơ sở và chỉ số của nó. Tháo Set thấy lại bộ phối trước đó. Mũ/Nón, Tóc và Kính là ba ô riêng trong hồ sơ cơ sở. Vũ khí chọn ở tab Vũ khí đã duyệt.
- Giá, số dư và chỉ số trong ảnh phục vụ duyệt bố cục. Áo mới và Set mới phải khai báo được lớp và neo chung cho đứng, bò và nằm bắn. [Túi nhân vật](../../screenshots/sd-11/tui-nhan-vat-preview.png) · [Cửa hàng nhóm Áo](../../screenshots/sd-11/cua-hang-ao-preview.png) · [Chuẩn trang phục khi bò](../design/avatar-layering-and-animation.md#14-giữ-bò-sát-đất-và-nằm-bắn)

### Cường hóa, Hợp thành và Dung luyện cấp 1–5

Đã triển khai Xưởng local. Tham chiếu cách dùng đá để tích điểm cường hóa, bốn đá thuộc tính, cấp đá cao thay cấp cũ cùng thuộc tính và dung luyện bốn viên giống nhau. Các mức XP, tỷ lệ, phí và chỉ số dưới đây là cấu hình chơi thử của Skyline Duel. [Cường hóa Gunny PC](https://gunnypc.vnggames.com/huong-dan/cap-2/cuong-hoa.html) · [Hợp thành Gunny 1](https://gunnypc.vnggames.com/su-kien-2020/gunny-1-phien-ban-thu-nghiem/hop-thanh-5340.html)

| Cấp đá | Hợp thành | Điểm thuộc tính sau khi hợp thành |
| --- | --- | --- |
| 1 | 80% | +10 |
| 2 | 50% | +20 |
| 3 | 30% | +30 |
| 4 | 10% | +40 |
| 5 | 5% | +50 |

- **Cường hóa theo gunny-online (thay luật XP và bảng Gunny PC từ 2026-12-08).** Luật, màn Xưởng và nguồn ở [mục riêng](#cường-hóa-theo-gunny-online). **Chỉ nón, áo và vũ khí được Cường hóa** (người dùng chốt 2026-12-10; kính, nhẫn, vòng tay không). Nón hoặc áo cộng **Hộ giáp**, không cộng Thủ: `round(Hộ giáp gốc × 1,1^cấp) − gốc` theo DDTank41 `Game.Server/GamePlayer.cs` `GetBaseDefence` và `getHertAddition` (commit `7fcb552`), tối đa +12 như vũ khí (nâng từ +5 ngày 2026-12-08). Hộ giáp gốc 60 cho +12 ra 188 (+128). Hộ giáp lấy từ `Catalog.item_stats` của chính món đó (`Economy.guard_bonus`). Vũ khí rèn tới +12 và tăng sát thương gốc theo [công thức lũy tiến](#công-thức-sát-thương-cường-hóa-theo-gunny-pc).
- Hồ sơ từ luật XP giữ cấp đã đạt. Phần XP lẻ giữa hai cấp bị bỏ. `LEVEL_XP` chỉ còn dùng để đọc hồ sơ cũ.
- Hợp thành tiêu một viên và 80 Vàng nhân cấp đá. Chu Tước tăng Công, Huyền Vũ tăng Thủ, Thanh Long tăng Nhanh, Bạch Hổ tăng May mắn. Icon (concept phối màu duyệt 2026-12-08): quặng mờ, khác đá cường hóa là ngọc bóng; dáng lên dần từ quặng vụn tới viên mài; C4 và C5 khắc lông vũ, mai rùa, gió cuộn, vuốt hổ, C1–C3 để trơn. Bạch Hổ đổi từ tím sang vàng `#f2d582` như Gunny. Icon đá cường hóa, đá Hợp thành và bùa là PNG 192×192 trong `art/items/stones/<id>.png` (cổng B duyệt 2026-12-08), vẽ qua `S.material`; ô không ghi chữ C1–C5 vì dáng và màu đã phân biệt cấp. Thành công thay bậc thấp hơn của cùng thuộc tính. Thất bại giữ bậc đã có. Nón, áo và vũ khí dùng được cả hai thao tác. Kính, nhẫn và vòng tay chỉ Hợp thành (`Economy.FORGE_SLOTS`, `ENHANCE_SLOTS`, xét theo slot chứ không theo `kind`). Mỗi bậc cộng +10 (`Stones.COMPOSE_PER_TIER`) lên chỉ số của món; đồ chưa ép đá có 5 mỗi chỉ số, nên ép bậc 5 thành 55.
- **Chỉ số của đồ không phải vũ khí (chốt 2026-12-10).** Mặc định theo slot trong `catalog.json` → `slot_stats`: Công, Thủ, Nhanh, May mỗi chỉ số 5, cộng Hộ giáp 60 cho nón và áo. Một món có thể ghi đè từng khóa bằng trường `"stats"` của chính nó (dành cho trang bị xịn trong gacha), `Catalog.item_stats` gộp hai tầng. Cấp Cường hóa và bậc Hợp thành lưu trong bản ghi của người chơi (`enhance_level`, `composition`), `Economy.upgrade_stats` cộng lúc chạy, không ghi vào món. Hộ giáp tính vào Lực chiến; phần giảm sát thương trong trận (G17) đang làm ở phiên khác, chưa chốt ở đây.
- Dung luyện tiêu bốn viên cùng loại và cấp cùng 20 Vàng nhân cấp đá. Thành công nhận một viên cùng loại ở cấp kế, trượt mất cả bốn viên và phí; [bảng tỷ lệ](#hợp-thành-và-dung-luyện-cơ-chế-tỷ-lệ-và-nợ-chờ-yêu-cầu). Cấp 5 là giới hạn.
- Hồ sơ local có gói đá chơi thử khi nâng dữ liệu lần đầu. Mỗi lượt nhận thưởng trận 1v1 cấp một đá cường hóa và một đá thuộc tính cấp 1 theo mã trận. Sổ cái lưu Vàng, số lượng đá, kết quả và biên nhận cùng giao dịch. Có ca kiểm tra lặp biên nhận, thiếu đá, giữ bậc khi thất bại và giới hạn cấp.
- Trận chụp chỉ số từ bộ đã chọn khi vào sân. Cấp cường hóa và Hợp thành của P1 lấy từ hồ sơ. Công, Thủ, Nhanh và May dùng cùng [quy tắc thuộc tính](#bốn-thuộc-tính-vũ-khí-theo-gunny-wow).

### Cường hóa theo gunny-online

Người dùng chọn cơ chế, bố cục và cách triển khai của gunny-online ngày 2026-12-08, thay bảng Gunny PC bên dưới. Nguồn: `gunny-online-main` (Gunny Java 7.9.22) commit `65a65c7`, `client/src/ForgeRules.java` (`BASE_CHANCE`, `chance`, `result`) và `client/src/ForgeScreen.java` (`draw`, `upgrade`, `tick`). Ảnh giao diện lấy từ gói `public/downloads/e6.zip` của repo đó, chỉ để tham khảo.

| Cấp muốn lên | +1 | +2 | +3 | +4 | +5 | +6 | +7 | +8 | +9 | +10 | +11 | +12 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Một đá cấp 1 | 80% | 60% | 40% | 25% | 15% | 9% | 5% | 2,5% | 1,2% | 0,6% | 0,3% | 0,15% |

- **Tỷ lệ** cộng đóng góp của 1–3 viên đá cường hóa, có thể trộn cấp hoặc lấy nhiều viên trong cùng chồng. Mỗi viên đóng góp tỷ lệ trong bảng × 2^(cấp đá − 1). Nhân tổng với hệ số bùa may (1,15, 1,25 hoặc 1,5), rồi giới hạn ở 100%. Ví dụ đá C1 + C3 + C5 lên +9 có tỷ lệ gốc 1,2% × (1 + 4 + 16) = 25,2%.
- **Thất bại** giữ cấp khi trang bị đang dưới +5. Từ +5 trở lên tụt một cấp, trừ khi dùng Bùa bảo vệ. Đá và bùa đã chọn bị tiêu cả khi thành công lẫn thất bại. Cường hóa **không thu Vàng**.
- **Bùa** là hai vật phẩm mới trong kho đá: `charm_lucky` (Bùa may mắn 25%) và `charm_protect` (Bùa bảo vệ). Hồ sơ mới nhận 2 viên mỗi loại. Chốt 2026-12-08: mua bằng Vàng ngay trong tab Cường hóa, nút "Mua" cạnh mỗi ô tích bùa, mỗi lần một viên. Bùa may 200 Vàng, Bùa bảo vệ 300 Vàng (`Stones.CHARMS.price`, cùng giá khu Rèn của Cửa hàng SD-16). Giữ tối đa 99 viên mỗi loại. Code: `Economy.charm_price`, `charm_problem`, `buy_charm`; sổ giao dịch ghi `buy_charm` kèm `item_id`. Chốt thêm 2026-12-08: ba bậc bùa may như Gunny, `charm_lucky_15` (×1,15), `charm_lucky` (×1,25), `charm_lucky_50` (×1,5); mỗi lượt chỉ đặt **một** bùa may. Giá 120 và 600 Vàng (25% vẫn 200), bán ở Xưởng và khu Đạo cụ của Cửa hàng. Code: `Stones.LUCKY_CHARMS`, `CHARMS[id].multiplier`, `Stones.luck_charm`; yêu cầu rèn ghi id bùa may ở trường `lucky` (`true` cũ vẫn hiểu là bùa 25%). Ô Bùa may trên bàn rèn hiện bùa đang dùng hoặc bùa chọn gần nhất, nút Mua mua đúng bùa đó; bấm bùa may khác ở lưới Đạo cụ để đổi loại. Icon: lá bùa giấy trong `art/items/stones/` (tích hợp 2026-12-08). Icon (concept duyệt 2026-12-08, `captures/2026-12-08/sd11-bua/out/concept/cong-a-bua-v2.png`): lá bùa giấy góc gập, đuôi én, dấu in giữa; may 15% đỏ, 25% vàng, 50% bảy sắc, chống hạ cấp xanh nhạt có khiên.
- **Trần cấp giữ theo Skyline**: vũ khí, mũ và áo cùng +12 (gunny-online lên +15). Luật tụt cấp áp cho cả ba. Mũ hoặc áo +12 cho +24 Thủ.
- **Chữ kết quả** theo `forge789` của gunny-online: "Thành công !!" đỏ viền trắng, "Thất bại . . ." xám nhạt viền đậm, chữ đậm tròn (Baloo ExtraBold) có bóng, nổi lên trên ô trang bị rồi mờ dần.
- **Màn Xưởng, tab Cường hóa** theo ảnh Tiệm rèn Gunny PC người dùng gửi (2026-12-08), thay bố cục `ForgeScreen` cũ. Bàn rèn bên trái: cột bùa có ô Bùa may và Bùa bảo vệ, mỗi ô kèm nút "Mua · giá"; ô trang bị ở giữa với ba ô đá trên, phải, dưới. Bấm trái hoặc phải lên ô đá đầy để bỏ một viên. Bấm trái ô trống để thêm đá cấp vừa chọn. Cột số đọc: cấp "+a → +b" (ở trần ghi "tối đa"), Tỷ lệ gốc, Bùa may, Tổng, hậu quả khi trượt, ô tích Liên tục, nút Cường hóa. Bên phải hai lưới 7×2: ① Trang bị, ② Đạo cụ gồm đá cường hóa và bùa. Bấm trái hoặc phải lên một chồng đá để thêm một viên vào bàn. Ô bùa trống khi vào Xưởng, như ô đá. Bấm bùa ở lưới (trái hoặc phải) hoặc bấm ô trống để đặt vào; bùa nằm trong ô là được dùng, bấm lại ô để bỏ. Liên tục rèn lại sau 0,7 giây cho tới khi bấm Dừng, thiếu đá hoặc bùa đang đặt, hoặc chạm trần. Tự dừng thì hiện bảng thông báo ghi nguyên liệu thiếu, nút "Đã hiểu" để đóng (chốt 2026-12-09). Kết quả hiện chữ "Thành công!" hoặc "Thất bại" nổi lên trên ô trang bị. Không làm hàng Guild, VIP và nút mua đá vì Skyline chưa có các nguồn này; đá bán ở khu Cường hóa của Cửa hàng SD-16.
- **Nghiệm thu SD-11:** Thêm và bỏ từng viên bằng chuột phải, bỏ hết được, chặn viên thứ tư và số lượng vượt kho. Kiểm tra tỷ lệ trộn cấp, trừ đúng số lượng từng cấp và chặn rèn liên tục khi thiếu đá cho tổ hợp đang dùng.
- **Code:** `Stones.BASE_CHANCE`, `Stones.enhance_chance`, `Stones.enhance_result`, `Economy.enhance_request`, `Economy.enhance`, `ui/forge_panel.gd` (`_build_enhance`). Kiểm thử trong `tests/ui_smoke.gd` (`_check_stones` và mục Xưởng). Kịch bản chụp: `tools/captures/sd11_forge_enhance.gd`.
- **Icon đá:** đá cấp 1–4 đổi màu cả viên như gunny-online. Đá cấp 5 làm lại thành đá cầu vồng bảy màu. Brief giao Codex: `captures/2026-12-08/sd11-da-cuong-hoa/BRIEF.md`, qua hai cổng duyệt.

### Hạng vũ khí theo cường hóa (+4, +8, +12)

Đã tích hợp 2026-12-09, người dùng duyệt. **Thay bằng vòng Nimbus 2026-12-15**, người dùng duyệt cổng A và cổng B. Vũ khí cường hóa tới mốc thì ô Túi đổi viền và một [vòng Nimbus](../design/gunny-reference-sources.md#hào-quang-nimbus-theo-cấp-cường-hóa) xoay sau lưng nhân vật. Chỉ đổi ngoại hình, không luật hay chỉ số nào đọc hạng. Chỉ áp cho vũ khí; mũ, áo vẫn chỉ có nhãn "+N".

| Mốc | Viền ô trong Túi | Vòng Nimbus sau lưng |
| --- | --- | --- |
| +4 đến +7 | Lam `#0FA4FF`, mảnh 1 px | Vành văn tự bản rộng hai hàng chữ, quay thuận 22 giây một vòng |
| +8 đến +11 | Lá `#0AAA2D`, 2 px | Vòng đôi có sao tám cánh và mắt ở tâm, quay thuận 14 giây một vòng |
| +12 | Đỏ `#D70A19`, 2 px, thêm viền trong và nền ửng đỏ | Vành chữ quay ngược và ấn lục giác quay thuận, mỗi lớp 9 giây một vòng |

- **Hình:** phong cách v3, nét sáng mảnh có dải rune (v2 bị loại vì giống sticker, v4 vì quá trơn). Trên nền sáng, trộn thường với alpha theo độ sáng; lá và đỏ có viền tối mảnh bên dưới. Texture 512 px có mipmap ở `art/equipment/nimbus/`, xuất bằng `captures/2026-12-15/nimbus/out/ingame/xuat-texture.py` từ `captures/2026-12-15/nimbus/v3-ba-moc/dung.py`. [Ảnh duyệt cổng A](../../screenshots/sd-11/nimbus/v3-ba-moc-duyet.png)
- **Vị trí:** vòng nằm sau nhân vật. Chiều cao chuẩn H = 53 px rig (trung vị 80 tổ hợp mũ × tóc), để vòng không đổi cỡ khi đổi mũ; mào Tù Trưởng nhô qua đỉnh vòng 2 px. Đường kính nhìn thấy 1,05 H, đáy cao hơn chân 0,10 H, đỉnh cao hơn đỉnh mũ 0,15 H.
- **Phạm vi:** chỉ ở avatar qua `FigureStage` (Túi, thẻ Nhân vật, Cửa hàng, ghế Phòng chờ), không trong trận. Ở ghế Phòng chờ, nhân vật và vòng vẽ 85% cỡ vừa thẻ (`FIGURE_SHARE` trong `ui/hub.gd`, duyệt 2026-12-16 sau phản hồi chơi thử 15-12 rằng vòng +12 quá to): vòng nằm gọn trong thẻ, không chạm nhãn "Chủ phòng". Bản đầu giữ cỡ nhân vật, vòng tràn mép thẻ 5–7 px. [Trước/sau 960](../../screenshots/sd-11/phong-thu-nho/01-tran-don-truoc-sau-960.png), [640](../../screenshots/sd-11/phong-thu-nho/02-khieu-chien-truoc-sau-640.png). Không có hiệu ứng thở.
- **Mã:** `equipment/nimbus.gd` (`Nimbus.draw`), gọi một lần trước rig trong `FigureStage.draw`. `equipment/gear_rank.gd` giữ `tier_for`, `tier_of`, `slot_border`; Túi gọi viền ở ô lưới và ô Vũ khí đang đeo. Hạng lấy từ `Economy.weapon_level` của vũ khí đang đeo. Vũng sáng, cột sáng và bong bóng cũ đã xóa. Sét quanh người giữ trong `GearRank.lightning` cho đợt cường hóa mũ và áo, hiện chưa màn nào vẽ.
- **Nghiệm thu:** `ui_smoke`, `avatar_layers`, `art_import` đạt. Kịch bản `tools/captures/sd11_nimbus.gd` chụp năm khung × ba mốc ở 960×540 và 640×360. [Tờ 960](../../screenshots/sd-11/nimbus-tich-hop/tong-960.png), [tờ 640](../../screenshots/sd-11/nimbus-tich-hop/tong-640.png), [phóng 2×](../../screenshots/sd-11/nimbus-tich-hop/zoom.png). Brief: `captures/2026-12-15/nimbus/BRIEF.md` (cổng A), `BRIEF-CONG-B.md` (cổng B); ghi chú cổng B của Codex `captures/2026-12-15/nimbus/out/ingame/GHI-CHU-INGAME.md`.
- Bản cũ 2026-12-09 (viền vàng, tím, đỏ; vệt sáng vàng, cột tím có 9 bong bóng, sét đỏ-đen) tra trong lịch sử Git của tệp này.
- Cùng đợt, nhân vật trong khung Túi thu còn 3/4 (`PREVIEW_SCALE` 2.475 thay 3.3) để trang phục và hiệu ứng có chỗ.
- Các bước đã bỏ: hào quang vẽ trên sprite vũ khí (người dùng thấy không cần), rồi bản hai mốc +8, +12 với vòng quanh người.
- **Khung nhân vật dùng chung (2026-12-10, người dùng chọn phương án A):** mọi màn có hình nhân vật (Túi, Thẻ Nhân vật, Cửa hàng, Phòng chờ ghế lớn, ghế nhỏ và khung đối đầu) vẽ qua `equipment/figure_stage.gd`: `layout(area)` tính scale và chân sao cho mũ cao nhất cùng vòng Nimbus nằm trong khung, `disc` vẽ nền tròn, `draw` vẽ vòng Nimbus rồi nhân vật. Hạng lấy bằng `GearRank.tier_of(profile, loadout)`. Sửa khung hay vòng ở một chỗ là sửa mọi màn. Từ 2026-12-15 thẻ Nhân vật vẽ ở cỡ vừa khung đầy đủ (`layout(area, max_scale, share)` với `share` 1,0) để nhân vật cao ~70% khung chân dung theo phản hồi chơi thử; các màn khác giữ `FIT_SHARE` 0,75.
  - Số đo từ ảnh render mọi mũ × tóc ở scale 1.0: mũ Tù Trưởng cao 63 px, rộng ±26 px; mọi mũ khác dưới 54 px. Khung chừa 64 px cao và 30 px mỗi bên, scale tối đa 2.475 (cỡ Túi đã duyệt).
  - Phòng chờ hiện hạng của người chơi 1; ghế khách chưa có hồ sơ nên không có hạng. Luật Công bằng bỏ cường hóa nên không hiện vòng.
  - Cửa hàng trước vẽ scale 3.1, chân sát đáy khung 168 px và bị cắt; nay thu theo khung (khoảng 2.2).
  - Việc còn lại tách thành HK-1 và HK-2 ngay dưới. Chân dung HUD 38 px (khung cắt, không đủ chỗ) không làm hào quang, ghi lại để khỏi bàn lại.

**HK-1 · Ghế nhỏ ở Phòng chờ (thuộc SD-02, `ui/hub.gd`) — ĐÃ LÀM.** Ghế nhỏ (158×134 ở Khiêu chiến) vẽ nhân vật cỡ 1.0 vì tag "Chủ phòng" và "Đã chuẩn bị" chiếm góc trên. Đã thu tag trên ghế nhỏ thành nhãn 36×18 ("Chủ", "Sẵn", tooltip giữ chữ đầy đủ) đặt hai góc, nhân vật bắt đầu từ y = 6 (`SMALL_TOP`), mũ không chạm tag. Sau đó người dùng muốn avatar nhỏ lại còn 75% ở mọi màn (`FigureStage.FIT_SHARE = 0.75`), nên ghế nhỏ cao khoảng 64 px với mũ Tù Trưởng; tiêu chí 70 px bên dưới không còn áp dụng. Ghế lớn giữ nguyên.
- Nghiệm thu: ở 960×540 và 640×360, nhân vật ghế nhỏ không bị cắt và không chạm tag với mũ Tù Trưởng; tag, dòng tên và hào quang không chồng nhau; `tools/captures/sd11_khung_nhan_vat.gd` in `PASS`; `ui_smoke` đạt; ảnh Phòng chờ 1v1, Khiêu chiến 2v2 trước và sau.
- Đã kiểm 640×360 (2026-12-10): mũ Tù Trưởng +12 ở Trận đơn và Khiêu chiến, tag "Chủ"/"Sẵn", ô vũ khí, tên và dòng Lv·HP không chồng nhau, hào quang không lấn vào tên. Ảnh ở `captures/2026-12-10/hk1/hk1-chieftain-m0-640.png` và `m2-640.png` (m0 Trận đơn, m2 Khiêu chiến). Còn lại: chữ tên và Lv·HP ở 640×360 chỉ cao khoảng 8–9 px, cùng điểm yếu chữ phụ đã ghi ở SD-05, chưa xử lý.

**HK-2 · Hào quang Pow (Nộ) trong trận — ĐÃ LÀM (hai cổng duyệt 2026-12-10).** Chốt 2026-12-10: người dùng hủy hào quang hạng vũ khí trong trận, rồi duyệt làm hào quang cho Nộ theo ảnh [11](../../tham-chieu/sd-11/11-sa-sung-dien-vang-xanh.png) và [12](../../tham-chieu/sd-11/12-sa-sung-dien-vang-trang.png): nhân vật phát sáng vàng, sét trắng viền xanh nhạt.
- **Quyết định (người dùng làm rõ 2026-12-10):** hào quang Pow **chỉ có trong trận**, hiện khi **thanh Nộ đầy** (`MatchRules.rage[seat] == MAX_RAGE`) và mất khi phát Pow tiêu Nộ về 0. Cả hai bên cùng thấy. Ngược lại, **mọi hiệu ứng hạng vũ khí (nay là vòng Nimbus) chỉ ở avatar** (Túi, Thẻ Nhân vật, Cửa hàng, Phòng chờ qua `FigureStage`); trong trận không có gì cho biết người đó +12. `battle/arena.gd` vốn không gọi `GearRank`, giữ nguyên như vậy. Concept và ảnh duyệt của Pow chụp trong trận, không chụp ở Túi.
- **Mã:** `equipment/pow_aura.gd` (`draw(canvas, feet, height, time, strength, front)` gọi hai lần quanh `rig.draw`, và `burst(canvas, feet, height, age)` cho vòng sáng lúc thanh vừa đầy). Phần sét dùng `LightningBolt.draw` với thân trắng, viền và quầng xanh (thêm tham số `glow`, mặc định như cũ) cộng một viền xanh đậm rộng để đọc được trên nền trời. `strength` do arena làm mờ dần vào và ra theo từng ghế; luật trận không biết tới tệp này. Tham khảo: Gunny Java 7.9.22 `65a65c7`, `client/src/PhoneCanvas.java:3329-3330` (`hudPowAura` vẽ sau nhân vật khi `rage >= 100`).
- **Hình (bản 3, cỡ trận):** ánh sáng vàng hắt từ mặt đất lên (vũng sáng dưới chân, cột sáng cao 1,55 lần người, cạnh mờ dần, quầng vàng sau thân); sét **trắng viền xanh đậm** giật ngẫu nhiên quanh người, dựng như +12 nhưng to hơn (12 ô vòng quanh thân, tia dài 0,45–0,85 lần người, hiện đột ngột rồi mờ); vòng sáng 0,3 giây khi thanh vừa đầy, tắt dần 0,2 giây sau phát Pow. Độ mờ lớp vàng tối đa 0,72. Mọi kích thước là tỷ lệ của chiều cao nhân vật trong trận (50 px).
- **Thanh buff sau khi bắn — hai cổng đã duyệt, đã tích hợp:** người dùng giao trợ lý tự dựng. Bản 2 tối giản: chỉ icon buff ở chỗ dải "Đang bật" cũ, khóa lại sau khi bắn cho cả hai bên thấy, Nộ có icon và quầng vàng riêng. [Concept và phân tích](../design/pow-buff-strip-prompt.md#concept-trợ-lý-tự-dựng-cổng-a-2026-12-10)
- **Cổng A (duyệt 2026-12-10):** chụp trong trận Cầu Vồng với lớp phủ vẽ hào quang, chưa sửa arena.
- **Tích hợp:** `battle/arena.gd` `_advance_pow_aura()` (mỗi bước vật lý: bật khi thanh đầy và ghế còn sống, Phòng tập không có; vào 0,15 s, ra 0,2 s; vòng sáng từ lúc thanh vừa đầy) và hai lời gọi `PowAura.draw` quanh `rig.draw` trong `_draw`, cao 50 px (`POW_AURA_HEIGHT`). Luật trận không đổi.
- **Cổng B (duyệt 2026-12-10):** `tools/captures/sd11_hao_quang_pow.gd` chạy arena thật: P1 đầy Nộ, vừa đầy, P2 đầy, bật Nộ rồi bắn Pow thật (thanh về 0, hào quang tắt dần), sau Pow, và ảnh phóng 3× tám khung 80 ms, ở 960×540 và 640×360, trong `captures/`. `ui_smoke` đạt.
- Nghiệm thu: ở 960×540 và 640×360 hào quang không che mặt, đạn hay đường ngắm; chỉ hiện ở ghế có thanh Nộ đầy và mất sau phát Pow; Phòng tập không hiện; `ui_smoke` đạt.

**HK-3 · Sét +12 theo cơ chế "sẹt điện" (thuộc SD-11, sửa `GearRank._strike`) — ĐÃ LÀM (`aa037ec`, 2026-12-10).** Người dùng gửi hai ảnh tham chiếu ([11](../../tham-chieu/sd-11/11-sa-sung-dien-vang-xanh.png), [12](../../tham-chieu/sd-11/12-sa-sung-dien-vang-trang.png)) và muốn lấy cơ chế sét bám người, số lượng ít hơn. Giữ tông đỏ-đen đã duyệt.
- Khác hiện tại: sét nay giật lơ lửng cách người 0,26–0,5 chiều cao, một đường gấp khúc cố định suốt 0,22 giây. Ảnh tham chiếu thì tia **bám vào thân**, ngắn, nhiều nhánh, **đổi hình liên tục** (nhấp nháy) và có chấm sáng ở gốc tia.
- Đề xuất: 2–3 tia cùng lúc (ảnh mẫu có 8–10); gốc tia nằm trên thân (cách trục khoảng 0,18 chiều cao, cao 0,1–0,8); tia dài 0,15–0,3 chiều cao, 5–6 khúc, một nhánh phụ; mỗi tia sống 0,25–0,4 giây nhưng đổi hình mỗi 0,05 giây; chấm sáng đỏ ở gốc; vẽ trước hoặc sau người như hiện tại. Cột sáng và bong bóng +8 giữ nguyên.
- **Hình dáng tia (người dùng chốt 2026-12-10, tham chiếu ảnh [11](../../tham-chieu/sd-11/11-sa-sung-dien-vang-xanh.png) và [12](../../tham-chieu/sd-11/12-sa-sung-dien-vang-trang.png)):** mỗi tia là **một dải duy nhất, không rẽ nhánh**; **nhọn ở cả đầu lẫn đuôi**, thân ở giữa to hơn; đường đi gãy gắt, ít khúc; lõi sáng trong thân đỏ, viền tối, quầng mờ. **Nhịp:** xuất hiện ngẫu nhiên và ngắn (0,16–0,28 giây), **hiện đột ngột ở độ sáng đầy đủ rồi mờ dần** tới biến mất; không đổi hình giữa chừng. **Ghi nhớ:** người dùng sẽ dùng lại hình dáng này để rework súng Sấm Sét (`weapon_lightning`: thân súng, đạn sét giật), nên mã vẽ tia nên tách thành hàm dùng chung khi tích hợp, không viết riêng cho `_strike`. Mã mẫu: `tools/captures/sd11_set_dien_cong12.gd` (`arcs`, `_bolt`, `_ribbon`).
- Quy trình hai cổng: Cổng A là ảnh động mẫu: B vừa, C dài to, và **D = mỗi tia ngẫu nhiên là B hoặc C, 10 ô chia đều quanh người** (tia phần đầu vẽ phía sau người để không che mặt, tia phía dưới không chạy quá chân) ở cỡ Túi và cỡ trận, trong `captures/`; duyệt xong mới sửa `_strike` và chụp bản ingame cho Cổng B.
- Nghiệm thu: tia bám thân và nhấp nháy, không quá ba tia cùng lúc; ở cỡ Phòng chờ ghế nhỏ và cỡ trận vẫn đọc ra là sét, không che mặt nhân vật; `tools/captures/sd11_khung_nhan_vat.gd` in `PASS`; `ui_smoke` đạt.

![Túi ở +0, +4, +8, +12](../../screenshots/SD-11/hang-vu-khi/01-tui-bon-muc-1440.png)

Chuyển động: [+8 bong bóng](../../screenshots/SD-11/hang-vu-khi/02-chuyen-dong-cong8-1440.png) · [+12 sét](../../screenshots/SD-11/hang-vu-khi/03-chuyen-dong-cong12-1440.png) · [+12 ở 640×360](../../screenshots/SD-11/hang-vu-khi/04-tui-cong12-640.png)

### Hợp thành và Dung luyện: cơ chế, tỷ lệ và nợ chờ yêu cầu

Chốt 2026-12-08: tỷ lệ Hợp thành và Dung luyện theo DDTank41 commit `7fcb552` (`Game.Server/Packets/Client/ItemComposeHandler.cs` mảng `composeRate`; `Game.Server/Managers/FusionMgr.cs` hàm `Fusion` với trường `FusionRate`, `FusionNeedRate` trong `Tank.Request/TemplateAlllist.xml`). Phí và chỉ số giữ của Skyline. Không lấy phần cộng ngầm 1% khi không đặt bùa. Nguồn số trong code: `Stones.CHANCES`, `Stones.MERGE_CHANCES`, `Stones.ENHANCE_MERGE_CHANCES`, `Stones.MERGE_COUNT`, `Economy.stone_fee`, `Economy.stone_problem`, `Economy._use_stone`.

**Hợp thành** gắn một bậc thuộc tính lên vũ khí, nón, áo, kính (và sau này nhẫn, vòng tay) còn hiệu lực.

| Cấp đá | Tỷ lệ | Chỉ số nhận | Phí |
| --- | ---: | ---: | ---: |
| 1 | 80% | +10 | 80 Vàng |
| 2 | 50% | +20 | 160 Vàng |
| 3 | 30% | +30 | 240 Vàng |
| 4 | 10% | +40 | 320 Vàng |
| 5 | 5% | +50 | 400 Vàng |

- Mỗi lượt tiêu một viên và phí, kể cả khi trượt. Trượt giữ bậc đang có.
- Bốn họ đá: Chu Tước (Công), Huyền Vũ (Thủ), Thanh Long (Nhanh), Bạch Hổ (May mắn). Mỗi món giữ một bậc riêng cho từng họ.
- Thành công đặt bậc bằng đúng cấp đá, thay bậc thấp hơn, không cộng dồn. Không cần đi lần lượt từng cấp. Đá có cấp bằng hoặc thấp hơn bậc đang có bị chặn trước khi tiêu.
- Bùa may dùng được từ 2026-12-08 (XR-N1, cách nhân như Cường hóa): tỷ lệ gốc × hệ số bùa, tối đa 100%. Mỗi lượt tối đa một bùa, trượt vẫn mất bùa. Đá đã 100% thì không tốn bùa. Không có bùa bảo vệ hay thưởng Guild.

| Cấp đá | Không bùa | Bùa 15% (×1,15) | Bùa 25% (×1,25) | Bùa 50% (×1,5) |
| --- | ---: | ---: | ---: | ---: |
| 1 | 80% | 92% | 100% | 100% |
| 2 | 50% | 57,5% | 62,5% | 75% |
| 3 | 30% | 34,5% | 37,5% | 45% |
| 4 | 10% | 11,5% | 12,5% | 15% |
| 5 | 5% | 5,75% | 6,25% | 7,5% |

**Dung luyện** đổi bốn viên cùng họ và cùng cấp lấy một viên cấp kế. Dùng được cho cả đá cường hóa lẫn bốn họ đá thuộc tính.

| Lượt đổi | Đá thuộc tính | Đá cường hóa | Phí |
| --- | ---: | ---: | ---: |
| Cấp 1 → 2 | 100% | 100% | 20 Vàng |
| Cấp 2 → 3 | 100% | 100% | 40 Vàng |
| Cấp 3 → 4 | 100% | 90% | 60 Vàng |
| Cấp 4 → 5 | 70% | 70% | 80 Vàng |

Trượt mất cả bốn viên và phí. Bùa không dùng được. Cấp 5 là giới hạn.

**Nợ: khác biệt với Gunny, chỉ làm khi người dùng yêu cầu**

| Mã | Gunny | Skyline hiện tại | Việc phải làm khi yêu cầu |
| --- | --- | --- | --- |
| XR-N1 | Hợp thành dùng được Bùa may mắn. Ảnh mẫu: tỷ lệ gốc 10% + bùa 2,5% = 12,5%, không ghi cấp đá | **Đã làm 2026-12-08** theo cách nhân (người dùng chọn): ô bùa có nút Mua trên bàn, tỷ lệ chia Gốc / Bùa may / Tổng, bùa may trong lưới bên phải. `Stones.compose_chance`, `Economy.use_stone(..., lucky)`. Ảnh duyệt: [bùa 25%](../../screenshots/sd-11/xuong-hop-thanh-dung-luyen/hop-thanh-bua-may-960x540.png) · [đá 100%, 640×360](../../screenshots/sd-11/xuong-hop-thanh-dung-luyen/hop-thanh-bua-100-640x360.png) | — |
| XR-N2 | Dung luyện có thể trượt (ảnh mẫu ghi thành công 89%) | **Đã làm 2026-12-08** theo tỷ lệ DDTank41, trượt mất bốn viên và phí | — |
| XR-N3 | Bản hướng dẫn 2011 cần thêm vật phẩm công thức dung luyện, và dung luyện được cả nhẫn, vòng | Chỉ cần bốn viên đá | Thêm vật phẩm công thức, chốt món nào dung luyện được |
| XR-N4 | Guild cộng tỷ lệ Cường hóa và Hợp thành, VIP cộng tỷ lệ Cường hóa | Chưa có Guild, VIP | Chờ hệ Guild |
| XR-N5 | Tab Di chuyển: chuyển cấp cường hóa và thuộc tính sang món cùng loại, ảnh mẫu ghi phí 40.000 Vàng | Chưa có | Chốt món chuyển được, phí, màn riêng |
| XR-N6 | Tab Khảm nạm | Chưa có. **Đã tra 2026-12-09** ([cơ chế](#tra-cơ-chế-xr-n6--tab-khảm-nạm-2026-12-09)). Bản đầu châu báu Thuộc tính **đã chốt 2026-12-09** ([phạm vi và số liệu](#bản-đầu-châu-báu-thuộc-tính--đã-chốt-2026-12-09)). Bỏ mũi khoan và lỗ 5–6. **Khung tab đã làm 2026-12-09** ([concept](#concept-tab-khảm-nạm-và-dát-vàng-người-dùng-duyệt-và-đã-tích-hợp-khung-2026-12-09)): tab Khảm nạm hiện bố cục "Sắp có", chưa có luật | Làm theo thứ tự ở mục đã chốt: luật `Economy`, nối tab Khảm nạm với luật, icon, mô phỏng cân bằng |
| XR-N7 | Tab Luyện hóa | Chưa có, chưa tra | Tra cơ chế trước |

**Tra cơ chế XR-N5 · tab Di chuyển (2026-12-09).** Nguồn: DDTank41 `7fcb552`, `Game.Server/Packets/Client/ItemTransferHandler.cs` (`HandlePacket`, `TransferCondition`, `GainWeaponID`) và `Game.Server/Managers/StrengthenMgr.cs` (`InheritTransferProperty`, `FindTransferInfo`). Gunny Java 7.9.22 `65a65c7` (`ForgeScreen.java`, `ForgeRules.java`) không có chức năng này.

- **Là hoán đổi, không phải chuyển một chiều.** Đặt hai món vào ô 0 và ô 1 của kho rèn. `InheritTransferProperty` đổi chéo giữa hai món: `StrengthenLevel`, `StrengthenExp`, `StrengthenTimes`, bốn chỉ số Hợp thành (`Attack/Defend/Agility/LuckCompose`), hạn vàng và năng lượng tiềm ẩn. Hai cờ gói tin chọn thêm đổi chéo lỗ khảm 1–4 và lỗ 5–6. Nếu một trong hai món đã khóa thì cả hai bị khóa.
- **Điều kiện.** Cả hai cùng `CategoryID` (mỗi món đúng 1 cái) và đủ 10.000 Vàng. Hằng `mustGold = 10000` cố định, không theo cấp. Số 40.000 Vàng trong ảnh mẫu là của bản VNG, không có trong mã. Hàm `TransferCondition` chỉ cho `CategoryID == 7`, tức vũ khí. Mũ, áo không đổi được trong bản này.
- **Đổi mẫu theo cấp.** Sau khi đổi, mỗi món lấy lại mẫu theo bảng `Item_Strengthen_Goods` (`CurrentEquip`, `GainEquip`, `OrginEquip`): từ +10 đến +15 vũ khí có mẫu hình khác. Cấp dưới +10 dùng mẫu gốc. Skyline có mốc ngoại hình ở +10 và +12 nên cần đọc lại mẫu theo cấp mới.
- **Khác Skyline.** Skyline chưa có XP cường hóa (luật gunny-online dùng cấp), chưa có lỗ khảm, năng lượng tiềm ẩn hay khóa món. Phần chuyển được ở Skyline: cấp cường hóa, bốn thuộc tính Hợp thành, mẫu hiển thị theo cấp.
- **Quyết định còn mở cho người dùng.** (1) Hoán đổi hai chiều như Gunny hay chuyển một chiều sang món đích rồi hạ nguồn về +0. (2) Món nào chuyển được: chỉ vũ khí như Gunny, hay cùng loại mũ, áo, vũ khí. (3) Có cho khác họ vũ khí không (Pháo sang Lựu Đạn). Gunny chỉ cần cùng `CategoryID`. (4) Phí: giữ 10.000 cố định hay theo cấp. Với Vàng của Skyline (hồ sơ mới 300 Vàng, thắng 1v1 nhận 40) thì 10.000 gần như không chạm tới. (5) Bố cục: tab thứ năm hay dùng chung bàn Cường hóa. Cần concept qua cổng duyệt.

**Concept tab Di chuyển · người dùng duyệt và đã tích hợp 2026-12-09.** Theo đề xuất: hoán đổi hai chiều, chỉ vũ khí, cho khác họ, phí = cấp cao hơn × 200 Vàng, tab thứ năm (Cường hóa · Hợp thành · Dung luyện · Di chuyển · Ghép Kính Lam). Bàn trái có ô A và ô B, mỗi bên hiện "trước → sau" cho Cấp, Công, Thủ, Nhanh, May (hàng đổi được tô xanh), cột phải có phí, số dư, lý do chặn và nút Di chuyển. Lưới phải liệt kê vũ khí, ô A rồi ô B. Có 5 trạng thái: sẵn sàng, thiếu ô, thiếu Vàng, hai món giống nhau, thành công. Kịch bản và ảnh 960×540, 640×360 ở `captures/2026-12-09/di-chuyen-concept/` (`concept.gd`, `capture.gd`, không commit). Tiêu chí nghiệm thu khi tích hợp: đọc được ở hai cỡ, chọn bằng chuột và phím, kiểm đủ vũ khí, Vàng và hồ sơ cũ, giao dịch có biên nhận, `tests/ui_smoke.gd` đạt. **Kết quả:** `Economy.transfer`, `transfer_problem`, `transfer_fee` (hoán đổi `enhance_level`, `enhance_xp`, `composition` trong một giao dịch, sổ ghi `transfer` kèm biên nhận, phát lại trả `ERR_ALREADY_EXISTS`); tab `MODE_TRANSFER` trong `ui/forge_panel.gd` (`_build_transfer`); kiểm thử trong `tests/ui_smoke.gd` đạt. Ảnh trong game `captures/2026-12-09/di-chuyen-ingame/` (kịch bản `tools/captures/sd11_forge_transfer.gd`). XR-N5 xong cho vũ khí; chưa có lỗ khảm, XP hay khóa món nên không đổi những phần đó.

#### Concept tab Khảm nạm và Dát vàng · người dùng duyệt và đã tích hợp khung 2026-12-09

Yêu cầu: bỏ tab Dung luyện và Ghép Kính Lam, thêm Khảm nạm và Dát vàng ở dạng "Sắp có", tham khảo giao diện Gunny 4.1 và Gunny Mobile. **Nguồn:** client DDTank41 `7fcb552`, `Source Flash/src/store/StoreMainView.as` (năm tab Cường hóa, Hợp thành, Dung luyện, Khảm, Chuyển hóa) và `store/view/embed/StoreEmbedBG.as` (ô trang bị giữa, các ô lỗ xếp quanh, nút Gỡ, kho bên cạnh). Thư mục `store/view/exalt/` có tab "exalt" riêng nhưng `StoreMainView` không nối vào, chưa rõ có khớp "Dát vàng" không. **Gunny Mobile: không tìm được nguồn**, chưa đối chiếu; cần ảnh người dùng gửi để làm.

- **Bộ tab:** Cường hóa · Hợp thành · Khảm nạm · Dát vàng · Di chuyển. Hai tab mới có nhãn vàng "Sắp có". Từ 2026-12-17 hai tab này bị khóa qua `ui/feature_gate.gd`: không bấm được, không còn bố cục xem trước ([khóa tính năng](../design/art-gunny-mobi.md#phương-án-a-khóa-tính-năng-chưa-có)).
- **Khảm nạm:** ô trang bị giữa, bốn lỗ hai bên theo mốc +3 Công (khóa "Sắp có"), +6, +9, +12 Thuộc tính (khóa "Mở ở +N" khi chưa đủ cấp, "Trống" khi đã mở), kho châu báu trống bên phải, nút Gỡ và Khảm khóa, dòng phí "cấp châu báu × 100 Vàng". Không có Mở lỗ 5–6. Concept có châu báu mẫu màu, bản trong game bỏ đi để không gây hiểu nhầm.
- **Dát vàng:** chỉ có khung (ô trang bị, thanh tiến độ, kho nguyên liệu trống). Cơ chế chưa tra.
- **Dung luyện:** ẩn tab nhưng giữ `Economy`, `Stones` và test. Hệ quả: chưa có đường lên đá cấp 4–5 từ giao diện, giải quyết bằng nút ghép 4 đá trong tab Hợp thành hoặc ở bước Khảm nạm. **Ghép Kính Lam:** bỏ tab, vẫn mở từ túi và cửa hàng qua `initial_item`.
- **Mã:** `ui/forge_panel.gd` (`TABS`, `MODE_INLAY`, `MODE_GILD`, `MODE_GLASS`, `_build_inlay`, `_build_gild`, `_soon_ribbon`), `tests/ui_smoke.gd` (tên tab, hai tab "Sắp có" không trừ Vàng). Ảnh concept `captures/2026-12-09/kham-nam-concept/` (`concept.gd`, `capture.gd`), ảnh trong game `captures/2026-12-09/kham-nam-ingame/` (kịch bản `tools/captures/sd11_forge_tabs.gd`), không commit.
- **Chưa làm:** hiệu ứng sáng tab Khảm như 4.1, icon châu báu thật (hình tròn tạm trong concept, bản game để trống), luật Khảm nạm, cơ chế Dát vàng.

#### Tra cơ chế XR-N6 · tab Khảm nạm (2026-12-09)

Nguồn: DDTank41 `7fcb552`, `Game.Server/Packets/Client/ItemInlayHandle.cs` (`HandlePacket`), `ItemEmbedBackOutHandler.cs` (`HandlePacket`), `SqlDataProvider/Data/ItemInfo.cs` (`OpenHole`, `IsBead`), `SqlDataProvider/Data/EquipType.cs` (mã châu báu), `Game.Server/GamePlayer.cs` (`BaseAttack`, `BaseDefence`, `AddProperty`), `Game.Server/GameUtils/PlayerEquipInventory.cs` (`AddBaseProperty`). Gunny Java 7.9.22 `65a65c7` không có chức năng khảm. Người dùng chốt phạm vi 2026-12-09: **bỏ cơ chế mũi khoan** (`OpenFiveSixHoleHandler`, kinh nghiệm lỗ, `Hole5/6Level`), chỉ giữ khảm theo cấp cường hóa cho vũ khí, áo, mũ.

**Dữ liệu thật.** `Tank.Request/TemplateAlllist.xml` (DDTank41 `7fcb552`) là XML nén zlib. Giải nén ra bảng `ItemTemplate` có `Hole`, `Property1` đến `Property8` của mọi mẫu. Lệnh đọc: `python3 -I` với `zlib.decompress` rồi `xml.etree`. Mọi con số dưới đây lấy từ bảng này. Đây là dữ liệu của bản DDTank41, không phải bản VNG đang chạy.

**Cơ chế khảm trong DDTank41**

- **Lỗ theo cấp cường hóa.** `Template.Hole` là chuỗi `"cấp mở,loại lỗ|..."`, mỗi lỗ một mục. `ItemInfo.OpenHole` chạy sau khi cường hóa: lỗ mở khi `StrengthenLevel` đạt cấp mở và loại lỗ khác `-1`. Lỗ chưa mở lưu `-1`, lỗ mở còn trống lưu `0`, lỗ có châu báu lưu mã mẫu châu báu.
- **Loại lỗ khớp loại châu báu.** Châu báu là vật phẩm `CategoryID == 11` và `Property1 == 31` (`IsBead`). `Property2` của châu báu phải bằng loại lỗ, nếu không khảm trượt. Khớp loại là điều kiện duy nhất: không có tỷ lệ thành bại.
- **Khảm.** Phí `InlayGoldPrice` = 2.000 Vàng, trừ 1 châu báu. Châu báu đã khóa làm món bị khóa. Lỗ đã có châu báu thì ghi đè: lỗ 1–4 mất châu báu cũ, lỗ 5–6 trả về túi. Mã gốc trừ Vàng trước khi kiểm tra khớp loại, nên khảm sai loại vẫn mất Vàng. Skyline không chép lỗi này.
- **Tháo.** `ItemEmbedBackOutHandler`: phí cố định 500 (tính bằng Xu), cần ô trống trong túi, châu báu trả về là bản mới đã khóa. Tháo không có tỷ lệ hỏng.

**Lỗ của từng món (đếm trên 1.900 mẫu)**

| Món (`CategoryID`) | Lỗ 1 | Lỗ 2 | Lỗ 3 | Lỗ 4 | Lỗ 5, 6 |
| --- | --- | --- | --- | --- | --- |
| Vũ khí (7), 738 mẫu | +3, loại 1 (Công) | +6, loại 3 (Thuộc tính) | +9, loại 3 | +12, loại 3 | Mở bằng mũi khoan, loại 3. **Bỏ** |
| Áo (5), 655 mẫu và mũ (1), 546 mẫu | +3, loại 3 (Thuộc tính) | +6, loại 2 (Thủ) | +9, loại 3 | +12, loại 3 | Như trên. **Bỏ** |

Một mẫu vũ khí có ba lỗ (+3, +6, +9) và khoảng 30 món không có lỗ (`0,-1`). Mốc +3, +6, +9, +12 trùng với cấp tối đa +12 của Skyline. Mỗi vũ khí có đúng một lỗ Công, mỗi áo hoặc mũ có đúng một lỗ Thủ, còn lại là lỗ Thuộc tính.

**Ba loại châu báu (306 mẫu)**

`Property2` quyết định loại lỗ nhận. Mỗi loại có 10 bậc `Level` 1–10: bậc lẻ là bản thường, bậc chẵn là bản S (tên bắt đầu bằng "S"), tức 5 cấp, mỗi cấp hai bản. Mã nhóm `311xxx` Công, `312xxx` Thủ, `313xxx` Thuộc tính.

| `Property2` | Loại | Số mẫu | Tác dụng |
| --- | --- | --- | --- |
| 3 | Thuộc tính (`313xxx`) | 60 = 6 kiểu × 10 bậc | **Cộng chỉ số thẳng, luôn có hiệu lực.** Mã cộng cho nhân vật qua `AddBaseProperty` (`Property3` Công, `Property4` Thủ, `Property5` Nhanh, `Property6` May mắn), `BaseAttack` (`Property7` Sát thương) và `BaseDefence` (`Property8` Hộ giáp). Mỗi mẫu chỉ có đúng một trong sáu trường. |
| 1 | Công (`311xxx`) | 168 = 17 hiệu ứng × 10 bậc | Hiệu ứng **chủ động khi bắn**, có tỷ lệ kích hoạt. Server không cộng chỉ số cho loại này. Hiệu ứng do `Player.InitBuffer` dựng trong trận, xem [kịch bản hiệu ứng](#kịch-bản-hiệu-ứng-châu-báu-trong-gamelogic-tra-2026-12-09). |
| 2 | Thủ (`312xxx`) | 78 = 8 hiệu ứng × 10 bậc | Hiệu ứng **kích hoạt khi bị bắn hoặc khi bắn** (mô tả ghi "lúc tấn công nhận được"), có tỷ lệ. Cùng đường `InitBuffer`, nhưng kích hoạt khi **bị bắn** hoặc bị trúng đạn. |

**Thuộc tính, giá trị theo cấp (bản thường / bản S):**

| Cấp | Công, Thủ, Nhanh, May mỗi kiểu | Sát thương | Hộ giáp |
| --- | ---: | ---: | ---: |
| 1 | 12 / 18 | 5 / 10 | 5 / 10 |
| 2 | 24 / 30 | 10 / 15 | 10 / 15 |
| 3 | 36 / 48 | 15 / 20 | 15 / 20 |
| 4 | 60 / 72 | 22 / 25 | 22 / 25 |
| 5 | 84 / 96 | 30 / 37 | 30 / 37 |

**Công (17 hiệu ứng).** Mô tả "lúc tấn công" cho mỗi kiểu một tỷ lệ kích hoạt (`Property5`) và một giá trị theo cấp (`Property4`):

| Nhóm | Hiệu ứng (tỷ lệ cấp 1; giá trị cấp 1 → cấp 5 bản S) |
| --- | --- |
| Cộng chỉ số cho đòn đó | Cường kích (Công), Nhanh, Ban phúc (May mắn), Thương nặng (Sát thương): tỷ lệ 5%, giá trị 100 → 1.800 (Cường kích) |
| Đánh trúng nhận hiệu ứng | Hút máu 5% (hồi 10% → 70% sát thương gây ra), Phỏng 5% (mỗi hiệp mất 150 → 1.500 máu, 2 hiệp), Nhược hóa 5% (sát thương đối phương giảm 10% → 70%, 2 hiệp), Mệt 5% (trừ 30 thể lực, 2 hiệp), Dẫn dắt 10% (giảm sát thương 30%) |
| Khóa, kiểm soát | Hàn băng 3% (đông cứng), Phong ấn 3% (khóa đạo cụ 2 hiệp), Xích 3% (khóa góc 2 hiệp) |
| Đòn đặc biệt | Hạt nhân 3% (đạn nguyên tử), Xuyên giáp 3%, Bạo kích 3%, Thần báo 3% (bắn liền, lần sau giảm 50% tốc độ), Liên kích 3% (thêm một lần bắn) |

Mô tả của một số mẫu bậc 10 (Liên kích, Nhược hóa) có thêm "tăng 3.000 HP". Chưa xác nhận trường nào mang số này.

**Thủ (8 hiệu ứng).** Thạch phu 5% (cộng 100 Thủ), Kiên cố 5% (giảm 100 sát thương nhận), Hồi phục 5% (hồi 100 máu), Chống đào 10% (chống đạn đào hố), Giảm đau 5% (giảm 10% sát thương), Hấp thụ 3% (hút hồi máu của đối phương), Nộ 3% (cộng 100 nộ khí), Phản xạ 5% (người bắn nhận 100 sát thương).

Tỷ lệ và giá trị trong bảng là **cấp 1 bản thường** (nhóm đầu tiên của từng hiệu ứng). Cách tăng theo cấp lấy từ ba hiệu ứng mẫu đo được: Cường kích 100 → 150 → 200 → 300 → 400 → 500 → 600 → 1.000 → 1.400 → 1.800; Hút máu 10 → 15 → 20 → 25 → 30 → 35 → 40 → 50 → 60 → 70; Phỏng 150 → 200 → 300 → 380 → 450 → 500 → 600 → 900 → 1.200 → 1.500 (đó là mười bậc `Level` 1–10). Tỷ lệ kích hoạt không đổi theo bậc ở các mẫu đo, trừ vài mẫu cấp 5 bản S tăng tỷ lệ (Liên kích 3% → 9%).

#### Kịch bản hiệu ứng châu báu trong `Game.Logic` (tra 2026-12-09)

Nguồn: DDTank41 `7fcb552`, `Game.Server/GameUtils/PlayerEquipInventory.cs` (`EquipBuffer`), `Game.Logic/Phy/Object/Player.cs` (`InitBuffer`), `Game.Logic/Effects/*Effect.cs`, `Game.Logic/Living.cs` (`PrepareAttackGemLilit`).

- **Đường dữ liệu.** `EquipBuffer` duyệt 31 ô trang bị, gom mã châu báu của mọi lỗ `Hole1` đến `Hole6` đang có vào `m_player.EquipEffect`. Khi vào trận `InitBuffer` đọc từng mã: `Property3` là mã hiệu ứng (26 mã, `switch` từ 1 đến 26), `Property4` là giá trị, `Property5` là tỷ lệ phần trăm. Châu báu Thuộc tính có `Property3` là chỉ số (12, 24...) nên rơi vào mã 12 hoặc 24 với tỷ lệ 0, không có tác dụng.
- **Không cộng dồn.** Mỗi lớp hiệu ứng ghi đè `Start`: nếu người chơi đã có hiệu ứng cùng loại thì chỉ lấy tỷ lệ cao hơn (`m_probability = max(...)`) rồi thôi. Hai châu báu Cường kích không cho hai lần kích hoạt, chỉ lấy viên tỷ lệ cao.
- **Hạn chế mỗi lượt.** `Living.AttackGemLimit` và `DefendGemLimit` bắt đầu bằng 0. Hiệu ứng chỉ chạy khi giới hạn bằng 0, sau khi kích hoạt đặt lại 3, 4 hoặc 5, và mỗi lượt của chính người chơi trừ 1 (`PrepareAttackGemLilit`, `PrepareDefendGemLilit`). Hậu quả: **tối đa một châu báu Công kích hoạt trong mỗi khoảng 4–5 lượt, và một châu báu Thủ trong mỗi khoảng 3 lượt**, bất kể mang bao nhiêu viên. Giá trị đặt lại: Công 4 (Cường kích, Thương nặng, Ban phúc, Dẫn dắt, Hàn băng, Hút máu, Phong ấn, Thần báo, Mệt, Phỏng, Xích, Liên kích, Nhược hóa, Bạo kích), Xuyên giáp 5, Thủ 3.
- **Đạn đặc biệt bị loại.** Hầu hết hiệu ứng Công kiểm `!player.CurrentBall.IsSpecial()`: đạn đặc biệt không kích hoạt châu báu.
- **Tỷ lệ cần tối đa hai lần.** Xuyên giáp kiểm tỷ lệ hai lần liên tiếp (`rand < p && ... && rand < p`), nên tỷ lệ thật xấp xỉ p².

**Hiệu ứng Công (loại 1), kích hoạt lúc bắn**

| Mã | Tên | `Property4` | Kịch bản |
| --- | --- | --- | --- |
| 1 | Cường kích | điểm Công | Cộng `Property4` vào `Attack` cho cú bắn đó, trừ lại sau khi bắn |
| 3 | Nhanh | điểm Nhanh | Cộng vào `Agility` đầu lượt tấn công (`BeginAttacking`). Không kiểm giới hạn lượt |
| 4 | Ban phúc | điểm May | Cộng vào `Lucky` cho cú bắn đó |
| 5 | Thương nặng | điểm Sát thương | Cộng `Property4` vào sát thương gây ra |
| 8 | Dẫn dắt | % giảm | Bật `ControlBall` (đạn tự dẫn, trừ đạn loại 3), sát thương nhận bởi `TakePlayerDamage` của nhân vật bị nhân `(100 − Property4) / 100`. Mã tỷ lệ `15112004` là cờ đặc biệt luôn kích hoạt |
| 9 | Hàn băng | không dùng | Thi triển phép của vật phẩm `10015` (đóng băng) |
| 11 | Hạt nhân | số lần | Hiệu ứng đạn nguyên tử (lớp `AtomBombEquipEffect`) |
| 12 | Xuyên giáp | không dùng | `IgnoreArmor = true` cho cú bắn đó |
| 14 | Bạo kích | không dùng | `criticalAmount = Lucky × 0,0005 × sát thương` cộng thêm, không phụ thuộc cấp châu báu |
| 16 | Hút máu | % | Hồi cho người bắn `sát thương × Property4 / 100` |
| 17 | Phong ấn | không dùng | Mục tiêu nhận `SealEffect(2)`: không dùng đạo cụ 2 lượt |
| 18 | Thần báo | % tốc độ | Bắn xong đặt `Delay = 0`, lượt kế `Delay += Delay × Property4 / 100`. Mã còn giữ bảng cứng 50 đến 75 theo từng mã mẫu cho biến `energy`, nhưng biến này không dùng trong đoạn đã đọc |
| 21 | Mệt | điểm thể lực | Mục tiêu nhận `ReduceStrengthEffect(2, Property4)`: trừ thể lực 2 lượt |
| 22 | Phỏng | máu mỗi lượt | Mục tiêu nhận `ContinueReduceBloodEffect(2, ...)`: mất máu mỗi lượt trong 2 lượt |
| 23 | Xích | không dùng | Mục tiêu nhận `LockDirectionEffect(2)`: khóa góc 2 lượt |
| 24 | Liên kích | số lần | `ShootCount += Property4` đầu lượt tấn công: thêm lượt bắn trong cùng lượt |
| 25 | Nhược hóa | % | Mục tiêu nhận `ContinueReduceDamageEffect(2)`: sát thương giảm 2 lượt |

Các hiệu ứng khống chế (Phong ấn, Xích, Mệt, Phỏng, Nhược hóa) luôn kéo dài **2 lượt**, hằng số trong mã, không theo cấp châu báu. Chỉ tỷ lệ và `Property4` đổi theo cấp.

**Hiệu ứng Thủ (loại 2), kích hoạt khi bị bắn (`BeginAttacked` hoặc `BeforeTakeDamage`)**

| Mã | Tên | `Property4` | Kịch bản |
| --- | --- | --- | --- |
| 2 | Thạch phu | điểm Thủ | Cộng vào `Defence` khi bị bắn, trừ lại sau đó |
| 6 | Kiên cố | điểm sát thương | Trừ `Property4` khỏi sát thương nhận (có chặn tối thiểu về 0) |
| 7 | (chưa có trong dữ liệu mẫu) | điểm máu | Cộng máu, không kiểm giới hạn lượt |
| 10 | Chống đào | không dùng | Khi bị đạn va chạm thi triển `NoHoleEffect(1)` trên chính mình: đạn không đào hố chỗ đó |
| 13 | Giảm đau | % | Sát thương nhận nhân `(100 − Property4) / 100` |
| 15 | Hấp thụ | máu | Khi bị trúng, hồi máu bằng `min(sát thương, Property4)`: hấp thụ sát thương chứ không hút máu đối phương |
| 19 | Nộ | điểm nộ | `AddDander(Property4)` cho người bị bắn |
| 20 | Phản xạ | sát thương | Khi bị hạ gục bởi đạn, trừ `Property4` máu kẻ bắn. Lưu ý: mô tả "100 điểm sát thương" |
| 26 | Hồi phục | máu | Hồi `Property4` máu sau khi bị hạ gục bởi đạn |

**Ý nghĩa cho Skyline**

- Hiệu ứng nào cũng phụ thuộc đường sự kiện trận (`PlayerShoot`, `BeginAttacked`, `BeforeTakeDamage`, `AfterKillingLiving`). `battle/match_rules.gd` của Skyline phải có điểm móc tương ứng trước khi nhận châu báu Công, Thủ, và dữ liệu phải đi qua cấu hình trận đã khóa.
- **Hạn chế lượt giải quyết gần hết vấn đề cân bằng:** chỉ một châu báu Công mỗi 4–5 lượt và một châu báu Thủ mỗi 3 lượt, nên không cần lo cộng dồn nhiều viên. Nếu Skyline làm châu báu hiệu ứng thì giữ luật này.
- **Dễ làm trước** (chỉ đổi số của cú bắn đang diễn ra): Cường kích, Ban phúc, Thương nặng, Xuyên giáp (Skyline đã có `penetration`), Thạch phu, Kiên cố, Giảm đau, Hồi phục.
- **Cần thêm trạng thái theo lượt:** Phỏng, Nhược hóa, Mệt, Hút máu, Hấp thụ, Phản xạ, Nộ.
- **Nên tránh trong 1v1:** Phong ấn, Xích (khóa 2 lượt trên đối thủ), Hàn băng, Liên kích, Thần báo, Dẫn dắt (đạn tự dẫn), Hạt nhân (đã có đạo cụ cùng tên).
- **Khác tài liệu cũ:** Hấp thụ không hút máu đối phương (mô tả VNG dễ hiểu nhầm). Bạo kích chỉ dựa vào May mắn, không có hệ số theo cấp châu báu, và khớp với luật bạo kích theo May mắn của Skyline (E5, E6).

Kho của DDTank41 còn `WISHBEAD_ATTACK/DEFENSE/AGILE` (`11560` đến `11562`, `WishBeadEquipHandler.cs`) là hệ chúc phúc riêng, không thuộc tab Khảm nạm, không đưa vào đây.

**Đề xuất chung cho Skyline (cơ chế, trước khi chốt bản đầu)**

| Mục | Đề xuất | Lý do |
| --- | --- | --- |
| Món có lỗ | Vũ khí, mũ, áo. Kính, tóc không có lỗ | Khớp E2: mũ, áo là giáp có chỉ số, kính, tóc chỉ đổi ngoại hình |
| Số lỗ và mốc | **Giữ nguyên dữ liệu gốc:** 4 lỗ mỗi món, mở ở +3, +6, +9, +12. Không có lỗ 5–6 | Dữ liệu gốc đã khớp mốc +12 của Skyline, bỏ mũi khoan thì không còn nhánh mở lỗ khác |
| Loại lỗ | Giữ như gốc: vũ khí có 1 lỗ Công và 3 lỗ Thuộc tính, mũ và áo có 1 lỗ Thủ và 3 lỗ Thuộc tính | Giữ cơ chế khớp loại duy nhất của gốc |
| Mở lỗ | Tự mở khi cường hóa đạt mốc, không tốn gì thêm. Tụt cấp hoặc Di chuyển làm lỗ đóng lại thì châu báu trong lỗ đó trả về kho | Mã gốc chỉ mở, không đóng. Skyline có tụt cấp khi trượt và có Di chuyển nên cần luật |
| Châu báu Thuộc tính (bản đầu) | Bốn kiểu Công, Thủ, Nhanh, May. Chưa làm Sát thương và Hộ giáp vì SD-10 chưa có hai chỉ số đó. Bản S hoãn. **Giá trị đã chốt ở mục [bản đầu](#bản-đầu-châu-báu-thuộc-tính--đã-chốt-2026-12-09)** (một nửa Gunny, không còn "chia 6") | Thang Gunny đã ngang thang vũ khí Skyline (Pháo 275 Công ở +0), nên chia 6 làm châu báu quá yếu |
| Châu báu Công và Thủ | Hoãn, mỗi hiệu ứng một quyết định riêng. Dễ làm trước: Cường kích, Thạch phu, Hồi phục (chỉ cộng chỉ số hoặc hồi máu). Cần luật trận mới: Hút máu, Phỏng, Nhược hóa. Tránh trong 1v1: Phong ấn, Xích, Hàn băng (khóa nhiều lượt), Hạt nhân (đã có đạo cụ cùng tên, xem [bảng đạo cụ](../design/dao-cu-gunny.md)) và Liên kích | Có ít nhất 25 hiệu ứng, nhiều cái đụng luật trận `battle/match_rules.gd`. Lớp luật trận không được biết vật phẩm, hiệu ứng phải đi qua cấu hình đã khóa |
| Phí | Khảm bằng Vàng, theo cấp châu báu × 100 Vàng. Tháo miễn phí hoặc nhẹ, trả châu báu nguyên vẹn. Kiểm loại lỗ trước khi trừ Vàng | Sửa lỗi trừ phí trước của gốc, giữ Vàng của Skyline ở thang vài trăm |
| Ghi đè lỗ đã có châu báu | Cho phép, châu báu cũ trả về kho | Gốc để mất châu báu ở lỗ 1–4, dễ gây nhầm lẫn |
| Khóa món | Không làm | Như XR-N5 |
| Giao dịch | Một giao dịch lưu hồ sơ gồm trừ Vàng, trừ châu báu, ghi lỗ, sổ ghi `inlay` kèm biên nhận, phát lại trả `ERR_ALREADY_EXISTS` | Theo mẫu `Economy.transfer` |
| Màn | Tab thứ sáu trong Xưởng: bàn trái một món và các lỗ theo loại, lưới phải liệt kê châu báu, cột phải phí, nút Khảm và Tháo. Cần concept qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau) | Giống Di chuyển |
| Nguồn châu báu | **Đã chốt:** bán bằng Vàng cấp 1–3, cấp 4–5 chỉ ghép | Xem mục bản đầu |

### Bản đầu châu báu Thuộc tính · đã chốt 2026-12-09

Người dùng chốt theo khuyến nghị ngày 2026-12-09. Chưa có code. Phần này thay cho dòng "chia 6" trong đề xuất trước.

**Phạm vi**

| Mục | Làm | Không làm |
| --- | --- | --- |
| Loại châu báu | Thuộc tính, bốn kiểu: Công, Thủ, Nhanh, May | Sát thương, Hộ giáp (SD-10 chưa có), bản S, loại Công và Thủ có hiệu ứng |
| Món có lỗ | Vũ khí, mũ, áo, theo dữ liệu gốc: lỗ mở ở +3, +6, +9, +12 | Kính, tóc, lỗ 5–6 |
| Lỗ dùng được | Vũ khí 3 lỗ (+6, +9, +12). Mũ và áo mỗi món 3 lỗ (+3, +9, +12). Một bộ đầy đủ có 9 lỗ | Lỗ Công của vũ khí (+3) và lỗ Thủ của mũ, áo (+6): hiện nhưng khóa, ghi "Sắp có", để sau thêm hiệu ứng thì không đổi bố cục |
| Thao tác | Khảm, tháo, ghi đè, ghép châu báu | Khóa món |

**Số liệu**

| Cấp | Gunny (thường) | Skyline, một kiểu chỉ số | Giá bán | Cách có |
| --- | ---: | ---: | ---: | --- |
| 1 | 12 | 6 | 40 Vàng | Cửa hàng |
| 2 | 24 | 12 | 180 Vàng | Cửa hàng |
| 3 | 36 | 18 | 750 Vàng | Cửa hàng hoặc ghép |
| 4 | 60 | 30 | không bán | Ghép 4 viên cấp 3 |
| 5 | 84 | 42 | không bán | Ghép 4 viên cấp 4 |

- **Một nửa giá trị Gunny.** Bộ đủ 9 viên cấp 5 cộng tối đa 378 điểm vào một kiểu chỉ số, khoảng 58% ngân sách 650 điểm của vũ khí +12. Giữ nguyên Gunny sẽ là 756 điểm, hơn cả vũ khí. Cấp 1–3 cộng tối đa 162. Mô phỏng cân bằng có thể chỉnh lại con số này.
- **Mỗi viên cộng một kiểu chỉ số.** Người chơi chọn kiểu theo vai trò vũ khí.
- **Giá lấy theo đá Hợp thành** (40 / 180 / 750 Vàng, [SD-16](sd-16-shop.md)). Cấp 4–5 chỉ có qua ghép nên không có giá.
- **Ghép châu báu** dùng lại công thức Dung luyện: 4 viên cùng kiểu và cấp thành 1 viên cấp kế, tỷ lệ 100 / 100 / 100 / 70% theo `MERGE_CHANCES` trong `equipment/forge_stones.gd`. Trượt mất cả bốn viên và phí. Phí ghép theo mẫu Dung luyện: 20 Vàng nhân cấp viên đích.
- **Phí khảm** cấp × 100 Vàng, kiểm loại lỗ trước khi trừ. **Tháo** miễn phí, trả châu báu nguyên vẹn. **Ghi đè** lỗ đã có thì châu báu cũ về kho.
- **Tụt cấp hoặc Di chuyển làm lỗ đóng lại:** châu báu trong lỗ đó trả về kho, không mất.
- `battle/match_rules.gd` không đổi. Châu báu cộng thẳng vào bốn chỉ số của món, trước khi vào trận, cùng đường với Hợp thành.

**Cách làm**

| Việc | Chạm vào |
| --- | --- |
| Hồ sơ: số châu báu theo kiểu và cấp, lỗ của từng món | `equipment/profile.gd`, hồ sơ cũ tự nâng dữ liệu như đá |
| Luật: `socket_problem`, `inlay`, `unsocket`, `merge_gems`, sổ ghi kèm biên nhận, phát lại trả `ERR_ALREADY_EXISTS` | `equipment/economy.gd`, theo mẫu `transfer` |
| Chỉ số: cộng điểm châu báu vào bốn chỉ số của món | `equipment/forge_stones.gd` và chỗ chụp chỉ số vào trận |
| Tab thứ sáu "Khảm nạm" | `ui/forge_panel.gd` |
| Cửa hàng bán cấp 1–3 | màn Shop |
| Icon 4 kiểu × 5 cấp | [`skyline-equipment-art`](../skills/skyline-equipment-art/SKILL.md), qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau) |

**Thứ tự:** (1) luật `Economy` và kiểm thử, (2) concept tab Khảm nạm chờ duyệt, (3) tích hợp màn, (4) icon qua hai cổng duyệt, (5) mô phỏng cân bằng Pháo +12 với bộ đầy đủ ở cấp 3 và cấp 5 so với bộ không châu báu.

**Tiêu chí nghiệm thu:** đọc được ở 960×540 và 640×360; chọn bằng chuột và phím; đủ trạng thái (lỗ khóa, sai loại, thiếu Vàng, đã đầy, thành công); mở được hồ sơ cũ; `tests/ui_smoke.gd` đạt; chỉ số ở Túi, Xưởng và trận khớp nhau; giao dịch có biên nhận.

**Chưa làm, để vòng sau:** châu báu Sát thương và Hộ giáp (cần chỉ số trong SD-10), bản S, hiệu ứng loại Công và Thủ ([nhóm dễ làm trước](#kịch-bản-hiệu-ứng-châu-báu-trong-gamelogic-tra-2026-12-09)). Chưa kiểm: ý nghĩa `Property6` đến `Property8` ở mẫu hiệu ứng, nội dung `AtomBombEquipEffect` và cách bản VNG cân bằng hơn bản DDTank41.

Nguồn Gunny, đọc ngày 2026-12-08: [Hợp thành Gunny 1](https://gunnypc.vnggames.com/su-kien-2020/gunny-1-phien-ban-thu-nghiem/hop-thanh-5340.html) (có ảnh Hợp thành và Dung luyện), [Thư viện Tiệm Rèn](https://gunnypc.vnggames.com/thuvien/tinh-nang/cuong-hoa-vat-pham.html), [Cường hóa Gunny 1](https://gunnypc.vnggames.com/su-kien/gunny-1-phien-ban-thu-nghiem/cuong-hoa-hen-xui-5337.html). Bản tải về để đối chiếu ở `captures/2026-12-08/xuong-ref-gunny1/` (không commit).

**Dựng lại màn hai tab · đã duyệt và tích hợp 2026-12-08.** Concept ở `captures/2026-12-08/xuong-concept/` (`concept.gd`, `capture.gd`), theo bố cục tab Cường hóa và hai ảnh Gunny trên. Người dùng duyệt ngày 2026-12-08, đã đưa vào `_build_stones` của `ui/forge_panel.gd`. Tiêu chí nghiệm thu:

- Bàn bên trái, lưới kho bên phải, bỏ danh sách thả xuống. Lưới chỉ liệt kê đá đang có.
- Hợp thành đọc được món, đá, "chỉ số trước → sau", bốn bậc đang có, tỷ lệ, phí và phần mất khi trượt.
- Dung luyện hiện bốn ô đá, ô thành phẩm, số đang có, tỷ lệ và phí.
- Kết quả hiện chữ nổi như tab Cường hóa và một câu ghi rõ thay đổi. Kho trống có lối sang Cửa hàng.
- Đọc được ở 960×540 và 640×360, chọn được bằng chuột và bàn phím, `tests/ui_smoke.gd` đạt.

Kết quả: `tests/ui_smoke.gd` đạt, có thêm kiểm tra chọn đá, Hợp thành, Dung luyện và nút Mua đá. Hết đá sau Dung luyện thì bàn chuyển sang viên vừa làm ra. Lưới Trang bị lên hai hàng khi quá 7 món, khi đó lưới đá còn hai hàng (14 ô). Ảnh duyệt trong Godot: [Hợp thành sẵn sàng](../../screenshots/sd-11/xuong-hop-thanh-dung-luyen/hop-thanh-san-sang-960x540.png) · [đá thấp, 640×360](../../screenshots/sd-11/xuong-hop-thanh-dung-luyen/hop-thanh-da-thap-640x360.png) · [kho trống](../../screenshots/sd-11/xuong-hop-thanh-dung-luyen/hop-thanh-kho-trong-960x540.png) · [Dung luyện thành công](../../screenshots/sd-11/xuong-hop-thanh-dung-luyen/dung-luyen-thanh-cong-960x540.png). Đủ 18 ảnh ở `captures/2026-12-08/xuong-ingame/`.

### Cường hóa Gunny PC đời đầu đến +12

Bảng dưới đây chỉ còn để tham khảo, không còn dùng trong game.

Gunny 2.3 (Bộ Lạc Tà Thần, 2010) nâng trần từ +9 lên +12. Vũ khí đổi ngoại hình ở +10 và +12. Hướng dẫn Tiệm Rèn mô tả lượt rèn dùng đá và bùa nếu có. Thành công tăng cấp, thất bại có thể làm tụt cấp, đá và bùa đã dùng bị tiêu hao. [Gunny 2.3](https://gunnypc.vnggames.com/tin-tuc/huong-dan/hinh-anh-vu-khi-12.html) · [Hướng dẫn Tiệm Rèn](https://gunnypc.vnggames.com/thuvien/tinh-nang/cuong-hoa-vat-pham.html)

Bảng dưới đây chép từ thống kê của Rest In Peace do VNG đăng ngày 12/03/2011. Mỗi ô là tỷ lệ dùng **một viên** ở rèn thường, trước thưởng Guild và bùa. Tác giả lưu ý ba hàng +10, +11 và +12 chưa chính xác. [Bài đăng VNG](https://gunnypc.vnggames.com/tin-tuc/cong-dong/tinh-ty-le-cuong-hoa-thanh-cong.html) · [Ảnh bảng gốc](https://img.zing.vn/gn/images/data/baiviet/13-03-2011/1.jpg)

| Cấp muốn lên | Đá I | Đá II | Đá III | Đá IV | Đá V |
| --- | ---: | ---: | ---: | ---: | ---: |
| +1 | 25% | 100% | 100% | 100% | 100% |
| +2 | 6,25% | 25% | 100% | 100% | 100% |
| +3 | 1,563% | 6,25% | 25% | 100% | 100% |
| +4 | 0,391% | 1,563% | 6,25% | 25% | 100% |
| +5 | 0,195% | 0,781% | 3,125% | 12,5% | 62,5% |
| +6 | 0,098% | 0,391% | 1,563% | 6,25% | 31,25% |
| +7 | 0,049% | 0,195% | 0,781% | 3,125% | 15,625% |
| +8 | 0,024% | 0,098% | 0,391% | 1,563% | 7,813% |
| +9 | 0,012% | 0,049% | 0,195% | 0,781% | 3,910% |
| +10 | 0,006% | 0,024% | 0,098% | 0,391% | 1,953% |
| +11 | 0,003% | 0,012% | 0,049% | 0,195% | 0,977% |
| +12 | 0,0015% | 0,006% | 0,024% | 0,098% | 0,488% |

Theo ghi chú trong ảnh, hai hoặc ba viên cùng cấp nhân tỷ lệ một viên với hai hoặc ba. Rèn Guild nhân tỷ lệ rèn thường với `1 + cấp Guild × 0,10`, theo cách bảng gọi cấp Guild. Bùa 15% hoặc 25% tiếp tục nhân tỷ lệ rèn Guild với 1,15 hoặc 1,25. Ví dụ ba đá V khi lên +9 có khoảng 11,73% ở rèn thường. [Ảnh bảng gốc](https://img.zing.vn/gn/images/data/baiviet/13-03-2011/1.jpg)

### Công thức sát thương cường hóa theo Gunny PC

Bản local dùng đường tăng lũy tiến 10% mỗi cấp cho vũ khí theo Gunny đời cũ. Dùng cấp cường hóa của món và một giá trị Sát thương gốc ở +0. Đường tăng Máu và chỉ số theo cấp nhân vật sẽ được thiết kế riêng.

```text
Sát thương(cấp) = làm tròn gần nhất(Sát thương gốc × (11/10)^cấp)
Sát thương cộng thêm = Sát thương(cấp) − Sát thương gốc
```

Tính từ gốc và làm tròn một lần ở cuối. Với chỉ số nguyên không âm, phần lẻ đúng 0,5 làm tròn lên. Túi, Xưởng và cấu hình đầu trận dùng chung công thức. Trận local lấy cấp vũ khí từ hồ sơ P1 và gộp Công từ Hợp thành vào hệ số Tấn công. Phòng thủ, khoảng cách nổ, Pow, chí mạng và đạo cụ tiếp tục thuộc các bước tính sát thương trong trận.

Hướng dẫn DDTank năm 2010 mô tả mỗi cấp tăng 10% so với sát thương đang có. Bảng theo cấp của nhà vận hành 4399 cho các mốc cộng gần đúng +61% ở +5, +135% ở +9 và +214% ở +12. Dữ liệu Gunny PC dưới đây đối chiếu hệ số và cách làm tròn với chỉ số hiển thị của từng món. [Hướng dẫn DDTank 2010](https://games.sina.com.cn/z/ddt/2010-07-08/2358378601.shtml) · [Bảng cường hóa 4399 năm 2011](https://news.4399.com/dandantang/youxiziliao/qianghua/201103-21-90098.html)

| Vũ khí Gunny PC | Cấp | Sát thương gốc + phần cường hóa ghi nhận | Công thức trước → sau làm tròn | Nguồn |
| --- | ---: | ---: | ---: | --- |
| WOW Tivi Tủ Lạnh | +11 | 220 + 408 = 628 | 627,686 → 628 | [Ảnh hồ sơ Gà Bay 2011](https://img.zing.vn/gunnynew/images/data/19-06-2011/2.jpg) |
| WOW Tivi Tủ Lạnh | +12 | 220 + 470 = 690 | 690,454 → 690 | [Ảnh so sánh 2012](https://img.zing.vn/gn/images/data/00Noel/sosanh.png) |
| WOW Sấm Sét | +12 | 220 + 470 = 690 | 690,454 → 690 | [Ảnh hồ sơ Gà Bay 2011](https://img.zing.vn/gunnynew/images/data/19-06-2011/3.jpg) |
| WOW Lu Gạch | +12 | 220 + 470 = 690 | 690,454 → 690 | [Bảng so sánh Gunny Team 2011](https://gunnypc.vnggames.com/tin-tuc/cong-dong/so-sanh-vu-khi-wow-va-vu-khi-truyen-thuyet.html) |
| WOW Noel | +12 | 230 + 492 = 722 | 721,839 → 722 | [Ảnh so sánh 2012](https://img.zing.vn/gn/images/data/00Noel/sosanh.png) |
| VIP Boomerang | +12 | 242 + 517 = 759 | 759,499667 → 759 | [Bảng so sánh Gunny Team 2011](https://gunnypc.vnggames.com/tin-tuc/cong-dong/so-sanh-vu-khi-wow-va-vu-khi-truyen-thuyet.html) |
| Cuồng Long Trượng | +12 | 275 + 588 = 863 | 863,068 → 863 | [Bảng Gunny Team 2014](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/tren-tay-cuong-long-truong-vu-khi-ba-nhat-gunny.html) |

Tivi +11 và Noel +12 phân biệt làm tròn gần nhất với bỏ phần lẻ. Tivi +11 cũng phân biệt làm tròn cuối (628) với làm tròn từng lần nâng (627). Boomerang trước khi làm tròn là 759,499667 nên cho 759. Bảy quan sát ở bốn mức sát thương gốc khớp công thức. Các mốc Gunny PC dưới +11 trong bảng tiếp theo được suy ra từ công thức và hướng dẫn DDTank.

| Cấp | Hệ số hiển thị | Gốc 220 | Gốc 225 | Gốc 230 | Gốc 242 | Gốc 275 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| +0 | 1,000000 | 220 | 225 | 230 | 242 | 275 |
| +1 | 1,100000 | 242 | 248 | 253 | 266 | 303 |
| +2 | 1,210000 | 266 | 272 | 278 | 293 | 333 |
| +3 | 1,331000 | 293 | 299 | 306 | 322 | 366 |
| +4 | 1,464100 | 322 | 329 | 337 | 354 | 403 |
| +5 | 1,610510 | 354 | 362 | 370 | 390 | 443 |
| +6 | 1,771561 | 390 | 399 | 407 | 429 | 487 |
| +7 | 1,948717 | 429 | 438 | 448 | 472 | 536 |
| +8 | 2,143589 | 472 | 482 | 493 | 519 | 589 |
| +9 | 2,357948 | 519 | 531 | 542 | 571 | 648 |
| +10 | 2,593742 | 571 | 584 | 597 | 628 | 713 |
| +11 | 2,853117 | 628 | 642 | 656 | 690 | 785 |
| +12 | 3,138428 | 690 | 706 | 722 | 759 | 863 |

Với dữ liệu local hiện tại, vũ khí gốc 220 đạt 354 ở +5. Pháo gốc 225 đạt 362. Khi xây đường tăng HP theo cấp nhân vật, dùng tỷ lệ mất máu của phát chuẩn để chọn mốc. Ví dụ mốc hiện tại là 220/1.000 ≈ 22% khi trúng thẳng. Nếu giữ tỷ lệ này, mức Sát thương 354 ở +5 hoặc 690 dự kiến ở +12 của Ống gió tương ứng khoảng 1.610 hoặc 3.140 HP trước các lớp phòng thủ. Cấp nhân vật tương ứng cần chốt khi thiết kế HP.

Xưởng local từng dùng XP với trần +12 cho vũ khí và +5 cho nón, áo. Từ 2026-12-08 cả ba cùng trần +12. Hồ sơ cũ giữ cấp, XP và Hợp thành. Mốc số phát hạ gục theo cấp nhân vật và kèo lệch cấp chờ thiết kế tăng HP và chơi thử.

### Bốn thuộc tính vũ khí theo Gunny WOW

**Đã tích hợp local.** Nguồn là bảng WOW Gunny PC cổ điển, với bốn cột theo thứ tự Công / Thủ / Nhanh / May. Mỗi vũ khí trong chín mẫu có tổng 418 điểm ở +0 và 650 điểm ở +12. Pháo thiên Công, Lựu Đạn thiên Thủ, Phi Tiêu thiên Nhanh, Sấm Sét thiên May, Tivi Tủ Lạnh chia đều bốn chỉ số. [Bảng WOW +0](https://gunnypc.vnggames.com/gioi-thieu-2020/gioi-thieu-28/vu-khi-trang-bi.html) · [Các mốc +10 và +12](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/vu-khi.html) · [Đối chiếu tổng +12 của Gunny Team](https://gunnypc.vnggames.com/tin-tuc/cong-dong/so-sanh-vu-khi-wow-va-vu-khi-truyen-thuyet.html)

| Cấp cường hóa vũ khí | Bốn thuộc tính theo điểm gốc |
| --- | --- |
| +0 đến +7 | Giữ điểm gốc |
| +8 đến +11 | `floor(điểm_gốc × 120 / 100)` |
| +12 | `floor(điểm_gốc × 156 / 100)` |

Pháo +9 trong ảnh Gunny có 275 / 66 / 44 / 33 trước Hợp thành. Tivi +11 có 124 / 126 / 124 / 126, khớp hệ số 1,20. Ở +12, tính trực tiếp từ điểm gốc và bỏ phần lẻ ở cuối. Ví dụ Nhanh của Lu Gạch là `floor(33 × 1,56) = 51`, còn lấy chỉ số đã hiện ở +10 cho `floor(39 × 1,30) = 50`. Các nguồn và phiên bản khác có thể dùng bộ số khác. Riêng trong bộ mẫu này, Sát thương của vũ khí tiếp tục tăng ở từng cấp theo công thức 10% lũy tiến ở mục trên. Gunny 2.3 cũng đánh dấu +10 và +12 bằng thay đổi ngoại hình. **Quyết định 2026-12-10 (người dùng):** Skyline dời mốc hệ số 1,20 từ +10 xuống +8, mốc +12 giữ 1,56; bảng gốc Gunny là +10. [Ảnh Pháo +9](https://img.zing.vn/gn/images/data/baiviet/1-nam-nhin-lai-4.JPG) · [Ảnh Tivi +11](https://img.zing.vn/gunnynew/images/data/19-06-2011/2.jpg) · [Mốc đổi ngoại hình Gunny 2.3](https://gunnypc.vnggames.com/tin-tuc/huong-dan/hinh-anh-vu-khi-12.html)

| Vũ khí | +0 đến +7 | +8 đến +11 | +12 |
| --- | --- | --- | --- |
| Lu Gạch | 198 / 143 / 33 / 44 | 237 / 171 / 39 / 52 | 308 / 223 / 51 / 68 |
| Lựu Đạn | 44 / 275 / 33 / 66 | 52 / 330 / 39 / 79 | 68 / 429 / 51 / 102 |
| Pháo | 275 / 66 / 44 / 33 | 330 / 79 / 52 / 39 | 429 / 102 / 68 / 51 |
| Phi Tiêu | 66 / 33 / 275 / 44 | 79 / 39 / 330 / 52 | 102 / 51 / 429 / 68 |
| Tủ Thuốc | 143 / 33 / 198 / 44 | 171 / 39 / 237 / 52 | 223 / 51 / 308 / 68 |
| Túi Vũ Khí | 44 / 198 / 33 / 143 | 52 / 237 / 39 / 171 | 68 / 308 / 51 / 223 |
| Sấm Sét | 33 / 44 / 66 / 275 | 39 / 52 / 79 / 330 | 51 / 68 / 102 / 429 |
| Tivi Tủ Lạnh | 104 / 105 / 104 / 105 | 124 / 126 / 124 / 126 | 162 / 163 / 162 / 163 |
| Giỏ Đồ | 44 / 33 / 143 / 198 | 52 / 39 / 171 / 237 | 68 / 51 / 223 / 308 |
| Ống gió (Súng chuẩn Skyline) | 100 / 100 / 100 / 100 | 120 / 120 / 120 / 120 | 156 / 156 / 156 / 156 |

Áp hệ số mốc lên bốn dòng của riêng vũ khí, rồi cộng Hợp thành và chỉ số từ nhân vật, nón, áo. Ví dụ thêm 50 Công Hợp thành cho Pháo +12 cho 479 Công từ món. Giữ sát thương gốc đã duyệt là 220, riêng Pháo 225.

Công nhân sát thương lên đối thủ với `1 + Công / 1.000` và Thủ nhân sát thương nhận với `1.000 / (1.000 + Thủ)` theo [SD-10](sd-10-stats.md#chỉ-số-và-công-thức-triển-khai). May mắn cho tỷ lệ chí mạng `0,08 + 0,22 × May / (May + max(Công, 100))` với hệ số `1,5 + 0,3 × May / (800 + May)` (GM-9.4, thay công thức ×1,4 ban đầu). Hai ghế dùng cùng công thức. P1 lấy trang bị đã chọn và nâng cấp trong hồ sơ. P2 dùng bộ mẫu và vũ khí đã chọn ở +0. Bia phòng tập có 0 Thủ.

Nhanh dùng điểm đầy đủ để xét người mở trận và tính Delay gốc `1600 − 1200 × Nhanh / (Nhanh + 1200)` theo [SD-12 GM-1](sd-12-gunny-mechanics.md#gm-1--thứ-tự-lượt-theo-delay-thay-sd-08-g2g3). Ví dụ Phi Tiêu có 275 Nhanh và Pháo có 44 Nhanh: sau 30 lượt bắn thường, Phi Tiêu được 16 lượt, Pháo 14. Luật lượt nối theo `min(4, floor(Nhanh / 60))` trước đây đã bỏ. Mốc thể lực theo Nhanh làm ở GM-2.

Đối chứng ở +0, chỉ tính điểm vũ khí, chưa có chí mạng, Pow, nón áo hoặc Hợp thành. Pháo bắn Lựu Đạn trúng thẳng gây 225 HP, chiều ngược lại gây 215 HP. Pháo bắn Phi Tiêu gây 278 HP, còn Phi Tiêu bắn Pháo gây 220 HP và có lợi thế mở trận. Qua 100 cặp vũ khí gồm Ống gió, một phát gây 178–278 HP, tương ứng 4–6 phát để hạ 1.000 HP. Các kèo với Pow, chí mạng, bộ mặc và cường hóa cao cần thêm dữ liệu chơi thử trên hai sân.

Vũ khí mới khai báo bốn điểm gốc trong `attributes` của danh mục, dùng ngân sách 418 ở +0 và 650 ở +12 cho dòng cơ bản. Sát thương gốc theo mốc 220, với Pháo là ngoại lệ 225 đã duyệt. Chọn thuộc tính trội theo vai trò, dùng chung công thức mốc thay vì nhập tay chỉ số từng cấp. Kiểu dáng của Súng chuẩn dùng chung bản ghi nâng cấp. Chỉ số Túi, Xưởng và trận phải đối chiếu được ở +9, +10, +11 và +12.

Trong Túi, chuột phải lên ô vũ khí hoặc trang bị để mặc vào bộ đang thử. Nhấp lại món đã mặc giữ nguyên lựa chọn. Bấm **Lưu trang bị** để ghi vào hồ sơ.

### Cân bằng sát thương và hộ giáp khi cường hóa

**Phương án tuyến tính trước đó để đối chiếu.** Công thức sát thương vũ khí theo định hướng hiện tại nằm ở [mục phía trên](#công-thức-sát-thương-cường-hóa-theo-gunny-pc). Với Hộ giáp, ảnh áo Cơn thịnh nộ Sulan +11 ghi 60 nền và 111 cộng thêm, cùng khớp với tăng 10% lũy tiến. Bảng Gunny cũng ghi Công, Thủ, Nhanh, May mắn tăng qua các mốc riêng. Ví dụ Lu Gạch +12 có 308 Công từ 198 ở +0, tương đương tăng 56%, trong khi Sát thương tăng 214%. [So sánh +12 của Gunny Team](https://gunnypc.vnggames.com/tin-tuc/cong-dong/so-sanh-vu-khi-wow-va-vu-khi-truyen-thuyet.html) · [Ảnh áo Sulan +11](https://img.zing.vn/gunnynew/images/data/19-06-2011/1.jpg) · [Bảng thuộc tính](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/vu-khi.html)

Ở thời điểm lập phương án, vũ khí local dùng +2 Công mỗi cấp và nón hoặc áo dùng +2 Thủ mỗi cấp. Với Ống gió và ba món đều +5, phát trúng thẳng từ 230 giảm còn 207 khi đối phương có nón và áo +5. Pow ba tia dùng hệ số 0,52 cho mỗi tia khi dùng riêng, tổng 1,56 trước hệ số Pow nếu cả ba trúng thẳng. [Luồng cộng chỉ số hiện hành](../../battle/arena.gd#L198) · [Phóng đạn và tính sát thương](../../battle/match_rules.gd#L307)

**Công thức của phương án tuyến tính**

- Vũ khí cộng 1% Sát thương gốc mỗi cấp, tính tuyến tính trên chỉ số gốc. Phần Công từ Hợp thành cộng sau khi tính cường hóa.
- Nón và áo mỗi món cộng 4 điểm Hộ giáp mỗi cấp. Cộng hai món, rồi nhân sát thương nhận với `800 / (800 + Hộ giáp)`. Chỉ số 800 cùng thang tham chiếu trong [SD-10](sd-10-stats.md#6-câu-hỏi-bổ-sung). Hộ giáp từ hai món +5 giảm 4,76%, hai món +12 giảm 10,71% trên phần sát thương còn lại.
- Giảm sát thương theo vai trò vũ khí và Thủ từ Hợp thành đi chung lớp Phòng thủ. Áp Phòng thủ và Hộ giáp nối tiếp. Xuyên khi Pow của Sấm Sét bỏ qua 40% **lớp Phòng thủ** của mục tiêu. Hộ giáp vẫn giảm sát thương theo điểm. Làm tròn từng viên sau khi tính suy giảm theo khoảng cách, Pow, chí mạng và Khiên.
- Pow ba tia chia ngân sách sát thương đều cho ba tia. Đạo cụ x3 trùng với Pow đã có ba tia nên khóa tổ hợp này ở giao diện và lớp luật. +1 hoặc +2 vẫn dùng ngân sách theo hệ số lượt bắn hiện hành.

| Cấp của vũ khí, nón và áo | Ống gió đánh mục tiêu +0 | Mục tiêu nhận khi chỉ có hai món thủ cấp đó, người bắn +0 | Hai bên cùng cấp |
| --- | ---: | ---: | ---: |
| +0 | 220 | 220 | 220 |
| +5 | 231 | 210 | 220 |
| +12 | 246 | 196 | 220 |

**Chỉ số vũ khí đề xuất ở +0**

Các cột Gunny dùng bảng WOW của VNG theo thứ tự Sát thương / Công / Thủ / Nhanh / May mắn. Các cột Skyline dùng thang 1.000 HP và luật lượt local. Giữ góc bắn và bán kính hố trong lần cân bằng đầu để dễ đo tác động của chỉ số. [Bảng WOW](https://gunnypc.vnggames.com/gioi-thieu-2020/gioi-thieu-28/vu-khi-trang-bi.html) · [Vai trò và Pow của từng vũ khí](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/vu-khi.html)

| Vũ khí | WOW Gunny +0 | Sát thương trước đây → đề xuất tuyến tính | Giảm từ Phòng thủ | Nhanh | Chí mạng | Pow đề xuất |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| Ống gió | — | 220 → 220 | 0% | 0 | 0% | ×1,20 |
| Lu Gạch | 220 / 198 / 143 / 33 / 44 | 220 → 220 | 8% | 0 | 4% | ×1,38 |
| Lựu Đạn | 220 / 44 / 275 / 33 / 66 | 169 → 185 | 17% | 0 | 3% | ×1,24 |
| Pháo | 225 / 275 / 66 / 44 / 33 | 260 → 242 | 3% | 0 | 3% | ×1,46, ba tia |
| Phi Tiêu | 220 / 66 / 33 / 275 / 44 | 178 → 190 | 2% | 4 | 5% | ×1,38 |
| Tủ Thuốc | 220 / 143 / 33 / 198 / 44 | 237 → 218 | 3% | 3 | 4% | ×1,31 |
| Túi Vũ Khí | 220 / 44 / 198 / 33 / 143 | 193 → 196 | 14% | 1 | 12% | ×1,31 |
| Sấm Sét | 220 / 33 / 44 / 66 / 275 | 199 → 198 | 3% | 1 | 16% | ×1,45, ba tia, xuyên 40% Phòng thủ |
| Tivi Tủ Lạnh | 220 / 104 / 105 / 104 / 105 | 215 → 211 | 8% | 1 | 7% | ×1,32 |
| Giỏ Đồ | 220 / 44 / 33 / 143 / 198 | 185 → 190 | 3% | 3 | 14% | ×1,40, ba tia |

Lựu Đạn vẫn dẫn về Thủ và đào, đồng thời có thêm sát thương thường để giảm số kèo cần bảy hoặc tám phát. Pháo dẫn sát thương nhưng phải trúng đủ ba tia để đạt trần Pow. Tủ Thuốc đổi bớt sát thương để trả giá cho lợi thế đi trước và tích lượt nhờ Nhanh 3. Giỏ Đồ có Nhanh 3 để Phi Tiêu giữ vai trò nhanh nhất. Sấm Sét giữ tỷ lệ chí mạng cao nhất và dùng Pow để đối phó với lớp Phòng thủ.

Tính đủ 100 cặp có thứ tự giữa 10 cấu hình vũ khí ở +0, đạn thường trúng thẳng, không chí mạng, không Khiên và không đạo cụ. Cấu hình local trước khi gom mốc cho 137–260 HP mỗi phát (4–8 phát hạ 1.000 HP). Đề xuất tuyến tính cho 154–242 HP (5–7 phát). Với mục tiêu Ống gió +0, Pow Sấm Sét đủ ba tia giảm từ 462 xuống 288 HP trước chí mạng. Pháo giảm từ 426 một tia xuống khoảng 354 đủ ba tia. Theo phương án tuyến tính, Pháo +12 dùng Pow và +2 có trần lý thuyết 999 HP với cả chín tia trúng thẳng và chí mạng, trước Hợp thành. Các số tính theo công thức và làm tròn từng viên.

Tiêu chí chơi thử là giữ 5–7 phát thường ở +0, cùng cấp cường hóa giữ nhịp sát thương của cặp vũ khí, và ba tia không vượt hệ số Pow đã công bố khi dùng riêng. So thêm với +1, +2, Hợp thành tối đa, Khiên và Xuyên, đổi ghế trên Bến Mây và Mái nhà hoàng hôn. Theo dõi lượt đi liền của Phi Tiêu và Tủ Thuốc theo Delay, tỷ lệ trúng của từng tia và khả năng đào của Lựu Đạn. Khi có hai hồ sơ, dùng chỉ số đã khóa của mỗi người ở phòng Chỉ số thật và cấu hình đồng nhất ở phòng Công bằng theo SD-10.

### Preview Xưởng rèn theo Gunny 1

Bố cục và tỷ lệ trong mục này đã được thay bằng [bản gunny-online](#cường-hóa-theo-gunny-online) ngày 2026-12-08. Giữ lại làm lịch sử.

Gunny 1 dùng một ô trang bị và tối đa ba ô đá cường hóa. Bên phải chia kho trang bị và kho đạo cụ. Tỷ lệ gốc được đọc cùng các phần cộng từ bùa may mắn, Guild và VIP. Bản thử nghiệm giới hạn +9, giữ cấp khi thất bại ở mốc thấp và bắt đầu có rủi ro giảm cấp từ cấp 5. Hợp thành dùng một đá thuộc tính, với tỷ lệ thấp dần khi cấp đá tăng. [Ảnh và cơ chế Cường hóa Gunny 1](https://gunnypc.vnggames.com/su-kien/gunny-1-phien-ban-thu-nghiem/cuong-hoa-hen-xui-5337.html) · [Ảnh và cơ chế Hợp thành Gunny 1](https://gunnypc.vnggames.com/su-kien-2020/gunny-1-phien-ban-thu-nghiem/hop-thanh-5340.html)

**Tỷ lệ chơi thử đề xuất cho Skyline Duel, tính với một viên**

| Cấp muốn lên | Đá I | Đá II | Đá III | Đá IV | Đá V |
| --- | ---: | ---: | ---: | ---: | ---: |
| +1 | 60% | 100% | 100% | 100% | 100% |
| +2 | 25% | 60% | 100% | 100% | 100% |
| +3 | 10% | 25% | 60% | 100% | 100% |
| +4 | 5% | 10% | 25% | 60% | 100% |
| +5 | 2% | 5% | 8% | 12,5% | 62,5% |

- Cường hóa nhận từ một đến ba viên, cho phép trộn cấp và dùng nhiều viên trong cùng một chồng kho. Cộng tỷ lệ từng viên và giới hạn ở 100%. Mỗi lượt thành công tăng một cấp. Nếu thất bại, trang bị giữ cấp và lượt rèn vẫn tiêu đá đã đặt cùng 60 Vàng nhân tổng cấp đá. Mẫu Lu Gạch +4 đặt V + IV + IV có 87,5% và phí 780 Vàng. Hai viên V đủ 100%. Mốc tối đa và chỉ số thưởng giữ theo bản local cấp 1–5 phía trên.
- Hợp thành giữ bốn họ đá, tỷ lệ 100/90/75/60/45%, phí 80 Vàng nhân cấp đá và quy tắc thay bậc thấp hơn của cùng thuộc tính. Mẫu Huyền Vũ IV nâng Thủ từ +40 lên +80 với 60% và phí 320 Vàng. Thất bại tiêu đá và phí, giữ bậc đang có. Dung luyện vẫn cần bốn viên cùng họ và cấp để nhận một viên cấp kế.
- Bố cục Skyline dùng khung xanh đậm và viền đồng. Kho trang bị và đá nằm bên phải. Bên trái hiện món đã chọn, ô đá, chênh lệch chỉ số, tỷ lệ, phí và hậu quả khi thất bại. Tích hợp sau duyệt cần chọn bằng nhấp hoặc bàn phím, bỏ từng ô, báo tồn kho thiếu, cập nhật tỷ lệ trước xác nhận và trả kết quả ngay trong xưởng. Hiệu ứng rèn cần có phương án tĩnh khi bật Giảm chuyển động.
- Khi đổi luật, giữ nguyên cấp đã đạt. Với XP lẻ giữa hai cấp, đề xuất chuyển phần trăm tiến độ trong khoảng đó thành số điểm phần trăm cộng vào tỷ lệ rèn của cấp kế. Giữ khoản cộng qua lần thất bại, xóa khi lên cấp. Ví dụ 12 XP giữa +1 (5 XP) và +2 (17 XP) chuyển thành 58,33 điểm phần trăm. Kho đá và biên nhận cũ tiếp tục đọc được. Xác thực món, số đá, số dư, cấp và biên nhận trước khi rút kết quả. Lưu phí, đá, kết quả và biên nhận trong cùng giao dịch.

Hai render Godot dùng sprite Skyline và số liệu mẫu. Xưởng trong game hiện chạy công thức XP của mục trên. Tiêu chí duyệt là đọc rõ món, số đá, tỷ lệ, phí và kết quả dự kiến ở cả 960×540 và 640×360. [Preview Cường hóa](../../screenshots/sd-11/xuong-cuong-hoa-preview.png) · [Preview Hợp thành](../../screenshots/sd-11/xuong-hop-thanh-preview.png)

## Lưu trữ dữ liệu người chơi

### P2 · Hồ sơ cục bộ

- `user://profile.json` giữ `schema_version`, `active_loadout_id`, danh sách vật phẩm và bộ đồ đã lưu. Khởi tạo gói đồ mẫu ở lần đầu. P1 dùng hồ sơ local, P2 có thể dùng bộ khách mặc định. Tệp local chỉ có giá trị offline. Khi vào online, tài khoản nhận gói đồ khởi đầu do máy chủ cấp.
- Khi Lưu, kiểm tra tham chiếu trước, ghi tệp tạm và giữ bản tốt gần nhất để phục hồi. Khi nạp, kiểm tra dữ liệu rồi chuyển đổi theo từng phiên bản. Nếu tệp chính hỏng thì thử bản dự phòng. Khi gặp định dạng mới hơn bản game, giữ tệp gốc và dùng hồ sơ tạm trong phiên.
- Bản web dùng IndexedDB qua `user://`. Kiểm tra đóng và mở lại bằng bản export trên trình duyệt thật. Khi trình duyệt chặn lưu, cho chơi trong phiên và báo rõ trạng thái lưu. [Godot Web Export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html#using-cookies-for-data-persistence)

```json
{
  "schema_version": 1,
  "active_loadout_id": "default",
  "items": [
    {"instance_id": "5ea9682a-af2b-45d9-ae76-07131bdd98c8", "item_id": "hat_cloud_cap"}
  ],
  "loadouts": [
    {"id": "default", "slots": {"hat": "5ea9682a-af2b-45d9-ae76-07131bdd98c8"}}
  ]
}
```

### P5 · Hồ sơ và kho đồ theo tài khoản

> Từ 2026-12-10, thiết kế triển khai online nằm ở [SD-19 — Tài khoản và lưu trữ online](sd-19-online-account.md). Mục P5 và phần lưu trữ của P7 dưới đây giữ làm tham khảo; khi khác nhau, theo SD-19.

Đề xuất một hồ sơ, một kho và một bộ đồ đang dùng cho mỗi tài khoản ở mốc đầu. PostgreSQL là nguồn dữ liệu online. Client nạp dữ liệu của phiên đăng nhập và giữ bản nháp khi thay đồ. Dạng bảng dưới đây là hợp đồng đề xuất, chi tiết migration viết khi triển khai P5.

| Bảng | Trường và ràng buộc chính |
| --- | --- |
| `accounts` | `id` UUID làm khóa chính, `created_at`. ID này sở hữu dữ liệu xuyên suốt từ tài khoản khách tới tài khoản đã liên kết. |
| `account_identities` | `account_id`, `issuer`, `subject`. Duy nhất theo `(issuer, subject)`. Có thể dùng bảng do dịch vụ xác thực quản lý nếu dịch vụ giữ nguyên ID khi liên kết. |
| `player_profiles` | `account_id` vừa là khóa chính vừa tham chiếu tài khoản, `display_name`. Thêm cấp và XP khi có tiến trình. |
| `item_instances` | `id` UUID, `account_id`, `item_id`, `source_type`, `source_ref`, `created_at`. Kiểm tra `item_id` trong danh mục khi cấp. Thêm `expires_at`, `enhance_level` khi có cơ chế tương ứng. |
| `loadouts` | `id` UUID, `account_id`, `revision`, `name`. P5 cấp sẵn một bộ mặc định khi tạo hồ sơ. |
| `loadout_slots` | `(loadout_id, slot_key)` làm khóa chính, `account_id`, `instance_id`. Hai khóa ngoại ghép theo `account_id` bảo đảm bộ đồ và món cùng chủ. Duy nhất theo `(loadout_id, instance_id)` để một món chỉ nằm ở một ô trong mỗi bộ. |
| `operation_receipts` | Khóa chính `(account_id, operation, request_id)`, dấu vân tay của payload và kết quả đã trả. Lưu cùng transaction với thay đổi. |
| `match_configs` | `match_id`, `started_at`, cấu hình trận đã khóa, gồm phiên bản danh mục, bộ luật và thông số từng ghế. Dùng cho lịch sử, đối chiếu và tra cấu hình khi nối lại. |

Tạo ràng buộc duy nhất trên `(account_id, id)` ở `loadouts` và `item_instances` để làm đích khóa ngoại ghép. Cột dùng để tra kho theo tài khoản và các khóa ngoại thường xuyên truy vấn có index phù hợp. [Ràng buộc PostgreSQL](https://www.postgresql.org/docs/current/ddl-constraints.html)

**Tài khoản khách.** Dùng dịch vụ xác thực cấp phiên khách. API hoặc máy chủ phòng lấy `account_id` từ phiên đã xác thực. Nạp hồ sơ và tạo gói khởi đầu trong một transaction, với khóa nghiệp vụ theo tài khoản và phiên bản gói để đăng nhập lại vẫn chỉ nhận một lần. Sau khi liên kết email hoặc nhà cung cấp đăng nhập, thiết bị khác dùng cùng tài khoản và cùng kho đồ. Nếu danh tính đã gắn vào tài khoản khác, trả lỗi để người chơi chọn tài khoản cần dùng. Khách chưa liên kết có thể mất quyền truy cập khi xóa dữ liệu trình duyệt. [Luồng tài khoản khách và liên kết](https://supabase.com/docs/guides/auth/auth-anonymous)

**Lưu bộ đồ.** Gửi `loadout_id`, `expected_revision`, toàn bộ ánh xạ ô → UUID và `request_id`. Trong transaction, khóa hàng hồ sơ của tài khoản bằng `FOR UPDATE` để các ghi kho/bộ đồ cùng chủ chạy tuần tự. Kiểm tra biên nhận của yêu cầu trước khi so phiên bản. Gửi lại đúng yêu cầu trả kết quả cũ. Dùng lại ID với payload khác hoặc lưu từ bản dữ liệu cũ trả lỗi xung đột. Khi hợp lệ, kiểm tra sở hữu, ô, trùng món và các điều kiện đã bật, ghi trọn bộ, tăng `revision` rồi lưu biên nhận. Client tải bản mới khi xung đột và giữ bản nháp để người dùng áp dụng lại. [Khóa hàng PostgreSQL](https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-ROWS)

**Sẵn sàng và tạo trận.** Client gửi `loadout_id` khi chọn bộ trong phòng. Máy chủ ghi nhận phiên bản bộ đồ và danh mục lúc Sẵn sàng. Khi tạo trận, Godot headless yêu cầu hai bộ đã xác thực từ API. API lấy khóa hồ sơ theo thứ tự ID trong một transaction, đọc lại hai bộ và kiểm tra quyền sở hữu, loại ô, cấp và hạn dùng theo giờ máy chủ nếu các cơ chế này đã bật. Nếu bộ hoặc danh mục thay đổi, hay món mất hiệu lực, yêu cầu xác nhận lại. API trả dữ liệu đã chốt tại thời điểm xác thực. Godot headless chạy `resolve()` trên dữ liệu đó, ghi cấu hình theo `match_id`, rồi khởi tạo trận từ cấu hình đã lưu. Khi khởi tạo lại cùng `match_id` hoặc khi nối lại, dùng cấu hình đã lưu. Đổi đồ hoặc món hết hạn sau thời điểm chốt chỉ ảnh hưởng trận kế tiếp. Trạng thái mô phỏng đang chạy do SD-06 quản lý.

### P7 · Ví, giao dịch và thưởng

**Tiêu chí UI local đã duyệt.** Sảnh mở Nhân vật, Túi, Cửa hàng, Xưởng, Nạp Xu và Cài đặt từ thanh công cụ. Cửa hàng có thẻ ảnh, bộ lọc, tìm món, thử trên chibi và xác nhận đúng giá. Túi hiển thị món sở hữu và nguyên liệu, so sánh với đồ đang mặc và lưu/hủy thay đổi. Gia hạn từ chi tiết món, thanh số dư cập nhật sau giao dịch. Kiểm tra luồng chuột/bàn phím và render 960×540, 640×360.

**Tiêu chí bản thử local B1.** Ba số dư Vàng, Xu, Xu khóa tách riêng và giữ qua lần mở lại. Hoàn thành 1v1 cộng Vàng và nguyên liệu một lần, rèn và ghép trừ Vàng đúng phí, nạp mô phỏng cộng Xu, đổi và mua/gia hạn trừ đúng đơn vị. Giao dịch thất bại giữ nguyên số dư và kho. Hồ sơ v1 giữ các UUID và bộ đồ đã lưu khi lên v2. Món hết hạn vẫn có thể gia hạn, chỉ mặc được khi còn hạn. Chỉ số rèn hiển thị trong Trang bị. Kiểm tra Godot headless và bản render 960×540, 640×360.

**Bản local đã chạy.** Hồ sơ mới có 300 Vàng, 0 Xu, 100 Xu khóa, 2 mảnh kính và 20 món khởi đầu. Hồ sơ đã tồn tại giữ món sở hữu. Kết thúc 1v1 cấp 40 Vàng và 1 mảnh kính một lần, rèn mũ tốn 60 Vàng mỗi cấp, ghép Kính Lam tốn 100 Vàng và 2 mảnh. Nạp mô phỏng cộng 100 Xu, có thể đổi 50 Xu lấy 50 Xu khóa. Cửa hàng có sáu món mẫu, trong đó Kính Sương giá 80 Xu khóa trong 7 ngày và gia hạn thêm 7 ngày giá 40. Tiền và nguyên liệu cập nhật cùng kho trong hồ sơ JSON v2. Nạp thật và ví máy chủ thuộc phần triển khai online. [Bố cục và render](../design/hub-and-hud.md#preview-sd-11--cửa-hàng-túi-và-nhân-vật)

| Dữ liệu | Cách ghi |
| --- | --- |
| `wallets` | Một số dư nguyên không âm cho mỗi cặp `(account_id, currency)`. |
| `ledger_entries` | Chỉ ghi thêm, gồm tài khoản, đơn vị tiền, số tăng/giảm, lý do, mã nghiệp vụ và thời điểm. Có thể gắn các ID món liên quan. Sửa sai bằng bút toán bù có tham chiếu giao dịch gốc. |
| `reward_claims` | Duy nhất theo `(match_id, account_id, reward_type)`. Nguồn thưởng là kết quả chính thức của máy chủ. |

Ví dụ khi mua mũ, client gửi ID món đang bán và `request_id`. Máy chủ tra giá, kiểm tra số dư, trừ tiền, cấp món, ghi sổ và ghi biên nhận trong một transaction. Lỗi giữa chừng hoàn tác toàn bộ. Nếu phản hồi thất lạc, gửi lại cùng ID nhận đúng UUID mũ đã cấp. Khóa nghiệp vụ riêng của thưởng ngăn cùng kết quả cấp hai lần kể cả khi gửi bằng hai ID yêu cầu khác nhau.

#### Đề xuất tiền tệ cho bản đầu

| Tham chiếu | Cơ chế được VNG mô tả | Áp dụng cho Skyline Duel |
| --- | --- | --- |
| Gunny PC đời đầu | Bản 2.0 mô tả Vàng cho thao tác trên trang bị, Lễ Kim và Huy Chương từ nhiệm vụ/chiến đấu để đổi vật phẩm. | Cho người chơi một đường kiếm và chọn món bằng hoạt động trong game. [Thông báo Gunny 2.0](https://gunnypc.vnggames.com/tin-tuc/su-kien/gunny-2-0-dai-chien-boss-ga.html) |
| Gunny II (2012) | Gộp Lễ Kim và Huân Chương thành Xu khóa. Xu khóa mua món và gia hạn. Xu nạp có thể mua trong shop và giao dịch qua đấu giá hoặc thư. | Dùng một số dư kiếm được. Chỉ mở thêm luồng mua nếu có mục đích riêng. [Thông báo Gunny II](https://gunnypc.vnggames.com/tin-tuc/cong-dong/chu-y-phan-biet-xu-va-xu-khoa-trong-gunny-ii.html) |
| Gunny Mobi | Hướng dẫn phân biệt nguồn Xu và Xu khóa. Bản cập nhật 06/2024 hiển thị cả Xu, Xu khóa, Vàng và có lệnh bài đổi thưởng riêng. | Dùng mốc sự kiện để trao món, giữ ít số dư phải theo dõi. [Hướng dẫn Mobi](https://gunnymobi.vn/bai-viet/huong-dan/10-cau-hoi-thuong-gap-cua-ga-vang.html) · [Bản cập nhật 06/2024](https://gunnymobi.vn/su-kien/big-update-gunny-mobi-06-2024/h5i5z3i5g4m4t2a4e5l4c2w213y2d4d2q2.html) |
| Gunny Origin | Hướng dẫn nạp có bước đổi Xu Gà sang Xu. Một số sự kiện dùng song song Xu, Xu khóa, Vàng và tiền đổi riêng. Hướng dẫn tân thủ mô tả đấu giá và ưu đãi tăng lực chiến. | Ưu tiên giá cố định và thưởng chọn trực tiếp. Đề xuất để đấu giá, gia hạn và nạp tiền tăng lực chiến ngoài bản đầu. [Nạp Xu](https://gunnyorigin.vnggames.com/tin-tuc/huong-dan/huong-dan-nap-xu.html) · [Sự kiện máy chủ 287](https://gunnyorigin.vnggames.com/tin-tuc/tin-tuc/chuoi-su-kien-server-moi-287.html) · [Hướng dẫn tân thủ](https://gunnyorigin.vnggames.com/tin-tuc/huong-dan/7-ngay-dau-choi-gi.html) |

- **Một loại Vàng, gắn tài khoản.** Kiếm từ mốc hướng dẫn một lần và trận Công bằng đủ điều kiện khi có ghép trận công khai. Hai người hoàn thành trận nhận cùng mức cơ bản. Thưởng phòng mã và Phòng tập dùng mốc một lần hoặc tắt. Khi luồng online chỉ có phòng mã, thử giao dịch bằng ngân sách do máy chủ cấp trong môi trường chơi thử. Đạo cụ trận tiếp tục dùng thể lực theo luật SD-07.
- **Mua trực tiếp.** Shop thử bán kính, tóc, ngoại hình vũ khí, biểu cảm hoặc bộ phối với giá cố định và quyền sở hữu vĩnh viễn. Bộ khởi đầu đầy đủ. Nếu mở Chỉ số thật thì công khai lộ trình kiếm trang bị ảnh hưởng trận qua chơi. Phòng Công bằng dùng cùng thông số theo SD-10.
- **Dải giá để chơi thử.** Mốc hướng dẫn +40 Vàng, trận hợp lệ +20, món trang trí đầu 120, bộ ngoại hình 360. Với số dư ban đầu bằng 0, sau hướng dẫn cần 4 hoặc 16 trận tương ứng nếu dành toàn bộ Vàng. Có thể thử ngân sách tối đa 20 trận trả thưởng mỗi tuần và điều chỉnh theo số trận thật. Thưởng tuần cộng dồn theo mốc hoạt động để người chơi tự chọn hôm chơi.
- **Mở rộng doanh thu và mùa giải.** Khi có nhu cầu thu phí, thử bán trực tiếp gói ngoại hình giá rõ ràng. Chỉ cân nhắc ví mua riêng nếu có lợi ích thực tế. Mùa đầu trao ngoại hình hoặc danh hiệu trực tiếp theo mốc. Đề xuất hoãn giao dịch giữa người chơi, rương ngẫu nhiên trả phí và tiền sự kiện riêng.
- **Nghiệm thu P7.** Máy chủ tự cộng thưởng từ kết quả chính thức. API trả số dư và lý do giao dịch. Thử xử lý lại kết quả, hai lệnh mua khi số dư chỉ đủ một món và phục hồi sau mất phản hồi. Đối soát số dư với tổng bút toán, theo dõi Vàng cấp/tiêu mỗi tuần, thời gian đến lần mua đầu, số dư theo nhóm người chơi và tỷ trọng thưởng theo cặp đấu trước khi thay giá hoặc phần thưởng.

Đây là đề xuất ban đầu dùng làm mốc so sánh. Bản local đã duyệt thử cả ba đơn vị theo thông số B1 ở trên. Giá chính thức và cơ chế thu phí online còn mở.

### Lựa chọn backend

Đề xuất E4 là **PostgreSQL và một API nhỏ cho hồ sơ, kho và bộ đồ**, dùng dịch vụ xác thực quản lý sẵn. Godot headless vẫn vận hành phòng và trận theo [SD-06](sd-06-room-pvp.md), trao đổi dữ liệu bộ đồ và cấu hình trận với API qua kết nối nội bộ. Vòng lặp mô phỏng chạy từ cấu hình đã khóa trong bộ nhớ. Có thể chạy chung một môi trường ở P5. Chọn nhà cung cấp xác thực và nơi chạy khi dựng bản thử P5.

| Phương án | Khả năng sẵn có | Việc cần làm cho SD-11 |
| --- | --- | --- |
| API nhỏ và PostgreSQL | Dùng trực tiếp khóa ngoại ghép, giao dịch và lịch sử ở trên. | Viết API, migration, phân quyền và quy trình sao lưu/khôi phục. Dùng dịch vụ xác thực đã chọn. [PostgreSQL](https://www.postgresql.org/docs/current/tutorial-transactions.html) |
| API nhỏ và MongoDB | Bộ đồ có thể lưu trong một document. Replica set hỗ trợ giao dịch nhiều document cho cấp đồ, lưu có biên nhận và kinh tế. | Kiểm tra quan hệ sở hữu trong API và giao dịch. Đo truy vấn kho, thử lưu đồng thời, chuyển primary và khôi phục dữ liệu trước khi chọn cho E4. [Giao dịch MongoDB](https://www.mongodb.com/docs/manual/core/transactions-production-consideration/) |
| Supabase cho Auth và PostgreSQL | Có đăng nhập khách, liên kết danh tính và hàm cơ sở dữ liệu. Có thể làm nền cho phương án API nhỏ. | Kiểm tra luồng liên kết trên bản web và giới hạn quyền ghi kho, ví và thưởng vào API hoặc hàm phía máy chủ. [Supabase Auth](https://supabase.com/docs/guides/auth/auth-anonymous) · [Database Functions](https://supabase.com/docs/guides/database/functions) |
| Nakama | Có xác thực và lưu trữ JSON theo chủ sở hữu, hữu ích khi cần thêm dịch vụ game. | Mô hình hóa kho và bộ đồ bằng storage/RPC, kiểm chứng tính nguyên tử và đối soát nếu sau này chọn ví Nakama. [Xác thực](https://heroiclabs.com/docs/authentication/) · [Storage Engine](https://heroiclabs.com/docs/nakama/concepts/storage/) |

#### Phương án MongoDB cho P5

- Tách hồ sơ, định danh, kho, bộ đồ, biên nhận và cấu hình trận thành các collection. Mỗi món sở hữu là một document có `_id` (UUID của món), `account_id`, `item_id`, nguồn và thời điểm nhận. Nhúng ánh xạ ô → UUID vào document bộ đồ vì số ô cố định. Kiểm tra kiểu dữ liệu trong DB và quan hệ sở hữu ở API. [Mảng tăng không giới hạn](https://www.mongodb.com/docs/manual/data-modeling/design-antipatterns/unbounded-arrays/)
- Chọn index từ truy vấn thật. Ví dụ kho lọc theo chủ và ô rồi sắp theo ngày nhận có thể dùng `{account_id: 1, slot_type: 1, acquired_at: -1, _id: -1}` nếu lưu `slot_type` ổn định trên món đã cấp. Phân trang theo cặp `(acquired_at, _id)`. Thêm index dành cho danh sách toàn kho nếu luồng này có tải. Kiểm tra số document đọc so với số trả về trong `explain("executionStats")`. [Sắp xếp bằng index](https://www.mongodb.com/docs/manual/tutorial/sort-results-with-indexes/) · [Explain](https://www.mongodb.com/docs/manual/reference/explain-results/)
- Lưu bộ theo `expected_revision`. Ghi bộ và biên nhận trong transaction. Dùng unique index cho danh tính, khóa nghiệp vụ cấp thưởng, `match_id` và `(account_id, operation, request_id)`. Kiểm tra nội dung yêu cầu trước khi trả biên nhận cũ. Với thao tác đổi hiệu lực món có thể chạy cùng lưu/chốt bộ, cập nhật cùng document điều phối theo tài khoản trong transaction để phát hiện xung đột khi đọc quyền sở hữu. Giữ transaction ngắn, dùng retry có giới hạn và xác nhận ghi theo đa số cho dữ liệu sở hữu. [Giao dịch và xung đột ghi](https://www.mongodb.com/docs/manual/core/transactions-production-consideration/) · [Unique indexes](https://www.mongodb.com/docs/manual/core/index-unique/)
- Production ban đầu dùng replica set có dự phòng, thí dụ Atlas với gói hỗ trợ chính sách backup cần dùng. Đặt API và DB cùng vùng, dùng kết nối qua pool, TLS, quyền tối thiểu và giới hạn mạng. Đo p95/p99 cho mở kho, lưu bộ và chốt trận, theo dõi lỗi, retry, pool và độ trễ sao chép. Thử mất primary khi đang lưu và khôi phục về một thời điểm vào staging, đối soát kho, biên nhận và sổ cái khi có P7. Cân nhắc sharding sau khi đo thấy giới hạn và kiểm tra tác động tới unique index. [Bảo mật Atlas](https://www.mongodb.com/docs/atlas/setup-cluster-security/) · [Khôi phục Atlas](https://www.mongodb.com/docs/atlas/backup/cloud-backup/restore-from-continuous/)

E4 đang ở mức đề xuất. Tiêu chí thử phương án MongoDB gồm kho 1.000 món theo dữ liệu thử ở trên, hai thiết bị lưu cùng phiên bản, gửi lại yêu cầu sau khi mất phản hồi, chốt trận cùng lúc với đổi hiệu lực món và khôi phục DB. Chỉ chọn cấu hình production khi có lưu lượng mục tiêu, yêu cầu khôi phục và kết quả đo.

## Chỉ số nâng cao: xuyên giáp và bạo kích

### Hiện trạng

| Phần | Bạo kích (chí mạng) | Xuyên giáp, xuyên Phòng thủ |
| --- | --- | --- |
| Lớp luật | Đã có ([GM-9](sd-12-gunny-mechanics.md#gm-9--chí-mạng-theo-may-mắn-kiểu-gunny)). | Chưa có. |
| Tham khảo Gunny/DDTank | May mắn cho tỷ lệ `75 × L / (800 + L)` (trần 75%) và cộng thêm `(0,5 + L × 0,0003) × sát thương`. Công thức cộng đồng, chưa đối chiếu bản gốc. [Nghiên cứu](sd-10-stats.md#may-mắn-và-chí-mạng-cxm) | May mắn người bắn trừ vào Phòng thủ mục tiêu, không trừ Hộ giáp. [Công thức](sd-10-stats.md#công-thức-sát-thương-cxm) |
| Mô phỏng | `tools/sim_stats_balance.py` có `crit_chance` và `crit_bonus`. `tools/sim_crit_balance.py` so sáu cách rút theo luật đã duyệt. [Kết quả](#cân-bằng-kết-quả-mô-phỏng) | Đã có mô hình hai lớp Hộ giáp và Phòng thủ với May mắn trừ Phòng thủ. Chưa có trường xuyên riêng. |
| Quyết định | G18: đã làm ở GM-9 với RNG riêng, không đổi chuỗi gió. | G10: hoãn cùng May mắn. G17: Hộ giáp chờ có trang bị. |
| Hằng số khi mở | G21 gợi ý `CRIT_K 400`, chí mạng cộng `0,7`. SD-11 đề xuất giữ `800`, hệ số giảm dần và May mắn tối đa 800. [Lớp 1](#lớp-1-bạo-kích-theo-may-mắn) | G21: `ARMOR_K 800`, `DEFENCE_K 900`, ATK `0,0012`. |

Lý do hoãn lúc đó (GM-9 đã quyết định làm, chỉ giữ trần hệ số và RNG riêng): trận 1v1 với 1.000 HP chỉ cần 4–6 phát. Một phát bạo kích theo [Lớp 1](#lớp-1-bạo-kích-theo-may-mắn) biến 220 thành 352 HP, gần bằng thêm một phát. Hai phát chí mạng liền có thể quyết định trận chỉ bằng may rủi. Trận cơ bản cũng chưa có dữ liệu cân bằng.

### Xuyên giáp (làm trước)

Không dùng ngẫu nhiên, dễ cân bằng và kiểm thử.

- Thêm trường `penetration` (số nguyên không âm). Phòng thủ hiệu dụng là `max(0, defence − penetration)`. Có thể thêm `penetration_pct` sau.
- Ví dụ: mục tiêu DEF 150 nhận 191 HP từ bộ chuẩn. Người bắn có xuyên 100 thì DEF còn 50 và mục tiêu nhận `roundi(220 × 1000 / 1050) = 210` HP.
- Vai trò: khắc chế người dồn Phòng thủ, đặt ở nhẫn theo [bảng ô](#nhóm-đồ-và-ô).

### Bạo kích (đã làm ở GM-9, giữ tất định)

Tham khảo, luật đề xuất, cách đưa vào Godot và kết quả mô phỏng ghi ở [Bạo kích](#bạo-kích-tham-khảo-triển-khai-và-cân-bằng).

### Dữ liệu và kiểm thử

- Thêm `penetration` và `luck` vào danh mục, `resolve()`, giới hạn trong `ruleset` và `fighters[]`. Phòng Công bằng đặt tất cả về 0.
- Ca xuyên 100 cho 210 HP. Các ca bạo kích liệt kê ở [kiểm thử bạo kích](#kiểm-thử-bạo-kích).
- Thêm cột xuyên giáp vào mô phỏng và chạy lại bảng G21 trước khi chốt hằng số.

## Bạo kích: tham khảo, triển khai và cân bằng

**Cập nhật 2026-12-03:** [SD-12 GM-9](sd-12-gunny-mechanics.md#gm-9--chí-mạng-theo-may-mắn-kiểu-gunny) thay cách rút PRD bằng ngẫu nhiên thuần như Gunny, nâng trần tích hệ số lên ×2,5 và cho tự trúng, phòng tập, phòng Công bằng (May mắn chuẩn 100) đều có thể bạo kích. Phần còn lại của Lớp 1 giữ nguyên.

**Đã chốt 2026-12-02:** không dùng Kháng bạo. Bạo kích triển khai theo ba lớp: Lớp 1 là luật nền theo May mắn, Lớp 2 là biến thể "ngắm chuẩn" để so trong vòng chơi thử của P6, Lớp 3 mở rộng sau khi có đủ vũ khí và dữ liệu cân bằng.

### Tham khảo Gunny, DDTank và các game khác

Nguồn về công thức đều là bài cộng đồng năm 2010 trên trang Gunny PC (bản 2.0 và 2.3). Các bản mới chỉ mô tả hiệu ứng, không công bố công thức hay trần. Số liệu dưới đây dùng để chọn khoảng giá trị và hướng cân bằng.

| Điểm tham khảo | Nội dung | Nguồn |
| --- | --- | --- |
| Hệ số bạo kích, Gunny PC 2010 | Sát thương bạo kích bằng sát thương thường nhân hệ số theo vũ khí: Lu gạch 1,62–1,63, Sấm sét 1,58–1,59, Pháo 1,6, Lựu đạn 1,61–1,62. Bạo kích xuất hiện nhiều khi May mắn trên 400 hoặc khi dùng châu báu bạo kích. | [C1] |
| Ý kiến người chơi bản 2.3 | Bạo kích cộng khoảng 70–80% và bỏ qua giáp đối phương. Xuyên giáp cộng tối đa khoảng 350 sát thương. | [C2] |
| May mắn bản 2.0 | Mỗi điểm May mắn trừ 1 Phòng thủ của đối phương. Bản 2.3 đổi cơ chế. | [C3] |
| Gunny Mobi | Ngọc Bạo kích tăng tỷ lệ bạo kích. Người viết nhận xét một đòn bạo kích "có thể win luôn trong 1 turn". | [C4] |
| Gunny PC, bùa thú cưỡi | Thuộc tính cấp 2 chia thành cặp đối: Bạo kích ↔ Kháng bạo, Bạo thương ↔ Bảo vệ, Phá giáp ↔ Miễn thương, POW ↔ Tất kháng. Tối đa 3 bùa cùng loại. Chỉ có tác dụng trong PvP. | [C5] |
| Gunny Origin, pháp bảo (2024) | Bạo kích là hiệu ứng tạm thời: tỷ lệ +15% trong 1 lượt. Phía thủ có 20% cơ hội miễn bạo kích trong 2 lượt, hoặc giảm 5% bạo thương phải chịu. | [C6] |
| Gunny PC, nguyên tố (2019) | Hiệu ứng chỉ lấy thuộc tính có điểm cao nhất. Kỹ năng đặc biệt của thần hộ mệnh không cộng dồn, chỉ tính mức cao nhất. | [C7] |
| DDTank Origin, Gunny Origin | May mắn và tỷ lệ bạo kích gắn với loại vũ khí. Plunger, Laser hay Túi vũ khí có May mắn và tỷ lệ bạo kích cao. | [C8], [C9] |
| Liên Minh Huyền Thoại | Tỷ lệ tối đa 100%. Cách rút giả ngẫu nhiên giữ một phần tỷ lệ còn thiếu nên dưới 100% không có bạo kích chắc chắn. Tỷ lệ 25% có xác suất tối đa 85%. | [C10] |
| Dota 2 | PRD: tỷ lệ 25% bắt đầu ở khoảng 8,5% và tăng sau mỗi lần không kích hoạt. Xác suất chạm 100% sau khoảng `1/C` lần. | [C11] |
| Mã máy chủ và client DDTank 4.1 | Tỷ lệ `45 × L / (800 + L)` cộng tỷ lệ pet, rút `Random.Next(100)` cho từng mục tiêu ở từng viên. Phần chí mạng cộng vào sát thương đã qua Công, Hộ giáp, Thủ và hệ số đạo cụ. Client hiện tổng: trúng thường bay lên, chí mạng là số đỏ trên nền đỏ, phóng to tại chỗ. May mắn người bắn trừ vào Thủ mục tiêu. | [C12] |
| Công thức cộng đồng đã ghi ở SD-10 | Tỷ lệ `75% × L / (800 + L)`, cộng thêm `0,5 + 0,0003 × L`. Hệ số cộng tăng tuyến tính, May mắn 4.000 cho ×2,70. | [SD-10](sd-10-stats.md#may-mắn-và-chí-mạng-cxm) |

Gunny dùng ngẫu nhiên thuần trong trận đông người, nhiều lượt. Skyline Duel đấu 1v1, chỉ 4–6 phát trúng là xong, nên cần chặn chuỗi may rủi, trần hệ số và việc dồn May mắn. Không có Kháng bạo, bộ May mắn bị cân bằng bằng cách đổi HP lấy chỉ số, bằng Phòng thủ và Khiên vẫn giảm sát thương bạo kích, bằng Nộ cho bên bị trúng và bằng trần ×2,0.

### Lớp 1: Bạo kích theo May mắn

| Mục | Quy tắc |
| --- | --- |
| Chỉ số | `luck` (May mắn) chỉ phục vụ bạo kích. Xuyên Phòng thủ dùng trường `penetration` riêng (E5). Không có Kháng bạo. |
| Giới hạn | ~~Cắt May mắn ở 800~~ (bỏ 2026-12-04, GM-9.4). May mắn không có trần; tỷ lệ và hệ số tự bão hòa. Nguồn bản đầu là dây chuyền. Tối đa 2 món có May mắn trong một bộ khi vũ khí cũng mang May mắn (E8). |
| Tỷ lệ | `p = 0,08 + 0,22 × L / (L + max(Công, 100))` (GM-9.4, thay `0,75 × L / (800 + L)`). Sàn 8%, tiệm cận 30%. May bằng Công cho 19%; May 100 với Công 400 cho 12,4%. |
| Hệ số | Bạo kích nhân `1,5 + 0,3 × L / (800 + L)`. May mắn 400 cho ×1,60, 800 cho ×1,65, không bao giờ quá ×1,80 vì không còn trần May. |
| Khi nào rút | Mỗi viên gây sát thương lớn hơn 0 rút một lần, kể cả tự trúng và phòng tập (GM-9.5). Không rút khi viên trượt, với Băng, Bay hoặc khi `p = 0`. |
| Cách rút | **Đã thay bằng ngẫu nhiên thuần (GM-9.1).** Ghi chú cũ, không còn áp dụng: **PRD có trần**: xác suất bậc n là `min(0,85, C × n)`, về bậc 1 sau mỗi lần bạo kích. Không bao giờ có phát bạo kích chắc chắn. Trận mở ở bậc `round(p / C)`. Với `p = 25%` thì `C ≈ 0,0847`, bậc mở là 3. Phương án dự phòng là **tích bạo** tất định (E6). |
| Phòng thủ | Bạo kích không bỏ qua Phòng thủ. Phần khắc chế Phòng thủ do xuyên giáp đảm nhận. |
| Trần hệ số | **Đã bỏ 2026-12-16** (GM-9.2), không còn trần. Trước đó ×2,5, thay ×2,0 của E7. |
| Nộ | HP thực mất do bạo kích cộng Nộ cho bên bị trúng như thường. |
| Làm tròn | Nhân hệ số vào công thức SD-10 trước lần làm tròn duy nhất của mỗi viên. |
| Công bằng | Dùng May và Công chuẩn `FAIR_LUCK = FAIR_ATTACK = 100`: 19%, ×1,53 (GM-9.5, thay `luck = 0`). |

### Lớp 2: Bạo kích nhờ ngắm chuẩn (biến thể chơi thử)

- Bật bằng cờ `crit_mode = "aim"` trong `ruleset`, thay cho cách rút của Lớp 1. Không dùng RNG.
- Viên bạo kích khi điểm nổ cách tâm thân mục tiêu không quá `r_crit`. `r_crit` bằng 0 khi May mắn 0 và tăng theo May mắn tới một trần nhỏ hơn nhiều so với bán kính nổ 82 px. Hệ số bạo kích dùng chung công thức Lớp 1 hoặc một mức riêng thấp hơn (E9).
- Mục tiêu là thưởng cho độ chính xác. Cách này khác Gunny.
- Mô phỏng trừu tượng cho thấy bản này mạnh hơn Lớp 1: bạo kích rơi đúng vào các phát vốn đã gây nhiều sát thương. Phát trúng thẳng luôn bạo kích nên bộ May mắn hạ bộ Cân bằng trong 3 phát. Phải chọn `r_crit` và hệ số bằng mô phỏng có quỹ đạo thật trong Godot trước khi chơi thử.

### Lớp 3: Mở rộng sau

- **Bạo kích theo vũ khí** (như DDTank): vũ khí khai báo `crit_bonus` hoặc May mắn riêng, đổi lại sát thương nền thấp hơn. Gắn với 3 vũ khí ra mắt.
- **Bạo kích tạm thời** (như pháp bảo Gunny Origin): kỹ năng tốn thể lực cho +15% tỷ lệ trong 1 lượt và cộng Delay theo SD-08.
- Không làm Kháng bạo hay cặp Bạo thương ↔ Bảo vệ.

### Đưa vào Godot

1. **Cấu hình**: thêm `luck` vào `fighters[]`. Thêm vào bộ luật, dưới `ruleset_id` mới: `LUCK_CAP 800`, `CRIT_CAP 0,75`, `CRIT_K 800`, `CRIT_BASE 0,5`, `CRIT_EXTRA 0,3`, `PRD_CAP 0,85`, `DAMAGE_MULT_CAP 2,0`, `CRIT_SEED_SALT` và `crit_mode` (`"prd_cap"` hoặc `"aim"`).
2. **Trạng thái trong `MatchRules`**: mỗi ghế có `_crit_rng[i]` riêng, seed `seed ^ CRIT_SEED_SALT ^ (i + 1)`, tách khỏi `_rng` của gió và luồng bốc thăm của `_opening_player()`. Khi khởi tạo trận, tính `crit_chance[i]`, `crit_mult[i]`, hằng số PRD `crit_c[i]` (chia đôi như `prd_constant()` trong công cụ mô phỏng, hoặc tra bảng sinh sẵn) và bậc mở `crit_step[i]`. Chơi lại tạo lại toàn bộ.
3. **`_apply_blast()`**: với `index != active`, sau khi tính phần sát thương nền:

   ```gdscript
   var crit := false
   if damage > 0.0 and crit_chance[active] > 0.0:
       crit = _roll_crit(active, point, index)  # prd_cap: so _crit_rng với min(PRD_CAP, crit_c × crit_step)
                                                # aim: khoảng cách điểm nổ tới tâm mục tiêu ≤ r_crit
   var mult := (BOOST_MULTIPLIER if boosted else 1.0) * (RAGE_DAMAGE_MULTIPLIER if rage_armed else 1.0)
   if crit:
       mult *= crit_mult[active]
   # base_part = sát thương nền × hệ số viên × suy giảm × hệ số Tấn công × hệ số Phòng thủ
   damage = base_part * mult  # không trần từ 2026-12-16 (GM-9.2)
   ```

   Khiên áp như hiện tại. Ghi các viên bạo kích vào sự kiện `blast`, ví dụ `"crit": [false, true]` theo ghế, để HUD và bản phát lại đọc.
4. **Ảnh chụp và nối lại**: máy chủ lưu `crit_step[i]` và `_crit_rng[i].state` của từng ghế. Máy chủ quyết định bạo kích, client chỉ diễn hoạt theo sự kiện. Không gửi seed hay trạng thái RNG bạo kích cho client trong trận online, vì client sẽ đoán trước được phát nào bạo kích.
5. **HUD**: số sát thương lớn hơn, đổi màu và có khung nổ tại điểm trúng ([GM-10](sd-12-gunny-mechanics.md#gm-10--số-sát-thương-bay-và-hiệu-ứng-chí-mạng), không dùng chữ "BẠO KÍCH"). Màn chỉ số hiện tỷ lệ và hệ số của hai bên trước lúc sẵn sàng. Khi làm phần này, chạy `ui-flow`, smoke test và render ở hai kích thước.
6. **Mô phỏng**: `python3 -I tools/sim_crit_balance.py --matches 10000` (khoảng 80 giây). Cập nhật bảng dưới đây khi đổi hằng số.

### Kiểm thử bạo kích

- Cùng seed và chuỗi lệnh cho cùng các viên bạo kích. Bật bạo kích không đổi chuỗi gió hay ghế mở trận.
- Fixture có seed khiến bộ May mắn 400 bạo kích ở một viên trúng thẳng: 352 HP lên mục tiêu chuẩn. Có Nộ là 422. Tăng sát thương + bạo kích và Tăng sát thương + Nộ + bạo kích chạm trần ×2,0 thành 440.
- May mắn trên 800 sau khi cộng đồ bị cắt về 800. Bộ có món May mắn thứ ba bị từ chối khi lưu.
- PRD về bậc 1 sau mỗi lần bạo kích, xác suất mỗi bậc không vượt 0,85. Bậc mở là 3 với `p = 25%`. Ảnh chụp giữa trận khôi phục đúng bậc và trạng thái RNG.
- Tự trúng, Băng và phòng tập không bạo kích. Phòng Công bằng không bao giờ bạo kích.
- Với `crit_mode = "aim"`: điểm nổ ngay biên `r_crit` bạo kích, ngoài biên một ô thì không. Kết quả không phụ thuộc RNG.

### Cân bằng: kết quả mô phỏng

Mô hình trừu tượng của [mô phỏng SD-10](sd-10-stats.md#mô-phỏng-cân-bằng) theo luật đã duyệt, chạy `tools/sim_crit_balance.py`. 10.000 trận mỗi ô, seed 20261202. Bộ **May mắn** (May mắn 400, HP 870, 25%, ×1,60) có sát thương trung bình ×1,150, đúng bằng bộ **Công** (ATK 150, HP 870). Hai bộ chỉ khác độ dao động.

| May mắn | Tỷ lệ | Hệ số | Sát thương trung bình | Hệ số tuyến tính cũ | PRD Dota chắc chắn sau |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 200 | 15,0% | ×1,56 | ×1,084 | ×1,56 | 32 lần rút |
| 400 | 25,0% | ×1,60 | ×1,150 | ×1,62 | 12 lần rút |
| 600 | 32,1% | ×1,63 | ×1,202 | ×1,68 | 8 lần rút |
| 800 (trần) | 37,5% | ×1,65 | ×1,244 | ×1,74 | 6 lần rút |
| 4.000 (cắt về 800) | 37,5% | ×1,65 | ×1,244 | ×2,70 | 6 lần rút |

| Số phát thường trúng thẳng để hạ bộ Cân bằng (1.000 HP) | ≤ 3 phát | 4 phát | ≥ 5 phát |
| --- | ---: | ---: | ---: |
| Công | 0% | 100% | 0% |
| May mắn · ngẫu nhiên thuần | 1,5% | 67,5% | 31,0% |
| May mắn · PRD có trần | 0,2% | 85,9% | 13,9% |
| May mắn · tích bạo | 0% | 100% | 0% |
| May mắn · ngắm chuẩn (trúng thẳng luôn bạo kích) | 100% | 0% | 0% |

| Chuỗi trên 1.000.000 lần rút, May mắn 400 | Chuỗi ≥ 8 lần không bạo kích, mỗi 1.000 lần rút | Hai bạo kích liền, mỗi 1.000 lần rút | Chuỗi không bạo kích dài nhất |
| --- | ---: | ---: | ---: |
| Ngẫu nhiên thuần | 25,2 | 62,7 | 41 |
| PRD Dota | 3,5 | 21,5 | 11 |
| PRD có trần | 3,5 | 21,5 | 12 |
| Tích bạo | 0 | 0 | 3 |

| Tỷ lệ thắng của bộ May mắn | Với Cân bằng, trúng 0,4 | Với Cân bằng, trúng 0,8 | Với Công, trúng 0,4 | Với Công, trúng 0,8 | Với Cân bằng, cả hai dùng +2, trúng 0,6 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Không bạo kích (chỉ còn HP 870) | 38,7% | 30,7% | 40,1% | 35,8% | 38,9% |
| Ngẫu nhiên thuần | 48,9% | 47,6% | 49,9% | 50,6% | 48,9% |
| PRD có trần | 49,9% | 48,9% | 50,8% | 52,1% | 49,5% |
| Tích bạo | 48,5% | 46,2% | 50,3% | 51,3% | 48,5% |
| Ngắm chuẩn | 51,5% | 51,9% | 51,7% | 53,4% | 47,6% |

Đối chứng: Công thắng Cân bằng 49,4% ở trúng 0,6.

| Đấu gương, người trúng 0,65 gặp người trúng 0,55 | Người chính xác hơn thắng |
| --- | ---: |
| Cân bằng | 66,5% |
| Công | 63,5% |
| May mắn · ngẫu nhiên thuần | 63,5% |
| May mắn · PRD có trần | 64,5% |
| May mắn · tích bạo | 64,2% |

| Dồn May mắn tới trần, PRD có trần, trúng 0,6 | Thắng Cân bằng | Thắng Công |
| --- | ---: | ---: |
| May mắn 600, HP 830 | 49,6% | 48,7% |
| May mắn 800, HP 790 | 49,5% | 47,2% |
| May mắn 800, HP 760 | 45,3% | 44,3% |

Nhận xét:

- Hệ số giảm dần và trần May mắn 800 chặn việc dồn chỉ số. Sát thương trung bình không vượt ×1,244, so với ×2,06 ở May mắn 4.000 theo công thức tuyến tính cũ.
- Với PRD có trần, bộ May mắn thắng 48,9–52,1%, sát mức trên của khoảng mục tiêu 48–52% (52,1% khi gặp Công ở trúng 0,8). Bản trước có hệ số ×1,62 cho 50,7–52,5%.
- Ngẫu nhiên thuần khiến 31% trận bộ May mắn cần từ 5 phát trở lên, và trung bình 25 lần trên 1.000 lần rút có chuỗi 8 lần liền không bạo kích. PRD giảm còn 13,9% và 3,5 lần. Tích bạo loại bỏ hẳn nhưng ai cũng đoán được.
- Ở 25%, trần 0,85 gần như không chạm vì `C × n` chỉ vượt 0,85 từ bậc 11. Kết quả trùng PRD Dota, chỉ khác là không có phát chắc chắn (chuỗi dài nhất 12 so với 11). Trần có ý nghĩa khi tỷ lệ cao hơn hoặc khi đổi hằng số.
- Bạo kích không làm giảm vai trò của kỹ năng ngắm: người chính xác hơn thắng 64,5% với PRD có trần, cao hơn đấu gương Công (63,5%). Mức giảm so với 66,5% của Cân bằng đến từ HP 870 làm trận ngắn hơn.
- Ngân sách gợi ý khi đổi HP lấy May mắn: May mắn 400 ↔ 130 HP, 600 ↔ 170 HP, 800 ↔ khoảng 210 HP. Đổi 240 HP lấy May mắn 800 thì quá thiệt (45%).
- Ngắm chuẩn mạnh hơn khoảng 2–4 điểm phần trăm và cho phép hạ đối thủ trong 3 phát trúng thẳng. Mô hình trừu tượng không gắn độ chính xác với khoảng cách tới tâm nên không đo được phần thưởng kỹ năng của bản này. Cần mô phỏng có quỹ đạo trong Godot để chọn `r_crit` và hệ số.
- Trần ×2,0 cắt Tăng sát thương + bạo kích (458 → 440) và Tăng sát thương + Nộ + bạo kích (549 → 440). Bạo kích thường (352) và bạo kích kèm Nộ (422) giữ nguyên.
- Mô hình chưa có quỹ đạo, gió, địa hình hay x3. Số liệu dùng để so phương án, không thay chơi thử.

### Nguồn bạo kích

- [C1] Gunny PC, "Gunny có công thức tính damage crit", 14/12/2010, bản 2.3: https://gunnypc.vnggames.com/tin-tuc/cong-dong/gunny-co-cong-thuc-tinh-damage-crit.html
- [C2] Gunny PC, "Bạo Kích - Xu hướng trong phiên bản mới", 27/10/2010, bản 2.0–2.3: https://gunnypc.vnggames.com/tin-tuc/hang-ngay/bao-kich-xu-huong-trong-phien-ban-moi.html
- [C3] Gunny PC, "Công thức tính Dmg của Bardock", 21/11/2010, bản 2.0: https://gunnypc.vnggames.com/tin-tuc/cong-dong/cong-thuc-tinh-dmg-cua-a-ock.html
- [C4] Blog cộng đồng, "[Gunny mobi] Giới thiệu Ngọc (châu báu) trong phiên bản mới", khoảng 01/2015: https://bloggamesthu.blogspot.com/2015/01/gunny-mobi-gioi-thieu-ngoc-chau-bau.html
- [C5] Gunny PC, "Tính năng Bùa thú cưỡi", không ghi ngày: https://gunnypc.vnggames.com/su-kien/cap-nhat-moi-bac-thay-luyen-thu/tinh-nang-bua-thu-cuoi.html
- [C6] Gunny Origin, "Chi tiết kỹ năng cộng hưởng pháp bảo", 03/07/2024: https://gunnyorigin.vnggames.com/tin-tuc/tin-tuc/chi-tiet-ky-nang-cong-huong-phap-bao.html
- [C7] Gunny PC, "Thuộc tính nguyên tố", ra mắt 08/2019: https://gunnypc.vnggames.com/su-kien/cong-dong-tong-hop-bi-kip-gunny/thuoc-tinh-nguyen-to-28050.html
- [C8] DDTank Origin (Malaysia), trang giới thiệu vũ khí: https://ddtank.vnggames.com/en
- [C9] NoxPlayer, "Gunny Origin: chi tiết thuộc tính vũ khí", 11/04/2022: https://vn.bignox.com/blog/gunny-origin-chi-tiet-thuoc-tinh-vu-khi-va-cach-nhan-vu-khi-free/
- [C10] League of Legends Wiki, "Critical strike": https://wiki.leagueoflegends.com/en-us/Critical_chance
- [C11] Dota 2 Wiki, "Pseudo-random distribution": https://dota2.fandom.com/wiki/Pseudo-random_distribution · Liquipedia, "Random Distribution": https://liquipedia.net/dota2/Random_Number_Generation
- [C12] SkelletonX, "DDTank4.1" (GitHub): https://github.com/SkelletonX/DDTank4.1 · `Source Server/Game.Logic/Phy/Object/SimpleBomb.cs` (`MakeCriticalDamage`, `MakeDamage`), `Source Flash/scripts/game/view/effects/ShootPercentView.as`

## Cân bằng

- Đặt ngân sách điểm theo độ hiếm. Giới hạn từng chỉ số nằm trong `ruleset` để đổi theo phiên bản.
- Mở rộng `tools/sim_stats_balance.py` nhận bộ đồ và chạy lại kiểu bảng [mô phỏng SD-10](sd-10-stats.md#mô-phỏng-cân-bằng) cho các tổ hợp.
- Phòng Công bằng vẫn là mặc định. Chế độ Chỉ số thật ghép theo lực chiến khi chốt G17–G20.

## Thứ tự triển khai

| Bước | Nội dung | Phụ thuộc | Kiểm chứng |
| --- | --- | --- | --- |
| P0 | Chốt E3 trước P1, E4 trước P5, E5–E9 trước bước áp dụng chỉ số tương ứng. | — | [Bảng quyết định](#quyết-định-cần-chốt) cập nhật theo từng bước. |
| P1 | Đã có rig và danh mục năm mẫu mỗi ô mũ, áo, kính, tóc và vũ khí. | Ngoại hình độc lập với SD-06. | Kiểm tra sảnh, phòng, màn Trang bị và trận ở 960×540 và 640×360. |
| P2 | Đã có màn Trang bị local, nháp/lưu/hủy, chênh lệch chỉ số mẫu và hồ sơ `user://`. | P1 | Đã thử tải lại và bản dự phòng trên desktop. Còn kiểm chứng lưu ở bản export web. |
| P3 | Nối bộ đồ vào cấu hình trận. Chỉ số thật dùng `resolve()`, Công bằng bỏ chỉ số. | SD-10 bước 3 | Ca 220/253/191 HP với bộ đồ mẫu. Công bằng cho hai ghế cùng số dù đồ khác nhau. |
| P4 | Xuyên giáp. | P3 | Ca 210 HP, mô phỏng có cột xuyên giáp. |
| P5 | Tài khoản khách có thể liên kết, kho đồ, một bộ đang dùng và cấu hình trận do máy chủ khóa. | SD-06 | Gói khởi đầu chỉ cấp một lần. Hai thiết bị dùng chung kho sau khi liên kết. Gửi lại lệnh lưu, hai thiết bị lưu đồng thời, sở hữu sai, đổi đồ sau khi sẵn sàng và nối lại giữa trận. |
| P6 | Bạo kích [Lớp 1](#lớp-1-bạo-kích-theo-may-mắn) với PRD có trần, cùng cờ `crit_mode = "aim"` cho [Lớp 2](#lớp-2-bạo-kích-nhờ-ngắm-chuẩn-biến-thể-chơi-thử) để so trong vòng chơi thử Chỉ số thật của P6. Mốc chơi thử 2 dùng phòng Công bằng nên không có bạo kích. Lớp 3 làm sau khi có đủ 3 vũ khí. | P4, dữ liệu chơi thử | [Kiểm thử bạo kích](#kiểm-thử-bạo-kích) đạt. Mô phỏng giữ bộ May mắn trong 48–52%. Lớp 2 có mô phỏng quỹ đạo trước chơi thử. |
| P7 | Kinh tế: ví, sổ cái, cửa hàng, cường hóa, hạn dùng, thưởng sau trận. | P5 | Mua đồng thời giữ số dư hợp lệ. Gửi lại lệnh hoặc kết quả trận chỉ phát sinh một giao dịch. Món hết hạn sau lúc chốt giữ hiệu lực đến hết trận. Sổ cái khớp số dư. |

## Tiêu chí nghiệm thu

- Một rig nhân vật hiển thị cùng bộ đồ ở sảnh, phòng, màn Trang bị, trận và kết quả. Vũ khí xoay theo góc ngắm. Kiểm tra ở 960×540 và 640×360.
- Màn Trang bị đổi đồ trên bản nháp, hiện chênh lệch chỉ số đúng theo `resolve()`, lưu và hủy đúng. Hồ sơ local qua được thay đổi phiên bản.
- Cấu hình trận chứa ảnh chụp bộ đồ. Thay áo hoặc mũ cập nhật ngoại hình ở cả hai chế độ. Phòng Công bằng giữ cùng chỉ số giữa hai ghế. Chỉ số thật tính phần cộng của áo và mũ vào công thức SD-10. Thay kính, tóc, mặt hoặc cánh chỉ đổi ngoại hình. `MatchRules` không tham chiếu vật phẩm.
- Xuyên 100 lên DEF 150 cho 210 HP. Bạo kích cùng seed cho cùng kết quả và không đổi chuỗi gió.
- Bản online chọn bộ đồ trong phòng theo ID, lưu trang bị theo ID từng món. Máy chủ chặn sai chủ, sai ô, trùng món và phiên bản cũ. Gửi lại lệnh hợp lệ trả đúng kết quả cũ, nối lại giữ cấu hình trận gốc.

## Thumbnail áo dùng chung (2026-12-08)

`Catalog.icon` chọn hình cho mọi Áo mặc được, nên Túi, Cửa hàng và Xưởng cùng hiện một thumbnail. Phi công cắt từ thân model B (`art/equipment/body/chuan/body_front.png`, bỏ viền cằm); Thuyền trưởng và Trinh sát lấy thân trong atlas chính diện mà nhân vật đang mặc. Món chưa mặc được giữ icon cũ.

**Sửa 2026-12-10: Set hiện cả người.** Set che cả đầu (`ProfileArt.SET_HEADS`), nên icon Set là cả nhân vật đứng nhìn thẳng: thân, mặt, tóc và mũ của Set. Áo không che đầu nên giữ khung thân. `Catalog._set_icon` ghép một ảnh (cao `SET_ICON_HEIGHT` 320 px, cắt sát) từ đúng danh sách lớp `StyleB.front_layers` mà `StyleB.draw_front` vẽ trên màn, nên Set mới tự có icon cả người, không vẽ thêm. Túi, Cửa hàng, Xưởng và khung thông tin món dùng chung icon này. Đợt 2026-12-08 đã gộp Set vào khung thân của Áo; đợt này tách lại. Test `avatar_layers` (`_check_set_icons`). Ảnh đã duyệt: [Túi và Xưởng](../../screenshots/sd-11/thumbnail-ao/01-tui-xuong-960.png) · [Cửa hàng](../../screenshots/sd-11/thumbnail-ao/02-cua-hang-960.png) · [640×360](../../screenshots/sd-11/thumbnail-ao/03-ba-man-640.png).

## Quyết định cần chốt

| Mã | Câu hỏi | Quyết định hoặc đề xuất |
| --- | --- | --- |
| E1 | Danh sách ô cho bản đầu. | **Đã chốt.** Vũ khí, mũ giáp, áo giáp, kính và tóc. Nhẫn, vòng tay và dây chuyền thêm ở P3. Mặt và cánh thuộc phần mở rộng. |
| E2 | Ảnh hưởng của giáp và trang trí. | **Đã chốt.** Áo và mũ là giáp có chỉ số. Kính, tóc, mặt và cánh chỉ đổi ngoại hình. |
| E3 | Quy cách hình, neo và tư thế. | Đã dùng cắt ghép 2D theo mốc chân, đầu, thân và nòng với bốn tư thế. [Danh mục và vùng ảnh](../../equipment/catalog.json) |
| E4 | Backend ngoài trận. | **Chuyển sang [SD-19](sd-19-online-account.md#4-quyết-định) (2026-12-10).** Đã chốt: Godot là FE, backend TypeScript repo riêng + MongoDB. Bảng so sánh cũ ở [Lựa chọn backend](#lựa-chọn-backend). |
| E5 | Vai trò May mắn: bạo kích, xuyên Phòng thủ hay cả hai (G18). | May mắn chỉ cho bạo kích. Xuyên Phòng thủ dùng `penetration` riêng và làm trước. |
| E6 | Cách rút bạo kích: ngẫu nhiên thuần, PRD hay tích bạo tất định. | PRD có trần 0,85, mở ở bậc `round(p / C)`. Nếu chơi thử thấy may rủi khó chịu thì chuyển sang tích bạo. |
| E7 | Trần tích hệ số Tăng sát thương × Nộ × bạo kích. | ×2,0. |
| E8 | Giới hạn May mắn. | Tối đa 800 sau khi cộng đồ, tối đa 2 món có May mắn trong một bộ. Bản đầu chỉ dây chuyền mang May mắn. Giới hạn 2 món áp dụng khi vũ khí ở Lớp 3 cũng có May mắn. Hệ số giảm dần `1,5 + 0,3 × L / (800 + L)`. |
| E9 | Bạo kích nhờ ngắm chuẩn: `r_crit`, hệ số và có đưa vào vòng chơi thử của P6 không. | Có, dưới cờ `crit_mode`. Chọn `r_crit` và hệ số bằng mô phỏng quỹ đạo trong Godot. |

Kháng bạo đã bị loại ngày 2026-12-02.
