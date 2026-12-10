# Brief: MB-18 · P2 · Cổng B · Vòng sửa 2 (ba vũ khí đang hiển thị và hai Boomerang)

Vòng 1: `out/b/` (`GHI-CHU-INGAME.md`, phần "Kết quả chụp Godot" ở cuối). Quyết định và phạm vi: kế hoạch model B,
mục "Cổng B vòng 1 và phạm vi (2026-12-10)" của MB-18.

**Phạm vi gồm Pháo, Lựu Đạn, Sấm Sét** (`Catalog.DEMO_WEAPONS`) **và Boomerang Thường, Boomerang Pow v1** (mở lại 2026-12-10, người dùng
chọn áp MB-18 cho Boomerang) trên ma-nơ-canh, Phi công, Nhẫn Giả Gió.
Không sửa dữ liệu hay hình của 11 món ẩn còn lại. Giữ nguyên bản vòng 1 của các món đó.
Boomerang chưa vào `catalog.json` nên chỉ dựng nháp ingame bằng sprite và kịch bản chụp, không cần `Catalog`.

Ghi kết quả vào `captures/2026-12-10/mb18-tay-ngan/out/b2/`. Được sửa `tools/captures/sd11_mb18_p2_ingame.gd` và tạo bản
sao script trong `out/b2/`. Không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`. Không commit, không đổi nhánh, không stash.

**Sandbox chặn màn hình ảo: không chạy Godot hay xvfb-run.** Dựng sprite, sửa kịch bản chụp và script đo, ghi lệnh chạy vào
`out/b2/GHI-CHU-INGAME.md` rồi dừng. Claude chạy chụp và đo.

## Điểm dừng
1. A: đã duyệt. B vòng 1: đã rà.
2. **B vòng 2** (brief này): trình rồi **dừng**. Không tự ghi duyệt.
3. Tích hợp: sau khi người dùng duyệt B, theo brief riêng.

## Việc phải làm

1. **Điểm phóng Lựu Đạn và Sấm Sét ở mép miệng nòng.** Vòng 1: Lựu Đạn lọt vào trong miệng 3,96 px và đường bay cắt thân
   6 px; Sấm Sét 1,98 px và 2 px; Pháo 0,99 px và 1 px. Dời điểm phóng ra mép ngoài miệng nòng theo trục nòng ở dáng cố định,
   sao cho đường bay 45° (và 15°, 78°) **không cắt alpha vũ khí** sau điểm phóng. Ghi điểm mới từ chân, hướng phải, cạnh điểm cũ.
2. **Vá đường nối vai trên tờ thân cầm** (khung súng và khung ném, ba bộ). Tay vòng 1 ghép từ mảnh bắp tay và cẳng tay cũ nên
   còn đường viền ở vai, không có nếp khuỷu. Vẽ lại vai liền với thân, nếp khuỷu nhẹ và cổ tay. Nét, màu khớp thân theo
   `prompts/style-lock.md`. Giữ tâm nắm, gốc cắt `HOLD_ORIGIN`, cổ, đế. Đo lại `than-cam.json`.
   Khung ném nên khác khung súng rõ hơn (cẳng tay co về ngực). Nếu không làm được trong tâm nắm đã duyệt, ghi lại và giữ như vòng 1.
3. **Dáng nằm giữ vũ khí đeo lưng** như bản hiện tại (người dùng chọn). Đặt Pháo, Lựu Đạn, Sấm Sét trên lưng ở khung nằm
   chống cằm, theo vị trí đeo đang dùng trong game. Không che hai nắm tay dưới cằm, không chồng vùng đầu.
4. **Sửa phép đo "dáng đổi theo góc".** Vòng 1 báo 250 ca lệch 2–8 px dù ảnh không đổi dáng, nghi do khử răng cưa của thước
   sát mặt nạ nhân vật. Tách thước ra khỏi lớp đo nhân vật (chụp lớp riêng hoặc ẩn thước khi chụp mặt nạ). Sau khi sửa,
   ba món phải lệch **0 px** giữa 15°, 45°, 78°.
5. **Kịch bản chụp** chỉ cho ba món: tờ cầm 960/640, hai bộ, hai hướng, ba góc, cột hiện tại cạnh P2; ô ×3 chỗ cầm; tờ nằm
   có vũ khí lưng; tờ miệng nòng với 20 bước bay ở 15°, 45°, 78°; HUD giữ các ca của vòng 1.
6. **Script đo** `out/b2/do-ingame.py`: vùng đầu (960, 640, ×4), dáng cố định, lòng tay chạm vũ khí, miệng nòng và đường bay,
   thước. Thêm kiểm vũ khí lưng không chồng vùng đầu và không che nắm tay ở khung nằm.
7. **Boomerang (Thường 80°, Pow v1 0,632 H, −27°)** trên khung ném: dựng sprite cầm đầu một cánh từ `vu-khi-boomerang/out/a1/nguon/`,
   điểm phóng cố định `(31, −17)` hướng phải, kịch bản chụp và script đo như ba súng (vùng đầu 960/640/×4 hai bộ hai hướng,
   hình không đổi theo góc 15°/45°/78°, đường bay 20 bước không cắt alpha vật ném sau điểm phóng, không chạm sàn).
   Thước ngắm 0 px chồng nhân vật. Ghi đo riêng cho Boomerang trong `GHI-CHU-INGAME.md`.
8. `out/b2/GHI-CHU-INGAME.md`: điểm phóng mới, số đo nháp, lệnh chạy, các điểm người dùng cần xem. Ghi "Chờ người dùng duyệt".

## Tiêu chí nghiệm thu
- Ba món và hai Boomerang: 0 px vùng đầu ở 960, 640 và ×4; hai bộ; hai hướng.
- Ba món và hai Boomerang: 0 px khác biệt nhân vật và vũ khí giữa 15°, 45°, 78°.
- Đường bay không cắt alpha vũ khí sau điểm phóng; không chạm sàn trong 20 bước.
- Không còn đường nối ở vai; tay khớp nét, màu với thân.
- Dáng nằm có vũ khí lưng, nắm tay dưới cằm vẫn thấy rõ.
- Thước: 0 px chồng nhân vật, trạng thái HUD như vòng 1.

## Ràng buộc
- Chữ, số trên ảnh vẽ bằng PIL hoặc Godot. Nếu dùng ImageGen, ghi prompt vào `out/b2/PROMPTS.md`.
- Không tự đổi tiêu chí, không tự ghi duyệt. Không thêm nhánh giảm chuyển động.
- Không chép hình hay giao diện của DDTank hay Gunny.
