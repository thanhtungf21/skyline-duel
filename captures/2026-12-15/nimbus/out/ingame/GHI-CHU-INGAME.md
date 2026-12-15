# SD-11 · Nimbus vũ khí · Cổng B

**2026-12-15 · Bản nháp Godot chờ duyệt.** Nguồn hình là đúng ba hàng đã duyệt trong ảnh cổng A, gồm hàng 1 lam, hàng 2 lá A và hàng 4 đỏ A. Godot lấy cấp +5, +9, +12 từ hồ sơ giả trong bộ nhớ rồi đọc hạng bằng GearRank.tier_of. Các ảnh chụp dùng cửa sổ ảo Xvfb. Hiệu ứng được vẽ trong callback của avatar, ngay trước rig. Sét, bong bóng và vũng sáng hạng vũ khí cũ vắng mặt trong bản nháp. Ca front bật riêng trả viewport alpha rỗng. Bản game và save thật nằm ngoài phạm vi thử.

| Bằng chứng | Nội dung |
| --- | --- |
| [Màn Godot](tren-man-that.png) · [Ảnh nguyên màn](man-that/) | 30 ảnh hiện hành của năm khung × hai độ phân giải × ba mốc, cùng 12 ảnh phương án căn hai ghế. Tờ ghép có cỡ 1:1 và 2×. |
| [Concept cạnh Godot](so-sanh-concept.png) | Cùng góc, bộ Phi công, vùng Túi và phóng 2×. |
| [Khung và nhãn](vua-khung.png) · [Số đo](ket-qua-kiem.json) | Năm khung tại 960×540 và 640×360, có phương án trước/sau cho hai ghế. |
| [GIF Túi lam](chuyen-dong/tui-5.gif) · [lá](chuyen-dong/tui-9.gif) · [đỏ](chuyen-dong/tui-12.gif) | Cỡ Túi tại 960, 6 s / 6 s / 9 s. |
| [GIF ghế nhỏ lam](chuyen-dong/ghe-nho-5.gif) · [lá](chuyen-dong/ghe-nho-9.gif) · [đỏ](chuyen-dong/ghe-nho-12.gif) | Ghế Khiêu chiến tại 960, dùng phương án căn thẻ thật. Clip 6 s / 6 s / 9 s. |
| [Hai bảng màu viền Túi](vien-o-tui.png) · [Bật và tắt thở](tho.png) | Cùng ô Vũ khí 52×52 và cùng mức nâng. Tắt thở mặc định trong ảnh và GIF. |
| [Texture](texture/) · [Mã xuất](xuat-texture.py) · [Mã vẽ](nimbus_nhap.gd) | 4 texture normal RGBA ở 512 và 256. Mỗi tệp có tâm canvas chung. |
| [Đo mũ tóc](so-do-mu.json) · [Chi phí](chi-phi.json) | 80 tổ hợp rig và lượt vẽ Canvas trong viewport riêng. |

## H cố định

Đề xuất **H = 53 rig px**, trung vị của 80 tổ hợp gồm 8 lựa chọn mũ × 5 lựa chọn tóc × 2 rig. Đây cũng là H của bộ Phi công dùng trong ảnh duyệt. Đo trong Godot ở scale 1, chân tại y=72, ảnh đứng góc 26°, tắt bóng chân, lấy pixel đầu tiên có alpha >40/255. Vòng dùng D = **55,65 rig px** và tâm cao **33,125 rig px** trên chân. Mép dưới danh nghĩa cách chân 5,3 px, mép trên cách chân 60,95 px. Mào Tù Trưởng cao 63 ở ca đo, nên đỉnh mào cao hơn đỉnh vòng danh nghĩa 2,05 rig px và vẫn đi trước vòng.

| Mũ | Số phối | H nhỏ nhất / trung vị / lớn nhất |
| --- | ---: | --- |
| Để trống | 10 | 49 / 51 / 53 |
| Mũ lưỡi trai Mây | 10 | 51 / 51 / 51 |
| Mũ Phi công | 10 | 53 / 53 / 53 |
| Mũ Thuyền trưởng | 10 | 53 / 53 / 53 |
| Mào Tù Trưởng | 10 | 63 / 63 / 63 |
| Mảnh mũ bộ Phi công | 10 | 53 / 53 / 53 |
| Mảnh mũ bộ Bưu tá Mây | 10 | 52 / 52 / 52 |
| Mảnh mũ bộ Thuyền trưởng | 10 | 53 / 53 / 53 |
| Mũ Trinh sát, Mũ La bàn | — | Catalog ẩn cả hai. Rig hiện hành bỏ khỏi loadout. |

| Tóc | Số phối | H trên đầu trần | H của mọi phối |
| --- | ---: | --- | --- |
| Để trống, hai tóc mặc định theo rig | 16 | 49–51 | 49–63 |
| Tóc Ngắn | 16 | 49 | 49–63 |
| Tóc Rối | 16 | 51 | 51–63 |
| Tóc Nâu cúp | 16 | 51–53 | 51–63 |
| Tóc Vuốt xanh | 16 | 51–52 | 51–63 |
| Tóc Buộc, Tóc Bạc xéo | — | — | Còn trong catalog, chưa có ánh xạ layer model B cho ô tóc. |

Tóc mặc định nữ đi qua ca ô tóc trống. Tóc của set hóa trang đi theo set, không thuộc danh mục tóc có thể gắn riêng.

## Texture và chuyển động

Các texture xuất từ các hàm tạo nét trong nguồn cổng A. Mốc lam dùng draw_tide_wide, lá dùng layer (1, 0), đỏ dùng (2, 0) và (2, 1). Ấn đỏ giữ scale 0,73 của nguồn và được đặt giữa canvas vuông cùng kích thước vành. Bản màu lá và đỏ lấy LIGHT của nguồn. Viền tối được quy đổi bán kính từ cỡ trình bày concept sang cỡ raster để ổn định khi mipmap. Khi đo, D nhìn thấy lấy theo hộp alpha >25/255. Lớp ấn ghi cả bề ngang và dọc vì hình lục giác có hướng ban đầu.

| Lớp | Rộng × cao nhìn thấy / cạnh PNG 512 | Rộng × cao nhìn thấy / cạnh PNG 256 |
| --- | --- | --- |
| Vành lam | 83,98% × 83,98% | 84,38% × 84,38% |
| Vòng đôi lá | 84,38% × 84,38% | 84,38% × 84,38% |
| Vành đỏ | 88,28% × 88,28% | 87,50% × 87,50% |
| Ấn đỏ | 60,94% × 57,03% | 60,55% × 56,64% |

Ở cỡ màn kiểm tra, đường kính vật lý lớn nhất là 170,5 px, nên các màn dùng bản 256. Bản 512 đã chạy ở viewport thử với D 222,6 px. Cả hai cỡ dùng lọc linear có mipmap. Cache giữ các texture dùng chung, màu normal qua cùng lượt vẽ CanvasItem. Luồng tích hợp cần giữ riêng phần vẽ VFX và lượt vẽ rig, để bộ lọc của Nimbus không vô tình thay thiết lập của node vẽ nếu caller có chính sách lọc riêng.

| Lớp | Chu kỳ | Góc dự kiến sau 1 s | Ước lượng từ hai ảnh Godot cách 1 s |
| --- | ---: | ---: | ---: |
| Vành lam | 22 s | +16,364° | +16,36° |
| Vòng đôi lá | 14 s | +25,714° | +25,71° |
| Vành đỏ | 9 s | −40,000° | −40,00° |
| Ấn đỏ | 9 s | +40,000° | +40,00° |

Góc dương là thuận kim đồng hồ. Tìm góc bằng so sai số alpha sau khi xoay ảnh Godot t=0 về phía ảnh t=1. Ô đo chỉ có lớp cần thử, không bị avatar che. GIF dùng 180 hoặc 270 khung chụp Godot ở các bước t = i/30. Chỉ chuyển bảng màu và đóng gói GIF. Delay theo nhóm 30/40/30 ms để đủ 6 s hoặc 9 s.

## Khung và độ lệch hình

Túi cùng bộ Phi công trên concept có D 126,2 px và tâm y 168,1. Godot cho D 127,1 px và tâm y 167,5, lệch +0,9 px và lên 0,6 px. Vòng lam sáng dịu hơn ở nét rune nhỏ do lọc mipmap. Lá giữ vòng đôi và mắt tâm, viền tối rõ hơn ở vài cụm chấm. Đỏ giữ vành gần đen và ấn lục giác, đổi nhẹ độ đậm ở mối nối viền/rune do raster hóa và lọc. Màu xuất từ mã concept. Ảnh đối chiếu dùng ảnh cổng A đã lưu.

Đo phần alpha >25/255 bằng texture tại cỡ màn trước khi card cắt, lấy bao lớn nhất trên mẫu quay mỗi 5°. Với nhãn, đếm diện tích vòng giao hình chữ nhật của nhãn Chủ phòng trên cùng mẫu quay. Đây là số giao hình học. Godot vẽ nhãn con phía trên vòng, nên pixel của nhãn vẫn đọc được ở bản hiện hành.

| Khung | D 960 / 640 | Vượt mép 960 / 640 | Giao nhãn lớn nhất 960 / 640 |
| --- | --- | --- | --- |
| Túi | 127,1 / 84,7 px | 0 / 0 px | — |
| Nhân vật | 137,7 / 91,8 px | 0 / 0 px | — |
| Cửa hàng | 91,2 / 60,8 px | 0 / 0 px | — |
| Ghế Trận đơn hiện hành | 170,5 / 113,7 px | 7 / 5 px | 1.501 / 657 px² |
| Ghế Trận đơn căn thẻ | 136,9 / 91,2 px | 0 / 0 px | 0 / 0 px² |
| Ghế Khiêu chiến hiện hành | 150,0 / 100,0 px | 5 / 3 px | 1.363 / 618 px² |
| Ghế Khiêu chiến căn thẻ | 115,9 / 77,3 px | 0 / 0 px | 0 / 0 px² |

Phương án căn thẻ giữ REACH = 30 và POOL_DEPTH = 6,5, đề xuất LIGHT_UNIT tương đương H = 53 cho Nimbus. Giới hạn scale áp trên bề rộng **thẻ thật** và khoảng từ đáy nhãn +4 px tới dòng tên. Hộp fit hiện hành ở Phòng chờ rộng hơn thẻ 80 px và lấn lên trên, nên chỉ thay REACH trong công thức hiện hành vẫn để lọt ca giao nhãn. Scale ghế lớn 3,064 → 2,460, ghế nhỏ 2,695 → 2,083. Nếu cần giữ cỡ người, phải tăng chỗ cho khung về phía trên và chuyển nhãn ra ngoài vùng vòng, đồng thời dành bề rộng tối thiểu khoảng 180 px cho ghế Trận đơn ở 960 (171 px bao alpha + lề hai bên). Hai ảnh trước/sau cho phép chọn.

## Chi phí

Một avatar lam hoặc lá gửi một quad. Đỏ gửi hai quad. Viewport thử chỉ có Nimbus đã đo được 0 lượt trống, 1/1/2 lượt cho một lam/lá/đỏ. Khi vẽ tám avatar trên một CanvasItem, Godot gộp lam và lá đến 1 lượt, đỏ cần 16 lượt do hai texture xen kẽ. Với các thẻ game có rig và UI xen giữa, ngân sách bảo thủ là 8/8/16 lượt VFX. Đây là phép đếm trên Compatibility/llvmpipe, chưa đo thời gian khung trên GPU thật. Tất cả 8 texture RGBA8 đầy đủ mipmap khoảng **6,67 MiB**, trong đó cặp kích thước 256 của cả bộ chiếm khoảng 1,33 MiB và bộ 512 khoảng 5,33 MiB. [Phép đếm](chi-phi.json)

## Các điểm cần chốt và bàn giao tích hợp

1. **H** · đề xuất 53 rig px trên mọi bộ đồ. Trên Mào Tù Trưởng, mào có thể nhô qua đỉnh vòng 2,05 rig px.
2. **Ghế Phòng chờ** · chọn bản căn vùng thẻ thật đã chụp hoặc nới vùng ghế để giữ scale avatar hiện hành.
3. **Viền ô Túi** · giữ vàng/tím/đỏ hiện hành, hoặc chọn lam #0FA4FF, lá #0AAA2D, đỏ #D70A19 với đúng độ dày và nền ửng của từng hạng.
4. **Thở** · chọn tắt như GIF, hoặc bật alpha 84–100%, chu kỳ 2,5 s, cùng góc và kích thước.

Sau duyệt, đặt bốn cặp texture dưới art/equipment/nimbus/, bật mipmap khi import và cache cho mọi avatar. Thay vũng sáng, bong bóng và sét vũ khí trong equipment/gear_rank.gd. figure_stage.gd cấp scale rig trực tiếp và vẽ Nimbus một lần trước rig. Nếu chọn căn theo thẻ, truyền vùng dùng được từ ui/hub.gd. Nếu viền đổi màu, sửa bảng màu của slot_border, giữ nhãn +N và cách đánh hạng. Giữ quy tắc Phòng Công bằng đang dùng và tách hiệu ứng sét mũ/áo sang đợt riêng. Ca cần kiểm khi tích hợp là xếp lớp, cấp dưới +4, +4/+8/+12, Công bằng, hai độ phân giải, ngưỡng texture và đường vẽ trong trận. Chạy ui_smoke và avatar_layers, dựng lại ảnh avatar cùng bộ Phi công và Mào Tù Trưởng. Chỉ bước tích hợp mới sửa tệp game.

## Dựng lại

Chạy xuat-texture.py từ cây repo đầy đủ bằng Python 3, Pillow và Pycairo. Chạy do-mu.gd, chup-ingame.gd, do-chi-phi.gd trong Godot đã import trên Xvfb. Truyền đường dẫn JSON ảnh đo mũ cho do-mu.gd, và đường dẫn tuyệt đối thư mục ingame cho hai script còn lại, sau dấu --. Dùng thư mục dữ liệu Godot tạm riêng. Sau đó chạy dung-to-ingame.py --with-gif để xuất tờ và mã hóa khung hình. Có thể chạy chup-ingame.gd với --static-only, rồi --motion-only để chụp lần lượt.

## Kiểm bản bàn giao

- Xuất lại tờ concept từ nguyên bản dung.py sang tệp riêng. So từng pixel thì trùng với v3-ba-moc-3.png đã có. Bản lưu duyệt trong screenshots có sai khác RGB trung bình khoảng 2,5–2,7/255 so với PNG nguồn, vì vậy tờ bên cạnh Godot lấy đúng ảnh trong screenshots.
- ui_smoke trên bản sao của game hiện hành đạt. avatar_layers in PASS nhưng có lỗi chỉ số PackedVector2Array tại tests/avatar_layers.gd dòng 756 trên bản sao giữ nguyên mã game. Ghi nhận lỗi nền riêng, chưa coi suite này sạch.
