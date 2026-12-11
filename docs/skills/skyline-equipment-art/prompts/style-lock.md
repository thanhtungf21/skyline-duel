# Khóa phong cách ảnh trang bị

Dán khối này vào **mọi** prompt tạo ảnh trang bị để cả bộ đồng nhất. Luôn đính kèm ảnh tham chiếu của một món đang có cùng loại: áo dùng `art/equipment/outfit_male_pilot_battle.png`, vũ khí dùng một ảnh trong `art/equipment/arsenal/`, phụ kiện dùng sheet tương ứng (`hat.png`, `glasses.png`, `hair.png`).

```
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ.
Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ, bảng màu bão hòa vừa,
ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên đối tượng.
```

Quy ước chung:

- Hướng nhìn: ba phần tư quay phải, như bản ghép đã duyệt trong [khung xương](../../../design/avatar-layering-and-animation.md#11-khung-xương-và-luật-gắn-phụ-kiện).
- Không đưa mũ, kính, vũ khí hay tay giữ đồ vào ảnh áo. Mỗi món ở lớp riêng.
- Ảnh phải tách nền sạch. Viền bị lem xanh thì sinh lại, không sửa tay.
- Phong cách B: món vẽ chồng lên ma-nơ-canh của ô trên đúng khung, rồi chạy `tools/fit_check.py`. [Body size chuẩn](../../../design/body-size-chuan.md)
- Sau khi sinh, so cạnh ảnh tham chiếu ở cùng tỉ lệ. Lệch nét viền hoặc tỉ lệ đầu–thân thì bỏ và sinh lại.
- Viền trong trận khoảng 1,5 px màn hình ở 1080p (chấp nhận 1,2–2,0). Đo bằng `tools/measure_outline.py` trên ảnh đã cắt; viền mảnh quá thì làm đậm bằng `tools/thicken_outline.py`, dày quá thì làm mảnh bằng `tools/thin_outline.py`. [Quy chuẩn](../../../workflow/asset-requests.md)
