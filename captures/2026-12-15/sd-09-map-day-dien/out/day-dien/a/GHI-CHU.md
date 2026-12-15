# Dây Điện · cổng A bước 1 (bố cục phác khối)

Chọn: ba tầng dây, một trụ giữa (người dùng chốt 2026-12-15). Thiết kế gốc, chỉ học cơ chế sàn dây mỏng
([phân tích](../../../../../docs/design/map-day-dien-phan-tich.md)).

Chạy lại:
```
python3 -I dung-bo-cuc.py
python3 ../../cong-cu/alpha_to_terrain.py huong-a/dat.png --hard huong-a/nen-cung.png --block huong-a/chan.json --spawn 200,1240 --out huong-a/terrain.json --preview huong-a/kiem.png
godot --headless --path . --script res://captures/2026-12-15/sd-09-map-day-dien/out/day-dien/a/do-luot.gd -- $PWD/captures/2026-12-15/sd-09-map-day-dien/out/day-dien/a/huong-a
python3 -I dung-to.py
```

## Số đo (dây dày 28 px)
- Công cụ: 810 + 182 Rect2, **0 lỗi** (khe, bậc, đảo nổi).
- Lực trúng 45°: 48% gió 0, 44% gió xuôi 4, 52% gió ngược 4 (đúng mốc SD-09). Lệch hai phía tối đa 1%.
- Đi bộ điểm đứng → trụ giữa: 470 px = 2,0 lượt thể lực, chặn ở trụ (có ý).
- Một hố r28 trên dây: tụt 22 px (độ sâu hố 0,8 × 28), không rơi. Hai hố chồng: rơi xuống dây tầng kế (191 px), chưa ra khỏi sân.
- Mảng bất hoại tầng 3: hai hố chồng không làm gì (đúng ý, chỗ đứng an toàn).

## Điểm mở (cần người dùng)
1. Điểm đứng đang ở tầng 1 (x 200, 1240). Muốn tầng 2 thì chân lấy bằng `_ground_below(x, y)`, không dùng mặc định.
2. Mới đo bắn tầng 1 với tầng 1. Chưa đo bắn chéo tầng (người rơi xuống tầng 2, 3 thì bắn lên trụ giữa thế nào).
3. Dây 28 px: một hố chưa rơi. Muốn "một hố rơi" thì dây 16–20 px (`--thick 18`); đổi một tham số rồi chạy lại.
4. Tờ tổng quan: dòng "Khoét r28" dài quá khổ, chỉ để đọc số.

## Cập nhật 2026-12-15 (lần 2): dây 18 px và bắn chéo tầng
- Dây 18 px: một hố r28 trên dây tầng 1 hoặc 2 làm rơi xuống tầng kế (không ra khỏi sân); mảng bất hoại tầng 3 giữ nguyên. Công cụ 0 lỗi ở cả hai hướng.
- `do-cheo-tang.gd` quét góc 15–85, lực 0–100%, gió 0 và ±4 cho 9 cặp tầng ở hai vị trí đứng (x 200 và 400).
- **Hướng A (trụ giữa đặc đến đáy): chỉ bắn trúng được tầng 1 với tầng 1** (120 cặp góc-lực, góc 15–80). Mọi cặp khác bằng 0: dây tầng trên chặn phát bắn lob, trụ đặc chặn phát bắn thẳng. Người rơi xuống tầng 2, 3 không bắn được ai và không bị bắn.
- **Hướng B (trụ giữa chỉ ở tầng 1, dây tầng 2–3 chạy xuyên giữa):** tầng 1↔1 như cũ; tầng 2↔2 và 3↔3 bắn được nhưng hẹp (x 200: góc 15–20°, 19 cặp; x 400: góc 15–50°, 59 cặp); chéo tầng chỉ có T2→T1 và T3→T2 ở x 400 (góc 20–25°, 8 cặp). Bắn từ tầng trên xuống tầng dưới vẫn bằng 0.

## Phản hồi người dùng 2026-12-15: dây thô cứng (chưa sửa)
Đường dây gợn khúc do smoothstep từng đoạn: độ dốc về 0 ở 5 điểm nối mỗi nhịp. Hướng sửa và tiêu chí đo ghi ở
[phân tích](../../../../../docs/design/map-day-dien-phan-tich.md#việc-còn-mở-dây-thô-cứng). Làm lại bố cục trước khi chọn hướng A/B.
