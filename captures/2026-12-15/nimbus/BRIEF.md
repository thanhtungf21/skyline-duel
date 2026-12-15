# Brief: vẽ concept vòng tròn xoay sau lưng nhân vật (cơ chế Nimbus)

Người dùng muốn đưa vào Skyline Duel hiệu ứng **vòng tròn ma thuật xoay mãi sau lưng nhân vật** theo cấp cường hóa vũ khí, như Gunny/DDTank (cơ chế Nimbus). Bản brief này thay bản đầu trong ngày (bản đó mô tả sai: vòng mảnh có ô vuông). Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/`, `docs/`. Mọi kết quả ghi vào `captures/2026-12-15/nimbus/out/`.

**Chỉ làm cổng A (concept) rồi DỪNG chờ duyệt.** Không làm cổng B (bản nháp ingame), không chạy Godot.

## 1. Đọc trước
- `docs/design/gunny-reference-sources.md`, mục "Hào quang Nimbus theo cấp cường hóa" (cơ chế, bảng mốc, số đo ba vòng xoay thật)
- `docs/workflow/asset-requests.md` (hai cổng duyệt) và `docs/skills/skyline-equipment-art/prompts/style-lock.md` (khóa phong cách)
- `docs/design/body-size-chuan.md` (ma-nơ-canh chuẩn)
- Sơ đồ cấu trúc: `screenshots/sd-11/nimbus/nimbus-so-do.png`
- Ma-nơ-canh: `art/equipment/body/chuan/body_front.png` (310×354) và `body_ground.png`
- Hiệu ứng hiện có để không trùng: `equipment/gear_rank.gd` (ánh sáng +4/+8/+12 dưới chân), `equipment/pow_aura.gd` (hào quang Nộ vàng, sét trắng)

**Ảnh tham khảo của game gốc chỉ để hiểu cơ chế.** Không chép hình, hoa văn hay ký tự. Vòng của Skyline phải là thiết kế riêng: hoa văn, ký hiệu và bố cục tự nghĩ.

## 2. Cơ chế cần thể hiện (số đo lấy từ game gốc)
Vòng tròn **đứng thẳng như tấm đĩa sau lưng**, nhìn chính diện (không phải ellipse nằm dưới chân), tâm ngang khoảng thắt lưng và ngực, đường kính khoảng 1,1 đến 1,3 lần chiều cao nhân vật. Vẽ **phía sau** nhân vật. Xoay mãi, không dừng, không đổi tâm.

| Mốc | Cấu trúc | Xoay | Một vòng |
| --- | --- | --- | --- |
| 1 | Một vành hoa văn, lỗ trống ở giữa (nhìn thấy người qua lỗ) | Thuận chiều kim đồng hồ | khoảng 22 giây |
| 2 | Một ma pháp trận: vòng đôi ngoài, hình sao bên trong, tâm có điểm sáng | Thuận chiều | khoảng 14 giây |
| 3 | **Hai lớp** đồng tâm: vòng ngoài ký hiệu và hình đa giác nhỏ hơn bên trong | **Hai lớp ngược chiều nhau** | khoảng 9 giây |
| 4 | Mới, bạn tự đề xuất: tiến bộ rõ so với mốc 3 (ví dụ ba lớp xoay xen kẽ hoặc thêm vòng xung quanh) | Nêu rõ chiều từng lớp | nhanh hơn mốc 3 |
| 5 | Mới, "dát vàng": rực nhất, hiếm nhất | Nêu rõ | nhanh hơn mốc 4 |

Mốc 1 đến 3 giữ đúng cấu trúc, chiều và nhịp ở bảng. Mốc 4 và 5 do bạn đề xuất. **Không gắn số +N** vào mốc, việc đặt cấp do người dùng quyết sau. Màu từng mốc tự chọn, phải **khác nhau rõ** và hợp với bảng màu Skyline. Không dùng bộ cam, tím, đỏ của game gốc theo đúng thứ tự đó.

Lớp phụ (tùy chọn, nếu còn chỗ ở cổng A): ánh sáng nhỏ ở chân, phía trước nhân vật, cho nhóm mũ và áo (một quầng phát sáng thấp, một vòng ellipse mảnh, một ngôi sao lấp lánh). Chỉ vẽ một tờ, không cần đủ 5 mốc.

## 3. Cổng A · Concept (`out/concept/`)
Mỗi lớp xoay vẽ thành **ảnh riêng, nền trong suốt, hình tròn trọn vẹn**, vì khi làm thật máy sẽ xoay ảnh. Hoa văn phải còn đẹp khi quay (không có chữ hay hướng sáng cố định).

1. `lop-xoay.png`: tất cả lớp xoay của năm mốc, mỗi lớp một ô, nền trong suốt, có lưới nhãn (mốc, tên lớp, chiều xoay bằng mũi tên). Vẽ ở cỡ ít nhất 512 px mỗi lớp.
2. `tren-ma-no-canh.png`: năm mốc, mỗi mốc đặt sau một ma-nơ-canh (`body_front.png`), cạnh nhau, đủ các lớp ở đúng cỡ và tâm.
3. `chuyen-dong.png`: mỗi mốc 6 khung cách đều trong một phần tư vòng quay, mũi tên chiều xoay, ghi "một vòng bao nhiêu giây". Với mốc có hai lớp ngược chiều, khung phải cho thấy hai lớp đi hai hướng.
4. `ghep-voi-do.png`: mốc 2 và mốc 5 sau nhân vật mặc đồ đầy đủ (lấy món có sẵn trong `equipment/catalog.json` hoặc `art/equipment/`), tư thế đứng, để thấy vòng không che mặt và vũ khí.
5. `thu-nho.png`: mốc 1, 3 và 5 ở đúng cỡ nhân vật trong trận 960×540 và 640×360, nền sân thật `art/maps/` (Bến Mây hoặc Cầu Vồng). Mỗi mốc phải còn nhận ra ở 640×360.
6. `PROMPTS.md`: prompt ảnh đã dùng cho từng tờ.

Yêu cầu chung:
- AI vẽ từng lớp trên nền xanh lá `#00ff00` theo style-lock, tách nền sạch (viền lem xanh thì sinh lại), rồi ghép bằng script.
- Nhãn, số mốc, thước, mũi tên, tên vẽ đè bằng script PIL, không để AI vẽ chữ.
- Phong cách B: nét viền tối dày, tô phẳng, bảng màu bão hòa vừa. Vòng phát sáng nhẹ được, nhưng không được làm mờ nhân vật.
- Ảnh nguồn ở cỡ bằng ma-nơ-canh hoặc lớn hơn, không phóng ảnh nhỏ lên.
- Không thêm nhân vật, cảnh hay vật trang trí ngoài brief.

Trình xong thì **dừng**. Cuối câu trả lời liệt kê những điểm người dùng cần chọn: màu từng mốc, hoa văn mốc 4 và 5, mốc nào còn khó phân biệt ở 640×360, vòng có che vũ khí hay mặt không.

## 4. Ràng buộc
- Không commit. Không sửa gì ngoài `captures/2026-12-15/nimbus/out/`. Không chạy `codex exec` lồng nhau.
- Không đổi số liệu chiến đấu hay luật.
- Không chép hình, tên riêng, hoa văn, ký tự hay hiệu ứng của game khác. Chỉ học cơ chế.
