# Brief NV0e vòng 3: tròng giữ chuyển màu, vá sạch vết cắt (SD-11 · MB-22)

Người dùng đã chốt [NV0e vòng 2 cân tay](out/nv0e-v2-can-tay/GHI-CHU-CONG-A.md) (`out/nv0e-v2-can-tay/`) làm bộ
nguồn. Vòng này là **bản vá trên chính bộ đó**: nguồn mọi lớp là `out/nv0e-v2-can-tay/`. Giữ nguyên sọ tròn, tóc, neo,
dáng tay đã cân và đối xứng, tên tệp, thứ tự lớp, canvas 1200 × 1800. **Chỉ sửa ba lỗi** Claude rà thấy dưới đây (lớp đầu
của bộ cân tay trùng từng pixel với vòng 2 nên lỗi đầu vẫn còn). Không dùng `out/nv0e-v3-phi-cong/` (bản thử lưu đối chiếu).

Tờ rà của Claude trên vòng 2: `nv0e-v2/so-ghep-{nam,nu}.png`, dựng bằng `nv0e-v2/ra-nv0e-v2.py`. Chạy lại script này lên
bản mới để tự kiểm (đổi `R` sang `out/nv0e-v3/`, `O` sang `out/nv0e-v3/ra-doc-lap/`).

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. **Không ghi đè `out/nv0e/`,
`out/nv0e-v2/`, `out/nv0e-v2-can-tay/`, `out/nv0e-v3-phi-cong/`**. Kết quả ghi vào **`captures/2026-12-17/chibi-v2/out/nv0e-v3/`**, đủ bộ tệp như bộ cân tay (lớp không
đổi thì chép sang để thư mục tự đủ).

**Chỉ có cổng A.** Trình xong thì **dừng chờ duyệt**.

Tọa độ dưới đây theo canvas 1200 × 1800, trái/phải theo người xem, sai số khoảng ±15 px. Soát cả vùng lân cận.

## 1. Tròng giữ chuyển màu (`mat-trong-{nam,nu}.png`)

Vòng 2 nâng xám bằng đường cong gãy khúc nên dồn tông: ghép màu mặc định ra một mảng phẳng. NV0d có trên sẫm, dưới sáng
rực, có vòng trong; bản ghép mất cả hai (hổ phách nam thành vàng mù tạt). Mắt phải nam còn viền cam lem ra ngoài nét
tròng (quanh (669, 554)).

- Dựng xám **từ chính tròng NV0d**: chia RGB NV0d cho màu nhân mặc định từng điểm, lấy độ sáng, rồi co dãn sao cho
  trung vị vẫn 170–190, sáng nhất tới 250, đồng tử và viền ≤ 40. Không dùng đường cong gãy làm phẳng giữa tông.
- Giữ chuyển dọc: trung bình 1/3 trên tròng phải tối hơn 1/3 dưới **ít nhất 60 mức xám**. Giữ vòng trong quanh đồng tử.
- Kiểm: tròng nhuộm màu mặc định so với NV0d trong vùng tròng (bỏ đốm sáng), **trung bình lệch RGB ≤ 12, p90 ≤ 30**,
  hai giới. Ghi số vào ghi chú.
- Xóa mọi điểm màu tròng nằm ngoài nét viền tròng. Alpha tròng không vượt quá mép trong của nét viền.
- Làm lại `thu-mau-mat-{nam,nu}.png` đủ 7 ô. Màu nhân mặc định có thể đổi so với vòng 2; ghi lại.

## 2. Làm sạch mép tay nữ (`than-NV0d-nu.png`, `toc-sau-nu.png`)

Dáng tay đã cân ở bộ cân tay giữ nguyên. Chỉ làm sạch mép:

| Chỗ | Lỗi còn ở bộ cân tay | Sửa |
| --- | --- | --- |
| Chỗ tóc dài chạm cánh tay, hai bên, khoảng x 700–720 và 480–500, y 920–940 | Mép trắng nhọn kẹt giữa tóc và tay | Tóc hoặc da phủ kín, không còn pixel nền lọt giữa |
| Viền ngoài cẳng tay hai bên, khoảng y 880–1050 | Nét viền răng cưa, lông tơ | Nét liền, dày đều như đoạn bắp tay |
| Viền trong cẳng tay sát thân | Vệt sáng nhòe dọc mép | Mép gọn, tô da liền |

Kiểm: phóng 2× không còn răng cưa ở viền tay; hai tay vẫn đối xứng qua x600 trong ±2 px như bộ cân tay.

## 3. Vết cắt khi bỏ tóc (`dau-tron-{nam,nu}.png`, `long-may-nam.png`, `mat-trang-nam.png`)

| Giới | Chỗ | Lỗi | Sửa |
| --- | --- | --- | --- |
| Nam | Hai đầu mày, khoảng (495, 480) và (735, 485) | Mày bị cụt, còn mẩu nét sẫm thừa | Vẽ trọn mày hai đầu bo tròn như NV0d, bỏ mẩu thừa |
| Nam | Cạnh mắt trái ảnh, khoảng (570, 517) | Nét mi lạc | Xóa |
| Nam | Quai hàm trái ảnh, khoảng (475, 657) | Đường viền gãy bậc | Làm trơn theo cung hàm |
| Nữ | Tai hai bên | Nét đen vụn trong và quanh tai | Xóa, nét tai liền như NV0d |
| Nữ | Chỗ má nối tai phải ảnh, khoảng (725, 605) | Vệt hồng lạc | Xóa, giữ má hồng đúng chỗ |

Kiểm trên tờ `troc-khong-toc-{nam,nu}.png` (bỏ hai lớp tóc, nền ô cờ, phóng 2×): không còn nét cụt, vụn, vệt hay bậc.
Lớp này còn dùng cho Nón che kín và mọi Tóc khác nên phải sạch cả khi không có tóc.

## 4. Ghi chú bắt buộc

- `out/nv0e-v3/GHI-CHU-CONG-A.md`:
  - Bảng tròng: trung vị, p90, sáng nhất; chênh 1/3 trên và dưới; lệch RGB trung bình và p90 so với NV0d; màu nhân mặc định.
  - Từng chỗ đã vá ở mục 2 và 3, kèm hộp bao.
  - Lệch `ghep-lai` so với NV0d (ngưỡng 10 và 40, hộp bao).
  - Xác nhận sọ, tóc, neo không đổi so với vòng 2 (số đo bề ngang sọ đo lại).
- `out/nv0e-v3/PROMPTS.md`: thao tác sửa từng tệp.

## 5. Điểm dừng

Trình các tệp rồi **dừng**. Sau khi người dùng duyệt, đo lại neo đầu trong `out/sk1/skeleton-avatar.json` (SK1 đã duyệt),
rồi tới [NV1](NV1-BRIEF.md). Đầu trận NV2b lấy đầu vòng này làm nguồn.
