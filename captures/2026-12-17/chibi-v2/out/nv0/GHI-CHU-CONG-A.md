# SD-11 · MB-22 · NV0 — Bàn giao cổng A

**Chờ duyệt.** Đề xuất mức A cho Phi công nam và nữ. Chốt ở cổng này khi duyệt được nhận diện, cỡ mắt, màu và cách tô sau khi xem tờ so sánh, khung avatar, ảnh ghép trận và phép thử kính. NV1 mở sau khi có duyệt.

## Tệp duyệt

- [Tờ so sánh 1920 × 1080](to-so-sanh-nv0.png).
- Chân dung nam [A](chan-dung-nam-A.png) · [B](chan-dung-nam-B.png) và nữ [A](chan-dung-nu-A.png) · [B](chan-dung-nu-B.png).
- Chính diện A [nam](chinh-dien-nam.png) · [nữ](chinh-dien-nu.png).
- Bốn dáng [nam A](dang-tran-nam.png) · [nữ A](dang-tran-nu.png) · [nam B để đối chiếu mắt](dang-tran-nam-B.png).
- [Chồng ma-nơ-canh](chong-ma-no-canh.png) · [thử kính](thu-kinh.png) · [khung avatar 152 và 76 px](khung-avatar.png).
- [Ghép trận 960 × 540](ghep-tran-960.png) · [640 × 360](ghep-tran-640.png).
- [Bản khóa phong cách](style-lock-nhan-vat-v2.md) · [prompt và ảnh đính kèm](PROMPTS.md) · [script dựng](dung-to.py) · [mốc đọc tay](moc.json).

## Kết quả xem ở cỡ thật

Ở **640 × 360**, P1 cao khoảng 33 px, vẫn dễ nhận ra bằng kính bay vàng, cổ kem và áo mòng két. Mắt hiện thành một mảng sáng tối nhỏ ở cả hai mức, nên B đem lại khác biệt rõ nhất ở avatar 76 px. Ở cỡ avatar thật, A đọc được mặt và giữ thêm khoảng da quanh mắt. Vành vàng ấm của kính bay, viền theo vật liệu và hướng sáng trên-trái đồng điệu với khung Sảnh V2.5.

Ở đầu nam dáng quỳ, khe mắt mẫu A khoảng 38–39 px trên H ≈ 200 px, tức khoảng 0,19–0,20H. Mẫu B khoảng 49–50 px trên H ≈ 198 px, khoảng 0,25H. B lớn hơn, còn thấp hơn mục tiêu 0,27H. Đỉnh sọ nằm dưới mũ nên tỷ lệ này là ước lượng. Tròng B rộng và có nhiều lòng trắng hơn. Bốn dáng có đủ thứ tự, nhưng vị trí đường đế và bề ngang hình bao khác atlas hiện tại.

**Kính tròn có thể giữ với A** ở góc ngang. Kính lam A vừa sát mí trên, cần kiểm lại lớp che ở đầu NV1. Với B, viền tròn lấn nhẹ vùng mí ngoài trái và viền lam đè trên mí ở ảnh thử. Cần nới lòng kính hoặc chỉnh lại gọng ở NV3 nếu chốt B. Tờ thử đặt đầu nam về đúng H và tâm mắt rồi ghép kính nguyên thông số từ `layers.json`. Phần càng kính, độ che bởi mũ và góc chính diện cần kiểm trên đầu đã căn.

## Mốc ma-nơ-canh

Sai lệch (Δx, Δy) tính theo px, dương sang phải và xuống dưới. Chính diện đo trên khung 1705 × 2150 đã thêm lề giữa để giữ mật độ ảnh sinh. Dáng quỳ đo sau khi chuẩn hóa H về 732 px và neo đỉnh sọ. Số 0 của hai đường y đỉnh sọ và cằm ở cột này là kết quả phép neo và chuẩn hóa.

| Mốc | Chính diện nam A | Dáng quỳ nam A |
| --- | ---: | ---: |
| Đỉnh sọ, ước lượng dưới mũ | (0, +197) | (0, 0) |
| Cằm | (+2, −60) | (+172, 0) |
| Tâm mắt | (0, +67) | (+89, +63) |
| Cổ, giữa đường cổ áo phía trước | (+2, −40) | (+172, +68) |
| Đế trái | (+72, −233) | |
| Đế phải | (−74, −233) | |

Phần thân ở `fit/body_front.png` chỉ có phần đầu trên nền alpha. Tờ chồng bổ sung lớp thân Phi công theo gốc (544, 1092), tỷ lệ 2 từ `style_b_art.gd`, đúng đường đế y = 1787. Chính diện sinh ở 1117 × 1408 (nam) và 866 × 1817 (nữ). Cả hai được đặt giữa khung bằng lề trong suốt, giữ mật độ gốc. Cổng này duyệt phong cách. Các độ lệch còn thấy rõ và cần xử lý khi dựng đúng mốc.

Ảnh 960 × 540 được chỉ định chỉ có P1 trong khung. Bản ghép đo khung bao P1 cũ khoảng 50 px, thay P1 trái cùng chiều cao và ghép P2 hiện tại từ ảnh [Cầu Vồng mở màn](../../../../../screenshots/sd-12/cau-vong-duyet/02-cau-vong-mo-man-960.png). Bản 640 thu trực tiếp từ bản 960. Đây là ảnh ghép 2D để duyệt ở cỡ chơi. Chưa chạy Godot theo phạm vi NV0.

## Quyết định chờ duyệt

- Mắt **A vừa** hay **B to**.
- Giữ tóc nâu hạt dẻ cho cả hai, hay đổi nữ về tông vàng mật ong hiện tại.
- Giữ tròng nam hổ phách và nữ xanh mòng két, hay đổi một trong hai.
- Giữ má hồng nhẹ hay giảm thêm, nhất là trên chân dung nữ.

Các tệp đầu ra, phép đo và điểm tiếp tục nằm trong thư mục NV0. Chưa tích hợp hoặc commit.
