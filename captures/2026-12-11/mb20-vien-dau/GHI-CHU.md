# MB-20 nháp viền đầu (2026-12-11)

Chưa tích hợp: chờ duyệt. `art/` không đổi.

- Viền ngoài đầu: 16 px ảnh gốc (2,9 px màn hình ở 1080p) → 8 px (1,5 px, khớp thân 7 px).
- 10 ảnh trong `a/`: head_side, head_front, head_female_side, head_female_front, face_side_{sad,blink,cry}, face_female_side_{sad,blink,cry}.
- Cách làm (`thin_outline.py`, cần numpy, scipy): bóc viền vào trong, alpha và silhouette giữ nguyên (tóc, mũ, kính vẫn khớp). Phần bóc tô bằng màu da gần nhất. Nét trong (tai, mày, mi, miệng) giữ nguyên. Nét tai chính diện nối tiếp tới viền mới.
- Đã thử làm mảnh cả nét trong: nét vỡ, bỏ.
- Hạn chế: ở chỗ nối tai chính diện còn núm nhỏ khoảng 3 px ảnh gốc. Dải bóng dưới cằm mặt nghiêng có chỗ chuyển màu hơi gắt. Cả hai khó thấy ở cỡ chơi.

Ảnh:
- `so-sanh-tran-1080p.png`, `so-sanh-tui-1080p.png`: cỡ chơi thật.
- `so-sanh-01-tran-nam-nu-960.png`: nam, nữ; thường, nháy mắt, khóc; ×2.
- `ss-*.png`, `zoom-tai.png`: ảnh gốc.
- `truoc/`, `sau/`: kịch bản `sd11_dau_nu_b.gd`, `sd11_mb20_mu.gd`.
