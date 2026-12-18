# Brief: vẽ lại món avatar cũ theo chibi v2 (SD-11 · MB-22 · NV3, NV4, NV5 và sửa nhỏ NV1)

Từ A2 (commit `850ee55`, 2026-12-18), mọi khung avatar ngoài trận (Túi, thẻ Nhân vật, Cửa hàng, ghế Phòng) vẽ bằng
chibi v2. Món cũ Model B tạm ghép lên đầu và thân mới qua cầu nối code, và lộ lỗi:

- Thân Áo Phi công và hai Set bị kéo dài từ đế lên cổ cho khớp đầu mới. Viền mảnh của cổ lông thò lên trên vai.
- Tóc Ngắn cũ trên đầu mới trông như đầu hói (mảng màu da).
- Mũ cũ đội khi ô Tóc trống: tóc nền NV0e lòi ra dưới vành.

Đợt này vẽ lại các món còn mặc hoặc bán được theo [quy chuẩn thiết kế](../../../docs/design/chibi-v2-quy-chuan.md).
Kế hoạch tổng: [thay avatar cũ](../../../docs/plan/sd-11-mb22-thay-avatar-cu.md), bước A1, A4, A6, A8.

**Chỉ avatar.** Không vẽ bản trận, không vẽ đầu ngang. Trận đang chờ kế hoạch nhân vật trận (dummy đen T3r).

**Chưa tích hợp.** Không sửa `art/`, `equipment/`, `ui/`, `battle/`, `tests/`, `docs/`. Không xóa hay ghi đè tệp
trong các thư mục `out/` của đợt trước. Mọi kết quả ghi vào `captures/2026-12-18/chibi-v2-rework/out/`.

**Làm từng món, qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.

1. Cổng A · Concept: đủ các tờ ở mục 4. Sửa theo góp ý tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A của đúng món đó đã duyệt (mục 5).

Món sau bắt đầu cổng A khi món trước đã qua cổng A. Thứ tự đợt ở mục 3.

## 1. Đọc trước

- `docs/design/chibi-v2-quy-chuan.md`: khung tranh, mốc, đốt chi, nét, ngưỡng chi tiết, hộp từng ô, mức che,
  thứ tự lớp, mục 7 "Kiểm trước khi trình". **Đây là luật chính của đợt.**
- `docs/workflow/asset-requests.md` (hai cổng duyệt) và `docs/workflow/brief-tai-san-hinh.md`.
- `docs/design/chibi-v2.md` (quyết định đã chốt, luật avatar và trận).
- `captures/2026-12-17/chibi-v2/NV1-BRIEF.md`: đợt món đầu tiên, cách chồng lớp 1:1 lên bản mặc định.
- `captures/2026-12-17/chibi-v2/out/nv1/cong-b/xuat-nv1.py`: kịch bản xuất, áp hướng A (cổ thân +18 px, đầu −25 px).

## 2. Nguồn

| Tệp | Dùng làm |
| --- | --- |
| `captures/2026-12-17/chibi-v2/out/nv0e-v3/` | Bộ mặc định NV0e V3: đầu trọc, mặt, mắt, mày, tóc trước/sau, thân. Chồng lớp 1:1 |
| `captures/2026-12-17/chibi-v2/out/nv0e-v3/ghep-lai-nam.png`, `ghep-lai-nu.png` | Ảnh ghép mặc định để so |
| `captures/2026-12-17/chibi-v2/out/sk1/skeleton-avatar.json` | Khớp và độ dài xương khi tạo dáng Áo |
| `captures/2026-12-17/chibi-v2/out/nv1/` | Bảy món NV1 đã duyệt: mẫu về nét, tô và cách tách lớp |
| `art/equipment/body/chuan/` và icon trong Cửa hàng | Hình món cũ, để giữ **ý tưởng và bảng màu** (không chép nét) |
| `captures/2026-12-18/a2/chup.gd` | Kịch bản chụp hiện trạng: 12 ô qua `FigureStage`, các màn Túi, Nhân vật, Cửa hàng, Phòng |

Chụp lại hiện trạng (ảnh trong `captures/` không commit):

```bash
XDG_DATA_HOME="$(mktemp -d)" xvfb-run -a godot --path . --display-driver x11 --audio-driver Dummy \
  --script res://captures/2026-12-18/a2/chup.gd -- "$PWD/captures/2026-12-18/a2"
```

`XDG_DATA_HOME` tạm giữ hồ sơ người chơi thật không bị đổi. Chỉ dùng ảnh của dự án. Không đưa ảnh Gunny hay
`tham-chieu/` vào ImageGen.

## 3. Món và thứ tự đợt

Canvas **1200 × 1800**, nền trong suốt, **tọa độ nguồn V3** (sọ y200, cằm y702 nam / y701 nữ, ổ cổ (600, 751),
đế y1560). Không tự dời đầu theo hướng A khi vẽ; kịch bản xuất làm việc đó.

### Đợt R0 · Sửa nhỏ NV1 (A1)

Không vẽ lại. Sửa trên lớp đã duyệt trong `art/equipment/nv1/` (chép sang `out/r0/` rồi sửa bản chép).

| Món | Lỗi đo được | Cần làm |
| --- | --- | --- |
| Áo Tay đua (`shirt_nv1_rider`, `rider.png`) | Viền chân và xe 6 px (tứ phân vị 5–9), nét trong 3 px (2–6). Chuẩn: chân 7–9, nét trong 4–7 | Làm đậm viền ngoài xe và chân thêm 1–2 px vào trong. Không đổi silhouette |
| Kính râm (`glasses_nv1_shades`) | Có đoạn nét trong 1 px, dưới ngưỡng 18 px canvas | Bỏ đoạn nét đó hoặc gộp vào mảng phản quang |

Đo lại bằng `python3 tools/measure_line_width.py <png>`. Trình bảng số trước/sau và ảnh 640 ở Túi. R0 chỉ có cổng B.

### Đợt R1 · Áo Phi công (NV4, A6)

| Mục | Nội dung |
| --- | --- |
| `item_id` | `shirt_pilot` (giữ id, hồ sơ cũ đang mặc) |
| Giới | **Vẽ cả nam và nữ**, dùng thân NV0e từng giới. Nhân vật thử trận P2 là nữ và đang mặc bộ này |
| Ý tưởng | Áo khoác bay kiểu phi công: cổ lông kem, thân xanh mòng két, dây đai và khóa đồng, quần cùng tông, bốt nâu. Giữ bảng màu của bản cũ |
| Dáng | Đứng thẳng như thân NV0e. Không đạo cụ |
| Luật | Áo trong hộp (20, 716, 1160, 1024), không vào vùng đầu (310, 175, 580, 551). Cổ lông chỉ chồng lên vùng (542, 716, 116, 38). Có đoạn cổ dài ít nhất 18 px khuất sau cằm |
| Lỗi bản cũ cần tránh | Viền mảnh của cổ lông thò lên trên vai. Thân thấp, phải kéo dài |

### Đợt R2 · NV3 lô thử (A4)

Bốn món đại diện bốn kiểu khó: tóc ngắn nam, tóc ngang vai nữ, nón có vành sát đầu, kính trong.

| Ô | `item_id` | Ghi chú |
| --- | --- | --- |
| Tóc | `hair_short` | Tóc ngắn nam. Bản cũ trên đầu mới trông hói: phải phủ hết sọ trọc tới chân tóc, theo hộp Tóc |
| Tóc | `hair_bob` | Tóc nâu cúp ngang vai. Tách Tóc sau (sau Áo) và Tóc trước (trên Kính) |
| Nón | `hat_aviator` | Mũ phi công có kính bay trên trán. Lòng nón sau Tóc sau, vành trước Tóc trước. **Vẽ kèm mặt nạ cắt tóc**: khi đội, mọi tóc (kể cả tóc nền NV0e và hai tóc ở trên) không lòi ra dưới vành |
| Kính | `glasses_round` | Kính tròn gọng mảnh. Gọng ≥18 px, còn thấy ≥80% tròng, càng gác lên đỉnh tai và nằm dưới tóc mai |

### Đợt R3 · NV3 còn lại (A4)

Làm sau khi lô thử R2 qua cả hai cổng, dùng cách tách lớp và mặt nạ đã duyệt ở R2.

| Ô | `item_id` |
| --- | --- |
| Tóc | `hair_swept` (Vuốt xanh, đang bán), `hair_tousled` (Rối) |
| Nón | `hat_captain` (Thuyền trưởng), `hat_chieftain` (Mào Tù Trưởng), `hat_cloud_cap` (Lưỡi trai Mây) |
| Kính | `glasses_lam` (Lam), `glasses_gala` (Dạ Hội) |

`hat_chieftain` là nón cao nhất game. Phải nằm trong hộp Nón (315, 45, 575, 710); nếu không vừa thì báo ở cổng A,
không tự nới hộp.

### Đợt R4 · Set (NV5, A8)

| `item_id` | Ghi chú |
| --- | --- |
| `outfit_male_pilot` | Set Phi công · Nam: Áo Phi công R1 cộng mũ phi công R2 thành một bộ |
| `outfit_male_wind_ninja` | Set Nhẫn Giả Gió · Nam (đang bán 320): áo ninja xanh đen, khăn che nửa mặt dưới, búi tóc |

Set không theo luật vùng đầu của Áo (quy chuẩn 2.4): được vẽ lấn đầu tự do, qua hai cổng là đạt. Set gồm lớp Áo và lớp đầu riêng (tóc, nón, khăn). Giữ đầu, mắt NV0e. **Cần chốt ở cổng A:** khăn che mặt của Nhẫn
Giả Gió có ẩn ô Mặt (như cờ `hides_slots` của mũ fullface) hay vẽ chồng lên Mặt.

## 4. Cổng A · Concept (`out/<đợt>/<item_id>/concept/`)

Mỗi món trình:

| Tờ | Nội dung |
| --- | --- |
| `so-cu-moi.png` | Bản hiện tại (chụp bằng `captures/2026-12-18/a2/chup.gd`) cạnh bản đề xuất, cùng cỡ |
| `ghep-nam.png`, `ghep-nu.png` | Món chồng 1:1 lên NV0e V3 từng giới (bỏ giới món không hỗ trợ) |
| `phoi.png` | Nón: đội trên tóc nền và trên mọi tóc đã có của đợt. Tóc, Kính: phối với nón rộng nhất đã có. Áo: phối với tóc dài nữ và nón rộng nhất |
| `hop-va-neo.png` | Mặt nạ alpha ≥128 vẽ đè hộp ô, vùng cấm, neo (mục 5.1, 5.2 của quy chuẩn) bằng script PIL |
| `thu-nho.png` | Thu về 1/12 (960) và 1/18 (640) theo nearest, để xem còn đọc được |

Yêu cầu chung:

- Nét và tô như NV0e: nét nâu sẫm theo vật liệu, cel hai đến ba tông, viền ngoài đậm hơn nét trong.
  Số đo theo mục 3 của quy chuẩn.
- Tối đa 3 màu chính. Không chữ, không logo thật; huy hiệu dùng cánh vàng của game.
- Chi tiết nhận ra ≥54 px, khoảng hở giữa mảng màu ≥36 px (mục 4 quy chuẩn).
- Nhãn, thước, tọa độ vẽ bằng script, không để AI vẽ chữ số.
- Ghi prompt vào `out/PROMPTS.md`.

Trình xong thì **dừng**. Liệt kê điểm người dùng cần chọn.

## 5. Cổng B · Bản nháp ingame (`out/<đợt>/<item_id>/ingame/`)

Chỉ làm khi cổng A của món đó đã duyệt. Vẫn không ghi vào `art/`, `equipment/`.

- Lớp PNG nền trong suốt, tên theo ô (`ao-*`, `toc-sau-*`, `toc-truoc-*`, `non-sau-*`, `non-truoc-*`,
  `mat-na-cat-toc-*`, `kinh-*`).
- Xuất qua bước hướng A bằng `xuat-nv1.py` (hoặc bản chép mở rộng), kèm `layers.json` gốc tọa độ như
  `art/equipment/nv1/layers.json`.
- Áo: chạy `tools/fit_check.py` cả `--kind ao` trên mặt nạ nguồn và `--kind ao_xuat_nam`/`ao_xuat_nu` kèm `--layers` trên lớp đã xuất (lệnh ở quy chuẩn 2.4). Phải OK; dán kết quả vào ghi chú.
- Icon Túi và Cửa hàng 192 × 192 cho mỗi món.
- Ảnh Godot Túi, thẻ Nhân vật, ghế Phòng, Cửa hàng ở 960 × 540 và 640 × 360 trên màn hình ảo
  (`docs/workflow/screen-capture.md`), dùng cảnh preview tạm. Chạy với `XDG_DATA_HOME` tạm như mục 2.
- `GHI-CHU-INGAME.md`: hộp bao từng lớp, số đo nét, chỗ lệch so với concept, việc cần làm khi tích hợp.

Trình xong thì **dừng**. Claude tích hợp theo `docs/workflow/asset-requests.md` bước 5, rồi đưa bản cũ vào lưu trữ
theo kế hoạch (A5, A6, A8).

## 6. Ràng buộc

- Không chép hình, tên riêng của game khác. Chỉ học cơ chế.
- Không commit. Không sửa số liệu chiến đấu, giá hay `catalog.json`.
- Không đọc, nạp hay sao chép từ `archive/` và `art/archive/`.
- Không đổi đầu, mặt, mắt NV0e. Món nào cần đổi đầu thì báo ở cổng A.
