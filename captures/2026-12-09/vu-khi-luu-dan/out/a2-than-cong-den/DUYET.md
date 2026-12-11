# SD-11 · A2 · Cơ chế thần công đen xám

A1 đã duyệt ngày 2026-12-09. A2 dùng thân gang đen xám và icon thần công 45° đã chọn. Một khẩu súng dùng chung cho cả phát bom và phát ngư lôi Pow. [Concept A1](../a1-than-cong-den/grenade-than-cong-den.png)

| Tờ duyệt | Nội dung |
| --- | --- |
| [Thần công, tay và điểm phóng](grenade-vu-khi.png) | Đeo lưng và tay gần nắm báng. Mốc miệng nòng và điểm phóng của luật ở 45° và 78°, kèm lát cắt 120 ms đầu. |
| [Đạn và vệt bay](grenade-dan.png) | Bom thường, +ST, +1/+2, ×3 và ngư lôi Pow. Có mẫu 640 × 360 và hàng giảm chuyển động. |
| [Nổ và hố](grenade-no-ho.png) | Chớp, mảnh, bụi và hố của hai đạn trên Bến Mây. Hai vòng cùng tâm và tỷ lệ. |
| [Nhịp bắn thường và Pow](grenade-pow.png) | Sáu khung cho mỗi chế độ, gồm vị trí tay gần và thời lượng. |

Các PNG là ảnh ghép concept bằng PIL. Tư thế giữ lực dùng thân và các đoạn tay chuẩn của Phi công B. Bến Mây dùng nền và hình học của sân. [Script](../dung-a2.py)

[Cận cảnh tay góc ngang](grenade-tay-ngang.png) cho cả hai hướng, ở nhịp nâng, giữ lực và giật. Đã duyệt dáng một tay và cập nhật [mẫu prompt vũ khí](../../../../../docs/skills/skyline-equipment-art/prompts/weapon.md#quy-tắc-tay-cầm-súng-ở-góc-ngang-2d).

## Nhịp cầm và phát bắn

| Nhịp | Mốc đề xuất |
| --- | --- |
| Nghỉ | Súng áp chéo thấp sau vai để giữ dáng nằm. Dây đeo giữ súng, cả hai tay rời súng. Điểm đeo bám thân khi bò. |
| Nâng | 0,23 s từ lúc bắt đầu giữ bắn. Tay gần lấy báng, kéo súng từ lưng. Quanh nhịp nâng, render góc ngang chỉ thể hiện tay gần. Đề xuất khi nhả sớm thì bắt ngay khung bắn. |
| Giữ lực | Theo thao tác người chơi. Tay gần bám báng. Tay xa khuất sau thân và súng ở góc ngang. Góc ngắm lấy từ trận. |
| Nhả và giật | Chớp ở sự kiện nhả. Súng và tay nắm báng giật cùng nhau, hồi trong 0,13 s. Bom xoay, ngư lôi bám hướng vận tốc. |
| Hạ | Về dây đeo trong 0,20 s sau nhịp giật của lần nhả cuối. Tay gần đưa súng về neo đeo rồi thả báng. Với +1/+2, giữ súng trên tay giữa các lần nhả và tiếp tục chỉnh góc theo luật hiện tại. |
| Va chạm | Chớp đến 0,06 s, mảnh đến 0,16 s, bụi tan đến 0,35 s. Hố xuất hiện ở bước va chạm. Giảm chuyển động dùng chớp mềm, vệt ngắn và giảm mảnh bay. |

## Tương thích trang phục

Dùng **tay gần máy quay** làm tay chính trong cả nhịp rút và cất. Khi đổi hướng, rig lật tư thế theo nhân vật. Thân súng và dây đeo là lớp riêng. Súng bám neo lưng khi nghỉ, còn tay gần bám mốc báng khi rút và cất. Tay xa khuất trong các khung nhìn ngang có súng trong tay. Khi trở về tư thế nghỉ, rig dùng lại các lớp tay theo thân đang mặc.

`BattleAvatar._draw_prone_arm()` lấy thân đang mặc qua `p.profile_look.body`. Phi công B lấy hai đoạn tay từ `BODY_HOLD`, các thân atlas đã hỗ trợ lấy tay từ `ACTION_ARMS[outfit]`. Đồ ngoài nhóm này đi qua rig chung, nơi cánh tay được vẽ từ lớp tay của Set hoặc Áo đang mặc nếu có. Vì vậy đổi bộ có lớp tay phù hợp sẽ tự đổi tay áo, còn bộ đồ mới cần lớp tay riêng và mốc phù hợp để bám chỗ nắm. Cổng B đối chiếu Phi công B, một bộ atlas và nhánh mặc định ở cả hai hướng để kiểm tay áo đổi theo trang phục, tay gần bám đúng báng và tay xa khuất suốt góc ngắm 45–78°.

## Điểm phóng

Gốc chân nhân vật, nhìn phải, X dương sang phải, Y dương xuống. Điểm phóng mô phỏng luôn là `(31; −17)`.

| Góc | Miệng nòng trước giật | Miệng nòng trừ điểm phóng |
| --- | --- | --- |
| 45° | `(34,5; −48,2)` | `(+3,5; −31,2)` |
| 78° | `(13,1; −54,0)` | `(−17,9; −37,0)` |

Đề xuất giữ quỹ đạo mô phỏng và đưa riêng sprite đạn từ miệng nòng nhập vào quỹ đạo trong tối đa 0,12 s. Vị trí vẽ bằng vị trí quỹ đạo cộng độ lệch miệng nòng giảm tuyến tính về 0. Nếu phần nối làm sprite trông như bay lùi hoặc xuyên vật chắn, dùng chớp miệng nòng và vẽ đạn ở vị trí mô phỏng ngay. Va chạm sớm kết thúc phần nối lập tức, chớp và hố nằm ở vị trí va chạm thật. Ở chế độ giảm chuyển động, dùng chớp mềm và vẽ đạn theo vị trí mô phỏng từ đầu. Ở cổng B cần xem cả hai hướng, lực thấp, cả hai đầu góc và va chạm sát người bắn.

## Số liệu trận

| Trường | Thường | Pow |
| --- | ---: | ---: |
| Góc | 45–78° | 45–78° |
| Sát thương gốc | 220 | 220 |
| Hệ số Pow | — | ×1,24 |
| Số viên gốc | 1 | 1 |
| Xuyên | 0 | 0 |
| Bán kính hố | 47 | 47 |
| Bán kính sát thương | 82 | 82 |

Giữ giá trị của `weapon_grenade.combat` trong `equipment/catalog.json` và các luật đang dùng trong `battle/match_rules.gd`. ×3 xòe −6°, 0°, +6° và dùng bán kính hố 70% như hiện tại. Pow loại trừ ×3. +1 và +2 vẫn nhả cách 1 s khi được dùng, kể cả các tổ hợp hợp lệ với Pow. Vòng +ST và bề ngang đầu đạn từ 8 px ở 640 × 360 là đề xuất hiển thị.

**Đã duyệt A2.** Cổng B sẽ đối chiếu dây đeo, thời lượng, hai loại đạn, lớp tay và đoạn nối miệng nòng 120 ms trong Godot.
