# MB-21 · Nháp ingame Lu Gạch, Phi công, Cầu Vồng

Hai thân dùng trục ngực 22,62° và 45°. Đầu dùng nguyên lớp Phi công nam, dịch sát thân, nghiêng tối đa 6° và giữ điểm nối dưới cằm. Bản nháp nâng gốc đầu khoảng 2,07 rồi 3,77 đơn vị để chừa khoảng hở với thanh HP trên dốc. [Tờ ghép](../a/01-ghep.png) · [Tờ nhịp Thường và Pow](../a/02-nhip-lu-gach.png) · [Kiểm cổng A](../a/KIEM-A.md)

Mốc nhả đề xuất là **(25,25; −13,0)**, cách tâm nắm **1,92** đơn vị. So với mốc MB-19 **(21,4; −8,6)**, tâm đạn dịch **3,85 đơn vị về trước và 4,4 đơn vị lên**, tổng **5,85** đơn vị. Ở cùng góc, lực và gió, mọi cặp vị trí tại cùng bước bay có độ lệch này cho tới lúc một trong hai đường chạm hoặc ra ngoài sân. Độ lệch điểm chạm xuất riêng trong `do.json` từ hai lượt `MatchRules` chạy cùng điều kiện. Mốc truyền vào combat loadout qua `launch_point`.

| Pha | Khung | Thân | Thời lượng |
| --- | --- | --- | ---: |
| Nằm | `chong_cam` | Nằm | 300 ms dẫn trong đoạn chụp |
| Rút | `nem_rut` | Nằm | 115 ms |
| Ngắm | `nem_ngam_nua` | Nửa | 115 ms |
| Lấy đà 1 | `nem_lay_da_1_nhom` | Nhổm | 25 ms |
| Lấy đà 2 | `nem_lay_da_2_nhom` | Nhổm | 25 ms, giữ tới lúc thả |
| Nhả | `nem_nha_nhom` | Nhổm | 40 + 40 ms, đạn sinh ở đầu khung |
| Theo đà | `nem_theo_da_nhom` | Nhổm | 50 ms còn lại của pha nhả |
| Thu 1 | `nem_ngam_nua` | Nửa | 60 ms |
| Thu 2 | `nem_rut` | Nằm | 65 ms |
| Chống cằm | `chong_cam` | Nằm | 125 ms, rồi về tư thế nghỉ |

Nhịp rút và ngắm giữ 230 ms, hai khung lấy đà giữ 50 ms, pha nhả giữ 130 ms, pha thu giữ 250 ms. Mẫu chia 125 ms đầu của pha thu cho `nem_ngam_nua` và `nem_rut`. Đoạn chụp dùng 640 ms tích lực để thấy khung giữ. Lu Thường ở lưng, tay cầm gạch. Pow chuyển lu vào tay khi rút. [Dữ liệu nhịp](../a/nhip.json) · [Rect sprite và bảng màu](nhom.json)

## Chạy cảnh thử

Chạy từ gốc repo. Kịch bản đọc trực tiếp PNG trong `out/b/sprite/`.

```sh
mb21="$PWD/captures/2026-12-11/mb21-nhom-nem/out/b"
export SKYLINE_XVFB="$HOME/.local/opt/xvfb"
CAPTURE_TIMEOUT=900 tools/capture-script.sh res://tools/captures/sd11_mb21_nhom_nem.gd "$mb21" &&
python3 "$mb21/do-ingame.py" --out "$mb21"
```

- `manifest.json` ghi 12 lượt luật thật, gồm hai ghế × ba góc × Thường và Pow, cùng đường bay mốc cũ cho từng lượt. Vị trí đầu tiên đọc từ `state.flights[0].position`.
- `gif/` có 4 GIF 960×540, 4 GIF 640×360, 4 GIF cận ×4 chậm nửa tốc độ, và bốn tờ 8 nhịp ở 45°. Camera của GIF toàn lượt giữ cố định và lùi đủ để ôm người ném cùng điểm chạm. `frames/*/actual/` có ảnh đứng 960×540 và 640×360 ở tỉ lệ chơi thực.
- `do.json` ghi đủ bảy mục. Tâm đạn được dò dọc đoạn quỹ đạo. Hình đạn được so alpha riêng trên các mẫu cách 10 ms gần điểm phóng. Thân và lu so với cột đất từ `DuelMap.terrain`. Độ đọc dùng ảnh tỉ lệ thật, khoảng hở với thước ngắm của Arena và vùng thanh HP. Mở ảnh cận để xác nhận bằng mắt, nhất là chỗ thân chạm đầu. Các mục trượt vẫn được ghi, script trả mã 1 sau khi xuất ảnh.
- Lượt này đã kiểm concept, kiểm cú pháp Python và chạy bộ đo với dữ liệu giả lập. Dữ liệu pose cho bước dịch gốc đầu lớn nhất 2,30 và tâm nắm 3,94 đơn vị. Bản ghép Pillow sơ bộ theo dốc Cầu Vồng cho thân, lu lưng và thanh HP có khoảng hở. Kết quả Godot và `do.json` sẽ có sau lệnh trên.

## Xem khi duyệt

- Ngắm → lấy đà → nhả đọc rõ ở 640×360. Chân nằm yên, đầu dời nhẹ, vai áo và cằm dính khối khi xem cận.
- Gạch và lu Pow đi trước mặt ở hai khung lấy đà. Xem kỹ hai ghế ở 70° để phát hiện lu quệt phần trước của đầu trong các mẫu đầu tiên.
- Xem lu đeo lưng theo cả hai dốc, kiểm ảnh ở kích thước chơi và khoảng hở với thanh HP, thước ngắm. Dùng điểm chạm 20°, 45°, 70° trong `do.json` để đánh giá mức đổi quỹ đạo.

## Sau duyệt

1. Thêm hai thân, năm khung và rect vào `hand_layer.json`. Cho `HandLayer.frame` chọn thân theo khung. Gắn đầu, lu đeo lưng và vệt vung theo số đo của mẫu.
2. Đặt `hold.hand.launch_point` theo mốc đã duyệt. Nối trường này với đường đọc `hold.launch_point` hiện hành của combat loadout và giữ đạn sinh ngay khi thả.
3. Đối chiếu và cập nhật số trong `match_rules_items`, `combat_power`, `ui_smoke`. Chạy lại cảnh Cầu Vồng ở hai ghế trước khi mở cùng dáng cho các vũ khí ném khác.

Chờ người dùng duyệt
