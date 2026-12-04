# SD-07 · SD-11 — Băng, Bay, Lựu Đạn: bản nháp để rà

Người dùng đã duyệt preview ingame ngày 2026-12-04. Chưa tích hợp vào game; các cảnh trong captures là kịch bản thử riêng. Claude rà luật và các ca còn thiếu trước khi sửa `art/`, `equipment/`, `battle/`.

## Nguồn đối chiếu Bay

DDTank41 commit `7fcb55290e4c7aabd6887d3c1ccd2621b5080924`: `Game.Logic/BallMgr.cs`, `GetBallType(3)` trả `BombType.FLY`; `Game.Logic/Phy/Object/SimpleBomb.cs`, nhánh `BombType.FLY` đặt chủ sở hữu đến vị trí chạm rồi thêm sự kiện `TRANSLATE`, `START_MOVE`; `Source Flash/src/game/objects/BombAction.as`, `ActionType.TRANSLATE` gọi `owner.transmit`; `Source Flash/src/game/objects/GameLiving.as`, `__transmit` cập nhật vị trí. Đây là đối chiếu cơ chế, không chứng minh sprite Bay của Gunny là máy bay giấy. Thiết kế máy bay giấy là Skyline, phù hợp icon Bay của dự án. Không vẽ người cưỡi theo viên đạn: người bắn xuất hiện tại vị trí hợp lệ sau khi đạn chạm.

Skyline `battle/match_rules.gd`, `_teleport_to`: dò mặt đỡ và tránh chồng người/địa hình, không tìm được thì giữ nguyên. Hiệu ứng điểm đáp phải dùng tọa độ `event.to`, không giả định đúng tâm va chạm; điểm cũ `event.from`. Không đổi luật.

## Băng

Đầu đạn tảng băng đã được duyệt. `bang-bay-chat-lieu-arena.gd` là bản thử `_draw_ice`: hình khối bao toàn thân, số lượt lấy `match_state.frozen`. Ảnh thật: `bang-chat-lieu-sau-cham-960.png`, `bang-chat-lieu-sau-cham-640.png`; trong ảnh số 1 vì một lượt đóng băng đã bị trừ, không phải áp đặt thời lượng 1. Luật `FREEZE_TURNS=2`, `_apply_blast` tạo sự kiện `freeze`, khi có sát thương chạm thì `thaw`; khi hết lượt cũng thoát. Đồ họa nứt/vỡ chỉ kích hoạt từ sự kiện thaw, không tự rã theo đồng hồ hình. `bang-khoi-concept.png` là ý tưởng vỡ băng, chưa dựng hoạt ảnh.

## Lựu Đạn

`luu-dan-arena.gd` là bản thử sprite đạn xoay, ngừng xoay khi giảm chuyển động; vệt cam chỉ trang trí. `kiem-luu-dan.gd` chạy trận thật, bốn ca thường/Pow × chuyển động bình thường/giảm, mỗi ca một viên và có va chạm. Ảnh `luu-dan-thu-grenade-thuong-bay-960.png`, `luu-dan-thu-grenade-thuong-pow-cham-960.png` và bản 640. Tại điểm chạm hiện vẫn dùng hiệu ứng nổ hiện hành của game; `luu-dan-no-concept.png` chỉ là concept chớp/bụi/hố, chưa có hoạt ảnh nổ mới. Tính bán kính và hố từ `blast` thực tế, không lấy theo hình concept.

## Bay

`bay-may-bay-concept.png`: đạn máy bay giấy, đích, người bắn xuất hiện tại đích. Đây là đề xuất mới chờ duyệt. Đồ họa vòng đích chỉ hiện nếu có dịch chuyển hợp lệ; nếu `from == to`, tránh báo thành công. Chế độ giảm chuyển động dùng máy bay tĩnh và vòng đích tĩnh. Đã dựng thử máy bay giấy trong scene thật: `bay-may-bay-dang-bay-960.png` và bản 640; vòng đáp và hoạt ảnh chuyển chỗ trong concept chưa được dựng mới.

## Phần còn phải hoàn thiện

- Duyệt concept Bay và hình đóng băng/bụi nổ Lựu Đạn. Sau duyệt dựng preview động và kiểm thật tại 960×540, 640×360, cả hai hướng, Băng trúng/trượt/rã và Bay đáp thành công/thất bại.
- Các kịch bản thử đang nạp subclass từ `/tmp`, cần sửa đường dẫn hoặc dựng công cụ ổn định khi chuyển giao; không dùng nguyên trạng như code production. Chưa so sánh pixel/hit state trước–sau và chưa kiểm mọi tổ hợp đạo cụ.
- Riêng Pháo Pow 3 viên là đề xuất, mã hiện 1 viên; không thay luật khi chỉ tích hợp hiệu ứng.


## Kiểm tiếp sau khi duyệt concept

- `bang-bay-chat-lieu-arena.gd` bổ sung khung rã băng từ `thaw` và vòng đáp từ `teleport` thành công. `kiem-bang-bay-hoan-thien.gd` kiểm cả thường/giảm: Băng từ trạng thái 1 về 0 sau phát trúng, nhận `thaw:1`; Bay thành công nhận `teleport:ok`; khi thay địa hình thử bằng mảng rỗng nhận `teleport:invalid`, không tạo vòng đáp. Ảnh `hoan-thien-bang-vo-thuong-960.png`, `hoan-thien-bay-dap-thuong-960.png` và bản 640; đây là khung tĩnh, hiệu ứng rất nhỏ khi xem toàn màn hình. Ca vỡ băng gọi trực tiếp `_apply_blast` để kích sự kiện, chưa kiểm qua một phát bắn thứ hai.
- `luu-dan-arena.gd` bổ sung chớp, vòng cam và mảnh bụi thử chồng lên nổ cũ; `kiem-luu-dan.gd` kiểm bốn ca thường/Pow × thường/giảm, mỗi ca có một viên và va chạm. Do chụp lúc `blasts` vừa xuất hiện và hình nhỏ, ảnh chưa chứng minh rõ toàn bộ diễn tiến nổ.
- Cả hai vẫn là preview thay script scene trong captures, không phải code production. Cần kiểm hoạt ảnh, các góc và hai hướng, vỡ khi hết lượt, đạn đặc biệt, dấu đáp cùng thời điểm nhân vật đến và so sánh trạng thái trước/sau. Chưa chuyển asset/logic vào game.
