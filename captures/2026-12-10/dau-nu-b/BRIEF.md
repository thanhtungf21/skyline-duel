# Brief: tạo đầu nữ model B (mặt nữ và tóc mặc định nữ) · MB-6

Người dùng chốt [phương án A cho MB-6](../../../docs/plan/sd-11-model-b-migration.md#mb-6--phương-án-a-dùng-chung-thân-b-khác-đầu-và-đồ-rời) ngày 2026-12-10: nam và nữ **dùng chung thân B**, chỉ khác đầu, mặt và đồ rời. Vì thân giống nhau, nhân vật nữ phải đọc được là nữ **chỉ qua đầu** ở cỡ chơi (~95 px cao ở 960×540). Brief này làm đầu nữ đó.

Đầu nữ hiện tại (2026-12-04, `BRIEF-DAU-NU.md`) là đầu B nam + tóc bob, không có mặt riêng. Bảng ingame cũ (`captures/2026-12-04/trang-phuc-mac-dinh/out/dau-nu/bang-duyet-ingame.png`) cho thấy nữ nhận ra được nhờ tóc. Nhưng khi đội mũ trùm (Phi công), tóc bị che nhiều, mặt nam và nữ giống nhau. Đợt này thử thêm nét mặt nữ để người dùng chọn.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/` hay code. Mọi kết quả ghi vào `captures/2026-12-10/dau-nu-b/out/`. Không commit. Ghi prompt thật vào `out/PROMPTS.md`.

**Làm qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.

1. Cổng A · Concept: đủ các tờ ở mục 3. Sửa theo góp ý cho tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A đã duyệt.

Thứ tự món: (1) mặt nữ, (2) tóc mặc định nữ. Tóc bắt đầu cổng A khi mặt đã qua cổng A, vì tóc vẽ trên mặt đã chọn.

## 1. Đọc trước

- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/skills/skyline-equipment-art/SKILL.md` và `prompts/accessory.md` (mục **Cổng A phải trình**)
- `docs/skills/skyline-equipment-art/prompts/style-lock.md` (phong cách B)
- `docs/design/body-size-chuan.md`: mục **Hợp đồng tọa độ sprite tóc model B** (khung, gốc, vùng cắt) và **Ô và vùng**
- `docs/plan/sd-11-model-b-migration.md`: MB-6 và mục **Cơ chế avatar của DDTank 4.1**
- Mẫu đã duyệt để so: đầu B nam `art/equipment/body/chuan/fit/head_side.png`, `fit/head_front.png`; biểu cảm `captures/2026-12-04/phong-cach-b-demo/san-xuat/B3a-mat-nham.png`, `B3b-mat-khoc.png`, `B3c-mat-buon.png`; tóc bob đã tích hợp `art/equipment/body/chuan/hair_bob_*.png`
- Tham chiếu cơ chế (chỉ học cách phân biệt giới, **không chép hình**): `tham-chieu/sd-11/04-ddtank41-nhan-vat-nam-sprite.png`, `05-ddtank41-nhan-vat-nu-sprite.png`. Nguồn `DDTank41` `7fcb552`, `Source Flash/FlashSV1/ui/vietnam/img/trainer/character/`. Ở đó nữ khác nam ở tóc dài có búi hai bên, mắt khác màu; thân và khung giống nhau.
- Tham chiếu tỉ lệ nam và nữ (đã đo 2026-12-10, **chỉ học tỉ lệ, không chép hình**): `docs/design/nam-nu-ti-le-tham-chieu.md`; ảnh `tham-chieu/sd-11/07-gunny-java-hero-nam-tao-nhan-vat.png`, `08-gunny-java-hero-nu-tao-nhan-vat.png`, lưới đo `10-gunny-java-hero-nam-nu-luoi-do-8x.png`. Nguồn `gunny-online-main` `65a65c7`, `client/assets1/creation-hf47-hero{0,1}.png`.

## 2. Món

| Mục | Mặt nữ | Tóc mặc định nữ |
| --- | --- | --- |
| Tên, mã | Mặt nữ B (`face_female`) | Tóc mặc định nữ (`hair_female_default`; nếu chọn giữ bob thì là `hair_bob`) |
| Ô và khung | Đầu nhìn ngang `head_side` 1479×1464 và nhìn thẳng `head_front` 1705×1625 | Như mặt |
| Mốc phải giữ | Cổ dưới hàm `(700, 1060)`, đỉnh sọ `y=366` (ngang); tâm đường mắt `(852, 895)`, vùng mặt `(406, 406, 893, 813)` (thẳng). Đường viền sọ, tai, cằm **không đổi** để mọi mũ và kính đã có vẫn khớp | Chân tóc, đỉnh, gáy vẽ thẳng trên ma-nơ-canh. Tai có thể lộ hoặc che, tùy phương án |
| Phương án cần trình | **F0** giữ mặt B hiện tại (đối chứng). **F1** thêm lông mi trên (2–3 sợi ngắn ở đuôi mắt), lông mày mảnh và cong hơn, má hồng như cũ. **F2** như F1 và đổi màu mắt (một màu, ví dụ xanh lục ngọc hoặc nâu hạt dẻ sáng) | **T0** tóc bob hiện có. **T1** bob dài chạm vai với hai búi nhỏ thấp sau tai (học ý "búi hai bên" của DDTank, tự vẽ dáng riêng). **T2** đuôi ngựa cao, buộc dây (khác Tóc Buộc nam đang ẩn) |
| Biểu cảm | Mỗi phương án mặt có bốn trạng thái: thường, nhắm (`blink`), khóc (`cry`), buồn (`sad`), ở góc ngang. Góc thẳng chỉ cần mặt thường | Không áp dụng |
| Dưới mũ | Không áp dụng | Mỗi kiểu tóc có bản dưới mũ Phi công (`hat_aviator`) và mũ NY (`hat_cloud_cap`). Phần đuôi tóc, búi lộ dưới vành phải rõ |
| Sửa món cũ? | F0 là mặt cũ, đặt cạnh F1, F2 | T0 là tóc cũ, đặt cạnh T1, T2 |

### Số đo tham chiếu đã chốt (đo theo H, sai số khoảng ±3%)

Nguồn: ảnh màn chọn nhân vật nam và nữ của Gunny Java (chi tiết và giới hạn ở `docs/design/nam-nu-ti-le-tham-chieu.md`). Game không đọc pixel ảnh tham chiếu, nên các số này chỉ định hướng, không phải thước đo nghiệm thu. Thước nghiệm thu vẫn là ma-nơ-canh và `fit_check`.

| Số đo | Nam | Nữ | Áp vào brief |
| --- | --- | --- | --- |
| H (đỉnh sọ tới cằm) | 65 px | 62 px (0,95, trong sai số) | **Giữ cùng H, cùng khung** với đầu nam. Không thu đầu nữ |
| Tâm mắt từ đỉnh sọ | 0,66H | 0,68H | **Mắt cùng độ cao** với ma-nơ-canh. Nét nữ đến từ mắt to hơn một chút, mi, má, không dời mắt |
| Rộng mặt tai tới tai | 0,75H | 0,85H (+13%) | Là tín hiệu duy nhất vượt sai số, nhưng viền đầu, tai, cằm **không được đổi** (để mũ, kính có sẵn khớp). Thể hiện "mặt tròn hơn" bằng má hồng, bóng má và nét hàm mềm **bên trong viền cũ**, không nới viền |
| Rộng cả đầu kể tóc | khoảng 1,0H | 1,34H (hai búi) | Búi hoặc bím nữ có thể rộng hơn đầu. Kiểm trong vùng cắt chung (nhìn thẳng chỉ rộng 924 px so với H 813 px). Nếu búi vượt vùng cắt, **báo ở cổng A, không tự nới vùng cắt** vì sẽ đổi `layers.json` |

Điều chưa đo được: thân nữ có nhỏ hơn thân nam không (tư thế ảnh khác nhau). Không ảnh hưởng brief này vì dùng chung thân.

Chồng ảnh tham chiếu lên ma-nơ-canh (nếu muốn so) phải thu cho H bằng nhau, không so theo pixel. Tham chiếu là góc ba phần tư, nên chỉ so bằng mắt.

## 3. Cổng A · Concept (`out/<món>/concept/`)

Một lần trình có đủ các tờ dưới. Mốc, nhãn, thước vẽ đè bằng script (PIL), không để AI vẽ chữ số.

### Món 1 · Mặt nữ (`out/mat-nu/concept/`)

| Tờ | Nội dung |
| --- | --- |
| `mat-nu-dau-ngang.png` | F0, F1, F2 trên `head_side` cùng khung gốc, đầu trọc. Đánh dấu mắt `(922, 790)`, tai `(605, 862)`, cổ `(700, 1060)` |
| `mat-nu-dau-thang.png` | F0, F1, F2 trên `head_front`. Đánh dấu tâm đường mắt `(852, 895)` và vùng mặt |
| `mat-nu-bieu-cam.png` | F1 và F2, mỗi bản bốn trạng thái ở góc ngang |
| `mat-nu-phoi.png` | F0, F1, F2 dưới mũ Phi công và Kính Tròn, tóc bob. Đây là ca khó nhất vì mũ che gần hết tóc |
| `mat-nu-nho.png` | Toàn thân: nam B và nữ B (F0, F1, F2) cùng mặc bộ Phi công B, đứng chính diện, nằm ngang và cầm Pháo. Thu về đúng cỡ trận ở 960×540 và 640×360. Mục đích: nhìn thu nhỏ có phân biệt được nam và nữ không |

### Món 2 · Tóc mặc định nữ (`out/toc-nu/concept/`)

Làm sau khi mặt nữ qua cổng A, trên mặt đã chọn.

| Tờ | Nội dung |
| --- | --- |
| `toc-nu-dau-ngang.png`, `toc-nu-dau-thang.png` | T0, T1, T2 trên hai ma-nơ-canh. Đánh dấu chân tóc, đỉnh, gáy và `pivot` của búi hoặc đuôi (điểm buộc) |
| `toc-nu-phoi.png` | Mỗi kiểu dưới mũ Phi công và mũ NY, và với Kính Tròn. Thấy rõ phần trước và sau mặt |
| `toc-nu-nho.png` | Toàn thân nữ mặc bộ Phi công B ở 960×540 và 640×360, cạnh nam B. Búi hoặc đuôi có lắc khi bò và bị trúng (thể hiện bằng 2 khung đặt cạnh) |

Yêu cầu chung:

- Vẽ thẳng lên ma-nơ-canh, giữ nguyên khung và gốc. Ảnh lệch khung thì căn bằng `tools/align_to_mannequin.py`, dùng mốc **không bị sửa** (viền sọ, tai, cằm).
- Mặt nữ khác nam ở nét mặt (mắt, mi, mày, má), **không đổi tỉ lệ đầu** theo bảng "Số đo tham chiếu đã chốt".
- Mặt nữ chỉ sửa trong vùng mặt; viền đầu, tai, cằm phải trùng ma-nơ-canh ở mức pixel để mũ và kính có sẵn khớp mà không cần căn lại.
- Thân dùng đúng thân B hiện có (`art/equipment/body/chuan/body_*.png`). **Không vẽ thân nữ riêng.**
- Nền là sân Bến Mây. Không thêm nhân vật, cảnh hay vật trang trí ngoài brief.
- Bản chưa đạt để vào `out/nhap/` kèm lý do.

Trình xong thì **dừng**. Liệt kê điểm người dùng cần chọn:

1. Mặt: F0, F1 hay F2.
2. Nếu F2: màu mắt.
3. (Món 2) Tóc mặc định: T0, T1 hay T2.

## 4. Cổng B · Bản nháp ingame (`out/<món>/ingame/`)

Chỉ làm khi cổng A của món đó đã duyệt. Vẫn không ghi vào `art/`, `equipment/`.

- Sprite RGBA cắt theo **vùng cắt chung** của đầu (ngang gốc `(217, 242)` 1138×1068, thẳng gốc `(395, 301)` 924×930), thu đúng một nửa. Không tự canh lại theo biên tóc.
- Mặt: `face_female_side.png`, `face_female_side_{blink,cry,sad}.png`, `face_female_front.png`. Tóc: bản thường và bản dưới mũ, hai hướng.
- `tools/fit_check.py` cho tóc (`hair_side`, `hair_front`), kết quả đưa vào thư mục.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`) bằng cảnh preview tạm: Túi, Sảnh, trận; đủ bốn biểu cảm; có và không mũ.
- `GHI-CHU-INGAME.md`: mốc đo được, chỗ lệch so với concept, việc cần làm khi tích hợp (`StyleB.applies()` nhận `frame == "female"`, bảng mặt theo `frame`).

Trình xong thì **dừng** chờ duyệt. Sau đó Claude tích hợp theo `docs/workflow/asset-requests.md` bước 5.

## 5. Ràng buộc

- Không chép hình, kiểu tóc hay màu của DDTank, Gunny hoặc game khác. Chỉ học cơ chế phân biệt giới.
- Không đổi đường viền đầu, tai, cằm của ma-nơ-canh B.
- Không vẽ thân nữ riêng (phương án A).
- Không commit. Không chạy `codex exec`; người dùng tự gửi brief.
