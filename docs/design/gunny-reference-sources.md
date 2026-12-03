# Nguồn tham khảo Gunny và hướng styling

Tổng hợp ngày 2026-12-03 từ các gói và repo công khai đã rà trong phiên. Mục tiêu: biết tra gì ở đâu khi làm sân Cầu Vồng, hiệu ứng chí mạng và biểu tượng đạo cụ. Mọi nguồn dưới đây là tài nguyên có bản quyền của bên thứ ba. Chỉ học bố cục, nhịp chuyển động và bảng màu. Không chép ảnh, mã hay nhạc vào `art/`, `screenshots/` hoặc mã dự án.

- [Chọn nguồn theo chủ đề](#nên-tra-nguồn-nào)
- [Mở repo trên GitHub, local, Codex hoặc Claude](#tra-hai-repo-bằng-codex-hoặc-claude)
- [Cường hóa trang bị và đá cấp 5](#cường-hóa-trang-bị)
- [Các cơ chế trận còn thiếu](#các-cơ-chế-trận-còn-thiếu)
- [Định hướng mở rộng trận](#định-hướng-mở-rộng-trận)
- [Đi và bắn: điểm có thể cải thiện](#đi-và-bắn-điểm-có-thể-cải-thiện)
- [DDTank 4.1 · Lượt, Delay và chí mạng](#ddtank-41-cho-skyline-duel)
- [Gunny Java 7.9.22 · Quỹ đạo, địa hình, mạng và Bpow](#gunny-java-7922-cho-skyline-duel)
- [Số sát thương và hiệu ứng chí mạng](#kết-quả-đọc-mã-client-chí-mạng)

## Nên tra nguồn nào

| Cần tra | Nguồn nên dùng | Cách dùng | Mức tin cậy |
| --- | --- | --- | --- |
| Map Cầu Vồng (nền, địa hình, mặt nạ va chạm) | `GUNNY3.8/Resource.rar` → `Resource/image/map/1021/` (`back.jpg`, `fore.png`, `dead.png`). Tên và kích thước ở `Request.rar` → `Request/LoadMapsItems.xml` (zlib) | Giải nén riêng từng nhóm tệp bằng 7-Zip. Bản 1021 "Cầu vồng (nhỏ)" cỡ 1500×825 hợp 1v1 | Cao: dữ liệu cấu hình và ảnh gốc |
| Đạn, nổ theo vũ khí | `Request.rar` → `BallList.xml`; `gunny-online-main` → `docs/WEAPON-COMBAT-E72.md` (bảng mã đạn/nổ thường và Bpow, đã đối chiếu `BallList.xml`) | Dùng bảng của repo bên làm mục lục, xác minh lại bằng `BallList.xml` | Trung bình |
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

## DDTank 4.1 cho Skyline Duel

| Chủ đề | Tệp bắt đầu |
| --- | --- |
| Lượt PvP và Delay | Lần `PVPGame.NextTurn` đến `BaseGame.FindNextTurnedLiving`. Đối chiếu với [luật Delay của Skyline Duel](../plan/sd-12-gunny-mechanics.md). [PVPGame.cs](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L606) · [BaseGame.cs](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/BaseGame.cs#L491) |
| Sát thương và chí mạng | Lần nhánh xử lý nổ trong `SimpleBomb` tới `MakeCriticalDamage`. Ghi commit cùng công thức vì các fork 4.1 đã rà có biểu thức khác nhau. [SimpleBomb.cs](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L258-L289) |
| Xưởng rèn PC | Đối chiếu tệp mẫu đá, cấu hình, mã máy chủ và hai luồng rèn. [Cường hóa trang bị](#cường-hóa-trang-bị) |

## Gunny Java 7.9.22 cho Skyline Duel

Đã đọc mã và tài liệu tại commit `65a65c7` của `khang001108/gunny-online-main`. Ưu tiên DDTank41 cho luồng và công thức PvP của bản PC được khảo sát, Gunny 3.8 cho dữ liệu theo phiên bản, Gunny Java cho cách triển khai và kiểm thử. [DDTank41](https://github.com/pnkl1999/DDTank41/tree/main/Game.Logic) · [Gunny 3.8](../../README.md#đối-chiếu-với-gunny-38) · [Gunny Java](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/README.md)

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
| **Đào hố và rơi khỏi bản đồ · Có một phần** | `_cut_platform()` cắt vật cản theo bán kính đạn, cập nhật va chạm và hạ vị trí chân xuống mặt đỡ nếu còn. Nền chính được miễn phá. Khi hết mặt đỡ, chưa có rơi khỏi bản đồ và phân xử thắng thua do rơi. [Mã trận](../../battle/match_rules.gd) · [SD-09](../plan/sd-09-terrain-interface.md) | [DDTank · Đục bản đồ](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L108-L115) · [DDTank · Rơi khỏi bản đồ](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2942-L2963) |
| **Đổi gió, Kích nộ, Hồi máu, Ẩn thân, Dẫn đường · Chưa có** | Phòng tập có nút bốc gió mới. 1v1 chưa có đạo cụ Đổi gió trong pha ngắm. Băng và Bay có sẵn một lượt dùng mỗi trận. Khung chọn đạo cụ hỗ trợ trước trận, trừ theo kho, và các mức +10%, +20%, +40% vẫn chưa có. [GM-8](../plan/sd-12-gunny-mechanics.md#gm-8--danh-mục-đạo-cụ-theo-gunny) | [VNG · Đạo cụ chiến đấu và hỗ trợ](https://gunnypc.vnggames.com/gioi-thieu-2020/gioi-thieu-28/dao-cu-99.html) |
| **Rương xuất hiện trong trận · Chưa có** | Ba thẻ thưởng mở sau khi trận kết thúc. Chưa có rương hoặc vật phẩm có thể tương tác ngay trên sân. | [DDTank · Tạo rương khi chuyển lượt PvP](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L592-L623) · [DDTank · Điều kiện tạo rương](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/BaseGame.cs#L692-L708) |
| **Vũ khí phụ và kỹ năng pet · Chưa có** | Đã có Khiên theo luật và Pow riêng của vũ khí chính. Chưa có ô vũ khí phụ với lượt hồi riêng, đạn hồi máu kiểu Thiên Sứ hoặc kỹ năng pet trong trận. | [VNG · Vũ khí phụ Thiên Sứ](https://gunnypc.vnggames.com/thuvien/gioi-thieu-28/vu-khi-phu.html) · [DDTank · Lệnh kỹ năng pet](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Cmd/PetKillCommand.cs#L6-L16) |
| **Đấu đội, hỗ trợ đồng đội và PvE · Chưa có** | Lớp luật giữ hai đấu thủ, hoặc một người và bia trong Phòng tập. Chưa có lịch lượt nhiều người, hỗ trợ cả đội, hành động sau khi gục, hoặc lượt AI và mục tiêu phó bản. | [DDTank · Kết thúc trận theo đội](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L301-L321) · [DDTank · Chọn đích sau khi gục](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Cmd/SetGhostTargetCommand.cs#L6-L15) · [DDTank · PvE](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVEGame.cs) |
| **PvP qua mạng và nối lại · Chưa có** | Sảnh mở trận local. Đồng bộ lệnh và ảnh chụp trạng thái, nối lại và xử lý bỏ trận online thuộc [SD-06](../plan/sd-06-room-pvp.md). | [Gunny Java · Ca kiểm thử phát bắn và nối lại](#gunny-java-7922-cho-skyline-duel) |

Hai phần riêng của kế hoạch Skyline Duel cũng còn thiếu ở luồng chơi thực tế. Trận có đồng hồ cho từng lượt nhưng chưa áp dụng **trần 30 lượt và phân xử bằng % HP**. Cấu hình luật có HP mặc định 1.000 nhưng sảnh chưa có **công tắc phòng Công bằng**. Hai điểm này theo [tiêu chí SD-13](../plan/sd-13-level-and-hp.md#nghiệm-thu).

Kiểm tra trên Godot 4.7.2 bằng `tests/match_rules_items.gd` đã đạt. Bộ kiểm thử có ca so kích thước hố của Lựu Đạn và Pháo, xác nhận nền chính còn nguyên sau phát bắn và đặt lại bia khôi phục vật cản. [Kiểm thử luật trận](../../tests/match_rules_items.gd)

## Định hướng mở rộng trận

Bốn hạng mục dưới đây dành cho giai đoạn sau khi hoàn thành mốc 1v1 hiện tại. Các mô tả là mục tiêu thiết kế để đưa vào chơi thử. [Thứ tự triển khai và nghiệm thu](../plan/sd-12-post-duel-expansion.md)

| Hạng mục | Trải nghiệm cần đạt |
| --- | --- |
| **Đào hố và xử thua khi rơi** | Người chơi nhìn được mép hố và mặt còn đứng được. HUD báo rõ khi một bên thua do rơi hoặc hai bên hòa vì cùng rơi. Hố đổi đường bắn và lựa chọn di chuyển ngay ở phát kế tiếp. |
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
