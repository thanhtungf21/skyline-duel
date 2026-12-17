# SD-02 · C0c · Khóa phong cách V25c

Mẫu cổng A chờ duyệt. Hướng nét bám khóa chung với nhân vật MB-22. Nền đảo dùng bản V2.5 đã duyệt.

## Khối tiếng Anh · Công trình và khung

```text
Original 2D casual game art for Skyline Duel. Preserve its silhouettes, camera
and landmark placement. Use softly blended value groups and one upper-left sun.
Tint the outer contour with the adjacent material hue, using 30% of the local
HSV value and adding 10 saturation points. At source size apply 4.8 px to
1024 px buildings and 3.5 px to the 1536×384 HUD atlas. Antialias the outer
edge; fade it progressively toward zero through the upper-left 100°–190°
normal sector. Keep the lower-right contact edges legible at 640×360.
Use roughly 2 px material-tinted interior seams on building joins, with
lost lines in bright areas and no black. Keep highlights narrow.

Keep amethyst and cream arena canvas, teal flags and banners, cream columns,
walls and steps. Use warm gold on the central arches, column bands and railing
loops with #A66122 shade, #DFAA43 body and thin #FFF3D5 reflected highlights.
Target 10–14% gold and at least 50% median lit HSV saturation for the arena.
Keep the terracotta forge roof, warm brick, blue-gray anvil, brass gear and
orange fire. Keep flowers and stones at ground level. Target 1.5–4% dark pixels
on each building.

Render source HUD frames straight-on: avatar plate with inner rim, wallet,
right-side button, tray and primary button. Thicken gold rims about 1.5×
and add fine metal edging at the ends of the wallet, tray and primary button.
Keep clear straight midsections for horizontal nine-slice stretching. Place
ornaments at the ends and leave the middle edge clear. Gold occupies 17–22%
of the visible strip. Keep the locked tile muted and the lock readable.
Render without text, digits, logos, external shadow or glow.
```

## Khối tiếng Anh · Nền đảo

```text
Paint original Skyline Duel floating-island terrain with the existing layout
as a coordinate lock. Preserve coastline, altitude breaks, cream stone
footpath routing, plaza dimensions, fountain anchor and lawn boundaries.
Leave quiet flat terrain beneath every building footprint and around label
anchors. Use saturated grassy planes, yellow-green in sunlight and deeper
green in shadow. Give cream paths softly shaded edges and sparse joints.
Cluster round tree canopies along the island rim, with upper-left highlights
and small rose, violet and yellow flowers. Layer two or three strata of
mauve and blue-gray rock with soft clouds and light mist under the cliff.
Use thinner outlines than buildings, lost edges in lit areas and almost no
linework on grass or paths. Paint near-to-far depth with color and values.
Leave the fountain as the plaza prop. Keep the plate free of buildings,
characters, text, logos and UI. Check label contrast at 960x540 and 640x360.
```

## Chỉ tiêu và số đo trên mẫu

Hàm HSV của C0b đếm pixel có alpha ≥ 128. Vàng gồm các pixel ánh lửa lọt ngưỡng. Trung vị S bỏ các pixel V < 0,25. [Bảng đo V2, V2.5 và V25c](do-so.txt)

| Mẫu V25c | Vàng | Tối | S trung vị | Đối chiếu brief |
| --- | ---: | ---: | ---: | --- |
| Sân Đấu | 13,31% | 3,32% | 55,76% | Đạt vàng 10–14%, tối 1,5–4% và S ≥ 50%. Đá mặt sáng vẫn kem, phần bóng ngả hồng đào. |
| Xưởng Rèn | 8,91% | 2,82% | 72,11% | Đạt tối 1,5–4%. Mép gạch, ngói và đe tách rõ ở 960×540. |
| HUD | 21,79% | 12,45% | 78,87% | Đạt vàng 17–22%, sát đầu trên của dải. Năm mảnh có viền. |
| Nền đảo | 1,81% | 1,38% | 71,06% | Đo lại ảnh nền V2.5 dùng trong cả hai bản ghép. |

Viền dựng 4,8 px trên công trình và 3,5 px trên HUD, tính từ biên alpha ≥ 128 và có khử răng cưa. Màu lấy từ pixel liền kề phía trong. Hệ số V là 0,30, cộng 10 điểm S, với chuyển tiếp 35° ở mỗi đầu cung sáng. Tỉ lệ tối là phép đo cả ảnh, gồm cả vùng bóng trong công trình. Kiểm tra viền ở chân bậc Sân Đấu, chân đá và đe bên phải Xưởng trên ảnh 640×360. Bề dày 2 px của nét trong và hệ số 1,5× của gờ vàng là thông số giao vẽ. Mức gờ theo từng mảnh thay đổi theo hình đã tô.

## Phân tích concept Sảnh

1. **Thành phần.** Hai công trình mẫu có viền định hướng sáng, nét phân mảng và vùng vàng xác định. HUD gồm avatar, ví, nút cột phải, dock và nút chính.
2. **Chức năng.** Viền giúp công trình nổi trên cỏ và đường sáng. Vòm vàng nhận diện Sân Đấu. Gờ vàng giữ mép khung dễ thấy, với hai đầu định hình vùng chứa và phần giữa có thể kéo dài.
3. **Đối chiếu Sảnh hiện tại.** Mẫu dùng bố cục và nhãn từ ảnh Godot C0, đặt công trình theo `layer_rect` trên nền V2.5. HUD V25c trình riêng. Ô thứ ba của tờ kiểm nét dùng concept Phi công nam chính diện NV0.
4. **Cách dựng.** Viền dựng bằng `vien.py`. Phần tô sửa bằng ImageGen rồi căn và ráp trong biên alpha gốc bằng `rap.py`. Hai bên atlas HUD chừa 4 px trước khi đặt viền. Mảng tô avatar pha 65% lượt sửa, mảnh đá tím lấy mặt tô V2.5. Kiểm ví, dock và nút chính bằng kéo phần giữa thêm 160 px với chiều cao cố định. [Bản thử kéo ngang](kiem-hud-keo-ngang.png)
5. **Màu và phong cách.** Mái Sân Đấu tím xen kem, cờ xanh ngọc, hai vòm vàng, đá kem với bóng hồng đào. Xưởng Rèn giữ mái đỏ cam và đe xanh xám. Nét đậm theo vật liệu, rõ hơn ở mặt khuất sáng và nhẹ đi ở mép trên-trái.
6. **Prompt bàn giao.** Dùng hai khối tiếng Anh trên cùng [nhật ký prompt](PROMPTS.md) để tái lập các chỉnh sửa. Tham chiếu tờ ba phiên bản, ảnh ghép 960×540 và 640×360, rồi dừng ở cổng A để duyệt màu và nét.

## Điểm chờ duyệt

- Sân Đấu có dùng sắc hồng đào trong bóng đá như mẫu hay giảm về kem trung tính.
- Chốt gờ vàng HUD ở mức hiện tại hay chọn gờ mảnh hơn trong dải 17–22%.
- Độ hợp nét với Phi công nam chính diện NV0, nhất là độ đậm của nét trên mặt sáng.
