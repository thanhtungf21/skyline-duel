# SD-11 · Phi Tiêu · A2 · Cơ chế (dáng B Cánh liềm)

**Chờ duyệt A2.** Bắn thường rút một kunai từ dây đeo và ném một tay. Pow gỡ shuriken lớn khỏi lưng, xoay chậm trên tay rồi ném thành **một** đạn xoay. Vệt xé gió trắng cho kunai, trắng ngả vàng nhẹ cho shuriken. [Brief A2](../../BRIEF-A2.md) · [Duyệt A1](../a1/DUYET.md)

| Tờ duyệt | Nội dung |
| --- | --- |
| [Vũ khí và tư thế P2](phi-tieu-vu-khi.png) | Hai vật đứng riêng, đứng đeo, bò đeo, cầm kunai, cầm Pow, hai hướng, mốc đeo, nắm, nhả, khung 960×540 và 640×360. |
| [Đạn và vệt xé gió](phi-tieu-dan.png) | Kunai và shuriken ×6, bốn pha xoay, tám bước 25 Hz, bảng tốc độ xoay, hai hướng bay, khung 640×360. |
| [Chạm và hố](phi-tieu-no-ho.png) | Chớp xẹt, vết chém V (thường) và X (Pow), bụi, khói, hố trên nền Bến Mây render bằng Godot, vòng bán kính. |
| [Nhịp thao tác](phi-tieu-pow.png) | Đeo, rút hoặc gỡ, giữ lực, nhả, bay, chạm, hố cho thường và Pow, kèm nhịp đề xuất. |

## Cách dựng (nói rõ để duyệt đúng)

- **Không có ảnh AI mới trong A2.** Sprite kunai và shuriken là bản B đã duyệt ở A1. Môi trường này không có công cụ sinh ảnh, nên bốn khung chạm cũng vẽ bằng Pillow thay vì ImageGen. Vì vậy vết chạm, vệt và chớp là **bản phác theo luật hình**, chưa phải tài sản cuối. Nếu muốn nét tay cho khung chạm, đưa prompt ở [PROMPTS.md](../PROMPTS.md) cho ImageGen, giữ nguyên bảng màu dưới đây.
- Nền, mặt đất và hố là bản **render Godot thật** ([chup-nen.gd](chup-nen.gd)): hố tròn bán kính 18, tầm sát thương 82, cả thường và Pow.
- Tờ ghép bằng [dung-a2.py](dung-a2.py), dùng lại hàm dựng nhân vật và dáng cầm P2 của A1. Chạy `python3 -I captures/2026-12-11/vu-khi-phi-tieu-kunai/out/a2/dung-a2.py` từ gốc repo.

## Điểm cầm, đeo và cỡ

- **Khung P2.** Tâm nắm (18,19; −8,19), điểm nhả (31; −17) từ chân ở lưới 960×540. Khi quay trái đổi dấu X. Vật cầm giữ góc cố định, không xoay theo góc ngắm.
- **Cỡ.** Shuriken đeo và cầm **20 px** (0,6 H), như mặc định đã ghi ở A1. Cỡ bay: kunai 14 px (0,42 H), shuriken 25 px (0,76 H, to hơn cỡ đeo ~1,25 lần). Ở 640×360 là 9 px và 17 px.
- **Đeo.** Shuriken buộc sau lưng ở (−12; −22) khi đứng và (−16; −13) khi bò. Kunai cài vào dây đeo, thấy một chuôi vòng.
- **Chiều cong.** Mũi cánh dẫn đầu khi quay thuận chiều kim đồng hồ. Bay phải dùng sprite gốc, bay trái **lật sprite và quay ngược chiều**, nên mũi cánh luôn dẫn đầu. Quy ước này thay cho câu "không lật theo hướng quay mặt" trong brief A2, vì lật sprite mà giữ chiều quay sẽ cho mũi đi sau.
- **Tay.** Tờ vẽ nắm bầu tròn tại tâm nắm P2. Cẳng tay, vai và nhịp tay do rig thật ở cổng B. Tư thế đứng đeo là bản ghép thân chính diện với đầu ngang (bộ ma-nơ-canh chuẩn chưa có thân ngang đứng), cần kiểm lại ở cổng B.

### Vùng giao với thân và đầu (px², phải = trái)

Đo bằng giao alpha ≥128 của vật chính (không tính dây và kunai phụ), mỗi ô là thân/đầu.

| Tư thế | 960×540 | 640×360 | ×4 |
| --- | ---: | ---: | ---: |
| Đứng đeo | 9 / 18 | 4 / 11 | 162 / 354 |
| Bò đeo | 32 / 24 | 19 / 5 | 573 / 313 |
| Cầm kunai | 27 / 0 | 10 / 0 | 436 / 0 |
| Cầm Pow | 26 / 28 | 9 / 7 | 442 / 490 |

So với A1 (shuriken đeo 25 px): đứng đeo giảm 17/53 xuống 9/18, bò đeo giảm 64/52 xuống 32/24. Cầm Pow giảm 24/51 xuống 26/28 (đầu) vì cỡ cầm nay 20 px. Cầm kunai giữ vị trí nắm giữa thân kunai (21 trong A1 dùng điểm nắm gần đuôi).

## Xoay và vệt xé gió

- **Tốc độ xoay đề xuất: 2,5 vòng/giây**, quay thuận chiều kim đồng hồ khi bay phải. Hình bốn cánh lặp mỗi 90°, nên một bước phải nhỏ hơn 45° để mắt không đọc ngược. Ở nhịp luật 25 Hz, 2,5 vòng/s là 36° mỗi bước (dư 9°). Ở 60 khung/s là 15° mỗi khung. Quá 3,1 vòng/s thì bắt đầu sát ngưỡng, 4 vòng/s đã đọc ngược.
- **Góc xoay tính theo thời gian hiển thị**, không theo bước luật 25 Hz. Đạn Lựu Đạn hiện xoay 12 rad/s (~1,9 vòng/s), nên đây là tốc độ gần với món có sẵn.
- **Kunai.** Không xoay, mũi theo tiếp tuyến đường bay. Vệt lõi trắng `#ffffff` nhọn dần dài ~46 đơn vị lưới, ba sợi gió `#eaf4ff` ngắn song song.
- **Shuriken.** Lõi vệt `#fff3c4` dày bằng ~1,15 bán kính shuriken và lõi trắng `#ffffff` mảnh bên trong. Bốn cung xoáy kéo từ bốn mũi cánh về phía ngược chiều quay (quét ~70°, mờ dần).
- **Chớp phóng.** Một nét xẹt trắng dọc hướng ném cộng hai nét phụ `#fff3c4`, thay chớp ba tia chung.
- **Đọc ở 640×360.** Kunai chỉ còn dáng dài và tương phản cán đỏ với lưỡi sáng, khía và lỗ vòng không thấy. Vệt trắng vẫn tách khỏi nền mây và nền mái.

## Chạm

| | Thường · kunai | Pow · shuriken |
| --- | --- | --- |
| Chớp | Sáu tia trắng ngắn, lõi `#fff3c4` | Chín tia, lõi lớn hơn |
| Vết chém | Chữ V trắng viền `#fff3c4` | Chữ X, nét dày hơn |
| Bụi | Hạt `#ddab79` (màu bụi có sẵn `IMPACT_DUST`) | Nhiều hạt, văng cao hơn |
| Khói | Ba cụm trắng ngà tan nhanh | Năm cụm, to hơn |
| Thời lượng đề xuất | 0,40 s | 0,55 s |
| Hố | Tròn, bán kính 18 | Tròn, bán kính 18 (không đổi) |

Mục tiêu đứng cách điểm chạm 15 px, trong tầm 82, không rơi vì hố nhỏ.

## Nhịp (giây, đề xuất)

| Pha | Thường | Pow |
| --- | ---: | ---: |
| Rút hoặc gỡ | 0,14 | 0,22 |
| Xoay chậm trên tay | — | 0,25 |
| Giữ lực | theo người chơi | theo người chơi |
| Ra đòn | 0,10 | 0,10 |
| Thu | 0,18 | 0,22 (đeo lại) |

Nhịp chung hiện tại là rút 0,20, ra đòn 0,10, thu 0,20. Thường nhanh hơn một chút vì Phi Tiêu là vũ khí Nhanh 275. Thời điểm phóng vẫn do luật quyết định.

## Số liệu trước và sau

| Trường | Trước A2 | Sau A2 |
| --- | ---: | ---: |
| Công / Thủ / Nhanh / May | 66 / 33 / 275 / 44 | 66 / 33 / 275 / 44 |
| Góc | 15–64° | 15–64° |
| Sát thương gốc | 220 | 220 |
| Hệ số Pow | 1,38 | 1,38 |
| Viên Pow / độ xòe Pow | 1 / 0° | 1 / 0° |
| Xuyên giáp | 0 | 0 |
| Bán kính hố thường / Pow | 18 / 18 | 18 / 18 |

## Việc phải làm khi tích hợp (chỉ liệt kê, A2 chưa làm)

1. **Pow đổi đạn và vật cầm** cho `dart`, như Lựu Đạn (bom thành ngư lôi): thêm nhánh ở `battle_weapon_art.gd` (`projectile`, `shot`) và cờ `one_hand`, `pivot` trong `ITEMS`. Đổi vật **cầm** khi bật Nộ chưa có, cần mã ở `battle_avatar.gd`.
2. **Truyền `spin`** cho đạn Phi Tiêu Pow. Hiện `arena.gd` chỉ truyền cho Lựu Đạn (`round_age * 12`). Cần góc theo thời gian hiển thị và đảo dấu khi bay trái.
3. **Nhánh vệt riêng** cho `dart`, thay `flight_trail` chung: vệt kunai nhọn dần và bốn cung xoáy của shuriken.
4. **Chớp phóng** và **vết chạm** riêng, thay ba tia và dấu cộng nhỏ.
5. **Chuyển `hold`** từ `launch: "fixed"` sang ném tay có `back_mount`, `launch_point` (31; −17), kèm công cụ `weapon-fit-editor`.
6. **Sprite đeo** thay `art/equipment/arsenal/dart.png` (bao tím) bằng shuriken B, cập nhật `ITEMS.dart` (`style`, `size`, `color`), tăng `catalog_revision`.
7. Ảnh `art/` bật `mipmaps/generate=true` và kiểm viền ~1,5 px theo [quy trình](../../../../../docs/workflow/asset-requests.md).

## Câu hỏi cần bạn chọn

1. Duyệt tốc độ xoay **2,5 vòng/giây**, hay muốn chậm hơn (2 vòng/giây) cho nhẹ mắt?
2. Duyệt quy ước **lật sprite khi bay trái** (mũi cánh luôn dẫn đầu) thay vì giữ nguyên sprite?
3. Khung chạm hiện là bản vẽ bằng Pillow. Giữ làm chuẩn hình, hay cần tôi tạo ảnh ImageGen khi có công cụ?
4. Shuriken đeo 20 px, bay 25 px. Giữ, hay đeo và bay cùng 20 px?

## Đã duyệt (2026-12-11)

Người dùng duyệt A2 và chuyển sang cổng B. Bốn câu hỏi mở được hiểu là chọn mặc định: xoay **2,5 vòng/giây**, **lật sprite khi bay trái**, khung chạm Pillow làm chuẩn hình, shuriken đeo và cầm 20 px, bay 25 px.

**Đính chính (phát hiện ở cổng B).** Tờ [Chạm và hố](phi-tieu-no-ho.png) vẽ nhân vật ở cỡ 1,5 lần so với sân: lưới 960×540 chính là đơn vị sân (1 đơn vị = 1 px ở khung 960), nhưng A2 nhân thêm 1,5. Hố 18 và tầm 82 vẫn đúng cỡ, nhân vật thì quá to. Ảnh Godot ở cổng B là cỡ thật, xem [GHI-CHU-INGAME](../b/GHI-CHU-INGAME.md).
