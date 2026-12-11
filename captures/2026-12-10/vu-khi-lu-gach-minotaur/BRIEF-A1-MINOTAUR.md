# A1 Búa Minotaur: chọn dáng

Đọc `BRIEF.md` mục "Món 2 · Búa Minotaur" và mục "A1" (số liệu đã chốt 2026-12-11). Chỉ làm **A1**, rồi dừng. Không làm A2/B. Không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`, không commit. Ghi vào `captures/2026-12-10/vu-khi-lu-gach-minotaur/out/minotaur/a1/`.

## Đọc trước
- `docs/skills/skyline-equipment-art/prompts/weapon.md` (mục A1), `weapon-brief.md`, `style-lock.md`
- `docs/design/body-size-chuan.md`
- `docs/design/vu-khi-gunny.md`: hàng 19 (Búa Minotaure), mục "Tư thế cầm và che mặt"
- Mẫu làm Lu Gạch: `out/lu-gach/a1/` (tờ duyệt, `DUYET.md`, `dung-to.py`, `than-cam-nem-x4.png`), dùng lại cách trình.

## Món là gì
- Vũ khí **đặc biệt** (quay rương, không bán), **vật ném**, đòn tập trung: sát thương cao, hố nhỏ, lượt chậm.
- **Bắn thường:** rút búa từ lưng, vung qua vai, nhả một tay. Búa bay xoay, nổ tím xám có mảnh.
- **Pow:** búa tan thành **năng lượng hình đầu bò hai sừng** (tím đậm, hồng đỏ, lõi trắng-vàng, đuôi lửa), vệt chém tím khi nhả, bay thẳng không xoay. Một vật duy nhất.
- Màu búa: xám sắt, viền xanh đen, sừng ngà, dây da nâu, điểm nhấn tím sẫm ở mắt.
- Hình của Skyline. **Không chép** đầu quỷ, rìu xám hay cầu lửa của Gunny. Không đính ảnh Gunny làm tham chiếu cho AI.

## Việc cần làm
1. **Ba phương án khác silhouette** (không chỉ khác màu), mỗi phương án vẽ đủ cặp thường và Pow:
   - (a) búa chiến đầu bò hai sừng, cán ngắn;
   - (b) rìu hai lưỡi sừng;
   - (c) chùy gai đầu bò.
   Pow ở cả ba là năng lượng hình bóng đầu bò hai sừng, nhận ra cùng họ với búa thường (hai sừng cong).
2. Mỗi phương án: **búa thường** nằm ngang đầu hướng phải (≤ 0,8 H, đọc rõ ở 20 px), **dạng Pow** nằm ngang hướng phải, **dạng đeo lưng** (treo chéo sau lưng hoặc móc hông bằng dây; đề xuất `mount: "pack"`, `tilt` nhỏ).
3. Pow khác hình bóng hẳn búa thường ở 20 px, nhìn được ở 640×360 (mặt nạ hình bóng như tờ Lu Gạch).
4. **Khung cầm ném P2 640×360** (dùng lại `than-cam-nem-x4.png`, `dung-to.py`): tư thế rút và cầm một tay, giữ chiều dài bắp tay, cẳng tay theo ma-nơ-canh, hình vũ khí cố định (không xoay theo góc ngắm). Che mặt không sao nếu tư thế cầm hợp lý (người dùng chốt 2026-12-11): vẫn đo vùng che đầu và ghi số, chỉ để tham khảo.
5. Hàng so 20 px: búa thường, Pow, đặt cạnh Phi Tiêu và Lựu Đạn cùng tỉ lệ.
6. Ô trang bị 48 px: món gọn, giữ **thẳng** (không đặt chéo 45°).

## Prompt ảnh (ghi vào `out/PROMPTS.md`)
```
<dán khóa phong cách>
Vũ khí ném "Búa Minotaur" <dáng a|b|c> cho game bắn tọa độ, đặt nằm ngang, đầu búa hướng sang phải.
Đầu búa là đầu bò đực, hai sừng ngà cong là mũi nhọn, kim loại xám sắt, cán ngắn quấn da nâu, mắt tím sẫm.
Đọc rõ hình dáng ở 20 px. Không có tay, không có nhân vật.
```
```
<dán khóa phong cách>
Dạng Pow của "Búa Minotaur": cầu năng lượng tím đậm và hồng đỏ có hình bóng đầu bò hai sừng, lõi trắng-vàng,
đuôi lửa, đặt nằm ngang, hướng sang phải. Cùng chi tiết nhận diện với búa thường (hai sừng cong), to và dữ hơn.
Đọc rõ hình dáng ở 20 px. Không có tay, không có nhân vật.
```
Nhãn, thước, số vẽ bằng Pillow, không để AI vẽ chữ.

## Trình
Cập nhật `DUYET.md` và tờ duyệt trong `out/minotaur/a1/`. Nêu khuyến nghị a, b hay c và vì sao (silhouette ở 20 px, Pow cùng họ, độ gọn khi đeo, vùng che mặt), rồi **dừng**.
