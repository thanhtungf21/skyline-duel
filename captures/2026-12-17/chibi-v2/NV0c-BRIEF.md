# Brief NV0c: phác chính diện avatar từ concept trận (SD-11 · MB-22)

Người dùng (2026-12-17) không duyệt các khung chính diện Claude dựng: S2, S2b (vai cứng, vuông góc), P1 (chibi theo
chính diện NV0), T1 (đúng hướng nhưng sai body size). Vòng này đổi thứ tự:

1. **Codex vẽ phác chính diện** nhân vật đứng, theo concept trận Phi công đã có (đầu, thân, tay, chân cùng một tỉ lệ).
2. Người dùng duyệt bản phác.
3. Claude đo bản phác đã duyệt rồi dựng skeleton chính diện từ đó. Codex **không** dựng skeleton, không đo theo khung cũ.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. Không xóa hay ghi đè tệp trong
`out/nv0/`, `out/nv0b/`, `out/nv0b-v2/`, `nv0b/`. Kết quả ghi vào **`captures/2026-12-17/chibi-v2/out/nv0c/`**.

**Chỉ có cổng A (bản phác).** Trình xong thì **dừng chờ duyệt**. Không vẽ bản hoàn thiện, không vẽ đồ nền, không vẽ đầu
ngang, không dựng ma-nơ-canh.

## 1. Mốc phải theo

Chỉ dùng ảnh của dự án làm nguồn. Không đưa ảnh Gunny hay ảnh trong `tham-chieu/` vào ImageGen.

| Ảnh | Lấy gì |
| --- | --- |
| `out/nv0/dang-tran-nam-B.png` | **Mốc chính cho nam**: tỉ lệ đầu và thân, độ dài tay chân, độ dày khối, mặt B, đồ Phi công |
| `out/nv0/dang-tran-nu.png` | Mốc chính cho nữ: như trên, mặt nữ, tóc dài lộ dưới mũ |
| `art/equipment/outfit_male_pilot_battle.png` | Sprite trận đang chạy: cùng hình bóng, đối chiếu thân |
| `out/nv0/chan-dung-nam-B.png`, `out/nv0b/chan-dung-nu.png` | Mặt B nhìn thẳng: mắt, mày, mũi, miệng, má |

Đọc thêm: `docs/design/chibi-v2.md` mục "Quyết định đã chốt", `out/nv0/style-lock-nhan-vat-v2.md` (phong cách B).

**Tỉ lệ lấy từ concept trận, không tự đặt.** Nhân vật đứng thẳng chính diện phải là chính nhân vật trong dáng quỳ và
dáng nằm kia, xoay ra trước và đứng dậy:

- cùng cỡ đầu so với thân, cùng độ dài tay (dáng nằm: nắm tay chống cằm), cùng độ dài chân (dáng nằm: chân duỗi);
- cùng độ dày áo bomber, cổ lông, cổ tay lông, giày;
- thân cân đối, **không** chibi đầu to kiểu NV0 chính diện, **không** kéo chân dài thành người lớn.

Nếu hai dáng trong concept cho số đo khác nhau (dáng quỳ áo phồng, dáng nằm chân duỗi), ghi cả hai trong ghi chú rồi chọn
và nói lý do. Không lấy số đo từ khung T1, S2, S2b, P1.

## 2. Vẽ gì

Chỉ vẽ **chính diện avatar**, hai ảnh:

| Tệp | Nội dung |
| --- | --- |
| `phac-chinh-dien-nam.png` | Nam đứng thẳng nhìn chính diện, mặc đủ đồ Phi công như concept trận |
| `phac-chinh-dien-nu.png` | Nữ, cùng tư thế, cùng đồ Phi công, tóc nữ lộ dưới mũ |

**Tư thế:**

- Đứng thẳng, hai chân sát nhau hơi tách, trọng lượng chia đều, mũi giày hơi chếch ra.
- Tay buông tự nhiên, hơi xòe khỏi thân, khuỷu hơi cong. Bàn tay thả lỏng, có ngón cái, lòng tay hướng vào đùi.
- Vai thả lỏng, dốc mềm từ cổ xuống. Không nhún vai, không vai vuông. Khi rà, người dùng xem phần vai đầu tiên.
- Đầu thẳng, mắt nhìn trước, mặt cười nhẹ như concept.

**Phong cách:** như concept trận và mặt B: nét nâu sẫm theo vật liệu, tô cel hai đến ba tông, viền ngoài đậm hơn
nét trong. Màu giữ đúng concept Phi công. Bản phác được phép chưa sạch nét, nhưng hình khối, tỉ lệ và các khớp phải rõ.

## 3. Khổ ảnh

- Canvas **1200 × 1800**, nền trong suốt, nhân vật đứng giữa (tâm x 600).
- **Đỉnh sọ y 200, cằm y 700 (H = 500 px)**, đo trên đầu thật, không tính mũ hay tóc phồng. Ước đỉnh sọ dưới mũ.
- Đế giày đặt ở đâu là theo tỉ lệ concept, không ép. Phải nằm trong canvas, cách đáy ít nhất 60 px.
- Nam và nữ cùng H, cùng tâm x.

## 4. Ghi chú bắt buộc: `out/nv0c/GHI-CHU-CONG-A.md`

1. Nguồn và prompt từng ảnh (chép prompt đầy đủ vào `out/nv0c/PROMPTS.md`).
2. Bảng số đo của từng bản, theo H, tính từ cằm: đáy cổ, mỏm vai, nách, khuỷu, eo, cổ tay, đầu ngón tay, đáy quần, gối,
   cổ chân, đế. Bề ngang: cổ, giữa hai mỏm vai, vai ngoài, ngực, eo, hông, đùi, rộng cả tay.
3. Cùng bảng đó đo trên dáng quỳ và dáng nằm của concept trận (phần đo được), và độ lệch so với bản phác.
4. Chỗ phải tự quyết vì concept không cho thấy (ví dụ bề ngang thân, vì concept chỉ có góc nghiêng), và đã quyết thế nào.
5. Kiểm: nền trong suốt, H đúng 500 ± 10 px.

## 5. Điểm dừng

Trình 2 ảnh và 2 tệp ghi chú, rồi **dừng**. Không tự sửa theo nhận xét của mình sau khi trình. Không chạy bước tiếp theo
(skeleton, đồ nền, đầu ngang, dáng trận). Sau khi người dùng duyệt, Claude đo và dựng skeleton; các vòng sau mới vẽ bản
hoàn thiện theo skeleton đó, qua cổng A rồi cổng B trong `captures/`.
