# Brief: MB-21 · Nhổm người khi ném (dải ném MB-19), mẫu Lu Gạch · Phi công · Cầu Vồng

Người dùng muốn nhân vật **nhổm nửa thân trên lên 45°** khi ném, như DDTank 4.1 / Gunny mobile, rồi nằm lại.
Chân vẫn nằm sát đất. Súng ở dải bắn giữ dáng nằm. **Mọi vũ khí dùng dải ném sẽ đổi theo** (Pháo, Lu Gạch,
Búa Minotaur, Boomerang, sau này Phi Tiêu), nhưng **đợt này chỉ làm mẫu một món: Lu Gạch, trang phục Phi công,
trên map Cầu Vồng**. Mẫu này được duyệt thì chốt luôn **cảnh thử chuẩn** (mục cuối) cho các món sau.

**Bản thô của Claude bị vỡ, không dùng làm chuẩn:**
[`../nhom-nem-mau-tho/ra/nhom-phi-cong.png`](../nhom-nem-mau-tho/ra/nhom-phi-cong.png), GIF cùng tên.
Bản này xoay cứng nửa thân, tay và lu quanh hông. Chỉ dùng để xem biên độ và nhịp. Lỗi cần tránh:

| Lỗi ở bản thô (45–60°) | Yêu cầu ở bản này |
| --- | --- |
| Lu đeo lưng xoay theo lưng, chúi xuống, cắm vào sàn | Vật đeo lưng có mốc và góc riêng cho từng thân, không chạm sàn |
| Đầu trượt lùi về phía chân | Đầu đi **lên**, x của cổ không lùi quá 2 đơn vị so với khi nằm |
| Tay xoay theo thân nên ném ra sau đầu, điểm phóng ở sau mặt | Vẽ tay mới vươn ra trước. Điểm phóng nằm **trước mặt** |
| Mép cắt ở hông lộ, nửa thân có đường gãy | Thân nhổm là một hình liền, vẽ lại, không ghép hai nửa |

## Đọc trước

- [Hợp đồng lớp tay MB-19](../../../docs/design/body-size-chuan.md#hợp-đồng-lớp-tay-mb-19): canvas, tỉ lệ, mốc vai, thứ tự lớp, cách kiểm.
- [Kế hoạch MB-19](../../../docs/plan/sd-11-model-b-migration.md#mb-19--lớp-tay-đè-theo-cơ-chế-ném-và-bắn) và mục MB-21 cùng tệp.
- [Mẫu brief lớp tay](../../../docs/skills/skyline-equipment-art/prompts/hand-layer-brief.md): quy tắc chung.
- `docs/skills/skyline-equipment-art/prompts/style-lock.md`.
- Brief đã làm đạt ở MB-19: [`../mb19-tay-de/BRIEF-V2.md`](../mb19-tay-de/BRIEF-V2.md). Theo cách vẽ, kiểm, đặt tên của bản này.

Chỉ đọc, không sửa: `art/equipment/body/chuan/fit/hand/` (`hand.json`, `mannequin.png`, `mau/`, `guides/`),
`art/equipment/body/chuan/hand/` (khung tay đang dùng, `pilot/torso.png`, `hand_layer.json`).
Cần thêm số đo thì ghi vào tệp đề xuất trong `out/` (mục 4), không sửa tệp gốc.

## Phạm vi

| Mục | Giá trị |
| --- | --- |
| Trang phục | Phi công, thân số 0. Thân nằm không tay đang dùng: `art/equipment/body/chuan/hand/pilot/torso.png`, rect trong `hand_layer.json` `torso_rect`. Bảng màu vải và da lấy từ thân và đầu B hiện có |
| Đầu | Đầu B nam `head_side.png`, tóc và mũ mặc định của bộ Phi công. **Không vẽ lại đầu.** Đầu chỉ dời và nghiêng (≤ 6°) |
| Vũ khí mẫu | Lu Gạch `weapon_brick`: cầm một viên `art/equipment/arsenal/brick/gach.png`, lu đeo lưng (`brick.png`), Pow cầm cả lu `lu_pow.png`. `hold.hand` trong `equipment/catalog.json` |
| Map | Cầu Vồng (`DuelMap.Id.RAINBOW`), chỗ đứng mặc định hai ghế (`DuelMap.spawn`) |
| Góc nhổm | **45°** ở đỉnh, đo theo đường hông → gốc cổ. Khung chuyển tiếp khoảng 20–25° |
| Kết quả | `captures/2026-12-11/mb21-nhom-nem/out/` (gọi tắt `out/`) |

- **Không được:** sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`; commit, đổi nhánh hoặc stash.
- **Không chạy Godot hay xvfb.** Ghi lệnh vào `out/b/GHI-CHU-INGAME.md`.
- Được tạo `tools/captures/sd11_mb21_nhom_nem.gd`.

## Nhịp (giữ thời lượng MB-19, chỉ đổi thân)

| Pha MB-19 | Khung tay | Thân |
| --- | --- | --- |
| Nằm | `chong_cam` | nằm (hiện tại) |
| Rút | `nem_rut` | nằm |
| Ngắm | `nem_ngam` → khung mới `nem_ngam_nua` | **nửa** (20–25°) |
| Lấy đà 1, 2 (giữ tới khi thả) | khung mới `nem_lay_da_1_nhom`, `nem_lay_da_2_nhom` | **nhổm 45°** |
| Nhả, theo đà | khung mới `nem_nha_nhom`, `nem_theo_da_nhom` | nhổm 45° |
| Thu 1 | `nem_ngam_nua` (dùng lại) | nửa |
| Thu 2, nằm | `nem_rut`, `chong_cam` | nằm |

Thời lượng từng khung theo `hand.json` (`strips.nem.seconds`). Không thêm thời gian, không đổi lúc đạn ra.
Ghi bảng khung → thân → ms vào `out/a/nhip.json`.

## Hai cổng và điểm dừng

Người dùng chỉ duyệt bản cuối.

1. **Cổng A, concept** (`out/a/`): làm xong, tự kiểm theo tiêu chí A. Đạt thì sang cổng B, không chờ duyệt.
   Chưa đạt thì sửa trong cổng A.
2. **Cổng B, nháp ingame** (`out/b/`): sprite, kịch bản chụp, script đo, rồi **dừng**. Claude chụp, đo và
   trình người dùng. Không tự ghi duyệt.
3. **Tích hợp:** brief riêng, sau khi người dùng duyệt.

## Cổng A

1. **Ma-nơ-canh nhổm** (`out/a/man/`): dựng từ `mannequin.png` và thân nằm. Được dùng Pillow để xoay làm
   **ảnh dẫn** (chỉ làm hướng dẫn, không phải ảnh cuối). Mỗi thân (`nua`, `nhom`) có ảnh dẫn và ảnh vùng:
   - Đường hông cố định. Claude đo tạm hông ở (−8,75; 0) đơn vị. Đo lại trên thân thật rồi ghi số.
   - Vai gần và vai xa mới, gốc cổ mới, mốc lưng (vật đeo) mới.
   - Vùng đầu ở vị trí mới để kiểm chồng.
   Canvas dùng **cùng tỉ lệ hợp đồng** (43,484 px mỗi đơn vị, chân ở gốc). Nới khung đủ chứa thân nhổm
   và chân (x khoảng −24 đến +28, y khoảng −34 đến +3). Ghi kích thước và gốc vào tệp đề xuất (mục 4).
2. **Hai thân không tay** (`out/a/than/pilot-nua.png`, `pilot-nhom.png`):
   - **Vẽ lại như minh họa** theo khóa phong cách: viền nâu đậm, vải ba sắc. Không ghép hai nửa ảnh cũ.
   - **Phần chân phía sau hông giữ đúng như thân nằm.** So với `torso.png` ở cùng tỉ lệ: lệch ≤ 2% số
     điểm ảnh chân, mũi chân và đầu gối chạm sàn.
   - Bụng và ngực nhấc khỏi sàn. Có thể có một tay chống không cầm vật, nếu vẽ thì đặt vào lớp `xa`.
   - Giữ ba sắc vải và nút áo như thân nằm, để tô theo bảng màu được. Kèm mặt nạ vải `-vai.png`.
3. **Khung tay mới** (`out/a/khung/`): `nem_ngam_nua`, `nem_lay_da_1_nhom`, `nem_lay_da_2_nhom`,
   `nem_nha_nhom`, `nem_theo_da_nhom`.
   - Mỗi khung có lớp `gan`, `xa` và `ngon`. Riêng `nem_nha_nhom` và `nem_theo_da_nhom` không có `ngon`.
     Tổng 13 lớp, kèm mặt nạ vải.
   - Vẽ chồng lên ma-nơ-canh nhổm, theo các quy tắc của MB-19: tay áo từ vai, tay xa dưới thân,
     `ngon` không vạch ngón, độ dài tay 0,35–0,40 H.
   - Ở `nem_nha_nhom`, nắm tay **ở trước mặt**.
   - Vật cầm ở hai khung lấy đà **không che mắt**.
4. **Tệp số đo đề xuất** (`out/a/de-xuat-fit.json`, cùng cấu trúc `hand.json`):
   - canvas nhổm, hông;
   - vai, gốc cổ, mốc lưng và góc vật đeo của hai thân;
   - tâm nắm, khuỷu của 5 khung mới;
   - **mốc ném nhổm** (điểm đạn sinh ra), và `kinds` cho `fit_check`.
   
   Mốc ném nhổm phải nằm trước mặt: x ≥ 18, y từ −22 đến −12 đơn vị. Đề xuất một điểm chung cho mọi
   vũ khí ném, như MB-19 dùng (21,4; −8,6).
5. **Tự kiểm bằng `fit_check`** cho 13 lớp tay và 2 thân, dùng tệp đề xuất. Lưu ảnh `--preview` vào
   `out/a/kiem/`:

   ```sh
   python3 tools/fit_check.py out/a/khung/<khung>-<lớp>.png --fit out/a/de-xuat-fit.json \
     --kind hand_<khung>_<lớp> --preview out/a/kiem/<khung>-<lớp>.png
   ```

6. **Tờ ghép** (`out/a/01-ghep.png`):
   - Phi công đủ lớp (tay xa, thân, Lu Gạch, tay gần, ngón, đầu, lu lưng) ở 3 thân: nằm, nửa, nhổm.
   - Hai hướng, cỡ ×4 và cỡ 960.
   - Đánh dấu mốc ném cũ (21,4; −8,6) và mốc ném nhổm.
7. **Tờ nhịp và GIF** (`out/a/02-nhip-lu-gach.png`, `.gif`):
   - Đủ khung từ nằm → rút → ngắm → lấy đà → nhả → theo đà → thu → nằm, có hàng Thường và hàng Pow
     (cầm cả lu).
   - Vệt vung ở khung nhả đặt theo mốc ném nhổm.
   - GIF 50 khung/giây, tốc độ thật.
8. **`out/a/KIEM-A.md`:** chép nguyên bảng `fit_check`, rồi ghi kết quả từng tiêu chí A dưới đây.

**Tiêu chí A**

- 15 ảnh (13 lớp tay và 2 thân) không có `FAIL` hay `WARN`; `nắm` phủ ≥ 98%; lớp gần có `tay áo` phủ ≥ 98%.
- Góc hông → gốc cổ: thân nhổm 45° ± 3°, thân nửa 20–25°.
- Chân sau hông lệch ≤ 2% so với thân nằm. Mũi chân, gối chạm sàn (y từ −0,5 đến +0,5).
- Lu đeo lưng và mọi điểm ảnh của thân có y ≤ +0,5, nghĩa là không cắm sàn, ở cả 3 thân.
- Gốc cổ: lên 4–8 đơn vị so với khi nằm; x không lùi quá 2.
- Mốc ném nhổm: x ≥ 18, y từ −22 đến −12. Nắm tay ở `nem_nha_nhom` cách mốc ném ≤ 2 đơn vị.
- Không có đường nối ở hông và vai. Tay áo khớp nét và màu với thân.
- Nắm rộng ≥ 6 px ở 640×360. Lòng tay chạm viên gạch và lu Pow, hai hướng.

## Cổng B

9. **Sprite** (`out/b/sprite/`):
   - 2 thân và 13 lớp tay thu về tỉ lệ game (21,742 px mỗi đơn vị), kèm mặt nạ vải.
   - `out/b/nhom.json` ghi rect, mốc, bảng màu, nhịp và mốc ném nhổm.
10. **Kịch bản** `tools/captures/sd11_mb21_nhom_nem.gd` (để bản sao trong `out/b/`):
    - **Dùng đường vẽ thật nhiều nhất có thể:** `StyleB.draw_head`, `HandLayer.draw_arm`/`draw_held`/`draw_effect`
      với ảnh trong `out/b/sprite/`, và `_draw_carried` của `BattleAvatar` cho lu lưng. Các khung nằm cũ
      vẽ bằng `BattleAvatar` thật.
    - **Map Cầu Vồng thật**, `MatchRules` thật. Mốc ném nhổm truyền qua `launch_point` trong loadout.
      Không sửa `battle/`. Kiểm điểm đạn sinh ra bằng `state.flights[0].position`.
    - Cảnh và ảnh ra theo **Cảnh thử chuẩn** dưới đây.
11. **Script đo** `out/b/do-ingame.py`: đo đủ các mục của Cảnh thử chuẩn và ghi `out/b/do.json`.
12. **`out/b/GHI-CHU-INGAME.md`** ghi:
    - mốc ném nhổm và mức lệch quỹ đạo so với (21,4; −8,6) ở cùng góc và lực;
    - bảng nhịp;
    - lệnh chạy cho Claude;
    - các điểm người dùng cần xem;
    - danh sách việc khi tích hợp: `hand_layer.json` thêm thân và khung, `HandLayer.frame` chọn thân theo khung,
      `hold.hand.launch_point` mới, test cần đổi số (`match_rules_items`, `combat_power`, `ui_smoke`);
    - dòng "Chờ người dùng duyệt".

## Cảnh thử chuẩn (chốt cho mọi vũ khí ném sau này)

Một cảnh duy nhất để duyệt và để làm test sau tích hợp. Món sau chỉ đổi dòng **Vũ khí**.

| Mục | Giá trị |
| --- | --- |
| Map | Cầu Vồng, chỗ đứng mặc định ghế 0 (quay phải) và ghế 1 (quay trái), không gió |
| Trang phục | Phi công nam |
| Vũ khí | Lu Gạch, Thường và Pow |
| Lượt ném | Góc 45°, lực 0,5. Thêm một lượt góc 20° và một lượt góc 70° để kiểm đường bay gần thân |
| Cỡ | 960×540 và 640×360. Cận cảnh ×4 quanh nhân vật |
| Ảnh | Mỗi ghế × Thường/Pow: GIF toàn lượt (50 khung/giây, camera cố định ôm người ném và điểm chạm), GIF cận ×4 nhân vật (chậm ×0,5), tờ 8 nhịp như tờ nhịp A |

**Số đo bắt buộc** (ghi vào `do.json`, mục nào trượt thì ghi rõ):

1. Đạn sinh đúng mốc ném nhổm (sai ≤ 0,5 đơn vị), cả hai ghế.
2. 6 lượt ném: đạn không cắt thân, đầu hay vũ khí của người ném sau điểm phóng, và không chạm sàn trước
   khi bay xa 30 đơn vị.
3. Không khung nào có thân hoặc lu dưới mặt đất Cầu Vồng tại chỗ đứng. Mặt đất Cầu Vồng có dốc: đo theo
   đường đất thật dưới chân.
4. Khung kề nhau không nhảy hình: gốc cổ và tâm nắm dời ≤ 4 đơn vị mỗi khung (đổi thân nằm ↔ nửa ↔ nhổm).
5. Đầu: dời và nghiêng đúng mốc. Không lộ cổ trống giữa đầu và thân ở cả 3 thân, kiểm ở ×4.
6. Ảnh 960 và 640: nhổm 45° đọc được, nhân vật không vượt khung chọn hay thước ngắm.
7. Ghế 1 là bản lật của ghế 0: mốc ném, chân, đầu lệch ≤ 0,5 đơn vị sau khi lật.

## Lệnh chạy cho Claude

```sh
mb21="$PWD/captures/2026-12-11/mb21-nhom-nem/out/b"
export SKYLINE_XVFB="$HOME/.local/opt/xvfb"
CAPTURE_TIMEOUT=900 tools/capture-script.sh res://tools/captures/sd11_mb21_nhom_nem.gd "$mb21" &&
python3 "$mb21/do-ingame.py" --out "$mb21"
```

## Tham chiếu

- DDTank 4.1 `tham-chieu/sd-11/04-ddtank41-nhan-vat-nam-sprite.png`. Hàng 2–3 là nhân vật đứng dậy ném.
  Ở đây chỉ **nhổm**, không đứng. Chỉ học nhịp và cách tay vươn ra trước, không chép hình.
- Bản thô của Claude: `../nhom-nem-mau-tho/` (`ghep.gd` ghép từ mảnh MB-19 thật, `ra/`). Chỉ xem biên độ.
- Dải ném hiện tại: `captures/2026-12-11/mb19-tich-hop/nhip-brick-thuong.png`, `nhip-brick-pow.png`.
