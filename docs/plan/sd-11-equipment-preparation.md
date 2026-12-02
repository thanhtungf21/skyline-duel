# SD-11 — Chuẩn bị triển khai trang bị

## Bản local

- Mở **Sảnh → Trang bị** để phối đồ P1. Có năm mẫu mỗi ô mũ giáp, áo giáp, kính, tóc và vũ khí. P2 dùng bộ khách hổ phách. **Tháo** mũ, áo hoặc kính để về lớp cơ bản, **Dùng mặc định** để về tóc hoặc vũ khí chuẩn. `user://profile.json` lưu món sở hữu và bộ đã mặc khi bấm **Lưu**.
- Tuỳ chỉnh hình trong [danh mục JSON](../../equipment/catalog.json). `appearance_id` nối món với mục `art`. `region` là tọa độ và kích thước theo pixel trong [atlas ảnh](../../art/equipment), còn `bounds` là vị trí và kích thước khi vẽ tương đối với chân. Vùng vũ khí lấy đầu nòng làm gốc. Giữ `item_id` ổn định để hồ sơ cũ tiếp tục tra được món.
- Chỉ số trên màn Trang bị là dữ liệu mẫu cho P3. Năm mẫu vũ khí đều dùng luật của vũ khí chuẩn trong trận hiện tại.

[Màn Trang bị](../../screenshots/sd-11/trang-bi-960x540.png) · [Bộ cơ bản sau khi tháo](../../screenshots/sd-11/thao-trang-bi-640x360.png) · [Trong trận Bến Mây](../../screenshots/sd-11/ben-may-960x540.png)

<details>
<summary>Prompt tạo 25 mẫu và nhân vật cơ bản</summary>

Các atlas được tạo bằng ImageGen tích hợp với bản concept xanh ngọc và hổ phách làm ảnh tham chiếu.

**Prompt chung cho năm atlas**

```text
Original Skyline Duel 2D game equipment atlas. Use the reference's bottom icons for the object designs and style: clean thick deep blue-black outlines, restrained lightly textured flat color, round airy floating-island aviation aesthetic. Make exactly FIVE distinct isolated sprite objects in ONE horizontal row, centered at 10%, 30%, 50%, 70%, 90% across the canvas, all on the same centerline with wide transparent gaps. All the same orthographic three-quarter view facing right, comparable scale. Leave genuinely transparent background and gaps using alpha. Absolutely no text, numbers, grid, panels, scenery, ground shadow, border, mannequin, or character. Preserve full outlines.
```

**Phần bổ sung theo atlas**

```text
hat.png
The five equipment sprites are hats ONLY. No goggles, hair or heads. Tilted low flight cap teal and cream; deep ochre wide-brim island scout hat with rust ribbon; pine green beanie-cap with a cream compass patch; burgundy aviator cap with ear flaps; dark violet captain cap with cream brim. Shapes read differently at 32px.

shirt.png
The five equipment sprites are chibi armored JACKETS for the torso ONLY. Cropped compact waist, short sleeves or shoulder pads and clear neck opening. No trousers, hands or heads. Teal gold-trim short flight jacket; amber and brick-red body armor with structured gold shoulder pads; navy quilted jacket with a powder-blue seam; pine-green sleeveless utility cuirass with tan straps; burgundy coat with ivory collar. The widest shoulders on every item fit the same chibi body.

glasses.png
The five equipment sprites are chibi GOGGLES only, no hats or heads. Light turquoise round two-lens pilot goggles; angular amber two-lens goggles; small gold oval eyeglasses; narrow violet pilot goggles; soft red rounded-square goggles with cream strap. Compact width and colored lenses, no oversized headbands.

hair.png
The five equipment sprites are chibi HAIR ONLY, no face or skin, no hats or glasses. A side-swept short dark brown mop; a chestnut tied low ponytail whose pony is visibly attached to the main hair silhouette behind the head; a dense black short tousled style; a tidy auburn bob; a dark blue short swept-back style. Visible forehead opening at bottom right. Compact 2D shapes that fit a common head.

weapon.png
The five equipment sprites are small TOY-LIKE FANTASY AIR LAUNCHERS only. Photograph-equivalent orthographic side view exactly horizontal with each muzzle facing RIGHT, all straight across with no pitch or tilt. They should look like compact single-barrel round fictional tubes with a readable right muzzle and little grip, no realistic firearms. Teal cream regular rounded tube; amber brass wide cup nose; pink clay long tapered tube; dark blue short silver-nose tube; green brass rounded coil tube. All occupy comparable width. No hands holding them.
```

**Prompt riêng cho `base.png`**

```text
An original modular BASE CHIBI in the approved Skyline Duel style. Produce exactly TWO disconnected isolated artwork elements in a wide landscape canvas with generous transparent padding and gap. Left element: bare-headed warm peach chibi head facing right, three-quarter side view, one small ear at left, two little black eyes near right, tiny nose, and NO hair, hat or glasses. Smooth round top so separate hair can overlay. Right element: one full compact headless base chibi body from neck to boot soles facing right, off-white simple fabric tunic, dark teal trousers, teal pilot boots, with small relaxed arms lying close onto the sides rather than spread. Neck upward, omit entire head and face from this second element. Both share the first character of reference's warm skin and thick navy outline, similar ratios of large rounded head and compact short torso. Body about as tall as the head or marginally taller. No weapons, backgrounds, ground shadows, text, dividing line, adornments. Real alpha transparency.
```

</details>

## Phân tích ban đầu

**Phạm vi** — Kế hoạch thực hiện đề xuất cho SD-11. E1–E2 đã chốt nhóm và ô. E3 còn chốt quy cách hình bằng một bản thử trong Godot. P1–P2 có thể làm song song với luật trận. [Thiết kế SD-11](sd-11-equipment.md) · [Các quyết định](sd-11-equipment.md#quyết-định-cần-chốt)

## Hiện trạng và điểm tích hợp

| Điểm tích hợp | Hiện tại | Cách đưa trang bị vào |
| --- | --- | --- |
| Sảnh chính | `ui/lobby.gd` vẽ ảnh nền đảo `art/lobby_chibi.webp`. Nút Trang bị đang khóa. | Dùng ảnh đảo làm nền. Bố trí rig xem trước thành phần tử riêng, rồi nối nút Trang bị vào màn mới ở P2. |
| Phòng chọn sân | Hai thẻ P1/P2 vẽ qua `Chibi.draw_fighter()`. Phòng truyền sân và tùy chọn đạo cụ sang arena. | Thử rig trên hai thẻ trước. Khi mở trận, truyền ngoại hình đã khóa theo từng ghế qua cùng đường tạo arena. |
| Trận và kết quả | Arena tự vẽ chibi, khiên, băng, nhãn ghế và đường ngắm. Kết quả hiện trong HUD trên cùng cảnh trận. | Dùng một rig cho mỗi ghế. Bố trí lớp vẽ để băng phủ nhân vật, đồng thời giữ nhãn ghế và đường ngắm rõ ràng. Kết quả dùng lại hai rig trong trận và bộ đồ đã khóa. Phòng tập vẫn vẽ bia ở ghế đối diện. |
| Điểm phát đạn | `MatchRules.muzzle()` lấy vị trí chân cộng `MUZZLE_OFFSET (22, -37)` có lật theo ghế. Góc chỉnh hướng bay. | Arena truyền điểm phóng và hướng ngắm sang rig. Đặt đầu nòng sprite theo điểm phóng, xoay vũ khí và đặt tay theo báng. Giật lùi là hiệu ứng hình sau khi bắn. |

[Sảnh](../../ui/lobby.gd) · [Phòng](../../ui/hub.gd) · [Arena](../../battle/arena.gd) · [Lớp luật](../../battle/match_rules.gd)

## E3 và P1 · Chốt quy cách bằng bộ hình mẫu

**Mốc hình đề xuất.** Dùng ảnh cắt ghép nền trong ở tỷ lệ nguồn 2×. Đầu rộng khoảng 64 px trong tệp ảnh, tương đương khoảng 32 đơn vị trong arena, gần kích thước chibi hiện tại. Rig có gốc ở chân `(0, 0)`, ảnh nguồn hướng sang phải. Lật một lần ở gốc rig cho P2. Tỷ lệ xem trước ở sảnh và phòng do từng màn đặt.

| Nội dung cần chuẩn bị | Cách làm |
| --- | --- |
| Bản mẫu các điểm neo | Bắt đầu với tâm đầu gần `(-3, -31)` và tâm thân gần `(-2, -15)` theo chibi hiện tại. Đánh dấu rõ mốc chân, đầu, thân, lưng, báng và đầu nòng trên một tờ mẫu. Chốt tọa độ sau khi thử lắp. |
| Lớp và ảnh nguồn | Giữ thứ tự lớp theo thiết kế SD-11. Xuất thân, đầu, tay, chân và từng món thành lớp riêng. Tóc hỗ trợ lớp trước/sau. Mũ dùng neo đầu, áo dùng neo thân, kính bám đầu. Dùng `appearance_id` để tra đường dẫn, lớp và điểm neo của từng ảnh. |
| Vũ khí | Mỗi mẫu đánh dấu báng và đầu nòng theo trục vũ khí. Tính vị trí báng từ đầu nòng và góc ngắm để tay khớp khi đổi góc. Ba vũ khí trong danh mục có thể đưa vào rig lần lượt, bắt đầu với vũ khí chuẩn và một hình dáng khác để thử thay. |
| Hai bộ đối chứng | Chuẩn bị hai lựa chọn dễ phân biệt bằng dáng cho mũ, áo, kính và tóc. Ví dụ mũ thấp/mũ có vành, áo ngắn/áo có vai, kính tròn/kính góc cạnh, tóc ngắn/tóc buộc. Thử thêm một ô trống để kiểm tra hình mặc định. |
| Tư thế và nhận diện | Dùng các node con của `Node2D` để thử đứng, ngắm, trúng đòn và gục. Giữ màu nhận diện ghế trên dấu chân hoặc nhãn ghế để người chơi phân biệt được cả khi hai bên mặc giống nhau. |

Lắp rig thử trong thẻ phòng trước để so hai ghế. Tiếp đến đưa vào arena để kiểm tra chân, tay, nòng và lớp hiệu ứng. Sau khi đạt hai chỗ này, đưa rig lên sảnh và dùng lại trong màn Trang bị ở P2. Chốt E3 bằng tờ mẫu có các điểm neo và ảnh render hai bộ của cả hai ghế.

## P2 · Màn Trang bị và lưu local

1. Tạo danh mục JSON và gói khởi đầu từ các món đã thử ở P1. Mỗi món có `item_id`, nhóm và loại ô. Món có hình trỏ tới `appearance_id`. Kho giữ `instance_id`, bộ đồ ánh xạ ô sang ID đó. Kiểm tra các ID, loại ô và ảnh có trong bản export.
2. Dùng ô Trang bị ở sảnh làm lối vào. Hiện nhân vật và các ô giáp/trang trí, túi đồ lọc theo ô, chỉ số của bản đã lưu và bản đang thử. Chọn hoặc tháo món cập nhật bản nháp. Hủy khôi phục bản đã lưu. Lưu xác thực cả bộ, ghi hồ sơ rồi mới áp dụng ra sảnh.
3. Ghi `user://profile.json` theo định dạng có phiên bản. Chuẩn bị mẫu hồ sơ mới, mẫu phiên bản cũ, bản có tham chiếu thiếu và tệp lỗi để kiểm tra nạp lại hoặc phục hồi. Thử đóng và mở bản export web trên trình duyệt.
4. Đọc ngoại hình đã lưu khi vào phòng. Arena nhận bản sao theo ghế khi bắt đầu trận. Chơi lại từ arena giữ bộ đã khóa của phiên phòng. Về sảnh rồi mở phòng mới đọc lại bộ hiện hành. Ghế khách local dùng bộ mặc định riêng. [Hợp đồng dữ liệu và lưu local](sd-11-equipment.md#mô-hình-dữ-liệu)

## P3 trở đi · Chuẩn bị theo phụ thuộc

| Mốc | Chuẩn bị trước khi tích hợp | Dấu hiệu đạt |
| --- | --- | --- |
| **P3 · Chỉ số thật** | Hoàn tất SD-10 bước 3. Chuẩn bị bộ Cân bằng và một bộ có áo/mũ cộng DEF hoặc HP. Chốt quy tắc cộng và giới hạn. Dùng cùng `resolve()` để tính xem trước và dựng cấu hình trận. | Đổi áo/mũ hiện đúng chênh lệch. Bộ đồ có hiệu lực ở Chỉ số thật. Công bằng giữ ngoại hình và cùng thông số cho hai ghế. |
| **P4 và P6 · Chỉ số nâng cao** | Dùng kết quả P3 để kiểm tra xuyên trước. Chốt các quyết định bạo kích trước P6, gồm kết quả mô phỏng và biến thể ngắm chuẩn. | Ca xuyên 100 lên DEF 150 cho 210 HP. Bạo kích tái hiện theo seed và giữ chuỗi gió. |
| **P5 · Online** | Sau SD-06, chốt E4, chuẩn bị migration và dữ liệu thử cho hai thiết bị cùng tài khoản. Dựng luồng lấy kho, lưu bộ theo phiên bản, xác nhận sẵn sàng và khóa trận. | Cấp gói đầu một lần. Chặn sai chủ và dữ liệu cũ. Gửi lại lệnh giữ cùng kết quả. Nối lại dùng cấu hình gốc. |
| **P7 · Kinh tế** | Chuẩn bị giá, nguồn thưởng, ví, sổ cái và khóa nghiệp vụ cho mua và thưởng. | Thử mua đồng thời, gửi lại kết quả trận và đối soát số dư. |

[Cấu hình SD-10](sd-05-demo-data.md) · [Kế hoạch PvP SD-06](sd-06-room-pvp.md) · [Kho đồ và tài khoản](sd-11-equipment.md#lưu-trữ-dữ-liệu-người-chơi)

## Nghiệm thu bản chuẩn bị P1–P2

- Kiểm tra hai bộ ở 960×540 và 640×360. Áo và mũ khớp thân/đầu, kính và tóc phân lớp đúng, hai ghế phân biệt được. Chân bám sàn và đầu nòng ở điểm phóng trước phát bắn ở hai phía. Thử góc thường 15°, 45°, 80° và hai góc biên của Bay 0°, 90°. Vũ khí giật khi bắn, băng phủ nhân vật và nhãn ghế vẫn rõ.
- Mở sảnh, thử đồ, hủy, lưu, vào trận, xem kết quả, chơi lại và về sảnh. Phòng tập vẫn có bia. Khởi động lại bản desktop và mở lại bản web để kiểm tra hồ sơ đã lưu. Kiểm tra thêm nạp hồ sơ cũ và phục hồi khi một tệp hỏng.
- Chạy `godot --headless --path . --script res://tests/ui_smoke.gd` và kiểm thử đạo cụ hiện có. Dùng cùng sân, seed và lệnh để đối chiếu điểm phóng, va chạm và kết quả trước/sau thay rig. Chụp qua Xvfb theo quy trình của repo. [Chụp trên màn hình ảo](../workflow/screen-capture.md)
