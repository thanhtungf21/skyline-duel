---
name: skyline-ingame-character
description: Thiết kế và nghiệm thu nhân vật trong trận Skyline Duel khi làm áo, trang phục trọn bộ hoặc Set hóa thân. Dùng để lập brief, căn kích thước và ma-nơ-canh, rà dáng và lớp sprite, hoặc chuẩn bị ảnh duyệt Godot ở hai cỡ chơi.
---

# Thiết kế nhân vật trong trận Skyline Duel

Tìm gốc repo có `project.godot` và `equipment/battle_avatar.gd`. Đọc [quy trình hai cổng](../../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau) và dùng [phiếu nghiệm thu](references/nghiem-thu.md) từ lúc lập brief.

## Chọn mẫu chuẩn

- **Áo hoặc Set model B.** Dùng ma-nơ-canh `art/equipment/body/chuan/fit/` trên nhánh đích, với Phi công làm đối chứng. Giữ hình bóng thân, tỷ lệ đầu, cổ, vai, khớp tay và đường đế trong trận. Tạo khác biệt bằng bảng màu, vật liệu và họa tiết. Tách cánh, đuôi, áo choàng thành lớp có điểm gắn riêng.
- **Set hóa thân đổi hình bóng.** Chỉ đi theo nhánh này khi brief nêu rõ thay hình dáng hoặc người dùng đã chọn hướng đó. Cổng A phải chỉ ra điểm tì, hình bóng, gốc tay, điểm đeo và cách cầm của mỗi cơ chế vũ khí áp dụng. So với Phi công và giữ hợp đồng va chạm, đặt chân và điểm phóng đang chạy, trừ thay đổi gameplay được giao riêng. Tra [thiết kế Set hóa thân](../../design/set-hoa-than.md#tiêu-chí-nghiệm-thu-cho-hóa-thân-đầu-tiên). Các đề xuất cũ trong tài liệu cần được đối chiếu với rig và quyết định trên nhánh đích.
- **Vũ khí, mũ, kính và tóc là lớp ghép.** Khi cần tạo hoặc thay các món này, dùng [skill trang bị](../skyline-equipment-art/SKILL.md) cho mẫu prompt và cách đặt từng món. Điểm gắn lấy từ ma-nơ-canh và bản ghép đã duyệt. Đối chiếu riêng chính diện nếu Set đổi cả chân dung. [Hệ tọa độ model B](../../design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b)

## Cổng A · Duyệt thiết kế

Ghi mã task, loại Set, thân và nhánh đích, chủ đề, màu chủ đạo, dấu hiệu nhận diện, phần che có chủ ý và danh sách lớp. Chồng thiết kế lên ma-nơ-canh ngay từ concept. Đặt mẫu mới cạnh Phi công hoặc mẫu hiện tại trên cùng gốc chân, cùng tỷ lệ và cùng tư thế. Gắn nhãn các mốc cổ, vai, chân, nắm và lưng cần kiểm. Trình dáng nằm chờ, dáng cầm, các tư thế đặc trưng và chính diện nếu thuộc brief. Ghi chỗ còn cần người dùng quyết, rồi dừng chờ duyệt.

## Cổng B · Duyệt bản nháp Godot

Tách PNG RGBA và mặt nạ cần thiết từ concept đã duyệt trong `captures/`. Dùng đúng gốc và khung từng ô. Kiểm lớp nguồn bằng `fit_check.py` khi đã có cấu hình tương ứng. Nếu chưa có cấu hình, đo trực tiếp so với ma-nơ-canh, nêu cách đo và lưu ảnh chồng.

Dựng bằng rig và phép đặt của nhánh đích. Chụp qua màn hình ảo, dùng cùng sân, góc, đồ phối và trạng thái cho hình mới và hình đối chứng. Trình phiếu có ảnh Godot 960×540 và 640×360, crop điểm tiếp xúc và kết quả từng mục. Ghi mọi lệch concept và hạng mục chưa kiểm. Dừng chờ duyệt trước khi thay `art/`, catalog hay rig. [Chụp màn hình ảo](../../workflow/screen-capture.md)

## Tích hợp và bàn giao

Dùng đúng phiên bản qua Cổng B, chạy các bộ test liên quan trong phiếu và chụp lại trên scene thật. Ghi ảnh nghiệm thu, kết quả test và trạng thái chờ duyệt vào hồ sơ SD-11. Với yêu cầu chỉ rà soát, trả phiếu có số đo và ảnh chứng minh.
