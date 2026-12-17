# SK1 — Thao tác và script

Tờ SK1 dựng bằng Pillow từ ảnh trong dự án. [Script dựng toàn bộ PNG và hai JSON](dung-sk1.py) đặt cạnh báo cáo. Chạy bằng Python 3 từ gốc dự án.

~~~bash
python3 captures/2026-12-17/chibi-v2/out/sk1/dung-sk1.py
~~~

| Bước | Cách đo và thao tác |
| --- | --- |
| Đo ba ảnh NV0d | Đặt lưới 25 px lên crop 1:1. Đọc biên rõ tại cổ áo, hướng dốc vai, khuỷu, chỗ hẹp cổ tay, đầu ngón, sườn hông, nếp đáy quần, gối và mép cổ giày. Lấy trục chi từ giữa hai mép. Đọc vùng thấp nhất của alpha ≥128 để đặt đường đế y1560. Đỉnh sọ, tai khuất và mày nữ ẩn dùng mốc NV0e tạm. Tọa độ trong script theo ảnh nguồn. |
| Đo A1 | Đọc so-do-A1.json cùng ảnh guide. Trừ từng tọa độ x/y khi hai mốc tương ứng, riêng đáy quần và đế dùng Δy. Tính độ dài bằng khoảng cách Euclid giữa hai tâm khớp. Các sai số xương là mức đo ảnh minh họa. |
| Đo hai tờ concept trận | Crop bốn dáng theo hộp ghi trong JSON, giữ tọa độ trên ảnh gốc 2172 × 724. Đặt lưới 50 px, đọc tâm vai, khuỷu, tay, hông, gối, cổ chân. Đo sọ–cằm dọc ảnh; sọ dưới mũ, phần chi xa và khớp bị che là ước lượng. Gốc mắt, cằm, tai, mi và miệng đọc trên crop quỳ đầu tờ rồi đối chiếu chân dung B. Đo độ cao hình bao ở thành phần alpha ≥128 liên thông lớn nhất trong crop. |
| Góc và hệ H | Mỗi đoạn ghi độ dài tuyệt đối và chia cho H. Góc toàn cục lấy atan2(dy, dx), dương theo chiều kim đồng hồ. Hiệu góc là khớp cục bộ giữa hai đoạn kề, hông lấy trục thân đảo chiều. JSON có hai chi mỗi dáng. Khối T3r đọc trực tiếp sáu dáng đã chốt, tách khỏi góc NV0 và số đo hiện trạng. |
| Dựng khung mặt trận | Dùng fit/head_side.png của Model B để hiển thị khung nền trên tờ. Lấy y366, y1098 và các neo (922, 790), (605, 862), (700, 1060) theo tài liệu tọa độ. Đo biên cửa mắt và tròng trên hai đầu concept, đưa kích thước về H = 732 px, bố trí lại theo neo khóa. Chấm tím là neo đề xuất dựng mặt B. |
| Dựng tờ cỡ thật | Dán ảnh Cầu Vồng 960 và 640 đã lưu ở đúng cỡ gốc. Đọc hộp P1 từ pixel ảnh. Cắt pose NV0 và thu đều với hệ số 33/H ở 960, 22/H ở 640, dùng cùng đường sàn ở mỗi hàng. Tờ kính đọc origin/size của glasses_round_side, đặt theo mắt chuẩn và chiếu về crop concept. Vùng zoom của P1 và mẫu kính phóng theo nearest-neighbour để nhìn pixel. |
| Rà nguồn runtime | Đọc avatar_rig.gd, battle_avatar.gd, style_b_art.gd, profile_avatar_art.gd, catalog.json, layers.json, hand_layer.json, MatchRules và Arena. Dùng ảnh thật đang lưu làm đối chứng cho game. Số liệu mô tả bản đang mở, góc bổ sung là đề xuất dựng hình trong khung luật hiện tại. |
| Duyệt sản phẩm | Kiểm đủ bốn hình chồng, hai tờ khung mặt, hai tờ vùng/cỡ, hai JSON đọc được và không có điểm ngoài canvas. Ảnh đầu và cảnh đều lấy từ repo. |

Nguồn số đo, lựa chọn vùng dự kiến và các giới hạn đọc nằm trong [PHAN-TICH.md](PHAN-TICH.md). Dừng tại cổng A.
