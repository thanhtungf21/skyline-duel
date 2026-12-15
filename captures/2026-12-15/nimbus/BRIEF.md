# Brief v4: vòng Nimbus cho vũ khí cường hóa (thay v3)

**Quyết định của người dùng (2026-12-15):**
- **Vũ khí cường hóa → vòng tròn Nimbus xoay sau lưng.** Nimbus **thay** ánh sáng hạng vũ khí hiện tại trong `equipment/gear_rank.gd` (vệt sáng chân, bong bóng, sét).
- **Sét quanh người chuyển sang mũ và áo cường hóa.** Đó là đợt sau, **không làm trong brief này**. Ở đây chỉ dựng một tờ kiểm phối hợp (mục 5, tờ 6).
- **Ba mốc, theo màu người dùng chọn:**

| Mốc | Cấp vũ khí | Màu chủ đạo |
| --- | --- | --- |
| 1 | +4 đến +7 | Xanh lam |
| 2 | +8 đến +11 | Xanh lá |
| 3 | +12 trở lên (tối đa hiện là +12) | Đỏ |

Không có mốc "dát vàng". Bỏ mốc 4 và mốc 5 của v3.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/`, `docs/`. Ghi kết quả vào `captures/2026-12-15/nimbus/out/`. **Chỉ làm cổng A rồi DỪNG chờ duyệt.** Không làm cổng B, không sửa mã game.

## 0. Bài học từ v2 và v3 (bắt buộc đọc)
- **v2** (`out-v1/concept/`) bị loại vì trông như sticker hoạt hình: vòng đặc, viền đen, tô phẳng, che người.
- **v3** (`out-v3-concept/`) đạt về chất liệu: nét sáng mảnh, lõi trắng, dải rune, nền đen, master 2048. **Giữ hướng này.** Nhưng v3 bị loại vì:
  1. **Mất chi tiết ở cỡ thật.** Toàn bộ nét chỉ là sợi tơ, nên khi thu nhỏ còn một đốm mờ. Vòng gốc DDTank có một dải chính đậm, sáng, có thân.
  2. **Mất trên nền sáng.** Chỉ trộn cộng sáng (additive) nên trên nền trời, nền giấy hay nền xanh bạc hà thì vòng bị bạc màu thành trắng.
  3. **Lớp trong rối.** "Ấn lục giác", "Bốn cung đan", "Mười hai tia đan" là các đường cắt ngẫu nhiên, nhìn như nháp hoặc tranh dây.
  4. **Mốc khó phân biệt.** Mốc 2 và 3 cùng kiểu "vành chữ cộng hình học", màu cũng gần nhau.
  5. **Chưa có chuyển động thật.** Hạt và nhịp thở chỉ là chấm vẽ đè lên ảnh tĩnh.
  6. **Thử sai chỗ.** v3 thử Nimbus trong trận (50 px), nhưng hiệu ứng hạng **chỉ hiện ở avatar**, không hiện trong trận (xem mục 1).

## 1. Đọc và nhìn trước
- **Mã hiện tại cần thay:** `equipment/gear_rank.gd` (`TIER_LEVELS`, `COLORS`, `figure_aura`, `slot_border`) và `equipment/figure_stage.gd`.
  - `FigureStage` là khung dùng chung cho mọi màn có avatar: Túi, Thẻ Nhân vật, Cửa hàng, ghế lớn và ghế nhỏ ở Phòng chờ.
  - Hằng số khung: `HEAD_TOP` 64, `REACH` 30, `LIGHT_UNIT` 50, `FIT_SHARE` 0,75, `DISC_RADIUS` 18,2.
  - Vòng phải nằm gọn trong khung này. Nếu không vừa thì nêu con số cần đổi, **không tự sửa**.
- **Quy tắc và ngữ cảnh:**
  - `docs/plan/sd-11-equipment.md` mục "Hạng vũ khí theo cường hóa (+4, +8, +12)" và HK-2. Hào quang hạng **chỉ ở avatar**, trong trận không có. Trong trận chỉ có hào quang Nộ ở `equipment/pow_aura.gd`, vàng có sét trắng, phải khác hẳn.
  - Cơ chế gốc và số đo ba vòng: `docs/design/gunny-reference-sources.md` mục "Hào quang Nimbus theo cấp cường hóa".
- **Ảnh tham khảo, chỉ học đặc tính, không chép:**
  - `ref-ddtank-circles.png`, `swf/_sheet.png`, `ref-vip-ring.png`.
  - Ghi vào `PROMPTS.md` các số đo đo được trên mẫu gốc: tỉ lệ dày dải chính so với đường kính, số bậc nét, độ lan quầng.
- **Ảnh chụp màn thật để ghép:**
  - `screenshots/sd-11/tui-do-godot-960x540.png`
  - `screenshots/sd-11/nhan-vat-godot-960x540.png`
  - `screenshots/sd-11/cua-hang-godot-960x540.png`
  - Ảnh Phòng chờ mới nhất trong `screenshots/sd-02/` (ghế lớn và ghế nhỏ).
  - Đo cỡ avatar thật trên các ảnh này: chiều cao nhân vật, đường kính khung, màu nền.
- **Ma-nơ-canh:** `art/equipment/body/chuan/body_front.png`.

## 2. Phong cách VFX (giữ từ v3, bổ sung)
Lớp VFX **không theo phong cách B** của nhân vật. Không viền đen, không tô phẳng, không bóng khối. Nhân vật giữ nguyên.

1. **Ba bậc nét, bắt buộc.** Mỗi mốc đều có đủ ba bậc. Tỉ lệ tính theo đường kính vòng D.

| Bậc | Thành phần | Độ dày | Vai trò |
| --- | --- | --- | --- |
| A, khung | Một dải chính sáng, có thân | 4 đến 7% D | Còn nhận ra khi D chỉ 60 px. Phải có màu mốc rõ, lõi sáng hơn mép. |
| B, cấu trúc | Vành phụ, sao hoặc đa giác đều, dải rune | 1 đến 2% D | Nhận ra ở D 120 px trở lên |
| C, chi tiết | Vạch chia, vành chấm, rune nhỏ, flare, hạt | dưới 1% D | Chỉ để đẹp ở cỡ lớn, mất ở cỡ nhỏ cũng được |

2. **Hình học sạch, đối xứng tuyệt đối.**
   - Mọi lớp trong là đa giác đều, sao đều {n/k} hoặc cung đều, đối xứng xoay bậc n.
   - **Cấm** đường cắt ngẫu nhiên, nét cong tự do, đường "đan" kiểu tranh dây.
   - Rune tự thiết kế, đều nhịp, không phải chữ có thật.
3. **Trộn hai lớp, chạy được trên cả nền sáng và nền tối.** Mỗi lớp xoay xuất **hai ảnh**:
   - `<ten>-mau.png`: RGBA nền trong suốt, trộn thường (normal). Nét mang màu mốc **đậm, bão hòa**, kèm một quầng màu đậm hơn hẹp quanh nét để tách khỏi nền sáng. Đây là lớp "đọc được".
   - `<ten>-sang.png`: RGB nền đen thuần, trộn cộng (additive). Lõi trắng và quầng sáng. Đây là lớp "phát sáng".
   - Trên nền tối, lớp sáng nổi bật. Trên nền sáng, lớp màu giữ hình. Ghi tỉ lệ alpha đề xuất cho từng lớp.
4. **Sắc nét.** Master 2048×2048, vẽ hình học bằng mã (Cairo, Skia hoặc tương đương) như v3 là được. Nếu thu nhỏ bị răng cưa hay nhòe thì xuất thêm **bản cỡ nhỏ riêng** (LOD, 256 px) với nét bậc A và B dày hơn, nêu rõ ngưỡng đổi bản.
5. **Màu từng mốc.** Lõi gần trắng, quầng và lớp màu bão hòa.
   - Mốc 1: xanh lam (cyan sang blue).
   - Mốc 2: xanh lá (lục bảo sang lá chuối, không ngả xanh ngọc để khỏi lẫn mốc 1).
   - Mốc 3: đỏ (đỏ son, lõi trắng hồng). Tránh đỏ đen giống sét +12 cũ, và tránh vàng cam của hào quang Nộ.
   - Đưa mã màu hex cho lõi, quầng và lớp màu.

## 3. Cơ chế và ba mốc
Vòng **đứng thẳng như tấm đĩa sau lưng**, nhìn chính diện. Tâm ngang ngực và thắt lưng. Đường kính 1,1 đến 1,3 lần chiều cao thân (không tính mũ cao). Vẽ **phía sau** nhân vật, xoay mãi. Lòng vòng phải đủ thưa để thấy rõ người.

Ba mốc phải **khác nhau ở hình dáng ngoài**, không chỉ khác màu. Che màu (ảnh xám) vẫn phân biệt được ba mốc.

| Mốc | Cấu trúc bắt buộc | Xoay | Một vòng | Kỹ xảo |
| --- | --- | --- | --- | --- |
| 1 · Lam · +4..+7 | **Một vành đơn**: dải chính bậc A mang dải rune, lòng trống hoàn toàn. Một lớp. | Thuận chiều | ~22 s | Quầng thở chậm (chu kỳ ~3 s) |
| 2 · Lá · +8..+11 | **Ma pháp trận đầy**: vòng đôi ngoài (hai dải bậc A và B cách nhau rõ), một sao đều nhiều cánh nội tiếp chạm vòng trong, điểm sáng ở tâm. Một lớp. | Thuận chiều | ~14 s | Thở, một tia sáng chạy dọc dải ngoài |
| 3 · Đỏ · +12 | **Hai lớp ngược chiều**: vành rune ngoài bậc A, và một sao đều sáu hoặc tám cánh (hoặc ngôi sao lồng lục giác) bậc A và B ở trong, nhỏ hơn khoảng 75%. Thêm vành hạt quay rất chậm ngoài cùng (tùy chọn). | Ngoài ngược chiều, trong thuận chiều | ~9 s | Thở nhanh hơn, hạt sáng bay lên, flare ngẫu nhiên trên vành |

Kỹ xảo dựng được bằng Godot: `rotation`, tween scale và alpha, `GPUParticles2D` hoặc `CPUParticles2D`, `CanvasItemMaterial` blend add, shader cho tia chạy (mask góc xoay). Trong `PROMPTS.md`, viết "công thức VFX" cho từng mốc gồm: tốc độ từng lớp (độ/giây), biên độ thở, số hạt, vòng đời và màu hạt, số draw call, bộ nhớ texture. Mục tiêu là ghế nhỏ Phòng chờ có thể vẽ cùng lúc **8 avatar** mà vẫn trơn.

## 4. Tiêu chí tự chấm (chưa đạt thì sinh lại, tối đa 3 vòng, rồi mới trình)
1. **Đọc được ở cỡ nhỏ:** ở D = 60 px, ba mốc phân biệt được bằng hình (ảnh xám) và bằng màu.
2. **Trên nền sáng:** trên nền Túi (giấy sáng), nền Cửa hàng (bạc hà) và nền trời Bến Mây, vòng giữ màu, không bạc trắng.
3. **Không che người:** mặt, tay và vũ khí không bị nét bậc A đi qua quá một lần. Đo và ghi lại.
4. **Không có lớp rối:** mọi lớp đạt đối xứng xoay bậc n. Tự xoay 360/n độ rồi so pixel: lệch dưới 2%.
5. **So với mẫu gốc:** dải chính ít nhất dày bằng mẫu cùng mốc, và độ sáng lõi tương đương.

## 5. Cổng A · Concept (`out/concept/`)
1. `lop-xoay.png`: tất cả lớp của 3 mốc. Mỗi lớp hai ô (lớp màu trên nền caro trong suốt, lớp sáng trên nền đen) kèm ảnh ghép hai lớp trên nền xám trung tính. Có nhãn. Thư mục `lop/` chứa các file master `-mau` và `-sang` 2048 px, cùng LOD nếu có.
2. `bac-net.png`: mỗi mốc thu về D 60, 96, 140, 256 px, hàng trên bản màu, hàng dưới bản xám. Đây là bằng chứng cho tiêu chí 1.
3. `tren-man-that.png`: 3 mốc ghép vào **ảnh màn thật** ở đúng cỡ avatar đo được: Túi, Thẻ Nhân vật, Cửa hàng, ghế lớn và ghế nhỏ Phòng chờ, ở 960×540. Thêm một hàng 640×360 cho ghế nhỏ. Mỗi ô phóng 2 lần bên cạnh để xem chi tiết.
4. `nen-sang-toi.png`: 3 mốc trên 4 nền (giấy Túi, bạc hà Cửa hàng, trời sáng, đền tối), so ba cách trộn: chỉ cộng sáng, chỉ màu, hai lớp. Đây là bằng chứng cho tiêu chí 2.
5. `chuyen-dong/`: **GIF thật** cho mỗi mốc, 2 đến 3 giây, 30 fps, ở D 256 px. Mốc 3 phải thấy rõ hai lớp quay ngược chiều, hạt và flare. Thêm `chuyen-dong.png` với 6 khung tĩnh trong 1/4 chu kỳ để xem nhanh.
6. `phoi-hop-set.png`: mốc 3 (đỏ) đặt cùng nhân vật đang có sét +12 hiện tại của `gear_rank.gd` (mô phỏng như sét chuyển về mũ và áo), để người dùng xem hai hiệu ứng có đá nhau không. Đề xuất màu sét cho mũ và áo nếu đỏ chồng đỏ bị rối. **Chỉ là tờ kiểm, không thiết kế sét mới.**
7. `vien-o-tui.png`: đề xuất viền ô Túi theo màu mới (lam, lá, đỏ) thay vàng, tím, đỏ hiện tại, ở cỡ ô thật. Chỉ đề xuất.
8. `so-sanh-voi-goc.png`: mỗi mốc cạnh mẫu gốc gần nhất, kèm bảng chấm 5 tiêu chí ở mục 4 (đạt hoặc chưa đạt, có số đo).
9. `PROMPTS.md`: cách dựng (mã, prompt nếu dùng ImageGen), số đo mẫu gốc, công thức VFX, bảng màu hex, kết quả tự chấm từng vòng.

**Quy tắc chung:**
- Nhãn và mũi tên vẽ bằng script, không để AI vẽ chữ.
- Không thêm nhân vật, cảnh hay vật trang trí ngoài brief.
- Không chép hình, hoa văn hay ký tự của game khác.

Trình xong thì **dừng**. Cuối câu trả lời liệt kê điểm cần người dùng chọn:
- màu hex từng mốc
- cách trộn
- có cần LOD không
- vòng có vừa khung `FigureStage` không, nếu không thì cần đổi số nào
- màu sét cho mũ và áo
- viền ô Túi
- chi phí hiệu năng

## 6. Ràng buộc
- Không commit. Không sửa gì ngoài `captures/2026-12-15/nimbus/out/`. Không chạy `codex exec` lồng nhau.
- Không đổi số liệu chiến đấu hay luật. Nimbus chỉ là ngoại hình, không chỉ số nào đọc nó.
- Không chép hình, tên riêng, hoa văn, ký tự hay hiệu ứng của game khác. Chỉ học cơ chế và đặc tính thị giác.
