# Body size chuẩn và ma-nơ-canh trang bị

Chốt 2026-12-04 cho nhân vật phong cách B (chibi đầu to). Áp dụng cho tóc, mũ, kính và áo vẽ mới. Atlas hiện tại vẫn đặt món theo điểm neo riêng của từng món ([skill trang bị](../skills/skyline-equipment-art/SKILL.md#đặt-món-theo-mẫu-thiết-kế)) cho tới khi được vẽ lại.

## Vì sao cần

Atlas hiện tại căn từng món riêng trong `equipment/profile_avatar_art.gd`. Mỗi kiểu tóc, mũ và kính có vùng cắt, điểm neo, tỉ lệ và độ lệch riêng, ví dụ ba kiểu tóc dùng tỉ lệ 0,252, 0,272 và 0,267. Vị trí và tỉ lệ vì thế phụ thuộc vào khung bao của chính món. Món có họa tiết to làm khung bao to ra, kéo vị trí lệch theo. Tóc demo `07` vẽ rời khỏi đầu: khi ghép, gáy bị hói ở chỗ thiết kế không định để lộ.

DDTank 4.1 cho mọi lớp trang bị dùng chung khung ô và gốc tọa độ, nên ghép là chồng thẳng. Skyline làm theo cùng ý đó.

## Quy tắc

1. **Một cỡ người chuẩn** tên `chuan`. Bảng số đo đặt theo tên dáng để sau này thêm dáng khác mà không đổi code.
2. **Mỗi ô có khung cố định và một ma-nơ-canh.** Món luôn vẽ chồng lên ma-nơ-canh của ô, trên đúng khung đó. Điểm gắn và tỉ lệ do khung quyết định, dùng chung cho mọi món của ô.
3. **Kiểu dáng là quyền của họa sĩ.** Tóc xù, mũ cao, áo có cánh được vẽ to tùy ý trong khung. Tóc để hói gáy có chủ ý cũng hợp lệ. Lớp da đầu lộ ra là của chính ma-nơ-canh nên vẫn khớp.
4. **Máy chỉ chặn lỗi kỹ thuật.** Người duyệt quyết kiểu dáng từ số liệu và preview.

| Kiểm | Kết quả | Lý do |
| --- | --- | --- |
| Ảnh đúng kích thước khung | Chặn | Sai khung thì không còn đúng chỗ |
| Nét chạm mép khung | Chặn | Món bị cắt; nới khung hoặc vẽ lại |
| Phần trăm phủ từng vùng báo cáo, ví dụ sọ và gáy | Chỉ báo | Để người duyệt thấy nhanh chỗ hở, kể cả hở có chủ ý |
| Vẽ vào vùng giữ trống, ví dụ mặt dưới chân mày | Cảnh báo | Mái che mắt làm mặt nhắm và mặt khóc khó đọc. Dùng được khi người duyệt chấp nhận rõ |

## Số đo chuẩn

Đơn vị là chiều cao đầu **H**, từ đỉnh sọ tới cằm. Đo từ đầu trọc `B1`/`B2` và thân `A1`/`A2` trong brief sản xuất (`captures/2026-12-04/phong-cach-b-demo/BRIEF-SAN-XUAT.md`, tệp tạm) khi ảnh được duyệt. Ô trống là giá trị chưa đo.

| Số đo | Ô | Giá trị |
| --- | --- | --- |
| Khung đầu nhìn ngang, nhìn thẳng | Đầu | Đầu ở giữa, lề quanh đầu khoảng 0,5H mỗi phía cho tóc xù và mũ cao |
| H (px trên khung) | Đầu | |
| Rộng sọ, trán tới gáy | Đầu | Khoảng 1,1H |
| Đường chân mày, đường dái tai, chân gáy | Đầu | |
| Cổ, vai, hông, đế giày trên từng khung nằm và khung cầm | Thân | |
| Tỉ lệ đầu : thân | Cả người | Khoảng 1 : 1,2 |

## Ô và vùng

| Ô | Khung | Món | Vùng báo cáo | Vùng giữ trống |
| --- | --- | --- | --- | --- |
| Đầu nhìn ngang | `head_side` | Tóc, mũ, kính | Sọ, gáy (tóc); đỉnh và sau đầu (mũ); hai tròng (kính) | Mặt dưới chân mày; tai (tóc); ngoài dải mắt và tai (kính) |
| Đầu nhìn thẳng | `head_front` | Tóc, mũ, kính | Như trên | Như trên |
| Thân nằm | `body_ground` | Áo, 3 khung nằm và bò | Cổ áo, vai, hông | Vùng cổ gắn đầu |
| Thân cầm | `body_hold` | Áo khi cầm vũ khí, bắp tay, cẳng tay | Cổ áo, vai, khuỷu | Vùng cổ gắn đầu |

Mũ đi kèm một ảnh **vùng che** cùng khung, thay cho đường vành 5 điểm của atlas cũ. Phần tóc trong vùng che bị ẩn. Phần tóc xù ra ngoài, như hai bên và sau gáy dưới mép mũ, vẫn hiện.

Bộ mặt B3 trong brief nằm trong vùng giữ trống của tóc, nên đổi mặt không phải vẽ lại tóc.

## Tệp và công cụ

- Ma-nơ-canh, ảnh vùng và tệp khai báo `fit.json` đặt ở `art/equipment/body/chuan/`, tạo sau khi ảnh sản xuất được duyệt. Cấu trúc `fit.json` ghi ở đầu [`tools/fit_check.py`](../../tools/fit_check.py).
- `tools/fit_check.py` chạy các kiểm ở bảng trên và trả mã 1 khi có lỗi chặn. `--self-test` kiểm chính công cụ với dữ liệu tổng hợp.
- `tools/align_to_mannequin.py align` đưa ảnh đã sửa bằng công cụ tạo ảnh về khung ma-nơ-canh. Công cụ tạo ảnh thường đổi cỡ khung hoặc dời đầu khi sửa. Lệnh dò tỉ lệ và vị trí trên phần không được đổi (`--ignore` khoanh vùng được đổi), chặn khi sai lệch trung bình vượt ngưỡng, và với `--patch` chỉ lấy vùng được đổi đặt lên ma-nơ-canh. `clean` xóa quầng mờ quanh hình và nới lề.

```sh
tools/fit_check.py san-xuat/C1-dau-ngang-toc.png --over-mannequin \
  --fit art/equipment/body/chuan/fit.json --kind hair_side --preview captures/<ngày>/fit-toc.png
```

`--over-mannequin` dùng khi họa sĩ vẽ thẳng lên ảnh ma-nơ-canh: công cụ giữ lại phần khác với ma-nơ-canh làm lớp món. `--preview` ghi ảnh ma-nơ-canh, vùng tô màu và món chồng lên để duyệt.

## Quy trình một món mới

1. Đưa ảnh ma-nơ-canh của ô cho người vẽ, kèm [khóa phong cách](../skills/skyline-equipment-art/prompts/style-lock.md). Yêu cầu sửa trực tiếp trên ảnh, giữ nguyên khung và vị trí.
2. Nếu ảnh trả về khác khung, căn về ma-nơ-canh bằng `align_to_mannequin.py`. Rồi chạy `fit_check`. Lỗi chặn thì sinh lại, không sửa tay.
3. Trình preview kèm phần trăm phủ và cảnh báo. Người duyệt chốt kiểu dáng.
4. Tích hợp: món chỉ cần tên ảnh, kèm độ lệch nhỏ nếu thật cần. Không đo điểm neo hay tỉ lệ riêng.

## Thay đổi code khi chuyển atlas

Làm khi có ảnh sản xuất được duyệt:

- Bảng `HAIR`, `HATS`, `GLASSES` và `OUTFITS` trong `profile_avatar_art.gd` bỏ vùng cắt, điểm neo và tỉ lệ riêng từng món. Mỗi ô dùng chung một phép đặt khung lấy từ bảng số đo theo tên dáng.
- Vùng cắt tóc theo vành mũ đọc từ ảnh vùng che thay cho đa giác.
- Mặt chọn theo trạng thái từ bộ mặt B3 (thường, nhắm, khóc, buồn) thay cho `_draw_hurt_face`.
- Rig chuyển động `avatar_rig.gd` và luật trận không đổi.

## Mở rộng nhiều dáng người

Mỗi dáng có bảng số đo, ma-nơ-canh và `fit.json` riêng trong `art/equipment/body/<dáng>/`. Mỗi món khai báo dáng mà nó dùng. Áo vẽ riêng cho từng dáng. Tóc và mũ có thể vẽ một lần rồi co giãn giữa hai bảng số đo nếu preview đạt.
