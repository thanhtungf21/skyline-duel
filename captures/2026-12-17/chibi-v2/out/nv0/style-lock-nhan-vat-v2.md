# SD-11 · MB-22 · NV0 — Khóa phong cách nhân vật v2

Bản đề xuất cổng A cho Phi công Skyline nam và nữ. Chọn mắt A làm mặc định trong bản nháp. Giữ mũ phi công da nâu, kính bay gờ đồng thau kính xanh, áo xanh mòng két, cổ lông cừu kem, khóa và huy hiệu vàng.

## Khối prompt tiếng Anh

```text
Original 2D chibi character art for Skyline Duel. Use the approved Skyline
Model B head and pose reference for geometry, eye centers and contact with
the floor. Keep the compact pilot silhouette and short limbs. Draw large
chestnut pointed locks with a glossy crown band and fine directional glints.
Use amber irises for the male pilot and teal for the female pilot. Keep eye
aperture height near 0.20H, with H from bare crown to chin. Draw a tall oval
iris with a dark-to-bright vertical gradient, two white glints (large upper
left, small lower right), and a material-tinted bold upper lid with short
lashes. Keep a minimal nose, small smile and subtly rosy cheeks.

Use peach #F9BF9F skin, rose #D98980 skin shadow and feathered #EE8D91 blush.
Use #6B3A2E skin contours, #4F271E chestnut contours, #163842 dark teal cloth
contours, #4B291D dark leather and #79501F brass seams. On the shaded
silhouette use about twice the interior line width. Lose the contour on
the upper-left light-facing edge. Use a narrow warm rim on less than a
quarter of the perimeter and two or three softly blended value tiers.
Keep the brass goggles, brown leather aviator cap and cream sheepskin clear
at playing size. Use real alpha with clean edges. No text, logo, ground
shadow, halo, detached effects or background.
```

## Quy ước đo

| Chỉ tiêu | Mục tiêu cổng A |
| --- | --- |
| H và neo mắt | H đo đỉnh sọ trần đến cằm. Ngang quay phải dùng H chuẩn 732 px, tâm mắt (922, 790). Chính diện dùng đường mắt có tâm (852, 895). |
| Mắt A / B | Chiều cao khe mắt, từ mép mí trên đến mép dưới tròng và lòng trắng, mục tiêu lần lượt 0,20H và 0,27H. Hai điểm sáng mỗi tròng. |
| Nét trong trận | Viền ngoài 1,2–2,0 px ở 1920×1080, nét trong khoảng 0,6–1,0 px. Tỉ lệ 2:1 theo đoạn có viền, không lấy trung bình qua mép mất nét. |
| Tô và nguồn sáng | Hai hoặc ba tầng sáng / trung gian / bóng, chuyển mềm. Một nguồn trên-trái, vành sáng dưới ¼ chu vi. Tóc có băng sáng và vệt sáng theo lọn. |
| Màu da và viền | Da #F9BF9F, bóng #D98980, má #EE8D91, viền #6B3A2E. Thay độ đậm theo ánh sáng. |
| Màu trang phục | Xanh mòng két và kem là hai mảng chính. Vàng đánh dấu gờ kính, huy hiệu và khóa. |

Các mã màu và bề dày nét là mục tiêu bàn giao vẽ. Raster do ImageGen tạo có biến thiên giữa dáng, độ dày viền chưa được đo ở 1080p. Kiểm lại ở bước vẽ theo khung.

## Đồng bộ Sảnh V2.5

Dùng chung với [khóa V2.5](../../../art-gunny-mobi/out/c0b/style-lock-v25.md) cho hướng sáng trên-trái, mép sáng mất nét, viền theo vật liệu, viền ngoài dày gấp đôi nét trong và 2–3 tầng tô chuyển mềm. Giữ chuyển sắc vàng ấm của vành avatar và kính bay, với áo mòng két giúp mặt và gờ vàng nổi trên nền khung. Tỉ lệ vàng và bão hòa đo cho công trình V2.5 thuộc nhóm tài sản đó. Kiểm mặt trong khung 76 px ở [tờ thử avatar](khung-avatar.png).

## Điểm dừng

Cổng A chờ duyệt mức mắt, tóc, màu tròng và độ hồng má. Sau khi duyệt mới mở NV1 để dựng đầu và mặt đúng mốc. Bản nháp NV1 có cổng B riêng trước tích hợp.
