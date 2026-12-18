# C0a · Rà cổng A1 (Claude, 2026-12-18)

Kết luận: **chưa đạt A1**. Bản ngang có tóc của nam và nữ đạt. Phải sửa đầu trọc, váy nữ và tờ đối chiếu rồi trình lại.

## Đạt

- Mốc dọc: sọ, mày, tròng, cằm, đế khớp V3 (lệch ≤ 0,5 px). Cằm–đế 1,709H và 1,715H.
- Màu: ΔE76 ≤ 0,83 ở da, tóc, áo, quần/váy. Nét: viền 7–10 px, nét trong 6–7 px, trong chuẩn. Gần đen ≤ 2,2%.
- Đầu trong `ngang-*.png` trùng `nguon/dau-toc-*.png`: lệch màu > 24 chỉ 18 px (nam) và 15 px (nữ) trên khoảng 207 nghìn px.
- Bản chớp có cùng bao alpha với bản mở mắt (0 px khác).
- Tóc ngang nam (lọn ngắn nhiều lớp, gáy bo) và nữ (sóng dài gom sau vai) giữ khối và màu V3.

## Phải sửa

1. **Đầu trọc hình trứng và không chồng khít bản có tóc** ([ảnh chồng](ra/chong-toc-troc.png), bản trọc phủ 50%).
   - Sọ nhọn như quả trứng nghiêng, lặp lỗi "sọ trọc hình trứng" của NV0b. NV0e đã sửa thành sọ tròn.
   - Mặt, tai, hàm vẽ lại khác bản có tóc. Trong vùng mặt (x600–900, y500–705) có 13 497/37 441 px (nam) và 12 917/38 870 px (nữ) lệch màu > 24.
   - Phần trọc nằm ngoài bao tóc: 775 px ở nam (hàm, cằm, y628–703) và 1 631 px ở nữ (gáy thò ra sau tóc ở x354–382, y461–600; hàm ở y650–702).
   - Cách sửa: lấy bản có tóc làm gốc, giữ nguyên mặt, mắt, tai, hàm từng pixel. Chỉ vẽ lại phần sọ dưới tóc, tròn như sọ trọc V3 nhìn ngang. Sọ phải nằm trong bao tóc, trừ vùng da hở vốn có (mặt, tai, gáy dưới chân tóc). Kiểm: ngoài vùng tóc, bản trọc khác bản có tóc 0 px.
2. **Váy nữ mặt sau phồng như túi** ([ảnh phóng](ra/zoom-than.png)). Mảng sau váy tách thành khối tròn có hai viền kem, không ra nếp ly. Vẽ lại váy xếp ly ôm hông, xòe nhẹ đều trước sau như chính diện NV0d.
3. **Tờ `doi-chieu.png`**: nền trong suốt nên chữ xanh đậm không đọc được trên nền tối. Nhãn "Mép trên mày" đè lên số 471.5. Đặt nền đặc sáng như `thu-nho.png`, dời cột số.

## Ghi chú

- Vai, thắt lưng, gối là mốc dựng, không phải số đo, nên Δ = 0 ở ba hàng này không chứng minh được gì. Ghi rõ trên tờ là "mốc dựng".
- Tay xa thò ra trước mép quần (nam) và mép váy (nữ) thành một mẩu da nhỏ. Chấp nhận được. Nếu sửa váy thì kiểm lại chỗ này.
- Ở `thu-nho.png`, đầu Model B trông to hơn đầu C0a cùng H. Đo lại H của rig trên ảnh sân ở C0b trước khi đặt ba mức.

## Ba câu hỏi Codex nêu (đề xuất)

1. Gáy bo, độ đầy sọ: giữ gáy bản có tóc. Sọ trọc sửa theo mục 1.
2. Tóc sau nam, nữ: giữ.
3. Mũi: giữ. Ở H = 22 chỉ còn khoảng 1 px.
