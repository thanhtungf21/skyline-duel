# SD-11 MB-14 · Cổng A Kính Tròn

| Tờ | Nội dung duyệt |
| --- | --- |
| [Đầu ngang](glasses_round-dau-ngang.png) | Một tròng nhìn thấy, cầu kính ở mép trước mặt, bản lề vuông có đinh tán và càng nâu móc sau tai. |
| [Đầu thẳng](glasses_round-dau-thang.png) | Hai tròng tròn trong suốt, cầu cong, bản lề vàng hai bên. |
| [Phối](glasses_round-phoi.png) | Tóc Ngắn, mũ Phi công và đầu nữ B tóc T1, cả hai hướng. Gọng nằm trên tóc và dưới mũ. |
| [Biểu cảm](glasses_round-bieu-cam.png) | Thường, chớp, buồn và khóc trên cả đầu nam và nữ B. |
| [Cỡ trận](glasses_round-nho.png) | Phi công ghép trên nền Bến Mây ở 960×540 và 640×360. Mắt và gọng còn đọc được trong tờ ghép. |

## Mốc và cách dựng

- Ngang 1479×1464 px. Tâm tròng (930, 803), cầu kính (1057, 795), gọng qua tai (623, 823). Mốc chuẩn là mắt (922, 790) và tai (605, 862).
- Chính diện 1705×1625 px. Hai tâm tròng (687, 892) và (1017, 892), cầu (852, 876), hai đầu gọng (533, 892) và (1171, 892). Tâm đường mắt chuẩn (852, 895).
- Viền ngang rộng 30 px, chính diện 32 px trên canvas chuẩn. Phần trong tròng bỏ trống. Kiểm vùng mày của mặt buồn bằng vùng pixel mày liên thông trên khuôn mặt trọc, với gọng đục trên 50% alpha. Gọng che khoảng 28% vùng mày đầu nam và 33% đầu nữ.
- Hai lượt ImageGen xuất ảnh nhỏ hơn canvas yêu cầu. Concept vẽ lại ngay trên khung đầu gốc theo hai góc ImageGen và atlas, giữ pixel đầu ngoài phần gọng. [Prompt và kích thước nguồn](../../PROMPTS.md)
- Tờ cỡ trận là ảnh ghép Cổng A theo tỷ lệ cap trong ảnh tham chiếu hiện tại. Tờ phối và biểu cảm ghép các lớp B, đặt gọng cũ theo thông số atlas để so trực tiếp, có kèm crop ảnh hiện tại. [Kết quả fit_check](fit-check.txt)

## Điểm duyệt

1. Cỡ và độ cao tròng ở hai góc, nhất là với biểu cảm buồn trên đầu nữ.
2. Độ dày và sắc vàng đồng ở 640×360, cùng hình cầu cong và bản lề.
3. Điểm qua tai và phần móc nâu lộ dưới tóc Ngắn, tóc T1 và mũ Phi công.

**Đã duyệt Cổng A (2026-12-10).** Chuyển sang Cổng B: `../ingame/`.
