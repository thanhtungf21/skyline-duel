# Brief: concept avatar Set Idol Sân Khấu và Set Chiến Tướng (SD-11)

Thiết kế: [docs/design/set-idol-va-chien-tuong.md](../../../docs/design/set-idol-va-chien-tuong.md). Hai Set mới thay Set Phi công.

**Chỉ avatar chính diện.** Không vẽ bản trận, không vẽ đầu nhìn ngang. Hình trận làm ở đợt 2, sau khi MB-23 chốt skeleton trận.

**Chỉ cổng A.** Không sửa `art/`, `equipment/`, `ui/`, `battle/`, `tests/`, `docs/`. Mọi kết quả ghi vào `captures/2026-12-18/set-idol-chien-tuong/out/`. Trình xong cổng A thì **dừng**, chờ người dùng duyệt. Cổng B có brief riêng sau.

**Làm từng Set.** Idol Sân Khấu đã qua cổng A (người dùng duyệt 2026-12-18, chọn phương án 1 · cầm micro; tờ `ghep-nam.png` của Idol là thừa, bỏ qua). Tiếp theo: Chiến Tướng. Lấy Idol làm mẫu về nét, tô, cách tách lớp và bộ tờ.

## 0. Cơ chế loại món: Set

Theo `docs/skills/skyline-equipment-art/co-che-loai-mon.md`: Set là một nhân vật trọn vẹn, không tháo lẻ. Không đổi theo giới người chơi: chỉ trình bản ghép đúng giới của Set. Hình trận là bộ sprite riêng theo concept, làm ở đợt 2. Mục 2 dưới mô tả cách tách lớp đã dùng cho Idol; Set được vẽ tự do, không bắt buộc giữ đầu NV0e.

## 1. Đọc trước

- `docs/design/chibi-v2-quy-chuan.md`: khung tranh, mốc, đốt chi, nét, ngưỡng chi tiết, neo đầu, thứ tự lớp, mục 7. **Đây là luật chính.**
- `docs/design/chibi-v2.md`, mục "Quyết định đã chốt": luật Set.
- `docs/workflow/asset-requests.md`: hai cổng duyệt.
- `captures/2026-12-18/chibi-v2-rework/BRIEF.md`: đợt vẽ lại gần nhất, cùng khung và cách tách lớp.

## 2. Set là gì

Set là ngoại hình trọn bộ. Người chơi mặc một Set thì avatar luôn đẹp và đồng bộ, dù bên dưới đang mặc Áo, Nón, Tóc, Kính nào để lấy chỉ số.

Cách game vẽ một Set (`equipment/nv1_avatar.gd`, `layers()`):

- Set thay ô Áo, Tóc, Nón của người chơi và ẩn Kính.
- Set là nhân vật trọn vẹn, **không đổi theo khung người chơi**: Idol luôn là nhân vật nữ, Chiến Tướng luôn là nhân vật nam, kể cả khi tài khoản thuộc giới kia. Không trình bản ghép lên khung giới còn lại.
- Set **không bị giới hạn vùng đầu** (quy chuẩn mục 2.4): Áo, tóc, nón, đạo cụ được lấn đầu tự do.

Vì vậy mỗi Set vẽ ba lớp, trên canvas **1200 × 1800**, nền trong suốt, **tọa độ nguồn V3** (sọ y200, cằm y702 nam / y701 nữ, ổ cổ (600, 751), đế y1560). Không tự dời đầu theo hướng A; kịch bản xuất làm việc đó.

| Lớp | Tên tệp | Nằm ở | Nội dung |
| --- | --- | --- | --- |
| Đầu sau | `dau-sau.png` | Sau Áo | Tóc sau, phần sau mũ trụ, lòng nón |
| Áo | `ao.png` | Giữa | Toàn bộ trang phục từ cổ xuống, giày, đạo cụ cầm. Có đoạn cổ dài ít nhất 18 px khuất sau cằm |
| Đầu trước | `dau-truoc.png` | Trên mặt, mắt | Tóc mái, tóc mai, mũ, tai nghe, tua mũ. Không che cửa sổ mắt của **cả hai** khung |

Nếu tóc hay nón che đỉnh sọ trọc, vẽ thêm `mat-na-toc.png` (alpha) để cắt tóc nền của khung, như Mũ Phi công ở R2.

## 3. Nguồn

| Tệp | Dùng làm |
| --- | --- |
| `captures/2026-12-17/chibi-v2/out/nv0e-v3/` | Bộ mặc định NV0e V3: đầu trọc, mặt, mắt, mày, tóc, thân. Chồng lớp 1:1 |
| `captures/2026-12-17/chibi-v2/out/nv0e-v3/ghep-lai-nu.png`, `ghep-lai-nam.png` | Ảnh ghép mặc định để so |
| `captures/2026-12-17/chibi-v2/out/sk1/skeleton-avatar.json` | Khớp và độ dài xương khi tạo dáng |
| `captures/2026-12-17/chibi-v2/out/nv1/` | Món NV1 đã duyệt: mẫu nét, tô, tách lớp. Áo Cổ động viên là mẫu đạo cụ lấn đầu |
| `captures/2026-12-18/chibi-v2-rework/out/r1/shirt_pilot/` | Áo Phi công vẽ lại: mẫu Áo trọn thân chibi v2 |

Chỉ dùng ảnh của dự án làm ảnh đính kèm. Không đưa ảnh idol thật, ảnh phim, game hay `tham-chieu/` vào ImageGen.

## 4. Món

### 4.1. Set Idol Sân Khấu · `set_stage_idol`

| Mục | Nội dung |
| --- | --- |
| Thiết kế cho | **Nữ**, vẽ trên thân NV0e nữ |
| Ý tưởng | Nữ thần tượng nhạc pop đang biểu diễn trên sân khấu. Thiết kế gốc: không giống thành viên, nhóm, MV hay trang phục lưu diễn thật nào. Không chữ Hàn, không chữ, không logo hay tên hãng |
| Tóc | Tóc dài ngang lưng, mái lệch, nhuộm bạch kim ánh tím pastel. Một bên buộc nửa đầu bằng nơ nhỏ. Tách tóc sau vai (`dau-sau`) và lọn trước vai (`dau-truoc`) |
| Đầu | Tai nghe kèm micro cài má (headset) màu bạc, vòng qua đỉnh đầu, micro tới góc miệng. Là dấu hiệu nhận ra Set khi thu nhỏ |
| Áo | Áo khoác sân khấu ngắn ngang eo, vai độn, trắng ngà viền vàng, đính kim sa theo mảng lớn (không chấm nhỏ lặp). Áo trong đen. Váy xếp ly ngắn đen sọc bạc, tất cao đen, bốt đế dày trắng |
| Dáng | Đứng, một tay chống hông, tay kia cầm micro hoặc chỉ tay lên trời (xem 4.3) |
| Bảng màu | Trắng ngà, đen, bạc, tím pastel, điểm vàng. Tối đa 3 màu chính |
| Gợi ý trận (chỉ ghi, chưa vẽ) | Mái tóc bạch kim, headset, áo trắng vai độn |

### 4.2. Set Chiến Tướng · `set_war_general`

| Mục | Nội dung |
| --- | --- |
| Thiết kế cho | **Nam**, vẽ trên thân NV0e nam |
| Ý tưởng | Đại tướng thời Trung Hoa cổ, giáp vảy và áo choàng. Thiết kế gốc: không dựa trên nhân vật lịch sử hay văn học cụ thể (Quan Vũ, Lữ Bố, Triệu Vân…), không giống tạo hình của game hay phim có sẵn. Không chữ Hán, không cờ hiệu, không chữ |
| Đầu | Mũ trụ đồng, chóp nhọn gắn tua đỏ, hai tấm che tai, vành trên mày. Tóc đen buộc gọn, lộ một ít dưới mũ. Mũ cắt hết tóc nền của khung (vẽ `mat-na-toc.png`) |
| Áo | Áo bào đỏ thẫm, giáp vảy ánh đồng phủ ngực và bụng theo mảng lớn. Hộ tâm kính tròn trước ngực. Giáp vai hình đầu thú cách điệu. Đai lưng đồng. Váy giáp chia mảnh, ủng đen viền đồng |
| Áo choàng | Đỏ thẫm, **ngắn tới thắt lưng**, nhìn chính diện chỉ thấy hai mép sau vai. Vũ khí trong trận đeo sau lưng nên áo choàng không được dài (bài học Set Nhẫn Giả Gió) |
| Dáng | Đứng vững, hai chân dạng nhẹ, một tay đặt chuôi kiếm ở hông hoặc cầm thương dựng đứng (xem 4.3) |
| Bảng màu | Đỏ thẫm, đồng, đen, điểm vàng. Tối đa 3 màu chính |
| Gợi ý trận (chỉ ghi, chưa vẽ) | Mũ trụ có tua đỏ, giáp đồng, mép áo choàng đỏ |

### 4.3. Đạo cụ cầm (người dùng chọn ở cổng A)

Đạo cụ chỉ trang trí avatar, vẽ chung lớp `ao.png`. Trong trận tay cầm vũ khí ở ô Vũ khí. Mỗi Set trình **hai phương án**:

| Set | Phương án 1 | Phương án 2 |
| --- | --- | --- |
| Idol | Cầm micro cầm tay, tay kia chống hông | Không đạo cụ, một tay chỉ lên trời |
| Chiến Tướng | Cầm thương cán đỏ dựng đứng cạnh người, mũi thương cao quá đầu | Không thương, tay đặt chuôi kiếm đeo hông |

## 5. Cổng A · Concept (`out/<item_id>/concept/`)

| Tờ | Nội dung |
| --- | --- |
| `dau-sau.png`, `ao.png`, `dau-truoc.png` (và `mat-na-toc.png` nếu có) | Ba lớp nguồn 1200 × 1800, nền trong suốt, tọa độ V3, phương án 1 |
| `ghep-<giới thiết kế>.png` | Ba lớp chồng 1:1 lên NV0e V3 của giới thiết kế, đủ mặt, mắt, mày. Đây là tờ chính để duyệt |
| `dao-cu.png` | Hai phương án đạo cụ ở mục 4.3 đặt cạnh nhau, ghép đủ đầu |
| `so-voi-bo-mac-dinh.png` | Set đặt cạnh bộ mặc định cùng giới và Set Idol đã duyệt, cùng cỡ và cùng đế |
| `hop-va-neo.png` | Mặt nạ alpha ≥128 của từng lớp, vẽ đè hộp Áo (20, 716, 1160, 1024), vùng đầu (310, 175, 580, 551), ổ cổ, cửa sổ mắt hai khung (quy chuẩn 5.2) bằng script PIL. Set được lấn vùng đầu; tờ này để thấy phần lấn và kiểm mắt không bị che |
| `thu-nho.png` | Thu về 1/12 (960) và 1/18 (640) theo nearest, trên nền Túi hoặc nền xám trung tính, cạnh bộ mặc định cùng cỡ |

Yêu cầu chung:

- Nét và tô như NV0e: nét nâu sẫm theo vật liệu, cel hai đến ba tông, viền ngoài đậm hơn nét trong. Số đo theo mục 3 của quy chuẩn. Ánh sáng từ trên trái.
- Đầu khóa chặt: không co giãn, không xoay, không dời đầu. Lớp đầu và neo trùng V3 theo từng pixel.
- Độ dài đốt chi theo quy chuẩn mục 2.2, lệch ≤12 px. Đồ dày (giáp, áo độn vai) phồng ra ngoài thân, không bó vào.
- Chi tiết nhận ra ≥54 px, khoảng hở giữa mảng màu ≥36 px (quy chuẩn mục 4). Kim sa và vảy giáp vẽ theo mảng lớn.
- Không chữ, không logo thật. Nhãn, thước, tọa độ vẽ bằng script, không để AI vẽ chữ số.
- Đo nét bằng `python3 tools/measure_line_width.py <png>`, ghi bảng số vào ghi chú.
- Ghi prompt ImageGen đã dùng vào `out/PROMPTS.md`.

Khóa phong cách dán vào mọi prompt ImageGen:

```text
Chibi game avatar, big head small body, front view, matching the attached NV0e V3 default character exactly:
same head, face, eyes, line weight and proportions. Dark brown outlines that follow the material, thicker outer
outline than inner lines, flat cel shading with two to three tones, light from the upper left, medium saturation.
Paint only on the supplied 1200x1800 canvas, keep the head and every head pixel unchanged.
No text, no letters, no logos, no real-world insignia, no cast shadow on the background, no loose light effects.
Solid #00ff00 background for keying; never use that green on the character.
Original design: must not resemble any real person, idol group, film, or existing game character.
```

Trình xong thì **dừng**. Ghi `out/<item_id>/concept/GHI-CHU-CONG-A.md`: các tờ, bảng đo nét, chỗ lấn đầu, chỗ lệch quy chuẩn, và điểm người dùng cần chọn (đạo cụ, màu, chi tiết).

## 6. Kiểm trước khi trình

- Ba lớp nguồn đúng 1200 × 1800, nền trong suốt, không lem xanh ở viền.
- Chồng 1:1 lên NV0e V3 không lệch đầu.
- Cửa sổ mắt của khung giới thiết kế không bị tóc, tai nghe hay vành mũ che.
- Đế y1560 ± 2 px.
- Áo choàng Chiến Tướng không xuống quá thắt lưng ở mặt sau.
- Thu về 640 vẫn nhận ra: Idol nhờ tóc bạch kim, headset, áo trắng; Chiến Tướng nhờ mũ tua đỏ, giáp đồng.
