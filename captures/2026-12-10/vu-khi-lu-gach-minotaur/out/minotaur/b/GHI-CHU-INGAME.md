# SD-11 · Búa Minotaur dáng A · Ghi chú bản B

Cảnh tạm chạy quỹ đạo, đạo cụ, va chạm và địa hình bằng `MatchRules` trên Bến Mây. Phi công mặc bộ P2 như A2, đối thủ dùng Set Nhẫn Giả Gió. Godot dùng trực tiếp sprite nền trong suốt và lớp thân trong thư mục này. Các tờ duyệt xếp ảnh viewport, nhãn, thước, mốc và vòng đo bằng Pillow. [Brief B](../../../BRIEF-B-MINOTAUR.md) · [Mốc A2](../a2/DUYET.md) · [Khung Godot](KHUNG-GODOT.md)

## Mốc hình và nhịp

| Hình | Kích thước nguồn | Neo trong hình, gốc góc trái trên | Cạnh dài trong trận |
| --- | ---: | --- | ---: |
| Búa đeo và khoen | 1565×909 | Neo khoen ≈ (376; 573) | 25,08 px |
| Búa cầm và bay | 1565×909 | Nắm ≈ (376; 573), xoay (782,5; 454,5) | 25,08 px |
| Đầu bò Pow cầm và bay | 1636×852 | Nắm ≈ (507; 554), tâm đạn (818; 426) | 26,40 px |
| Ô trang bị | 48×48 | Tâm ô (24; 24), cán nằm ngang | 39 px trong ô |

Neo lưng (−13; −13), trục đeo nghiêng 12° so với phương dọc. Tâm nắm (18,16; −8,10) và điểm nhả (38; −17) tính từ chân ở 960×540. Hướng trái đổi dấu X. Búa vừa rút nghiêng 27° xuống. Khi giữ, búa và Pow nằm ngang; thước ngắm đổi theo góc. Khi bò, bản nháp hạ neo 1 px và đổi nghiêng thêm khoảng 5,7° / 2,3° giữa hai khung. [Mốc chính xác và nhịp](sprites/moc.json) · [Crop điểm tiếp xúc](05-moc-cam.png)

Rút 0,14 s, vung hoặc giơ cao 0,12 s. Pow chuyển từ búa sang đầu bò lửa trong 0,25 s và vệt chém mờ dần trong 0,12 s kể từ khi nhả. Cảnh chụp ghim từng pha để duyệt hình, rồi chạy phát bắn theo tick hiện có. Búa thường xoay 2 vòng/s, thuận chiều kim đồng hồ khi sang phải và đảo chiều khi sang trái. Pow giữ đầu hướng theo tiếp tuyến. Giảm chuyển động bỏ tự xoay búa và rút vệt xuống 55%. Nổ thường 0,46 s, nổ Pow 0,58 s, lõi trắng-vàng của Pow chuyển sang tia tím-hồng ở 0,20 s.

## Kết quả đo trên viewport

Mỗi ô là hướng phải / trái, đơn vị px², tính cả alpha dương. Dáng đeo dùng giao hình học giữa búa và mặt nạ đầu, vì búa được vẽ sau nhân vật.

| Lưới | Đeo lưng | Vừa rút | Cầm thường | Cầm Pow |
| --- | ---: | ---: | ---: | ---: |
| 960×540 | 86 / 86 | 7 / 7 | 5 / 5 | 10 / 10 |
| 640×360 | 38 / 38 | 5 / 5 | 3 / 3 | 15 / 15 |
| ×4 | 1.271 / 1.271 | 72 / 72 | 3 / 3 | 80 / 80 |

Ở 640×360 với ngưỡng alpha ≥ 50%, vừa rút che 1 px² mỗi hướng, thường và Pow cầm đều 0 px². Alpha tại điểm nhả bằng 0 ở cả ba cỡ cho các tư thế vừa rút, cầm thường và cầm Pow. Số đo A2 của Pow là 4 px² ở 640×360. B giữ neo A2 và dùng mipmap Godot, nên thêm viền alpha mờ. [CSV vùng đầu và điểm nhả](do-vung-dau.csv)

Quét 360 góc cho từng hướng trên SubViewport ở lưới 640×360. Cạnh ngắn của hộp bao ở ngưỡng alpha ≥ 50% là **10–16 px cho búa**, **9–14 px cho Pow**. Trong các loạt đo, Pow phóng đúng một đạn và tạo một lần va chạm. +1/+2 nhả ở các mốc bước chụp 0 / 1,05 / 2,05 s, theo lịch 1 s của luật. ×3 phóng ba nhánh đồng thời. Tại khung 0,70 s, khoảng cách giữa hai tâm gần nhất là 43,91 px ở lưới 960×540, hơn đường chéo của sprite búa (29,00 px). [CSV cỡ đạn](do-dan-640.csv) · [Nhật ký lượt bắn](preview/luat.json)

| Ca cố định trên Bến Mây | Hố tròn | Bán kính sát thương | Chân mục tiêu hạ |
| --- | ---: | ---: | ---: |
| Minotaur thường | 20 px | 82 px | 8,72 px |
| Minotaur Pow | 16 px | 82 px | 0 px |
| Sấm Sét thường | 24 px | 82 px | 15,87 px |

Hai hướng cùng kết quả. Tất cả sự kiện đo có độ sâu hình thang 0, dùng hố tròn mặc định. Vòng được vẽ cùng tỉ lệ với nền ở từng cỡ. Nổ Pow chỉ có một sự kiện tính sát thương, còn mảnh và tia là hình. [So hố và nổ Sấm Sét](04-ho.png)

## Chênh lệch và việc cần làm khi tích hợp

- Cảnh ghép lớp tay Phi công P2 và thân từ ma-nơ-canh như B Lu Gạch. Pha vung, giơ và hóa dùng tay ghép có chiều dài P2. Pha bò dùng thân B đang chạy và khoen nháp đã ghi trong `moc.json`. Khi tích hợp cần tạo hoặc nối khung ném cho mỗi áo, nối đầy đủ các pha chuyển động và kiểm chuyển tiếp các hướng trên địa hình dốc. Mốc nhả đã thử bằng cấu hình preview `launch_point` hiện có.
- Giữ nguyên góc rút 27° và tâm nắm đã duyệt để nhìn rõ tư thế. Trên mặt bệ phẳng, mép dưới búa ở khung vừa rút đi xuống khoảng 5 px so với đường chân ở 960×540. Đề xuất duyệt riêng nhịp nâng cổ tay khi nối hoạt ảnh, để mép búa thoát mặt bệ rồi về đúng tâm giữ lực.
- Số liệu đã chốt nằm trong `moc.json`: 25/145/145/145, sát thương 230, góc 15–65°, hố 20, `shots` 1, `pierce` 0, Pow 1,5, `pow_crater` 0,8. Delay 5 là mốc P8 tham chiếu. Luật Skyline đang tính trễ theo Công, Nhanh và thể lực. Ca B dùng được `pow_crater` và `launch_point` có sẵn.

| Nơi tích hợp sau duyệt | Việc cần nối |
| --- | --- |
| `art/equipment/arsenal/` | Búa đeo, búa cầm/bay, đầu bò Pow, icon, vệt chém, hai vệt bay và hai bộ nổ. |
| `equipment/catalog.json` | Mục `weapon_minotaur`, thuộc tính, `combat`, `mount: "pack"`, gốc đeo và nắm, ô icon và điểm nhả. |
| `equipment/battle_avatar.gd` và `equipment/style_b_art.gd` | Khung ném theo bộ đồ, chuyển dáng rút, cầm, nhả và đeo lại. |
| `equipment/battle_weapon_art.gd` và `battle/arena.gd` | Nối hình đạn `minotaur`, chiều xoay, vệt, chuyển Pow và nhịp nổ từ một sự kiện `blast`. Kiểm `ui_smoke` và `match_rules_items` khi nối. |

Kiểm tra nền `ui_smoke --fixed-fps 60` đạt. Còn mở việc đưa Minotaur vào demo và chọn rương quay cùng tỉ lệ rơi. [Lệnh chụp](../../PROMPTS.md#b-búa-minotaur--chụp-bản-nháp-godot)
