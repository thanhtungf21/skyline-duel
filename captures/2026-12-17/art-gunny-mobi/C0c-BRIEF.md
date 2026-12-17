# Brief C0c: sửa viền và vàng cho công trình, HUD V2.5 (SD-02)

C0b đã nộp ở `out/c0b/`. Kết quả rà của Claude (2026-12-17):
- **Nền đảo V2.5 đạt**, người dùng duyệt hướng nền. C0c không vẽ lại nền.
- **Công trình và HUD mất hẳn viền.** Tỉ lệ pixel tối của Sân Đấu còn 0,04%, V2 là 2,87%. Hình thành kiểu 3D bóng như nhựa,
  lệch cả Gunny Mobi lẫn nhân vật.
- Prompt Sân Đấu tự thêm "make most gold arches warm cream sandstone", nên cổng vòm vàng (dấu hiệu nhận diện) thành
  đá kem. Bão hòa trung vị còn 41,59%.
- Dải HUD vàng 13,10%, dưới dải 15–25%, khung trơn.

Nhân vật chibi sẽ được vẽ lại theo hướng Gunny Mobi (MB-22, `docs/design/chibi-v2.md`): **nét mảnh màu tối theo vật
liệu, mất nét ở vùng sáng, tô mềm**. C0c phải khớp với khóa nét này, không khớp với sprite phi công cũ.

C0c **chỉ sửa trên bản V2.5 đã có**, không vẽ lại từ đầu. Không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`.
Không xóa hay ghi đè tệp của C0, C0b. Kết quả ghi vào `captures/2026-12-17/art-gunny-mobi/out/c0c/`.

**Chỉ có cổng A.** Trình xong thì **dừng chờ duyệt**.

## 1. Đọc trước

- `captures/2026-12-17/art-gunny-mobi/C0b-BRIEF.md`, `out/c0b/style-lock-v25.md`, `out/c0b/do-so.py`, `out/c0b/dung-to.py`
- `docs/design/art-gunny-mobi.md`, mục "Rà cổng A C0b"
- `docs/design/chibi-v2.md`, mục "Khóa nét chung với Sảnh"

## 2. Việc cần sửa

| # | Việc | Cách làm | Nghiệm thu |
| --- | --- | --- | --- |
| 1 | **Viền ngoài** cho Sân Đấu, Xưởng Rèn và 5 mảnh HUD | Dựng bằng **script**, không nhờ ImageGen: nới vùng alpha ≥ 128 thêm 4–5 px (ảnh nguồn 1024; HUD 1536×384 dùng 3–4 px). Tô viền bằng màu của pixel liền kề bên trong, giảm V còn 30–40% và tăng S thêm khoảng 10 điểm. Ở mép trên-trái (pháp tuyến hướng lên trái, góc 100°–190°), giảm độ đậm viền dần về 0. Khử răng cưa mép ngoài | Pixel tối (V < 0,25) của công trình 1,5–4%. Mép dưới phải luôn có viền thấy rõ ở 640×360 |
| 2 | **Nét phân mảng bên trong** cho công trình | ImageGen sửa trên bản đã có viền: thêm nét mảnh khoảng 2 px (nguồn 1024) màu bóng của vật liệu ở chỗ giao vật liệu (mái với tường, cột với vòng, gạch với mái, đe với nền). Bỏ nét trong vùng sáng | Nhận ra từng khối ở 960×540. Không có nét đen |
| 3 | **Cổng vòm Sân Đấu về vàng kim** | Trả cổng vòm, vòng cột và vòng lan can về vàng như V2 (`#A66122` bóng, `#DFAA43` thân, `#FFF3D5` phản chiếu). Giữ cột và tường đá kem | Vàng 10–14%. Bão hòa trung vị ≥ 50% (đá kem chiếm diện tích lớn nên chấp nhận dưới 65%) |
| 4 | **HUD dày gờ vàng** | Vành vàng dày hơn khoảng 1,5 lần, thêm gờ kim loại mảnh ở hai đầu ví, dock và nút chính. Không thêm huy hiệu giữa cạnh | Vàng 17–22%. Phần giữa thanh ví, khay dock, nút chính vẫn kéo giãn 9 mảnh được |

Giữ nguyên hình dáng, màu mái tím xen kem, cờ xanh ngọc, mái cam đỏ của Xưởng, hoa và đá ở chân công trình.

## 3. Cổng A · Tờ cần trình (`out/c0c/`)

| Tệp | Nội dung |
| --- | --- |
| `vien.py` | Script dựng viền ở việc 1, chạy lại được, có tham số độ dày và góc mất nét |
| `cong-trinh-sandau-V25c.png`, `cong-trinh-xuongren-V25c.png` | 1024×1024, nền trong suốt |
| `hud-dai-V25c.png` | 1536×384, nền trong suốt |
| `ghep-V25c-960.png`, `ghep-V25c-640.png` | Như `ghep-nen-V25-*` của C0b (nền V2.5) nhưng dùng công trình V25c |
| `kiem-net.png` | Phóng 6×: Sân Đấu V2.5, V25c đặt cạnh nhau. Thêm ô thứ ba đặt concept nhân vật NV0 nếu đã có trong `captures/2026-12-17/chibi-v2/out/nv0/`, nếu chưa có thì dùng sprite phi công hiện tại và ghi rõ |
| `to-so-sanh-V25c.png` | 1920×1080. Hàng: V2, V2.5, V25c. Cột: Sân Đấu, Xưởng Rèn, HUD, crop ghép 640 |
| `do-so.txt` | Chạy lại `do-so.py` của C0b cho V2, V2.5, V25c |
| `style-lock-v25c.md` | Sửa từ `style-lock-v25.md`: số viền, vàng, bão hòa theo kết quả đo thật. Giữ nguyên khối "Nền đảo" |
| `PROMPTS.md` | Prompt các lần sửa ImageGen, ảnh đính kèm từng lần |

Trình xong thì **dừng** và liệt kê: số đo so với nghiệm thu ở mục 2, điểm nào vẫn chưa đạt, và các điểm người dùng
cần chọn.

## 4. Ràng buộc

- Giữ ràng buộc mục 4 của C0. Không dùng ảnh Gunny làm ảnh đầu vào của ImageGen.
- Không commit. Không sửa tệp ngoài `captures/2026-12-17/art-gunny-mobi/out/c0c/`.

## 5. Gợi ý prompt cho việc 2 và 3 (Sân Đấu)

Đính kèm: `out/c0c/` bản Sân Đấu đã có viền script, `out/c0/cong-trinh-sandau-V2.png` (mốc vàng của cổng).

```
Use case: targeted repaint of the attached Skyline Duel arena sprite, 1024x1024 true alpha.
Image 1 is the only edit target; keep its silhouette, outer outline, camera, palette and soft shading.
Image 2 shows only which parts were polished gold: repaint the central arched gate frame, the column
rings and the railing hoops of image 1 back to polished warm gold (#A66122 shadow, #DFAA43 body,
#FFF3D5 narrow reflection). Keep walls, columns and steps cream stone.
Add thin interior seam lines (about 2 px) tinted with each material's own shadow colour where
materials meet: canvas to wall, column to ring, gate to wall, step edges. Lose the seams in sunlit
upper-left areas. No black lines, no new ornament, no text, no external glow or shadow.
```
