# Rà soát rủi ro pháp lý trước khi phát hành

Rà ngày 2026-12-18 trên `dev` `6c80749`. Mục tiêu: liệt kê những chỗ Skyline Duel đang bám Gunny/DDTank, ước lượng mức rủi ro và cách tách ra trước khi phát hành. Mã task SD-20.

> Đây là đánh giá kỹ thuật của nhóm làm game, không phải ý kiến luật sư. Trước khi phát hành có doanh thu, nhất là ở Việt Nam, Trung Quốc hoặc Mỹ, nhờ luật sư sở hữu trí tuệ rà lại bảng này.

## 1. Chủ quyền và nguồn tham khảo

| Đối tượng | Ai nắm quyền | Ghi chú |
| --- | --- | --- |
| DDTank (game gốc) | 7Road (Thâm Quyến, Trung Quốc) | Mã, đồ họa, âm thanh, tên game, nhân vật, vật phẩm |
| Gunny (bản Việt) | VNG, phát hành theo hợp đồng với 7Road | Nhãn hiệu "Gunny", bản Việt hóa, tên vật phẩm tiếng Việt |
| [DDTank41](https://github.com/pnkl1999/DDTank41) | Tài khoản `pnkl1999` đăng lại, không có LICENSE | Mã máy chủ và client bị rò rỉ, dùng dựng server lậu |
| [gunny-online-main](https://github.com/khang001108/gunny-online-main) | Tài khoản `khang001108` đăng lại, không có LICENSE | Client Java ME dịch ngược kèm backend tự viết. Tài nguyên trích từ Gunny PC |

Không repo nào cấp quyền dùng lại. Ảnh, âm thanh, dữ liệu vật phẩm trong hai repo là của 7Road/VNG. Cách đọc hai repo xem [Nguồn tham khảo Gunny](gunny-reference-sources.md).

## 2. Nguyên tắc

Luật bảo hộ **cách thể hiện**, không bảo hộ **ý tưởng**. Luật Sở hữu trí tuệ Việt Nam (Điều 15) và Công ước Berne loại trừ quy trình, hệ thống, phương pháp hoạt động khỏi phạm vi quyền tác giả. Nhãn hiệu và bí mật kinh doanh được bảo hộ riêng.

| Mức | Gồm | Ví dụ |
| --- | --- | --- |
| **Được dùng** | Thể loại, cơ chế chung, ý tưởng hệ thống, kiến thức kỹ thuật viết lại bằng mã riêng | Bắn theo lượt có gió, đào địa hình, Delay, cường hóa có tỉ lệ, hào quang theo cấp |
| **Vùng xám** | Bảng số liệu chép nguyên, tên riêng, bố cục giao diện chép sát, "tổng thể ngoại hình" nhận ra được | Bảng tỉ lệ rèn, bộ vũ khí đủ 11 món trùng tên, màn Túi 16 + 3 ô như Gunny |
| **Cấm** | Mã, ảnh, âm thanh, font, map, dữ liệu thô của hai repo; nhãn hiệu Gunny/DDTank/7Road/VNG; nhân vật và món đặc trưng | Chép hàm C#, đồ sprite, dùng `TemplateAlllist.xml`, ghi "giống Gunny" khi quảng bá |

Án lệ Mỹ về "tổng thể ngoại hình": Tetris Holding kiện Xio Interactive (2012), Spry Fox kiện 6waves (2013). Cả hai bản sao đều không chép mã nhưng vẫn thua, vì gộp lại người chơi nhận ra game gốc.

## 3. Bảng rà

Mức rủi ro: **Cao** phải xử lý trước phát hành. **TB** nên xử lý, hoặc ghi rõ lý do giữ. **Thấp** giữ được, chỉ cần lưu dấu thiết kế.

| # | Hạng mục | Hiện trạng | Giống gì | Mức | Hướng xử lý |
| --- | --- | --- | --- | --- | --- |
| PL-1 | **Bộ vũ khí** | 11 món trong [catalog.json](../../equipment/catalog.json): Lu Gạch, Búa Minotaur, Boomerang, Lựu Đạn, Pháo, Phi Tiêu, Tủ Thuốc, Túi Vũ Khí, Sấm Sét, Tivi Tủ Lạnh, Giỏ Đồ. Chỉ số gốc khớp "Gunny baseline" (`tests/ui_smoke_client.gd:137`, `:158`). Pow riêng từng món theo [vu-khi-gunny.md](vu-khi-gunny.md) | Trùng tên, trùng vai trò, trùng chỉ số gốc với vũ khí Gunny. Tivi Tủ Lạnh, Lu Gạch, Giỏ Đồ, Tủ Thuốc là món riêng rất dễ nhận ra | **Cao** | Giữ các kiểu đạn (nảy, chia, xuyên, hồi máu), nhưng đặt bộ vũ khí mới theo bối cảnh Skyline: tên, hình, Pow riêng. Tự cân chỉ số. Pháo, Lựu Đạn, Boomerang là tên chung nhưng hình và Pow vẫn phải tự thiết kế |
| PL-2 | **Bộ đạo cụ trận** | 13 món trong `battle/arena.gd:46`, `ui/match_hud.gd:78`: +1, +2, x3, Băng, Bay, +10/20/30/40/50%, Hạt nhân, Đổi gió, Kích nộ. Icon tự vẽ theo [skill icon](../skills/skyline-item-icon/SKILL.md) | Đúng thanh đạo cụ Gunny, gồm cả cách gọi tắt và mức phần trăm. Bay là máy bay giấy như Gunny | **TB** | Từng cơ chế là chung của thể loại. Nên bớt hoặc gộp mức sát thương, đặt tên riêng, đổi hình Bay (máy bay giấy) sang vật thể riêng của Skyline |
| PL-3 | **Bảng tỉ lệ cường hóa** | [forge_stones.gd:23-25](../../equipment/forge_stones.gd#L23-L25): `BASE_CHANCE`, công thức `× 2^(tier−1) × stones`, trượt tụt cấp từ +5, ba bùa 15/25/50% | Chép nguyên `ForgeRules.java` của gunny-online và bộ bùa của Gunny | **TB** | Giữ ý tưởng đá và bùa. Tự thiết kế đường tỉ lệ, số bậc bùa và mốc tụt cấp |
| PL-4 | **Hợp thành, Dung luyện, Di chuyển** | [forge_stones.gd:11](../../equipment/forge_stones.gd#L11), `equipment/economy.gd:453-526` | Tỉ lệ và luật theo `ItemComposeHandler`, `ItemFusionHandler`, `ItemTransferHandler` DDTank41. Tên tab trùng Tiệm rèn Gunny | **TB** | Tự cân tỉ lệ, đổi tên tab theo hệ thống riêng |
| PL-5 | **Đá tứ linh** | [forge_stones.gd:17-19](../../equipment/forge_stones.gd#L17-L19): Chu Tước, Huyền Vũ, Thanh Long, Bạch Hổ, tô màu "as in Gunny" | Tên tứ linh là văn hóa chung. Cùng chức năng và cùng màu thì thành thêm một điểm giống | **Thấp** | Đổi chủ đề đá (ví dụ theo gió, mây, sét) hoặc ít nhất đổi màu, hình |
| PL-6 | **Rương Thần Tài** | [sd-18-fortune-chest.md](../plan/sd-18-fortune-chest.md), `equipment/fortune_chest.gd`, khóa `fortune_chests` trong catalog | Trùng nguyên tên, vòng 18 ô, tối đa 8 lượt, lượt thứ k tốn k chìa theo `LotteryOpenBoxHandler` | **TB–Cao** | Đổi tên, đổi số ô, số lượt và giá chìa. Nghiên cứu luật hộp quà ngẫu nhiên nơi phát hành (công bố tỉ lệ, giới hạn tuổi) |
| PL-7 | **Hòm may mắn** | `equipment/loot_box.gd`, khóa `loot_boxes` | Trọng số theo `ItemBoxMgr.CreateItemBox` DDTank41 | **Thấp** | Cơ chế chung. Giữ bảng trọng số riêng của Skyline |
| PL-8 | **Luật trận và cấp độ** | `battle/match_rules.gd` có 45 dòng dẫn DDTank/Gunny. `equipment/character_level.gd`: HP gốc và XP "follows the DDTank table" (`tests/character_level.gd:31`, `:58`) | Delay, Pow/Nộ, chí mạng là cơ chế. Bảng HP theo cấp và công thức XP chép số | **TB** | Cơ chế giữ được. Bảng HP, XP và hằng số chép nguyên thì tự cân lại, ghi lý do thiết kế |
| PL-9 | **Bố cục giao diện** | Túi (SD-15), Tiệm rèn, Cửa hàng (SD-16), Phòng chờ (SD-02), dock HUD, thanh lực dựng theo ảnh Gunny trong `tham-chieu/` | Từng màn làm theo bố cục ảnh chụp Gunny | **TB** | Bố cục chung (lưới ô, thanh lực) giữ được. Màn nào chép sát vị trí từng ô và cách trang trí thì thiết kế lại khi làm UI kit |
| PL-10 | **Nhân vật Model B** | `equipment/avatar_rig.gd`, `art/equipment/body/chuan/`. Model nam B lấy bản phác DDTank 4.1 làm mẫu ([tham-chieu](../../tham-chieu/README.md), `sd-11/04`–`06`) | Dáng đứng, dáng nằm theo sprite DDTank | **TB** khi còn trong game | Chibi v2 thay ([MB-22](../plan/sd-11-mb22-thay-avatar-cu.md), [MB-23](../plan/sd-11-mb23-nhan-vat-tran.md)). Phát hành sau khi gỡ Model B (MB-23 D6, A9) |
| PL-11 | **Trang phục lấy từ món Gunny** | [Áo Tù trưởng Cuồng Nộ](shirt-chieftain-brief.md) theo áo "Cơn thịnh nộ Sulan" Gunny 3.8 (`cloth56`), Mào Tù Trưởng, Set hóa thân theo kiểu DDTank | Món phỏng theo một món cụ thể của Gunny | **TB** | Rà hình từng món so với món gốc. Món nào nhận ra là bản vẽ lại thì thiết kế lại hoặc bỏ |
| PL-12 | **Hào quang Nimbus** | `equipment/pow_aura.gd`, ảnh duyệt `screenshots/sd-11/nimbus/v3-ba-moc-duyet.png` | Mốc theo cấp cường hóa giống DDTank. Hình v3 tự thiết kế (lam vành rune, sao tám cánh) | **Thấp** | Giữ. Không phỏng theo `cap1`–`cap3` |
| PL-13 | **Map** | Đền Đỉnh Gió, Tàu Mây trong `art/maps/`. Cầu Vồng (theo map 1021) đã vào `art/archive/` | Map hiện hành là thiết kế riêng | **Thấp** | Khi tạo cấu hình export, loại `archive/`, `art/archive/` khỏi bản build |
| PL-14 | **Chú thích mã và chuỗi dữ liệu** | 141 dòng trong `battle/`, `ui/`, `equipment/` ghi "after DDTank41 …", "like Gunny". Chuỗi `about` trong catalog.json dẫn tên handler DDTank. Test so "Gunny baseline" | Bằng chứng mình làm theo mã rò rỉ. GDScript và JSON đi theo bản build | **TB** | Chuyển phần dẫn nguồn sang `docs/`. Trong mã chỉ giữ lý do thiết kế. Đổi tên test theo số liệu riêng |
| PL-15 | **Tài liệu và repo** | Nhiều trang `docs/` mang tên "gunny", phân tích mã DDTank41. `captures/2026-12-04/vu-khi-gunny41/` có 6 PNG đã commit. `tham-chieu/` không commit ảnh | Phân tích mã rò rỉ nằm cùng repo game | **Thấp** khi repo private | Giữ repo `thanhtungf21/skyline-duel` ở chế độ private. Không đưa `docs/`, `captures/`, `tham-chieu/` vào bản build hay repo công khai. Rà 6 PNG kia là concept tự vẽ hay có ảnh gốc |
| PL-16 | **Tên và quảng bá** | Chưa thấy chữ Gunny/DDTank trong chuỗi hiển thị cho người chơi | — | **Thấp** | Không dùng "Gunny", "DDTank", "như Gunny" trong tên, mô tả cửa hàng ứng dụng, quảng cáo, từ khóa |

## 4. Thứ tự xử lý

1. **PL-1 bộ vũ khí.** Việc lớn nhất, ảnh hưởng catalog, Pow, art, test. Nên chốt danh sách vũ khí Skyline trước khi vẽ thêm vũ khí nào.
2. **PL-6, PL-3, PL-4.** Đổi tên và tự cân lại tỉ lệ. Chủ yếu là số liệu và chuỗi, ít đụng art.
3. **PL-2, PL-8.** Đặt tên đạo cụ riêng, tự cân bảng HP và XP.
4. **PL-14.** Dọn chú thích cùng lúc với các bước trên, mỗi tệp sửa tới đâu dọn tới đó.
5. **PL-9, PL-11.** Rà khi làm UI kit và khi vẽ trang phục mới.
6. **Trước phát hành.** Kiểm PL-10 đã gỡ, cấu hình export loại thư mục tham khảo (PL-13, PL-15), rà PL-16, rồi nhờ luật sư đọc bảng này.

## 5. Quy tắc từ nay

- Tài liệu tham khảo ghi trong `docs/`, không ghi trong mã hay chuỗi dữ liệu.
- Món mới không lấy tên hoặc hình của một món Gunny cụ thể. Brief ghi rõ "học cơ chế, không chép tên, hình, số".
- Số liệu lấy từ Gunny/DDTank chỉ dùng làm mốc so sánh. Số đưa vào game phải qua bước tự cân và ghi lý do.
- Giữ lịch sử concept, brief và duyệt (`captures/`, `screenshots/`, Git) làm bằng chứng tự sáng tác.

## 6. Còn mở

- Kiểm tra repo `thanhtungf21/skyline-duel` đang private hay public.
- Rà hình 11 vũ khí, đạn, nổ hiện có so với sprite Gunny (bảng này mới xét tên, chỉ số và cơ chế).
- Rà 6 PNG trong `captures/2026-12-04/vu-khi-gunny41/`.
- Chọn thị trường phát hành để luật sư rà theo luật nơi đó.
