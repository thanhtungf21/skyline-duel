# Brief A2: Phi Tiêu · kunai thường, shuriken Pow · SD-11

A1 đã duyệt **B · Cánh liềm** (2026-12-11), xem `out/a1/DUYET.md` và `out/a1/phi-tieu-dang.png`. Brief gốc: `BRIEF.md` (mục A2 và Ràng buộc). Làm đúng mục "A2 · Cơ chế" và "Quy tắc tay cầm súng ở góc ngang 2D" của `docs/skills/skyline-equipment-art/prompts/weapon.md`.

Chưa tích hợp: không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`. Không commit. Kết quả ghi vào `out/a2/`, prompt ảnh ghi vào `out/PROMPTS.md`. Làm xong A2 thì **dừng chờ duyệt**, chưa làm B.

## Khóa theo A1
- Dùng đúng sprite B ở `out/a1/nguon/b-goc.png` làm tham chiếu ImageGen. Giữ hình, bảng màu, độ dày viền.
- Kunai lá rộng có khía, cán quấn đỏ sẫm, vòng đuôi. Shuriken bốn cánh cong một chiều, lỗ tròn giữa, viền vàng nhạt.
- Shuriken đeo thu về khoảng 20 px (0,6 H) ở 960×540. Trình lại vùng chồng thân và đầu ở đứng và bò, hai hướng, để người dùng duyệt.
- Chiều cong của cánh **không lật theo hướng quay mặt**. Chiều xoay bám hướng bay. Ghi rõ cách xử lý khi nhân vật quay trái.

## Bốn tờ
| Tờ | Nội dung |
| --- | --- |
| `phi-tieu-vu-khi.png` | Shuriken đứng riêng, **đeo lưng** (đứng và bò, hai hướng, dựng từ thân ngang thật thay vì ghép thân chính diện với đầu ngang) và **cầm ném**. Kunai cài ở dây. Đánh dấu điểm đeo, điểm rút, điểm nắm, điểm nhả (luật hiện hành (31; −17)) |
| `phi-tieu-dan.png` | Kunai (thường) và shuriken (Pow), mỗi loại có vệt xé gió và chiều xoay. Hàng thu nhỏ 640×360: kunai ~9 px, shuriken ~17 px, có viền. Shuriken vẽ **ít nhất 4 pha xoay** cách đều, kèm khung đối chiếu nhịp luật 25 Hz để thấy không bị alias |
| `phi-tieu-no-ho.png` | Chớp "xẹt" → vết chém → bụi → hố trên nền sân thật. Vết **V** cho thường, **X** cho Pow. Vòng bán kính hố và vòng sát thương đúng tỉ lệ (hố 18 theo luật), có người đứng cạnh |
| `phi-tieu-pow.png` | Từng khung: rút kunai hoặc gỡ shuriken → giữ lực → nhả → bay → chạm → hố. Kunai thường đặt cạnh shuriken Pow ở khung nhả. Có khung chuyển (kunai trên tay → shuriken trên tay) ở pha Pow |

## Vệt xé gió
- Kunai: một vệt **trắng** mảnh, nhọn dần về đuôi, kèm 2–3 sợi gió song song ngắn.
- Shuriken: vệt cung xoáy theo vòng xoay, **trắng ngả vàng nhẹ** `#fff3c4`, dày hơn vệt kunai.
- Vệt, chớp, vết chạm **vẽ bằng script (PIL) trên nền sân thật**, không để AI vẽ. AI chỉ vẽ sprite và bốn khung chạm.
- Không dùng tím. Tránh vàng đậm của Sấm Sét `#ffe376`.

## Phần chữ trong `out/a2/DUYET.md`
- Kiểu ném và nhịp từng pha (giây): rút, giữ lực, nhả, thu. Pow có thêm pha gỡ shuriken.
- **Tốc độ xoay đề xuất** (vòng/giây) và lý do chọn để không alias ở 25 Hz. Xoay một chiều của B giúp đọc hướng, nêu số cụ thể.
- Bảng `combat` trước và sau (không đổi: Công 66, Thủ 33, Nhanh 275, May 44, góc 15–64, sát thương 220, hố 18, `pow` 1,38, 1 viên).
- Bảng màu vệt, chớp, vết chạm (mã hex).
- Pow phải đọc rõ là **một** shuriken.
- Câu hỏi còn mở, nêu cả: thêm mã đổi đạn và đổi vật cầm khi Pow cho Phi Tiêu (như Lựu Đạn: cờ `one_hand`, `pivot` trong `ITEMS`), nhánh vệt xé gió riêng thay `flight_trail`, truyền `spin` cho đạn Pow. Chỉ liệt kê, không làm.

## Prompt ảnh nổ (bỏ hai dòng "chỉ một đối tượng" của khóa phong cách)
```
<dán khóa phong cách, bỏ dòng cấm hiệu ứng rời>
Bốn khung chạm của phi tiêu ninja, xếp hàng ngang cùng tỉ lệ: nét xẹt trắng, vết chém V, mảnh bụi, khói tan.
Màu trắng và vàng nhạt, nét hoạt hình. Không vẽ mặt đất, hố, nhân vật hay chữ.
Nền đơn sắc xanh lá #00ff00.
```

## Ràng buộc
- Nhãn, thước, tọa độ, vòng bán kính vẽ đè bằng script (PIL), không để AI vẽ chữ số.
- Không chép hình, hiệu ứng hay âm thanh của game khác.
- Không thêm nhánh giảm chuyển động riêng (quy tắc dự án).
- Không đổi số liệu chiến đấu.
