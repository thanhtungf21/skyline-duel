# SD-11 · Set Nhẫn Giả Gió

`outfit_male_wind_ninja`, Set khung nam model B. Ngoại hình gốc H7. Vai trò là Set che cả đầu và thân. Giá và nguồn nhận sẽ chốt khi tích hợp. Chi tiết và tiêu chí nghiệm thu ở [thiết kế](../../../docs/design/set-nhan-gia-gio.md).

## Cổng A · Duyệt concept

- `ninja-dau.png` · Hai góc tóc và mặt nạ cạnh đầu B.
- `ninja-dung.png` · Thân đứng và hình ghép cạnh Phi công.
- `ninja-nam-bo.png` · Nằm chờ, bò A, bò B cạnh ba dáng Phi công.
- `ninja-cam.png` · Thân rời, hai khúc tay, cầm Pháo hai hướng và minh họa đeo Pháo sau lưng.
- `ninja-nho.png` · Đối chiếu cỡ màn hình 960×540 và 640×360 trên nền Bến Mây.

Dừng ở đây để duyệt tóc, mặt nạ, dáng bò, độ dài khăn và độ đọc ở hai cỡ. Hình dựng bằng ImageGen tích hợp và trình bày thành tờ so sánh. Các mốc đánh dấu lấy từ ma-nơ-canh. Kích thước khung xem tỷ lệ lấy từ màn hình đích, với đầu và thân nằm thu theo hệ số model B. Tờ cầm Pháo dùng hình mô phỏng và lật ngang để xem hướng còn lại. Hình nguồn nằm trong `nguon/`, prompt ở [PROMPTS.md](PROMPTS.md).

## Cổng B · Bản nháp ingame

Chỉ bắt đầu sau khi người dùng duyệt cổng A. Tách lớp tóc/mặt nạ khỏi đầu, dựng thân và tay trên đúng khung, kiểm mốc cổ, mắt, vai, khớp tay, đế bằng `tools/fit_check.py` nếu áp dụng. Dựng nháp cô lập trong `captures/`, chụp Godot 960×540 và 640×360 trên màn hình ảo, kiểm Pháo và các vũ khí còn lại ở hai hướng. Dừng để duyệt bản ingame trước khi tích hợp.
