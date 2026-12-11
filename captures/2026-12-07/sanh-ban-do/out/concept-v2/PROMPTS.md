# SD-02 · Cổng A lượt 2

Công cụ imagegen tích hợp; đầu vào là `../concept/source.png`. Hai lượt gọi:

1. Sửa cục bộ khán đài:

```text
Edit this exact existing game illustration. Change ONLY the small round arena at the bottom right of the plaza: add two clearly readable curved rows of low wooden spectator benches inside its circular wall, and small colorful triangular pennant bunting on its wall, making it look like a cheerful active team stadium, not a ruin. Preserve its exact original position, dimensions, two flags, gate, shape and surrounding scenery. Preserve ALL other pixels, every other building, colors, viewpoint, proportions, and frame exactly. Same thick brown outlines and flat cel shading. No text, no people, no interface.
```

2. Tạo nền trời để ghép:

```text
Generate an empty BACKGROUND PLATE for this exact chibi game illustration: a seamless bright blue sky with soft white clouds and a few tiny distant floating islands. Same exact palette and thick cel-shaded illustration style. This plate will be placed behind the existing large island to extend the sky at all four edges. Do not include any large island, foreground buildings, arena, airship, text, interface or border. 16:9.
```

`compose.py` chỉ ghép vùng khán đài của ảnh sửa vào ảnh gốc, thu tranh còn 1651×929 (86% khung 1920), đặt tại (130,80) rồi hòa mép nền trời mới. `render.py` vẽ nhãn, ổ khóa, vùng bấm, lớp xám và vùng UI; đây là bản kiểm concept, chưa phải mask/polygon dùng trong game. `so-sanh-luot-1-2.png`: lượt 1 bên trái, lượt 2 bên phải.

Kiểm tra: chóp tháp, chong chóng và đuôi khí cầu đã nằm ngoài vùng UI. Ghép mép đã mềm hơn nhưng vẫn có đảo xa lặp và dấu hòa mờ ở hai bên; chưa đạt yêu cầu mép ghép hoàn toàn sạch. Lớp làm xám dùng polygon gần đúng nên có thể phủ một ít cảnh lân cận; nhãn còn đè chi tiết ở một số vùng đông. Vùng bấm là phác thảo, chưa kiểm va chạm chính xác. Ảnh 640 cần người duyệt xem độ đọc trước khi dựng Godot. Mọi ảnh chỉ là concept, chưa làm cổng B.
