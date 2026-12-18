# Brief: SD-11 · MB-23 · C0a vòng 2 · sửa cổng A1

C0a vòng 1 (`out/c0a/`) **chưa đạt A1**. Bản rà: `out/c0a/RA-CONG-A1.md`. Vòng này chỉ sửa ba lỗi
đã nêu, giữ nguyên mọi phần đã đạt. Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`,
`battle/`, `ui/`. Mọi kết quả ghi vào `captures/2026-12-18/mb23-tran/out/c0a-r2/`.
**Không ghi đè `out/c0a/`**: giữ vòng 1 để so.

Vẫn ở **cổng A1**. Trình xong thì dừng chờ duyệt. Chưa sang C0b.

## 1. Đọc trước

- `out/c0a/RA-CONG-A1.md` (bản rà, lý do sửa), `out/c0a/GHI-CHU-CONG-A.md`, `out/c0a/PROMPTS.md`
- Ảnh rà: `out/c0a/ra/chong-toc-troc.png`, `out/c0a/ra/zoom-than.png`
- Script dựng tờ vòng 1: `out/c0a/dung-to.py`. Chép sang `out/c0a-r2/` rồi sửa, đổi `OUT`.
- Nguồn V3 và NV0d: `captures/2026-12-17/chibi-v2/out/nv0e-v3/` (`ghep-lai-*.png`,
  `than-NV0d-*.png`, `dau-tron-*.png`), `captures/2026-12-17/chibi-v2/NV0d-BRIEF.md`
- `docs/workflow/asset-requests.md` (hai cổng duyệt)

## 2. Quyết định người dùng đã chốt (ba câu Codex hỏi ở vòng 1)

1. Gáy bo của bản có tóc: **giữ**. Độ đầy sọ trọc: sửa theo mục 3.1.
2. Tóc sau nam (lọn ngắn nhiều lớp) và nữ (sóng dài gom sau vai): **giữ**, không vẽ lại.
3. Mũi: **giữ** như vòng 1.

## 3. Phải sửa

### 3.1 Đầu trọc (nam và nữ)

Lỗi vòng 1: sọ nhọn hình trứng nghiêng (lặp lỗi NV0b). Mặt, tai, hàm vẽ lại khác bản có tóc
(vùng mặt x600–900, y500–705 lệch màu > 24 ở khoảng 13 nghìn px mỗi giới). Phần trọc thò ra ngoài
bao tóc: nam 775 px ở hàm, cằm (y628–703); nữ 1 631 px ở gáy (x354–382, y461–600) và hàm (y650–702).

Cách làm:
- **Gốc là `nguon/dau-toc-*.png` (bản có tóc).** Không sinh lại cả đầu bằng ImageGen.
- Giữ nguyên từng pixel mặt, mắt, mày, tai, má, hàm, cằm, cổ. Chỉ thay vùng tóc bằng sọ trọc.
- Sọ **tròn**, đỉnh sọ y200, theo dáng sọ trọc V3 (`dau-tron-*.png`) nhìn ngang. Không nhọn,
  không phình ra sau như quả trứng. Gáy bo theo bản có tóc.
- Sọ trọc nằm **trong bao alpha của bản có tóc**, trừ vùng da vốn đã hở (mặt, tai, gáy dưới chân tóc).
- Da sọ dùng màu da mẫu của V3, cel 2–3 bậc, sáng trên trái, viền và nét trong theo chuẩn vòng 1.
- Có thể dùng ImageGen chỉ để lấy hình sọ, rồi ghép bằng mask trong script. Phần mặt luôn lấy từ bản có tóc.

Kiểm (in số vào ghi chú):
- Ngoài vùng tóc của bản có tóc: bản trọc khác bản có tóc **0 px** (so RGBA).
- Bản trọc ra ngoài bao alpha bản có tóc: **0 px**.
- Ảnh chồng mới kiểu `chong-toc-troc.png` (bản trọc phủ 50% lên bản có tóc), cả hai giới.
- Đỉnh sọ y200; cằm giữ y702 (nam), y701 (nữ).

### 3.2 Váy nữ

Lỗi vòng 1: mảng sau váy phồng thành khối tròn như túi, hai viền kem, không ra nếp ly.

Cách làm:
- Vẽ lại váy xếp ly **ôm hông, xòe nhẹ đều trước và sau** như chính diện NV0d (`than-NV0d-nu.png`).
  Nếp ly thấy rõ ở góc ngang, gấu váy thành một đường liên tục.
- Giữ màu váy (`#277578` sau chỉnh, ΔE76 ≤ 1 so V3), mép váy y như vòng 1, đường thắt lưng y1021.
- Chỉ đổi vùng váy. Phần còn lại của `ngang-nu.png` giữ nguyên.
- Sau khi sửa, kiểm lại mẩu da tay xa thò trước mép váy. Nếu thành mẩu lạ thì che bằng váy hoặc
  đẩy tay xa ra sau.

Kiểm: ảnh phóng thân trước/sau kiểu `zoom-than.png`, kèm bản vòng 1 cạnh bên.

### 3.3 Tờ `doi-chieu.png`

- Nền đặc sáng như `thu-nho.png`, không trong suốt.
- Nhãn mốc không đè số. Đặt cột số riêng, nhãn "Mép trên mày" không chạm 471,5.
- Ba hàng vai, thắt lưng, gối ghi rõ "mốc dựng" (không phải số đo).
- Nhãn, thước vẽ bằng PIL, không để AI vẽ chữ.

## 4. Giữ nguyên

- `ngang-nam.png` toàn bộ, `ngang-nu.png` ngoài vùng váy, tóc ngang hai giới, bản chớp mắt
  (đã cùng bao alpha với bản mở mắt).
- Mốc dọc, màu, nét, tỉ lệ cằm–đế đã đạt ở vòng 1. Chạy lại đo để chứng minh không lệch.

## 5. Phải trình (`out/c0a-r2/`)

| Tờ | Nội dung |
| --- | --- |
| `ngang-nam.png`, `ngang-nu.png` | Toàn thân, nữ có váy mới. |
| `dau-ngang-nam.png`, `dau-ngang-nu.png` | Có tóc, trọc mới, chớp mắt. |
| `chong-toc-troc-nam.png`, `chong-toc-troc-nu.png` | Chồng 50% trọc lên có tóc. |
| `vay-truoc-sau.png` | Váy vòng 1 cạnh vòng 2, phóng nearest. |
| `doi-chieu.png` | Tờ đối chiếu sửa theo 3.3. |
| `thu-nho.png` | H = 33 và 22 như vòng 1, dựng lại từ bản mới. |
| `nguon/` | Ảnh ImageGen mới (nếu có) và đầu đã căn. |
| `dung-to.py` | Script dựng tờ vòng 2. |
| `PROMPTS.md` | Prompt đã dùng vòng này (chỉ phần mới). |
| `GHI-CHU-CONG-A.md` | Đổi gì so vòng 1, bảng mốc, màu, nét, gần đen, và số kiểm ở 3.1, 3.2. |

Đo nét bằng `python3 tools/measure_line_width.py <png>`. Gần đen đếm như vòng 1.
Ghi chú có ảnh chụp/ảnh nháp thì để trong `captures/`, không commit.

Trình xong thì **dừng**. Liệt kê điểm còn cần người dùng chọn (nếu có).

## 6. Ràng buộc

- Không commit, không sửa ngoài `out/c0a-r2/`.
- Không đọc, nạp hay chép từ `archive/`, `art/archive/`.
- Không chép hình của game khác.
