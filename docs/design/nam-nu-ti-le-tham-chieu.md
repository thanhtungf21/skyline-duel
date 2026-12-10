# Tỉ lệ nam và nữ từ ảnh tham chiếu (MB-6)

Đo 2026-12-10 để viết brief đầu nữ B ([MB-6](../plan/sd-11-model-b-migration.md)). Chỉ đo **tỉ lệ theo H** (chiều cao đầu, đỉnh sọ tới cằm), không đo pixel tuyệt đối. Game đặt món trên ma-nơ-canh có khung cố định ([body size chuẩn](body-size-chuan.md)), không đọc pixel ảnh tham chiếu, nên sai số đo không đi vào game; nó chỉ ảnh hưởng brief. Ảnh bản quyền bên thứ ba, chỉ để đối chiếu, không chép vào `art/`.

## Nguồn

| Ảnh | Nguồn | Dùng để đo |
| --- | --- | --- |
| [`07`](../../tham-chieu/sd-11/07-gunny-java-hero-nam-tao-nhan-vat.png), [`08`](../../tham-chieu/sd-11/08-gunny-java-hero-nu-tao-nhan-vat.png) (75×109, 83×109) | `gunny-online-main` `65a65c7`, `client/assets1/creation-hf47-hero0.png`, `hero1.png` (ảnh màn chọn nhân vật) | Có. Đầu cao khoảng 62–65 px, sai số ±1 px là 1,5–2% H |
| [`09`](../../tham-chieu/sd-11/09-gunny-java-stand-24-bo-phong-4x.png) | cùng repo, `stand0_*`, `stand1_*` (40×50), phóng 4 lần | Không. Đầu chỉ khoảng 15 px, ±1 px là 7% H. Chỉ xem dáng và silhouette |
| [`04`–`06`](../../tham-chieu/README.md) | DDTank41 `7fcb552`, `trainer/character/{male,female}.png` | Không đo số. Sheet 33 khung không chia đều theo bề rộng, phép đo tự động trộn khung. Chỉ xem bằng mắt |
| [`10`](../../tham-chieu/sd-11/10-gunny-java-hero-nam-nu-luoi-do-8x.png) | Ảnh 07, 08 phóng 8 lần kèm lưới 10 px | Căn cứ các số bên dưới |

## Số đo (Gunny Java, đọc trên lưới ảnh 10; sai số ±2 px, khoảng ±3% H)

| Số đo | Nam (07) | Nữ (08) | Nữ / nam |
| --- | --- | --- | --- |
| H: đỉnh sọ (bỏ gai tóc, búi tóc) tới cằm | 65 px (y 4→69) | 62 px (y 2→64) | 0,95 (trong sai số) |
| Tâm mắt tính từ đỉnh sọ | 0,66H | 0,68H | 1,0 |
| Rộng mặt, tai tới tai | 49 px = 0,75H | 53 px = 0,85H | 1,13 |
| Rộng cả đầu kể tóc | khoảng 1,0H | 1,34H (hai búi tóc) | do kiểu tóc |
| Cằm tới đế giày | 35 px = 0,54H | **không dùng**: nữ co chân nâng gối | không so được |

So với ma-nơ-canh B ([số đo chuẩn](body-size-chuan.md#số-đo-chuẩn)): mắt nhìn ngang 0,58H, chân mày 0,40H, cằm tới đế 0,69H. Gunny Java chibi cực đoan hơn (thân 0,54H), mắt đặt thấp hơn. Không lấy con số tuyệt đối từ đây.

## Kết luận cho MB-6

1. **Đầu nữ dùng cùng H và cùng khung** với đầu nam. Chênh 0,95 nằm trong sai số, không đủ để thu đầu nữ.
2. **Mắt đặt cùng độ cao** với đầu nam (khoảng 0,66–0,68H trong ảnh tham chiếu). Trên ma-nơ-canh B giữ vị trí mắt của ma-nơ-canh đã chốt, nét nữ đọc qua mắt to hơn, mi, má, không dời mắt.
3. **Mặt nữ rộng và tròn hơn khoảng 10%** (đây là tín hiệu duy nhất vượt sai số). Cần xác nhận lại trên ma-nơ-canh nhìn chính diện trước khi chốt, vì ảnh tham chiếu là góc ba phần tư.
4. **Dáng nữ đọc qua tóc**: búi hoặc bím rộng hơn đầu (1,34H), nên khung đầu chung phải đủ lề cho tóc nữ (khung hiện có lề khoảng 0,5H mỗi phía).
5. **Thân nữ nhỏ hơn thân nam** chưa đo được (tư thế khác nhau). Giữ phương án A: dùng chung thân B; nếu cổng A khó nhận ra nữ ở 640×360 thì thử thu 0,95 theo chân như kế hoạch đã ghi.

## Cách kiểm lại

Thu ảnh tham chiếu sao cho H bằng H ma-nơ-canh đầu B (732 px nhìn ngang) rồi chồng mờ lên `fit/head_side.png`, `fit/head_front.png` để so bằng mắt. Chưa làm bước này vì tham chiếu ba phần tư, không cùng góc với hai ma-nơ-canh.
