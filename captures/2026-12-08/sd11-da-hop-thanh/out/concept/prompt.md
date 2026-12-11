# SD-11 · Cổng A · Đá Hợp thành

Chỉ dẫn tạo hình đã dùng để vẽ thủ công bằng Python/PIL trong `dung-to.py`. Các mảng màu và nét khắc được dựng ở độ phân giải cao rồi thu nhỏ từ cùng một bản vẽ.

## Chỉ dẫn tạo hình

Dựng tám icon 2D theo phong cách Skyline Duel. Lấy đường bao đá thô và các mặt vỡ lệch của C1 bạc, đường bao khiên và mặt cắt lớn ở giữa của C5 cầu vồng từ bộ đá cường hóa lượt 3 đã duyệt. C1 thể hiện đá thô với các góc nhỏ không đều. C5 mài thành khiên, có đỉnh, mũi và mặt phẳng rõ hơn. Theo mục 6 của brief cường hóa, dùng mảng màu phẳng cho bề mặt và một cạnh sáng trắng phía trên trái. Các góc ngoài hơi bo, nét viền xanh than dày khoảng 4% bề rộng viên. Dùng bốn tông mỗi họ cho mặt chính, mặt bắt sáng, mặt tối và lòng khắc.

| Họ | Màu chính | Ký hiệu trên cả C1 và C5 |
| --- | --- | --- |
| Chu Tước · Công | `#d96752` đỏ cam | Ba lông chim lửa xòe từ một gốc, đầu lông vuốt nhọn |
| Huyền Vũ · Thủ | `#6885c5` xanh dương | Mai rùa lục giác có ô giữa và các đường chia giáp |
| Thanh Long · Nhanh | `#6b9b45` lục | Hai nét gió cuộn thành hai vòng |
| Bạch Hổ · May mắn | `#9d69b6` tím | Ba vết vuốt cong song song, thuôn về đầu rạch |

Đặt ký hiệu trên mặt chính. Cho lòng khắc tối hơn mặt đá và viền đá bắt sáng mảnh ở mép dưới. C1 dùng mép khắc mềm hơn C5. Ưu tiên khối ký hiệu liền và đủ tương phản ở 19 px. Giữ màu chủ đạo ở cả hai cấp để nhìn màu nhận ra họ. Không gradient, hào quang, hạt sáng, nền ô, khung, chữ hay số trong icon.

## Tham chiếu đã dùng

- Bộ đá cường hóa lượt 3 là mốc hình dáng và là nguồn ảnh C1/C5 ở hàng so sánh. C1 lấy từ ảnh nguồn lượt 2 được dùng lại trong tờ lượt 3. C5 lấy từ ảnh nguồn C4–C5 lượt 3. Mục 6 của brief cường hóa hướng dẫn làm phẳng các mặt và bỏ lõi sáng.
- `teleport.png`, `freeze.png` và `stealth.png` trong `art/items/illustrated/` là mẫu nét, ánh sáng và cách gom mảng.
- `ref-gunny41-ngoc-thuoc-tinh.png` (DDTank41, commit `7fcb552`, gói `gemstone`) dùng để quan sát cách đặt dấu lên mặt ngọc. Các biểu tượng và đường bao Gunny không được dùng trong bản dựng.
- Hàng icon hiện tại lấy từ Godot bằng `chup-s-stone.gd`, gọi `S.stone` với bốn màu từ `Stones.COLORS` trên màn hình ảo Xvfb.

## Tờ duyệt

Dùng PIL đặt nhãn và xếp các cỡ 192, 56, 32 và 19 px. Đặt hàng 19 px trên nền HUD `#183c37` và nền Túi `#faf4e6`. Đặt từng viên Hợp thành ở bên trái viên Cường hóa cùng cấp trong các hàng 56 và 19 px. Cuối tờ là bốn icon hiện tại. Tiêu chí duyệt là ký hiệu nhìn thấy ở 19 px, hình ký hiệu đọc được từ 32 px và bốn màu tách rõ. Dừng ở Cổng A để chờ duyệt ký hiệu, màu và cách phân biệt hai loại.
