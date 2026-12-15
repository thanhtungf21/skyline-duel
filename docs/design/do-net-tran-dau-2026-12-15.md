# Độ nét trong trận: map so với nhân vật, vũ khí (2026-12-15)

**Kết luận.** Đúng là độ nét trong trận không đồng bộ. Ảnh map được vẽ với mật độ 1 texel mỗi đơn vị sân, nên ở 1080p bị GPU phóng to gấp 2 và mờ. Nhân vật, vũ khí và đạn có mật độ 4–5,5 texel mỗi pixel màn hình, được thu nhỏ qua mipmap nên nét. Hai bên chênh nhau khoảng **10 lần**. Đợt [MB-20](../plan/sd-11-model-b-migration.md#mb-20--đồng-bộ-độ-nét-lớp-hình-trong-trận) chỉ đồng bộ các lớp bên trong nhân vật, chưa xét đến map.

**Đề xuất.** Làm hai bước. Bước 1 xử lý ngay, không cần vẽ lại: phóng sẵn ba lớp mặt đất của map lên gấp 2, làm mịn và làm sắc, rồi hiển thị ở `scale 0.5`. Bước 2 cho map mới và các lần vẽ lại: Codex giao lớp mặt đất ở cỡ gấp 2 (2880 × 1620). Chi tiết ở [Đề xuất xử lý](#đề-xuất-xử-lý).

**Bước 1 đã tích hợp** (nhánh `sd-09/do-net-map`). Người dùng chọn mức `min` ở cổng A, duyệt bản nháp trong trận ở cổng B và giữ gờ viền hố. Xem [Kết quả Bước 1](#kết-quả-bước-1-đã-tích-hợp-2026-12-15).

## Đo và ảnh

Kịch bản [`tools/captures/sd09_do_net_map.gd`](../../tools/captures/sd09_do_net_map.gd) mở trận thật trên hai map ảnh. Canvas 960 × 540 được kéo lên cửa sổ 1920 × 1080. P1 bắn Pháo, kịch bản chụp lúc đạn đang bay. Ảnh lưu ở `captures/2026-12-15/do-net-map/` (thư mục này không commit):

- `a-doan-tau-1080p.png`, `b-den-gio-1080p.png`: toàn màn hình.
- `*-p1-3x.png`: P1 cùng mặt đất dưới chân, phóng 3× bằng nearest. Nhân vật có viền tối rõ. Mái gỗ toa tàu và cỏ vàng ở đền bị nhòe ngay cạnh đó.
- `*-dan-3x.png`: đạn Pháo nét, đám mây khói phía sau mềm.
- `c-thu-lanczos-sharpen.png`: bản thử Bước 1, đặt cạnh cách hiển thị hiện tại.

| Lớp | Ảnh gốc | Texel mỗi px màn hình ở 1080p | Cửa sổ 1600 × 900 (mặc định) | Nguồn số |
| --- | --- | --- | --- | --- |
| Map: `troi`, `canh-xa`, `nen-cung`, `dat`, `trang-tri`, `may-gan` | 1440 × 810, 1 px = 1 đơn vị sân | **0,5**, phóng to | 0,6, phóng to | `art/maps/*/`, `terrain.json` `size` |
| Viền hố `vien-ho*.png` | 77 – 480 px, 1:1 | 0,5 | 0,6 | `art/maps/*/` |
| Đầu, tóc, mũ, kính | `scale: 2` | 5,5 | 4,6 | `captures/2026-12-11/mb20-texel-sau/texel.json` |
| Thân, vũ khí | atlas lớn | 4,3 – 5,4 | 3,6 – 4,5 | như trên |
| Đạn `arsenal/shots/` | 192 px | chưa đo | chưa đo | `tests/art_density.gd` chưa kiểm |

Các yếu tố khác:

- **Mipmap.** 17 ảnh map đều tắt mipmap (`mipmaps/generate=false`). Hiện việc này không gây mờ, vì mipmap chỉ có tác dụng khi ảnh bị thu nhỏ. Sau Bước 1 thì cần bật.
- **Viền.** Nhân vật có viền tối khoảng 1,5 px màn hình (chuẩn MB-20). Map vẽ kiểu tranh, không có viền. Dải mép mềm 1–2 px alpha trên `dat.png` và `nen-cung.png` (để khử răng cưa) thành 2–4 px mềm khi lên màn hình. Mép đất vì thế trông nhòe hơn mép nhân vật, dù trong ảnh gốc đã đúng chuẩn skill map.
- **Chữ HUD** vẽ thẳng ở độ phân giải màn hình nên sắc nhất. Trên cùng một màn hình có ba mức nét: chữ, nhân vật, map.

## Đối chiếu DDTank41 và Gunny

**DDTank41** (`7fcb552`): mọi lớp vẽ 1:1, nên mật độ tự đồng đều.

- Khung hình cố định 1000 × 600: `Tank.Flash/playgame.aspx` và `Source Flash/src/ddt/data/PathInfo.as` (`GAME_WIDTH`, `GAME_HEIGHT`).
- Cỡ thế giới bằng cỡ ảnh đất: `phy/maps/Map.as`, `_bound` lấy theo `_ground`. Mặt nạ va chạm phía server cũng theo từng pixel (`Game.Logic/Phy/Maps/Tile.cs`). 1 px ảnh = 1 đơn vị = 1 px màn hình.
- Camera trong trận không zoom. `game/view/map/MapView.as` có `_scale = 1` và không chỗ nào gọi đổi tỉ lệ map.
- Thân, vũ khí và đạn chỉ lật ±1, không co giãn: `game/objects/SimpleBomb.as:127`, `GamePlayer.as:803`.
- Lớp đất không làm mịn (`phy/maps/Tile.as`). Chỉ lớp trang bị nhân vật bật `smoothing` (`ddt/view/character/BaseLayer.as`, `reSetBitmap`).
- Không tìm thấy quy định thành văn về mật độ hay độ dày viền. Quy chuẩn của họ là vẽ sẵn đúng cỡ hiển thị.

**Gunny Mobile** chưa có nguồn. Repo gần nhất là gunny-online (`65a65c7`), client J2ME cho Nokia do cộng đồng làm, không phải Gunny Mobile chính thức:

- Mọi ảnh được đổi cỡ sẵn ngoài game cho đúng một mật độ của từng máy (`s=1` hoặc `s=2`), rồi vẽ 1:1. Xem `client/src/PhoneCanvas.java:750` và hàm `img()`.
- Map gốc 480 × 264 phóng 125% bằng Lanczos lên 600 × 330. Sprite giữ nguyên cỡ: `docs/MAP-SCALE.md`, `client/tools/map_scale_assets.py`.
- Vũ khí và đạn thu nhỏ rồi làm sắc bằng UnsharpMask radius 0,65, 125%, chỉ trên pixel đặc (`client/tools/weapon_e72_native.py`).
- Quy tắc: ảnh đã thu nhỏ thì không phóng to lại (`docs/WEAPON-NATIVE-RESTORE.md`). Map phóng 125% nên có lẽ cũng mềm hơn sprite (suy luận, repo không ghi).

Cả hai game đều chốt một mật độ đích, rồi chuẩn bị ảnh ngoài game cho khớp mật độ đó. Không game nào để GPU phóng to ảnh nền lúc chạy.

## Nguồn ảnh map còn lại

- Brief Codex có yêu cầu sinh ảnh 2880 × 1620 rồi thu về 1440 × 810 ([BRIEF-CODEX-TAU](../../captures/2026-12-11/sd-09-map-goc/BRIEF-CODEX-TAU.md), prompt mẫu). Thực tế ImageGen chỉ trả các cỡ cố định: 1672 × 941, 1774 × 887, 2172 × 724, 1536 × 1024. Các kịch bản ghép (`out/*/codex/a/ghep_lop.py`, `ghep-lop.py`) dựng thẳng ở 1440 × 810.
- Thư mục `out/*/codex/nguon/` mà các kịch bản ghép đọc đã bị dọn. Một số ảnh gốc ImageGen còn trong `~/.codex/generated_images/` (phiên 2026-12-11 16:21 và 16:32). Ảnh rộng nhất là dải toa tàu 2172 × 724, chiều ngang chỉ bằng 1,5 lần 1440. Ảnh toàn khung là 1672 × 941, khoảng 1,16 lần.
- Vì vậy **không có nguồn nào ở mức gấp 2**. Ghép lại từ nguồn cũ chỉ được 1,16–1,5 lần, lại phải dò lại tên tệp và đăng ký lại bố cục. Đổi lại công sức thì không đáng.

## Đề xuất xử lý

**Mật độ đích** (đề xuất ghi vào skill map và quy trình trang bị): ở 1080p, mọi lớp trong trận có ít nhất 1 texel mỗi pixel màn hình. Không lớp nào để GPU phóng to. Lớp xa (trời, cảnh xa) và mây gần được phép mềm hơn, vì độ mờ giúp tạo chiều sâu.

### Bước 1: phóng sẵn ba lớp mặt đất (làm ngay)

- Ba lớp `nen-cung`, `dat`, `trang-tri` của hai map: phóng 2 lần bằng Lanczos, rồi áp UnsharpMask (bản thử dùng radius 1, 80%, threshold 2, cần chỉnh khi duyệt). Lưu thành ảnh hiển thị 2880 × 1620 và bật mipmap. `ImageMapArt` vẽ các lớp này với `scale 0.5`.
- **Va chạm không đổi.** `terrain.json` vẫn sinh từ alpha của ảnh 1440. Giữ tệp 1440 làm nguồn va chạm, hoặc thu ảnh 2× về bằng nearest rồi so với `terrain.json` hiện tại, phải trùng từng byte.
- **Khoét hố.** `battle/image_map_art.gd` cắt `dat` theo pixel (`_soil`, `_pieces`, `_rims`). Tọa độ cắt và viền hố phải nhân 2 khi cắt trên ảnh hiển thị. Viền hố `vien-ho*.png` cũng phóng 2 lần theo cách trên.
- **Bộ nhớ.** Mỗi lớp 2880 × 1620 RGBA khoảng 18,7 MB, cộng mipmap khoảng 25 MB. Ba lớp mỗi map là khoảng 75 MB VRAM. Vì vậy giữ `troi`, `canh-xa`, `may-gan` ở 1×. Cần đo lại khung vẽ trên GPU thật.
- **Kết quả kỳ vọng.** Bản thử `c-thu-lanczos-sharpen.png` cho thấy mép mái gỗ, ngói đền và hoa văn mây nét hơn rõ so với bilinear. Mật độ texel thì không tăng thật: chi tiết mới không tự sinh ra, chỉ mép rõ hơn.
- **Kiểm.** Chạy lại `sd09_do_net_map.gd` để có ảnh trước và sau, chạy `match_rules_items`, `art_import`, `ui_smoke`. Chụp hố trên cả hai map bằng `sd09_do_net_ho.gd`.
- **Cổng duyệt.** Đây là tài sản hình nên đi qua [hai cổng](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Cổng A là tờ so sánh 3× trên mỗi map. Cổng B là bản nháp trong trận ở `captures/`.

### Bước 2: map mới giao ở cỡ gấp 2 (quy chuẩn lâu dài)

- Sửa [skill map](../skills/skyline-map-design/SKILL.md) và mẫu brief Codex như sau:
  - Lớp mặt đất và trang trí giao ở 2880 × 1620.
  - Không dựng thẳng ở 1440.
  - Cần ImageGen ra nhiều mảnh cho mỗi lớp (mỗi mảnh khoảng nửa sân) rồi ghép lại, vì một lần sinh không đủ 2×.
  - Lưu ảnh nguồn ImageGen vào `captures/<ngày>/.../nguon/` và không dọn cho đến khi map được duyệt tích hợp.
- `alpha_to_terrain.py` đọc ảnh 2× rồi thu về lưới 1440 cho va chạm, hoặc nhận thêm tham số tỉ lệ.
- Thêm vào `tests/art_density.gd` hai phần kiểm: lớp map trong trận không dưới 1 texel mỗi px ở 1080p (trừ trời, cảnh xa, mây gần), và ảnh đạn `arsenal/shots/` nằm trong dải vũ khí.
- Khi Codex vẽ lại Tàu (vệt gió) hoặc Đền (vết nứt) theo việc đang tồn của SD-09, giao luôn ở cỡ 2×. Đến lúc đó, ảnh của Bước 1 cho map đó được thay bằng ảnh vẽ thật.

### Phương án không chọn

- **Giảm mật độ nhân vật về khoảng 1 texel.** Nhân vật sẽ mất chi tiết ở Túi đồ và khi chụp gần. MB-20 đã chốt chuẩn viền theo mật độ hiện tại.
- **Làm sắc map bằng shader lúc chạy.** Mỗi khung hình tốn thêm lượt xử lý trên ảnh toàn sân, lại dễ sinh quầng ở mép alpha. Bước 1 cho cùng kết quả mà làm một lần ngoài game.
- **Đổi lọc map sang nearest.** Mép sẽ răng cưa và lệch phong cách tranh.

## Kết quả Bước 1 (đã tích hợp, 2026-12-15)

**Ảnh.** Bản 2× của `nen-cung`, `dat`, `trang-tri` (2880 × 1620) và các viền hố `vien-ho*`, tên `<lớp>-2x.png` trong `art/maps/<id>/`, bật mipmap. Ảnh 1440 giữ nguyên làm nguồn va chạm, `terrain.json` không đổi. Trời, cảnh xa, mây gần vẫn 1×.

**Tool** [`tools/upscale_map_layers.py`](../../tools/upscale_map_layers.py), chạy trên RGB nhân sẵn alpha:

| Mức | Dùng cho | Cách làm |
| --- | --- | --- |
| `min` | đất, trang trí (người dùng chọn) | Siêu lấy mẫu (bicubic 4×, Gauss, thu về 2×), lọc song phương, UnsharpMask có ngưỡng. Alpha được làm mờ riêng để mép bậc thang mịn, rồi kéo tương phản ×1,6 quanh tâm 160/255 |
| `mem` | viền hố | Chỉ siêu lấy mẫu, không làm sắc |
| `goc`, `sac` | so sánh ở cổng A | Lanczos + sắc; mịn + sắc mạnh |

- **Tâm kéo alpha 160/255.** Kéo quanh 100/255 làm mép đất bản 2× phình ra khoảng 1 đơn vị so với va chạm. Ở tâm 160/255, mép alpha > 100 của bản 2× trùng ảnh 1440 dưới 1 đơn vị sân.
- **Ghép tờ so sánh cổng A.** `captures/2026-12-15/do-net-map/cong-a/to_so_sanh.py` ghép tờ so sánh. Cần venv có numpy, opencv-python-headless, pillow.

**Code** `battle/image_map_art.gd`:

- `ART_SCALE = 2`. Đất cứng, mảnh đất và trang trí vẽ qua `draw_set_transform` ở 1/2. Mảnh khoét có mipmap.
- Khoét tính khoảng cách theo đơn vị sân, trên pixel ảnh 2×. Viền đền lặp theo `world × ART_SCALE`, viền tàu lấy mẫu ở `31 × ART_SCALE / radius`.
- Vòng khoét đọc ghi `PackedByteArray` thay `get_pixel`/`set_pixel`.
- Pixel bị xóa chỉ hạ alpha, giữ màu. `Color.TRANSPARENT` là trắng và lan vệt sáng vào mép hố qua lọc và mipmap.
- Khoét chạy trên `WorkerThreadPool`. Hố hiện sau 1–2 khung hình, dưới hiệu ứng nổ; luật (va chạm) vẫn khoét ngay.
  - `finish_cuts()` áp mọi hố ngay, cho kịch bản chụp và kiểm tra. `cut()` vẫn chạy đồng bộ.
  - Ảnh đất và ảnh viền được giải nén ở `_reset_ground()` trên luồng chính. Luồng phụ không được nạp resource, vì nạp trong lúc luồng chính đang chờ sẽ kẹt.

**Đo** (headless, trung vị 5 lần, `tools/captures/sd09_do_net_bench.gd`):

| | Bản 1× (`dev`) | Bản 2× |
| --- | --- | --- |
| Luồng chính mỗi hố | 1–3 ms, hố đầu 11–14 ms (giải nén ảnh đất lúc nổ) | khoảng 0 ms |
| Tới khi hố hiện | ngay | 5–14 ms |

**Kiểm hố so với va chạm.** `tools/captures/sd09_do_net_ho.gd` khoét các hố của bộ kiểm cổng B SD-09. Dải lệch liền dài nhất là 2 cột 4 px, bằng bản 1× đo cùng cách. Số ô lệch: Tàu 15 → 131, Đền 24 → 100, đều là điểm trên mép.

**Test.** `match_rules_items`, `ui_smoke`, `art_import` đạt. `art_import` nay kiểm cả `art/maps/*/*-2x.png` có mipmap. `avatar_layers` có dòng lỗi sẵn từ trước trên `dev`, không liên quan.

**Ảnh.** Nằm ở `captures/2026-12-15/do-net-map/` (không commit):

- `cong-a/`: tờ bốn mức.
- `cong-b/00-truoc-sau.png`: trước và sau ở 1080p.
- `cong-b/truoc/`: hố bản 1×.

**Còn mở:**

- Cửa sổ 1600 × 900 chưa chụp.
- Khung vẽ và bộ nhớ trên GPU thật chưa đo (dự kiến thêm khoảng 75 MB VRAM mỗi map).
- Gờ viền hố giờ thấy rõ: người dùng chọn giữ.
- Răng cưa sẵn trong tranh gốc (nóc mái đền) chỉ hết khi làm Bước 2.

## Tiêu chí nghiệm thu đề xuất

1. Ở 1080p, ba lớp mặt đất của hai map đạt ít nhất 1 texel mỗi px. Đo bằng shader `dFdx` như `tools/captures/sd11_mb20_do_texel.gd`.
2. `terrain.json` của hai map trùng từng byte với bản hiện tại. Hố cắt trên ảnh 2× khớp va chạm trong phạm vi một cột 4 px.
3. Người dùng duyệt ảnh trước và sau ở 1080p và 1600 × 900.
4. Khung vẽ trên GPU thật không chậm hơn bản hiện tại quá 1 ms.
5. Skill map và `art_density` đã cập nhật theo Bước 2.
