Đọc `captures/2026-12-10/dau-nu-b/BRIEF.md`, mục 4 (Cổng B), và làm cổng B cho MB-6.

Cổng A đã duyệt (2026-12-10):
- Mặt nữ: **F2** mắt lục ngọc. Nét lấy từ `out/mat-nu/concept/khung-goc/f2-*.png` (bản đã sửa ô da ở nhắm, khóc, buồn).
- Tóc mặc định nữ: **T1** bob vàng mật ong, lọn xoắn thấp sau tai. Nét lấy từ `out/toc-nu/concept/khung-goc/t1-*.png` và bản dưới mũ trong `toc-nu-phoi.png`.

Việc đợt này: chỉ xuất sprite nháp và chụp kiểm. **Không sửa `art/`, `equipment/`, `battle/`, `ui/` hay code. Không commit.** Kết quả vào `out/mat-nu/ingame/` và `out/toc-nu/ingame/`.

## 1. Sprite mặt (`out/mat-nu/ingame/`)

Cùng khung, gốc và cỡ với đầu nam đang dùng trong `art/equipment/body/chuan/`, để thay thế một đổi một:

| Tệp | Mẫu nam tương ứng | Cỡ |
| --- | --- | --- |
| `head_female_side.png` | `head_side.png` | 569×534 |
| `face_female_side_blink.png`, `_cry.png`, `_sad.png` | `face_side_{blink,cry,sad}.png` | 569×534 |
| `head_female_front.png` | `head_front.png` | 462×465 |

Vùng cắt chung: ngang gốc `(217, 242)` 1138×1068, thẳng gốc `(395, 301)` 924×930, thu đúng một nửa. Viền đầu, tai, cằm phải trùng ảnh nam ở mức pixel. Kiểm bằng cách so alpha với ảnh nam: alpha phải giống hệt, chỉ RGB trong vùng mặt được khác. Ghi số pixel alpha lệch vào ghi chú (mong đợi 0).

## 2. Sprite tóc T1 (`out/toc-nu/ingame/`)

| Tệp | Cỡ | Vùng cắt trên khung đầu |
| --- | --- | --- |
| `hair_female_default_side.png`, `hair_female_default_side_under_hat.png` | 569×534 | ngang chung: gốc `(217, 242)`, 1138×1068 |
| `hair_female_default_front.png`, `hair_female_default_front_under_hat.png` | 522×465 | thẳng **nới riêng cho T1**: gốc `(335, 301)`, 1044×930 (thêm 60 px mỗi bên cho hai lọn) |

Thu đúng một nửa, không tự canh theo biên tóc. Nếu lọn vẫn vượt vùng nới này, báo số đo, không tự nới thêm. Bản `under_hat` theo đúng quy tắc khoét của tóc bob hiện có (`hair_bob_*_under_hat.png`): phần dưới vành mũ, lọn sau tai lộ rõ.

Kèm `layers-entry.json`: mục `hair_female_default` theo định dạng `art/equipment/body/chuan/layers.json` (xem mục `hair_bob`), dùng vùng cắt ở bảng trên, `index` để trống.

Chạy `tools/fit_check.py` cho tóc (`hair_side`, `hair_front`), đưa kết quả vào thư mục.

## 3. Chụp Godot

Dùng màn hình ảo riêng (`docs/workflow/screen-capture.md`) và một cảnh preview **tạm trong `captures/`** (không thêm vào `tools/captures/` hay `tests/`). Chụp 960×540 và 640×360:
- Túi, Sảnh, trận: nữ B mặt F2 tóc T1 cạnh nam B, cùng mặc bộ Phi công B;
- có và không có mũ (Phi công, Mũ NY), có Kính Tròn;
- đủ bốn biểu cảm ở góc ngang (thường, nhắm, khóc, buồn).

## 4. Ghi chú

`GHI-CHU-INGAME.md` trong mỗi thư mục: mốc đo được, số pixel alpha lệch, chỗ khác so với concept, việc Claude cần làm khi tích hợp (`StyleB.applies()` nhận `frame == "female"`, chọn bộ đầu theo `frame`, mục `layers.json` cho T1, tóc mặc định nữ trong `Catalog`). Ghi prompt thật (nếu dùng ImageGen) vào `out/PROMPTS.md`.

Trình xong thì **dừng** chờ người dùng duyệt cổng B. Không tích hợp.
