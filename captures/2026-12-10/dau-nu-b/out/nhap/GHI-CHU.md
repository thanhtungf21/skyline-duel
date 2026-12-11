# Ảnh ImageGen trước khi ghép · MB-6

- `imagegen-f1-ngang.png` đổi khung và dời đầu. Căn về ma-nơ-canh bằng `align_to_mannequin.py`, tỉ lệ 1,1714, độ dời (6, 1), lỗi trung bình 4,12. Bản concept giữ nét mi và mày đã căn.
- `imagegen-f1-thang.png` đổi khung và xê dịch nét mắt. Căn về ma-nơ-canh với tỉ lệ 1,3240, độ dời (4, 1), lỗi trung bình 4,19. Bản concept lấy nét mi ở đuôi mắt và nét mày. Mắt, tai và dáng đầu lấy từ ảnh chuẩn.

## Tóc mặc định nữ

Bốn ảnh `imagegen-t{1,2}-{ngang,thang}.png` là lượt thử dáng. Chúng đổi khung và có nét mặt riêng. Tờ duyệt dùng phần tóc được đặt lại theo nét mắt, tai hoặc miệng còn lộ, rồi ghép trên các bản F2 nguyên khung. Chi tiết vượt vùng cắt được giữ trên tờ concept để người duyệt nhìn thấy.

Hai ảnh ngang lượt 2 của T0 và T1 dùng để lấy dáng tóc. Kiểm tự động trên phần mặt còn lộ đạt sai số trung bình 10,14 và 9,29, vượt ngưỡng 6 do ảnh sinh lại nét mặt. Bản trình dùng mốc mắt, mũi và tai để đặt riêng lớp tóc rồi ghép trên F2 gốc.
