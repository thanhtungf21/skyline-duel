# SD-02 · Bản nháp Godot chờ duyệt Cổng B

## Lượt 2 (2026-12-07): nhãn chữ nổi và HUD dạng biểu tượng

Làm theo phương án 2 của review. Bản lượt 1 giữ ở `preview-v1.gd`, `capture-v1.gd` và `v1-chup-*.png`.

| Trạng thái | 960×540 | 640×360 |
| --- | --- | --- |
| Bình thường | [Ảnh](chup-960-thuong.png) | [Ảnh](chup-640-thuong.png) |
| Rê Sân Đấu | [Ảnh](chup-960.png) | [Ảnh](chup-640.png) |
| Rê Bến Khí Cầu | [Ảnh](chup-960-hover-ben-khi-cau.png) | [Ảnh](chup-640-hover-ben-khi-cau.png) |
| Rê nút Túi | [Ảnh](chup-960-hover-tui.png) | [Ảnh](chup-640-hover-tui.png) |
| Rê nút Nhiệm vụ (khóa) | [Ảnh](chup-960-hover-nhiem-vu.png) | [Ảnh](chup-640-hover-nhiem-vu.png) |

- **Chữ:** Baloo 2 ExtraBold (`art/fonts/Baloo2-Variable.ttf`, trục `wght` 800, giấy phép `OFL-Baloo2.txt`), hinting Light. Nhãn công trình cỡ 18, chữ kem, viền nâu `#3b2414` 8 px, bóng đen 32% lệch 2 px, **không còn tấm nền**. Công trình khóa: chữ xám kem kèm huy hiệu ổ khóa tròn. Rê chuột: chữ vàng `#ffd75e`.
- **640×360:** capture dùng `size_2d_override` giống stretch `canvas_items` của game, nên chữ raster đúng cỡ cuối thay vì thu nhỏ ảnh 960.
- **Trên trái:** ảnh đại diện tròn viền đồng (bấm mở Nhân vật), huy hiệu cấp, tên, thanh kinh nghiệm. Bỏ dòng tên game.
- **Trên phải:** ba ô số dư dạng viên thuốc trong mờ, đồng xu tràn mép trái, nút "+" xanh chỉ ở Xu. Nút bánh răng Cài đặt ở góc.
- **Cột phải:** Nhiệm vụ, Sự kiện, Xếp hạng, Bạn bè. Nút tròn màu theo nhóm, tên bên dưới, ổ khóa góc. Rê chuột hiện thẻ "Sắp có · <tên>" bên trái nút.
- **Đáy phải:** dock Nhân vật, Túi, Cửa hàng, Xưởng. Ô vuông bo 46 px, nhãn chữ nổi đè chân ô. Rê chuột: ô nhô 3 px, viền và chữ vàng.
- **Đáy trái:** nút chính "Đấu ngay" (vàng, kiếm chéo), dẫn vào Đấu 1v1 như Sân Đấu.
- Biểu tượng do Godot vẽ (đa giác tô màu, viền nâu) trong `preview.gd`, chỉ để chốt bố cục. Biểu tượng minh họa là phương án 3, đi qua hai cổng duyệt.
- `tests/ui_smoke.gd` đạt sau khi thêm font.

## Lượt 1

| Trạng thái | 960×540 | 640×360 |
| --- | --- | --- |
| Bình thường, năm công trình khóa | [Ảnh](chup-960-thuong.png) | [Ảnh](chup-640-thuong.png) |
| Rê Sân Đấu, viền sáng và thẻ “Đấu 1v1 · Vào” | [Ảnh](chup-960.png) | [Ảnh](chup-640.png) |
| Rê Bến Khí Cầu, thẻ “Sắp có · Đấu mạng” | [Ảnh](chup-960-hover-ben-khi-cau.png) | [Ảnh](chup-640-hover-ben-khi-cau.png) |

## So với concept lượt 2

- Dùng lớp trời của lượt 2 để sửa hai mép ghép và các đảo xa bị chồng. Giữ tranh đảo chính và xuất lại [PNG](lobby_map.png) cùng [WebP chất lượng 85](lobby_map.webp) ở 1440×810.
- Tách chín công trình thành PNG trong [buildings/](buildings/). Godot đọc `locked_saturation = 0.40` và `locked_darken = 0.15` từ [hotspots.json](hotspots.json), rồi giảm độ bão hòa 60% và độ sáng 15% trên lớp có alpha của từng công trình khóa. Lá bám liền lên khung đá Hang Gió nằm trong lớp của cổng.
- Nhãn Phòng Tập nằm trên mái, cách khói lò. Nhãn Bến Khí Cầu nằm bên dưới và lệch trái về chân cầu gỗ để chừa vòm Hang Gió và tách khỏi nhãn Học Viện Gió. Nhãn Sân Đấu lệch sang phải để chừa chóp cột cờ. Nhãn Học Viện Gió cao hơn để chừa chỗ cho thẻ hover của Bến Khí Cầu. Nhãn dùng Noto Serif Bold 16 ở khung chuẩn.
- Ở 640×360, cả chín tên và hai thẻ trong ảnh đọc được. Ống kính và cánh chong chóng của Học Viện Gió, cờ và ghế khán đài của Đấu Trường Đội là các chi tiết nhỏ nhất. Nhãn và ổ khóa hỗ trợ nhận diện hai công trình này.

## Kiểm tra và tích hợp sau khi duyệt

- Sáu ảnh do [cảnh preview](preview.tscn) xuất bằng [capture.gd](capture.gd) trên Xvfb. Godot kiểm được thẻ hover của cả chín nhãn. Cảnh nhận polygon bằng chuột, tính độ rộng thẻ theo chữ và tránh vùng giao diện. Các thanh giao diện dùng số dư và hồ sơ mẫu.
- Đã kiểm kích thước, alpha, sự trùng khớp từng lớp với nền PNG, vùng chừa UI, va chạm giữa các polygon và giữa các nhãn. `tests/ui_smoke.gd --fixed-fps 60` đạt trên sảnh hiện hành.
- Sau duyệt, dùng WebP và chín lớp PNG cùng gốc tọa độ, giữ `label_anchor` là tâm nhãn trong khung 960×540. Nối bốn công trình mở với luồng Đấu 1v1, Phòng tập, Xưởng và Cửa hàng, thêm focus bàn phím và chặn kích hoạt ở năm công trình khóa. Đổi dữ liệu mẫu sang hồ sơ và ví thật. Cập nhật kiểm thử sảnh rồi chụp lại hai kích thước sau tích hợp.

Có thể xuất lại tài sản bằng `python3 prep_assets.py` trong thư mục này. Để chụp lại từ gốc repo trên máy hiện tại:

```sh
env -u WAYLAND_DISPLAY PATH="$HOME/.local/opt/xvfb/usr/bin:$PATH" \
  xvfb-run -a -s "-screen 0 1920x1080x24 -nolisten tcp -xkbdir $HOME/.local/opt/xvfb/usr/share/X11/xkb" \
  godot --display-driver x11 --audio-driver Dummy --path . \
  --script res://captures/2026-12-07/sanh-ban-do/out/ingame/capture.gd
```
