# SD-11 · MB-22 · R1 cổng A · Áo Phi công

- [So A2 và đề xuất](so-cu-moi.png)
- [Ghép nam 1:1](ghep-nam.png) · [Ghép nữ 1:1](ghep-nu.png)
- [Phối tóc dài nữ và Mào Tù Trưởng](phoi.png)
- [Hộp, vùng đầu và neo](hop-va-neo.png)
- [Thu nearest 1/12 và 1/18](thu-nho.png)

Cổ lông kem có mép rộng, thấp và liền vai. Hai đai nâu giữ dáng Phi công cũ, khoá đồng và huy hiệu cánh vàng gom thành hai điểm nhấn. Bản nữ dùng vai hẹp hơn, khuỷu gần thân hơn và cổ tay thấp hơn theo NV0e. Cả hai giữ dáng đứng chính diện.

| Phép kiểm | Nam | Nữ |
| --- | --- | --- |
| Hộp bao alpha ≥128, (x, y, rộng, cao) | (337, 716, 526, 845) | (350, 716, 500, 845) |
| Ổ cổ, hàng đế cuối | (600, 751), y1560 | (600, 751), y1560 |
| Đo dọc trục đoạn cổ khuất sau đầu V3 | 36 px | 36 px |
| Alpha ≥128 trong vùng đầu nhưng ngoài hộp cổ | 0 px | 0 px |
| Viền thân và tay, trung vị | 9 px | 9 px |
| Viền chân và bốt, trung vị | 8 px | 8 px |
| Nét trong, trung vị | 7 px | 7 px |
| Vai–khuỷu / khuỷu–cổ tay tại neo SK1 | 170–171 / 138–140 px | 166–167 / 157–158 px |
| Hông–gối / gối–cổ chân tại neo SK1 | 196 / 156 px | 203 / 146–147 px |

Tất cả neo tay và chân trong tờ đều nằm trong lớp Áo. Tờ ghép kiểm từng pixel trên y716 với tổ hợp dùng cùng các lớp V3 và thân mặc định. Bản hiện hành chụp bằng cùng `FigureStage` A2 ở chính diện, bỏ phụ kiện để thấy rõ lỗi cổ. Mào Tù Trưởng là mũ rộng nhất trong atlas chính diện hiện hành, rộng 677 px sau phép quy đổi A2. Tờ phối chừa thêm khoảng ở phía trên cho lông vũ.

Ở 640, cổ kem, khóa và bốt vẫn thấy rõ. Cánh vàng đọc như một đốm vàng nhỏ ở ngực với cách lấy mẫu nearest.

**Chờ duyệt cổng A cả nam và nữ.** Điểm cần duyệt là độ phồng cổ lông và mức giản lược đai/khóa ngực so với A2. Hướng A (kéo cổ thân lên 18 px, hạ cụm đầu 25 px) dành cho lượt xuất cổng B sau khi duyệt.
