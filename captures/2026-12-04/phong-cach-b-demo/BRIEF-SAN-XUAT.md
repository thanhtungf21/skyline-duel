# Brief cho Codex: sản xuất bộ Phi công phong cách B

Người dùng đã duyệt phong cách B qua demo trong `out/`. Đợt này vẽ các lớp tách để ghép vào rig Godot. **Không sửa `art/`, `equipment/` hay code.** Ghi ảnh vào `san-xuat/` trong thư mục này. Claude sẽ tách lớp, đo mốc và ghép thử.

Chỉ làm bộ **Phi công nam**. Giữ đúng khối phong cách trong `out/PROMPTS.md` (viền `#17284b`, áo `#168a9b` / `#126176`, viền lông `#ffedbf`, bóng một bậc, không vân).

## Trạng thái sau lượt 1 (Claude nghiệm thu 2026-12-04)

| Ảnh | Trạng thái | Việc lượt 2 |
| --- | --- | --- |
| B1 | Xong | Không vẽ |
| B3a | **Xong.** Claude căn `nhap/B3a-lan-1.png` về B1, chỉ lấy vùng mặt → `san-xuat/B3a-mat-nham.png` | Không vẽ |
| A1 | Chưa đạt: khung nằm dài dẹt, hai khung bò gù cao, cổ và hông lệch giữa các khung | Vẽ lại theo mục A |
| A2 | Chưa đạt: thân không có cổ da, to hơn thân A1 | Vẽ lại sau A1, đưa A1 làm tham chiếu |
| B2 | Chưa đạt: lông mày giận, miệng há, khác mặt B1 | Vẽ lại theo mục B |
| B3b, B3c, C1–C4 | Chưa làm | Làm theo mục B3 và C |

**Không cần giữ khung ảnh khi sửa nữa.** Công cụ tạo ảnh không giữ được khung 1479×1464 khi sửa. Claude căn ảnh sửa về ma-nơ-canh bằng `tools/align_to_mannequin.py` (dò tỉ lệ và vị trí trên phần không đổi), rồi lấy đúng vùng đổi. Quầng mờ quanh hình và lề cũng do Claude xử lý. Codex chỉ cần giữ **hình đầu và các phần không được đổi** (sọ, tai, viền, cằm, mặt khi thêm tóc) giống ảnh gốc, vì công cụ dùng chúng để căn. Nếu công cụ báo lệch quá ngưỡng, Claude sẽ yêu cầu sinh lại.

## Bốn điểm sửa từ lượt duyệt demo

1. **Cùng tỉ lệ giữa các khung.** Các dáng trong trận sinh **trong cùng một ảnh**, không sinh rời, để giữ cùng cỡ thân và độ dày nét.
2. **Không đưa vũ khí vào ảnh thân.** Cannon là lớp riêng (`out/05-cannon.png` đã duyệt).
3. **Mặt thống nhất.** Chỉ có một đầu, lấy theo `out/08-dau-tron.png` (mắt to, có đốm sáng, má hồng). Bản dùng làm ma-nơ-canh là `san-xuat/B1-dau-ngang.png`.
4. **Tóc phủ kín và mũ chừa mái.** Xem phần C.

## A. Thân trong trận, nhìn ngang quay phải

Tham chiếu bố cục: `../../../art/equipment/profile/atlas-ao.png` (hàng trên) và `atlas-cam-vu-khi.png` (hàng trên). Tham chiếu nét và màu: `out/03-bo-a-ngang.png`, `out/04-nam-ban-ngang.png`.

| Tệp | Nội dung |
| --- | --- |
| `san-xuat/A1-than-dat.png` | **Một ảnh ba khung**, trái sang phải: nằm chờ, bò A, bò B. Thân **không đầu**, có cổ da ngắn và cổ áo lông như atlas cũ. Ba khung **dùng cùng một thân**: cùng dài, cùng dày, chỉ đổi tay, chân và độ nhấc ngực (tối đa khoảng 10% chiều cao thân). Khoảng cách cổ tới hông bằng nhau giữa ba khung; cổ cao gần bằng nhau. Không khung nào dẹt dài hay gù cao hơn hẳn khung khác. Chung một đường sàn. Hai tay chống đất theo nhịp bò như atlas cũ. Không vũ khí, không dây đeo súng |
| `san-xuat/A2-than-cam.png` | Làm **sau khi A1 đạt**, đưa `A1-than-dat.png` làm ảnh tham chiếu cỡ. **Một ảnh ba mảnh**, trái sang phải: thân nằm cầm súng **không đầu, không tay**, có **cổ da ngắn và cổ áo lông giống A1** (không để lỗ cổ trống); bắp tay (vai tới khuỷu, có cổ tay áo lông); cẳng tay kèm nắm đấm. Thân dài và dày bằng thân khung nằm chờ của A1 |

Yêu cầu chung cho A1 và A2: nền trong suốt thật, giữa các khung để trống rộng, không chạm nhau. Thân tròn, chân ngắn như demo. Không quầng sáng hay bóng mờ quanh hình.

Mẫu prompt cho A1:

```text
References show the approved style and proportions. Produce ONE horizontal sprite sheet with THREE
separated headless bodies, left to right: prone idle, crawl A, crawl B, strict side view facing right.
All three use the SAME torso: identical length and thickness; only the arms, legs and a slight chest
lift (at most 10% of torso height) change. Neck-to-hip distance and neck height match across frames;
no frame is flatter, longer or more hunched than the others. Each has a short skin neck and a cream
fur collar, round body, short legs, hands braced on the ground in crawl rhythm. Common ground line,
wide transparent gaps. No head, weapon, strap, glow or soft shadow.
```

## B. Đầu

| Tệp | Nội dung |
| --- | --- |
| `san-xuat/B1-dau-ngang.png` | **Đã có sẵn, không vẽ.** Claude nới khung `out/08-dau-tron.png` thành 1479×1464, đầu giữ nguyên từng pixel, lề trong suốt bằng nửa chiều cao đầu mỗi phía |
| `san-xuat/B2-dau-chinh-dien.png` | Đầu trọc nhìn thẳng, cùng nét và **cùng nét mặt hiền** với B1 và `out/01-dung-chinh-dien.png`: hai mắt to có đốm sáng, **lông mày cong nhẹ thả lỏng** (không nhíu, không xếch), **miệng cười nhỏ khép** như B1 (không há), má hồng, hai tai, kết thúc ở cằm. Không tóc, không mũ, không quầng sáng. Lề do Claude nới, Codex không cần lo |

### B3. Bộ mặt nhìn ngang

Code chọn mặt theo trạng thái: thường, chớp mắt mỗi 3–4 giây, khóc sau khi trúng đòn, buồn khi thấp máu. Cả bốn mặt dùng chung một đầu, nên **sửa trên `san-xuat/B1-dau-ngang.png`** (chế độ edit). Chỉ đổi vùng mắt, lông mày, miệng và má. Sọ, tai, viền và cằm giữ như gốc. Khung ảnh và vị trí được phép đổi: Claude căn về B1 và chỉ lấy vùng mặt.

| Tệp | Nội dung |
| --- | --- |
| `san-xuat/B3a-mat-nham.png` | **Xong, không vẽ.** Chớp mắt: mắt nhắm thành một đường cong, má hồng giữ nguyên, miệng như gốc |
| `san-xuat/B3b-mat-khoc.png` | Trúng đòn: mắt nhắm chặt hình "›", lông mày nhíu, miệng há mếu, một dòng nước mắt xanh nhạt chảy từ khóe mắt xuống má. Giọt nước mắt nằm trong viền đầu, không bắn ra ngoài |
| `san-xuat/B3c-mat-buon.png` | Thấp máu: mắt mở nhưng mí trên sụp, lông mày xếch lên giữa, miệng cong xuống, một giọt mồ hôi ở thái dương |

Vùng mặt (mắt, lông mày, miệng, nước mắt) phải nằm **dưới đường chân mày của mái tóc** ở phần C. Như vậy khi đội tóc hoặc mũ, mái không che mặt và đổi mặt không phải vẽ lại tóc.

Mẫu prompt cho B3b (B3c đổi câu mô tả nét mặt):

```text
Edit Image 1 only by changing the facial expression to crying from a hit. Keep the skull shape, ear,
outline, chin and cheeks exactly as in Image 1. Eyes squeezed shut as a bold ">" shape,
brows knitted, mouth open in a wobbly wail, one pale-blue tear stream running from the eye corner
down the cheek, staying inside the head outline. Same deep navy (#17284b) outline, flat colors,
transparent background.
```

## C. Tóc và mũ: vẽ chồng lên đầu

Bản demo lỗi vì tóc vẽ rời: tóc chỉ là mảng trên đỉnh, sau gáy hói, khi ghép bị lệch ra trước. Lần này **sửa trên ảnh đầu** B1/B2 (chế độ edit). Đầu trọc là ma-nơ-canh theo `docs/design/body-size-chuan.md`: tóc xù hay mũ cao được tràn vào lề, nhưng không chạm mép ảnh. Khung ảnh được phép đổi. Claude căn ảnh về đầu trọc theo **mặt, tai và cằm**, nên mặt dưới chân mày, tai (C1, C3) và cằm phải giữ y như ảnh gốc. Sau đó Claude tách lớp tóc, mũ và vùng che.

| Tệp | Ảnh đưa vào | Nội dung |
| --- | --- | --- |
| `san-xuat/C1-dau-ngang-toc.png` | `san-xuat/B1-dau-ngang.png` | Thêm tóc nâu hạt dẻ. Giữ nguyên đầu, mặt, tai, viền, khung ảnh và vị trí |
| `san-xuat/C2-dau-ngang-toc-mu.png` | `san-xuat/C1-dau-ngang-toc.png` | Thêm mũ phi công. Giữ nguyên mọi thứ khác |
| `san-xuat/C3-dau-chinh-dien-toc.png` | `san-xuat/B2-dau-chinh-dien.png` | Như C1, nhìn thẳng |
| `san-xuat/C4-dau-chinh-dien-toc-mu.png` | `san-xuat/C3-dau-chinh-dien-toc.png` | Như C2, nhìn thẳng |

**Tóc phải:**
- Phủ **kín cả sọ** từ trán tới gáy. Sau đầu phủ xuống ngang dái tai và chân gáy, không lộ da đầu ở bất kỳ góc nào.
- Ôm sát đường cong sọ, dày đều khoảng 6–8% chiều cao đầu. Không dựng chóp cao, không xòe ra trước trán.
- Mái phủ trán tới ngang chân mày, đuôi mái chỉ hơi vượt mép trán. Vài lọn ngắn ở thái dương và gáy.
- Không phủ xuống dưới đường chân mày, để vùng mắt và miệng ở B3 luôn trống.
- Tai lộ ra hoàn toàn. Viền tóc trùm lên viền sọ, không để viền đầu cũ lộ qua.

**Mũ phải:**
- Ôm đầu đã có tóc. Vành lông kem nằm **cao hơn chân mày một dải**, để một dải mái tóc lộ dưới vành như `out/02`–`04`.
- Ốp tai tròn che tai, có một nút vàng.
- Kính bay như `out/06-mu-phi-cong.png`: tròng gần lớn ở trán trên bên phải, tròng xa nhỏ ở mép phải.
- Phía sau mũ phủ hết tóc sau đầu, chỉ vài lọn gáy lộ dưới mép mũ.

Mẫu prompt cho C1:

```text
Edit Image 1 only by adding hair. Keep the head shape, face, ear, outline and chin exactly as in Image 1.
Add a chestnut-brown chibi hairstyle that covers the entire cranium from forehead to nape,
hugging the skull curve with an even thickness (about 7% of head height). The back of the head
is fully covered down to the earlobe line and nape; no bald skin anywhere. Fringe covers the
forehead down to the brow, ending just past the brow line, not pushed forward. A few short locks at
the temple and nape. The ear stays fully visible. Same rounded deep navy (#17284b) outline,
one cel-shadow step, one small highlight, flat clean colors, transparent background.
The hair stays inside the image with clear space to every edge. No glow or soft shadow.
```

Mẫu prompt cho C2:

```text
Edit Image 1 only by adding a brown leather aviator cap. Keep the face, chin and hair fringe exactly
as in Image 1. The cap fits over the hair; its cream shearling rim sits one band above the brow
so a strip of fringe shows below it. A round ear flap with one gold stud covers the ear. Blue flight
goggles in thick gold rings sit on the upper front of the cap: large near lens high on the forehead,
small far lens at the right edge. The back of the cap covers the back hair; only a few nape locks
show below its edge. Same outline, shading and transparent background.
The cap stays inside the image with clear space to every edge. No glow or soft shadow.
```

## D. Vũ khí

Cannon dùng `out/05-cannon.png`, không vẽ lại.

## Bàn giao

Ghi prompt thật đã dùng vào `san-xuat/PROMPTS.md`. Ảnh B3 và C giữ nguyên cỡ công cụ trả về, không co giãn hay cắt tay. Ảnh chưa đạt để vào `san-xuat/nhap/`, ghi lý do trong `PROMPTS.md`. Báo khi xong để Claude tách lớp tóc, mũ và vùng mặt B3, đo mốc cổ, vai, khuỷu, đế giày và ghép thử trong Godot.
