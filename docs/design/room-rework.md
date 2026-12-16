# Rework phòng chờ trước trận: Trận đơn và Khiêu chiến

Phân tích ngày 2026-12-09 theo skill `ui-flow`, concept duyệt cùng ngày, Phòng đã viết lại theo phương án B (xem [Đã làm](#đã-làm-2026-12-09)). Tiếp nối [đối chiếu DDTank 4.1](gunny-41-sanh-phong.md).

Ảnh tham chiếu người dùng gửi:

- `tham-chieu/sd-02/04-gunny-phong-cho-tran-don.png`: phòng Trận đơn (đấu đội ghép trận) đang tìm trận.
- `tham-chieu/sd-02/05-gunny-phong-khieu-chien.png`: phòng Khiêu chiến (phòng tự tạo) 4 đấu 4.

Ảnh Phòng cũ (trước rework): `captures/2026-12-08/readme/phong-chon-san-960.png`. Ảnh Phòng mới: `captures/2026-12-09/phong-cho-godot/`.

## Yêu cầu người dùng

- Màn đạo cụ trước khi vào trận, gồm trạng thái đang tìm trận.
- Một nút chính đổi theo vai và trạng thái:
  - **Chủ phòng** thấy **Bắt đầu**. Khi đang tìm trận, nút thành **Hủy**.
  - **Người khác** (khi phòng có hơn 1 người) thấy **Chuẩn bị**.
  - Chủ phòng chỉ bắt đầu được khi mọi người đã chuẩn bị.
- Hai loại phòng: **Trận đơn** (ảnh 1, có ghép trận) và **Khiêu chiến** (ảnh 2, phòng tự tạo, hai đội trong cùng phòng).

## Ngữ cảnh

| | |
| --- | --- |
| Ai dùng | Người chơi PC (chuột, bàn phím) vừa chọn chế độ ở Sảnh, một mình hoặc cùng bạn. |
| Mục đích | Chốt đội hình, vũ khí, đạo cụ mang theo, rồi vào trận nhanh nhất có thể. |
| Hành động chính | Chủ phòng: Bắt đầu, Hủy tìm. Khách: Chuẩn bị, Hủy chuẩn bị. Phụ: chọn đạo cụ, mời, đổi đội, đóng/mở ghế. |
| Hiện tại ở Skyline | Phòng local 2 ghế cùng máy (`ui/hub.gd`): tab Đấu 1v1/Phòng tập, luật chỉ số, chọn sân, vũ khí theo ghế, túi 3 ô mỗi ghế, nút Bắt đầu vàng. Chưa có vai chủ phòng, Chuẩn bị, tìm trận. Trận chỉ có 2 người (`battle/match_rules.gd`), phím đạo cụ trong trận là 1–8 (`battle/arena.gd:296`). Phòng mạng thuộc [SD-06](../plan/sd-06-room-pvp.md). |

## Đọc hai ảnh Gunny

| Vùng | Ảnh 1 · Trận đơn đang tìm | Ảnh 2 · Khiêu chiến |
| --- | --- | --- |
| Ghế | Lưới 2×2: 2 người, 2 ghế đóng "Click chọn mở". Ghế có cấp, VIP, huy hiệu Chủ phòng, dấu đóng "Chuẩn bị" đỏ trên người đã sẵn sàng. | 8 ghế chia 2 cột màu (xanh, hồng) = 2 đội. Ghế mở ghi "Đang chờ", ghế đóng có dấu X. |
| Giữa | Tranh VS lớn, huy hiệu chế độ "Đội", đồng hồ `00`, "Đang tìm, Xin chờ…". | Không có tranh VS, ghế chiếm chỗ. |
| Cột phải | Số phòng, chế độ. **Vật phẩm** 3 ô Z/X/C. **Đạo cụ** lưới cuộn. **Quan chiến** 1 ô. | Như ảnh 1, lưới đạo cụ có giá. Quan chiến 2 ô. |
| Thông tin phòng | Bản đồ ngẫu nhiên, 7 giây (thời gian lượt). | Như ảnh 1. |
| Nút | Mời · Liên server · **Hủy** (nút lớn có nhân vật, đúng chỗ nút Bắt đầu). | Mời · **Đổi đội** · **Chuẩn bị**. |
| Dưới | Chat, thanh công cụ (cửa hàng, túi…). | Như ảnh 1. |

**Đáng học:** một ô nút chính duy nhất đổi nhãn theo trạng thái; dấu "Chuẩn bị" nằm trên chính ghế người chơi; Trận đơn chỉ hiện thông tin sân và luật, không cho chọn sân; ghế ba trạng thái (có người, đang chờ, đóng); Khiêu chiến dùng màu cột cho đội.

**Không nên chép:** đồng hồ chỉ hiện giây (mất phút khi chờ lâu); nút Bắt đầu xám không ghi lý do ([mã DDTank](gunny-41-sanh-phong.md#phòng-chờ-và-tìm-trận)); nút Hủy chỉ khác nút Bắt đầu ở chữ và hình, không có trạng thái "đang tìm" nhìn thấy từ xa; khách chưa được rời trong 20 giây đầu; ghế đóng chiếm nửa màn hình mà không chứa thông tin.

## Phân tích concept theo mẫu

Theo [mẫu phân tích ảnh concept](../workflow/ui-concept-analysis.md). Mục 1 và 2 (giao diện gồm gì, chức năng) ở bảng [Đọc hai ảnh Gunny](#đọc-hai-ảnh-gunny) và [máy trạng thái](#máy-trạng-thái-của-nút-chính).

### Khớp với thiết kế hiện tại

So với Phòng trước rework (`ui/hub.gd` bản 2026-12-08) và sau rework.

| Chức năng trong concept | Trước rework | Sau rework | Lệch còn lại |
| --- | --- | --- | --- |
| Nút chính đổi theo vai: Bắt đầu, Chuẩn bị, Hủy | Bắt đầu luôn bấm được | Có (`ui/room_state.gd`, `_refresh_main`) | Khách bấm Chuẩn bị bằng nút "P2 · Chuẩn bị" ở chân (chơi chung máy) |
| Tìm trận có đồng hồ, Hủy | Không có | Có, tìm giả 2–4 giây | **Thiếu** ghép thật: chờ [SD-06](../plan/sd-06-room-pvp.md) |
| Dấu Chuẩn bị trên ghế | Không có | Có, đóng xuống 1,3→1 | — |
| Ghế mở, ghế đóng, huy hiệu Chủ phòng | Chỉ P1, P2 | Có | — |
| 4 đấu 4 (ảnh 2) | 1v1 | Ghế 2v2, trận vẫn 1v1 | **Thiếu** luật trận hơn 2 người (`battle/match_rules.gd`) |
| Mời, Liên server, chat, quan chiến | Không có | Không có | **Không làm** tới SD-06; không đặt nút giả |
| Đổi đội | Không có | Bấm ghế trống hoặc nút "Đổi đội" trên thẻ P2 | — |
| Vật phẩm 3 ô, lưới đạo cụ có giá | Dải dưới, chọn P1/P2 | Cột Túi: 3 ô mang theo, 3 món 50 vàng | Gunny có lưới cuộn nhiều món; Skyline mới có 3 món mua được |
| Bản đồ ngẫu nhiên ở Trận đơn | Chọn sân mọi chế độ | Trận đơn ẩn chọn sân | — |
| Thời gian lượt hiển thị | Không | "Thời gian lượt: 20 giây" | — |
| Tranh VS lớn | Thẻ VS toàn màn trước trận | Panel VS trong cột giữa khi tìm và đếm | **Thiếu** tranh VS vẽ tay, xem [brief UI kit](ui-kit-brief.md) |
| Khung gỗ chạm, nút có hình | Theme navy phẳng | Theme gỗ vẽ bằng code, viền đậm, nút có gờ | **Khác** cách dựng, chờ [UI kit](ui-kit-brief.md) |

### Đồ họa concept làm bằng cách nào

| Lớp | Trong ảnh Gunny | Skyline |
| --- | --- | --- |
| Khung cửa sổ, ô, nút | Ảnh 9 mảnh vẽ tay: vân gỗ, cạnh vát, góc trang trí. Nút lớn ghép hình nhân vật. | `StyleBoxFlat` trong [`ui/room_kit.gd`](../../ui/room_kit.gd), từ 2026-12-10 mượn khung ván và mái hiên của [`ui/wood_kit.gd`](../../ui/wood_kit.gd) ([concept cửa hàng](../plan/sd-16-shop.md#giao-diện-theo-concept-2026-12-10)); thay bằng ảnh khi [UI kit](ui-kit-brief.md) duyệt |
| Nhân vật trong ghế | Sprite ghép lớp, hoạt họa lặp | Rig `equipment/avatar_rig.gd`, đã có hoạt họa thở |
| Tranh VS, huy hiệu chế độ | Tranh minh họa riêng | Chữ VS Noto Serif viền; tranh VS nằm trong brief UI kit |
| Icon đạo cụ | Tranh nhỏ có viền | `art/items/illustrated/` (đã có) |
| Chữ | Font không chân, viền nâu dày, đổ bóng | Baloo 2 ExtraBold, viền nâu ở tiêu đề và nút màu |

### Màu sắc và phong cách

Lấy mẫu bằng `PIL.Image.quantize` (12 màu, ảnh thu nhỏ 240 px):

| Ảnh | Màu chính (tỉ lệ) |
| --- | --- |
| Trận đơn | `#4d4430` 14%, `#b67644` 11%, `#312015` 10%, `#daa158` 10%, `#633d20` 9%, `#90532d` 9%, `#ebd790` 6% |
| Khiêu chiến | `#ba844c` 15%, `#9b5e34` 13%, `#4c462f` 10%, `#f9eacb` 10%, `#7d4227` 9%, `#3b2a1a` 9% |

- Phong cách: casual cartoon, chất liệu gỗ nâu ấm và giấy kem, nổi khối, viền tối dày, mật độ cao. Cùng họ với theme Túi (`BAG_WOOD #6e4120`, `BAG_PARCH #f3e2bd`, `BAG_TITLE_BAR #3f2311`), nên **không phải khác phong cách**.
- Khác ở cách dựng: Gunny dùng ảnh vẽ tay cho khung, Skyline vẽ bằng code. Chi tiết ở [khung giao diện so với tranh vẽ](ui-style-gap.md).
- Màu mới Phòng dùng: hai màu đội `#2f8a86` (Xanh), `#d9702a` (Cam); nút xanh `#3d9e52`, nút đỏ `#dc4f36`. Khai báo ở `Kit.TEAMS`, `Kit.TONES`.

### Prompt chuẩn

Prompt đã dùng để viết lại Phòng (phương án B). Dùng lại khi sửa tiếp hoặc giao agent khác.

```markdown
# Sửa Phòng chờ theo concept A (duyệt 2026-12-09)

## Mục tiêu
Phòng trước trận có vai Chủ phòng, Chuẩn bị, tìm trận và đếm ngược như hai ảnh Gunny, theme gỗ
cùng Túi. Một nút chính đổi theo vai và trạng thái, luôn có nhãn lý do khi khóa.

## Đọc trước
- AGENTS.md, docs/workflow/ui-refactor.md
- docs/design/room-rework.md (máy trạng thái, quyết định, phân tích concept)
- Ảnh concept: captures/2026-12-09/phong-cho-concept/{don-1..don-5,kc-1..kc-3}-960.png, nguồn src/room.html
- Code: ui/hub.gd, ui/room_state.gd, ui/room_kit.gd, battle/arena.gd (_return_to_hub)

## Phạm vi
- Làm: ba tab Trận đơn / Khiêu chiến / Phòng tập; ba cột Ghế · Thông tin hoặc Chọn sân · Túi;
  ghế mở/đóng/có người, huy hiệu Chủ phòng, dấu Đã chuẩn bị; panel VS khi tìm và đếm; khóa túi khách
  khi chuẩn bị; đổi đội; nhãn lý do dưới nút chính.
- Không làm: Mời, chat, quan chiến, ghép mạng (SD-06); trận 2v2 (luật 1v1); khung ảnh 9 mảnh (chờ UI kit).

## Trạng thái và hành vi
Bảng "Máy trạng thái của nút chính" trong room-rework.md. Thêm: Esc hủy tìm; Enter bấm nút chính khi
không có gì đang focus; đổi sân hoặc luật thì khách về chưa chuẩn bị và hiện thông báo trên cột ghế.

## Bố cục (960×540)
Cửa sổ 928×512 tại (16,14). Cột Ghế 346, cột giữa 316, cột Túi 222, cao 348 từ y=60.
Nút chính 290×56 góc phải dưới, nhãn phụ ngay dưới. Chữ ≥ 12 px.

## Phong cách
- Màu BAG_* của ui/equipment.gd; đội Xanh #2f8a86, Cam #d9702a.
- Khung, nút: ui/room_kit.gd (viền tối 2–3 px, gờ dưới nút 3–4 px, nút vàng có bóng sáng).
- Chữ: Baloo 2 ExtraBold; tiêu đề Noto Serif có viền.
- Chuyển động: nút co 0,96 khi bấm (80/120 ms); dấu Chuẩn bị 1,3→1 (200 ms); VS trượt 28 px
  (240 ms); đồng hồ nhảy 1,08 mỗi giây (150 ms); số đếm 1,5→1 (250 ms); khách đổi ghế trượt lên 10 px.

## Kiểm tra
- tests/room_state.gd (vai, chuẩn bị, đội trống, tìm, hủy, đếm)
- godot --headless --path . --script res://tests/ui_smoke.gd
- tools/capture-script.sh res://tools/captures/sd02_phong_cho.gd, so từng ảnh với concept.

## Dọn bản cũ và tài liệu
Xóa dải Túi chiến đấu P1/P2, thẻ VS toàn màn, tools/captures/phong_phuong_an_a.gd. Cập nhật bảng Màn
hiện hành, room-rework.md, STATUS, MEMORY.

## Dừng
Không commit. Báo tệp đã đổi, ảnh chụp, chỗ lệch so với concept.
```

## Tham khảo ngoài Gunny

| Nguồn | Pattern | Vì sao hiệu quả | Áp cho Skyline |
| --- | --- | --- | --- |
| [GOG Galaxy · demo quản lý lobby](https://docs.gog.com/demo-lobby-mgmnt-main-menu-implementation) | Mỗi thành viên có cờ Sẵn sàng. Nút Start của chủ phòng chỉ bật khi đủ người sẵn sàng; bấm Start đổi trạng thái lobby, máy khách thấy thay đổi rồi tải trận. | Một nguồn sự thật cho "được bắt đầu chưa", không lệch giữa các máy. | Trạng thái phòng là dữ liệu riêng, UI chỉ hiển thị. Bản local dùng cùng mô hình để SD-06 thay nguồn dữ liệu. |
| [Unity Lobby sample · ReadyCheck](https://plastichub.unity.cn/unity-tech-cn/com-unity-services-samples-game-lobby/raw/commit/7613f693-4407-4d29-b00b-e91da4f41a96...Assets/Scripts/Lobby/ReadyCheck.cs) | Khi mọi người sẵn sàng, chủ phòng chạy đếm ngược đồng bộ trước khi vào. | Cho người vừa bấm nhầm cơ hội hủy, mọi máy vào cùng lúc. | Đếm ngược 3 giây sau khi tìm thấy trận hoặc chủ phòng bấm Bắt đầu ở Khiêu chiến; ai Hủy chuẩn bị thì dừng. |
| [Mirage · Ready check](https://miragenet.github.io/Mirage/docs/components/ready-check) | Cờ sẵn sàng đồng bộ tới mọi máy, UI cập nhật theo sự kiện đổi cờ. | UI không tự suy trạng thái. | Ghế nghe tín hiệu `ready_changed`, không tự đổi cờ. |
| [Battlefield 6 · Custom lobbies](https://www.ea.com/games/battlefield/battlefield-6/news/custom-lobbies-and-spectator-mode-guide) · [League of Legends · Custom game](https://wiki.leagueoflegends.com/en-us/Custom_Game) | Chủ phòng xếp người vào đội; người chơi tự đổi sang ghế trống của đội kia. | Đổi đội là thao tác trên ghế, không cần hộp thoại. | Khiêu chiến: bấm ghế trống bên kia để đổi đội; nút Đổi đội là lối tắt bàn phím. |
| [Đề xuất hủy hàng chờ (GitHub)](https://www.github.com/BAA-Studios/MOOgiwara/issues/72) (đã dùng ở [đối chiếu trước](gunny-41-sanh-phong.md#tham-khảo-ngoài-gunny)) | Nút Hủy nằm trong chính nút đang tìm. | Hủy ở đúng chỗ người chơi vừa bấm. | Nút chính khi tìm: "Hủy · 00:42". |

Không tìm được tài liệu chính thức về màn chờ của Brawl Stars hay Fall Guys. Phần còn lại dựa vào skill `ui-ux-pro-max` và `design:design-critique`.

## Máy trạng thái của nút chính

Chung cho hai loại phòng. Nhãn nhỏ dưới nút luôn ghi lý do khi nút bị khóa.

| Vai | Trạng thái phòng | Nút chính | Nhãn phụ | Phím |
| --- | --- | --- | --- | --- |
| Chủ phòng | Chờ, còn khách chưa chuẩn bị | **Bắt đầu** (mờ, không bấm) | "Chờ Bạn A chuẩn bị · 1/2" | — |
| Chủ phòng | Mọi khách đã chuẩn bị (hoặc phòng 1 người) | **Bắt đầu** (vàng) | Trận đơn: "Ghép 1v1 · Bản đồ ngẫu nhiên". Khiêu chiến: tên sân | Enter |
| Chủ phòng | Đang tìm (chỉ Trận đơn) | **Hủy · 00:42** (đỏ) | "Đang tìm đối thủ…" | Esc |
| Khách | Chưa chuẩn bị | **Chuẩn bị** (xanh) | "Chủ phòng chờ bạn" | Enter |
| Khách | Đã chuẩn bị | **Hủy chuẩn bị** (viền) | "Đã khóa vũ khí, đạo cụ" | Esc |
| Khách | Đang tìm | **Đang tìm · 00:42** (khóa) | "Chủ phòng có thể hủy" + nút nhỏ Rời phòng | — |
| Mọi người | Tìm thấy / chủ phòng bắt đầu Khiêu chiến | **Vào trận 3…2…1** | Khách Hủy chuẩn bị thì dừng (chỉ Khiêu chiến) | — |

Quy tắc kèm:

- Đã chuẩn bị thì khóa vũ khí và đạo cụ của người đó, để cấu hình chủ phòng thấy là cấu hình vào trận. Muốn đổi thì Hủy chuẩn bị.
- Chủ phòng đổi sân, luật chỉ số hay chế độ thì mọi khách tự về chưa chuẩn bị, kèm thông báo trên ghế.
- Khiêu chiến: chủ phòng bắt đầu được ngay khi mọi người trong phòng đã chuẩn bị, ghế trống không chặn. Một đội không có ai thì chặn, nhãn phụ ghi "Đội Cam chưa có người" (quyết định 2026-12-09).
- Đang tìm: khóa chọn sân, luật, đổi đội, đóng/mở ghế; vẫn cho xem và đổi đạo cụ của mình (chủ phòng) để có việc trong lúc chờ.
- Đồng hồ dạng `mm:ss`, số cố định độ rộng.

## Khoảng cách

| Hiện tại | Gunny / tham khảo | Khoảng cách | Mức |
| --- | --- | --- | --- |
| Không có vai Chủ phòng, Chuẩn bị. Bắt đầu luôn bấm được. | Bắt đầu/Chuẩn bị/Hủy đổi theo vai và trạng thái. | Thiếu toàn bộ luồng người dùng yêu cầu. Cần cho SD-06. | Cao |
| Không có trạng thái tìm trận. | Panel VS + đồng hồ + Hủy ở ô nút chính. | Thiếu phản hồi khi chờ và đường thoát. | Cao |
| Một loại phòng (Đấu 1v1) + Phòng tập. | Trận đơn (ghép, sân ngẫu nhiên) và Khiêu chiến (hai đội, chủ chọn sân). | Chưa tách luật chọn sân theo loại phòng. | Cao |
| Túi chiến đấu ở dải dưới, chọn P1/P2 rồi bấm món; chữ trạng thái 11 px. | Cột phải: 3 ô mang theo có phím, lưới đạo cụ có giá. | Online mỗi người chỉ sửa túi mình, bộ chọn P1/P2 thừa. Chữ 11 px dưới mức tối thiểu 12 px. | Vừa |
| Phòng dùng theme navy. Túi, Cửa hàng, Xưởng, Cài đặt đã sang gỗ nâu + giấy kem (D8, D10). | Gunny cũng một chất liệu gỗ cho mọi khung. | Màn cuối trước trận lạc tông so với các trang vừa mở. | Vừa |
| Ghế chỉ có P1/P2, không có ghế mở/đóng. | Ghế: có người · Đang chờ · Đóng; Chủ phòng có huy hiệu. | Chưa biểu diễn được phòng 2v2 hay ghế trống. | Vừa (Thấp khi chỉ 1v1) |
| Màu P1 xanh ngọc, P2 cam, có nhãn chữ. | Màu cột đội + chữ. | Đã ổn. Giữ nhãn chữ "Đội Xanh/Đội Cam" để không dựa riêng vào màu. | — |
| Chọn sân có ảnh xem trước và mẹo. | Trận đơn chỉ ghi "Bản đồ ngẫu nhiên". | Skyline hơn ở Khiêu chiến. Trận đơn nên thành ô thông tin, ảnh xem trước dùng làm panel trạng thái khi tìm. | — |
| Không có Mời, chat, quan chiến. | Có. | Phụ thuộc mạng. Để chỗ trống trong bố cục, không làm giả. | Thấp |

A11y: chữ phụ 11–12 px ở 640×360 là điểm yếu cũ. Nút mờ "Bắt đầu" phải có nhãn phụ ghi lý do, không chỉ đổi màu. Mọi nút có `accessibility_name`; thứ tự Tab: ghế → túi → nút chính. Giữ viền focus cam của theme Túi.

## Bố cục đề xuất (960×540, theme gỗ)

```
┌ ‹ Sảnh   Trận đơn · Phòng 7029            [Trận đơn][Khiêu chiến][Phòng tập] ┐
│ ┌ Ghế ─────────────────┐ ┌ Sân / trạng thái ─────────┐ ┌ Túi của tôi ───────┐ │
│ │ [👑 Bạn  Lv12  ✔]    │ │  Trận đơn: Bản đồ ngẫu     │ │ [1][2][3] mang theo │ │
│ │ [Bạn A  Lv9  CHUẨN BỊ]│ │  nhiên · lượt 20 giây      │ │ Đạo cụ · 50 vàng    │ │
│ │ [+ Đang chờ][✕ Đóng] │ │  Khi tìm: VS + 00:42       │ │ [Băng][Bay][H.nhân] │ │
│ │ Vũ khí: Sấm Sét ▾     │ │  Khiêu chiến: ảnh sân + 3  │ │ Ví 300 · Tổng 100   │ │
│ └──────────────────────┘ │  nút chọn sân              │ └─────────────────────┘ │
│                          └────────────────────────────┘                         │
│ [Mời] [Đổi đội]   Chỉ số thật | Công bằng       [   BẮT ĐẦU / CHUẨN BỊ / HỦY  ] │
│                                                  Chờ Bạn A chuẩn bị · 1/2       │
└─────────────────────────────────────────────────────────────────────────────────┘
```

Khiêu chiến đổi cột Ghế thành hai cột Đội Xanh / Đội Cam (mỗi đội 2 ghế khi luật hỗ trợ 2v2, hiện 1).

## Phương án

| Phương án | Người chơi thấy gì | Công sức | Rủi ro |
| --- | --- | --- | --- |
| **A · Concept trước (đã chọn)** | Chưa đổi game. Bộ ảnh concept 960×540 theo theme gỗ cho các trạng thái ở bảng máy trạng thái, cả Trận đơn và Khiêu chiến, ảnh nháp trong `captures/`. Duyệt bố cục rồi mới code. | ~1 phiên. | Thấp. Có thể chỉnh khi làm mạng. |
| **B · A + phòng local có trạng thái** | Sau khi duyệt A: Phòng đổi sang theme gỗ và bố cục ba cột. Thêm mô hình phòng tách khỏi UI (vai, ghế, cờ chuẩn bị, trạng thái tìm) có test. Bản local: ghế P2 có nút Chuẩn bị riêng (chơi chung máy); Trận đơn giả lập tìm 2–4 giây rồi ghép bot/P2 để chạy thử nút Hủy và đồng hồ. Xóa dải Túi chiến đấu P1/P2 cũ, cập nhật UI smoke, tài liệu, bảng Màn hiện hành. | 2–3 phiên. | Vừa. Đụng `ui/hub.gd` lớn; cần chốt có giữ chọn sân ở Trận đơn bản local không. |
| **C · Chỉ máy trạng thái, giữ giao diện** | Nút Bắt đầu hiện tại đổi nhãn Chuẩn bị/Hủy và nhãn lý do; bố cục, theme giữ nguyên. | ~1 phiên. | Thấp, nhưng phải làm lại khi rework theme, trái quy tắc không sửa tính năng mới lên giao diện cũ. |

**Khuyến nghị:** A rồi B. Màn này sẽ thay giao diện cũ nên theo [quy trình thay giao diện](../workflow/ui-refactor.md), concept nên được duyệt trước khi viết lại `ui/hub.gd`. C không nên làm.

## Quyết định 2026-12-09

Người dùng chọn **A** (concept trước) và chốt:

| Câu hỏi | Quyết định |
| --- | --- |
| Chọn sân ở Trận đơn | Ẩn. Ô thông tin ghi "Bản đồ ngẫu nhiên", sân hiện khi ghép xong. |
| Khóa khi Chuẩn bị | Có. Vũ khí và đạo cụ khóa tới khi Hủy chuẩn bị. |
| Tìm thấy trận | Đếm ngược 3 giây rồi vào trận, không hủy được nữa. |
| Khiêu chiến | Mặc định 2v2 (2 ghế mỗi đội). Chủ phòng bắt đầu bất kỳ lúc nào mọi người trong phòng đã chuẩn bị, ghế trống không chặn. |

Đội trống thì chặn Bắt đầu. Concept đã duyệt 2026-12-09. Còn mở: trận 2v2 cần luật hỗ trợ hơn 2 người (`battle/match_rules.gd` hiện 1v1).

## Concept phương án A (2026-12-09)

Ảnh nháp ở `captures/2026-12-09/phong-cho-concept/` (không commit), tờ tổng `sheet.png`, mỗi trạng thái có bản 960×540 và 640×360. Dựng bằng HTML theo màu `BAG_*` của [`ui/equipment.gd`](../../ui/equipment.gd), font Baloo 2 và Noto Serif, chibi cắt từ ảnh Phòng hiện tại, icon từ `art/items/illustrated/`; chụp bằng Chrome headless vì máy chưa có Xvfb. Nguồn ở `src/room.html`, đổi trạng thái bằng `#tên`.

| Ảnh | Vai | Trạng thái | Nút chính · nhãn phụ |
| --- | --- | --- | --- |
| `don-1` | Chủ phòng | Một mình, ghế 2 mở "Mời bạn vào", ghế khác đóng | Bắt đầu (vàng) · "Ghép 1v1 · Bản đồ ngẫu nhiên" |
| `don-2` | Chủ phòng | Bạn A chưa chuẩn bị | Bắt đầu (mờ) · "Chờ Bạn A chuẩn bị · 1/2" |
| `don-3` | Khách | Đã chuẩn bị, túi khóa | Hủy chuẩn bị · "Chờ chủ phòng bắt đầu" |
| `don-4` | Chủ phòng | Đang tìm, cột giữa thành VS + `00:42` | Hủy 00:42 (đỏ) · "vẫn đổi được túi" |
| `don-4k` | Khách | Đang tìm | Đang tìm 00:42 (khóa) · nút Rời phòng |
| `don-5` | Mọi người | Tìm thấy, đếm 3 giây, sân hiện tên | Vào trận 3 (xanh) · "không hủy được nữa" |
| `kc-1` | Chủ phòng | 2v2, 3/4 ghế, mọi người chuẩn bị | Bắt đầu (vàng) · "Mọi người đã chuẩn bị · 3/4 ghế" |
| `kc-2` | Khách | Chưa chuẩn bị, chọn sân khóa với khách | Chuẩn bị (xanh) · Đổi đội, Rời phòng |
| `kc-3` | Chủ phòng | Vừa đổi sân, Bạn A về chưa chuẩn bị | Bắt đầu (mờ) · "Chờ Bạn A chuẩn bị · 2/3" |

Cần lưu ý khi duyệt:

- Biểu tượng ✉ ⇄ ⎋ ♛ là ký tự tạm, bản Godot cần icon vẽ cùng bộ.
- Ở 640×360 chữ phụ chỉ còn khoảng 8 px, như mọi màn theme Túi hiện tại. Nếu cần đọc ở 640, phải tăng cỡ chữ phụ cho cả bộ theme.
- Chibi trong concept là ảnh cắt, bản Godot dùng `avatar_rig.gd` như Phòng hiện tại.

## Đã làm (2026-12-09)

Người dùng chọn phương án 3 của [khung giao diện so với tranh vẽ](ui-style-gap.md#phương-án): làm Phòng ngay bằng code, song song viết [brief UI kit](ui-kit-brief.md).

- [`ui/room_state.gd`](../../ui/room_state.gd): mô hình phòng tách khỏi giao diện (vai, ghế, cờ chuẩn bị, tìm, đếm ngược). Test ở [`tests/room_state.gd`](../../tests/room_state.gd).
- [`ui/room_kit.gd`](../../ui/room_kit.gd): khung, nút có gờ, chữ viền và chuyển động vẽ bằng code (phương án 1). Khi UI kit duyệt, thay `box` và `set_tone` bằng ảnh.
- [`ui/hub.gd`](../../ui/hub.gd): viết lại toàn bộ. Bỏ dải Túi chiến đấu, thẻ VS toàn màn, theme navy.
- [`battle/arena.gd`](../../battle/arena.gd): nhớ tab (`room_mode`) và sân của phòng (`room_map`) để về đúng chỗ; Trận đơn chơi sân ngẫu nhiên nhưng về phòng vẫn giữ sân đã chọn.
- Ảnh chụp: `tools/captures/sd02_phong_cho.gd` → `captures/2026-12-09/phong-cho-godot/`.

Bản local (chơi chung máy):

- P1 luôn là chủ phòng. Trận đơn: P2 là đối thủ do lượt tìm giả 2–4 giây trả về, không ngồi trong phòng; ghế bạn bè ghi "Mời bạn vào · Cần đấu mạng".
- Khiêu chiến: P2 là khách ngồi Đội Cam, bấm "Chuẩn bị" ở góc trên phải thẻ ghế của P2 (từ 2026-12-15; trước đó ở chân cửa sổ). Ghế trống bấm để P2 ngồi; nút "Đóng" trên ghế trống để chủ phòng đóng.
- Phòng tập: một ghế, thẻ "Tập với bia", không có đạo cụ mua.

Lệch so với concept: chưa có icon Mời, Đổi đội, Rời phòng, Chủ phòng (dùng chữ); khung chưa có vân gỗ; chữ phụ ở 640×360 vẫn nhỏ như các màn theme Túi.

## Thẻ ghế gọn và vũ khí trong Túi (2026-12-10)

*Cỡ thẻ và ô vũ khí 44×44 ở mục này đã thay bởi [bố cục theo concept A ngày 2026-12-15](#bố-cục-ghế-theo-concept-a-và-thanh-thao-tác-nhanh-sd-02-pha-5-2026-12-15). Phần vũ khí đổi ở Túi vẫn giữ.*

- **Một thẻ ghế cho cả Trận đơn, Khiêu chiến và Phòng tập**: lưới 2×2, 158×150 (Khiêu chiến 158×134, vì có hàng chip đội phía trên). Avatar ở nửa trái (đã thu 75% bằng `FigureStage.FIT_SHARE`), ô vũ khí 44×44 chỉ có icon ở bên phải avatar, tên người chơi và dòng "Lv · HP" ở đáy. Dòng chữ tên vũ khí đã bỏ; tag "Chủ phòng" và "Đã chuẩn bị" thu thành "Chủ" và "Sẵn" (tooltip giữ chữ đầy đủ). Thẻ lớn 160×302 cũ đã xóa.
- **Đổi vũ khí chỉ ở khung Túi** (đã thay bởi [vũ khí lấy từ Túi](#vũ-khí-lấy-từ-túi-2026-12-14)): dropdown tên vũ khí đã thay bằng hàng ô icon (`ui/weapon_slots.gd`, đã xóa), ô đang chọn viền cam và mang viền hạng +4/+8/+12. Ô vũ khí trên thẻ ghế chỉ để xem, tooltip ghi "đổi trong Túi".
- **Nguồn đối chiếu**: Gunny 4.1 `room/view/RoomPlayerItem.as` (ghế có nhân vật cầm súng, cấp, tên, biểu tượng chủ phòng và sẵn sàng). Gunny Mobile không tìm được nguồn.

## Vũ khí lấy từ Túi (2026-12-14)

Người dùng chốt phương án A qua `ui-flow`: vũ khí vào trận là vũ khí đang trang bị trong Túi (màn `ui/equipment.gd`), Phòng chờ không chọn vũ khí. Đối chiếu Gunny 4.1 `room/view/RoomPlayerItem.as`: ghế hiện nhân vật cầm sẵn súng đang trang bị, súng đổi ở Túi.

- **P1** đọc `Profile.loadout` mỗi lần mở Phòng, kể cả khi về từ trận. Vũ khí ẩn khỏi demo vẫn quy về Sấm Sét (`Catalog.demo_loadout`). Không đeo vũ khí thì loadout để trống.
- **P2** không có Túi, dùng Sấm Sét (`Catalog.DEMO_DEFAULT_WEAPON`). Tooltip ô vũ khí ghi "vũ khí mặc định của P2".
- **Công bằng** dùng chính vũ khí trong Túi với chỉ số chuẩn, không còn cho chọn vũ khí chưa sở hữu.
- **Chưa trang bị vũ khí**: nút Bắt đầu (hoặc Vào phòng tập) khóa ở mọi chế độ, nhãn dưới nút ghi "Chưa trang bị vũ khí · trang bị trong Túi", dòng gợi ý cạnh nút và tooltip ghi đủ bước "Về ‹ Sảnh, mở Túi, chọn vũ khí rồi bấm Trang bị" để không nhầm với túi đạo cụ của Phòng (SD-02 1.3). Ô vũ khí trên thẻ ghế P1 viền cam, có dấu "!". Bấm Enter khi khóa chỉ hiện thông báo.
- **Túi**: chuột phải vào ô đang đeo (mũ, tóc, áo, kính, Set, vũ khí) để tháo và lưu ngay, như nút Tháo (`unequip_slot`). Tooltip ô đeo thêm "chuột phải để tháo".
- Khung Túi của Phòng bỏ hàng "Vũ khí · bấm để đổi"; phần "Mang vào trận" và Đạo cụ dời lên.
- **Ô mang vào trận** (SD-02 1.3): tiêu đề đếm "Mang vào trận · n/3 món". Ô trống có dấu "+", ô đã chọn hiện icon, tooltip và tên đọc ghi vị trí "Ô 2/3 túi P1". Túi đầy thì tiêu đề thành "3/3 · đầy" màu cam, ba nút đạo cụ mờ đi, dòng trạng thái cam "Túi P1 đã đầy · bấm ô đang mang để bỏ bớt"; bấm món thứ tư không đổi túi, chỉ nảy tiêu đề và dòng trạng thái. Túi P2 đã chuẩn bị có lớp khóa "P2 đã chuẩn bị · Hủy chuẩn bị để đổi". Kiểm ở `tests/room_bag.gd`. Đã xóa `ui/weapon_slots.gd`, `_choose_weapon`, `_refresh_weapon_display` và phần giữ vũ khí Công bằng trong `battle/arena.gd`.
- **Thiếu vàng và hủy** (SD-02 1.5): vàng chỉ trừ khi trận tải, đúng một lần. Ví không đủ tiền cho túi của chế độ đang chọn thì nút Bắt đầu khóa, nhãn dưới nút ghi "Thiếu vàng · cần X, ví có Y", dòng gợi ý ghi "Bấm ô trong túi để bỏ bớt món, mỗi món 50 vàng" và dòng ví chuyển cam. Chọn món vẫn tự do; nhãn cập nhật ngay khi thêm hoặc bỏ món. Nếu ví hụt sau khi đã bấm Bắt đầu, trận không tải: phòng về chờ, giữ nguyên ghế và cờ chuẩn bị, hiện "Không đủ vàng · ví giữ nguyên". Hủy tìm (Esc hoặc nút Hủy) và P2 hủy chuẩn bị giữa đếm ngược không trừ vàng. Trận đơn đã tìm thấy thì không hủy được. Bấm Enter khi Bắt đầu đang khóa hiện lý do thành thông báo. Test: `tests/room_wallet.gd`.
- Kiểm thử trong `tests/ui_smoke.gd`: Phòng không có hàng chọn vũ khí và P1 lấy vũ khí của Túi; P2 dùng Sấm Sét; chuột phải tháo vũ khí và mũ; Phòng khóa Bắt đầu khi không có vũ khí.

## Nền là tranh Sảnh làm mờ (2026-12-11)

Phân tích theo `ui-flow`: khung gỗ che khoảng 95% màn, nền chỉ lộ viền khoảng 15 px (tỉ lệ khung cố định 16:9). Tranh boong khí cầu `lobby_deck.webp` thuộc sảnh cũ, lệch mạch với Sảnh đảo nổi. Người dùng chọn phương án A trong ba hướng (A dùng lại tranh Sảnh, B vẽ tranh trong Sân Đấu, C vẽ mới và mở khung Phòng).

- `ui/hub.gd` vẽ `art/lobby_map.webp` phóng 2,2 lần vào công trình người chơi vừa bấm: Trận đơn và Khiêu chiến lấy Sân Đấu, Phòng tập lấy Phòng Tập (tâm `layer_rect` trong `ui/lobby_map.json`). Ảnh làm mờ một lần bằng thu nhỏ 10 lần rồi phóng lại (`_blurred_map`), giữ lớp phủ nâu 45%. Đổi tab vẽ lại nền.
- `lobby_deck.webp` chuyển vào `art/archive/sanh-cu/`.
- Không vẽ tài sản mới nên không qua hai cổng duyệt. Nếu sau này muốn Phòng có không khí đấu trường, làm phương án C.
- Ảnh trước và sau: `captures/2026-12-11/phong-cho-nen/hien-tai/`, `moi/` (kịch bản `tools/captures/sd02_phong_cho.gd`).

## Bằng chứng SD-02 pha 1 (2026-12-14)

`tests/room_state.gd`, `tests/room_purchases.gd`, `tests/room_bag.gd`, `tests/room_wallet.gd`, `tests/room_config.gd` và `tests/ui_smoke.gd` đạt. Ảnh chụp bằng `tools/captures/sd02_phong_cho.gd` ở 960×540 và 640×360, lưu ở `screenshots/sd-02/pha-1-nghiem-thu/`.

| Trạng thái | 960 | 640 |
| --- | --- | --- |
| Chờ P2 · 1/2 sẵn sàng | [04](../../screenshots/sd-02/pha-1-nghiem-thu/04-kc-cho-p2-960.png) | [04](../../screenshots/sd-02/pha-1-nghiem-thu/04-kc-cho-p2-640.png) |
| Sẵn sàng · 2/2 | [05](../../screenshots/sd-02/pha-1-nghiem-thu/05-kc-san-sang-960.png) | [05](../../screenshots/sd-02/pha-1-nghiem-thu/05-kc-san-sang-640.png) |
| Túi P2 khóa | [06](../../screenshots/sd-02/pha-1-nghiem-thu/06-kc-tui-p2-khoa-960.png) | [06](../../screenshots/sd-02/pha-1-nghiem-thu/06-kc-tui-p2-khoa-640.png) |
| Cấu hình có dự chi (1 món mỗi bên, trừ 100) | [12](../../screenshots/sd-02/pha-1-nghiem-thu/12-kc-cau-hinh-du-chi-960.png) | [12](../../screenshots/sd-02/pha-1-nghiem-thu/12-kc-cau-hinh-du-chi-640.png) |
| Khóa: Đội Cam chưa có người | [07](../../screenshots/sd-02/pha-1-nghiem-thu/07-kc-doi-trong-960.png) | [07](../../screenshots/sd-02/pha-1-nghiem-thu/07-kc-doi-trong-640.png) |
| Khóa: chưa trang bị vũ khí | [10](../../screenshots/sd-02/pha-1-nghiem-thu/10-chua-co-vu-khi-960.png) | [10](../../screenshots/sd-02/pha-1-nghiem-thu/10-chua-co-vu-khi-640.png) |
| Khóa: thiếu vàng (cần 100, ví có 50) | [11](../../screenshots/sd-02/pha-1-nghiem-thu/11-kc-thieu-vang-960.png) | [11](../../screenshots/sd-02/pha-1-nghiem-thu/11-kc-thieu-vang-640.png) |

Bản ghi ví và lượt dùng của ca 1.4, in từ `tests/room_purchases.gd` (vào trận thật qua nút Bắt đầu, ví đặt 1000 vàng mỗi ca):

| Ca | Báo trừ | Ví trước | Ví sau | Chênh | Lượt P1 | Lượt P2 |
| --- | --- | --- | --- | --- | --- | --- |
| Khiêu chiến · 0 món | 0 | 1000 | 1000 | 0 | — | — |
| Khiêu chiến · 2 món P1 | 100 | 1000 | 900 | 100 | Băng ×1, Bay ×1 | — |
| Khiêu chiến · 1 món mỗi bên | 100 | 1000 | 900 | 100 | Băng ×1 | Hạt nhân ×1 |
| Khiêu chiến · 2 Băng P1 | 100 | 1000 | 900 | 100 | Băng ×2 | — |
| Trận đơn · túi P2 từ Khiêu chiến | 50 | 1000 | 950 | 50 | Bay ×1 | — |
| Trận đơn · chỉ túi P2 | 0 | 1000 | 1000 | 0 | — | — |
| Phòng tập · cả hai túi | 0 | 1000 | 1000 | 0 | — | — |

## Đối chiếu concept và bản chạy 2026-12-14

Các đợt sửa và ca nghiệm thu nằm trong [kế hoạch Phòng chờ và HUD 1v1](../plan/sd-02-phong-cho-hud-nghiem-thu.md).

**SD-02 · Tiêu chí của đợt rà.** So trạng thái chờ, tìm, khóa túi, chuẩn bị và vào trận ở 960×540 và 640×360. Đối chiếu vũ khí, ô mang theo, tổng tiền, cấu hình và nhãn trạng thái với dữ liệu đi vào HUD. Mốc code là `feat/bong-bay-thuong`, HEAD `fb53a1a` cùng working tree lúc chụp. Mốc thiết kế là concept A ngày 09/12. [Concept Trận đơn](../../captures/2026-12-09/phong-cho-concept/don-1-960.png) · [Concept Khiêu chiến](../../captures/2026-12-09/phong-cho-concept/kc-1-960.png) · [Godot Trận đơn](../../screenshots/sd-02/doi-chieu-concept/room/01-don-bat-dau-960.png) · [Godot Khiêu chiến 640](../../screenshots/sd-02/doi-chieu-concept/luong-that/01-khieu-chien-da-chon-mon-640.png)

### 1. Thành phần và vị trí

Hai bản chia ba cột tương đương trên khung 960×540: ghế x≈30–374, sân và luật x≈384–700, đạo cụ x≈710–932. Nút chính vàng ở dưới phải. Concept Trận đơn dành thẻ cao cho chủ phòng, hai thẻ phải cho ghế mời và ghế đóng. Bản chạy dùng lưới thẻ đồng cỡ, dời ghế đóng xuống trái, để một khoảng trống dưới phải. Concept đặt lựa chọn luật ngay sau thời gian lượt. Bản chạy neo lựa chọn luật xuống đáy cột giữa, có khoảng trắng giữa thông tin và nút. Khiêu chiến đã có năm sân theo hai hàng 3 + 2. Nền mờ là tranh Sảnh hiện hành. [Ảnh Trận đơn đang tìm](../../screenshots/sd-02/doi-chieu-concept/room/02-don-dang-tim-960.png)

### 2. Chức năng và trạng thái

- Trận đơn báo sân ngẫu nhiên, chuyển cột giữa sang VS và đồng hồ khi tìm, rồi hiện tên sân khi đếm vào trận. Hủy hoặc Esc dừng tìm. Khớp trạng thái concept của chủ phòng. Ghép là mô phỏng hai người cùng máy.
- Khiêu chiến có P2 Chuẩn bị/Hủy chuẩn bị ở chân phòng, khóa túi P2 khi đã sẵn, mở lại khi hủy hoặc khi chủ đổi sân/luật. Đội trống và thiếu vũ khí chặn nút chính, kèm lý do. Khi thiếu vũ khí, tooltip hướng ra Sảnh để mở Túi. [Ảnh túi P2 bị khóa](../../screenshots/sd-02/doi-chieu-concept/room/06-kc-tui-p2-khoa-960.png)
- Chạm món Băng, Bay, Hạt nhân, Đổi gió hoặc Kích nộ để thêm (lưới 3 cột 56×64; Đổi gió và Kích nộ ở hàng 2, dòng ví dời xuống 72 px, GM-8b/GM-8d 2026-12-16), chạm ô mang theo để bỏ. Tối đa ba ô cho mỗi bên, 50 vàng/món, ví P1 trả khi vào trận. Trong ảnh thử, P1 mang Băng + Bay, dự chi 100 vàng. HUD có Băng ×1 và Bay ×2 vì có thêm lượt Bay nội tại. P2 không mang Băng nên ô Băng biến mất khi đổi lượt. [Phòng đã chọn món](../../screenshots/sd-02/doi-chieu-concept/luong-that/01-khieu-chien-da-chon-mon-960.png) · [Trận P1](../../screenshots/sd-02/doi-chieu-concept/luong-that/02-p1-dau-luot-960.png) · [Trận P2](../../screenshots/sd-02/doi-chieu-concept/luong-that/05-p2-dau-luot-960.png)

### 3. Điểm lệch và ưu tiên

| Hạng mục | Concept | Bản chạy | Đề xuất |
| --- | --- | --- | --- |
| Số người | Khiêu chiến mẫu 2v2, có ba người sẵn sàng trong bốn ghế | Tiêu đề hiện “2v2 · hai người cùng máy” và CTA “2/4 ghế”. Luật chỉ có P1/P2, hai ghế dưới chỉ chuyển chỗ P2 | **Ưu tiên cao.** Ghi “1v1 cùng máy”, trạng thái “Đã sẵn sàng 2/2”. Nếu giữ lưới, ghi rõ ghế chuyển vị trí hoặc ghế dành cho chế độ sau |
| Cấu hình | Sân, 20 giây, Chỉ số thật/Công bằng đặt liền thành nhóm | Trận đơn đúng sân ngẫu nhiên, Khiêu chiến chọn được hai sân (từ 2026-12-14; trước đó năm). Thời gian chỉ đọc, luật nằm sát đáy với hai nút xanh gần nhau. Tooltip Công bằng vẫn ghi “chọn vũ khí” | **Ưu tiên cao.** Gom Thời gian và Luật thành một nhóm, dùng dấu chọn kèm màu, sửa tooltip theo vũ khí đang đeo. Cho biết 20 giây là giá trị cố định |
| Vũ khí | Dropdown trong cột phải | Icon trên thẻ ghế. P1 lấy vũ khí đã đeo từ Túi, P2 dùng Sấm Sét, theo quyết định 14/12 | Giữ luồng đã chốt. **Ưu tiên cao.** Đổi nhãn cột phải thành “Đạo cụ mang vào” để phân biệt với Túi trang bị, đồng thời làm hướng dẫn ở trạng thái thiếu vũ khí dễ thấy hơn |
| Ô và giá đạo cụ | Mỗi ô có số, mỗi món có giá, ví và tổng tiền tách hai vế | Icon đủ rõ ở 960. Ô có dấu cộng nhưng thiếu số ổn định. Ví, dự chi và giải thích dùng một lần bị dồn vào 2–3 dòng chữ nhỏ | **Ưu tiên cao.** Đánh dấu ô 1–3 để nhận diện bằng mắt, tách “Ví P1” và “Trừ khi vào trận”, ghép trạng thái khóa/đầy vào cùng vị trí. Chỉ ghi là phím tắt nếu đúng phím trong HUD |
| Ghế, CTA và styling | Avatar chủ phòng lớn, vai ghi đầy đủ, tab cam/nâu, nền gỗ giản lược | Avatar thu nhỏ để có ô vũ khí, chip “Chủ”/“Sẵn”, mái sọc và nút nổi từ bộ gỗ Cửa hàng. Nút chính dễ tìm, chữ phụ khoảng 8–9 px ở 640. Trận đơn có câu “Thường dưới 1 phút” dù tìm mô phỏng | **Đợt sau.** Tăng cấp bậc cho ảnh chibi và trạng thái ghế, làm dịu sọc phía sau tiêu đề, ưu tiên cỡ chữ lý do khóa. Đổi thông điệp thời gian cho đúng bản cùng máy |
| Chức năng mạng | Mời, khách rời phòng, đủ nhiều người trong hai đội | Ghế mời báo cần đấu mạng, P2 là khách local | Mời thật thuộc SD-06, 2v2 cần luật hỗ trợ. Giữ nhánh local rõ ràng trong lần chỉnh này |

Công tắc bật/tắt đạo cụ ở phòng có trong lịch sử thiết kế. Màn đang chạy chỉ có lựa chọn đạo cụ mang vào, chế độ chỉ số và sân ở nơi được phép. Công tắc kỹ năng và Đổi gió nằm trong Phòng tập. Nếu sau này cần một luật phòng mới, quyết định riêng theo SD-07. [Cấu hình truyền vào trận](../../ui/hub.gd#L565) · [Công cụ Phòng tập](hub-and-hud.md#hud-phòng-tập)

### 4. Cách dựng đồ họa

Concept HTML có nền ảnh, panel giấy, nút gradient, Baloo 2 và tiêu đề Noto Serif, chibi cắt ảnh và icon PNG. Godot dùng rig thông qua `FigureStage`, icon PNG, style và khung gỗ vẽ bằng `room_kit.gd` và `wood_kit.gd`. Nhãn ghế, nút và phân cấp chữ có thể chỉnh bằng code. Vân gỗ, cạnh và góc vẽ tay thuộc brief UI kit, cần duyệt concept rồi duyệt bản thử trong Godot trước khi tích hợp. [Brief UI kit](ui-kit-brief.md)

### 5. Màu và phong cách

Mẫu lượng tử hóa toàn ảnh 960×540, 8 cụm màu mỗi ảnh. Các cụm dưới đây gồm cả nền và sân xem trước.

| Ảnh | Màu và tỷ lệ diện tích |
| --- | --- |
| Concept Trận đơn | `#F3E2BD` 27,5% · `#6E4120` 23,3% · `#3D251A` 13,5% · `#D2D6C0` 10,7% · `#FBF2DE` 10,0% · `#A08156` 7,4% · `#FBD46D` 5,2% · `#F4E2B2` 2,4% |
| Godot Trận đơn | `#F6EEDB` 28,2% · `#A47940` 26,9% · `#5B3C20` 13,0% · `#C3CFBE` 11,9% · `#FBF3E0` 6,5% · `#FFF2C8` 4,9% · `#547675` 4,5% · `#F7DD88` 4,2% |

Cùng hướng cartoon gỗ–giấy. Concept gần `BAG_WOOD` và `BAG_PARCH`, tab dùng cam gần `BAG_ORANGE`. Bản chạy sáng hơn ở giấy, thêm nẹp và mái sọc, chip luật xanh ngọc có tông gần màu đội xanh. Vì màu xanh đang dùng cho cả lựa chọn luật lẫn đội, cần trạng thái chọn bằng nét viền hoặc dấu ✓ để đọc được khi thu nhỏ.

### 6. Prompt chỉnh Phòng chờ theo concept A

> Đọc mục này, [màn hiện hành](../workflow/ui-refactor.md#màn-hiện-hành), `ui/hub.gd`, `ui/room_state.gd`, `ui/room_kit.gd` và luồng vũ khí đã chốt ngày 14/12. Giữ ba cột ghế x≈30–374, thông tin x≈384–700, đạo cụ x≈710–932 trên khung 960×540, cùng nút chính bên dưới phải. Làm rõ nhãn 1v1 local và tỷ lệ sẵn sàng. Gom sân, thời gian và luật trong cột giữa. Đổi tiêu đề cột phải, tách ví/dự chi, tăng chữ cần đọc lên ít nhất 12 px ở 960 và ưu tiên 10 px thực ở 640 cho thông tin quyết định. Dùng Baloo 2, Noto Serif và token `BAG_*` hiện có. Giữ dấu riêng cho vai, sẵn sàng, khóa và đang chọn. Kiểm Enter/Esc, chờ P2, P2 khóa túi, đổi cấu hình, tìm/hủy, đếm ngược, thiếu vũ khí và trạng thái có hai món. Chạy `tests/room_state.gd` và `tests/ui_smoke.gd`, chụp Godot qua Xvfb ở hai cỡ và kiểm tổng tiền/túi khi vào HUD. Nếu sửa tài sản hình, dừng tại từng cổng duyệt của UI kit. Trình ảnh và chờ chọn hướng trước khi tích hợp.

## Bố cục ghế theo concept A và thanh thao tác nhanh (SD-02 pha 5, 2026-12-15)

Rà theo `ui-flow`, so concept A (`don-1`, `kc-1`, lưu ở `/data/archive-2026-12-14/skyline-duel-captures/captures/2026-12-09/phong-cho-concept/`) và ảnh Gunny ([trận đơn](../../tham-chieu/sd-02/04-gunny-phong-cho-tran-don.png), [khiêu chiến](../../tham-chieu/sd-02/05-gunny-phong-khieu-chien.png)). Người dùng chọn: vũ khí là huy hiệu nhỏ ở góc thẻ (a.1), bấm Túi/Nhân vật mở đè lên Phòng (b), bỏ quyết định 10/12 "một thẻ cho mọi chế độ" (c), các mục còn lại làm theo đề xuất.

| Vùng | Trước | Sau |
| --- | --- | --- |
| Ghế Trận đơn và Phòng tập | Lưới 2×2, thẻ 158×150, avatar khoảng 55 px | Chủ phòng đứng trong một thẻ cao 158×306 ở cột trái, avatar khoảng 150 px. Cột phải: "Mời bạn vào" và "Ghế đóng" (Phòng tập: thẻ Tập với bia) |
| Ghế Khiêu chiến | Avatar nhường nửa phải cho ô vũ khí | Avatar dùng cả bề ngang thẻ (khoảng 60 px), `FigureStage.layout` với tỷ lệ 1,0 |
| Vai và sẵn sàng | Chip "Chủ", "Sẵn" 36×18, chữ 11 | "Chủ phòng" có vương miện vẽ, "Đã chuẩn bị" có dấu tick vẽ, chữ 12 |
| Tên | "Người chơi 1 (bạn)" | "Khách P1 (bạn)", "Khách P2", trùng bảng tên ở Sảnh |
| Vũ khí | Ô 44×44 cạnh avatar | Huy hiệu 28×28 ở góc dưới phải thẻ, giữ viền hạng và dấu "!" khi chưa đeo |
| Ghế trống | Khung đặc | Ghế mở có viền nét đứt và dấu "+"; ghế đóng có dấu X |
| Chân cửa sổ | Dòng phím của trận "↑↓ Chỉnh góc · Giữ–thả Space để bắn" | Dock sáu ô của Sảnh (`PlayerMenu` chế độ `compact`), dòng hướng dẫn khi Bắt đầu khóa nằm giữa dock và Bắt đầu. Từ 2026-12-15 Khiêu chiến đặt "Đổi đội" (góc trên trái) và "Chuẩn bị" (góc trên phải, khi sẵn sàng thành "Đã chuẩn bị" có tick, bấm lại để hủy) trên thẻ ghế của P2, đi theo P2 khi đổi ghế |
| Trạng thái chọn | Chỉ chip luật có dấu tick | Tab chế độ, chip sân, chip túi P1/P2 và chip luật đều có dấu tick ở góc |
| Bắt đầu khi khóa | Nền nâu xám, còn gờ dưới | Nút chìm (không gờ) và có ổ khóa, dòng lý do giữ nguyên |
| Túi đạo cụ | Ô không số, giá chỉ ở tiêu đề, dòng ví mất màu khi đủ vàng | Ô số 1–3, giá kèm đồng xu dưới mỗi món, dòng ví chữ mực nâu 14 (sửa lỗi gỡ màu ở `_refresh_purchases`) |

**Thanh thao tác nhanh.** Bốn ô mở trang như ở Sảnh: Túi và Cửa hàng phủ cả màn, Xưởng là cửa sổ gỗ, Nhân vật là thẻ tóm tắt (đặt cao hơn để không đè thanh). Đóng bằng × hoặc Esc thì về đúng Phòng; Esc khi không có trang nào mở vẫn về Sảnh. Khi trang đóng, Phòng đọc lại hồ sơ: vũ khí, ngoại hình P1, cấp, HP và ví. Thanh khóa khi Phòng đang tìm hoặc đếm vào trận. Không có tên, ví và nút cài đặt của Sảnh vì Phòng đã có dòng ví và nút ‹ Sảnh. Thiếu vũ khí thì dòng hướng dẫn ghi "Bấm Túi ở góc dưới, chọn vũ khí rồi bấm Trang bị", bấm Bắt đầu thì ô Túi nảy.

Kiểm: `tests/room_dock.gd` (thẻ cao, nhãn vai, tên, huy hiệu; ba trang mở rồi Esc về Phòng; Enter khi có trang mở không bắt đầu; tháo vũ khí trong Túi khóa Bắt đầu; thanh khóa khi tìm), cùng `room_bag`, `room_wallet`, `room_purchases`, `room_config`, `room_state`, `ui_smoke`. Ảnh: `tools/captures/sd02_phong_cho.gd` thêm `13-don-mo-tui`, `14-don-mo-nhan-vat`. [Concept, trước và sau ở hai phòng](../../screenshots/sd-02/pha-5-phong-cach/phong-concept-truoc-sau.png) · [Màu và thang xám 640](../../screenshots/sd-02/pha-5-phong-cach/phong-xam-640.png) · [Túi và Nhân vật mở đè lên Phòng](../../screenshots/sd-02/pha-5-phong-cach/phong-mo-trang-640.png)


## Concept bỏ cột giữa, ghế 70% (2026-12-15, đã duyệt và tích hợp)

Phân tích theo `ui-flow`. Người dùng thấy khung phải còn lớn và yêu cầu đo lại theo Gunny. Đơn vị là % chiều rộng × % chiều cao của cả màn. Ảnh Gunny ở `tham-chieu/sd-02/04-…`, `05-…`. Ảnh nháp ở `captures/2026-12-15/hub-ty-le/` (Godot và lưới 5%) và `captures/2026-12-15/phong-70-concept/` (concept, `sheet.png`, `kc-do-ty-le-960.png`), không commit.

| Vùng | Gunny Trận đơn | Gunny Khiêu chiến | Godot 2026-12-15 | Concept |
|---|---|---|---|---|
| Ghế | 37% × 62% (2×2) | 74% × 65% (4×2) | 36% × 64% | **72% × 59%**, 4 thẻ cao một hàng |
| Nhân vật trong thẻ | ~80% chiều cao thẻ | ~75% | ~45% | ~73% |
| Cột giữa | ảnh VS 34% × 62% | không có | 33% × 64% | **bỏ** |
| Sân | thẻ 25% × 17% | thẻ 25% × 17% | trong cột giữa | dải đáy 35% × 27% |
| Cột phải (túi) | 21.5% × 67% | 23% × 67% | 23% × 64% | 23.5% × 59%, ô 48 px (cũ 62 px) |
| Nút chính | Hủy ~9% × 14%, cụm 23% | Chuẩn bị ~8%, cụm 24% | Bắt đầu 31% × 11% | Bắt đầu ~10% × 22%, cụm 23.5% |
| Tiêu đề | nội dung từ y 3% | 3% | 14% | 7% |

### 1–2. Thành phần và chức năng
Một hàng 4 thẻ ghế. Khiêu chiến chia 2 + 2 theo Đội Xanh và Đội Cam. Trận đơn gồm chủ phòng, Mời bạn và hai ghế đóng. Thẻ có chibi lớn, ô vũ khí 38 px góc phải và chân thẻ ghi tên, Lv, HP, vũ khí. Dấu "Sẵn sàng" đóng chéo trên thẻ như Gunny. Cột phải là Túi: tab P1/P2, 3 ô mang vào trận có phím Z/X/C, ô đạo cụ 46 px có giá, ví và dự chi. Dải đáy có thẻ Sân với ảnh nhỏ và chip đổi sân, thẻ Luật trận gồm kiểu, thời gian, chỉ số và gợi ý phím, cùng cụm nút vuông. Khiêu chiến có Đổi đội P2, P2 Chuẩn bị/Hủy và Bắt đầu. Trận đơn có Mời (khóa) và Bắt đầu, đổi thành Hủy khi đang tìm. Lúc tìm, đồng hồ phủ lên ảnh sân thay cho thẻ VS. Nhãn trạng thái nằm dưới nút.

### 3. Lệch so với Gunny và bản chạy
Đáy màn Gunny là chat, ở concept là sân và luật vì chưa có chat. Thẻ sân to hơn Gunny (35% so với 25%) để còn chỗ cho chip đổi sân. Túi trống phần dưới khoảng 15% chiều cao, chỗ dành cho lưới đạo cụ sau này. So với bản chạy: bỏ cột giữa, `SEAT_W` 158 thành ~161 × 262, chibi lớn gấp ~1,6 lần, nút chính hết dạng thanh dài.

### 4. Cách dựng đồ họa
HTML `src/room70.html`, chụp bằng Chrome headless. Chibi, ảnh sân và icon vũ khí cắt từ bản Godot chụp 3840×2160. Icon đạo cụ lấy từ `art/items/illustrated/`. Bản Godot sẽ dùng `FigureStage`, các ảnh xem trước sân và khung của `room_kit.gd`/`wood_kit.gd`. Không có tài sản hình mới.

### 5. Màu và phong cách
Giữ token `BAG_*` và `wood_kit`: giấy `#f6eedb`, gỗ `#8a6236`, xanh ngọc `#2e9f94`, cam `#e0791f`, vàng `#f6c443`. Font Baloo 2 và Noto Serif.

### 6. Prompt sửa giao diện theo concept
> Đọc mục này, [màn hiện hành](../workflow/ui-refactor.md#màn-hiện-hành), `ui/hub.gd`, `ui/room_state.gd`, `ui/room_kit.gd`. Ở khung 960×540, bỏ cột giữa. Ghế x 10–700, y 46–364 thành một hàng 4 thẻ ~161×262, chibi ~73% chiều cao thẻ. Túi x 708–934, y 46–364, ô 48 px. Dải đáy y 372–520 gồm thẻ Sân (x 10–350), thẻ Luật (x 358–700) và cụm nút vuông (x 708–934): nút phụ 66×118, nút chính 94×118. Tiêu đề cao 34 px. Giữ máy trạng thái của `room_state.gd`, Enter/Esc, khóa túi P2, lý do khóa dưới nút. Xóa code bố cục ba cột cũ, cập nhật `tests/ui_smoke.gd` và `tools/captures/sd02_phong_cho.gd`, chụp hai cỡ và so với concept.

### Đã làm (2026-12-15)
Người dùng duyệt concept. Đã sửa `ui/hub.gd` trên nhánh `sd-02/phong-ghe-70` (cắt từ `origin/dev` `5589b8e`). Bản này đã có dock chung pha 6 và nút của P2 nằm trên thẻ ghế, nên bố cục khác concept ở vài điểm:

- **Ghế** `SEAT_PANE` (cửa sổ x 8–682) chiếm 70% màn. Một hàng 4 thẻ 158 × 222 ở Khiêu chiến (chip đội phủ hai thẻ) và 158 × 248 ở Trận đơn, Phòng tập. Trận đơn hiện đủ 4 ghế, Phòng tập để thẻ "Tập với bia" rộng 490 cạnh chủ phòng. Cỡ vừa thẻ là nhân vật cao khoảng 63% thẻ (`FIGURE_HEADROOM`, `FIGURE_MAX_SCALE`); concept vẽ 73%, nhưng ở cỡ đó mũ bị nhãn "Chủ phòng" và hai nút Đổi đội/Chuẩn bị che. Từ 2026-12-16 nhân vật và vòng Nimbus chỉ vẽ 85% cỡ đó (`FIGURE_SHARE`, khoảng 54% thẻ) để vòng +12 không tràn thẻ ([SD-11 Nimbus](../plan/sd-11-equipment.md#hạng-vũ-khí-theo-cường-hóa-4-8-12)).
- **Dải Sân và Luật** `ROOM_PANE` nằm dưới ghế (674 × 70): ảnh sân 120 × 58, tên sân, mô tả, thời gian lượt, rồi hai nút sân và hai nút luật chỉ số. Trận đơn hiện "?" và dòng kiểu ghép. Lúc tìm, dải hiện đồng hồ. Lúc đếm, dải hiện tên sân đã khớp, ảnh sân và số đếm. Thẻ VS cùng hai hình nhân vật đã bỏ.
- **Túi** `BAG_PANE` x 690–918, ô 56 px (cũ 62).
- **Nút chính** `CTA` vuông 112 × 74 ở góc phải dưới, chữ dài tự xuống dòng, ổ khóa vẽ trên chữ. Dòng trạng thái và cách gỡ khóa nằm bên trái nút, căn phải. Dock giữ nguyên ở góc dưới trái.
- **Test:** `room_dock` kiểm 4 ghế cùng một hàng. `ui_smoke` đổi kiểm lý do khóa sang cạnh nút và đọc HP trên thẻ ghế (bỏ `seat_level_labels`).

Ảnh Godot ở `captures/2026-12-15/phong-70-godot/`, không commit.
