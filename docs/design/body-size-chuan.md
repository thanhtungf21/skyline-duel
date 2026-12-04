# Body size chuẩn và ma-nơ-canh trang bị

Chốt 2026-12-04 cho nhân vật phong cách B (chibi đầu to). Áp dụng cho tóc, mũ, kính và áo vẽ mới. Bộ Phi công B đã tích hợp ([cách vẽ trong game](#trong-game)). Các món còn lại vẫn dùng atlas, đặt theo điểm neo riêng của từng món ([skill trang bị](../skills/skyline-equipment-art/SKILL.md#đặt-món-theo-mẫu-thiết-kế)), cho tới khi được vẽ lại.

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

Đơn vị là chiều cao đầu **H**, từ đỉnh sọ tới cằm. Đo 2026-12-04 trên bộ Phi công B đã duyệt (đầu trọc `B1`/`B2`, thân `A1`/`A2`; bản nháp trong `captures/2026-12-04/phong-cach-b-demo/chuan/`, tệp tạm). Ô trống là giá trị chưa đo.

| Số đo | Ô | Giá trị |
| --- | --- | --- |
| Khung đầu nhìn ngang, nhìn thẳng | Đầu | Đầu ở giữa, lề quanh đầu khoảng 0,5H mỗi phía cho tóc xù và mũ cao |
| H (px trên khung) | Đầu | Nhìn ngang 732 trên khung 1479×1464 (sọ y 366, cằm y 1098); nhìn thẳng 813 trên khung 1705×1625 |
| Rộng sọ, trán tới gáy | Đầu | Khoảng 1,1H |
| Đường chân mày, đường dái tai, chân gáy | Đầu | Nhìn ngang: chân mày 0,40H dưới đỉnh sọ, dái tai 0,85H; điểm cổ dưới hàm (700, 1060). Nhìn thẳng: chân mày 0,41H |
| Cổ, vai, hông, đế giày trên từng khung nằm và khung cầm | Thân | Khung nằm A1: đỉnh cổ y 271 ở cả ba khung, đế giày y 519. Khung cầm A2: đỉnh cổ (681, 203). Vai, hông chưa đo |
| Thân nhìn thẳng | Thân | Khung đầu nhìn thẳng nới xuống 1705×2150 (ma-nơ-canh `fit/body_front.png`, đầu B2 giữ nguyên). Đáy cằm y 1222, đế giày y 1787 (D1.3): cằm→đế 0,69H; rộng kể cả tay 0,67 bề ngang đầu tính cả tai. Không cổ, cổ áo nằm dưới cằm. Khung màn hình đặt theo chiều cao đỉnh mũ y 310 tới y 1714 (D1.2), nên `StyleB` thu cả hình theo chân về chiều cao đó (`FRONT_FIT_HEIGHT`) |
| Tỉ lệ đầu : thân | Cả người | Khoảng 1 : 1,2. Trong trận đầu giữ chiều cao sọ-cổ như atlas cũ (96,6 đơn vị), thân nằm cổ-đế 81 đơn vị |

## Ô và vùng

| Ô | Khung | Món | Vùng báo cáo | Vùng giữ trống |
| --- | --- | --- | --- | --- |
| Đầu nhìn ngang | `head_side` | Tóc, mũ, kính | Sọ, gáy (tóc); đỉnh và sau đầu (mũ); hai tròng (kính) | Mặt dưới chân mày; tai (tóc); ngoài dải mắt và tai (kính) |
| Đầu nhìn thẳng | `head_front` | Tóc, mũ, kính | Như trên | Như trên |
| Thân nằm | `body_ground` | Áo, 3 khung nằm và bò | Cổ áo, vai, hông | Vùng cổ gắn đầu |
| Thân nhìn thẳng | `body_front` | Áo nhìn thẳng (bộ đầy đủ: áo, quần, ủng, tay) | Chưa đặt | Vùng dưới cằm mà đầu che |
| Thân cầm | `body_hold` | Áo khi cầm vũ khí, bắp tay, cẳng tay | Cổ áo, vai, khuỷu | Vùng cổ gắn đầu |

Mũ đi kèm một ảnh **vùng che** cùng khung, thay cho đường vành 5 điểm của atlas cũ. Phần tóc trong vùng che bị ẩn. Phần tóc xù ra ngoài, như hai bên và sau gáy dưới mép mũ, vẫn hiện.

Bộ mặt B3 trong brief nằm trong vùng giữ trống của tóc, nên đổi mặt không phải vẽ lại tóc.

## Tệp và công cụ

- Ảnh dùng trong game ở `art/equipment/body/chuan/`: mỗi khung (đầu ngang, đầu thẳng, thân nằm, thân cầm) cắt theo một hộp chung để mọi lớp giữ cùng gốc, rồi thu một nửa. Thân nhìn thẳng cắt sát thân với gốc riêng (`FRONT_BODY_ORIGIN`) trên khung đầu nhìn thẳng. Gốc và số đo theo pixel khung gốc ghi trong [`equipment/style_b_art.gd`](../../equipment/style_b_art.gd).
- Bộ kiểm ở `art/equipment/body/chuan/fit/` (có `.gdignore`, Godot không nạp): ma-nơ-canh khung đầy đủ, lớp tóc và mũ, vùng che, ảnh vùng và `fit.json`. Cấu trúc `fit.json` ghi ở đầu [`tools/fit_check.py`](../../tools/fit_check.py).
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

## Trong game

Tích hợp 2026-12-04 cho bộ Phi công ([`equipment/style_b_art.gd`](../../equipment/style_b_art.gd)), qua hai cổng duyệt; ảnh duyệt cổng B chụp bằng `tools/captures/sd11_phi_cong_b.gd`.

- **Phạm vi.** Áo phi công, tóc ngắn, không mũ hoặc mũ phi công, kính bất kỳ (gồm bộ khởi đầu). Món khác, ví dụ tóc khác hay mũ đội trưởng, vẫn vẽ bằng atlas để không có món nào nằm trên đầu nó chưa được căn.
- **Một phép đặt cho cả đầu.** Đầu trọc, bốn mặt, tóc và mũ chung khung, nên dùng chung điểm cổ dưới hàm và tỉ lệ. Tóc dưới mũ là ảnh tóc đã khoét theo vùng che.
- **Tỉ lệ kiểu Gunny** (chốt sau khi xem bản nháp): đầu ×1,35 so với đầu atlas, thân ×0,75, đầu hạ 40 px khung thân để che cổ. Vai, chỗ đeo vũ khí và cổ của rig co theo thân.
- **Mặt theo trạng thái** thay cho `_draw_hurt_face`: khóc khi trúng đòn, nhắm khi bị hạ, buồn khi thấp máu, chớp mắt theo nhịp chớp của rig.
- **Kính** dùng ảnh atlas, đặt theo đường mắt và tai của đầu B, như `glasses_mount` của atlas.
- **Chính diện** dùng thân D1.3 phong cách B (`body_front.png`, chốt 2026-12-04: D1.2 kéo dài ống quần, giữa D1.2 thân ngắn và D1.4 thân dài) dưới đầu B, cả hai cùng khung đầu nhìn thẳng và tỉ lệ ×1,35, đế giày đặt tại chân. Cả hình thu ×0,95 theo chân để cao bằng D1.2, nên không chân dung nào chạm mép khung. Áp dụng ở sảnh, trang Nhân vật, khung xem trước trong Túi, thẻ và màn giới thiệu phòng, chân dung HUD; cỡ hiển thị các màn giữ nguyên. Ô áo trong Túi vẫn vẽ icon bộ đồ bằng atlas. Ảnh nghiệm thu chụp bằng `tools/captures/sd11_d1_than_chinh_dien.gd`; so ba độ dài thân bằng `tools/captures/sd11_so_sanh_than_d1.gd`.

![D1.3 ở cỡ chân dung sảnh](../../screenshots/sd-11/than-chinh-dien/01-bang-d1-960.png)
![Sảnh với thân D1.3](../../screenshots/sd-11/than-chinh-dien/02-sanh-d1-960.png)
![So D1.2, D1.3, D1.4 trước khi thu theo chiều cao (lý do chọn D1.3 và thêm FRONT_FIT_HEIGHT)](../../screenshots/sd-11/than-chinh-dien/so-sanh-d12-d13-d14-960.png)
![Túi](../../screenshots/sd-11/than-chinh-dien/04-tui-trang-bi-d1-960.png)
![Giới thiệu phòng](../../screenshots/sd-11/than-chinh-dien/06-phong-gioi-thieu-d1-960.png)
- Rig chuyển động và luật trận không đổi. Bảng `HAIR`, `HATS`, `GLASSES`, `OUTFITS` của atlas còn dùng cho các món chưa vẽ lại.

## Mở rộng nhiều dáng người

Mỗi dáng có bảng số đo, ma-nơ-canh và `fit.json` riêng trong `art/equipment/body/<dáng>/`. Mỗi món khai báo dáng mà nó dùng. Áo vẽ riêng cho từng dáng. Tóc và mũ có thể vẽ một lần rồi co giãn giữa hai bảng số đo nếu preview đạt.
