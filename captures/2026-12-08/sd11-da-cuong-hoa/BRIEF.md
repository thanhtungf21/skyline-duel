# Brief: vẽ lại icon đá cường hóa cấp 1–5 và hai bùa rèn

Người dùng đã chọn cơ chế, bố cục và cách triển khai Xưởng của gunny-online (2026-12-08). Luật và màn Xưởng đã vào code. Icon đá hiện là hình vẽ bằng code (`S.stone` trong `ui/player_ui.gd`), cùng một dáng, chỉ đổi màu theo họ, nên khó phân biệt cấp đá. Đợt này vẽ lại icon theo kiểu đá của gunny-online. Riêng **đá cấp 5 làm lại thành đá cầu vồng bảy màu**.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/`. Mọi kết quả ghi vào `captures/2026-12-08/sd11-da-cuong-hoa/out/`.

**Làm từng nhóm, qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.
1. Cổng A · Concept: đủ các tờ ở mục 3. Sửa theo góp ý cho tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A của nhóm đó đã duyệt.

Thứ tự: (1) bộ năm đá cường hóa, vẽ cả bộ cùng lúc vì phải đồng bộ; (2) hai bùa. **Từ 2026-12-08 bùa tách sang `captures/2026-12-08/sd11-bua/BRIEF.md` và làm song song**; các dòng về bùa dưới đây chỉ còn để tham khảo.

## 1. Đọc trước

- `docs/workflow/asset-requests.md`, mục hai cổng duyệt.
- `docs/skills/skyline-item-icon/SKILL.md` và `prompt.md` cùng thư mục: phong cách icon đã khóa, cỡ 192×192, kiểm ở 19 px.
- Icon mẫu nét đã duyệt: `art/items/illustrated/teleport.png`, `freeze.png`, `stealth.png`.
- Luật: `docs/plan/sd-11-equipment.md`, mục "Cường hóa theo gunny-online".
- Tham chiếu gunny-online (Gunny Java 7.9.22, commit `65a65c7`), chỉ học dáng, cách phân cấp và bảng màu, **không chép pixel**:
  - `ref/craft-material-0.png` … `craft-material-4.png`: đá cấp 1–5;
  - `ref/craft-material-5.png`, `craft-material-6.png`: Bùa may 25% và Bùa bảo vệ;
  - `ref-gunny-online-xuong-da.png`: bảng tổng hợp màn Tiệm rèn, icon và huy hiệu cấp.
- Tham chiếu Gunny 4.1 (DDTank41, commit `7fcb552`): `ref-gunny41-xuong-da.png`, có tinh thể hổ phách nhiều mặt (`store.swf` #52) và tím (#108).
- Concept cũ không được chọn: `A1-da-cuong-hoa-5-cap.png`, `A2-nam-ho-da.png`. Chỉ xem để tránh lặp lại.

## 2. Món

| Mục | Đá cường hóa cấp 1–5 | Bùa may mắn 25% | Bùa bảo vệ |
| --- | --- | --- | --- |
| id trong kho | `stone_enhance_1` … `stone_enhance_5` | `charm_lucky` | `charm_protect` |
| Tên tệp đề xuất | `stone_enhance_1.png` … `_5.png` | `charm_lucky.png` | `charm_protect.png` |
| Chủ thể | **Cấp càng cao càng mài** (người dùng chốt 2026-12-08 sau lượt 3): C1 đá thô cạnh vỡ, C2 tinh thể thô, C3 nửa thô nửa mài, C4 đá quý mài, C5 đá quý mài kiểu khiên. Mỗi viên 4–6 mặt sáng tối rõ. | Vật đặt trên bệ gỗ nhỏ, như gunny-online. | Như bùa may. |
| Phân biệt cấp hoặc công dụng | **Màu cả viên**: 1 trắng bạc; 2 xanh dương; 3 đỏ hồng; 4 vàng hổ phách; **5 cầu vồng bảy màu** (đỏ, cam, vàng, lục, lam, chàm, tím). Các mặt đá chia dải màu theo thứ tự cầu vồng, có một cạnh sáng trắng. Không dùng ký tự khắc như đá cấp 5 của gunny-online. | Ngôi sao vàng bốn cánh trên bệ. | Khiên xanh trên bệ. |
| Chữ trên hình | Không. Số cấp do game vẽ ("C1"…"C5" ở góc ô). | Không | Không |
| Đọc ở 19 px | Phân biệt được năm cấp chỉ nhờ màu. Đá cấp 5 vẫn nhận ra là cầu vồng, không thành vệt xám. | Nhận ra ngôi sao | Nhận ra khiên |

Phong cách Skyline đè lên kiểu gunny-online: viền xanh than bo mềm, 3–4 tông mỗi màu, một mảng bóng, một cạnh sáng. Không dùng nền ô đen như gunny-online. Không vẽ khung, hào quang hay hạt sáng rời. Đá cầu vồng được nhiều màu hơn mức 3–4 tông, nhưng mỗi dải màu vẫn là mảng phẳng.

## 3. Cổng A · Concept (`out/concept/`)

Trình một tờ PNG cho mỗi nhóm:
- **Bộ đá:** năm đá cạnh nhau ở cỡ chi tiết (khoảng 192 px), rồi ở 56, 32 và 19 px. Hàng 19 px đặt trên nền xanh than HUD (`#183c37`) và trên nền giấy Túi (`#faf4e6`). Thêm một hàng có icon đá cũ (chụp `S.stone`) và ảnh gunny-online tương ứng để so.
- **Bùa:** hai bùa ở cùng các cỡ, đặt cạnh đá cấp 1 và cấp 5 để thấy bùa khác hẳn đá.
- Lưu prompt đã dùng vào `out/concept/prompt.md`.
- Nhãn và cỡ chữ trên tờ vẽ bằng script (PIL), không để AI vẽ chữ.

**Dừng chờ người dùng duyệt dáng đá, bảng màu năm cấp và đá cầu vồng.**

## 4. Cổng B · Bản nháp ingame (`out/ingame/`)

- Xuất PNG RGBA nền trong suốt thật, cắt vào ô 192×192, chừa 6 px mỗi bên (đoạn mã trong `SKILL.md`).
- Render Godot ở 960×540 và 640×360 qua màn hình ảo (`docs/workflow/screen-capture.md`), không ghi đè `art/`. Nạp ảnh từ `captures/` bằng `Image.load_from_file` trong một kịch bản chụp riêng, rồi chụp:
  - Xưởng → Cường hóa, lưới đá và ô đá: chạy `tools/captures/sd11_forge_enhance.gd` làm mẫu;
  - Túi → Đạo cụ → Cường hóa.

**Dừng chờ người dùng duyệt.**

## 5. Sau duyệt (Claude làm, không thuộc đợt này)

- Chép vào `art/items/stones/`, bật mipmaps.
- Thay `S.stone` cho đá cường hóa và bùa trong `ui/forge_panel.gd` và `ui/equipment.gd`. Bốn họ đá thuộc tính giữ hình vẽ code cho tới đợt sau.
- Chạy `tests/ui_smoke.gd`, chụp lại Xưởng và Túi ở hai cỡ.

## 6. Lượt 4 · góp ý sau lượt 3 (2026-12-08)

Người dùng **giữ hướng "cấp càng cao càng mài"** của lượt 3. Dáng là tín hiệu cấp thứ hai ngoài màu. Lượt 4 chỉ sửa để cả bộ liền mạch. Đầu vào: `out/concept/cong-a-bo-da-cuong-hoa-v3.png`, `nguyen-ban-imagegen-v3-c4-c5.png`, `prompt-v3.md`.

| Viên | Giữ | Sửa |
| --- | --- | --- |
| C1 bạc | Giữ nguyên. Đây là mốc nét cho cả bộ. | Không |
| C2 xanh | Giữ dáng tinh thể thô. | Không, trừ khi cần chỉnh nhẹ để hợp C3. |
| C3 đỏ hồng | Giữ màu, kéo về **hồng** hơn (đang nghiêng đỏ ruby). | Làm **cấp chuyển tiếp**: nửa trên mài 2–3 mặt phẳng, nửa dưới còn vỡ thô, để không nhảy cóc từ C2 sang C4. Bo nhẹ các góc nhọn. |
| C4 vàng hổ phách | Giữ dáng mài đệm (cushion). | **Bỏ dải chuyển màu.** Về 3–4 tông phẳng cộng một vệt sáng trắng, như icon `freeze.png`. Bo nhẹ góc cho khớp viền icon mẫu. |
| C5 cầu vồng | Giữ dáng khiên mài và đủ bảy dải màu. | **Bỏ lõi phát sáng và quầng trắng.** Mỗi dải màu là một mảng phẳng, một cạnh sáng trắng. Vẫn phải đọc ra cầu vồng ở 19 px. |

Chung: viền xanh than bo mềm, một hướng sáng từ trên trái, không hào quang, không hạt sáng rời.

Tờ trình lượt 4 (`out/concept/cong-a-bo-da-cuong-hoa-v4.png`, prompt ở `prompt-v4.md`) có đủ các hàng ở mục 3, thêm:
- một hàng đặt v3 cạnh v4 cho C3, C4 và C5;
- một hàng đặt năm viên v4 cạnh `teleport.png`, `freeze.png` và `stealth.png` ở 56 px để so nét.

**Dừng chờ người dùng duyệt cổng A.** Bùa làm theo brief riêng ở `captures/2026-12-08/sd11-bua/BRIEF.md`.

## 7. Quyết định của người dùng (2026-12-08): duyệt lượt 3, bỏ lượt 4

- **Cổng A đã duyệt:** `out/concept/cong-a-bo-da-cuong-hoa-v3.png` (prompt `prompt-v3.md`, nguồn `nguyen-ban-imagegen-v2.png` cho C1–C3 và `nguyen-ban-imagegen-v3-c4-c5.png` cho C4–C5). **Không làm lượt 4**, mục 6 bỏ.
- Làm thẳng **cổng B** theo mục 4: năm tệp `stone_enhance_1.png` … `stone_enhance_5.png` trong `out/ingame/`, đúng dáng và màu lượt 3. Không vẽ lại, chỉ cắt từ nguồn đã duyệt rồi canh vào ô 192×192, chừa 6 px. Năm viên cùng cỡ nhìn thấy và cùng đường đáy.
- Mục 5: bùa có brief riêng, chỉ thay `S.stone` cho đá cường hóa (cả ô đá trên bàn rèn trong `ui/forge_panel.gd`).
