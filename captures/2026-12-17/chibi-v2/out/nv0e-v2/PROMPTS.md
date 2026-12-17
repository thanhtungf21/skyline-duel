# NV0e vòng 2 · Nguồn và thao tác

Dùng ImageGen tích hợp cho mảng vẽ bù và dùng Pillow để căn tọa độ, ghép và đo. Ba ảnh đầu vào là đầu trọc nam, đầu trọc nữ và thân nữ trong [NV0e vòng 1](../nv0e/GHI-CHU-CONG-A.md). Kết quả vẽ bù lưu ở [nguon-va.png](nguon-va.png).

## Prompt ImageGen

> Precise sprite repair reference for the original Skyline Duel game. Produce a separated parts sheet, 3 columns, with no text. Left: image 1 (male bald skin base), centre: image 2 (female bald skin base), right: image 3 (female top and arms only). Preserve existing warm peach/coral palette, thin warm brown outlines, upright straight frontal angle and all lower face, neck and ear positions. Make each of the two bald craniums fuller at the upper temples and round at the crown with one smooth arc from centre to sides, smooth the broken ears/jaw scars, leave the skin completely blank without eyes, brows, nose, mouth or hair. Right column: restore missing cream shirt sleeve and continuous pink cuff on right of image, smooth arm outlines, remove any attached brown hair marks along both sides. Keep the shirt folds and gold wing badge. Flat clean 2D sprite styling and very subtle soft shading. Transparent background. Keep components separate with generous space.

## Căn lớp theo SK1

| PNG | Thao tác |
| --- | --- |
| `dau-tron` | Cắt hai mảng đầu từ tờ vá. Căn theo hàng đỉnh sọ, điểm ghép tai, dái và cằm. Chuyển dần ở quai hàm dưới, giữ đáy cằm và cổ gốc. |
| `than-NV0d-nu` | Lấy bo và cung vai trái đối xứng sang vai phải ở phần từng khuất. Cắt mảng cánh tay sạch từ tờ vá, căn vào mép tay gốc. Giữ sườn áo và huy hiệu từ bộ gốc. |
| `toc-truoc` | Thêm mảng tóc nhỏ ở dải đỉnh y197–276, dùng màu liền kề và mép nâu. Phần mái ở trán và tóc rủ lấy từ vòng 1. |
| `mat-trong` | Chuyển thang xám theo đường gãy qua các mốc tối, trung vị và sáng. Tô lại lõi đồng tử tối theo hình bầu dục hiện có. Giữ alpha và tâm tròng. |
| `than-NV0d-nam`, `toc-sau`, `mat-trang`, `mat-sang`, `long-may`, `mieng-ma` | Dùng dữ liệu lớp NV0e vòng 1 ở tọa độ gốc. |
| `ghep-lai` | Đọc lại từng PNG đầu ra, nhân RGB tròng theo màu mặc định rồi ghép alpha theo SK1. |
| `thu-mau-mat`, `troc-khong-toc`, `so-ghep` | Ghép các lần nhuộm từ cùng bộ lớp. Tờ ẩn tóc bỏ hai lớp tóc và phóng 2×. Tờ so ghép đặt NV0d, bản mới và bản ẩn tóc cạnh nhau. |

Chạy lại bằng `python3 captures/2026-12-17/chibi-v2/out/nv0e-v2/dung-nv0e.py` từ gốc repo. Các tệp trong `ra-doc-lap/` được dựng bằng [script rà vòng 1](../../nv0e/ra-nv0e.py) với đường đọc và ghi trỏ vào vòng 2.
