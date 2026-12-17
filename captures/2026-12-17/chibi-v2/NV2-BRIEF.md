# Brief NV2a: thân trận đồ nền trên skeleton T3r (SD-11 · MB-22)

Người dùng chốt (2026-12-17):

- Concept dáng trận NV0b vòng 2 **bị bác** (bố cục người tệ, méo, không cân đối). **Không dùng**
  `out/nv0b-v2/dang-tran-*.png`, `quy-*.png`, `out/nv0/dang-tran-*.png` làm nguồn hay tham chiếu dáng.
- Thân trận **rút gọn**: đầu giữ nguyên cỡ, thân và chân bằng 0,6 lần NV0d, tay theo hợp đồng MB-19. Luật trận không đổi
  (hitbox 28 × 42, điểm phóng, mốc ném MB-21).
- Giữ **nằm chờ** như game hiện tại: **6 dáng**.
- Nam nữ chung một skeleton (MB-6), mọi Áo dùng chung rig.

Vòng này chỉ vẽ **thân trận mặc đồ nền** cho nam và nữ. Đầu ngang không vẽ lại (đặt sẵn để xem tỉ lệ). Tách lớp đầu ngang,
mặt trạng thái, Phi công làm ở vòng sau.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. Không xóa hay ghi đè tệp trong các
thư mục `out/`, `nv0b/`, `nv0c/`, `nv2/` đã có. Kết quả ghi vào **`captures/2026-12-17/chibi-v2/out/nv2/`**.

**Chỉ có cổng A.** Trình xong thì **dừng chờ duyệt**.

## 1. Nguồn

| Tệp | Dùng làm |
| --- | --- |
| `nv2/khung/khung-tran-{dang}.png` | **Khung vẽ**: ma-nơ-canh xám T3r có đầu, nền trong suốt, 1400 × 800, đặt đè 1:1 |
| `nv2/khung/khung-tran-{dang}-guide.png` | Cùng khung, có xương, tên khớp, sàn (xanh) và trần hitbox (đỏ đứt) |
| `nv2/khung/t3r-dang-tran.png` | Tờ tổng 6 dáng |
| `nv2/khung/so-do-T3r.json` | Độ dài xương, góc, tọa độ khớp px trên khung vẽ (`khung_ve.khop_px`) |
| `out/nv0d/chinh-dien-nam-ao-phong.png`, `out/nv0d/chinh-dien-nu.png` (đã duyệt) | **Thiết kế đồ nền, bảng màu, nét, tô.** Nhân vật trận là cùng người này |
| `out/nv0d/GHI-CHU-CONG-A.md` | Bảng hex |
| `out/nv0b-v2/dau-ngang-nam.png`, `dau-ngang-nu.png` | Đầu ngang có tóc, chỉ để ghép xem, không vẽ lại |

Chỉ dùng ảnh của dự án. Không đưa ảnh Gunny hay `tham-chieu/` vào ImageGen.

`{dang}`: `nam_cho`, `bo_a`, `bo_b`, `nam_cam`, `nua`, `quy`.

## 2. Sáu dáng

Nhìn ngang, quay phải, tay chân gần máy quay là bên phải người nhân vật.

| # | `{dang}` | Dáng | Tay |
| --- | --- | --- | --- |
| 1 | `nam_cho` | Nằm sấp chống cằm: ngực nhổm, hai khuỷu tì sàn trước ngực, hai nắm đỡ dưới cằm, cẳng chân gần co lên | Vẽ liền thân |
| 2 | `bo_a` | Bò sát: tay gần vươn trước, khuỷu xa tì sàn; gối gần co dưới hông, chân xa duỗi, mũi giày tì sàn | Vẽ liền thân |
| 3 | `bo_b` | Bò sát, đổi bên so với `bo_a` | Vẽ liền thân |
| 4 | `nam_cam` | Nằm sấp, ngực nhổm, hai chân duỗi | **Thân không tay**: chỉ vai và tay áo cụt tới mép vai. Tay là lớp MB-19 |
| 5 | `nua` | Quỳ một nửa, thân đổ tới khoảng 50°, gối và cẳng chân tì sàn | **Thân không tay** |
| 6 | `quy` | Quỳ thẳng lưng trên gối, cẳng chân và mu giày nằm sàn | **Thân không tay** |

Ở dáng 4–6, tay trên khung chỉ để biết vị trí. Không vẽ tay, chỉ vẽ trọn vai và lỗ tay áo để lớp tay MB-19 đè lên.

## 3. Bộ đồ nền

Như NV0d, giữ hex:

| | Nam | Nữ |
| --- | --- | --- |
| Áo | Áo phông kem `#FFF1D6` cổ tròn, viền cổ và gấu tay mòng két `#278986`, huy hiệu cánh vàng nhỏ ở ngực (thấy được ở góc ngang thì vẽ, khuất thì thôi) | Áo phông kem, viền san hô `#E6786F`, huy hiệu cánh vàng |
| Dưới | Short mòng két đậm `#245B63` ngang trên gối, đai nâu `#784935` khóa vàng `#DFAA43` | Váy xếp ly mòng két `#28777A` ngang giữa đùi, **quần short bó cùng màu bên trong** |
| Giày | Thể thao cổ thấp, thân `#286469`, đế kem `#EFDAB6`, dây kem | Như nam, dây san hô |
| Da | `#F9BF9F`, bóng `#D98980` | như nam |

Nữ: váy rủ theo trọng lực ở từng dáng nhưng **nằm trong hình bóng thân**, không xòe ra ngoài. Ở bò và quỳ, phần lộ dưới
gấu váy là quần short, không lộ đùi trên hay quần lót.

## 4. Yêu cầu hình

- Canvas 1400 × 800, nền trong suốt, cùng tọa độ với khung vẽ. Sàn y 700, H = 300 px.
- **Không có đầu** trong tệp thân. Vẽ cổ và cổ áo tới gốc cổ, **vẽ bù thêm khoảng 16 px da và cổ áo dưới mép đầu**, vì
  đầu nhấp theo nhịp thở và xoay khi trúng đạn.
- Khớp (vai, khuỷu, cổ tay, hông, gối, cổ chân, mũi giày) lệch khung **≤ 9 px (0,03H)**. Khung là phác dáng: được xoay
  khớp tối đa 10° để gối, khuỷu, mũi giày tì sàn tự nhiên, **giữ độ dài xương** và gốc cổ. Ghi mọi chỗ xoay vào ghi chú.
- Điểm tì sàn (khuỷu, nắm, gối, mũi giày, đế) chạm sàn y 700, lệch ≤ 4 px. Không xuyên sàn.
- Đường bao: vải và giày được ra ngoài ma-nơ-canh **≤ 12 px (0,04H)**, không hụt vào trong quá 9 px. Không vượt trần
  hitbox ở dáng 1–4, trừ phần đầu có sẵn.
- Tỉ lệ: đầu to, thân gọn kiểu chibi trận. Không kéo dài thân hay chân để giống avatar.
- Nam và nữ: cùng khung, cùng khớp. Nữ khác áo, váy, tay hơi thon.
- Nét, tô như NV0d: nét nâu sẫm theo vật liệu (da `#6B3A2E`, vải kem `#86664D`, vải mòng két `#163842`), cel 2–3 tông,
  sáng trên-trái, viền ngoài đậm gấp đôi nét trong. Ở cỡ chơi viền ngoài phải còn 1,2–2,0 px màn hình 1080p, nên viền
  trên canvas không mảnh hơn khoảng 6 px.
- Tay chân xa tối hơn tay chân gần một bậc để đọc được hai lớp.

## 5. Tệp trình

| Tệp | Nội dung |
| --- | --- |
| `than-{dang}-{nam,nu}.png` | 12 tệp thân, không đầu, RGBA 1400 × 800 |
| `ghep-{dang}-{nam,nu}.png` | 12 tệp ghép đầu ngang (`out/nv0b-v2/dau-ngang-*.png`) lên thân tại gốc cổ của khung, cùng tỉ lệ khung |
| `chong-khung.png` | Tờ 6 dáng × 2 giới, thân đặt trên khung guide 50% để thấy lệch |
| `co-choi.png` | 6 dáng × 2 giới ở cỡ chơi: cao nhân vật khoảng 33 px và 50 px, trên nền tối và nền sáng |
| `GHI-CHU-CONG-A.md` | Bảng lệch khớp từng dáng (px), điểm tì so với sàn, phần vượt đường bao và trần hitbox, hex dùng, chỗ tự quyết |
| `PROMPTS.md` | Prompt đầy đủ từng tệp |

## 6. Điểm dừng

Trình đủ mục 5 rồi **dừng**. Không vẽ đầu, mặt, tay MB-19, Phi công hay trang phục khác. Sau khi người dùng duyệt,
Claude ghép thử trong Godot ở hai ghế và trên dốc (cổng B), đo lại gốc cổ, mốc ném MB-21 và điểm phóng.
