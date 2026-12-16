# Nguồn tham khảo Gunny và hướng styling

Tổng hợp ngày 2026-12-03 từ các gói và repo công khai đã rà trong phiên. Mục tiêu: biết tra gì ở đâu khi làm sân Cầu Vồng, hiệu ứng chí mạng và biểu tượng đạo cụ. Mọi nguồn dưới đây là tài nguyên có bản quyền của bên thứ ba. Chỉ học bố cục, nhịp chuyển động và bảng màu. Không chép ảnh, mã hay nhạc vào `art/`, `screenshots/` hoặc mã dự án.

- [Chọn nguồn theo chủ đề](#nên-tra-nguồn-nào)
- [Mở repo trên GitHub, local, Codex hoặc Claude](#tra-hai-repo-bằng-codex-hoặc-claude)
- [Cường hóa trang bị và đá cấp 5](#cường-hóa-trang-bị)
- [Hào quang Nimbus theo cấp cường hóa](#hào-quang-nimbus-theo-cấp-cường-hóa)
- [Tài khoản và lưu dữ liệu người chơi](#tài-khoản-và-lưu-dữ-liệu-người-chơi)
- [Các cơ chế trận còn thiếu](#các-cơ-chế-trận-còn-thiếu)
- [Lệch số liệu còn lại so với DDTank 4.1](#lệch-số-liệu-còn-lại-so-với-ddtank-41)
- [Định hướng mở rộng trận](#định-hướng-mở-rộng-trận)
- [Đi và bắn: điểm có thể cải thiện](#đi-và-bắn-điểm-có-thể-cải-thiện)
- [DDTank 4.1 · Lượt, Delay và chí mạng](#ddtank-41-cho-skyline-duel)
- [Đối chiếu 3 tia, gió và lực bắn](#đối-chiếu-3-tia-gió-và-lực-bắn)
- [Gunny Java 7.9.22 · Quỹ đạo, địa hình, mạng và Bpow](#gunny-java-7922-cho-skyline-duel)
- [Số sát thương và hiệu ứng chí mạng](#kết-quả-đọc-mã-client-chí-mạng)

## Nên tra nguồn nào

| Cần tra | Nguồn nên dùng | Cách dùng | Mức tin cậy |
| --- | --- | --- | --- |
| Map Cầu Vồng (nền, địa hình, mặt nạ va chạm) | `GUNNY3.8/Resource.rar` → `Resource/image/map/1021/` (`back.jpg`, `fore.png`, `dead.png`). Tên và kích thước ở `Request.rar` → `Request/LoadMapsItems.xml` (zlib) | Giải nén riêng từng nhóm tệp bằng 7-Zip. Bản 1021 "Cầu vồng (nhỏ)" cỡ 1500×825 hợp 1v1 | Cao: dữ liệu cấu hình và ảnh gốc |
| Đạn, nổ theo vũ khí | `Request.rar` → `BallList.xml`; `gunny-online-main` → `docs/WEAPON-COMBAT-E72.md` (bảng mã đạn/nổ thường và Bpow, đã đối chiếu `BallList.xml`) | Dùng bảng của repo bên làm mục lục, xác minh lại bằng `BallList.xml`. Bảng đủ 19 vũ khí và ảnh đạn, nổ đã giải mã ở [Vũ khí Gunny](vu-khi-gunny.md) | Trung bình |
| Hình đạo cụ/buff, chữ số sát thương, nền gai chí mạng | `realShinchoku/Gunny` → `Source Flash/FlashSV1/ui/vietnam/swf/game.swf` (không mã hóa). Xuất bằng JPEXS FFDec | Xuất sprite, ghép bảng xem trước, dựng lại bằng nét vẽ riêng | Cao về hình, nhưng là DDTank 4.1 |
| Cách client vẽ số sát thương | `realShinchoku/Gunny` → `Source Flash/src/game/view/effects/ShootPercentView.as`, `BloodNumberCreater.as`, `game/objects/GameLiving.as` (`__bloodChanged`) | Đọc mã ActionScript | Cao: mã thật |
| Công thức sát thương nền, hiệu ứng đạo cụ | `GunnyII/BaseGunnyII` → `Game.Logic/Phy/Object/Living.cs` (`MakeDamage`), `Game.Logic/Effects/MakeCriticalEffect.cs` | Đọc để hiểu luật. Bản 2013, khác Gunny 3.8 | Trung bình, ghi rõ bản |
| Bảng lực theo khoảng cách | `gunny-online-main` → `docs/HF48-ballistics.md`, `HF48-force-table.csv` | CSV được tính từ mô phỏng Java đã hiệu chỉnh theo các mốc cộng đồng đăng trên trang VNG. Dùng mốc để kiểm tra cảm giác ngắm | Cao cho mô hình HF48, tham khảo cho Gunny PC |
| Cường hóa và đá | DDTank 4.1 → `ItemStrengthenHandler.cs`; Gunny Java → `ForgeRules.java`; Gunny 3.8 → `Request/ItemStrengthenList.xml` trong `Request.rar` | Dùng [bảng so sánh Xưởng](#cường-hóa-trang-bị) để lần từ giao diện tới luật và đối chiếu dữ liệu từng bản | Đã đọc mã và dữ liệu, chưa chạy Xưởng |
| Ảnh trang bị | `Resource.rar` → `image/equip/`; ảnh nguồn trong `gunny-online-main` → `client/source-assets/` | Theo [skill trang bị](../skills/skyline-equipment-art/SKILL.md) | Trung bình |

## Nguồn không dùng được hoặc nên tránh

| Nguồn | Lý do |
| --- | --- |
| `InzideEntertainment/GunnyArena-Tank-Game-Multiplayer` | Chỉ là vỏ với ba submodule (`vanloc19/GunnyClient`, `GunnyServer`, `GunnyAdmin`). Cả ba trả "Not Found" nên không đọc được mã. `Database/` yêu cầu liên hệ tác giả qua Facebook. Có năm ảnh chụp trong `Review/` có thể xem làm tham chiếu giao diện |
| `Flash.rar` của bộ Gunny 3.8 | Nội dung mã hóa mật khẩu (`game.swf`, `ToolBar.swf` ra tệp 0 byte). Chưa có mật khẩu. Dùng `game.swf` của `realShinchoku/Gunny` thay thế |
| README của `realShinchoku/Gunny` | Quảng cáo bán mã nguồn. Coi là mã rò rỉ: chỉ đọc, không phân phối lại, không trích dài |
| `gunny-online-main` làm nguồn tệp ảnh | Tài nguyên đóng gói theo E72 320×240 và E6 640×480. Chưa thấy giấy phép ở cây repo đã rà. Có thể nghiên cứu cách tổ chức atlas và cờ hiệu ứng |

Không dùng bộ phân phối từ nguồn không rõ làm chuẩn luật. Mọi con số lấy từ đây cần ghi: tên gói hoặc repo, đường dẫn, tên hàm hoặc trường, và là cấu hình, mã hay đo từ bản chạy. Quy tắc này theo [bảng đối chiếu trong README](../../README.md#đối-chiếu-với-gunny-38).

## Tra hai repo bằng Codex hoặc Claude

| Repo và phiên bản đã rà | Dùng để tra | Mở trước |
| --- | --- | --- |
| [DDTank41 · `7fcb552`](https://github.com/pnkl1999/DDTank41/tree/7fcb55290e4c7aabd6887d3c1ccd2621b5080924) | Luồng PvP, Delay, sát thương, chí mạng và cách client nhận hiệu ứng | `Game.Logic/PVPGame.cs` → `BaseGame.FindNextTurnedLiving`; `Game.Logic/Phy/Object/SimpleBomb.cs` → `Living.MakeCriticalDamage` |
| [Gunny Java 7.9.22 · `65a65c7`](https://github.com/khang001108/gunny-online-main/tree/65a65c7c599a550249f15be5bfb136cac5163145) | Cách mô phỏng quỹ đạo, biểu diễn địa hình và kiểm thử đồng bộ phát bắn | `docs/HF48-ballistics.md`, `docs/MAP-SCALE.md`, `docs/WEAPON-COMBAT-E72.md` và `backend/tests/ShotBatchHF10Check.java` |

**Đọc trực tiếp trên GitHub.** Gửi cho agent link công khai theo commit trong bảng cùng đường dẫn tệp cần tra. Nếu phiên có công cụ mở web nhưng tải mã thất bại, dùng bản clone local hoặc cung cấp các tệp liên quan.

**Đọc bản clone local.** Nếu cần tạo thư mục làm việc để tra thường xuyên, chạy từ thư mục gốc Skyline Duel. Hai repo nằm cạnh Skyline Duel và checkout đúng commit đã rà.

```bash
git clone --no-checkout https://github.com/pnkl1999/DDTank41.git ../DDTank41
git -C ../DDTank41 switch --detach 7fcb55290e4c7aabd6887d3c1ccd2621b5080924

git clone --no-checkout https://github.com/khang001108/gunny-online-main.git ../gunny-online-main
GIT_LFS_SKIP_SMUDGE=1 git -C ../gunny-online-main switch --detach 65a65c7c599a550249f15be5bfb136cac5163145
```

Mở phiên Codex hoặc Claude Code trong môi trường có thể đọc `../DDTank41` và `../gunny-online-main`, rồi đưa các đường dẫn này vào yêu cầu. Nếu đã có bare clone, có thể đọc từng tệp ngay bằng `git --git-dir=<đường-dẫn-repo.git> show <commit>:<đường-dẫn-tệp>`. Các tệp mã và tài liệu trong bảng đọc được khi bỏ qua việc tải bộ cài Git LFS.

**Đọc bản lưu private trên GitHub.** Khi các bản lưu đã có trên GitHub, cấp quyền đọc từng repo cho tích hợp GitHub của công cụ đang dùng. Với Claude trên web, chọn **Add from GitHub** trong chat hoặc thêm repo vào kiến thức của Project. Với ChatGPT có tích hợp GitHub, vào **Settings → Plugins → GitHub** và chọn các repo được phép truy cập. Với một phiên Codex chạy từ checkout, bảo đảm hai repo tham khảo có mặt trong môi trường của phiên. Quyền đọc Skyline Duel chỉ áp dụng cho repo Skyline Duel. [Tích hợp GitHub của Claude](https://support.claude.com/en/articles/10167454-use-the-github-integration) · [Tích hợp GitHub của ChatGPT](https://help.openai.com/en/articles/11145903-connecting-github-to-chatgpt)

Yêu cầu mẫu cho agent

> Đọc `Game.Logic/PVPGame.cs` và `Game.Logic/BaseGame.cs` của DDTank41 tại `7fcb552` để đối chiếu cách chọn lượt với `battle/match_rules.gd`. Ghi repo, commit, đường dẫn, tên hàm và kết quả đối chiếu. Nếu cần thông số đúng bản 3.8, tra thêm bảng đối chiếu Gunny 3.8 trong README.

## Cường hóa trang bị

| Cần tra | Gunny Java 7.9.22 | DDTank 4.1 PC |
| --- | --- | --- |
| Chọn trang bị và đá | Vũ khí, áo, mũ và kính, tối đa +15. Giao diện chọn một viên đá cấp 1–5 mỗi lần. Hàm tính tỉ lệ nhận số lượng từ 1 đến 3. [Luật](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/ForgeRules.java#L3-L15) · [Giao diện](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/client/src/ForgeScreen.java#L298-L305) | Rèn thường cộng trọng số từ ba ô đá. Trọng số cấp 1–6 lần lượt là 0,75 / 3 / 12 / 48 / 240 / 768. [Ô đá và cách cộng](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/Packets/Client/ItemStrengthenHandler.cs#L37-L57) · [Bảng trọng số](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/Managers/StrengthenMgr.cs#L29-L37) |
| Tỉ lệ thành công | Tỉ lệ gốc theo cấp đích × `2^(cấp đá − 1)` × số viên × 1,25 nếu bật bùa may, tối đa 100%. Mốc +1 / +5 / +10 / +11 / +15 lần lượt là 80% / 15% / 0,6% / 0,3% / 0,02% khi dùng một đá cấp 1 và không bật bùa. [Bảng và công thức](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/ForgeRules.java#L7-L12) | Tổng trọng số đá × 100 chia ngưỡng của loại trang bị và cấp đích, rồi áp dụng các khoản cộng theo handler. Ngưỡng lấy từ cấu hình rèn. [Công thức](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/Packets/Client/ItemStrengthenHandler.cs#L58-L121) · [Chọn ngưỡng](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/Managers/StrengthenMgr.cs#L360-L379) |
| Khi rèn trượt | Đá và bùa đã chọn bị tiêu hao mỗi lần thử. Từ cấp hiện tại +5, trượt tụt một cấp, bùa bảo vệ giữ nguyên cấp. [Tiêu hao](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/CloudStore.java#L218-L238) · [Kết quả](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/ForgeRules.java#L14-L15) | Bùa bảo vệ giữ trang bị. Với mẫu có `Template.Level == 3`, trượt khi đang ở +5 trở lên tụt một cấp nếu thiếu bùa. Các mẫu khác đi qua nhánh giảm số lượng vật phẩm. [Nhánh thất bại](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/Packets/Client/ItemStrengthenHandler.cs#L150-L183) |
| Đá cấp 5 | Có trong Xưởng và cửa hàng. Rèn từ +10 lên +11 bằng một viên đạt 4,8%, hoặc 6% với bùa may. [Tên đá và bùa](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/client/src/StoneShop.java#L3-L8) · [Công thức](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/ForgeRules.java#L7-L12) | `11024` là Đá cường hóa 5. Dữ liệu shop có hai mục cho mã này. `11025` là đá cấp 6. Hai XML được lưu dưới dạng zlib. [Danh mục](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Tank.Request/TemplateAlllist.xml) · [Dữ liệu shop](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Tank.Request/ShopItemList.xml) |

DDTank 4.1 còn có luồng `ITEM_ADVANCE` với đá riêng `11150`. Mỗi lần trượt ở luồng này cộng vào `StrengthenExp`, còn lên cấp thì đặt lại về 0. Khi tra, xác định tab và gói tin đang xét để lấy đúng công thức. Các kết quả trên dựa vào mã và dữ liệu trong commit, chưa kiểm tra hàng bán hoặc thao tác rèn trên máy chủ đang chạy. [Handler nâng cấp](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/Packets/Client/ItemAdvanceHandler.cs#L17-L99) · [Mã đá](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/SqlDataProvider/Data/EquipType.cs#L67)

**Tra lại từ bản clone.** Trong Gunny Java, bắt đầu ở `ForgeScreen.java` rồi lần `forgechance` sang `Crafting.java` và `gunny_crafting` trong SQL. Với DDTank, lần `sendItemStrength` tới `ItemStrengthenHandler.cs`. Nếu cần đọc danh mục đá và shop nén, chạy lệnh sau từ thư mục gốc Skyline Duel sau khi clone theo hướng dẫn trên. [Xử lý lệnh phía Java](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Crafting.java#L10-L38) · [Hàm SQL](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/supabase/GUNNY-ALL.sql#L1501)

```bash
git -C ../DDTank41 show 7fcb55290e4c7aabd6887d3c1ccd2621b5080924:Tank.Request/TemplateAlllist.xml \
  | python3 -c 'import sys, zlib; sys.stdout.buffer.write(zlib.decompress(sys.stdin.buffer.read()))' \
  | rg 'TemplateID="1102[45]"'
```

Khi đối chiếu với Skyline Duel, xem phần XP và đá I–V trong [thiết kế Xưởng SD-11](../plan/sd-11-equipment.md#cường-hóa-hợp-thành-và-dung-luyện-cấp-15) và phần tỉ lệ trong [preview Xưởng rèn](../plan/sd-11-equipment.md#preview-xưởng-rèn-theo-gunny-1). Tra [bộ Gunny 3.8](../../README.md#đối-chiếu-với-gunny-38) để lấy bảng cấu hình của bản 3.8.

## Hào quang Nimbus theo cấp cường hóa

Ghi 2026-12-15, sửa lại cùng ngày sau khi tìm thấy hình thật. DDTank 4.1 vẽ hiệu ứng quanh nhân vật theo cấp cường hóa, gọi là **Nimbus**. Tìm theo `StrengthenLevel` trong client thì không thấy, vì máy chủ mới là nơi đổi cấp thành Nimbus rồi gửi xuống. Hiệu ứng chính là **vòng tròn ma thuật xoay mãi sau lưng nhân vật**, cộng ánh sáng ở chân phía trước. Chỉ có ở khung nhân vật và Phòng chờ, trận thật không vẽ.

![Sơ đồ ba lớp và ba vòng xoay Nimbus](../../screenshots/sd-11/nimbus/nimbus-so-do.png)

*Ký hiệu tự dựng từ số đo trích trong các tệp swf, để thấy cấu trúc, chiều và nhịp xoay. Không phải ảnh gốc, chưa qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Hình thật là tài nguyên có bản quyền, chỉ học cơ chế.*

### Cấp ra mốc (máy chủ)

| Mốc | Cấp cường hóa của món | Ghi chú |
| --- | --- | --- |
| 0 | Dưới +5 | Không hiệu ứng |
| 1 | +5 đến +8 | |
| 2 | +9 đến +11 | |
| 3 | +12 đến +14 | |
| 4 | +15 | |
| 5 | Món dát vàng (`isGold`) | Đè mọi mốc khác |

`Nimbus = num * 100 + num2`. Ví dụ mũ +9 và vũ khí +12 cho `2 * 100 + 3 = 203`.

| Nhóm món | Loại đồ | Chữ số trong Nimbus | Lớp hình và vị trí |
| --- | --- | --- | --- |
| Vũ khí | 7, 27 | Hai số cuối (`num2`) | `CircleLightAsset_<id>` từ `image/equip/circlelight/<id>.swf`. Thêm vào đáy container (`addChildAt(..., 0)`): **vòng tròn xoay sau người**, tâm ở khoảng `y+65` |
| Mũ, áo | 1, 5 | Phần nguyên chia 100 (`num`) | `SinpleLightAsset_<id>` từ `image/equip/sinplelight/<id>.swf`. Thêm lên trên (`addChild`) ở khoảng `y+126`, gần chân: **ánh sáng trước người** |

**Điều kiện hiển thị.** Chỉ `ShowCharacter` (khung nhân vật, bảng thông tin) và `RoomCharacter` (Phòng chờ) dùng Nimbus, và chỉ khi nhân vật đứng yên (`currentAction == STAND`) với cờ `_showLight` bật. `GameCharacter` trong trận không đọc Nimbus. Chữ "ghost" trong `GameCharacter.as` là hiệu ứng khi chết, không liên quan.

**Điểm lệch khi học theo.** Hàm tính không lấy mốc cao nhất. Với mỗi nhóm, món đầu tiên (theo thứ tự ô, mũ trước vũ khí) đạt từ +9 trở lên đặt mốc rồi giữ, món sau không nâng thêm. Mũ +9 đứng trước áo +15 thì nhóm mũ và áo vẫn là mốc 2. Mốc +5 đến +8 và dát vàng không bị lệch này. Coi là hành vi quan sát được, không nhất thiết phải chép.

### Hình thật của vòng xoay

Ba tệp `GameAdmin/Images/gunny/bg-circle/cap1..3.swf` (trang quản trị web) chứa đúng ba vòng. Số đo trích bằng trình đọc tag SWF tự viết ([`swf_tags.py`](../../captures/2026-12-15/nimbus/swf_tags.py)): lấy bitmap nhúng và góc quay trong `PlaceObject2` từng khung.

| Tệp | Hình | Cỡ bitmap | Nhịp | Xoay |
| --- | --- | --- | --- | --- |
| `cap1` | Vành cam trắng, hoa văn xoắn, lỗ tròn ở giữa | 122×122 | 12 fps, 262 khung, khoảng 22 giây một vòng | Thuận chiều kim đồng hồ, 1,4°/khung |
| `cap2` | Ma pháp trận tím xanh: vòng đôi, sao 4 cánh, "mắt" sáng ở giữa | 134×137 | 12 fps, 171 khung, khoảng 14 giây một vòng | Thuận chiều, 2,1°/khung |
| `cap3` | Vòng rune đỏ viết ký tự lạ, bên trong sao 6 cánh đỏ | 136×136 và 101×100 | 25 fps, 231 khung, khoảng 9 giây một vòng | **Hai lớp ngược chiều**: vòng rune ngược kim đồng hồ, sao 6 cánh thuận, 1,5°/khung mỗi lớp |

- Vòng xoay nhanh dần theo mốc: 22 s, 14 s, 9 s một vòng. Mốc cao còn thêm lớp (cap3 có hai lớp ngược chiều).
- `character.css` (`div.bg-circle`, `z-index:50`) đặt vòng thấp hơn cánh (90) và lớp nhân vật (95), nên nằm sau người. Vị trí `top:-20px; left:-10px` so với khung.
- `sinplelight/1.swf` (lớp trước) gồm quầng phát sáng xanh lục nhỏ 65×34, vòng ellipse trắng mảnh 58×13 và ngôi sao lấp lánh 25×25. `2.swf` và `3.swf` là hình vector nên chưa trích được.
- `strengthenlevel/1..15.png` chỉ là huy hiệu "N STRENGTH" có cánh dùng trong tooltip, không phải hiệu ứng avatar.

**Chưa xác minh**
- Ba tệp `cap` không có tên class `CircleLightAsset_N` và không mã nào trong repo gọi chúng. Việc coi chúng là cùng bộ hình với `circlelight/<id>.swf` của client là suy ra từ thiết kế khớp nhau (ba mốc, vòng xoay sau lưng).
- Máy chủ chia 5 mốc nhưng repo chỉ có hình cho 3. Chưa có hình cho mốc +15 và dát vàng.
- Mốc 1 đến 3 gắn vào cap1 đến cap3 theo thứ tự tên tệp. Chưa có bằng chứng thứ tự này khớp `<id>`.
- Con số +6, +9, +12 người dùng nhớ có thể thuộc bản khác. Mốc ở bảng trên là của commit `7fcb552`.

### Gunny Java 7.9.22 (bản mobile)

Dùng cùng bộ ba vòng, nhưng **theo cấp VIP, không theo cường hóa**, và chưa thấy mã gắn vòng xoay với cấp cường hóa vũ khí.
- `vip-ring-0/1/2` (cam, tím, đỏ) là dải 16 khung ở ba cỡ 24, 44, 72 px. [`VipSystem.java` vẽ `frame % 16` ở sau chân nhân vật](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/client/src/VipSystem.java#L340-L354).
- Màn Cường hóa dùng `forge789-glow.png`, cùng vành cam của `cap1`: 6 khung 60×60 phóng to rồi mờ dần trong 1,1 giây ở ô đồ, kèm 4 ngôi sao chạy theo hình vuông. Chỉ chạy lúc rèn xong, không treo trên avatar. [`ForgeScreen.java`](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/client/src/ForgeScreen.java#L111-L117)

### Nguồn trong DDTank41 `7fcb552`

| Việc | Nơi đọc |
| --- | --- |
| Công thức cấp ra mốc, gán `Nimbus` | [`PlayerEquipInventory.cs` · `GetUserNimbus`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/GameUtils/PlayerEquipInventory.cs#L823-L892), gọi từ [dòng 449](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/GameUtils/PlayerEquipInventory.cs#L449) |
| Tách chữ số: có hào quang hay vòng | [`PlayerInfo.as` · `getHaveLight`, `getHaveCircle`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/data/player/PlayerInfo.as#L444-L472) |
| Lớp vòng xoay sau lưng | [`BaseLightLayer.as`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/BaseLightLayer.as) |
| Lớp ánh sáng trước người | [`SinpleLightLayer.as`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/SinpleLightLayer.as) |
| Thứ tự lớp, vị trí, điều kiện đứng yên | [`ShowCharacter.as` · khối Nimbus](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/ShowCharacter.as#L285-L390) |
| Đường dẫn tệp hình | [`PathManager.as`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/manager/PathManager.as#L322-L330) |
| Hình ba vòng xoay | [`cap1.swf`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/GameAdmin/Images/gunny/bg-circle/cap1.swf) · [`cap2.swf`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/GameAdmin/Images/gunny/bg-circle/cap2.swf) · [`cap3.swf`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/GameAdmin/Images/gunny/bg-circle/cap3.swf) |
| Ánh sáng trước người | [`sinplelight/1..3.swf`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/GameAdmin/Images/gunny/sinplelight/1.swf) |

### So với Skyline Duel

[Hạng vũ khí theo cường hóa](../plan/sd-11-equipment.md#hạng-vũ-khí-theo-cường-hóa-4-8-12) đã chuyển sang vòng Nimbus (tích hợp 2026-12-15, `equipment/nimbus.gd`).

**Người dùng chốt 2026-12-15:**
- **Vũ khí:** cường hóa vũ khí cho vòng Nimbus xoay sau lưng, thay ánh sáng hạng hiện tại.
- **Mũ và áo:** sét quanh người chuyển sang mũ và áo cường hóa, làm ở đợt sau.
- **Ba mốc màu:** xanh lam cho +4 đến +7, xanh lá cho +8 đến +11, đỏ cho +12 trở lên.
- **Không có mốc dát vàng.** Cấp tối đa của Skyline là +12, của bản gốc là +15.
- **Phạm vi hiện:** giống hạng hiện tại, Nimbus chỉ hiện ở avatar qua `FigureStage`, không hiện trong trận.

### Brief concept cho Codex

[`captures/2026-12-15/nimbus/BRIEF.md`](../../captures/2026-12-15/nimbus/BRIEF.md) (bản v4: ba mốc lam, lá, đỏ; nét ba bậc; trộn hai lớp màu và sáng cho nền sáng; thử ở khung avatar thật). Bản v2 bị loại vì giống sticker. Bản v4 bị loại vì quá trơn. **Người dùng chọn phong cách v3** (nét sáng mảnh, dải rune, nhiều lớp), đổi màu theo ba mốc. Trên nền sáng, dùng trộn thường với alpha lấy theo độ sáng thay cho trộn cộng, để không bị bạc trắng. Bản thử nằm ở `captures/2026-12-15/nimbus/v3-ba-moc/`. **Cổng A và cổng B đã duyệt, đã tích hợp 2026-12-15:** lam là vành rune bản rộng, lá là sao tám cánh, đỏ là ấn lục giác ([chi tiết](../plan/sd-11-equipment.md#hạng-vũ-khí-theo-cường-hóa-4-8-12)). Chỉ chạy khi người dùng yêu cầu rõ, theo [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau): cổng một là concept đủ cơ chế, dừng chờ duyệt; cổng hai là bản nháp ingame trong `captures/`, dừng chờ duyệt rồi mới tích hợp.

## Tài khoản và lưu dữ liệu người chơi

Tra ngày 2026-12-10 cho [SD-19 — Tài khoản và lưu trữ online](../plan/sd-19-online-account.md#14-bài-học-từ-ddtank41-và-gunny-online). Hai bản đều để client chỉ làm giao diện và máy chủ giữ dữ liệu. Khác nhau ở cách ghi: DDTank41 sửa trong bộ nhớ rồi lưu định kỳ, gunny-online ghi mỗi thao tác bằng một hàm SQL có biên nhận.

| Cần tra | DDTank 4.1 PC (`7fcb552`) | Gunny Java 7.9.22 (`65a65c7`) |
| --- | --- | --- |
| Dịch vụ | Web ASP.NET `Tank.Request` cho đăng nhập và XML danh mục; `Center.Server` giữ danh sách online; `Game.Server` nhận gói TCP của client; `Fighting.Server` chạy trận; `Bussiness` gọi stored procedure SQL Server | Một tiến trình Java chạy HTTP 8080 và TCP 22122, cùng một bộ điều phối API. [Phiên và điều phối](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/GunnyServer.java#L21) |
| Đăng nhập | `Login.ashx` giải mã RSA, **bỏ kiểm mật khẩu** bằng `if(true)`; `BaseInterface.CreateLogin` gọi SP `SP_Users_LoginWeb` sinh khóa dùng một lần; client mang khóa nối TCP vào `UserLoginHandler`. [Login.ashx](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Tank.Request/Login.ashx.cs#L61) · [CreateLogin](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Bussiness/Interface/BaseInterface.cs#L155) · [SP đăng nhập](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Bussiness/PlayerBussiness.cs#L4084) | Supabase Auth kiểm mật khẩu; backend bỏ JWT của Supabase, tự cấp token 32 byte giữ trong RAM (mất khi khởi động lại). Chỉ backend có khóa service. [CloudStore](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/CloudStore.java#L10) · [Đăng nhập](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/GunnyServer.java#L380) |
| Đăng nhập hai nơi | `LoginMgr.CreatePlayer` đá phiên cũ bằng `SendKitoffUser`. [LoginMgr](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Center.Server/LoginMgr.cs#L13-L40) | Phiên mới thay phiên cũ, nhớ token bị thay 30 phút để báo "đã đăng nhập trên thiết bị khác". [SessionRevocations](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/SessionRevocations.java#L3) |
| Bảng dữ liệu | `Sys_Users_Detail` một hàng mỗi người (tiền, cấp, mật khẩu); `Sys_Users_Goods` **mỗi món một hàng** (túi, vị trí, `StrengthenLevel`, lỗ khảm, `BeginDate` + `ValidDate`). Hạn kiểm ở `ItemInfo.IsValidItem`. [IsValidItem](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/SqlDataProvider/Data/ItemInfo.cs#L1190) | `profiles` một hàng rộng: tiền, kinh nghiệm, mảng bit sở hữu, `forge_levels[]`, đá và bùa dạng bộ đếm; không có bảng từng món hay hạn món. RLS chỉ cho chính chủ đọc. [profiles](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/supabase/GUNNY-ALL.sql#L14) · [RLS](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/supabase/GUNNY-ALL.sql#L50) |
| Cách ghi | Sửa `GamePlayer` và `PlayerInventory` trong RAM, đánh dấu phần đã đổi; `SaveIntoDatabase` chạy mỗi 10 phút (`DBAutosaveInterval`), khi thoát và ở vài handler. Không dùng transaction trong C#, ghi đè số dư tuyệt đối. [SaveToDatabase](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/GameUtils/PlayerInventory.cs#L83) · [SaveIntoDatabase](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/GamePlayer.cs#L4450) · [Hẹn giờ](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/GameServer.cs#L1045) · [Cấu hình](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Road.Service/App.config#L50) | Mỗi thao tác gọi một hàm plpgsql: khóa theo khóa chống trùng, kiểm biên nhận, `select … for update` hồ sơ, kiểm trạng thái chưa đổi, trừ nguyên liệu, ghi biên nhận. Ví dụ cường hóa: `Crafting.handle` tung `nextInt(10000)` rồi gọi `gunny_crafting`. [Crafting](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Crafting.java#L34) · [gunny_crafting](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/supabase/GUNNY-ALL.sql#L1501) · [Bảng biên nhận rèn](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/supabase/GUNNY-ALL.sql#L1486) |
| Lỗi đáng chú ý | Mua cho phép trả bằng tổng Xu + Xu khóa nhưng chỉ trừ một bên và không kiểm kết quả. [UserBuyItemHandler](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/Packets/Client/UserBuyItemHandler.cs#L166) | Trận giữ trong RAM, kết quả ghi sau qua hàng đợi `queueSettlement`; tiến trình chết trước khi ghi thì mất. TCP không mã hóa |
| Danh mục cho client | Máy chủ đọc DB vào `ItemMgr`, `ShopMgr`; `Tank.Request` xuất XML nén zlib cho client tải. [ItemMgr.Init](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Bussiness/Managers/ItemMgr.cs#L137) | Mã Java danh mục và luật chép giống hệt ở client và backend; giá lặp lại trong SQL, có test đối chiếu. Lệch `GameRelease` thì máy chủ trả `UPDATE`. [GameRelease](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/GameRelease.java#L3) · [CatalogSqlCheck](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/tests/CatalogSqlCheck.mjs) |
| Quản trị | `GameAdmin` gửi tiền và đồ qua thư, không sửa số dư trực tiếp | `AdminServer` đăng nhập bằng mật khẩu biến môi trường, kiểm Origin; mọi thao tác ghi `gunny_admin_audit`. [Bảng nhật ký](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/supabase/GUNNY-ALL.sql#L241) |

**Tra lại từ bản clone.** DDTank41: bắt đầu ở `Tank.Request/Login.ashx.cs`, lần sang `Game.Server/Packets/Client/UserLoginHandler.cs`, rồi `Game.Server/GamePlayer.cs` (`Login`, `SaveIntoDatabase`). Gunny Java: bắt đầu ở `backend/src/GunnyServer.java` (`api`), lần sang `backend/src/CloudStore.java` và hàm SQL tương ứng trong `supabase/GUNNY-ALL.sql`.

## DDTank 4.1 cho Skyline Duel

| Chủ đề | Tệp bắt đầu |
| --- | --- |
| Lượt PvP và Delay | Lần `PVPGame.NextTurn` đến `BaseGame.FindNextTurnedLiving`. Đối chiếu với [luật Delay của Skyline Duel](../plan/sd-12-gunny-mechanics.md). [PVPGame.cs](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L606) · [BaseGame.cs](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/BaseGame.cs#L491) |
| Sát thương và chí mạng | Lần nhánh xử lý nổ trong `SimpleBomb` tới `MakeCriticalDamage`. Ghi commit cùng công thức vì các fork 4.1 đã rà có biểu thức khác nhau. [SimpleBomb.cs](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L258-L289) |
| +1/+2 nhiều lượt bắn | Client lưu lực một lần, mỗi nhịp `SHOOT_TIMER` 1.000 ms đọc lại góc nòng và gửi một gói bắn riêng. Server nhận góc từng gói. Skyline làm theo ở [GM-14](../plan/sd-12-gunny-mechanics.md#gm-14--chỉnh-góc-giữa-các-viên-của-1-và-2). [GameLocalPlayer.as](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GameLocalPlayer.as#L371-L404) · [Player.Shoot](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2414-L2492) |
| Xưởng rèn PC | Đối chiếu tệp mẫu đá, cấu hình, mã máy chủ và hai luồng rèn. [Cường hóa trang bị](#cường-hóa-trang-bị) |

## Gunny Java 7.9.22 cho Skyline Duel

Đã đọc mã và tài liệu tại commit `65a65c7` của `khang001108/gunny-online-main`. Ưu tiên DDTank41 cho luồng và công thức PvP của bản PC được khảo sát, Gunny 3.8 cho dữ liệu theo phiên bản, Gunny Java cho cách triển khai và kiểm thử. [DDTank41](https://github.com/pnkl1999/DDTank41/tree/main/Game.Logic) · [Gunny 3.8](../../README.md#đối-chiếu-với-gunny-38) · [Gunny Java](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/README.md)

### Cách bắn trong gunny-online-main HF48

- **Lực.** Thanh có 101 mốc nguyên 0–100, đảo chiều ở 100 và chuyển lượt nếu giữ đến khi trở về 0. Đạn thường lấy vận tốc từ bảng `PC_SPEED` đã hiệu chỉnh theo bảng góc 30° và các mốc góc cao, rồi hiệu chỉnh theo trọng lực của món. Bay, Băng và đạn NPC có nhánh khác. Góc thực còn cộng độ dốc theo hướng mặt. [Bảng tốc độ và gió](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L67-L88) · [Góc tính cả độ dốc](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L198-L208) · [Thanh lực](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L327-L335)
- **Gió.** Lưu theo phần mười, bốc mới mỗi lượt và lưu cả giá trị lượt trước. Phòng online lấy trần gió thấp nhất trong số người chơi, theo `min(30, 9 + cấp)`, tức khoảng ±1,0 ở cấp 1 và trần ±3,0. Với đạn thường, gia tốc ngang tỉ lệ với trọng lực của đạn và độ lớn gió. Phần lẻ được tích lũy theo tuổi đạn để client và server cho cùng kết quả. [Bốc gió](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L148-L160) · [Trần theo cấp](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Progression.java#L13-L16) · [Trần phòng](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/GunnyServer.java#L159)
- **3 tia.** Đạn thường của người chơi lệch −2°/0°/+2°, dùng chung trị số vận tốc từ bảng và không bù điểm rơi theo góc. x3 tiêu 110 thể lực, nhân sát thương mỗi viên với 0,60. Nếu có thêm lượt phát trong loạt thì mỗi viên còn nhân 0,82. [Phóng ba viên](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L368-L392) · [Hệ số sát thương](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/CombatBalance.java#L10)

Tái hiện phép tính số nguyên của Lu Gạch trên nền ngang cao độ nòng, gió 0 và không có va chạm. Với sân rộng 600 px logic, chọn mốc lực nguyên cho viên giữa gần nhất với đích 150 hoặc 360 px. Ba điểm rơi bên dưới theo thứ tự tia góc thấp đến tia góc cao.

| Góc và cự ly | Lực | Điểm rơi 3 tia (px logic) |
| --- | ---: | ---: |
| 25°, gần 25% sân | 34% | 145 / 153 / 162 |
| 25°, xa 60% sân | 55% | 340 / 362 / 382 |
| 75°, gần 25% sân | 42% | 165 / 147 / 129 |
| 75°, xa 60% sân | 71% | 402 / 359 / 315 |

Ở 45° và 50% lực, viên giữa đi 400 px (67% sân), còn gió −1/+1 cho 387/415 px. Phép tính số nguyên cho sai khác tối đa 6 px so với cự ly mục tiêu ở các mốc góc 30° đã làm tròn trong CSV của repo. Đã tái hiện bằng Python từ mã client/backend, chưa chạy bản Java ME hoặc cả trận online. Dùng bảng để so độ xòe và cảm giác canh lực với [đồ thị Skyline và Gunny 4.1](#góc-thấp-và-góc-cao-ở-gần-và-xa). [Bảng HF48](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/docs/HF48-force-table.csv) · [Ca kiểm thử gốc](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/tests/BallisticsHF48Check.java)

| Hạng mục | Dùng tham khảo thế nào | Điểm bắt đầu |
| --- | --- | --- |
| SD-09 · Địa hình | Mô phỏng hỏi `solid`, `surface`, `crater` qua giao diện `Ground`. Máy chủ giữ mặt nạ và lịch sử hố. Tài liệu HF47 mô tả dùng chung hình học va chạm giữa hai độ phân giải và dựng lại phần hiển thị bị khoét. Áp dụng ý tưởng vào hợp đồng địa hình của Godot | [Battle.java](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L48-L53) · [Ground máy chủ](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/GunnyServer.java#L45-L49) · [MAP-SCALE](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/docs/MAP-SCALE.md) |
| SD-06 · PvP qua mạng | Dùng ca kiểm thử so trạng thái cuối của phát bắn xử lý theo lô với từng bước, gồm HP, địa hình và ngẫu nhiên. Đọc thêm ca lấy snapshot khi nối lại. Hợp đồng của Skyline Duel đã chọn WebSocket | [ShotBatchHF10Check](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/tests/ShotBatchHF10Check.java) · [SessionRecoveryHF13Check](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/tests/SessionRecoveryHF13Check.java) · [Kế hoạch SD-06](../plan/sd-06-room-pvp.md) |
| SD-04 · Góc, lực, gió | Dùng ca bắn ngang cao độ, không gió rồi đổi dấu gió và đổi hướng bắn. HF48 định nghĩa 32 px logic mỗi đơn vị khoảng cách. Đối chiếu 20 mốc góc 30 trong CSV với bảng VNG cho chênh tối đa 0,9 điểm lực; đây là kiểm tra dữ liệu hiệu chỉnh | [HF48-ballistics](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/docs/HF48-ballistics.md) · [CSV](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/docs/HF48-force-table.csv) · [Bảng VNG](https://gunnypc.vnggames.com/tin-tuc/cong-dong/cong-thuc-ban-goc-thap.html) |
| SD-12 · Đạn và nổ | Giữ ID vũ khí và cờ Bpow từ viên đạn đến vụ nổ và bản tin để máy khách chọn hình. Bảng E72 dùng để tìm ID. Đã đối chiếu ID `482` → nổ `481`, `492` → nổ `491` trực tiếp với trường `BombPartical` trong `Request.rar/Request/BallList.xml` của 3.8 | [WEAPON-COMBAT-E72](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/docs/WEAPON-COMBAT-E72.md) · [WeaponCombatCheck](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/tests/WeaponCombatCheck.java) |

Luật riêng của bản Java gồm xoay vòng các đấu thủ còn sống trong PvP, chí mạng ×1,5 với giá trị rút băm theo dữ liệu phát bắn, và HP nền cấp 1 là 4.650 với +150 mỗi cấp đến 70. Các giá trị này chỉ mô tả bản Java. [Lượt](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L455-L458) · [Chí mạng](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/CombatBalance.java#L11-L21) · [Cấp và HP](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Progression.java#L3-L10)

Hai bản `Battle.java` có khác biệt nhỏ giữa client và server. Workflow GitHub chỉ kiểm chính sách đóng gói. Các ca Java và MIDP đã đọc ở mức mã nguồn, chưa chạy lại. Tài liệu E72 ghi một số lỗi tồn tại trong bộ test chung, gồm fixture phát bắn cũ. [Workflow](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/.github/workflows/release-guard.yml) · [Tình trạng kiểm thử](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/docs/WEAPON-COMBAT-E72.md#ki%E1%BB%83m-tra-c%C5%A9-%C4%91ang-l%E1%BB%97i)

## Các cơ chế trận còn thiếu

Đối chiếu 1v1 local và Phòng tập của Skyline Duel với DDTank 4.1 tại `7fcb552`, Gunny Java tại `65a65c7` và tài liệu Gunny PC của VNG. Những cơ chế bên dưới thuộc các nguồn được dẫn riêng. Luật PvP trong DLL của bộ 3.8 vẫn chưa được xác minh.

| Cơ chế | Hiện trạng Skyline Duel | Nguồn đối chiếu |
| --- | --- | --- |
| **Đào hố và rơi khỏi bản đồ · Có (nguyên mẫu `Rect2`)** | `_cut_platform()` cắt vật cản theo bán kính đạn và cập nhật va chạm. Từ SD-09 (2026-12-04), sàn chính Bến Mây cũng khoét được trong 1v1; `_settle()` hạ chân xuống mặt đỡ còn lại hoặc cho rơi khỏi bản đồ (HP 0, thua, cùng rơi thì hòa). Mái nhà, Cầu Vồng và phòng tập giữ sàn. Mặt nạ lưới T1 chưa làm. [Luật rơi](../rules/match-flow.md#rơi-sau-vụ-nổ-sd-09) [Mã trận](../../battle/match_rules.gd) · [SD-09](../plan/sd-09-terrain-interface.md) | [DDTank · Đục bản đồ](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L108-L115) · [DDTank · Rơi khỏi bản đồ](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2942-L2963) |
| **Đổi gió, Kích nộ, Hồi máu, Ẩn thân, Dẫn đường · Chưa có** | Phòng tập có nút bốc gió mới. 1v1 chưa có đạo cụ Đổi gió trong pha ngắm. Băng và Bay có sẵn một lượt dùng mỗi trận. Khung chọn đạo cụ hỗ trợ trước trận, trừ theo kho, và các mức +10%, +20%, +40% vẫn chưa có. [GM-8](../plan/sd-12-gunny-mechanics.md#gm-8--danh-mục-đạo-cụ-theo-gunny) | [VNG · Đạo cụ chiến đấu và hỗ trợ](https://gunnypc.vnggames.com/gioi-thieu-2020/gioi-thieu-28/dao-cu-99.html) |
| **Rương xuất hiện trong trận · Chưa có** | Ba thẻ thưởng mở sau khi trận kết thúc. Chưa có rương hoặc vật phẩm có thể tương tác ngay trên sân. | [DDTank · Tạo rương khi chuyển lượt PvP](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L592-L623) · [DDTank · Điều kiện tạo rương](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/BaseGame.cs#L692-L708) |
| **Vũ khí phụ và kỹ năng pet · Chưa có** | Đã có Khiên theo luật và Pow riêng của vũ khí chính. Chưa có ô vũ khí phụ với lượt hồi riêng, đạn hồi máu kiểu Thiên Sứ hoặc kỹ năng pet trong trận. | [VNG · Vũ khí phụ Thiên Sứ](https://gunnypc.vnggames.com/thuvien/gioi-thieu-28/vu-khi-phu.html) · [DDTank · Lệnh kỹ năng pet](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Cmd/PetKillCommand.cs#L6-L16) |
| **Đấu đội, hỗ trợ đồng đội và PvE · Chưa có** | Lớp luật giữ hai đấu thủ, hoặc một người và bia trong Phòng tập. Chưa có lịch lượt nhiều người, hỗ trợ cả đội, hành động sau khi gục, hoặc lượt AI và mục tiêu phó bản. | [DDTank · Kết thúc trận theo đội](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L301-L321) · [DDTank · Chọn đích sau khi gục](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Cmd/SetGhostTargetCommand.cs#L6-L15) · [DDTank · PvE](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVEGame.cs) |
| **PvP qua mạng và nối lại · Chưa có** | Sảnh mở trận local. Đồng bộ lệnh và ảnh chụp trạng thái, nối lại và xử lý bỏ trận online thuộc [SD-06](../plan/sd-06-room-pvp.md). | [Gunny Java · Ca kiểm thử phát bắn và nối lại](#gunny-java-7922-cho-skyline-duel) |

Hai phần riêng của kế hoạch Skyline Duel cũng còn thiếu ở luồng chơi thực tế. Trận có đồng hồ cho từng lượt nhưng chưa áp dụng **trần 30 lượt và phân xử bằng % HP**. Cấu hình luật có HP mặc định 1.000. **Ghi chú cũ:** trần 30 lượt, đầu hàng và phòng Công bằng đã làm ở SD-05 ([tiến độ](../STATUS.md)); đoạn này chỉ còn là lịch sử.

Kiểm tra trên Godot 4.7.2 bằng `tests/match_rules_items.gd` đã đạt. Bộ kiểm thử có ca so kích thước hố của Lựu Đạn và Pháo, xác nhận nền chính phòng tập còn nguyên sau phát bắn, đặt lại bia khôi phục vật cản, và từ SD-09 có 9 ca rơi trong `_check_terrain_falls`. [Kiểm thử luật trận](../../tests/match_rules_items.gd)

## Lệch số liệu còn lại so với DDTank 4.1

Rà ngày 2026-12-04 giữa mã (`battle/match_rules.gd`, `battle/duel_map.gd`, `battle/arena.gd`) và tài liệu. Cột cuối ghi quyết định hoặc đề xuất. Gió và bán kính nổ đã chốt ngày 2026-12-04; chí mạng còn chờ.

| Hạng mục | Skyline Duel hiện hành | DDTank 4.1 | Đề xuất |
| --- | --- | --- | --- |
| **Khóa gió theo cấp** | Gió lặng khi có ghế cấp 1–9, khớp `FrozenWind`. Hồ sơ P1 cấp 1 áp cho cả hai ghế nên 1v1 mặc định không có gió. | Khóa gió ở cấp ≤ 9 | **Đã chốt và làm 2026-12-04:** phòng Công bằng (mặc định bật) không khóa gió, phòng chỉ số thật giữ luật cấp. `Arena._start_rules` truyền cấp 0 cho luật khi ở phòng Công bằng. Kiểm thử trong `ui_smoke.gd`. |
| **Hằng số gió** | Một bộ `24 × gió`, lực cản 0,2 cho mọi đạn | Hệ số gió, khối lượng, lực cản theo từng đạn | Giữ. Chỉ khác khi có đạn riêng. |
| **Đổi gió** | Chỉ phòng tập có nút bốc mẫu | Đạo cụ Đổi gió đảo dấu gió | Làm ở GM-8b. |
| **Kích thước sân** | 1440 × 810, khung nhìn 960 × 540 | Sân 1021 1500 × 825, khung nhìn 1000 × 600 | Giữ. Tỉ lệ sân/khung nhìn đều 1,5. |
| **Bán kính nổ** | 82, giữ nguyên khi sân nhân 1,5 (5,7% bề rộng sân) | 55–65 trên sân 1500 (3,7–4,3%), con số ghi ở SD-12, chưa kiểm lại với mã | **Đã chốt 2026-12-04: giữ 82 cho đợt chơi thử đầu**, đo tỷ lệ gần trượt vẫn gây sát thương. Nếu quá nhiều thì thử 65 và chạy lại `tools/sim_level_ttk.py` trước khi chốt. Trước đó đọc lại `BallList.xml` và `Bomb` của 4.1. |
| **Tỷ lệ chí mạng** | `8 + 22 × L / (L + max(Công, 100))` %. Sàn 8%, May so với Công của người bắn đẩy lên tối đa 30%; May bằng Công cho 19% | `45 × L / (800 + L)` %, tối đa 22,5%, May 0 thì 0% | **Đã chốt và làm 2026-12-04** (sàn 8%, trần tiệm cận 30%). Lệch có chủ ý: 4.1 chỉ dùng May. Chín vũ khí chuẩn 10,4%–24,1%, cao hơn 4.1 ở mọi vũ khí chuẩn. |
| **Hệ số chí mạng** | `1,5 + 0,3 × L / (800 + L)` nhân chung với đạo cụ và Pow, không trần (bỏ ×2,5 ngày 2026-12-16) | Cộng sau Công, Hộ giáp, Thủ và đạo cụ, không trần | Giữ trần ×2,5: 1v1 chỉ 4–6 phát. Ghi rõ là lệch có chủ ý. |
| **Trần May mắn** | Bỏ (2026-12-04), đường cong tự bão hòa | Không trần | **Đã chốt và làm.** Khớp 4.1. |
| **Nộ từ chí mạng** | Tính toàn bộ HP mất | Chỉ phần thường | Giữ (GM-9.3). |
| **May mắn trừ Thủ** | Không làm | May mắn người bắn trừ vào Thủ mục tiêu | Chốt không làm (SD-11 E5): May mắn chỉ cho chí mạng. Xuyên giáp dùng `pierce` riêng. |
| **Cấp trừ Hộ giáp** | Không làm | Hộ giáp mục tiêu trừ `3 × cấp người bắn` | Chốt không làm 2026-12-10: dùng chỉ số thật của hai bên. |
| **Hộ giáp và Thủ hai lớp** | Đã làm 2026-12-10: `1 − (1 − g)(1 − d)`, `g = 0,95·HG/(500+HG)`, `d = 0,95·Thủ/(600+Thủ)` | Cùng công thức (`Living.MakeDamage`) | Khớp 4.1, trừ hai điểm trên. |

## Định hướng mở rộng trận

Bốn hạng mục dưới đây dành cho giai đoạn sau khi hoàn thành mốc 1v1 hiện tại. Các mô tả là mục tiêu thiết kế để đưa vào chơi thử. [Thứ tự triển khai và nghiệm thu](../plan/sd-12-post-duel-expansion.md)

| Hạng mục | Trải nghiệm cần đạt |
| --- | --- |
| **Đào hố và xử thua khi rơi · Đã có bản đầu (SD-09)** | Người chơi nhìn được mép hố và mặt còn đứng được. HUD báo rõ khi một bên thua do rơi hoặc hai bên hòa vì cùng rơi. Hố đổi đường bắn và lựa chọn di chuyển ngay ở phát kế tiếp. |
| **Đạo cụ hỗ trợ** | Trước trận, người chơi biết mình mang món nào và có mấy lần dùng. Trong pha ngắm, HUD báo món dùng được, mức thể lực và số lần còn lại. Khi dùng Đổi gió hoặc Kích nộ, chỉ báo đổi ngay để người chơi cân nhắc phát bắn. |
| **Rương trong trận** | Rương nhìn rõ trên sân, tạo lựa chọn có nên tốn lượt hoặc thể lực để tiếp cận. Người chơi biết khi nào rương đã được nhận và món nhận được có thể dùng ở đâu. |
| **Vũ khí phụ và pet** | Vũ khí phụ và kỹ năng pet có chỉ báo sẵn sàng hoặc số lượt hồi dễ đọc. Khi hiệu ứng xảy ra, người chơi nhận ra nguồn và mục tiêu, nhất là khi cùng lúc có Pow, Khiên hoặc Băng. |

## Đi và bắn: điểm có thể cải thiện

Rà workspace có sân thử Cầu Vồng. Đây là đề xuất cho SD-04, SD-05 và SD-09. Chưa đổi cách điều khiển hoặc luật trận.

| Ưu tiên | Đề xuất | Cách kiểm tra |
| --- | --- | --- |
| 1 · Phát sát tường | Đường ngắm hiện vẽ đủ chiều dài, ngay cả khi nòng ở trong vật cản. Tại Bến Mây, đặt chân ở `(400, 414)`, quay phải, nòng ở `(431, 397)` trong tháp và phát nổ ngay ở bước đầu. Cho ngắm và phát bắn dùng chung truy vấn vật cản đoạn đầu. Chỉ báo khi bị chắn sát nòng. Trước khi đổi điểm phát, chốt có giữ kết quả phát bị chặn hiện tại hay tính va chạm từ mặt ngoài của vật cản. | Cùng góc ở hai hướng và ba trường hợp nòng ở ngoài, ngay biên, trong tường. Điểm dừng đường ngắm ngắn khớp điểm bị chắn. Có ca vật cản mỏng giữa thân và nòng. [Đường ngắm](../../battle/arena.gd) · [Va chạm đạn](../../battle/match_rules.gd) |
| 2 · Thao tác nhả lực | Headless xác nhận thanh 0% vẫn phóng ở 170 đơn vị/giây. Quyết định rõ bấm–nhả ngay sẽ hủy tích lực hay được coi là phát lực tối thiểu có chỉ báo. Skyline Duel lên đầy sau 2,2 giây rồi giữ 100%. DDTank 4.1 đảo chiều thanh ở đỉnh và bỏ lượt nếu về 0. Chỉ thử biến thể đảo chiều nếu có mục tiêu chơi thử về độ khó canh lực. | Đối chiếu bàn phím và cảm ứng khi bấm nhanh, giữ đến 100%, hết giờ, mất focus và nhả trùng. Mỗi lần nhả hợp lệ sinh đúng một phát. [Thước lực DDTank](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/EnergyView.as#L166-L228) |
| 3 · Học từ phát trước | Giữ thước lực hiện có và bóng quỹ đạo trong Phòng tập. Thử hiện cùng cụm **góc, lực, gió và điểm va chạm của chính phát trước**. Bổ sung bài thử không gió ở góc 30° và một ca góc cao, rồi đảo chiều gió và đổi cao độ. Dùng cách hiệu chỉnh HF48 để đo cảm giác bắn của Skyline Duel theo khoảng cách riêng của sân. | Người mới phân biệt được lệch do lực, gió hoặc vật chắn, rồi tự chỉnh được phát tiếp. Kiểm các trường hợp đối xứng khi đổi hướng bắn và đổi dấu gió. [Bảng góc thấp của VNG](https://gunnypc.vnggames.com/tin-tuc/cong-dong/cong-thuc-ban-goc-thap.html) · [Cách đo HF48](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/docs/HF48-ballistics.md) |
| 4 · Bò qua dốc, mép và hố | Giữ nhịp bò theo quãng đi thực và trừ thể lực theo bước hợp lệ. Skyline Duel đã leo bậc tối đa 6 px. Cần kiểm lại bậc/dốc ở nhiều đoạn chân và điểm va chạm, nhất là sau khi khoét. Đưa cách tìm mặt đỡ chung và diễn rơi ngoài mép vào SD-09 đã lên kế hoạch. | Đi hai hướng qua đỉnh vòm, dừng ở vách, thử bước vượt mép. Chân không lơ lửng, không mất thể lực khi đứng yên vì bị chặn. Bước leo và nơi Bay đáp dùng cùng dữ liệu bề mặt. [Di chuyển DDTank](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/SelfPlayerWalkAction.as#L64-L120) · [Kế hoạch địa hình](../plan/sd-09-terrain-interface.md) |
| Khi đo thấy tốn · Hiệu năng | Cầu Vồng khởi đầu có 241 hình va chạm, Bến Mây có 6. Mỗi bước đạn hiện quét toàn bộ danh sách. Mẫu 350 loạt đo trên Godot headless với góc 45°, lực 75%, gió 0, sau 10 loạt làm nóng, cho khoảng **180 µs/bước** ở Cầu Vồng và **8 µs/bước** ở Bến Mây. Đây là thời gian bước mô phỏng tại máy phát triển, chưa gồm HUD, render hay Web. Đo thêm sau nhiều hố và trên bản Web trước khi chọn cách tối ưu. Ưu tiên khoanh ứng viên theo dải X cho đạn, chân và Bay. Nếu phần vẽ chiếm thời gian, học cách Gunny Java chỉ cập nhật vùng địa hình thay đổi. | So thời gian trung vị và phân vị 95 trên cùng loạt bắn trước/sau, có ca x3 và nhiều hố. Cùng seed/lệnh phải khớp điểm nổ, HP, mặt đứng và kết quả. [Địa hình Cầu Vồng](../../battle/duel_map.gd) · [Gunny Java cập nhật phần địa hình bị đổi](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/docs/MAP-SCALE.md) |

`tests/match_rules_items.gd` đạt trên Godot 4.7.2 ở lần rà này. Test hiện có ca leo vòm Cầu Vồng, leo gờ đúng mức và chặn gờ cao hơn. [Kiểm thử luật trận](../../tests/match_rules_items.gd)

## Đối chiếu 3 tia, gió và lực bắn

| Cơ chế | Gunny 4.1 tại `7fcb552` | Skyline Duel trước GM-11 |
| --- | --- | --- |
| **3 tia** | Viên chính dùng góc và lực nhận được. Hai viên bên lệch ±5° trong hệ góc máy chủ, nhân vận tốc ×0,9 và ×1,1. Với phát hướng phải, viên dốc hơn trong ví dụ 45° là viên nhanh hơn. | x3 và Pow ba tia lệch ±6° quanh góc ngắm. Hai viên bên được bù vận tốc theo góc, tối đa ±17%, để chụm gần điểm rơi của viên giữa ở khoảng 20–70° khi hai điểm cùng cao độ và không gió. |
| **Gió** | Giá trị lượt mới có thể thay đổi từ gió lượt trước theo nấc 0,1 và bước tối đa 1,0 trong luồng PvP thường khi người tới lượt có `VaneOpen`. Gia tốc ngang gồm gió nhân hệ số đạn chia khối lượng và lực cản phụ thuộc vận tốc. Đạn có thể có hệ số gió bằng 0. | Bốc độc lập 7 mức nguyên từ −3 đến +3. Mỗi mức cộng ±15 đơn vị/giây² theo hướng gió, mọi đạn dùng cùng gia tốc ngang. |
| **Lực** | Thanh thường 0–2000, ở đỉnh đảo chiều, giữ đến khi tụt về 0 thì bỏ lượt. Giá trị lực của phát thường được dùng để tính vận tốc đầu theo góc. Trọng lực và lực cản được lấy từ sân và cấu hình đạn. | Thanh 0–100% đầy sau 2,2 giây rồi giữ ở đỉnh. Vận tốc đầu `170 + 590 × lực chuẩn hóa`. Trọng lực 560, không mô phỏng lực cản. |

[Gunny · Cách phóng ba viên](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L1761-L1805) · [Gió qua lượt](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/BaseGame.cs#L1463-L1488) · [Hệ số gia tốc của đạn](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/BombObject.cs#L165-L180) · [Thanh lực](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/EnergyView.as#L212-L228) · [Skyline · Luật đạn](../rules/ballistics.md)

Mô phỏng phát hướng phải, **45°, 50% thanh lực**, lấy điểm đạn trở về cao độ nòng. Mẫu Gunny dùng sân 1021 (`Weight=10`, `DragIndex=2`) và mẫu đạn 6 (`Mass=10`, `Weight=70`, `DragIndex=1`, `Wind=240`). Bước Gunny 0,04 giây, cắt phần lẻ của vận tốc đầu và áp gia tốc `(lực − cản × vận tốc)/khối lượng`. Bước Skyline 1/60 giây. Kết quả nội suy ngang từ bước trước đến bước qua cao độ nòng:

| Khoảng bay từ nòng | Gunny 4.1, sân rộng 1500 | Skyline trước GM-11, sân rộng 960 |
| --- | ---: | ---: |
| Viên giữa không gió | ≈ 1088 (73% sân) | ≈ 381 (40% sân) |
| Ba viên không gió, từ gần đến xa | ≈ 899 / 1088 / 1246 | ≈ 380 / 381 / 381 |
| Viên giữa, gió thuận +1 | ≈ 1125 (thêm 37) | ≈ 391 (thêm 10) |

Phép tính bỏ vật cản, nhân vật và biến thể đặc biệt của đạn. Điều kiện cùng cao độ với nòng khác điều kiện bắn từ nòng xuống mặt sân. [Dữ liệu sân 1021](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Tank.Request/LoadMapsItems.xml) · [Dữ liệu đạn](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Tank.Request/BallList.xml) · [Bước cập nhật](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Maths/EulerVector.cs#L31-L36)

Dùng các số này để nhận diện cơ chế tạo chênh lệch. Các ca đo mở rộng, thứ tự thử và dấu hiệu cần chỉnh được ghi trong [kế hoạch SD-04 và SD-12](../plan/sd-04-practice.md#rà-lại-3-tia-gió-và-lực-bắn).

### Góc thấp và góc cao ở gần và xa

Mô phỏng bổ sung dùng Skyline GM-11 với sân rộng 1440 và vận tốc đầu `1140 × lực chuẩn hóa` (**thang cũ**: từ GM-13 vận tốc đầu là `2000 × lực` và quỹ đạo viên thường khớp Gunny 4.1 dưới 1 px, nên cột "GM-11" bên dưới chỉ còn giá trị lịch sử). Mỗi bản chọn lực để viên giữa tới cự ly 25% hoặc 60% bề ngang sân, bắn sang phải, gió 0 và đích ngang cao độ nòng. Khoảng giữa hai điểm rơi ngoài cùng trong bảng tính theo điểm phần trăm bề ngang sân.

| Góc và cự ly | Lực Gunny / GM-11 | Độ xòe Gunny / GM-11 |
| --- | ---: | ---: |
| 25°, gần 25% sân | 31,7% / 45,5% | 16,6 / 0,2 |
| 25°, xa 60% sân | 49,9% / 70,2% | 37,5 / 0,2 |
| 75°, gần 25% sân | 42,2% / 55,9% | 6,7 / 6,8 |
| 75°, xa 60% sân | 70,5% / 86,5% | 17,9 / 16,4 |

Khi giữ lực vừa dò và đổi sang gió thuận +1, điểm cắt cao độ nòng dịch thêm như sau. Kết quả là mô phỏng Euler bỏ va chạm, nội suy giữa hai bước, với sân 1021 và mẫu đạn 6 của Gunny 4.1. Các số trong ngoặc là tỷ lệ theo bề ngang của từng sân.

Bảng và phần đối chiếu bên dưới ghi lại Skyline **trước GM-12**. [Luật gió hiện hành](../rules/ballistics.md)

| Góc và cự ly lúc lặng gió | Gunny 4.1, rộng 1500 | Skyline GM-11, rộng 1440 |
| --- | ---: | ---: |
| 25°, gần 25% sân | +6 px (0,40%) | +4,5 px (0,31%) |
| 25°, xa 60% sân | +14,4 px (0,96%) | +10,8 px (0,75%) |
| 75°, gần 25% sân | +48,2 px (3,21%) | +36,0 px (2,50%) |
| 75°, xa 60% sân | +115,3 px (7,69%) | +86,4 px (6,00%) |

Sau khi chia cho bề ngang sân tương ứng, độ lệch của Skyline bằng khoảng 78% mức Gunny trong bốn ca. `MatchRules._roll_wind()` lấy một mẫu độc lập trong bảy mức nguyên, kể cả khi `_pass_turn()` được gọi cho ghế bị Băng bỏ qua. Hai mẫu liên tiếp có xác suất 30/49 chênh từ 2 mức trở lên. [Skyline · Luật trận](../../battle/match_rules.gd#L894)

`BaseGame.GetNextWind()` của DDTank41 chọn bước 0–1,0 theo nấc 0,1 về phía mốc nội bộ và có thể vượt mốc. Khoảng −4,0 đến +3,9 là của mốc được bốc, còn `Map.wind` gán giá trị trực tiếp. `PVPGame.NextTurn()` cập nhật khi `VaneOpen` bật và `FrozenWind` trả gió 0, gồm trường hợp trận có người cấp 9 trở xuống. [Gunny · Sinh gió](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/BaseGame.cs#L1463-L1488) · [Gunny · Gió trong PvP](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L98-L130) · [Gunny · Cập nhật lượt](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L605-L611) · [Gunny · Giá trị trên sân](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Maps/Map.cs#L25-L36)

Đổi gió trong Gunny đảo dấu giá trị đang có. Client Flash ghi nhớ lúc bắt đầu lượt của chính người chơi và khi nhận gói Đổi gió chỉ cập nhật ô gió hiện tại. Skyline ghi gió lúc kết thúc lượt ngắm của từng ghế. Phòng tập giữ gió giữa các phát và có nút bốc mẫu mới. [Gunny · Đổi gió](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Spells/NormalSpell/VaneSpell.cs#L7-L12) · [Gunny · Gió đầu lượt](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/GameView.as#L431-L436) · [Gunny · Lưu gió lượt trước](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/VaneView.as#L150-L169) · [Skyline · Phòng tập](../rules/practice.md)

Ở 75°, mức bù vận tốc theo góc của Skyline đã chạm trần nên độ chụm giảm. Mốc 50% lực cho thấy tăng vận tốc đầu đồng thời mở sân ở GM-11 giữ tỷ lệ tầm bay gần bản cũ ở hai góc mẫu. Số liệu bỏ qua vật cản và va chạm nhân vật. [Luật đạn Skyline](../../battle/match_rules.gd) · [Kích thước sân](../../battle/duel_map.gd)

## Kết quả đọc mã client chí mạng

Đọc `ShootPercentView.as` và `GameLiving.as` (bản DDTank 4.1 của `realShinchoku/Gunny`):

- `__bloodChanged` tạo `ShootPercentView(số, kiểu, hồi máu)`. Kiểu lấy từ `paras[0]` do máy chủ gửi. Chỗ hiển thị không tự tính chí mạng.
- **Kiểu 1:** số đỏ trôi lên. Mờ dần, mỗi khung hình đi lên 8 px rồi 6 px, giữ khoảng 20 khung ở độ đậm đầy.
- **Kiểu 2:** nền gai đỏ (`redNumberBackgoundAsset`) cộng chữ số đỏ, phóng to từ 0,5 lần. Mỗi khung hình thêm 0,24 lần khi hiện, rồi thêm 0,125 lần khi mờ. Hợp với số chí mạng trong `arena.gd`.
- **Hồi máu** (`case 0`): chữ số xanh kèm dấu cộng xanh.
- **Mỗi số** lệch ngẫu nhiên khoảng ±30 px và tỉ lệ ngẫu nhiên 0,8–1,2 để các số không chồng nhau.
- **Chữ số** là ảnh ghép sẵn (`bloodNUm0..9Asset` đỏ, `bloodNUma0..9Asset` xanh), gradient đỏ cam–vàng, viền đen. Không phải chữ vẽ bằng phông.
- Chưa xác nhận máy chủ gửi kiểu 2 đúng lúc chí mạng. `Bomb.isCritical` trong client chỉ kiểm tra hành động nổ, không phải chí mạng thật.

## Hiện tại và khoảng cách

| Hạng mục | Hiện tại (`battle/arena.gd`, HUD) | Tham chiếu Gunny | Khoảng cách | Mức độ |
| --- | --- | --- | --- | --- |
| Số chí mạng | Chữ phông dự phòng, đỏ `#f0141e`, viền tối, nền sao vàng 14 cánh dẹt. Zoom 0,5 → 1,25 → 1,0 trong 0,24 s, giữ 1,15 s, tôn trọng giảm chuyển động | Chữ số ảnh gradient đỏ cam–vàng, viền đen dày, nền gai đỏ | Dự án đã đúng cấu trúc. Thiếu độ dày và gradient của chữ số, nền vàng khác nền đỏ gốc | Vừa |
| Số thường | Kem `#fff4da`, trôi lên 34 px, 0,9 s | Đỏ gradient, lệch ngẫu nhiên và đổi tỉ lệ nhẹ | Nhìn phẳng. Không phân biệt đủ giữa sát thương gây ra và nhận vào | Thấp |
| Hồi máu | Chưa kiểm tra có số hồi riêng | Chữ số xanh kèm dấu cộng xanh | Cần xác nhận | Thấp |
| Đạo cụ trong trận | Nút chữ "+1", "+2", "x3", "Băng", "Bay", "+30%", "+50%" kèm giá TL, cột phải 101 px (ảnh 09) | Biểu tượng vuông viền phát sáng cho từng loại, số cấp 1/2/3 ở góc, phím tắt nhỏ | Khó nhận ra nhanh. Nhãn chữ chiếm chỗ ở 640×360 | Cao |
| Sân | Bến Mây và Mái nhà hoàng hôn, vẽ bằng mã, địa hình cố định | Cầu Vồng 1021: nền pastel xanh–trắng có cá voi, cá heo, bóng bay. Địa hình là một vòm cầu vồng trên mây xoắn | Chưa có sân Cầu Vồng. Địa hình vòm cong cần mặt nạ va chạm theo ảnh | Cao |
| Bảng màu HUD | Nền xanh đậm, viền xanh rêu, nút chính vàng | Pastel sáng, màu bão hòa chỉ ở số và biểu tượng | HUD tối trên nền trời sáng. Đồng nhất nhưng ít điểm nhấn | Thấp |

Vấn đề tiếp cận cần xử lý khi đổi: tương phản chữ trên nền pastel sáng (cần viền tối hoặc nền khối), số chí mạng không được chỉ dựa vào màu (đã có nền gai nên giữ), nút đạo cụ ≥ 44 px khi dùng chạm, giữ chế độ giảm chuyển động, kiểm tra ở 640×360.

## Ba phương án

**A. Chỉ đổi hiệu ứng và biểu tượng, giữ sân hiện có.**
Thay chữ phông bằng bộ chữ số tự vẽ (gradient, viền dày), nền gai đỏ thay cho sao vàng, thêm biểu tượng vuông phát sáng cho từng đạo cụ (7 loại hiện có). Người chơi thấy số to rõ hơn và đạo cụ nhận ra bằng hình. Công sức vừa (vẽ khoảng 20 hình, đổi `_draw_crit_burst` và `item_buttons`). Rủi ro thấp, không động tới luật hay sân.

**B. Thêm sân Cầu Vồng làm map test chính, kèm phương án A.**
Dựng sân mới theo 1021: phông pastel nhiều tầng, địa hình vòm cầu vồng trên mây. Mặt nạ va chạm lấy từ hình dạng vòm. Người chơi thấy một sân khác hẳn, đường đạn bay trên nền sáng. Công sức lớn. Mặt nạ va chạm liên quan [SD-09](../plan/sd-09-terrain-interface.md), cần chờ hoặc đi cùng. Rủi ro cao hơn: HUD tối trên nền sáng cần kiểm lại tương phản, và nền phải vẽ lại bằng nét riêng, không dùng ảnh gốc.

**C. Đổi cả bảng màu và HUD theo phong cách pastel Cầu Vồng.**
Gồm B, và đổi HUD sang nền sáng bo tròn, nút to, số bão hòa làm điểm nhấn. Người chơi thấy cả sảnh và trận đổi mặt. Công sức rất lớn, ảnh hưởng mọi màn hình đã duyệt ở SD-02. Rủi ro cao: phải duyệt lại toàn bộ bố cục và ảnh nghiệm thu.

**Khuyến nghị: A trước, B sau khi SD-09 xong.** A cho kết quả thấy ngay ở trận, rủi ro thấp. B có thể dùng ngay chữ số và biểu tượng đã làm ở A. Không nên làm C khi chưa có phản hồi sau khi chơi thử A.

## Việc còn mở

- Xác nhận cách máy chủ chọn kiểu số khi chí mạng (cần đọc phía `Game.Server` của `realShinchoku/Gunny`).
- Chưa có mật khẩu `Flash.rar` của bộ Gunny 3.8, nên chưa đối chiếu được với bản 3.8.
- Chưa tra tham khảo ngoài các game Gunny. Tìm kiếm trên mạng về giao diện số sát thương của game bắn tọa độ không ra nguồn nào nêu rõ cách hiển thị.
- Ảnh tham chiếu tạm ở `captures/2026-12-03/gunny-ref/` (không commit, không đưa vào `screenshots/`).
