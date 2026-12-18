# Nhân vật chibi v2 theo hướng Gunny Mobi (SD-11 · MB-22)

Ghi ngày 2026-12-17. Người dùng quyết định dựng lại nhân vật chibi theo phong cách Gunny Mobi, cùng đợt đổi art Sảnh ([SD-02 · art Gunny Mobi](art-gunny-mobi.md)). Trang này ghi hướng phong cách, phần phải giữ để rig và trang bị còn chạy, phạm vi ảnh hưởng và lộ trình. Brief đang chạy: [NV0e đầu, mặt, mắt, tóc tách lớp](../../captures/2026-12-17/chibi-v2/NV0e-BRIEF.md).

- [Hiện tại và Gunny Mobi khác gì](#hiện-tại-và-gunny-mobi-khác-gì)
- [Giữ nguyên](#giữ-nguyên)
- [Quyết định đã chốt](#quyết-định-đã-chốt)
- [Khung xương chính diện](#khung-xương-chính-diện)
- [Set gốc và bộ đồ nền](#set-gốc-và-bộ-đồ-nền)
- [Khóa nét chung với Sảnh](#khóa-nét-chung-với-sảnh)
- [NV1 trong game](#nv1-trong-game)
- [Dummy trận NV2](#dummy-trận-nv2)
- [Đầu trận NV2b](#đầu-trận-nv2b)
- [Tương thích nhân vật trận và sân](#tương-thích-nhân-vật-trận-và-sân)
- [Phạm vi ảnh hưởng](#phạm-vi-ảnh-hưởng)
- [Lộ trình](#lộ-trình)
- [Rủi ro](#rủi-ro)
- [Tham khảo DDTank41: ô ngoại hình và Set](#tham-khảo-ddtank41-ô-ngoại-hình-và-set)
- [Ảnh duyệt và rà](#ảnh-duyệt-và-rà)
- [Còn mở](#còn-mở)

## Hiện tại và Gunny Mobi khác gì

Nguồn quan sát: khung avatar trong `tham-chieu/sd-02/03-gunny-sanh-mobile.jpg`, tranh VS và chân dung trong `tham-chieu/sd-02/04-gunny-phong-cho-tran-don.png`, nhân vật trong trận ở `tham-chieu/sd-02/11-gunny-tran-rung-chiko.jpg`. Sprite Skyline: `art/equipment/outfit_male_pilot_battle.png` và ma-nơ-canh `art/equipment/body/chuan/fit/`.

| Mặt | Skyline hiện tại | Gunny Mobi |
| --- | --- | --- |
| Tỉ lệ | Đầu : thân khoảng 1 : 1,2 | Gần như vậy, đầu to bằng hoặc hơn thân |
| Mắt | Chấm đen nhỏ, không tròng màu | To, bầu dục đứng, cao khoảng một phần tư mặt. Tròng có màu, tối ở trên, sáng dần xuống dưới. Hai điểm sáng: chấm lớn trên trái, chấm nhỏ dưới phải. Mí trên đậm, có mi |
| Mũi, miệng, má | Mũi nhỏ có nét, miệng nét | Mũi gần như không có. Miệng nhỏ. Má hồng |
| Tóc | Khối nâu tô phẳng, ít lọn | Lọn tóc to có mũi nhọn. Vòng sáng trên đỉnh, sợi sáng dọc lọn. Màu tóc bão hòa |
| Nét | Đen hoặc nâu rất tối, dày đều, khoảng 1,5 px ở 1080p | Mảnh, màu nâu tối hoặc tối theo màu vật (tóc cam viền nâu đỏ). Dày hơn ở viền ngoài, mất nét ở vùng sáng |
| Tô | Phẳng, một tầng bóng | Chuyển mềm 2–3 tầng, có rim light. Da hồng đào, bóng da ngả hồng |
| Màu | Bão hòa vừa | Bão hòa cao, màu đá quý |
| Trong trận | Nhỏ, nét dày giúp đọc rõ | Nhỏ, đọc được nhờ màu tóc và đầu to |

**Không được chép:** nhân vật, khuôn mặt, kiểu tóc đặc trưng, trang phục, tên hay tranh của Gunny Mobi và game khác. Chỉ học các đặc điểm trong bảng. Không đưa ảnh Gunny vào ImageGen làm ảnh đầu vào. Prompt mô tả phong cách bằng lời.

## Giữ nguyên

Hệ tọa độ và rig đang chạy cho mọi lớp đầu, thân, trang bị. Nếu giữ được những thứ dưới đây, phần lớn code và dữ liệu không cần sửa. Nhân vật mới chỉ đổi cách vẽ và khuôn mặt.

| Thứ | Giá trị | Nguồn |
| --- | --- | --- |
| Khung đầu | Nhìn ngang 1479×1464, chính diện 1705×1625 | [Hợp đồng tọa độ](body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b) |
| Mốc đầu nhìn ngang | Đỉnh sọ y 366, cằm y 1098 (H = 732), cổ dưới hàm (700, 1060), mắt (922, 790), tai (605, 862) | như trên |
| Mốc đầu chính diện | Không giữ: chính diện đổi sang [S2b](#khung-xương-chính-diện-s2b), mốc mới ghi vào số đo chuẩn ở NV1 | — |
| Tỉ lệ đầu : thân trong trận | Giữ khoảng 1 : 1,2 (chính diện đổi, xem S2b) | [Số đo chuẩn](body-size-chuan.md#số-đo-chuẩn) |
| Thân trong trận | Ba dáng đất (nằm chờ, bò A, bò B) và thân cầm, cùng đường sàn và mốc cổ | [Bộ hình một áo](avatar-layering-and-animation.md#bộ-hình-cần-giao-cho-một-áo-skyline-duel) |
| Góc nhìn | Ba phần tư quay phải, và chính diện | [Khóa phong cách](../skills/skyline-equipment-art/prompts/style-lock.md) |
| Rig, neo, va chạm, điểm phóng | Không đổi | [Khung xương](avatar-layering-and-animation.md#11-khung-xương-và-luật-gắn-phụ-kiện) |

Mắt mới to hơn nhưng **tâm mắt giữ ở (922, 790)** để kính đang có còn khớp. Nếu kính hiện tại nhỏ hơn mắt mới thì vẽ lại kính ở NV3, không dời mắt.

## Quyết định đã chốt

- **2026-12-17 · NV0e V3 và NV2.** Duyệt tạm thời cổng A cho NV0e V3. Hủy cả 12 bản vẽ thân đồ nền NV2a (sáu dáng cho mỗi giới). Trong phạm vi NV2 hiện tại, chỉ dùng [skeleton đen T3r](#dummy-trận-nv2) để kiểm dáng trong Arena. Dừng NV2b và NV2c theo kế hoạch cũ.
- **2026-12-18 · Trang phục không phân giới.** Người dùng chốt khi rà R3: mọi món ngoại hình đều mặc được ở cả hai giới và không vẽ biến thể nam hay nữ. Món đầu (Tóc, Nón, Kính) vẽ một PNG dùng chung, đặt cùng gốc trên hai khung, vì sọ, đỉnh đầu và tâm mắt hai khung trùng nhau. Mép dưới dừng trên mày nữ y449 (tọa độ V3) và tránh phần hợp của hai hộp mắt. Áo giữ một thiết kế, chỉ chỉnh bề ngang theo thân từng khung. Điều này thay cho câu "mỗi món Áo khóa theo một giới" ở bảng dưới. Catalog bỏ khóa giới (`gender`) và thay bằng `designed_for`, chỉ để ghi chú, áp cho cả Set (người dùng chốt sau khi đối chiếu DDTank41, nơi `NeedSex` chặn mặc). Túi và Cửa hàng hiện "Thiết kế cho nam · nữ mặc được" khi món vẽ cho giới kia. Thẻ đổi giới chỉ còn tháo tóc khi đổi sang nữ. Hai Áo trọn người mặc nguyên PNG trên khung kia vẫn khớp cổ. Set trên khung nữ hiện mặt nữ dưới mũ và tóc của Set; khe cổ của Set Phi công có sẵn ở cả hai khung, chờ R4. Ảnh kiểm trong `captures/2026-12-18/go-khoa-gioi/` (không commit).

Người dùng chốt ngày 2026-12-17, sau khi rà cổng A NV0 và NV0b vòng 1:

| Chỗ | Quyết định |
| --- | --- |
| Mặt, mắt, tóc, nét, tô | **Mức B** (cằm thon, mặt thiếu niên) cho cả game: avatar, chân dung HUD, Túi, Phòng, trong trận |
| Thân chính diện (avatar) | **Skeleton A1** dựng từ hai bản phác NV0c đã duyệt; nam nữ chung mốc dọc (đế 1,72H), nữ chỉ khác bề ngang. Thân trận xử lý sau |
| Mức chặt của khung | **Avatar: đầu chặt, thân linh hoạt.** Mốc đầu (sọ, mắt, cằm, tai, cổ) phải khớp để Nón, Kính, Tóc, Mặt, Mắt gắn đúng; dáng thân avatar theo ảnh đã duyệt, không ép khít A1. **Trong trận: khung xương chặt nhất** (rig, neo, hitbox, điểm phóng). Người dùng chốt 2026-12-17 khi duyệt NV0d |
| Thân trong trận | **Giữ tỉ lệ, dáng, rig, hitbox, điểm phóng.** Skeleton trận T3r rút từ NV0d: đầu giữ cỡ, thân và chân 0,6 lần, tay theo MB-19; 6 dáng, giữ nằm chờ. Concept dáng trận NV0b v2 bị bác (người dùng chốt 2026-12-17) |
| Bộ đồ của Set | **Bộ đồ nền**, là ngoại hình khi không trang bị. Phi công thành một trang phục vẽ lại theo Set |
| Áo nam | Áo phông và áo ba lỗ (người dùng nhắc lại 2026-12-17, NV0d vẽ cả hai) |
| Ô Áo | **Toàn bộ trang phục từ cổ xuống**: áo, quần hoặc váy, giày. Không có ô Giày, ô Quần riêng (người dùng chốt 2026-12-17). Gộp `shirt`, `pants`, `boots` hiện có ở NV4 |
| Ô ngoại hình | Áo, Nón, Kính, Tóc, Mặt, Mắt, Cánh, Set (và Vũ khí trong trận) |
| Phụ kiện thân | **Không có ô phụ kiện gắn lên thân hay Áo.** Tách lớp chỉ xử lý thân (Áo) và đầu (Nón, Kính, Tóc, Mặt, Mắt); không thêm neo ngực, hông, tay cho phụ kiện. Đồ cầm theo bộ vẫn vẽ dính lớp Áo (người dùng chốt 2026-12-17) |
| Cách làm trang bị | **Một bản mặc định** (NV0d, tách lớp ở NV0e). **Mỗi món chỉ vẽ một bản thay cho đúng ô của nó**, đặt lên bản mặc định theo neo [SK1](../../captures/2026-12-17/chibi-v2/out/sk1/PHAN-TICH.md); các ô khác giữ nguyên. Riêng Áo: nam và nữ khác bề ngang, nên mỗi món Áo chỉnh vừa từng thân, không khóa giới (chốt 2026-12-18). Set là ngoại lệ: vẽ trọn cả avatar và trận |
| Đạo cụ dính Áo | Đạo cụ thuộc bộ (xe phân khối lớn của Tay đua, pom-pom của Cổ động viên) vẽ chung lớp Áo, chỉ trang trí avatar. Trong trận dùng ô Vũ khí (người dùng chốt 2026-12-17) |
| Quân hiệu, logo | Không vẽ quân hiệu thật hay logo, tên hãng thật; thay bằng huy hiệu cánh vàng của game |
| Nón che kín mặt | Mũ fullface và món tương tự: khi đội thì ẩn Tóc, Mặt, Mắt, Kính của người chơi (người dùng chốt 2026-12-17, NV1). Catalog cần cờ ẩn ô |
| Avatar và trận: hai luật | Tư thế và hiệu ứng của avatar và trận khác nhau hoàn toàn (người dùng chốt 2026-12-17). **Avatar:** đủ chi tiết, mỗi Áo mang dáng riêng tùy ý, miễn đầu giữ chỗ và cỡ NV0d (nhìn thẳng) để Nón, Kính, Tóc, Mặt, Mắt chồng khít; tay, đạo cụ không lấn vùng đầu. **Trận:** đơn giản nhất, chỉ mang hình bóng và màu trang phục, tóc, nón (thay dễ); biểu cảm dùng bộ chung của trận; dáng theo rig trận; không mang đạo cụ dính Áo, hình dán. Bản trận làm sau |
| Mặt (biểu cảm, hình xăm, khuyên…) | **Chỉ hiện ở avatar và chân dung**, không hiện trong trận. Không vẽ bản góc nghiêng |
| Mắt (màu mắt, lông mày) | Hiện cả avatar và trận. Tròng mắt vẽ xám tách lớp để nhuộm màu; lông mày lớp riêng |
| Set | **Nhân vật trọn vẹn, thay hoàn toàn giao diện** (làm rõ 2026-12-18): đầu, mặt, mắt, tóc, trang phục vẽ riêng, không theo khung mẫu (đầu, thân tự do theo dáng, chỉ giữ cỡ đầu và điểm chạm đất), không đổi theo giới của người chơi; hình trận vẽ riêng theo concept, giữ rig trận. [Thiết kế Set](set-idol-va-cau-thu.md). **Vẽ trọn một lần, đưa nguyên vào avatar và trận.** Không xử lý mắt, không ghép Mặt, Mắt, Tóc, Nón, Kính, Áo của người chơi lên Set. Vũ khí vẫn hiện trong trận. **Cánh vẫn hiện sau Set**; ẩn hay hiện Cánh theo ô tích ẩn Cánh của người chơi trong Túi, độc lập với ô ẩn Set. Công tắc ẩn Set giữ như hiện tại |
| Màu | Da `#F9BF9F`, tóc nâu hạt dẻ `#874530` cả nam và nữ, tròng hổ phách `#C5761B` nam, mòng két `#208982` nữ, bảng đồ nền trong `out/nv0b/set-goc.png` |
| Kính | Vẽ lại theo mắt B ở NV3 |

Lý do giữ đầu to trong trận: Gunny Mobi vẫn là chibi đầu to ở avatar, phòng chờ và trong trận (`tham-chieu/sd-02/03`, `04`, `11`); cảm giác "bớt chibi" của bản B đến từ khuôn mặt. Ở 640×360 nhân vật cao khoảng 33 px, đầu nhỏ đi thì mũ, kính, mắt không còn đọc được. Đổi tỉ lệ trận kéo theo làm lại MB-19, MB-21, mốc cổ, điểm phóng và `FIGHTER_SIZE`. Thân avatar đổi rẻ vì mỗi món đã vẽ riêng góc chính diện.

## Khung xương chính diện

Người dùng không duyệt các khung Claude tự dựng (S2, S2b, P1, T1). Thứ tự mới: Codex phác chính diện theo concept trận Phi công ([NV0c](../../captures/2026-12-17/chibi-v2/NV0c-BRIEF.md)), người dùng duyệt cả hai bản phác (2026-12-17), Claude đo và dựng **A1** ([script](../../captures/2026-12-17/chibi-v2/nv0c/dung-khung-avatar.py), ảnh và `so-do-A1.json` ở `captures/2026-12-17/chibi-v2/nv0c/khung/`). A1 chỉ cho avatar chính diện; thân trận xử lý sau.

| Mốc theo H, tính từ cằm (H = đỉnh sọ tới cằm) | A1 |
| --- | ---: |
| Mắt | 0,70 từ đỉnh sọ |
| Đáy cổ / mỏm vai | 0,10 / 0,19 |
| Khuỷu / eo | 0,53 / 0,62 |
| Cổ tay / đầu ngón | 0,83 / 1,06 |
| Đáy quần / gối / cổ chân | 0,88 / 1,19 / 1,50 |
| Đế | 1,72 |

Chuẩn hóa chiều cao: bản phác nữ cao hơn nam 0,10H (đế 1,82H, dài ở đùi); A1 dùng mốc dọc bản nam cho cả hai vì nam nữ chung thân (MB-6). Bề ngang là thân dưới đồ mỏng, đo trên bản phác rồi trừ độ phồng của bomber. Vai dốc liền từ cổ xuống đầu vai tròn, tay hai đốt. Vòng vẽ tiếp: [NV0d](../../captures/2026-12-17/chibi-v2/NV0d-BRIEF.md), Set gốc chính diện trên A1 (nam áo phông và ba lỗ + short, nữ áo phông + váy ngắn).

**NV0d duyệt 2026-12-17** ([ảnh và số đo](../../captures/2026-12-17/chibi-v2/out/nv0d/GHI-CHU-CONG-A.md)). Mốc dọc lệch A1 ≤ 11 px. Vai hẹp hơn A1 khoảng 18 px mỗi bên (nam ở y795: 433–765, A1 416–784), tay nữ lệch vào 15–22 px. Người dùng giữ ảnh, **sửa A1 theo ảnh**: thân avatar chuẩn là ảnh NV0d, A1 chỉ còn giữ mốc đầu. **SK1 duyệt 2026-12-17** ([phân tích](../../captures/2026-12-17/chibi-v2/out/sk1/PHAN-TICH.md)) thay A1.1: khớp, độ dài xương, neo đầu, vùng vẽ, vùng đầu cấm, thứ tự lớp đo trên NV0d; skeleton trận là T3r; kế hoạch áp game 5 bước. Lưu ý: neo đầu đo tạm trên NV0e vòng 1, đo lại sau vòng 2; tay chân nữ dài khác nam (cẳng tay +18 px, cẳng chân −10 px) nên Áo vẽ theo giới; tròng trận ở 640×360 chỉ 2–3 px; khi tích hợp chỉ đọc số T3r trong `skeleton-tran.json`, bỏ số đo concept NV0.

## Set gốc và bộ đồ nền

Set gốc (NV0b) là bộ tranh chuẩn của nhân vật nam và nữ mặc bộ đồ nền: chân dung, chính diện, chính diện đầu trọc, đầu nhìn ngang (tóc, trọc), bốn biểu cảm (thường, chớp, khóc, buồn), bốn dáng trận (quỳ chờ, bò A, bò B, nằm cầm), bảng màu và khóa phong cách. Mọi chặng sau và trang phục mới vẽ theo Set này.

Bộ đồ nền: nam áo phông kem viền mòng két, quần short ngang gối mòng két đậm, đai nâu. Nữ áo phông kem viền san hô, váy ngắn xếp ly có quần short bên trong để dáng bò, nằm không lộ và váy nằm trong hình bóng thân trận. Cả hai có huy hiệu cánh vàng nhỏ, giày thể thao trơn. Trang bị vẫn gắn lớp art lên trên như cơ chế hiện tại.

Khi tích hợp (NV4): ô áo trống vẽ bộ đồ nền thay vì bắt buộc mặc Phi công, nên phải đổi `Catalog.starter()` (`equipment/catalog.gd`) và cách vẽ ô trống.

## Khóa nét chung với Sảnh

Nhân vật, công trình Sảnh và khung HUD dùng **chung một ngôn ngữ nét**, để không còn cảnh nhân vật viền dày đứng cạnh công trình không viền như ở C0b.

- Nét màu tối theo vật liệu, không đen: tóc lấy màu tóc giảm sáng, da nâu đỏ `#6B3A2E`, vải lấy màu vải giảm sáng.
- Viền ngoài dày hơn nét trong khoảng gấp đôi. Mép nhận sáng trên-trái nhạt dần hoặc mất nét.
- Tô 2–3 tầng chuyển mềm, ánh sáng trên-trái, rim light hẹp.
- Trong trận, viền ngoài nhân vật vẫn 1,2–2,0 px màn hình ở 1080p như quy chuẩn hiện tại, chỉ đổi màu viền. `tools/measure_outline.py` đo theo độ sáng nên cần kiểm lại với viền màu ([quy trình](../workflow/asset-requests.md#quy-trình-trợ-lý-phải-làm)).
- Số đo bề dày nét avatar đo trên NV0e V3, ghi ở [quy chuẩn thiết kế](chibi-v2-quy-chuan.md#3-nét-và-tô). [Khóa phong cách](../skills/skyline-equipment-art/prompts/style-lock.md) đã có khối chibi v2 cho món avatar (2026-12-18). Khối Model B cũ chỉ còn cho vũ khí và hình trong trận tới MB-23.

## NV1 trong game

- Nhân vật, Túi và Phòng chờ dựng hai bộ từ các lớp SK1. Hướng A kéo cổ thân lên 18 px và hạ đầu, tóc, kính, mũ 25 px trên canvas 1200 × 1800. Xe naked đỏ/đen và pom-pom thuộc lớp Áo.
- Tủ đồ local cấp bảy món NV1 cho cả hồ sơ mới và hồ sơ cũ. Áo Tay đua dành cho nam. Áo Cổ động viên, Mặt Cười dán má và Mắt Xanh lam dành cho nữ. Tóc Undercut, Kính râm và Fullface dùng chung. Ô Mặt có sẵn được mở, ô Khác chuyển thành Mắt để giữ bố cục lưới. Fullface che Tóc, Mặt, Mắt, Kính khi hiển thị và giữ các món đã mặc trong hồ sơ.
- Các món NV1 là ngoại hình avatar, không cộng chỉ số. Trang phục và phụ kiện Model B phối cùng NV1 dùng lại sprite cũ cho tới NV3. Khi vào trận, bộ hiển thị dùng rig Model B. Hai áo NV1 dùng tạo hình Phi công dự phòng trong trận. Vũ khí đọc từ hồ sơ như thường lệ.
- Tiêu chí nghiệm thu gồm mặc, tháo, tải lại hồ sơ, thử Fullface với đủ bốn lớp, so cấu hình vũ khí và chụp ba màn ở 960 × 540 và 640 × 360. [Ảnh và kịch bản](../../captures/2026-12-17/chibi-v2/out/nv1/cong-b/GHI-CHU-CONG-B.md#bản-tích-hợp)
- **Áo Phi công NV4 (A6, 2026-12-18).** `shirt_pilot` vẫn là đồ chỉ số và giữ rig Model B trong trận. Ngoài trận, `Nv1.NV_ART` vẽ lớp `male_pilot` hoặc `female_pilot` theo khung, kể cả mảnh áo của Set Phi công. Icon Túi và Cửa hàng là `pilot_icon` 192 × 192. Hồ sơ mới mặc lại bộ Phi công. Set Phi công và Nhẫn Giả Gió còn đi cầu nối thân Model B tới R4. [Cổng B](../../captures/2026-12-18/chibi-v2-rework/out/r1/shirt_pilot/ingame/GHI-CHU-INGAME.md)
- **Lô thử NV3 (A4 R2, 2026-12-18).** Tóc Ngắn, Tóc Nâu cúp, Mũ Phi công, Kính Tròn vẽ lại, vẫn giữ hình Model B trong trận. `Nv1.NV_ART` đổi id món sang khóa lớp, lớp tên `<giới>_<khóa>`, thêm `_back` (vẽ dưới Áo) và `_mask` (mặt nạ cắt tóc của nón, lưu ở kênh alpha). Thứ tự: Nón sau → Tóc sau → Áo → đầu → Kính → Tóc trước → Nón trước. Mũ có mặt nạ cắt mọi lớp tóc (tóc nền, tóc NV1, tóc vẽ lại), ảnh đã cắt dựng một lần trên CPU bằng `Image.blit_rect_mask` và lưu đệm. Mảnh mũ của Set Phi công dùng chung Mũ Phi công. Tạm thời cho tới R3: tóc cũ dưới Mũ Phi công dùng bản `under_hat` cũ; mũ cũ trên tóc vẽ lại chưa có mặt nạ. [Cổng B](../../captures/2026-12-18/chibi-v2-rework/out/r2/GHI-CHU-CONG-B.md)

## Dummy trận NV2

Bản thử kỹ thuật cũ SD-11 · MB-22 · NV2, đã được thay bởi [kịch bản MB-23 D1](../../tools/captures/sd11_mb23_dummy.gd). NV2 dựng ma-nơ-canh khối đen từ [tọa độ T3r](../../captures/2026-12-17/chibi-v2/nv2/khung/so-do-T3r.json). Dùng một khung cho hai ghế, đủ nằm chờ, bò A/B, nằm cầm, nửa và quỳ. Gốc x tại hông, trục y theo sàn. Kịch bản chỉ thay rig hiển thị trong Arena chụp thử, lấy hướng, mặt phẳng tiếp xúc và điểm phóng từ chính trận. Cảnh chơi mặc định vẫn gọi rig đang dùng.

H = 33 đơn vị trận. Đầu oval đen 30 × 33 đặt vào `goc_co` và xoay theo dữ liệu mỗi dáng. Thân dùng bề dày chi và các khớp T3r. Dời cả hình tối đa 0,61 đơn vị để đáy capsule thật chạm đường tì. Khi xem ảnh kiểm, cam là xương gần, lam là xương xa, xanh lá là đường tì, đỏ là hitbox 28 × 42 theo `ground_contact`, dấu cộng vàng là điểm phóng luật.

| Dáng | Hình bao x tại sàn phẳng | Cao | Vượt trần hitbox |
| --- | ---: | ---: | ---: |
| Nằm chờ | −20,43…33,59 | 44,07 | 2,07 |
| Bò A/B | −20,81…34,56 | 47,15 | 5,15 |
| Nằm cầm | −20,12…32,41 | 44,82 | 2,82 |
| Nửa | −20,94…27,84 | 52,70 | 10,70 |
| Quỳ | −15,80…18,78 | 57,85 | 15,85 |

**Nghiệm thu dummy.** Chụp cùng vị trí với rig hiện hành ở 960 × 540 và 640 × 360. Chụp đủ sáu dáng tại Đền Đỉnh Gió (dốc 38,07°, cả hai hướng) và Đoàn Tàu Mây (sàn phẳng, P1 ở mép toa). Kiểm đáy hình, gương trái/phải, hai ghế, điểm phóng của Pháo và Lu Gạch. Kịch bản xác nhận điểm phóng và dữ liệu cầm cố định khớp rig hiện hành. Ảnh cho thấy đầu dáng quỳ áp sát hoặc chạm dải máu trên đầu; tay và chân có thể thò khỏi khung đỏ ở mép toa hoặc đứng hở trên bậc do thân rộng hơn hitbox. Đây là dữ liệu để rà cổng B sau khi có lớp thật. Hai pha bò dùng cùng hình bao; cần dùng thứ tự chi và hoạt ảnh để đọc nhịp bò khi ghép.

- [Tờ sáu dáng 960 × 540](../../captures/2026-12-17/chibi-v2/nv2/dummy/to-sau-dang-960.png) · [640 × 360](../../captures/2026-12-17/chibi-v2/nv2/dummy/to-sau-dang-640.png)
- [Dummy trên sân ở 960 × 540](../../captures/2026-12-17/chibi-v2/nv2/dummy/tau-dummy-960.png) · [Rig hiện hành cùng vị trí](../../captures/2026-12-17/chibi-v2/nv2/dummy/tau-hien-tai-960.png)

```sh
tools/capture-script.sh res://tools/captures/sd11_mb23_dummy.gd captures/2026-12-18/mb23-tran/out/d1/godot
```

Ảnh lịch sử trên đây khóa từng dáng để đo hình. T3r khối đen là khung của bản NV2 cũ. Kiểm điểm tì, hitbox, điểm phóng, khoảng trống dưới mái và mép sân trên bản này.

## Đầu trận NV2b

**Đề xuất cũ đã dừng.** Bảng dưới lưu các thông số từng đề xuất cho đầu trận NV2b.

| Mục | Đề xuất |
| --- | --- |
| Nguồn | Lớp đầu chính diện NV0e vòng 2 sau khi duyệt: cùng sọ tròn, mặt B, màu tóc, tròng xám nhuộm. Codex vẽ đầu ngang ba phần tư quay phải cho cùng người đó, không lấy NV0b v2 |
| Khung và neo | Giữ khung ngang 1479 × 1464, H = 732 px và ba neo cố định của SK1 `face_side_reference`: tròng (922, 790), tai (605, 862), cổ (700, 1060). Giữ neo thì `StyleB.draw_head()` và gốc đầu (3,52, −11,75) không đổi |
| Cỡ | Giữ H = 33 đơn vị trận như T3r. Thu nhỏ đầu thì ở 640 × 360 tròng chỉ còn 1–2 px, mất biểu cảm. Trận vẫn đầu to; avatar thân cân đối, theo luật hai bên |
| Chỗ nối cổ | Đầu có cuống cổ ngắn tới cổ (700, 1060), thân NV2a đã có da chồng 16 px; đặt cổ đầu lên `goc_co` của từng dáng T3r, nghiêng theo góc `dau` (nằm cầm −4°). Kiểm không lộ khe khi đầu nhấp theo nhịp thở và xoay khi trúng đạn |
| Tách lớp | Da đầu → miệng, má hệ thống → lòng trắng và mi → tròng xám nhân màu → đốm sáng → mày → Kính nếu đọc được → Tóc trước → vành Nón; Tóc sau và lòng Nón nằm sau thân. Nón fullface ẩn Tóc, Mặt, Mắt, Kính |
| Biểu cảm | Bốn biểu cảm chung: thường, chớp, khóc, buồn; KO dùng mắt nhắm. Không có lớp Mặt trong trận |
| Hai giới | Nam, nữ mỗi giới một đầu; tóc mặc định tách sau và trước |
| Cổng | Cổng A: đầu ngang, tờ biểu cảm, ghép lên 12 thân NV2a, tờ cỡ chơi 1×. Cổng B: Claude ghép trong Godot cùng bài kiểm tương thích sân dưới đây |

## Tương thích nhân vật trận và sân

Dùng số đo Godot ở [Dummy trận NV2](#dummy-trận-nv2) để kiểm sân. Bảng dưới là số đo lưu từ ảnh ghép NV2a đã hủy, tính từ hông và sàn. Hitbox luật là 28 × 42, x −14…14, y −42…0.

| Dáng | Hình bao x | Cao | Vượt trần hitbox |
| --- | --- | ---: | ---: |
| Nằm chờ | −20,5…33,3 | 46,6 | 4,6 |
| Bò A, B | −20,7…34,4 | 49,2 | 7,2 |
| Nằm cầm | −20,1…32,5 | 47,3 | 5,3 |
| Nửa | −21,1…27,4 | 54,7 | 12,7 |
| Quỳ | −18,8…18,6 | 59,8 | 17,8 |

Bản game hiện tại cao khoảng 45 px ở 960 × 540.

| Hạng mục kiểm | Rủi ro | Cách kiểm |
| --- | --- | --- |
| Hình so với hitbox | Đầu cao hơn trần hitbox 5–18 đơn vị: đạn nhìn trúng đầu nhưng bay qua | Đánh dấu hitbox trong ảnh chụp Godot; người dùng chọn chấp nhận như Gunny hay hạ đầu ở nửa, quỳ. Không đổi hitbox |
| Hầm, mái che, khe | Sân chỉ đòi khoảng chui > 42; hình cao tới 60 sẽ lẹm vào mái | Chụp nhân vật ở mọi chỗ trần thấp của Đoàn Tàu Mây và Đền Đỉnh Gió |
| Dốc và điểm tì | Khuỷu, mũi giày bò cách sàn tới 43 px dựng (≈ 4,7 đơn vị), dễ lơ lửng trên dốc | Hai hướng, dốc lên và xuống, cả sáu dáng |
| Mép đất, khe hẹp | Thân rộng ≈ 53 đơn vị so với hitbox 28: tay, đầu thò ra ngoài mép | Chụp ở mép sân và khe dưới 28 |
| Lớp vẽ | Mây gần vẽ trước nhân vật, có thể che mặt | Chụp ở vùng mây gần |
| Màu và độ đọc | Đồ nền kem, mòng két trên nền sân mới theo Gunny Mobi | 960 × 540 và 640 × 360, hai sân, hai ghế |

Kết quả ghi thêm vào [skill thiết kế sân](../skills/skyline-map-design/SKILL.md) nếu đổi quy chuẩn chỗ chui hay mép.

## Phạm vi ảnh hưởng

Đổi phong cách nhân vật kéo theo mọi lớp vẽ trên người. Lớp model B hiện có trong `art/equipment/body/chuan/`:

| Nhóm | Lớp | Ghi chú |
| --- | --- | --- |
| Đầu | `head_side`, `head_front`, `head_female_side`, `head_female_front` | Vẽ lại trước, quyết định khuôn mặt |
| Mặt biểu cảm | `face_side_{blink,cry,sad}`, `face_female_side_{blink,cry,sad}` | Vẽ lại theo mắt mới |
| Thân | `body_{front,ground,hold}` (Phi công), `body_ninja_{front,ground,hold}` | Ba dáng đất có 3 khung |
| Tóc | 6 kiểu (`hair`, `bob`, `female_default`, `ninja`, `swept`, `tousled`) × 2 góc, phần lớn có bản `_under_hat` | Nhiều tệp nhất |
| Mũ | 5 kiểu (`captain`, `chieftain`, `courier`, `ny`, mặc định) × 2 góc | |
| Kính | 3 kiểu (`gala`, `lam`, `round`) × 2 góc | Kiểm khớp mắt to |
| Tay | `hand/` | Theo da và nét mới |
| Vũ khí | `art/equipment/arsenal/` | Cùng khóa nét, làm sau |
| Atlas cũ | `art/equipment/profile/`, `hair.png`, `hat.png`, `glasses.png`… | Món chưa sang model B, cân nhắc bỏ thay vì vẽ lại |

Trong lúc chuyển, **không tích hợp từng món lẻ**, vì nhân vật sẽ lẫn hai phong cách. Gom thành lô tối thiểu (NV4) rồi thay một lần.

## Lộ trình

Mọi chặng qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Codex dừng ở mỗi cổng, Claude rà trước khi người dùng duyệt.

**Thứ tự hai tuyến (2026-12-17): avatar làm trước, NV2 chỉ dùng skeleton đen T3r.**

| Bước | Avatar (tuyến chính) | Ingame (chỉ dummy, chưa vẽ màu) |
| --- | --- | --- |
| 1 | NV0e V3 duyệt tạm thời cổng A; [đã đo lại neo đầu SK1](../../captures/2026-12-17/chibi-v2/out/sk1/NEO-DAU-NV0E-V3.md) | [Skeleton đen T3r](#dummy-trận-nv2) có sáu dáng đã chụp trên hai sân ở 960 × 540 và 640 × 360. Dùng bản này để kiểm dáng quỳ sát dải máu và điểm tì trên địa hình |
| 2 | [NV1 cổng A](../../captures/2026-12-17/chibi-v2/out/nv1/GHI-CHU-CONG-A.md) đã duyệt cổng A cho cả Cổ động viên và Tay đua naked đỏ/đen | Giữ dummy làm đối chứng, không giao Codex vẽ trận |
| 3 | [Cổng B](../../captures/2026-12-17/chibi-v2/out/nv1/cong-b/GHI-CHU-CONG-B.md) đã duyệt hướng nối cổ A và tích hợp trên nhánh `sd-11/mb22-nv1` | — |
| 4 | Avatar xong | Giữ skeleton đen để kiểm tương thích sân |

| Chặng | Việc | Phụ thuộc | Brief | Trạng thái |
| --- | --- | --- | --- | --- |
| NV0 | Khóa phong cách: chân dung, chính diện, 4 dáng trận, ghép vào trận. Nam và nữ Phi công | — | [NV0](../../captures/2026-12-17/chibi-v2/NV0-BRIEF.md) | Xong: chân dung mức B được chọn, phần còn lại thay bằng NV0b |
| NV0b | **Set gốc** nam, nữ mặc bộ đồ nền, mặt B, thân S2b | NV0 | [Vòng 2](../../captures/2026-12-17/chibi-v2/NV0b-V2-BRIEF.md) | Vòng 2 đã rà (`out/nv0b-v2/`): vai, cổ, tay, đầu ngang, biểu cảm đạt. Còn: chính diện trọc không trùng thân bản có tóc, nữ tay ngắn và đầu lệch, nam eo và đáy quần thấp, sọ trọc hình trứng, váy bò A cắt bằng mặt nạ |
| NV0c | Phác chính diện Phi công nam, nữ; Claude dựng A1 | NV0b | [NV0c](../../captures/2026-12-17/chibi-v2/NV0c-BRIEF.md) | Xong: duyệt 2026-12-17 |
| NV0d | Bản mặc định: chính diện nam áo phông, nam ba lỗ, nữ áo phông + váy | NV0c | [NV0d](../../captures/2026-12-17/chibi-v2/NV0d-BRIEF.md) | Xong: duyệt 2026-12-17, thân theo ảnh, A1 sửa theo |
| NV0e | Tách đầu, mặt, mắt, tóc và cân tay bộ mặc định | NV0d | [NV0e V3](../../captures/2026-12-17/chibi-v2/out/nv0e-v3/GHI-CHU-CONG-A.md) | Duyệt tạm thời cổng A. Đã đo lại neo đầu SK1 |
| NV1 | Món tùy biến đợt 1 trên bản mặc định: Tay đua đường phố nam (Áo kèm xe naked đỏ/đen, Nón fullface, Tóc undercut, Kính râm), Cổ động viên nữ (Áo kèm pom-pom, Mặt vui dán má, Mắt xanh lam) (dáng avatar riêng mỗi Áo; bản trận làm sau) | Đo lại neo đầu SK1 | [NV1](../../captures/2026-12-17/chibi-v2/NV1-BRIEF.md) | Cả hai bộ đã duyệt cổng A và B, tích hợp theo hướng nối cổ A |
| NV2 | Skeleton đen T3r: nằm chờ, bò A, bò B, nằm cầm, nửa, quỳ | Tọa độ T3r | [Dummy trận](#dummy-trận-nv2) | Hủy 12 bản vẽ thân NV2a; dừng đầu NV2b và Phi công NV2c trong phạm vi hiện tại |
| NV3 | Tóc, mũ, kính model B vẽ lại trên ma-nơ-canh mới | NV1 duyệt và chơi thử bản tích hợp | Chưa viết | — |
| NV4 | Lô tối thiểu: đầu, mặt, đồ nền và Phi công nam nữ, đủ tóc, mũ, kính đang bán. Đổi `Catalog.starter()`, vẽ ô áo trống. Tích hợp một lần, chạy `avatar_layers`, `art_density`, `art_import`, `ui_smoke` | NV1 và NV3 qua cổng B; phạm vi art trận chờ quyết định mới | Chưa viết | — |
| NV5 | Thân Ninja, vũ khí, atlas cũ còn dùng | NV4 | Chưa viết | — |


## Rủi ro

- **Mắt to và kính:** NV0b thử kính hiện tại trên đầu mới: kính Lam cắt mí trên, viền dưới sát đáy tròng. NV3 vẽ lại lòng kính lớn hơn.
- **Đọc ở cỡ nhỏ:** nét mảnh làm nhân vật khó tách khỏi nền sân ở 640×360. Mỗi chặng ghép trên sân thật và trên màn đang dùng (thẻ Nhân vật, Túi, ghế Phòng) ở cả hai cỡ.
- **Khối lượng vẽ lại:** riêng tóc đã khoảng 20 tệp. Ảnh AI phải giữ đúng khung và mốc, nếu lệch thì căn lại bằng `tools/align_to_mannequin.py` theo mốc không bị che.
- **Hai phong cách cùng lúc:** chỉ tránh được nếu thay theo lô (NV4).
- **Test độ dày viền:** `art_density` và `measure_outline` đặt theo viền tối. Viền màu có thể làm test báo sai, cần chỉnh ngưỡng trong NV4.

## Tham khảo DDTank41: ô ngoại hình và Set

Tra 2026-12-17 trên [DDTank41 · `7fcb552`](https://github.com/pnkl1999/DDTank41/tree/7fcb55290e4c7aabd6887d3c1ccd2621b5080924), client Flash `Source Flash/src/`.

| Điểm | Mã | Kết quả |
| --- | --- | --- |
| Ô ngoại hình | `ddt/data/EquipType.as` (hằng `HEAD` 1, `GLASS` 2, `HAIR` 3, `EFF` 4, `CLOTH` 5, `FACE` 6, `ARM` 7, `SUITS` 13, `WING` 15); `ddt/view/character/BaseCharacterLoader.as` → `getIndexByTemplateId` | Chuỗi `Style` có 9 vị trí: Set, Kính, Mũ, Mắt (`EFF`), Áo, Tóc, Mặt, Vũ khí, Cánh. Mắt và Mặt là hai ô riêng |
| Ảnh Mặt, Mắt theo giới | `ddt/manager/PathManager.as` → `solveSceneCharacterLoaderPath` | `image/virtual/{M,F}/face/…`, `…/eff/…`: mỗi món vẽ riêng nam, nữ |
| Đổi màu | `ddt/view/character/BaseLayer.as` (`_colors`, `colorTransform`), `EquipType.COLORCARD` 11999 | Mỗi lớp gồm nhiều mảnh ảnh, mỗi mảnh nhuộm theo chuỗi `Colors` của người chơi. Một ảnh dùng cho nhiều màu |
| Biểu cảm trong trận | `ddt/view/character/GameCharacterLoader.as` → `initLayers` (`STATES_ENUM`, `LayerFactory.STATE`) | Món ở ô Mặt cấp các khung trạng thái (biểu cảm) trong trận |
| Giới của món | `ddt/data/goods/ItemTemplateInfo.as` (`NeedSex`); `ddt/manager/PathManager.as` → `solveGoodsPath` (tham số `NeedSex == 1`); `ddt/data/player/SelfInfo.as` (kiểm mặc); `shop/view/ShopRightView.as` (đổi giới mẫu thử) | `NeedSex` 0 cả hai, 1 nam, 2 nữ. Thư mục ảnh `equip/{m,f}/<loại>/` chọn theo `NeedSex` **của món**, không theo giới người chơi, nên mỗi món chỉ có một bản vẽ; món chung giới lấy thư mục `f/`. Mặc khác giới bị chặn kèm thông báo, kể cả Set. Cửa hàng tự đổi mẫu thử sang giới của món. Set mặc định khi không mặc Set là hai id riêng theo giới (`13101`, `13201`, `PlayerInfo.as`). Gunny Java 7.9.22 tách hẳn danh mục và Túi theo giới (`MaleGarmentCatalog`, `FemaleHairCatalog`, `BagLayout.java`) |
| Set | `GameCharacterLoader.as` → `initLayers`, `drawSuits`; `ShowCharacterLoader.as` → `drawCharacter`; `PlayerInfo.as` → `getShowSuits`, `setSuiteHide` | Avatar: khi hiện Set chỉ vẽ Set, Vũ khí, Cánh, các ô khác bỏ hết. Trận: Set có hai ảnh (bình thường và máu thấp), ô Mặt vẫn được nạp để lấy biểu cảm, ghép chung vào ảnh Set, cộng Cánh; Mũ, Kính, Tóc, Mắt, Áo bỏ. Người chơi có công tắc ẩn Set |

Gunny Mobi chưa có mã hay ảnh màn trang bị để đối chiếu.

## Ảnh duyệt và rà

Ảnh lưu trong repo ([sổ ảnh](../../screenshots/INDEX.md)); bản gốc đủ bộ ở `captures/2026-12-17/chibi-v2/` (không commit).

| Nhóm | Trạng thái | Ảnh |
| --- | --- | --- |
| NV0e vòng 2 cân tay | Đã chốt cổng A | [Ghép nam](../../screenshots/sd-11/chibi-v2/nv0e-can-tay/ghep-lai-nam.png) · [Ghép nữ](../../screenshots/sd-11/chibi-v2/nv0e-can-tay/ghep-lai-nu.png) · [Ẩn tóc nam](../../screenshots/sd-11/chibi-v2/nv0e-can-tay/troc-khong-toc-nam.png) · [Ẩn tóc nữ](../../screenshots/sd-11/chibi-v2/nv0e-can-tay/troc-khong-toc-nu.png) |
| Rà NV0e vòng 2 (nguồn brief vòng 3) | Lỗi còn: tròng phẳng, mày, tai, mép tay | [So ghép nam](../../screenshots/sd-11/chibi-v2/nv0e-ra-v2/so-ghep-nam.png) · [So ghép nữ](../../screenshots/sd-11/chibi-v2/nv0e-ra-v2/so-ghep-nu.png) |
| NV2a thân trận T3r 0,6 | Bản vẽ đã hủy, ảnh lưu để đối chiếu | [12 dáng](../../screenshots/sd-11/chibi-v2/nv2a/tong-quan.png) · [Cỡ chơi 1×](../../screenshots/sd-11/chibi-v2/nv2a/co-choi.png) |
| Đầu trận xám theo concept B | Phương án cũ, ảnh lưu để đối chiếu | [Đầu tạm và hitbox](../../screenshots/sd-11/chibi-v2/nv2-dau-tran/hitbox-nv2a.png) · [Đầu xám và hitbox](../../screenshots/sd-11/chibi-v2/nv2-dau-tran/to-dau-xam.png) · [Cỡ chơi 1×](../../screenshots/sd-11/chibi-v2/nv2-dau-tran/co-choi-dau-xam.png) |
| Dummy T3r 0,6 trong Arena | Bản dùng cho NV2 | [Sáu dáng 960](../../screenshots/sd-11/chibi-v2/nv2-dummy/to-sau-dang-960.png) · [640](../../screenshots/sd-11/chibi-v2/nv2-dummy/to-sau-dang-640.png) · [Quỳ trên dốc Đền](../../screenshots/sd-11/chibi-v2/nv2-dummy/den-06-quy-960.png) · [Dummy Tàu Mây](../../screenshots/sd-11/chibi-v2/nv2-dummy/tau-dummy-960.png) · [Rig hiện hành cùng chỗ](../../screenshots/sd-11/chibi-v2/nv2-dummy/tau-hien-tai-960.png) |

## Còn mở

1. Chơi thử [bản tích hợp NV1](../../captures/2026-12-17/chibi-v2/out/nv1/cong-b/GHI-CHU-CONG-B.md#bản-tích-hợp) rồi chuẩn bị concept NV3 cho tóc, mũ và kính trên ma-nơ-canh SK1.
2. Giữ [skeleton đen T3r](#dummy-trận-nv2) trong Arena để rà điểm tì và khoảng trống trên sân.
3. Atlas cũ và món Model B: [kế hoạch thay và lưu trữ](../plan/sd-11-mb22-thay-avatar-cu.md) (A0–A9, chờ chốt Q1–Q4).
