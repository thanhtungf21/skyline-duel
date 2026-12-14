# Phân tích báo cáo BA/Dev ngày 11/12/2026

Đối chiếu ngày 14/12/2026 với bản đính kèm `Skyline-Duel_Bao-cao-review-BA-Dev_2026-12-11.md` (bản nháp 1.0). Các mã `REV-*`, lệnh và checklist trong báo cáo là đề xuất của tác giả. Quyết định của dự án tra ở [lộ trình](plan/README.md).

**Kết luận.** Skyline Duel đã có nền tảng local để nghiệm thu vòng đấu 1v1. Ưu tiên là kiểm tra khả năng học bắn và chất lượng một trận hoàn chỉnh, đồng thời thử hợp đồng đồng bộ online. Đã tái hiện và sửa lỗi mất bậc Hợp thành của Sấm Sét khi chuyển dữ liệu từ Ống gió (nhánh `sd-11/fix-hop-thanh-ong-gio`, 2026-12-14).

## Căn cứ kiểm tra

- Khi rà báo cáo, `main` local ở `b05a2e7` (365 commit), ref `origin/main` lưu cục bộ ở `5bafd15` (368 commit). Ba hash trong báo cáo đều có trong lịch sử: `57a35f7` (merge MB-19 Lựu Đạn), `94a44e9` (leo bậc 7 px), `62942b9` (lưu đồ họa sảnh cũ). MB-21 vào qua merge `4ea6ac4`, với commit triển khai `f862281`. Giờ push lên GitHub chưa được xác minh.
- Sáu bộ kiểm thử headless đạt trên bản sao tạm của `5bafd15` bằng Godot 4.7.2: [luật trận](../tests/match_rules_items.gd), [UI](../tests/ui_smoke.gd), [avatar](../tests/avatar_layers.gd), [admin](../tests/admin_tools.gd), [Rương Thần Tài](../tests/fortune_chest.gd) và [trạng thái phòng](../tests/room_state.gd). Khi lưu tài liệu, nhánh công việc tách từ `d1db10b`. Kết quả test vẫn ghi theo bản đã chạy.
- Còn thiếu bằng chứng từ chơi thử người thật, benchmark Web desktop, bản xuất phát hành và vận hành backend. Điểm số /10 và tỷ lệ phân bổ 40/30/20/10 trong bản nháp là nhận định định tính, chưa đủ căn cứ chốt sprint.

## Hiện trạng sau khi đối chiếu

| Chủ đề | Đã xác nhận | Còn cần kiểm chứng |
| --- | --- | --- |
| **SD-05, SD-07, SD-09, SD-12 · Trận local** | Có Delay, Nộ/POW, đạo cụ, phá địa hình và xử lý rơi. Có năm sân. Đoàn Tàu Mây và Đền Đỉnh Gió dùng va chạm `terrain.json` sinh từ alpha PNG, có vùng bất hoại. Bậc leo tối đa 7 px. [Luật trận](../battle/match_rules.gd) · [Dữ liệu sân](../battle/duel_map.gd) | Chơi thử nhịp đáp trả, khả năng đọc HUD và mức khớp hình với va chạm sau khi khoét nhiều hố. |
| **SD-11 · MB-21** | Dáng quỳ Phi công đã tích hợp. Điểm phóng đã được chỉnh và có test chống tự trúng đạn. [Kế hoạch Model B](plan/sd-11-model-b-migration.md) | Mức lún thân quỳ trên bệ phẳng và dáng quỳ cho thân khác còn mở. |
| **SD-10, SD-11, SD-18 · Chế độ và trang bị** | Phòng local có Công bằng và Chỉ số thật, mặc định Chỉ số thật. Có Cường hóa +12, Hợp thành và Rương Thần Tài. Minotaur và Boomerang nhận qua rương. XR-N6 đã chốt luật bản đầu và có khung tab Khảm nạm; luật chưa có code. [Phòng chờ](../ui/hub.gd) · [Tiến độ](STATUS.md) | Chơi thử cân bằng theo chế độ. XR-N6 còn viết luật `Economy` và nối tab Khảm nạm. |
| **SD-06, SD-14, SD-19 · Online và quản trị** | SD-05/SD-06 đã mô tả phiên bản luật, ID lệnh, sự kiện có thứ tự, snapshot nối lại và kết quả do máy chủ quyết định. SD-19 đã chốt NestJS cho backend tài khoản và kinh tế. Admin local dùng cổng `OS.is_debug_build()`. [Hợp đồng trận](plan/sd-05-demo-data.md) · [PvP](plan/sd-06-room-pvp.md) · [Backend](plan/sd-19-online-account.md) · [Admin](../equipment/admin_tools.gd) | Chốt ở D8 xem mô phỏng trận dùng Godot headless hay TypeScript. Kiểm build phát hành, phân quyền và ghi log quản trị khi có backend. |

## SD-11 · Lỗi mất bậc Hợp thành khi chuyển Ống gió (đã sửa 2026-12-14)

Tái hiện trên hồ sơ thử ở `5bafd15`. Đặt Sấm Sét có `composition = {"defence": 4}`, thêm Ống gió cũ có `composition = {"luck": 3}`, đặt `blowpipes_retired = false` và chạy `Profile._upgrade()`.

| Hồ sơ sau khi chuyển | Kết quả |
| --- | --- |
| Mong đợi | Sấm Sét giữ Thủ bậc 4 và nhận May bậc 3. |
| Thực tế | Sấm Sét chỉ còn May bậc 3. |

`_retire_blowpipes()` chỉ đối chiếu các hệ xuất hiện trên Ống gió rồi ghi đè bảng Hợp thành của Sấm Sét. Ca smoke hiện có kiểm phần chuyển sang và kiểm chạy lại với hồ sơ mẫu. Ca đó thiếu trường hợp Sấm Sét đã Hợp thành một hệ khác. Cùng hàm còn xóa sạch bảng Hợp thành của Sấm Sét khi Ống gió chỉ có cường hóa mà không có Hợp thành. [Mã chuyển dữ liệu](../equipment/profile.gd) · [Ca smoke hiện có](../tests/ui_smoke.gd)

**Cách sửa.** Bảng Hợp thành của Sấm Sét làm điểm xuất phát, rồi lấy bậc cao nhất từng hệ giữa nó và các Ống gió. Ba ca hồi quy mới ở [ui_smoke](../tests/ui_smoke.gd) kiểm giữ hệ riêng, chạy lại cho cùng kết quả và Ống gió chỉ có cường hóa. `ui_smoke` đạt. Bậc Hợp thành cộng +10 cố định mỗi bậc (`Stones.COMPOSE_PER_TIER`), không nhân.

Tiêu chí nghiệm thu cho SD-11 khi sửa lỗi:

- Giữ bậc cao nhất của từng hệ Công, Thủ, Nhanh, May trên Sấm Sét và các Ống gió cũ, kể cả hệ chỉ có sẵn trên Sấm Sét.
- Giữ XP Cường hóa cao nhất, bỏ bản ghi Ống gió cũ và đổi bộ đồ đã lưu sang Sấm Sét theo luật hiện hành.
- Chạy lại phép chuyển trên hồ sơ đã chuyển cho cùng kết quả. Ca hồi quy có Sấm Sét đã Hợp thành khác hệ với Ống gió.

## Ưu tiên đề xuất theo mã hiện có

| Thứ tự | Hạng mục | Kết quả cần thấy |
| --- | --- | --- |
| 1 | **SD-04, SD-05 · Chơi thử trên desktop** | Sau một phát trượt, người mới tự biết chỉnh góc, lực hoặc bù gió. Hai người tự chơi hết trận, đọc được Delay và hiểu kết quả phá hố/rơi. Thu thời lượng, nhịp đáp trả, lợi thế đi trước và cách dùng đạo cụ. [Mốc chơi thử](plan/README.md#mốc-chơi-thử) |
| Song song | **SD-05 bước 6, SD-06, SD-19 · Thử hợp đồng online** | Dùng `MatchRules` cho một phát bắn từ lệnh đến kết quả chính thức, rồi nối lại giữa loạt. Kiểm lệnh lặp, trạng thái đạn, HP, hố và thứ tự sự kiện. Dùng kết quả để chốt D8 và chọn ca đối chiếu luật. |
| Trước khi phát hành bản có chuyển hồ sơ | **SD-11 · Bảo toàn Hợp thành** | Ca tái hiện đạt đủ tiêu chí và chạy lại cho cùng kết quả. |
| Sau mốc local | **Bot và nội dung mở rộng** | Xem xét Bot cho chơi solo và kiểm thử. Chưa có bằng chứng để đặt Bot hai mức khó làm điều kiện chặn PvP 1v1. Giữ 2v2, PvE, ranked và tầng tăng lực chiến theo các mốc sau. |

Phạm vi ra mắt theo [lộ trình](plan/README.md#lộ-trình-tới-phát-hành) gồm phòng tập, phòng đấu bằng mã, hai bản đồ, ba vũ khí, hướng dẫn trận đầu và lịch sử đấu cơ bản. Có thể dùng các tiêu chí trong báo cáo để bổ sung vào mã SD/MB/XR tương ứng khi chốt từng việc.
