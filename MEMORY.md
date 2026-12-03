# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

- **SD-12 · Cơ chế trận theo Gunny** — Nhánh `sd-12/co-che-gunny`. Xong GM-8a, GM-1 (Delay, bỏ lượt P, dải Tiếp), GM-2 (giá 110, ngân sách theo Nhanh), GM-3 (+30%/+50% thay kỹ năng Tăng, phím 1 và 8) , GM-4 (+10 Nộ mỗi phát, loại trừ Nộ và x3) , GM-5 (trúng là tan kể cả 0 HP, bỏ miễn Băng) và GM-7 (đi 1 thể lực/đơn vị, không cộng Delay, HUD "Đi còn N"). GM-6 chuyển sang **SD-13** (cấp, kinh nghiệm, HP): đã phân tích từ bảng giả lập DDTank, đã chốt L1–L4: chép nguyên HP Gunny 500 → 5.650, bảng lên cấp tự đặt ~590 trận, P1 là hồ sơ, mọi trận 1v1 xong cho kinh nghiệm. L5–L7 cũng đã chốt (bỏ trận 0 KN, chưa khóa theo cấp, kèo khó +20 × chênh cấp). LV-1 xong (bảng cấp, `duel_xp`, hồ sơ v3 lưu `xp`, test `tests/character_level.gd`). LV-2 xong (`max_hp` theo ghế, P1 cấp 1 có khoảng 510 HP trong 1v1, phòng tập giữ 1.000). LV-3 xong (KN lưu ngay khi hết trận, dải KN dưới thẻ thưởng theo phương án A). Kế tiếp LV-4: hiện cấp ở sảnh và thẻ người chơi (cần `ui-flow`), rồi LV-5 mô phỏng. Còn thiếu: công tắc phòng Công bằng và luật 30 lượt. Rủi ro: cấp ≥20 vượt 4–6 phát, LV-5 đo để chốt L8. Sau SD-13 còn GM-8b–d. Đã push GM-4, GM-5, GM-7. [SD-13](docs/plan/sd-13-level-and-hp.md) Smoke UI cần `--fixed-fps 60`. Xvfb giải nén bằng `apt-get download xvfb xserver-common libxfont2 libfontenc1 x11-xkb-utils xkb-data` rồi `dpkg -x` vào scratchpad, thêm `-xkbdir <pkg>/usr/share/X11/xkb` cho Xvfb. Đổi tên vũ khí và bảng WOW để sau SD-12. [Kế hoạch](docs/plan/sd-12-gunny-mechanics.md)

- **SD-11 · Vai áo chính diện đã duyệt** — Ba Áo dùng sprite đủ hai vai. Khi thêm mẫu, tách vũ khí khỏi áo và đối chiếu cùng bộ trong Túi ở 960×540 và 640×360, rồi kiểm lúc rút và cất vũ khí theo hai hướng trong trận. [Quy tắc](docs/design/avatar-layering-and-animation.md#quy-tắc-vai-áo-và-vũ-khí) · [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-05 · SD-11 · Trang phục từ Túi vào trận** — Giữ ba mẫu mỗi nhóm Áo, Tóc, Kính, Mũ và hai Set tương thích. Đã cân lại vai và cổ, tăng độ rõ mũi miệng, thêm chuột phải để mặc nhanh trước khi lưu. [Kế hoạch](docs/plan/sd-11-equipment.md#áo-trọn-thân-và-phụ-kiện-dùng-chung-giữa-túi-và-trận) · [Ảnh trước và sau](screenshots/sd-11/can-lai-ao-co/so-sanh-avatar.png)

- **SD-05 · SD-11 · Dựng lại khung mẫu trong trận** — Bốn ảnh đã bị trả vì đầu, đổi chân và mũ/kính. Đã ghi cách dựng ba dáng Phi công, chia lớp theo tờ duyệt và kiểm điểm tì/điểm đeo trước khi thêm bộ khác. [Khung mẫu tối thiểu](docs/design/avatar-layering-and-animation.md#16-khung-mẫu-tối-thiểu-cho-trang-phục-trong-trận)

- **SD-11 · Preview chính diện và phụ kiện đầu** — Túi đã bỏ góc ¾. Ba bộ phối render ở `%TEMP%/skyline-front-review/` dùng rig hiện tại. Bước tiếp theo là duyệt tờ mốc đầu và thân, một Áo ôm và một Áo có tà hoặc giáp để thử chuẩn Áo từ cổ xuống và neo phụ kiện. [Phân tích và nghiệm thu](docs/design/avatar-layering-and-animation.md#15-rà-soát-áo-trọn-bộ-và-phụ-kiện-đầu)

- **SD-02 · SD-05 · SD-07 · SD-11 · Bản đã tích hợp** — F5 để xem Sảnh, Phòng 1v1, Túi, Cửa hàng và HUD. Cả hai ghế nằm thấp qua lượt, chỉ hơi vươn lúc bắn. Súng chuẩn dùng chung nâng cấp cho các kiểu. Ảnh bản chạy ở `%TEMP%/skyline-prone-live-*.png`. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-02 · SD-11 · Canh Sảnh và preview Xưởng** — Icon, nhãn thanh dưới và ví đã căn giữa trong Godot. Hai preview dùng đá đặt theo ô và kho bên phải. Luật XP đang chạy đến +5, đã kiểm tra trực tiếp với Lu Gạch. Phương án tỷ lệ trong preview đến +5 chờ duyệt. Nếu mở đến +12, cần chốt tỷ lệ và hậu quả thất bại dựa trên bảng đối chiếu Gunny PC đời đầu. [Preview](docs/plan/sd-11-equipment.md#preview-xưởng-rèn-theo-gunny-1) · [Bảng Gunny PC](docs/plan/sd-11-equipment.md#cường-hóa-gunny-pc-đời-đầu-đến-12)

- **SD-11 · Cân bằng vũ khí và Hộ giáp** — Bản local dùng sát thương gốc 220, riêng Pháo 225. Cường hóa tăng 10% lũy tiến mỗi cấp, làm tròn cuối. Có bảng +0 đến +12 và mốc đối chiếu HP. Khi thiết kế tiến trình HP, đo số phát hạ gục và tổ hợp Pow, đạo cụ trên hai sân. [Công thức](docs/plan/sd-11-equipment.md#công-thức-sát-thương-cường-hóa-theo-gunny-pc) · [Cấu hình local](docs/plan/sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận)

- **SD-11 · Bốn thuộc tính vũ khí Gunny WOW** — Túi, Xưởng và trận đã dùng bảng Công, Thủ, Nhanh, May với ×1,20 ở +10/+11 và ×1,56 ở +12. Vũ khí rèn bằng XP đến +12. Vũ khí mới theo ngân sách và công thức chung. Bước tiếp theo của cân bằng là đo kèo lệch cấp sau khi có tiến trình HP. [Bảng mốc và tiêu chí](docs/plan/sd-11-equipment.md#bốn-thuộc-tính-vũ-khí-theo-gunny-wow)

- **SD-02 · SD-11 · Sảnh, Túi và Xưởng** — F5 để chạy bản đã tích hợp. Đạo cụ đọc kho, Bộ mặc đổi ba phần, Set phủ toàn thân. Bưu tá Mây nữ có góc ¾ vẽ riêng. Xưởng thử đá cấp 1–5 bằng gói cấp một lần và thưởng trận. Số về phí, XP, tỷ lệ và chỉ số chờ chơi thử cân bằng. Ảnh ở `%TEMP%/skyline-revised-live-*.png`. [Sảnh](docs/design/hub-and-hud.md#preview-sd-02--sảnh-ở-1600900) · [Xưởng](docs/plan/sd-11-equipment.md#cường-hóa-hợp-thành-và-dung-luyện-cấp-15) · [Nhân vật](docs/design/avatar-layering-and-animation.md#13-vẽ-lại-góc-nghiêng-và-nhịp-đứng)

- **Hồ sơ chơi thử local** — Ngày 2026-12-02 đã cộng một lần 100.000 Vàng, Xu và Xu khóa. Đối chiếu số dư và sổ cái cho đúng một giao dịch. Khoản cấp đã hoàn tất.

- **SD-11 · Ghép từng món và Túi rộng** — F5 rồi vào Túi để xem bản chạy. Mặc bộ điền các món theo bộ, đổi một ô giữ các ô khác. Tab Vũ khí có bộ lọc Cơ bản và Ống gió, tab Đạo cụ mở phòng 1v1. Commit `daa62ae` đã đẩy lên `origin/sd-11/boc-tham-thuong-tran`. Render Godot ở `%TEMP%/skyline-wardrobe-live-*.png`. [Tiêu chí](docs/plan/sd-11-equipment.md#preview-ghép-từng-món-và-túi-rộng)

- **SD-05 · SD-11 · Ngoại hình vũ khí trong trận** — Đã đưa chín mẫu duyệt vào trận local. Có các động tác rút theo món, đạn và vệt ba đường Pow, hiệu ứng chạm và mép hố bám địa hình. Ảnh Godot ở `%TEMP%/skyline-weapon-implemented-*.png`; storyboard duyệt tám món ở `%TEMP%/skyline-weapon-review-v2/`. [Thiết kế và tích hợp](docs/plan/sd-11-equipment.md#tám-storyboard-theo-mẫu-pháo-đã-duyệt)

- **SD-05 · SD-11 · Bò và chín vũ khí** — Đã tích hợp trong nhánh local. Túi cấp chín món cho hồ sơ cũ và mới. Phòng chọn theo ghế. Bộ Phi công nam dùng atlas nhìn ngang, các bộ khác dùng rig ghép lớp và giữ đồ đã chọn. Đã xem ảnh phòng, bò, tích lực, Pow và hố ở `%TEMP%\skyline-weapon-live-*.png`. Bước sau là chơi thử cân bằng và SD-09 khoét xuyên sàn. [Kế hoạch](docs/plan/sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận)

- **SD-11 · Bộ đồ chính diện** — Đã tích hợp 5 bộ nam và 5 bộ nữ qua ô Bộ đồ. Bộ đã lưu hiện vào trận, đuôi tóc Trinh sát nữ dùng lớp tóc sau. Bố cục Túi 1440×810 đã duyệt concept và nằm ngoài phạm vi lượt tích hợp trang phục. Cánh và pet để sau theo yêu cầu. [Cách mặc và hoạt cảnh](docs/plan/sd-11-equipment.md#bộ-nam-bộ-nữ-và-phụ-kiện-có-hoạt-cảnh)

- **SD-11 · Bốc thăm thưởng sau trận** — Nhánh `sd-11/boc-tham-thuong-tran` tự mở ba thẻ khi 1v1 kết thúc. Chọn một thẻ nhận 40, 50 hoặc 60 Vàng và 1 mảnh kính vào hồ sơ local. Kho và thưởng online vẫn thuộc SD-11 sau SD-06. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-11 · Ngoại hình trang bị** — Rig và phản ứng trong trận đã commit ở `54a9977`. Khi chỉnh tai Mũ Phi công, dùng [skill `skyline-equipment-art`](docs/skills/skyline-equipment-art/SKILL.md) để trình preview trên đầu gốc và nghiệm thu vị trí đeo theo mẫu duyệt.

- **SD-11 · Tư thế tay buông** — Preview và lúc chờ trong trận dùng tay buông. Rig nâng vũ khí khi giữ tích lực, nhận `launch` cho mỗi phát và hạ tay sau cú giật. Đặc tả hoạt ảnh theo nhóm vũ khí khi lên kế hoạch mở rộng SD-11. [Cách hiển thị](docs/design/avatar-layering-and-animation.md#9-đã-triển-khai)

- **SD-11 · Cửa hàng, Túi và Nhân vật** — Đã tích hợp vào Godot cùng Xưởng, Nạp Xu mô phỏng và giảm chuyển động. Ví local v2 giữ bản ghi thưởng và giao dịch. Đã kiểm tra migration v1 và render hai kích thước. Còn thử export web và triển khai kho online P5. [Thiết kế và ảnh](docs/design/hub-and-hud.md#preview-sd-11--cửa-hàng-túi-và-nhân-vật)
- **Vừa xong** — G22 chạy trong Godot và mô phỏng. Bằng AGI thì bốc thăm người mở trận theo seed. Loạt đầu giữ đủ sát thương, và bốc thăm dùng luồng riêng với gió. Hai bộ kiểm thử Godot 4.7.2 đạt. [Luật hiện hành](docs/rules/match-flow.md) · [Demo và dữ liệu](docs/plan/sd-05-demo-data.md)
- **Bước kế tiếp** — Làm đồng hồ, giới hạn và kết quả SD-05 song song Delay SD-08. Sau đó thử hố ở Bến Mây, thêm bộ mẫu chỉ số, cân lại đạo cụ rồi khóa dữ liệu trước SD-06. Smoke test và kiểm thử đạo cụ hiện hành đạt trên Godot 4.7.2. [Trình tự](docs/plan/sd-05-demo-data.md#trình-tự-đưa-vào-game)
- **SD-11 · Bước kế tiếp** — Rig xếp lớp và hoạt ảnh (phương án B) đã chạy trên nhánh `sd-11/xep-lop-hoat-anh`, đi cùng giao diện SD-11. Rig có luật gắn phụ kiện, mũ nghiêng quanh trán, kính trên tóc mái và lõi ẩn mũ/kính (`Rig.hidden`). Đã kiểm tra lắc đầu theo kết quả phát bắn và hoạt ảnh Bay theo đúng người bắn. Còn chờ duyệt công tắc ở màn Trang bị + lưu `hidden_slots`, vẽ lại Mũ Phi công, chơi thử và quay video Gunny. [Mũ, tóc và ẩn đồ](docs/design/avatar-layering-and-animation.md#10-mũ-tóc-và-ẩn-đồ) [Đã triển khai](docs/design/avatar-layering-and-animation.md#9-đã-triển-khai) Bản local P1–P2 có 25 mẫu. Thử lưu khi export web. Nối chỉ số trong P3 sau SD-10 bước 3, rồi chốt E4 trước kho online P5. [Trang bị local](docs/plan/sd-11-equipment-preparation.md#bản-local)
- **Vướng mắc** — Máy này không có `godot` trên PATH. Dùng Godot 4.7.2 qua `/tmp/skyline-godot`; Xvfb ở `/tmp/skyline-xvfb.PmmpYJ/pkg/usr/bin` (thêm vào PATH trước `xvfb-run`). Chưa có máy thứ hai để nghiệm thu SD-03. Kiểm thử giữ–thả trên điện thoại vẫn chờ thiết bị.

## Làm gần đây

| Ngày | Hạng mục | Đã làm | Xác minh hoặc việc còn lại |
| --- | --- | --- | --- |
| 2026-12-03 | SD-12 | GM-8a, GM-1 (Delay, bỏ lượt, dải Tiếp), GM-2 (giá 110, ngân sách theo Nhanh), GM-3 (+30%/+50% trong hàng kỹ năng theo ảnh preview đã duyệt), GM-4 (+10 Nộ mỗi phát, Nộ cấm x3), GM-5 (Băng trúng là tan, bỏ miễn), GM-7 (đi tốn thể lực chung). | `match_rules_items.gd` và `ui_smoke.gd --fixed-fps 60` đạt. Render 960×540 và 640×360 đã xem. [Luật](docs/rules/health-and-skills.md) |
| 2026-12-03 | SD-05 | Giảm nhịp điều khiển: góc 55→30°/giây, nút góc HUD 2→1°, tích lực đầy 1,4→2,2 giây, bò 90→60 đơn vị/giây (quãng 180/lượt giữ nguyên). | `match_rules_items.gd` và phần di chuyển của `ui_smoke.gd` đạt. Toàn bộ `ui_smoke.gd` dừng ở dòng 58 (Arena null sau khi bấm Chơi) cả trước khi sửa; chưa chơi thử cảm giác. [Luật](docs/rules/match-flow.md#di-chuyển-trên-địa-hình-cố-định) |
| 2026-12-03 | SD-08 | Đạn ba tia (x3 và Pow ba tia) lệch ±6°, hai viên bên bù vận tốc tối đa ±17% để chụm với viên giữa, nên chụm từ khoảng 20° đến 70° và tách dần ngoài khoảng đó. Gió vẫn tách ba viên. | `match_rules_items.gd` đạt. Ảnh ở `screenshots/sd-08/dong-bo-3-tia/`. Còn mở: từ 73° trở lên, viên giữa không tới đối thủ ở lực tối đa. [Luật](docs/rules/ballistics.md#đạn-ba-tia) |
| 2026-12-03 | SD-11 | Tích hợp bốn thuộc tính Gunny WOW, mở vũ khí +12, ghi quy tắc cho vũ khí mới. | Kiểm thử Godot và render hai cỡ đạt. Chuột phải trang bị nhanh Áo và vũ khí vào bộ thử. [Bàn giao](docs/STATUS.md#bàn-giao) |
| 2026-12-03 | SD-05 · SD-11 | Lọc mẫu tương thích, cân lại tỷ lệ áo và khuôn mặt, thêm chuột phải trong Túi. Tích hợp bản sửa vai đã duyệt cho Phi công, Chỉ huy và Trinh sát. | Ảnh Godot ở 960×540 và 640×360, cùng hai hướng rút và cất Ống gió Mây trong trận. [Bàn giao](docs/STATUS.md#bàn-giao) |

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
