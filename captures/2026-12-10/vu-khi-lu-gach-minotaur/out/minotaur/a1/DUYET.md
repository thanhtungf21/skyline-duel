# SD-11 · Búa Minotaur · A1 Chọn dáng

**Đề xuất A · Búa chiến đầu bò.** Ở 20 px, đầu búa vuông và cán ngắn còn đọc được. Pow giữ cặp sừng cong và mõm vuông, chuyển thành khối lửa thuôn dài về phía sau. Đầu búa đeo sát sau vai, gọn hơn rìu hai lưỡi. Ở 640×360, dáng cầm thường che 0 px² vùng đầu và Pow che 4 px².

[Tờ duyệt](minotaur-dang.png) · [A ở 640×360](minotaur-640-a.png) · [B ở 640×360](minotaur-640-b.png) · [C ở 640×360](minotaur-640-c.png) · [Prompt ImageGen](../../PROMPTS.md#a1-búa-minotaur--2026-12-11)

| Dáng | Dạng thường và cách đeo | Pow |
| --- | --- | --- |
| **A · Búa chiến đầu bò** | Đầu búa chữ nhật, hai sừng ngà đứng trên khối sắt, cán ngắn quấn da. **0,76 H**. Đeo sau vai, đầu búa nhô vừa đủ để thấy cặp sừng. | Mõm vuông và sừng cong sáng, đuôi lửa tỏa rộng rồi thu nhọn. **0,80 H**. |
| **B · Rìu hai lưỡi sừng** | Hai lưỡi cong hình liềm ngà mở lên và xuống quanh đầu bò, eo rìu lõm rõ ở 20 px. **0,78 H**. Lưỡi dưới nhô khỏi lưng nhiều nhất. | Hai sừng lưỡi liềm vươn cao, mõm dài, đuôi lửa chẻ. **0,80 H**. |
| **C · Chùy gai đầu bò** | Đầu tròn, gai tỏa quanh mép, hai sừng ngà và cán da. **0,74 H**. gọn nhất theo cạnh dài. Cụm gai và sừng nhập thành một khối răng cưa ở 20 px. | Mõm ngắn, sừng móc dày, đuôi lửa dài, lõi sáng rõ. **0,80 H**. |

- Cả ba dùng sắt xám viền xanh đen, sừng ngà, cán da nâu và mắt tím sẫm. Pow là một đầu bò năng lượng duy nhất, tím đậm và hồng đỏ, lõi trắng-vàng, đuôi lửa liền với đầu. Đòn thường là búa xoay; Pow bay theo hướng, giữ đầu bò hướng tiến và có vệt chém tím khi nhả.
- H = 33 px ở 960×540 và 22 px ở 640×360. Số đo H lấy cạnh dài của hình đặt ngang. Hàng chung tỉ lệ dùng Phi Tiêu 25 px và Lựu Đạn 28 px theo `carry_size`, rồi lấy Lựu Đạn làm mốc 20 px. Hai hàng kế đưa mỗi hình về cạnh dài 20 px, gồm bản màu và hình bóng. Ô đồ 104 và 48 px giữ cán nằm ngang.
- Đề xuất `mount: "pack"`, đầu búa hướng lên, trục đeo nghiêng 12° so với phương dọc. Khoen da ôm cán tại mốc đeo (−13; −13) tính từ chân ở hệ 960×540, hướng phải. Bản hình cho thấy cả khoen và lớp vũ khí phía sau thân.
- Khung Phi công P2 dùng `than-cam-nem-x4.png` như tờ Lu Gạch. Tâm nắm (18,16; −8,10) tính từ chân. Dáng vừa rút là khoảnh khắc cán đã ra khỏi khoen và nghiêng 27° xuống trước ngực. Dáng giữ thường và Pow giữ ngang 0° ở mọi góc ngắm, với bàn tay ở lớp trước cán hoặc lửa. Điểm nhả minh họa (38; −17) được đặt ngoài hình cầm. Hướng trái lật qua chân. Các mốc chỉ dùng trên tờ concept.

## Vùng che đầu

Số px² là giao của alpha dương của vật cầm với mặt nạ vùng đầu MB-17, kể cả viền khử răng cưa. Mỗi cặp ghi **hướng phải / hướng trái**. ×4 dùng hệ 960×540 phóng bốn lần. Số đo dùng để tham khảo khi duyệt tư thế.

| Dáng | Tư thế | 640×360 | 960×540 | ×4 |
| --- | --- | ---: | ---: | ---: |
| A | Vừa rút | 2 / 2 | 4 / 4 | 68 / 68 |
| A | Thường | 0 / 0 | 0 / 0 | 1 / 1 |
| A | Pow | 4 / 4 | 7 / 7 | 51 / 51 |
| B | Vừa rút | 3 / 3 | 9 / 9 | 106 / 106 |
| B | Thường | 1 / 1 | 1 / 1 | 4 / 4 |
| B | Pow | 1 / 1 | 1 / 1 | 1 / 1 |
| C | Vừa rút | 2 / 2 | 3 / 3 | 43 / 43 |
| C | Thường | 0 / 0 | 0 / 0 | 0 / 0 |
| C | Pow | 4 / 4 | 7 / 7 | 45 / 45 |

Sáu ảnh gốc do ImageGen tạo từ prompt và ảnh tham chiếu Lựu Đạn của Skyline. `python3 dung-to.py` ghép khung tĩnh trên nền Bến Mây, vẽ khoen da, nhãn, thước, số và mặt nạ bằng Pillow. Khung 640×360 là ảnh ghép concept, phần rút là một dáng tĩnh.

**Dừng ở A1, chờ chọn A, B hoặc C.**
