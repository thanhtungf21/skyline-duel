# SD-02 · Prompt cổng A

Công cụ: imagegen tích hợp. Một lượt tạo; không sửa ảnh bằng AI. Ảnh gốc `source.png` được đổi kích thước thành 1920×1080; `render.py` vẽ nhãn, khóa, vùng bấm và vùng UI, rồi thu nhỏ. Hai ảnh tham chiếu nằm trong `../../ref/`.

```text
Use case: stylized-concept. Create a brand new 16:9 game lobby background illustration for Skyline Duel. Reference 1 is ONLY for general principle of central plaza and a ring of buildings; do not copy buildings, colors, names, layout specifics, logos or characters. Reference 2 only for chunky dark outlines, flat cel shading and chibi aesthetic. Three-quarter top-down view of one floating island, nine DISTINCT separated buildings with space above them for labels, linked by pale stone paths to plaza with toy cannon fountain at center (50%,57%). At approximate x,y screen percentages: giant circular main arena with cream/teal striped canvas, brass, glowing gate (50,38); fenced training yard, three targets, toy cannon, teal roof hut (23,42); brick orange forge, anvil, white chimney smoke (21,66); colorful awning market stalls and tiny tethered cargo balloon (37,75); wood pier and big orange balloon airship (77,37); slim purple cone tower with star (37,19); cream three-story wind academy with brown roof, windmill and telescope (65,19); smaller round team arena with two opposing flags (62,74); cliff arch with pale blue wind vortex (79,61). Clear recognizable silhouettes; avoid overlapping buildings. Floating island has layered rock, roots and vines, above sea of clouds, distant islands. Keep x 0–30%, y 0–17%; x 35–85%, y 0–8%; x 90–100%, y 15–80%; and bottom y 88–100% clear sky/clouds for UI. 2D art, rounded chunky shapes, thick warm brown outline, flat colors with one cel shade, upper left lighting, blue sky, cream stone, teal and mint, brass, orange accents. No text, no letters, numbers, logos, interface, frames, watermarks. Not 3D, not painterly. Landscape 16:9.
```

## Kiểm tra

- Ảnh gốc 1672×941, phóng lên 1920×1080; không phải độ phân giải gốc 1920×1080.
- Đỉnh tháp và chong chóng lấn dải ví, khí cầu lấn cột phải. Một phần vách đảo ở dải đáy; xem `sanh-vung-ui.png`. Chưa đạt yêu cầu vùng trống.
- Khoảng trống 8% phía trên mái không đủ cho tất cả nhãn; nhãn minh họa che một phần mái hoặc vật thể, đặc biệt tháp, học viện, chợ, đấu đội và hang. Các khung nét đứt chỉ ước lượng, chưa là polygon tương tác.
- Ảnh 640×360 có chữ trạng thái rất nhỏ; chưa đạt điều kiện đọc rõ. Cần sửa bố cục và cỡ nhãn trước khi làm ingame.
