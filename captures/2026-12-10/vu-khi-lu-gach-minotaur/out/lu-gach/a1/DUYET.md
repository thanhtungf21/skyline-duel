# SD-11 · Lu Gạch · A1 Chọn dáng

**Chờ chọn A, B hoặc C. Khuyến nghị A · Lu tròn.** Bụng tròn, cổ thấp và dây xanh giữ nhận diện Lu Gạch. A che ít vùng đầu nhất ở điểm nắm gốc. Nếu cần thoáng mặt hơn, hạ lu 4 px ở khung 640×360 để vùng che giảm từ 19 xuống 5 px². C che ít nhất sau khi hạ (2 px²) và có quai vòng dễ nhận ra ở 20 px. B cao nhất và che nhiều nhất ở cả hai vị trí.

[Tờ duyệt](brick-dang.png) · [A ở 640×360](brick-640-a.png) · [B ở 640×360](brick-640-b.png) · [C ở 640×360](brick-640-c.png) · [Prompt mới](../../PROMPTS.md#a1-lu-gạch-bổ-sung--2026-12-11) · [A1 cũ](cu/DUYET.md)

| Mẫu | Bao đeo lưng và ô đồ | Bao đầy gạch khi Pow | Thường · che đầu | Pow · che đầu | Pow hạ 4 px · che đầu |
| --- | --- | --- | ---: | ---: | ---: |
| **A · Lu tròn** | Lu cổ thấp, dây xanh, **0,72 H** | Ba gạch nóng nhô lên, lõi vàng giữa các viên, **0,77 H** | 0 px² | 19 px² | 5 px² |
| **B · Lu cao hai quai** | Lu cao thon, hai quai gốm, **0,76 H** | Ba gạch nóng nhô khỏi cổ lu, **0,78 H** | 0 px² | 35 px² | 21 px² |
| **C · Giỏ quai vòng** | Giỏ thấp, quai xanh vòng cung, **0,73 H** | Ba gạch nóng nhô qua miệng, còn khoảng hở dưới quai, **0,78 H** | 0 px² | 22 px² | 2 px² |

- **Vật ném.** Một viên gạch chữ nhật dày màu đỏ cam, nứt sáng, viền xanh đen dùng chung cho A/B/C. Cạnh dài **0,30 H**, tương đương 9,9 px ở 960×540 và 6,6 px ở 640×360 trước khi lấy mẫu. Bắn thường rút gạch khỏi bao và ném một tay. Pow ôm cả bao đầy gạch trước ngực rồi ném thành một đạn. Gạch văng khi vỡ chỉ là hiệu ứng. Số liệu `combat` giữ theo brief.
- **Cỡ nhỏ.** H = 33 px ở 960×540. Tờ duyệt có một hàng chung tỉ lệ theo `carry_size` (Phi Tiêu 25 px, Lựu Đạn 28 px, lấy Lựu Đạn làm mốc 20 px). Hai hàng dưới đưa từng hình về cạnh dài đúng 20 px, gồm bản màu và mặt nạ hình bóng. Ô đồ 104 và 48 px dùng nguyên ảnh bao đeo, giữ dáng đứng. Theo brief bổ sung, ba dáng lấy từ A1 cũ là lu tròn, lu cao hai quai và giỏ quai vòng.
- **Tư thế.** Dùng `than-cam-nem-x4.png` của Phi công P2 với tâm nắm gốc (18,16; −8,10) và điểm nhả P2 (31; −17) tính từ chân ở hệ 960×540. Vật giữ góc cố định khi ngắm. Cung cạnh nhân vật minh họa góc ngắm.
- **Vùng che.** Số đo đếm pixel có alpha của vật cầm giao với mặt nạ vùng đầu MB-17 ở 640×360, gồm cả viền khử răng cưa. Vòng lam đánh dấu tâm nắm, vòng lục đánh dấu điểm nhả, màu hồng là vùng giao. Phương án hạ bao dịch điểm tiếp xúc trên sprite lên 6 px ở hệ 960×540 để thân bao hạ 4 px ở 640×360, giữ tâm nắm và chiều dài tay P2.
- **Nguồn.** Ba ảnh bao đeo dùng nguyên bản A1. ImageGen tích hợp tạo viên gạch và chỉnh phần miệng của ba bao Pow. `python3 dung-to.py` ghép sprite, hình bóng, thước, nhãn và khung 640×360 bằng Pillow. Các khung là ảnh ghép concept trên nền Bến Mây. Render Godot thuộc cổng B.

**Điểm dừng A1.** Chờ chọn A/B/C trước A2.
