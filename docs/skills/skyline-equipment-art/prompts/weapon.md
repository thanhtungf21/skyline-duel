# Mẫu: tạo hoặc sửa vũ khí

Vũ khí có hai phần tách bạch: **ảnh** (art) và **số liệu chiến đấu** (combat, chỉ số, bán kính hố). Ảnh là việc của skill này. Số liệu là gameplay, phải theo [bốn thuộc tính vũ khí](../../../plan/sd-11-equipment.md#bốn-thuộc-tính-vũ-khí-theo-gunny-wow) và [công thức sát thương](../../../plan/sd-11-equipment.md#công-thức-sát-thương-cường-hóa-theo-gunny-pc). **Không tự đặt số mới ngoài ngân sách đã duyệt.**

## Brief cần có

| Mục | Ví dụ | Mặc định nếu thiếu |
| --- | --- | --- |
| Tên và `item_id` | Pháo Mây, `cloud_cannon` | Hỏi |
| Vai trò | chuẩn, sát thương tập trung, khoét hố rộng | Hỏi, không đoán |
| Hình dáng | nòng dài, ống phóng, trượng, thiết bị | Hỏi |
| Màu chủ đạo | cyan, vàng | Hỏi |
| Cách đeo khi nghỉ | sau lưng, bên hông, ống đạn | Theo `style` của vũ khí gần nhất ở `ITEMS` trong `equipment/battle_weapon_art.gd` |
| Dạng Pow | giữ nguyên vũ khí; hoặc **biến hình**: ném lựu đạn → vác thần công, bắn tên lửa | Giữ nguyên vũ khí. Người dùng nêu dạng khác thì concept phải vẽ đủ |
| Số liệu | `attributes`, và `combat` (góc, sát thương, `crater`, `pow`) | Từ ngân sách bốn thuộc tính và vũ khí cùng vai trò, ghi rõ nguồn từng số |

## Cổng A phải trình

Theo [hai cổng duyệt](../../../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Riêng vũ khí chia cổng A làm hai chặng, **dừng chờ duyệt ở mỗi chặng**: chốt dáng trước, rồi mới làm cơ chế. Dáng bị đổi thì chỉ phải vẽ lại A1.

### A1 · Chọn dáng

Một tờ `<id>-dang.png`:

- 2–3 phương án khác nhau về **silhouette**, không chỉ khác màu.
- Mỗi phương án: đứng riêng nằm ngang, cầm trên ma-nơ-canh chuẩn (`body_hold`), ô trang bị vuông ở cỡ lớn và 48 px, một ô thu nhỏ 640×360.
- Khi dựng dáng cầm, dùng tay ngắn và hai khung thân cầm cố định của MB-18 (súng, vật ném; ma-nơ-canh `fit/body_hold_gun.png`). **Che mặt không còn là lỗi (người dùng chốt 2026-12-11):** vũ khí ở dáng cầm cố định được phép chồng vùng đầu, miễn tư thế cầm hợp lý (tay đúng chiều dài ma-nơ-canh, nắm ngang ngực hoặc dưới cằm, vật nằm ở chỗ một người thật sẽ ôm hoặc cầm, không treo lơ lửng hay vặn tay). Vẫn đo và ghi số px chồng vùng đầu ở 960, 640 và ×4, hai hướng, nhưng số đó không phải điều kiện duyệt; giữ điểm nhả dễ đọc và để tay khuất tự nhiên theo thứ tự lớp. Món quá lớn mà tư thế hết hợp lý thì thu nhỏ hoặc dời chỗ cầm. Ghi góc nghiêng, tâm nắm và điểm phóng ở mép ngoài miệng nòng ([quyết định](../../../plan/sd-11-model-b-migration.md#quyết-định-cổng-a-của-p2-2026-12-10)).
- **Món chuẩn theo kiểu cầm (người dùng chốt 2026-12-18):** món bắn (`action: "shot"`) đối chiếu **Sấm Sét**, món ném (`action: "throw"`, kể cả Pháo) đối chiếu **Lu Gạch**. Ở nhân vật trận chibi v2, mọi món đều quỳ khi niệm lực: món bắn cầm phía trước như súng, món ném giơ tay ra sau gồng lực ([dáng niệm lực](../../../design/vu-khi-gunny.md#dáng-niệm-lực-chuẩn-sấm-sét-và-lu-gạch-người-dùng-chốt-2026-12-18)).
- Vũ khí dạng ống, thân dài (pháo, súng sét) đặt **chéo 45°** trong ô trang bị, đầu nòng lên góc trên phải; món gọn giữ thẳng.
- Thước chiều dài theo H (súng ≤ 2H, vật ném ≤ 0,8H).
- Pow biến hình: mỗi phương án vẽ đủ cặp dạng thường và dạng Pow.

### A2 · Cơ chế

Chỉ làm khi người dùng đã chọn dáng ở A1. Một lần trình đủ bốn tờ và phần chữ.

| Tờ | Nội dung |
| --- | --- |
| `<id>-vu-khi.png` | Dáng đã chọn: đứng riêng, khi cầm và khi đeo lưng. Đánh dấu điểm nắm, điểm phát và điểm đeo. Thêm điểm đỡ nếu góc đã duyệt cho thấy tay đỡ. |
| `<id>-dan.png` | Các biến thể đạn: thường, khi +ST, khi nhiều viên (+1/+2/×3), Pow. Mỗi biến thể có vệt bay và chiều xoay. Hàng thu nhỏ 640×360 (đầu đạn tối thiểu ~8 px, có viền) và hàng giảm chuyển động. |
| `<id>-no-ho.png` | Chớp → mảnh → bụi → hố trên nền sân thật. Vòng bán kính hố và vòng bán kính sát thương đúng tỉ lệ. Có người đứng cạnh hố để thấy luật rơi. Hố thường và hố Pow. |
| `<id>-pow.png` | Từng khung: rút → giữ lực → nhả → bay → chạm → hố. Đạn thường đặt cạnh Pow ở khung nhả. Pow biến hình thêm khung chuyển đổi (cất món thường → hiện món Pow → trả lại sau phát bắn). |

Phần chữ: kiểu động tác (nâng súng hay ném) và nhịp (giây), bảng số `combat` trước/sau kèm nguồn, Pow (số viên, hệ số, góc xòe), câu hỏi còn mở. Nhãn, thước, vòng bán kính vẽ đè bằng script.

Giao Codex thì dùng [brief vũ khí điền sẵn](weapon-brief.md).

## Quy tắc tay cầm súng ở góc ngang 2D

- **Nắm tay chibi cho súng và vật ném.** Vẽ một nắm tròn hoặc bầu nhẹ, một mảng có viền, nối cổ tay áo. Bỏ vạch ngón và mảnh ngón rời. Đặt vũ khí chồng nhẹ lên nắm theo lớp che của tư thế. Tay bị che thì để khuất tự nhiên. Kiểm bóng dáng và chỗ tiếp xúc ở 960×540 và 640×360. [Luật hiển thị](../../../rules/architecture.md#tay-cầm-vũ-khí-của-nhân-vật-chibi)
- **Khi nâng, ngắm, bắn, giật và hạ súng**, chỉ thể hiện tay gần máy quay nắm báng. Tay xa khuất sau thân và súng. Lật toàn bộ tư thế và điểm nắm khi nhân vật đổi hướng.
- **Khi đeo lưng**, súng bám neo đeo và tay rời báng. Tay gần dùng cùng điểm nắm để rút và đưa súng về neo.
- **Khi đổi trang phục**, rig lấy tay áo từ bộ đang mặc. Vẽ sprite súng riêng, ghi mốc báng và mốc đeo trên sprite. Kiểm điểm nắm, lớp che tay xa và tay áo ở cả hai hướng với các bộ trang phục đại diện.

## Prompt tạo ảnh

Mỗi loại ảnh một prompt. Đính ảnh tham chiếu như [khóa phong cách](style-lock.md) ghi. Từ đạn trở đi, đính thêm ảnh vũ khí đã chọn ở A1 để cả bộ cùng màu và chi tiết.

**Vũ khí (A1)**, chạy một lần cho mỗi phương án:

```
<dán khóa phong cách>
Vũ khí <hình dáng> cho game bắn tọa độ, đặt nằm ngang, đầu nòng hướng sang phải.
Màu chủ đạo <màu>, chi tiết kim loại <màu>. Đọc rõ hình dáng ở kích thước 20 px.
Không có tay, không có nhân vật.
```

Ảnh sprite luôn nằm ngang vì rig trong trận căn nòng theo trục ngang. Góc chéo chỉ áp dụng khi vẽ icon trong ô trang bị, không xoay tệp trong `art/`.

**Dạng Pow (A1, khi biến hình):**

```
<dán khóa phong cách>
Dạng Pow của vũ khí "<tên>": <hình dáng Pow, ví dụ súng thần công vác vai>, đặt nằm ngang,
đầu nòng hướng sang phải. Cùng bảng màu và chi tiết nhận diện với ảnh vũ khí tham chiếu,
to và dữ hơn. Đọc rõ hình dáng ở kích thước 20 px. Không có tay, không có nhân vật.
```

**Đạn (A2)**, một ảnh cho đạn thường, một ảnh cho đạn Pow:

```
<dán khóa phong cách>
Đạn của vũ khí tham chiếu: <loại đạn>, bay sang phải, một viên, viền đậm.
Đọc rõ ở kích thước 8–20 px. Không vẽ vệt bay, khói hay tia lửa.
```

**Nổ (A2).** Hiệu ứng cần nhiều mảnh rời, nên **bỏ hai dòng** "Chỉ một đối tượng …" của khóa phong cách:

```
<dán khóa phong cách, bỏ dòng cấm hiệu ứng rời>
Bốn khung nổ của <loại đạn>, xếp hàng ngang cùng tỉ lệ: chớp, mảnh văng, bụi, khói tan.
Nét hoạt hình, màu <màu>. Không vẽ mặt đất, hố, nhân vật hay chữ.
Nền đơn sắc xanh lá #00ff00.
```

Hố, vòng bán kính và vệt bay dựng bằng script trên nền sân thật, không để AI vẽ.

**Tư thế cầm súng (A2):**

```
<dán khóa phong cách>
Nhân vật trên ma-nơ-canh tham chiếu, giữ nguyên khung, tỉ lệ và góc ngang 2D, đang <nhịp:
rút | giữ lực | nhả | giật | hạ> súng tham chiếu. Chỉ thấy tay gần máy quay nắm báng.
Vẽ nắm tay chibi dạng tròn hoặc bầu nhẹ, một mảng màu có viền, bỏ vạch ngón và mảnh ngón rời.
Tay xa khuất sau thân và súng. Giữ nguyên mặt và trang phục. Lớp tay thuộc trang phục,
súng ở lớp riêng. Khi đeo lưng, gắn súng vào neo đeo và để tay rời báng.
```

Chạy riêng từng nhịp. Khung bay, chạm và hố ghép bằng script từ ảnh đạn và nổ.

Sau khi có ảnh, ghi kích thước canvas và tọa độ pixel từ góc trên trái của điểm nắm, điểm phát và điểm dùng để ghép khi đeo lưng. Giữ các mốc đi cùng ảnh khi cắt hoặc đổi cỡ. Dùng lớp vũ khí đó để ghép các tư thế trên ma-nơ-canh và làm ảnh xem trước. Vũ khí có phép đặt riêng cho tư thế cầm và đeo, dùng mốc của từng tư thế thay vì khung chung của phụ kiện đầu.

## Rework vũ khí đang có

Dùng khi đổi hình hoặc cách bắn của một món đã tích hợp. Chốt bảng này trước A1:

```
Rework vũ khí "<item_id>".
Giữ: <ví dụ sprite lựu đạn, item_id, số liệu, đường đạn>.
Đổi: <ví dụ thêm dạng Pow vác thần công bắn tên lửa>.
Lý do: <người chơi đang thấy gì chưa ổn>.
```

Phần nằm ở "Giữ" không vẽ lại và đặt cạnh phần mới để so. Chỉ vẽ phương án cho phần nằm ở "Đổi".

## Prompt sửa lỗi vị trí

```
Dùng skill skyline-equipment-art. Sửa vũ khí "<item_id>".
Vấn đề: <lệch miệng nòng, che mặt, đạn không ra đúng chỗ, đeo sai vị trí khi bò ...>.
Chụp bản render hiện tại ở tư thế đứng, ngắm, bắn và bò, tìm nguyên nhân rồi đề xuất cách sửa.
```

## Nơi khai báo khi tích hợp

1. Ảnh vào `art/equipment/arsenal/<id>.png`.
2. `ITEMS` trong `equipment/battle_weapon_art.gd`: `style`, `size`, `color`.
3. Món `kind: "weapon"` trong nhóm `weapon` của `equipment/catalog.json`. Sao một vũ khí gần vai trò nhất làm khuôn rồi đổi:
   - `item_id`, `weapon_id`, `appearance_id` (dạng `weapon_<id>`), `name`, `description`.
   - `attributes` (`attack`, `defence`, `agility`, `luck`) theo ngân sách bốn thuộc tính.
   - `combat`: `id`, `angles`, `damage`, `crater`, `pow`, `shots`, `pierce`.
   - Cách đeo: `mount` (`pack`, `pouch`, `long`…), `tilt`, `carry_size`.
4. Miệng nòng và tay nắm theo [quy tắc vai áo và vũ khí](../../../design/avatar-layering-and-animation.md#quy-tắc-vai-áo-và-vũ-khí). Đạn bắn ra từ miệng nòng đã duyệt.
5. Chỉnh điểm đeo, đường rút, tay cầm và tay đỡ trong trận bằng [công cụ kéo thả](../../../workflow/weapon-fit-editor.md); kết quả lưu ở `equipment/weapon_fit.json`. Không đoán số rồi chụp lại.
6. Tăng `catalog_revision`.

> **Pow biến hình trong code.** Trận đổi Pow ở số liệu (`pow`, `shots`, `pierce`), phóng to đạn Pháo, Sấm Sét (`beam_shot`, `beam_trail`) và cho phép một vũ khí đổi **đạn** khi bật Nộ (Lựu Đạn: bom → ngư lôi trong `arena.gd`). Lựu Đạn thành thần công, bom thường và ngư lôi Pow (`WeaponArt.bomb`, `WeaponArt.torpedo`, cờ `one_hand` và `pivot` trong `ITEMS`). Đổi **vũ khí cầm tay** khi bật Nộ chưa có, cần thêm mã ở `battle_avatar.gd`.

## Nghiệm thu

- `tests/ui_smoke_client.gd` (chỉ số mọi vũ khí ở Phòng) và `tests/ui_smoke_battle.gd --fixed-fps 60` đạt.
- Chạy `tests/match_rules_items.gd` khi đổi `combat` hoặc bán kính hố.
- Xem ngắm, bắn, bò và hai hướng ở 960×540 và 640×360. Kiểm tay gần bám báng, tay xa khuất ở góc ngang và tay áo đổi đúng theo trang phục. Đo vùng che mặt (chấp nhận nếu tư thế cầm hợp lý, xem A1) và kiểm điểm đạn rời nòng theo concept đã duyệt.
