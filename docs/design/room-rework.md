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
| Đổi đội | Không có | Bấm ghế trống hoặc "Đổi đội P2" | — |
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
- Khiêu chiến: P2 là khách ngồi Đội Cam, bấm "P2 · Chuẩn bị" ở chân cửa sổ. Ghế trống bấm để P2 ngồi; nút "Đóng" trên ghế trống để chủ phòng đóng.
- Phòng tập: một ghế, thẻ "Tập với bia", không có đạo cụ mua.

Lệch so với concept: chưa có icon Mời, Đổi đội, Rời phòng, Chủ phòng (dùng chữ); khung chưa có vân gỗ; chữ phụ ở 640×360 vẫn nhỏ như các màn theme Túi.

## Thẻ ghế gọn và vũ khí trong Túi (2026-12-10)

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
