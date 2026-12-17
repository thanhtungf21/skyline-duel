# Brief NV1: món tùy biến đợt 1, Tay đua đường phố (nam) và Cổ động viên (nữ) (SD-11 · MB-22)

**Chạy sau khi NV0e được duyệt.** Dùng bộ mặc định NV0e vòng 2 cân tay đã chốt và neo đầu A1.1 từ bước đo lại.

Đây là đợt món tùy biến đầu tiên trên bản mặc định. Mục đích là chứng minh luật "một bản mặc định, mỗi món một bản
thay": mỗi món vẽ **một lớp cho đúng ô của nó** rồi đặt chồng 1:1 lên bản mặc định. Các ô khác giữ nguyên.

Chỉ **avatar**. Không đầu ngang, **không bản trong trận** (làm sau, theo luật trận ở mục 6).

Người dùng chốt (2026-12-17), ghi ở `docs/design/chibi-v2.md` mục "Quyết định đã chốt":

- Ô Áo là toàn bộ trang phục từ cổ xuống, kể cả giày. Đạo cụ của bộ (xe phân khối lớn, pom-pom) **dính vào Áo**: chỉ để
  trang trí avatar, không phải món Vũ khí. Trong trận vẫn dùng ô Vũ khí.
- **Mặt** chỉ hiện ở avatar. **Mắt** là màu tròng (nhuộm bằng code) và lông mày.
- Không vẽ logo, tên hãng thật (xe, mũ, kính, áo). Thay bằng **huy hiệu cánh vàng của game**.
- **Nón che kín mặt** (mũ fullface): khi đội thì ẩn Tóc, Mặt, Mắt, Kính của người chơi. Bỏ mũ thì các ô đó hiện lại.
- **Avatar và trận theo hai luật khác nhau** về tư thế và hiệu ứng (mục 5, mục 6).
- **Dáng avatar tùy ý, miễn phần đầu trở lên fit được**: Áo mang dáng riêng của món, còn đầu giữ nguyên chỗ để mọi
  món Nón, Kính, Tóc, Mặt, Mắt chồng lên khít.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. Không xóa hay ghi đè tệp trong
các thư mục `out/`, `nv0b/`, `nv0c/` đã có. Kết quả ghi vào **`captures/2026-12-17/chibi-v2/out/nv1/`**.

**Chỉ có cổng A.** Trình xong thì **dừng chờ duyệt**. Cổng B (ghép lên thẻ Nhân vật, Túi, ghế Phòng) do Claude làm
sau khi duyệt.

## 1. Nguồn

| Tệp | Dùng làm |
| --- | --- |
| `out/nv0e-v2-can-tay/ghep-lai-nam.png`, `out/nv0e-v2-can-tay/ghep-lai-nu.png` | Bộ mặc định đã chốt để chồng lớp 1:1 |
| `out/nv0e-v2-can-tay/*` (bản đã chốt) | Lớp đầu, mặt, mắt, tóc và thân. [Tờ duyệt](out/nv0e-v2-can-tay/GHI-CHU-CONG-A.md) · [Bảng mốc đầu vòng 2](out/nv0e-v2/GHI-CHU-CONG-A.md#neo-đầu-chính-diện) |
| `out/sk1/skeleton-avatar.json`, `out/sk1/vung-ve-avatar.png` (SK1 đã duyệt) | Khớp, độ dài xương theo giới khi tạo dáng, neo đầu, vùng vẽ từng ô, vùng đầu cấm (x 310–890, y 175–726) |
| `out/nv0b/set-goc.png` | Bảng màu đồ nền, da, tóc (giữ hex) |

Chỉ dùng ảnh của dự án. Không đưa ảnh Gunny hay `tham-chieu/` vào ImageGen.

## 2. Món cần vẽ

Canvas **1200 × 1800**, nền trong suốt, cùng tọa độ với NV0d (sọ y 200, mắt y 550, cằm y 700, đế y 1560).

### Nam: Tay đua đường phố

| Ô | Tệp | Mô tả |
| --- | --- | --- |
| Áo | `ao-tay-dua-nam.png` | Áo khoác đua ngắn đen phối mòng két và sọc san hô, đệm vai và khuỷu, khóa kéo giữa. Quần đua đen đệm gối, găng tay da, bốt đua cao cổ. Huy hiệu cánh vàng trên ngực trái. **Dáng avatar: ngồi trên xe phân khối lớn (đạo cụ dính Áo), nhìn chính diện, xe nghiêng nhẹ khoảng 8–10° sang trái màn hình**, hai tay nắm ghi-đông, gối kẹp bình xăng. Xe thể thao nhìn thẳng từ trước: bánh trước, chắn bùn, đèn pha, yếm, kính chắn gió thấp, hai gương. Màu xe đen và mòng két, điểm san hô. Thân người nghiêng theo xe, **đầu vẫn thẳng và đúng chỗ** (mục 5). Kính chắn gió, gương không lấn vùng đầu. Không logo, không tên hãng. Món chỉ cho nam |
| Nón | `non-mu-fullface.png` | Mũ bảo hiểm fullface che kín đầu và mặt, kính chắn tối phản quang (không thấy mắt). Đen bóng, sọc mòng két, huy hiệu cánh vàng hai bên. Một lớp, nằm trên cùng. Bao trọn đầu trọc và tóc mặc định, không hở da đầu. **Khi đội: ẩn Tóc, Mặt, Mắt, Kính** |
| Tóc | `toc-ngau-nam-sau.png`, `toc-ngau-nam-truoc.png` | Tóc undercut: hai bên và gáy cạo ngắn, mái dài vuốt dựng ngược ra sau, vài lọn rủ trán. Màu nâu hạt dẻ `#874530`. Chia hai lớp như NV0e |
| Kính | `kinh-ram-nam.png` | Kính râm thể thao ôm mặt, gọng đen, tròng tối ánh mòng két, điểm sáng trắng. Nằm trên mắt và mày, gọng gác lên tai |

Mặt, Mắt giữ bản mặc định.

### Nữ: Cổ động viên

| Ô | Tệp | Mô tả |
| --- | --- | --- |
| Áo | `ao-co-dong-vien-nu.png` | Áo cổ động viên không tay cổ chữ V, nền kem, sọc chéo mòng két và san hô, huy hiệu cánh vàng giữa ngực. Váy xếp ly ngắn mòng két viền san hô, **có quần short bó bên trong** như NV0d. Tất cao trắng sọc san hô, giày thể thao trắng. Mỗi tay một **pom-pom** mòng két và san hô (đạo cụ dính Áo). **Dáng avatar: nhảy co một chân lên, hai tay giơ pom-pom** sang hai bên, không vào vùng đầu (mục 5). Không chữ, không số. Món chỉ cho nữ |
| Mặt | `mat-vui-dan-ma-nu.png` | Thay `mieng-ma`: miệng cười mở thấy răng trên, má hồng đậm hơn mặc định. Thêm **hình dán ở má**: một ngôi sao mòng két bên má trái, một trái tim san hô bên má phải, cỡ khoảng 0,08H. Mắt vẫn mở (để thấy màu tròng) |
| Mắt | Không vẽ tệp mới | **Xanh lam `#2F6FD6`**: nhuộm `mat-trong` của NV0e bằng phép nhân màu. Ghi hex vào ghi chú |

Tóc giữ bản mặc định. Nón, Kính để trống (tùy biến).

## 3. Thứ tự lớp

Theo NV0e, thêm vị trí cho món mới. Từ sau ra trước:

1. `non-*-sau`
2. `toc-sau`
3. Áo (kèm đạo cụ)
4. `dau-tron`
5. Mặt (thay `mieng-ma`)
6. `mat-trang`
7. `mat-trong` (nhuộm)
8. `mat-sang`
9. `long-may`
10. Kính
11. `toc-truoc`
12. `non-*-truoc`, hoặc `non-mu-fullface` (khi đội thì không vẽ lớp 2, 4–11 trừ thân)

Mũ fullface ẩn hẳn Tóc, Mặt, Mắt, Kính nên không cần vùng cắt tóc. Kiểm mũ bao trọn đầu trọc ở mọi mép, kể cả tai.

## 4. Tờ ghép (để rà)

| Tệp | Nội dung |
| --- | --- |
| `ghep-tung-mon-nam.png` | Năm ô xếp ngang: mặc định, chỉ thay Áo, chỉ thay Tóc, chỉ thay Kính, chỉ thay Nón. Các ô khác giữ nguyên |
| `ghep-du-bo-nam.png` | Hai ô: (a) Áo + Tóc + Kính, không mũ; (b) Áo + mũ fullface (Tóc, Kính ẩn) |
| `ghep-tung-mon-nu.png` | Bốn ô xếp ngang: mặc định, chỉ thay Áo, chỉ thay Mặt, chỉ đổi màu Mắt |
| `ghep-du-bo-nu.png` | Mặc định + cả ba món nữ |
| `thu-cheo.png` | Mũ fullface, kính râm đội lên nữ mặc định, tóc undercut đặt lên đầu trọc nữ: kiểm món Nón, Tóc dùng chung hai giới được không. Lệch chỗ nào thì ghi lại, **không sửa đầu** |

## 5. Luật avatar: dáng tự do, đầu cố định

Mỗi Áo **tự mang dáng avatar của nó** (tay đua ngồi xe nghiêng nhẹ, cổ động viên nhảy co chân). Không cần tờ tạo dáng riêng.

- **Đầu cố định:** đầu trọc, mặt, mắt, tóc giữ đúng chỗ và cỡ của NV0d (sọ y 200, cằm y 700, H = 500), nhìn thẳng,
  không nghiêng, không xoay. Nhờ vậy mọi món Nón, Kính, Tóc, Mặt, Mắt chồng 1:1 lên mọi Áo.
- **Từ cổ xuống tự do:** Áo nối cổ ở y 750 như NV0d. Thân, tay, chân xoay tại khớp tùy ý; giữ độ dài tay, chân và bề
  ngang vai như thân NV0d (không kéo dài, rút ngắn chi).
- **Chừa vùng đầu:** phía trên y 750, tay và đạo cụ không lấn vào dải x 280–920 (đầu và vành Nón rộng nhất), để Nón,
  Tóc dài không bị đè.
- Toàn bộ nằm trong canvas, cách mép ít nhất 40 px. Chân trụ có thể nhấc khỏi y 1560 khi nhảy.

## 6. Luật trận: làm sau, không vẽ ở đợt này

Ghi lại để các đợt sau theo. Bản trong trận **đơn giản nhất**:

- Chỉ mang vào hình bóng và màu trang phục, tóc, nón. Tóc, nón phải thay dễ.
- Biểu cảm dùng **bộ chung của trận** (thường, chớp, khóc, buồn), không lấy từ món Mặt.
- Tư thế và hiệu ứng theo các dáng cố định của rig trận, **không lấy dáng avatar**. Không mang đạo cụ dính Áo (xe,
  pom-pom), hình dán má hay chi tiết nhỏ vào trận.

## 7. Yêu cầu

- Mỗi lớp đặt chồng 1:1 lên NV0d, không cần dịch. Áo khớp cổ ở y 750; phần dưới theo luật mục 5.
- Áo vẽ trọn thân từ cổ xuống (da tay, chân lộ ra cũng vẽ trong lớp Áo), không dựa vào thân NV0d bên dưới.
- Mũ fullface bao trọn đầu và tóc mặc định; kính râm nằm khít mắt mặc định, không lệch tròng.
- Đạo cụ không che mặt.
- Nét, tô như NV0d: nét nâu sẫm theo vật liệu, tô cel hai đến ba tông, viền ngoài đậm hơn nét trong.

## 8. Ghi chú bắt buộc

- `out/nv1/GHI-CHU-CONG-A.md`:
  - Hộp bao (alpha bbox) của từng lớp.
  - Lệch mốc cổ của hai Áo so với NV0d (px); hai Áo có lấn vùng đầu không.
  - Hộp bao mũ fullface so với đầu trọc (vượt bao nhiêu px mỗi phía).
  - Kết quả `thu-cheo`: Nón và Tóc dùng chung hai giới được hay phải vẽ riêng.
  - Hex màu Mắt xanh lam và cách nhuộm.
  - Tọa độ khớp (cổ, vai, khuỷu, cổ tay, hông, gối, cổ chân) trong dáng của hai Áo.
- `out/nv1/PROMPTS.md`: prompt hoặc thao tác của từng tệp.

## 9. Điểm dừng

Trình các tệp trên rồi **dừng**. Sau khi người dùng duyệt, Claude ghép thử lên thẻ Nhân vật, Túi, ghế Phòng làm cổng B
trong `captures/`. Chưa đặt `item_id`, chưa sửa `equipment/catalog.json`.
