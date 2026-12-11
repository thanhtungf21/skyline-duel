# Body size chuẩn và ma-nơ-canh trang bị

Chốt 2026-12-04 cho nhân vật phong cách B (chibi đầu to). Áp dụng cho tóc, mũ, kính và áo vẽ mới. Bộ Phi công B đã tích hợp ([cách vẽ trong game](#trong-game)). Các món còn lại vẫn dùng atlas, đặt theo điểm neo riêng của từng món ([skill trang bị](../skills/skyline-equipment-art/SKILL.md#đặt-món-theo-mẫu-thiết-kế)), cho tới khi được vẽ lại.

## Vì sao cần

Atlas hiện tại căn từng món riêng trong `equipment/profile_avatar_art.gd`. Mỗi kiểu tóc, mũ và kính có vùng cắt, điểm neo, tỉ lệ và độ lệch riêng, ví dụ ba kiểu tóc dùng tỉ lệ 0,252, 0,272 và 0,267. Vị trí và tỉ lệ vì thế phụ thuộc vào khung bao của chính món. Món có họa tiết to làm khung bao to ra, kéo vị trí lệch theo. Tóc demo `07` vẽ rời khỏi đầu: khi ghép, gáy bị hói ở chỗ thiết kế không định để lộ.

DDTank 4.1 cho mọi lớp trang bị dùng chung khung ô và gốc tọa độ, nên ghép là chồng thẳng. Skyline làm theo cùng ý đó.

## Quy tắc

1. **Một cỡ người chuẩn** tên `chuan`. Bảng số đo đặt theo tên dáng để sau này thêm dáng khác mà không đổi code.
2. **Mỗi ô có khung cố định và một ma-nơ-canh.** Món luôn vẽ chồng lên ma-nơ-canh của ô, trên đúng khung đó. Điểm gắn và tỉ lệ do khung quyết định, dùng chung cho mọi món của ô.
3. **Kiểu dáng là quyền của họa sĩ.** Tóc xù, mũ cao, áo có cánh được vẽ to tùy ý trong khung. Tóc để hói gáy có chủ ý cũng hợp lệ. Lớp da đầu lộ ra là của chính ma-nơ-canh nên vẫn khớp.
4. **Máy chỉ chặn lỗi kỹ thuật.** Mũ, tóc, áo, kính và trang bị khác cần phù hợp ma-nơ-canh đã chốt; phần được che hay để lộ tùy thiết kế, không tự quyết định đạt/rớt. Người duyệt quyết kiểu dáng từ số liệu và preview.

| Kiểm | Kết quả | Lý do |
| --- | --- | --- |
| Ảnh đúng kích thước khung | Chặn | Sai khung thì không còn đúng chỗ |
| Nét chạm mép khung | Chặn | Món bị cắt; nới khung hoặc vẽ lại |
| Phần trăm phủ từng vùng báo cáo, ví dụ sọ và gáy | Chỉ báo | Để người duyệt thấy nhanh chỗ hở, kể cả hở có chủ ý |
| Phủ các vùng như mặt, mắt, tai | Chỉ báo | Cho thấy phần bị che theo thiết kế và khi phối đồ; không tự sinh cảnh báo |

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

## Hợp đồng tọa độ sprite tóc model B

Tóc, mũ và kính mới dùng **cùng hệ tọa độ của đầu đã chốt**. Gốc `(0, 0)` nằm ở góc trên trái, X tăng sang phải, Y tăng xuống dưới. Thiết kế riêng cho góc ngang và chính diện trên hai ảnh ma-nơ-canh tương ứng.

| Dữ liệu | Nhìn ngang, quay phải | Chính diện |
| --- | --- | --- |
| Ma-nơ-canh gốc | `fit/head_side.png`, 1479×1464 | `fit/head_front.png`, 1705×1625 |
| Điểm neo đầu trong khung gốc | Cổ dưới hàm `(700, 1060)`; đỉnh sọ `y=366` | Mắt `(852, 895)`; vùng mặt `(406, 406, 893, 813)` là `(x, y, rộng, cao)` |
| Điểm tham chiếu để đối chiếu | Mắt `(922, 790)`, tai `(605, 862)` | Tâm đường mắt `(852, 895)` |
| Vùng cắt chung khi đưa vào game | Gốc `(217, 242)`, rộng 1138, cao 1068 | Gốc `(395, 301)`, rộng 924, cao 930 |
| Ảnh lớp trong game | 569×534, đúng một nửa vùng cắt | 462×465, đúng một nửa vùng cắt |

Các số này lấy từ ma-nơ-canh, kích thước ảnh đầu/tóc hiện có và hằng số `SIDE_ORIGIN`, `FRONT_ORIGIN`, `TEXTURE_SCALE` trong `equipment/style_b_art.gd`. Điểm tham chiếu là mốc để đối chiếu, **không yêu cầu tóc phải che hoặc để lộ tai, mắt**.

| Món | Mốc thiết kế và kiểm tra |
| --- | --- |
| Tóc | Lấy đường sọ, chân tóc và gáy trực tiếp trên ma-nơ-canh. Kiểm phần tóc còn lộ khi đội mũ. |
| Mũ | Lấy đỉnh sọ và đường tiếp xúc của vành trên bản ghép. Xuất vùng che tóc cùng khung, gốc và phép cắt với mũ. |
| Kính | Góc ngang đặt tâm tròng tại `(922, 790)` và điểm gọng qua tai tại `(605, 862)`. Chính diện dùng tâm đường mắt `(852, 895)` làm mốc chung. Đối chiếu cầu kính và từng tròng theo mắt thật trên ma-nơ-canh. |

1. Với mỗi hướng, thiết kế chồng lên đúng ma-nơ-canh và xuất lớp phụ kiện RGBA **cùng kích thước và gốc với đầu**. Dùng mốc để vẽ vị trí và kích thước ngay trên ảnh gốc. Phần che hoặc lộ theo thiết kế.
2. Khung đúng kích thước chưa chứng minh tóc vừa: chồng lớp tóc lên đầu ở `(0, 0)` và đối chiếu chân tóc, đỉnh, gáy với mẫu đã chọn, kể cả vùng được che. Máy báo độ phủ để tham khảo; người xem kiểm tra các khe hở, xuyên lớp và hình dáng. Nếu ảnh sinh ra dời mặt hay đổi kích thước, đưa về khung bằng căn theo các mốc **không bị tóc che**, kiểm sai lệch và xem lại, không dùng hệ số đoán từ một ảnh khác.
3. Sau khi khung đầy đủ đạt, cắt lớp bằng `tools/align_to_mannequin.py crop` (MB-15): lệnh cắt sát hình, ghi ảnh cạnh bảng lớp [`layers.json`](../../art/equipment/body/chuan/layers.json) và ghi `origin`, `size`, `scale` của hướng đó vào bảng. Tóc dùng `--scale 2` (thu nửa như đầu trọc) và `--under-hat` để lớp tóc cắt dưới mũ cùng hộp cắt; mũ thường giữ đủ phân giải (`--scale 1`). Không gõ gốc bằng tay và không cắt riêng bằng công cụ khác. Cờ thiết kế (`hair_under_hat`, `hide_side_ear`) và `items` thì sửa tay trong bảng.
4. Tóc, đầu và các mặt cùng hướng phải dùng cùng khung đầu, tỉ lệ, điểm cổ và chuyển động. Với mũ, chuẩn bị lớp/vùng che cùng tọa độ để chỉ che phần tóc thực sự nằm dưới mũ; kiểm tra không mũ, các mũ liên quan, hai hướng, biểu cảm và cỡ chơi. Cách che cụ thể phải đúng thiết kế của từng món, không mặc định mọi kiểu tóc dùng lớp tóc dưới mũ của tóc ngắn.

Ảnh xem trước ngoại hình trên UI lấy từ bản ghép dùng cùng sprite và phép đặt như avatar. Sau khi ghép, UI có thể thu phóng **toàn bộ nhân vật** để vừa khung. Icon ô đồ có thể cắt sát để dễ nhận diện, nhưng vùng cắt của icon không dùng để đặt món lên nhân vật.

Trong mã hiện tại, Tóc ngắn, Tóc Nâu cúp, Tóc Vuốt xanh và mũ Phi công dùng lớp chung khung. Kính ngang từ atlas cũ được xoay và co theo đoạn mắt–tai. Kính chính diện dùng mốc đường mắt và tỷ lệ riêng trong atlas. Mũ Bưu tá (duyệt 2026-12-10), Thuyền trưởng (duyệt cổng B và mở bán 2026-12-10), NY và Mào Tù Trưởng có lớp riêng trên khung đầu B, gốc cắt ghi trong `layers.json`; đường đặt atlas cũ `_atlas_hat` đã bỏ. Mào Tù Trưởng vẽ trên lớp tóc cắt dưới mũ (tóc lộ dưới băng mào, duyệt 2026-12-10), vẫn ẩn tai khi nhìn ngang. Các lớp mới dùng phép đặt chung của đầu khi được tích hợp. Căn đúng tọa độ giữ vị trí và tỷ lệ tương đối giữa các lớp. Độ ôm đầu và cách che được kiểm trên ảnh ghép.

**Giới hạn kiểm tra hiện tại:** `fit_check` kiểm kích thước, biên và thống kê vùng phủ; nó **không chứng minh** vùng tóc vừa với đường đầu. `align_to_mannequin.py` cần những phần ma-nơ-canh không bị chỉnh để căn, nên không thể tự suy ra vị trí chính xác từ ảnh chỉ có tóc trên nền trong suốt. Các ảnh `bob-side-isolated.png` và `swept-side-isolated.png` tạo độc lập là ví dụ chưa có hệ tọa độ chuẩn; không dùng trực tiếp làm sprite chỉ bằng cách thu phóng ước lượng.

## Ô và vùng

| Ô | Khung | Món | Vùng báo cáo | Lưu ý phối hợp |
| --- | --- | --- | --- | --- |
| Đầu nhìn ngang | `head_side` | Tóc, mũ, kính | Sọ, gáy, tai, mặt (tóc); đỉnh, tai, mặt (mũ) | Đường mắt, tai và phần che theo thiết kế |
| Đầu nhìn thẳng | `head_front` | Tóc, mũ, kính | Như trên | Như trên |
| Thân nằm | `body_ground` | Áo, 3 khung nằm và bò | Cổ áo, vai, hông | Vùng cổ gắn đầu |
| Thân nhìn thẳng | `body_front` | Áo nhìn thẳng (bộ đầy đủ: áo, quần, ủng, tay) | Chưa đặt | Vùng dưới cằm mà đầu che |
| Thân cầm | `body_hold` | Áo khi cầm vũ khí, bắp tay, cẳng tay | Cổ áo, vai, khuỷu | Vùng cổ gắn đầu |

Mũ đi kèm một ảnh **vùng che** cùng khung, thay cho đường vành 5 điểm của atlas cũ. Phần tóc trong vùng che bị ẩn. Phần tóc xù ra ngoài, như hai bên và sau gáy dưới mép mũ, vẫn hiện.

Mọi món cần phù hợp ma-nơ-canh đã chốt; phần che hoặc để lộ tùy kiểu dáng. `fit_check` báo tỷ lệ phủ vùng mặt, tai và các vùng có cấu hình để tham khảo, không đánh giá đạt/rớt chỉ vì bị che. Vẫn kiểm tra thứ tự lớp và phối hợp các món.

Bộ mặt B3 dùng chung khung; kiểm tra phần bị che khi đổi biểu cảm.

## Tệp và công cụ

- Ảnh dùng trong game ở `art/equipment/body/chuan/`: mỗi khung (đầu ngang, đầu thẳng, thân nằm, thân cầm) cắt theo một hộp chung để mọi lớp giữ cùng gốc, rồi thu một nửa. Thân nhìn thẳng cắt sát thân với gốc riêng (`FRONT_BODY_ORIGIN`) trên khung đầu nhìn thẳng. Gốc cắt của từng tóc, mũ ghi trong [`layers.json`](../../art/equipment/body/chuan/layers.json), đọc qua [`equipment/head_layers.gd`](../../equipment/head_layers.gd); các số đo khung khác theo pixel khung gốc ghi trong [`equipment/style_b_art.gd`](../../equipment/style_b_art.gd). Thêm một mũ chỉ cần ảnh, một mục trong `layers.json` và mục `catalog.json`; không sửa code vẽ.
- Bộ kiểm ở `art/equipment/body/chuan/fit/` (có `.gdignore`, Godot không nạp): ma-nơ-canh khung đầy đủ, lớp tóc và mũ, vùng che, ảnh vùng và `fit.json`. Cấu trúc `fit.json` ghi ở đầu [`tools/fit_check.py`](../../tools/fit_check.py).
- `tools/fit_check.py` chạy các kiểm ở bảng trên và trả mã 1 khi có lỗi chặn. `--self-test` kiểm chính công cụ với dữ liệu tổng hợp.
- `tools/align_to_mannequin.py align` đưa ảnh đã sửa bằng công cụ tạo ảnh về khung ma-nơ-canh. Công cụ tạo ảnh thường đổi cỡ khung hoặc dời đầu khi sửa. Lệnh dò tỉ lệ và vị trí trên phần không được đổi (`--ignore` khoanh vùng được đổi), chặn khi sai lệch trung bình vượt ngưỡng, và với `--patch` chỉ lấy vùng được đổi đặt lên ma-nơ-canh. `clean` xóa quầng mờ quanh hình và nới lề. `crop` cắt lớp tóc, mũ đã căn trên khung đầu đầy đủ và ghi gốc vào `layers.json`; `tests/avatar_layers.gd` kiểm mỗi mục (tệp có, cỡ khớp ảnh, hộp cắt nằm trong khung đầu, không trùng số hay món).

```sh
tools/fit_check.py san-xuat/C1-dau-ngang-toc.png --over-mannequin \
  --fit art/equipment/body/chuan/fit.json --kind hair_side --preview captures/<ngày>/fit-toc.png
```

`--over-mannequin` dùng khi họa sĩ vẽ thẳng lên ảnh ma-nơ-canh: công cụ giữ lại phần khác với ma-nơ-canh làm lớp món. `--preview` ghi ảnh ma-nơ-canh, vùng tô màu và món chồng lên để duyệt.

### Thân nằm và thân cầm (MB-17)

Tờ `body_ground` (ba khung nằm cạnh nhau) và `body_hold` (thân cầm, bắp tay, cẳng tay) quá rộng và quá nhỏ để imagegen vẽ lại một lần mà không lệch. Mỗi khung có canvas riêng trong `fit/`:

| Canvas | Ma-nơ-canh và hướng dẫn | Nội dung |
| --- | --- | --- |
| `body_ground_0`, `_1`, `_2` | `body_ground_N.png`, `body_ground_N-guide.png` | Một khung nằm hoặc bò |
| `body_hold` | `body_hold.png`, `body_hold-guide.png` | Thân cầm, bắp tay và cẳng tay ở đúng chỗ trong tờ |

Ma-nơ-canh là thân Phi công làm xám cộng đầu B trọc, đặt đúng như trong trận (`StyleB.draw_head` trên `draw_body`). Đầu là phần không đổi để `align_to_mannequin.py` căn, và cho người vẽ thấy tỉ lệ thân thật. Ảnh hướng dẫn vẽ khung (xanh dương), đường đế (xanh lá), cổ (đỏ, nằm dưới đầu) và khớp tay (cam). Vùng đầu ở `zones/<canvas>-đầu.png`.

Bố cục lấy thẳng từ `StyleB` qua [`tools/body_fit_layout.gd`](../../tools/body_fit_layout.gd). Khi đổi khung, cổ, đế hay tỉ lệ trong `style_b_art.gd`, chạy lại `tools/pack_body_sheet.py build`; [`tests/body_fit.gd`](../../tests/body_fit.gd) báo khi `fit.json` lệch code.

```sh
tools/align_to_mannequin.py align ao-nam-0.png --base art/equipment/body/chuan/fit/body_ground_0.png \
  --ignore 33,586,693,866 --patch --out can/ao-nam-0.png   # hộp --ignore: build in ra cho từng canvas
tools/pack_body_sheet.py extract can/ao-nam-0.png --canvas body_ground_0 --out lop/ao-nam-0.png
tools/fit_check.py lop/ao-nam-0.png --fit art/equipment/body/chuan/fit/fit.json --kind body_ground_0
tools/pack_body_sheet.py pack --ground lop/ao-nam-0.png lop/ao-nam-1.png lop/ao-nam-2.png \
  --hold lop/ao-cam.png --out-dir ingame/ --name <tên>
```

- `extract` giữ phần trong khung, xóa vùng đầu rồi lấp lại một dải 16 px dưới mép đầu bằng màu thân bên cạnh, vì đầu nhích theo nhịp thở và xoay khi trúng đạn.
- `fit_check` với loại thân: **chặn** khi hơn 20 px nằm ngoài khung (game cắt mất, nên vẽ lại chứ không nén); cảnh báo khi điểm thấp nhất lệch đường đế quá 12 px, khi thân không chạm mép đầu, khi khớp tay không có hình.
- `pack` ghi `body_<tên>_ground.png`, `body_<tên>_hold.png` theo đúng bố cục `StyleB.BODY_SHEETS` đang đọc. `split` cắt một tờ có sẵn thành các lớp canvas (tách rồi ghép tờ Phi công trùng pixel).

## Quy trình một món mới

1. Đưa ảnh ma-nơ-canh của ô cho người vẽ, kèm [khóa phong cách](../skills/skyline-equipment-art/prompts/style-lock.md). Yêu cầu sửa trực tiếp trên ảnh, giữ nguyên khung và vị trí. Áo: mỗi khung thân một ảnh, theo [thân nằm và thân cầm](#thân-nằm-và-thân-cầm-mb-17).
2. Nếu ảnh trả về khác khung, căn về ma-nơ-canh bằng `align_to_mannequin.py`. Rồi chạy `fit_check`. Lỗi chặn thì sinh lại, không sửa tay hay nén cho vừa.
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

## Hợp đồng lớp tay (MB-19)

Tay xa, tay gần và ngón là ảnh tách lớp. `art/equipment/body/chuan/hand/hand_layer.json` ghi thứ tự khung, thời lượng, hình chữ nhật lớp ảnh và các mốc tay. Số đo dùng đơn vị trận, gốc tại chân, trục Y hướng xuống, mẫu quay phải. Khi quay trái, rig lật cả cụm lớp. Thân Phi công (0) và Nhẫn Giả Gió (3) có ảnh tay riêng. Dải bắn và dải ném dùng ảnh thân nằm cho các khung MB-19.

## Dáng quỳ MB-21

V3 được duyệt 2026-12-11. Gối ở **(−10,07; −0,26)**. Trục gối đến cổ ở dáng quỳ là **90°**, dáng nửa là **49,58°**. So với nằm, cổ quỳ nâng **10,07** và lùi **14,07** đơn vị.

| Dáng | Gốc cổ | Góc đầu | Mốc lưng | Góc lưng |
| --- | --- | ---: | --- | ---: |
| Nửa | (3,25; −15,90) | 0° | (−10,50; −14,30) | −31° |
| Quỳ | (−10,07; −24,65) | 0° | (−21,30; −12,40) | −4° |

`poses` khai báo ảnh thân và các mốc theo mã thân. `strips.throw[].kneel` thay khung, dáng và các mốc hoặc thời lượng khác biệt. Thu tay đi qua dáng nửa 60 ms, nằm 65 ms và chống cằm 125 ms. Vũ khí ném trên thân 0 phóng từ **(15,0; −24,25)** ngay khi thả. Nắm nhả vẽ ở x 13,25, mốc đẩy ra 1,75 đơn vị để nằm ngoài hitbox người ném (nửa rộng 14), tránh tự trúng đạn. Thân chưa có ảnh quỳ dùng các ID và nhịp MB-19, với mốc **(21,40; −8,60)**. Khi tạo loadout, cộng `GROUND_SINK` (2,0) vào Y của mốc. Khi phóng, lật X theo hướng nhìn rồi xoay theo góc mặt đỡ. [Điểm phóng](../rules/ballistics.md#điểm-phóng)

Thân mới cần hai ảnh thân, năm khung tay, mặt nạ vải, gốc cổ, mốc đeo và mốc ném. Đo trên sàn ngang và dốc ở hai ghế, với cả đòn thường và Pow. Bản B3 có rect và lớp ảnh Phi công ở `captures/2026-12-11/mb21-nhom-nem/out/b3/` của checkout chính. Khi tái xuất dải MB-19 bằng `tools/export_hand_layer.py`, giữ lại dữ liệu `poses`, năm khung MB-21 và các mục `kneel` trong bảng tích hợp.

## Mở rộng nhiều dáng người

Mỗi dáng có bảng số đo, ma-nơ-canh và `fit.json` riêng trong `art/equipment/body/<dáng>/`. Mỗi món khai báo dáng mà nó dùng. Áo vẽ riêng cho từng dáng. Tóc và mũ có thể vẽ một lần rồi co giãn giữa hai bảng số đo nếu preview đạt.
