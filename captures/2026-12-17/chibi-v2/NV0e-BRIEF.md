# Brief NV0e: mẫu đầu, mặt, mắt, tóc tách lớp trên A1 (SD-11 · MB-22)

**NV0d đã duyệt (2026-12-17).** Vòng này lấy đầu và mặt của hai nhân vật NV0d đã duyệt, tách thành các lớp chuẩn để
mọi món Nón, Kính, Tóc, Mặt, Mắt sau này vẽ và gắn lên. Claude đo các lớp này để dựng bảng neo chính diện A1.1.

Chỉ **chính diện avatar**. Không đầu ngang, không dáng trận.

Người dùng chốt (2026-12-17), ghi ở `docs/design/chibi-v2.md` mục "Quyết định đã chốt":

- Ô ngoại hình: Áo (toàn bộ từ cổ xuống, kể cả giày), Nón, Kính, Tóc, Mặt, Mắt, Cánh, Set.
- **Mặt** (biểu cảm, hình xăm, khuyên) chỉ hiện ở avatar và chân dung, không hiện trong trận.
- **Mắt** (màu mắt, lông mày) hiện cả avatar và trận. Tròng mắt nhuộm màu bằng code, lông mày là lớp riêng.
- Set vẽ trọn, không dùng các lớp này.
- **Avatar: đầu chặt, thân linh hoạt.** Khi duyệt NV0d, người dùng giữ ảnh dù vai hẹp hơn A1: thân avatar chuẩn
  là ảnh NV0d, A1 sẽ sửa theo ảnh. Vòng này chỉ đụng đầu, mặt, tóc, nên **mốc đầu phải chính xác**: mọi lớp đặt
  chồng 1:1 lên NV0d, không co giãn, không dịch.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. Không xóa hay ghi đè tệp trong
các thư mục `out/` và `nv0b/`, `nv0c/` đã có. Kết quả ghi vào **`captures/2026-12-17/chibi-v2/out/nv0e/`**.

**Chỉ có cổng A.** Trình xong thì **dừng chờ duyệt**.

## 1. Nguồn

| Tệp | Dùng làm |
| --- | --- |
| `out/nv0d/chinh-dien-nam-ao-phong.png`, `out/nv0d/chinh-dien-nu.png` (bản đã duyệt) | Đầu, mặt, tóc gốc. Mọi lớp phải trùng khít các ảnh này |
| `out/nv0d/chinh-dien-nam-ba-lo.png` | Chỉ để đối chiếu: đầu trùng pixel bản áo phông, không cần vẽ riêng |
| `nv0c/khung/khung-avatar-A1-{nam,nu}.png`, `so-do-A1.json` | Chỉ dùng mốc đầu A1: sọ y 200, mắt y 550, cằm y 700. Không dùng bề ngang thân A1 |

Chỉ dùng ảnh của dự án. Không đưa ảnh Gunny hay `tham-chieu/` vào ImageGen.

## 2. Vẽ gì

Canvas **1200 × 1800**, nền trong suốt, cùng tọa độ với ảnh NV0d (đặt chồng 1:1 là khớp). Mỗi giới một bộ, tên có
hậu tố `-nam` hoặc `-nu`:

| Tệp | Nội dung |
| --- | --- |
| `dau-tron-{nam,nu}.png` | Đầu trọc và cổ: vòm sọ đầy đủ tới y 200, tai, da, **không tóc, không mắt, không mày, không miệng**. Đây là nền để vẽ Nón và Tóc |
| `mat-trang-{nam,nu}.png` | Lòng trắng mắt, viền mắt, mi (nữ có mi dưới như NV0d). Không có tròng |
| `mat-trong-{nam,nu}.png` | **Chỉ tròng và đồng tử**, tô **thang xám** (sáng ở dưới, tối ở trên như mắt B), để code nhuộm thành màu bất kỳ. Phần bị mi trên che phải cắt sẵn |
| `mat-sang-{nam,nu}.png` | Điểm sáng trên mắt (trắng), lớp trên cùng, không bị nhuộm |
| `long-may-{nam,nu}.png` | Lông mày, nâu như tóc |
| `mieng-ma-{nam,nu}.png` | Miệng cười nhẹ, má hồng, mũi (nếu có) |
| `toc-sau-{nam,nu}.png` | Phần tóc nằm **sau đầu và sau thân**: gáy, tóc dài rủ sau vai (nữ) |
| `toc-truoc-{nam,nu}.png` | Phần tóc nằm **trước mặt và trước vai**: mái, tóc mai, lọn tóc rủ trước vai (nữ) |
| `ghep-lai-{nam,nu}.png` | Ghép đủ các lớp trên theo thứ tự ở mục 3, đặt lên thân NV0d: phải giống hệt ảnh NV0d đã duyệt |
| `thu-mau-mat-{nam,nu}.png` | Tờ thử: cùng mặt, tròng nhuộm 6 màu (hổ phách, mòng két, nâu, xanh dương, tím, xám), xếp ngang |

## 3. Thứ tự lớp chính diện

Từ sau ra trước:

1. `toc-sau`
2. thân và Áo (NV0d)
3. `dau-tron`
4. `mieng-ma`
5. `mat-trang`
6. `mat-trong` (nhuộm)
7. `mat-sang`
8. `long-may`
9. `toc-truoc`

Mũ, Kính, Cánh, trang trí Mặt không vẽ trong vòng này. Chừa chỗ: Cánh sau `toc-sau`; trang trí Mặt giữa `dau-tron` và
`mieng-ma`; Kính giữa `long-may` và `toc-truoc`; lòng mũ sau `toc-sau`, vành mũ trên `toc-truoc`.

## 4. Yêu cầu

- `ghep-lai` lệch ảnh NV0d đã duyệt ≤ 2 px ở mọi mép; không lộ khe giữa tóc trước và tóc sau.
- `dau-tron`: vòm sọ tròn đầy, không hình trứng, không méo ở chỗ tóc từng che. Tai nằm đúng chỗ của ảnh NV0d.
- `mat-trong`: chỉ thang xám, không pha màu, để nhuộm sạch. Nhuộm 6 màu ở tờ thử bằng phép nhân màu.
- Tóc trước, tóc sau: đường cắt nằm ở chỗ tóc chạm vai và tai, để sau này Nón cắt được tóc trước mà giữ tóc sau.
- Nét, tô như NV0d.
- Tóc nam giữ đúng khối tóc bồng của NV0d (mép trên alpha y 189), không tỉa gọn.

## 5. Ghi chú bắt buộc

- `out/nv0e/GHI-CHU-CONG-A.md`: lệch `ghep-lai` so với NV0d (px); tọa độ đo được: đỉnh sọ, đường chân tóc giữa trán,
  tâm hai tròng, sống mũi, miệng, hai tai (đỉnh và dái), mép trên lông mày; cách nhuộm đã dùng cho tờ thử.
- `out/nv0e/PROMPTS.md`: prompt hoặc thao tác tách lớp từng tệp.

## 6. Điểm dừng

Trình các tệp trên rồi **dừng**. Sau khi người dùng duyệt, Claude đo và dựng A1.1 (neo chính diện, thứ tự lớp, vùng
vẽ tối đa cho Nón, Cánh, Áo).
