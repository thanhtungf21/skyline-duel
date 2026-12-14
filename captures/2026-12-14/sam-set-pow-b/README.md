# Sấm Sét phương án B · cổng A

Dựng lại ảnh: `tools/capture-script.sh res://captures/2026-12-14/sam-set-pow-b/concept_b_v2.gd captures/2026-12-14/sam-set-pow-b`
(ra `concept-b-v2-1800.png`). Ảnh hiện trạng để so: `tools/captures/sd11_sam_set_hien_trang.gd`.

## Quyết định của người dùng

- 2026-12-14: chọn phương án B (đổi màu theo bậc, Pow hố to hơn và nổ rộng hơn). Xem `docs/design/so-sanh-co-che-tran-ddtank-gunny.md` mục 10.
- 2026-12-14: bỏ concept v1 (`concept_b.gd`, chỉ đổi màu), làm lại cả đầu đạn, vệt tia và nổ theo DDTank41 và gunny-online.
- 2026-12-14: **duyệt concept v2**, Pow giữ màu vàng (DDTank41 dùng `#CC0099`, không theo).
- 2026-12-14: hố sửa lại: lòng hố hình cầu, viền gợn nhẹ, các vết nứt đen nhỏ hình tia sét như bị cháy. Vết nứt giữ lâu; muội và than hồng (Pow) mờ dần. Chờ người dùng xem `ho-v2-zoom.png`.

## Concept v2

| Phần | Thường (xanh lam) | Pow (vàng) |
| --- | --- | --- |
| Đầu đạn | Cầu plasma, 4 tia nhấp nháy | To 1,4×, 5 tia, vòng tích điện |
| Vệt tia | Hạt sáng mỗi 0,03 s, sống 0,5 s, cỡ 1 → 0,4, sợi điện | Sống 0,3 s, cỡ 1,2 → 0,8, sợi điện đôi |
| Nổ | Chớp, sóng vòng, tia bò mặt đất | Thêm sét giáng từ trên xuống điểm rơi |
| Hố | 24 px, viền gợn nhẹ, 7 vết nứt đen | 29 px (`pow_crater` 1,2), 9 vết nứt dài hơn, than hồng 2 lượt |
| Bán kính sát thương | 82 px | 97 px (`pow_radius` 1,18) |
| Rung màn | 2 px, 0,12 s | 4 px, 0,2 s |

## Ghi chú cho cổng B

- Viền gợn và vết nứt chỉ là lớp vẽ (decal) theo danh sách `craters` của luật. Mặt cắt địa hình trong `match_rules.gd` vẫn là hình tròn, nên chỗ đứng và rơi không đổi.
- Đổi luật: thêm `pow_radius` và `pow_crater` cho Sấm Sét, ghi vào SD-11 và test trước khi sửa.

## Cổng B · bản nháp ingame (2026-12-14)

- 2026-12-14: người dùng duyệt hố (cổng A xong).
- Dựng: `tools/capture-script.sh res://captures/2026-12-14/sam-set-pow-b/ingame_b.gd captures/2026-12-14/sam-set-pow-b/ingame`.
  `arena_draft.gd` là lớp con của `battle/arena.gd`, chỉ dùng khi chụp. Nó vẽ lại Sấm Sét: hạt vệt cộng màu, đầu plasma, nổ, sét giáng (Pow), viền và vết nứt hố, rung nhẹ. Không sửa code game, `art/` hay luật.
- Ảnh: `ingame/tong-hop-zoom.png` (×3, 6 khung × thường/Pow), `ingame/*-tong-hop-960.png`, `*-tong-hop-640.png`.
- Luật giữ nguyên nên số đo là số hiện tại. Pow của Sấm Sét là **3 tia**, mỗi viên khoét 0,70 × 24 ≈ 17 px, bán kính sát thương 82. Concept vẽ 1 viên 29 px / 97 px, chưa khớp. Cần chốt trước khi tích hợp.
- Vết nứt bị cắt tại chỗ ra khỏi nền, nên không có vết treo giữa trời. Viền cháy mảnh được giữ lâu để che mép bậc thang của mặt cắt.
- Lỗi có sẵn, không thuộc phần này: trên Bến Mây, tháp bị khoét thì mất hình quạt trang trí.

## Tích hợp (2026-12-14)

- 2026-12-14: người dùng duyệt bản nháp cổng B, chọn cách 2 cho Pow (hố mỗi viên giữ 0,70 × 24, bán kính sát thương ×1,18) và duyệt hố nông 0,8 cho mọi vũ khí (SD-12 GM-16, ảnh `ho-nong-08/so-sanh-ho-nong-08.png`).
- Tích hợp trên nhánh `sd-11/sam-set-v2`: `equipment/lightning_art.gd`, `battle/arena.gd`, `battle/match_rules.gd`, `battle/rainbow.gdshader`, `battle/image_map_art.gd`, `equipment/catalog.json`. Ảnh nghiệm thu: `tools/captures/sd11_sam_set_v2.gd` → `captures/2026-12-14/sam-set-v2/`.
- Các kịch bản ở thư mục này (`arena_draft.gd`, `ingame_b.gd`, `ho_vs_nhan_vat.gd`, `ho_nong_08.gd`) là bản nháp, chụp trên mã trước khi tích hợp. Sau khi tích hợp, `arena_draft.gd` vẽ chồng lên hình mới nên không còn dùng để so được.
