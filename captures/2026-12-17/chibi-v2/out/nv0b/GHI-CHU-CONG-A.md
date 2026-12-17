# SD-11 · MB-22 · NV0b — Cổng A · Chờ duyệt

Bộ tranh duyệt mặt B và đồ nền trên nhánh `dev`. Có ba chân dung, ba chính diện có tóc, hai chính diện trọc, bốn đầu ngang, bốn biểu cảm nữ, hai biểu cảm nam và ba tờ dáng trận. Hai ô **khóc, buồn của nam** còn trống. ImageGen tích hợp trả HTTP 429 cho hai ô này, lượt tăng mật độ đầu ngang nam có tóc và lượt làm lại thân trọc nữ theo S2. Chế độ CLI trong skill `imagegen` cần người dùng yêu cầu riêng và có `OPENAI_API_KEY`.

## Tệp duyệt

- [Set gốc nam](set-goc.png) · [Set gốc nữ](set-goc-nu.png)
- [Khung avatar 152 và 76 px](khung-avatar.png) · [Sảnh 960](ghep-sanh-960.png) · [Sảnh 640](ghep-sanh-640.png) · [Túi 960](ghep-tui-960.png) · [Trận 960](ghep-tran-960.png) · [Trận 640](ghep-tran-640.png)
- [Chồng S2 và đầu ngang](chong-khung.png) · [Chồng atlas trận](chong-khung-tran.png) · [Kính](thu-kinh.png) · [Mũ Phi công](thu-mu-phi-cong.png)
- [Khóa phong cách](style-lock-nhan-vat-v2.md) · [Nhật ký prompt](PROMPTS.md) · [Mốc nguồn](moc-nguon.json) · [Số đo sau căn](so-do-set.json) · [Script dựng](dung-to.py)

## Δ sau khi căn

Mốc đọc tay trên raster, đỉnh sọ có tóc ước lượng dưới chân tóc. Δ dương sang phải hoặc xuống dưới. Mốc đường ngang ghi Δy, tâm mắt/cằm/cổ/tai ghi Δx và Δy khi khung có cả hai tọa độ. Giới hạn 0,03H tương đương 17,4 px ở S2 và 22,0 px ở đầu ngang. Căn bằng một hệ số đồng nhất ≤ 1 và tịnh tiến. S2 neo cằm, đầu ngang neo tâm mắt, biểu cảm neo đỉnh sọ và tọa độ x vùng mắt. Số 0 tại mốc neo là kết quả phép căn.

### Ảnh 2–3 · Chính diện S2

| Mẫu | Sọ Δy | Mắt Δx/y | Cằm Δx/y | Vai Δy | Rộng vai Δ | Đáy quần Δy | Đế Δy | Cổ lộ Δ |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Nam phông | +25 | 0/+64 | 0/0 | −31 | −93 | +59 | −80 | −31 |
| Nam ba lỗ | 0 | −1/+58 | 0/0 | −36 | −70 | +77 | −71 | −36 |
| Nữ phông | 0 | +5/+52 | 0/0 | −25 | −113 | +68 | −91 | −25 |
| Nam trọc | +102 | 0/+63 | 0/0 | −30 | −89 | +60 | −80 | −30 |
| Nữ trọc | +105 | −2/+50 | 0/0 | −18 | −241 | +126 | +198 | −18 |

Đơn vị px. [Tờ chồng](chong-khung.png) và [JSON](so-do-set.json) ghi thêm theo H. Tai chính diện ghi hai tọa độ đọc tay trong JSON. Ma-nơ-canh nam trọc phát triển từ mẫu nam áo phông đã sửa tỉ lệ, phần áo và đế gần trùng mốc của mẫu có tóc. Nữ trọc dùng lượt từ chính diện nữ đầu tiên, có thân dài và vai hẹp hơn mẫu nữ S2 đang trình. Cả hai đầu trọc cần nới phần vòm sọ trước khi dùng làm mẫu tóc.

### Ảnh 4–6 · Đầu ngang và biểu cảm

| Mẫu | Sọ Δy | Mắt Δx/y | Cằm Δy | Cổ Δx/y | Tai Δx/y |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nam có tóc | +46 | 0/0 | −90 | +61/−71 | +42/−11 |
| Nữ có tóc | −49 | 0/0 | −49 | +80/−45 | −11/−11 |
| Nam trọc, thường | −2 | 0/0 | −2 | +54/+4 | −5/−12 |
| Nữ trọc, thường | +3 | 0/0 | +3 | +62/+15 | +1/−8 |
| Nam chớp | 0 | −14/+42 | 0 | +54/+6 | −5/−10 |
| Nữ chớp | 0 | −4/+31 | 0 | +12/+13 | +10/−4 |
| Nữ khóc | 0 | −1/+10 | 0 | +19/+14 | +26/+19 |
| Nữ buồn | 0 | −3/+23 | 0 | +21/+13 | −5/−1 |

Đơn vị px. Ở trạng thái nhắm mắt dùng tâm đường mí đọc tay. Các mẫu nữ cùng khung so sánh, vòm sọ, tai và nét tô vẫn dịch nhẹ giữa trạng thái. Khe mắt hai đầu trọc khoảng 201/207 px trên H = 732, tương đương 0,275H nam và 0,283H nữ. Tỉ lệ nam có tóc khoảng 0,257 theo H đọc được 596 px. Nữ có tóc khoảng 0,288 theo H đã căn. Chính diện có tóc khoảng 0,219–0,230 theo H mẫu. Mục tiêu 0,25H còn cần chỉnh theo góc nhìn. Đầu nam có tóc dùng nguồn giữ nguyên mật độ, H nguồn ước khoảng 596 px.

### Ảnh 7 · Bốn dáng trận

Δ là (mép trái, đỉnh hình, mép phải, đường sàn) so với PNG Phi công, đơn vị px. Mốc mắt đánh dấu trên tờ chồng. Script dùng tâm hộp bao theo X và đường sàn theo Y, nên Δ sàn bằng 0 sau căn. Đỉnh hình gồm tóc hoặc mũ. Độ lệch hộp bao dùng để đánh giá bố cục ảnh, các tọa độ mắt, tai, cổ đọc tay nằm trong JSON.

| Mẫu | Quỳ chờ | Bò A | Bò B | Nằm cầm |
| --- | --- | --- | --- | --- |
| Nam phông | −11, −62, +12, 0 | −16, −66, +16, 0 | −8, −72, +8, 0 | −14, −63, +14, 0 |
| Nam ba lỗ | −15, −27, +16, 0 | −6, −38, +6, 0 | +4, −41, −3, 0 | −12, −36, +11, 0 |
| Nữ | −2, −16, +2, 0 | −1, −16, +2, 0 | −1, −17, 0, 0 | −13, −18, +13, 0 |

Atlas có dáng quỳ chờ. Khung `fit/body_ground_0.png` là dáng nằm chờ. `body_hold.png` có thân và hai mảnh tay ở các ô rời. Chưa xác lập phép chồng thân đáng tin cậy giữa concept atlas và bốn khung `fit`. Tờ chồng cho xem bốn khung gốc để đối chiếu và dùng atlas Phi công làm phép kiểm được lặp lại. Dáng trận là paintover nguyên tờ, phần đầu được ImageGen vẽ theo mẫu P4 nên hình tóc và đường mặt có chênh giữa các ô. Thứ tự đủ bốn dáng, phần thân và đường viền còn sai so với chuẩn 2 px.

## Pixel gần đen và hình bóng váy

V tính bằng `max(R,G,B)/255`, mẫu số là số pixel alpha ≥ 128 trên từng ô 2172 × 724 sau căn. Atlas nam ba lỗ có sương alpha rất thấp ở ảnh nguồn, script bỏ alpha < 48 ở bản trình. Phép lọc nằm dưới ngưỡng mẫu số.

| Mẫu | Quỳ chờ | Bò A | Bò B | Nằm cầm |
| --- | ---: | ---: | ---: | ---: |
| Nam phông | 1,087% | 1,572% | 1,648% | 1,543% |
| Nam ba lỗ | 1,415% | 1,784% | 1,773% | 1,607% |
| Nữ | 0,023% | 0,029% | 0,013% | 0,011% |

Cả 12 dáng đạt dưới 3%. Tỉ lệ này đo pixel gần đen trên cả dáng. Tỉ lệ dày nét 2:1 trong khóa phong cách là thông số giao vẽ, chưa đo độc lập trên bản ghép 1080p.

Váy-quần nữ gọn mắt ở hướng quỳ và bò B, váy dồn lên vùng hông ở bò A, nếp váy nhìn giống quần short ở nằm cầm. Đếm điểm mòng két trong đa giác vùng váy đặt bằng tay, ngoài alpha atlas Phi công nở 2 px (lân cận vuông), lần lượt **78 / 1.226 / 9 / 214 pixel**. Bò A lệch nhiều nhất. Cả bốn dáng có pixel vượt biên theo phép kiểm atlas. Kết quả này chưa xác nhận điều kiện 2 px trên canvas `fit`.

## Kính, mũ và ảnh ghép

- Kính tròn áp được lên tâm mắt của hai đầu trọc. Viền trên sát mí nam và chạm mi nữ. Kính Lam cắt mí trên rõ ở cả hai, viền dưới sát đáy tròng. Càng đi ngang tai ở hai mẫu. NV3 cần vẽ lòng kính lớn hơn, nhất là kính Lam, rồi kiểm lại càng sau khi chốt đầu.
- Mũ Phi công có mái nâu vẽ sẵn. Ghép mũ lên đầu trọc vẫn thấy mái mũ và vành qua trán. Tóc nữ có tóc nhô khỏi đỉnh và sau tai; lọn gáy vẫn lộ. Tóc nam được che phần lớn, quanh tai và gáy còn có hai lớp lọn. Khi làm NV3 cần kiểm với lớp chân tóc đội mũ. Tờ này chỉ ghép trực tiếp lớp mũ hiện hành.
- Ở avatar 76 px, tròng hai màu và tóc vẫn đọc được. Giữa hai áo nam, đường áo ba lỗ dễ thấy ở 152 px, khác biệt nhỏ ở 76 px. Ảnh Sảnh/Túi dùng nam áo phông và cùng chiều cao tổng thể với ảnh cũ. Ảnh trận dùng nam quỳ cao 50 px và nữ quỳ cao 42 px ở 960. Ảnh đích chỉ có P1 trong vùng sân, nên P2 đối chứng được trích từ ảnh Cầu Vồng mở màn và đặt cùng vị trí với nữ. Bản 640 thu từ bản 960. Đây là ảnh ghép 2D.

## Trước NV1

Giữ S2 làm mốc cho lượt vẽ theo khung. Hạ đường vai của mẫu xuống khoảng 25–36 px để lộ cổ, mở bề ngang vai thêm khoảng 70–113 px ở mẫu có tóc. Hạ đường đế thêm khoảng 71–91 px đồng thời nâng đáy quần khoảng 59–77 px để chân nhận lại phần chiều dài S2. Đầu trọc cần tăng vòm sọ và chuyển lại mắt lên khoảng 50–64 px. Mẫu nữ trọc cần dùng thân của chính diện nữ mới, vì thân ở bản hiện tại dài qua đường đế 198 px. So lại vai ở mốc giải phẫu trước khi thay thông số S2, vì tay áo và tóc che mốc ở một số mẫu.

## Chờ duyệt

- **Áo nam:** áo phông hay áo ba lỗ.
- **Tóc nữ:** nâu hạt dẻ như mẫu hay vàng mật ong.
- **Tròng và má:** giữ hổ phách cho nam, xanh mòng két cho nữ. Chọn giữ má như mẫu hoặc giảm, nhất là má nữ.
- **Màu đồ nền:** kem trắng, mòng két, san hô và huy hiệu vàng như tờ mẫu, hoặc chọn màu cần đổi.

Bàn giao ảnh và hồ sơ trong `out/nv0b/`. Dừng ở cổng A chờ duyệt. Các phần thiếu và chưa đạt ở trên còn mở trước NV1.
