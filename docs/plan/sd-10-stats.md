# SD-10: Chỉ số nhân vật theo hướng Gunny

> **Trạng thái: phân tích, chờ chốt.** Chưa có thay đổi mã. Trang này mở rộng [mục 6 của đề xuất SD-08 đến SD-10](sd-08-gunny-core-systems.md#6-sd-10--chỉ-số-nhân-vật): cơ chế từng chỉ số trong Gunny/DDTank, cách đưa vào Skyline Duel và luồng xử lý trong lớp luật. Các câu hỏi chốt vẫn nằm ở [bảng G1–G16](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt), trang này thêm G17–G20.

## Nguồn và độ tin cậy

Gunny là bản Việt hóa của DDTank (弹弹堂). VNG không công bố công thức. Công thức dưới đây lấy từ mã máy chủ giả lập DDTank lưu hành trong cộng đồng (hàm tính sát thương của lớp `Living`), ghi lại theo trí nhớ, **chưa đối chiếu được bản gốc** (CXM). Các mốc diễn đàn [S2]–[S7] theo [danh sách nguồn](../design/gameplay-review-1v1.md#nguồn). Dùng các công thức làm hình dạng đường cong, không coi là bản sao số liệu Gunny. Mọi hằng số cần mô phỏng và chơi thử.

## 1. Cơ chế trong Gunny

### Sáu chỉ số chia hai nhóm

| Nhóm | Chỉ số | Nguồn chính | Vai trò |
| --- | --- | --- | --- |
| Chỉ số nền của trang bị | **Sát thương** | Vũ khí | Sát thương gốc của một phát trúng thẳng |
| | **Hộ giáp** | Mũ, áo | Giảm sát thương nhận theo tỷ lệ |
| Thuộc tính nhân vật | **Tấn công** | Châu báu, thời trang, thú cưng, cường hóa | Nhân sát thương theo phần trăm |
| | **Phòng thủ** | như trên | Giảm sát thương nhận, cộng HP |
| | **Nhanh nhẹn** | như trên | Thể lực mỗi lượt, đi trước, Delay thấp hơn |
| | **May mắn** | như trên | Chí mạng, xuyên Phòng thủ của đối thủ |

Hộ giáp và Phòng thủ đều giảm sát thương nhưng là **hai lớp riêng**, nhân nối tiếp nhau. May mắn của người bắn chỉ trừ vào Phòng thủ, không trừ Hộ giáp.

### Công thức sát thương (CXM)

```
sát_thương = Sát_thương_vũ_khí
           × (1 + Tấn_công × 0,001)
           × (1 − giảm)
           × hệ_số_trong_trận        # đạo cụ +%, Tất Sát, hệ số viên đạn, khoảng cách

giảm_HG = 0,95 × HG / (500 + HG)          # HG = Hộ giáp mục tiêu (DDTank còn trừ 3 × cấp)
pt      = max(0, Phòng_thủ_mục_tiêu − May_mắn_người_bắn)
giảm_PT = 0,95 × pt / (600 + pt)
giảm    = giảm_HG + giảm_PT − giảm_HG × giảm_PT   # gộp kiểu xác suất, không cộng thẳng
```

Đặc điểm:

- **Tấn công tuyến tính**: mỗi 100 điểm thêm 10% sát thương, không giảm dần.
- **Hộ giáp và Phòng thủ giảm dần**: dạng `x / (K + x)`, trần 95% mỗi lớp. Điểm đầu giá trị nhất. Hộ giáp 500 hay Phòng thủ 600 mới giảm 47,5%.
- **Gộp hai lớp** bằng `1 − (1 − a)(1 − b)` nên tổng không bao giờ vượt 1.
- **May mắn khắc Phòng thủ** nên đội hình dồn Phòng thủ bị khắc bởi đối thủ dồn May mắn.

### May mắn và chí mạng (CXM)

```
tỷ_lệ_chí_mạng (%) = 75 × May_mắn / (800 + May_mắn)        # trần 75%
cộng_thêm          = (0,5 + May_mắn × 0,0003) × sát_thương  # cộng sau khi đã giảm
```

| May mắn | Tỷ lệ chí mạng | Chí mạng cộng thêm |
| --- | --- | --- |
| 0 | 0% | — |
| 100 | 8,3% | +53% |
| 300 | 20,5% | +59% |
| 600 | 32,1% | +68% |

Chí mạng là nguồn ngẫu nhiên duy nhất trong công thức sát thương của Gunny.

### Nhanh nhẹn

| Tác dụng | Công thức | Nguồn |
| --- | --- | --- |
| Thể lực mỗi lượt | `240 + floor(Nhanh_nhẹn / 30)` | [S3], [S4], [S6] |
| Người đi trước | Nhanh nhẹn cao hơn đi trước | [S2] |
| Delay mỗi phát | `1600 − 1200 × NN / (NN + 1200)` (đơn vị Delay của DDTank), Tấn công cộng thêm `Tấn_công / 10` | Mã giả lập, CXM. [S4], [S7] ghi Tấn công tăng Delay |

Delay mỗi phát đi từ 1600 (Nhanh nhẹn 0) xuống tiệm cận 400. Tấn công tăng Delay là cái giá của việc dồn công: đánh đau hơn nhưng đi chậm hơn.

### HP

HP gốc theo cấp, cộng từ trang bị và Phòng thủ. Hai nguồn cho 1 HP mỗi 7 hoặc mỗi 10 Phòng thủ [S4], [S7] (CXM).

## 2. Ánh xạ vào Skyline Duel

### Hằng số hiện có ứng với chỉ số nào

| Chỉ số Gunny | Trong `battle/match_rules.gd` hiện tại | Khi có chỉ số |
| --- | --- | --- |
| Sát thương | `BASE_DAMAGE = 220` | `stats.damage`, mặc định 220. Sau này lấy theo vũ khí |
| Hộ giáp | Không có | `stats.armor`, mặc định 0 |
| Tấn công | Không có | `stats.attack`, mặc định 0 |
| Phòng thủ | Không có | `stats.defence`, mặc định 0 |
| Nhanh nhẹn | `MAX_STAMINA = 240` | `stats.agility`, mặc định 0 → thể lực 240 |
| May mắn | Không có | `stats.luck`, mặc định 0 → không chí mạng |
| HP | `MAX_HP = 1000` | `1000 + stats.hp_bonus + floor(defence / HP_PER_DEFENCE)` |

**Bất biến chính:** với bộ chỉ số mặc định, mọi phép tính ra đúng số hiện tại. `tests/match_rules_items.gd` và `tests/ui_smoke.gd` phải đạt mà không sửa số.

### Hằng số đề xuất

| Hằng số | Giá trị thử | Ghi chú |
| --- | --- | --- |
| `ATTACK_PER_POINT` | 0,001 | Như DDTank |
| `ARMOR_K` | 500 | Như DDTank, bỏ phần trừ theo cấp vì Skyline chưa có cấp |
| `DEFENCE_K` | 600 | Như DDTank |
| `MITIGATION_CAP` | 0,95 | Trần mỗi lớp |
| `CRIT_CAP`, `CRIT_K` | 75%, 800 | |
| `CRIT_BONUS_BASE`, `CRIT_BONUS_PER_LUCK` | 0,5, 0,0003 | |
| `AGILITY_PER_STAMINA` | 30 | |
| `HP_PER_DEFENCE` | 10 | Chọn số an toàn hơn trong hai nguồn |
| Delay theo Nhanh nhẹn | `SHOT_DELAY × (1 − 0,75 × NN / (NN + 1200))` | Thu nhỏ đường cong DDTank về `SHOT_DELAY = 110` của SD-08. NN 0 → 110, 300 → 94, 600 → 82, 1200 → 69 |

### Ví dụ với hằng số thử

Trúng thẳng, không đạo cụ.

| Người bắn | Mục tiêu | Giảm HG / PT | Sát thương |
| --- | --- | --- | --- |
| Mặc định | Mặc định | 0 / 0 | **220** (giữ số hiện tại) |
| Tấn công 300 | Mặc định | 0 / 0 | 286 |
| Mặc định | Hộ giáp 200 | 27,1% / 0 | 160 |
| Mặc định | Phòng thủ 300 | 0 / 31,7% | 150 |
| May mắn 100 | Phòng thủ 300 | 0 / 23,7% | 168 |
| Tấn công 300, May mắn 100 | Hộ giáp 200, Phòng thủ 300 | 27,1% / 23,7% | 159 (chí mạng 8,3%: +84) |
| Như trên, Sát thương 260 | như trên | như trên | 188 |

Hai bên cùng đồ "công" hoặc cùng đồ "thủ" thì số phát để hạ nhau thay đổi. Mục tiêu 4–6 phát ([G12](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt)) phải kiểm bằng mô phỏng cho từng bộ chỉ số mẫu.

## 3. Logic xử lý

### Cấu trúc dữ liệu

Tạo `battle/fighter_stats.gd` là lớp thuần (`RefCounted`), không phụ thuộc giao diện, âm thanh hay mạng, để chạy được trên máy chủ:

```gdscript
class_name FighterStats extends RefCounted

var damage := 220      # Sát thương (vũ khí)
var armor := 0         # Hộ giáp
var attack := 0        # Tấn công
var defence := 0       # Phòng thủ
var agility := 0       # Nhanh nhẹn
var luck := 0          # May mắn
var hp_bonus := 0

func max_hp() -> int:
	return 1000 + hp_bonus + floori(defence / 10.0)

func stamina() -> int:
	return 240 + floori(agility / 30.0)

func to_dict() -> Dictionary: ...
static func from_dict(data: Dictionary) -> FighterStats: ...
```

Các hàm công thức đặt cạnh đó dưới dạng `static func` để kiểm thử riêng từng chỉ số:

```gdscript
static func attack_scale(attacker: FighterStats) -> float:
	return 1.0 + attacker.attack * 0.001

static func mitigation(attacker: FighterStats, target: FighterStats) -> float:
	var a := 0.95 * target.armor / (500.0 + target.armor)
	var pt := maxi(0, target.defence - attacker.luck)
	var d := 0.95 * pt / (600.0 + pt)
	return a + d - a * d

static func crit_chance(attacker: FighterStats) -> float:
	return 0.75 * attacker.luck / (800.0 + attacker.luck)

static func crit_bonus(attacker: FighterStats) -> float:
	return 0.5 + attacker.luck * 0.0003
```

`MatchRules._init` nhận thêm `stats: Array[FighterStats]` (mặc định hai bộ mặc định). `health`, `stamina` khởi tạo từ `max_hp()` và `stamina()` thay cho `MAX_HP`, `MAX_STAMINA`. Mọi chỗ đang đặt lại `stamina[active] = MAX_STAMINA` đổi thành `stats[active].stamina()`. HUD đọc giới hạn từ lớp luật thay vì hằng số.

### Thứ tự tính trong `_apply_blast`

Giữ đúng thứ tự để kiểm thử và máy chủ cho cùng kết quả:

```
với mỗi người index trong vùng nổ:
  1. gốc     = stats[active].damage × scale × falloff(point, index)
  2. nếu index ≠ active (trúng đối thủ):
       gốc ×= attack_scale(stats[active])
       gốc ×= BOOST nếu Tăng sát thương, × RAGE nếu Nộ
       gốc ×= 1 − mitigation(stats[active], stats[index])
     nếu index = active (tự trúng): không nhân Tấn công, đạo cụ hay Nộ.
       Áp giảm của chính mình (mitigation(stats mặc định, stats[index]))     # G19
  3. gốc ×= GUARD_MULTIPLIER nếu mục tiêu đang Khiên
  4. chí mạng (chỉ khi index ≠ active và gốc > 0):
       nếu crit_roll() < crit_chance(stats[active]): gốc += gốc × crit_bonus(...)
  5. mất = mini(health[index], roundi(gốc))
  6. ghi sự kiện blast kèm "crit": [bool, bool] để HUD hiện "Chí mạng"
```

Với chỉ số mặc định: bước 2 nhân 1 và trừ 0, bước 4 không bao giờ xảy ra, nên số ra như hiện nay.

### Ngẫu nhiên tất định cho chí mạng

`_rng` hiện dùng cho gió. Nếu chí mạng rút từ cùng `_rng`, một phát chí mạng làm lệch toàn bộ chuỗi gió sau đó và phát lại sẽ khác khi đổi chỉ số. Đề xuất:

- Tạo `_crit_rng` riêng, seed từ `hash([seed_trận, "crit"])`.
- Mỗi viên đạn trúng đối thủ rút đúng **một** số, kể cả khi tỷ lệ là 0, để chuỗi không phụ thuộc chỉ số. Hoặc seed theo `hash([seed_trận, turn, chỉ_số_viên])` để mỗi viên độc lập hoàn toàn.
- Máy chủ (SD-06) rút số, máy khách chỉ nhận kết quả trong sự kiện.

### Nhanh nhẹn trong vòng lượt (nối với SD-08)

```
đầu trận:
  người đi trước = Nhanh nhẹn cao hơn; bằng nhau thì bốc thăm theo seed
sau mỗi lượt của người p:
  delay[p] += shot_delay(stats[p]) + k × thể_lực_đã_tiêu + (tùy chọn) attack / ATTACK_DELAY_DIV
shot_delay(s) = roundi(SHOT_DELAY × (1 − 0,75 × s.agility / (s.agility + 1200)))
```

Nếu SD-08 chưa làm, Nhanh nhẹn chỉ tác động thể lực và người đi trước.

### Chế độ Công bằng (F3)

Phòng bằng mã có công tắc **Chỉ số thật / Công bằng**, mặc định Công bằng ([G11](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt)). Công bằng thay cả hai bộ bằng bộ mặc định ngay khi tạo `MatchRules`, nên lớp luật chỉ có một đường tính.

### Chỗ chỉ số đến từ đâu

| Giai đoạn | Nguồn |
| --- | --- |
| SD-10 | 3 bộ mẫu cố định trong mã: Cân bằng, Công, Nhanh. Chọn trong phòng 1v1 và phòng tập |
| SD-06 | Máy chủ gán bộ chỉ số vào cấu hình trận. Máy khách không gửi chỉ số, chỉ gửi lựa chọn bộ mẫu |
| Sau SD-06 | Trang bị và nâng cấp cộng dồn thành `FighterStats`, máy chủ tính |

## 4. Bộ chỉ số mẫu

Tổng điểm thuộc tính và Hộ giáp bằng 700 ở cả ba bộ để so sánh. Giá trị là điểm khởi đầu cho mô phỏng.

| Bộ | Sát thương | Hộ giáp | Tấn công | Phòng thủ | Nhanh nhẹn | May mắn |
| --- | --- | --- | --- | --- | --- | --- |
| Mặc định | 220 | 0 | 0 | 0 | 0 | 0 |
| Cân bằng | 220 | 100 | 150 | 150 | 150 | 150 |
| Công | 220 | 50 | 300 | 50 | 50 | 250 |
| Nhanh | 220 | 100 | 100 | 100 | 350 | 50 |

## 5. Kiểm thử

Thêm `tests/match_rules_stats.gd`:

- Bộ mặc định cho 220 khi trúng thẳng, thể lực 240, HP 1000, không chí mạng qua 1000 phát.
- Mỗi hàm công thức: các ca trong bảng ví dụ mục 2, cận 0 và cận trần 95%.
- May mắn lớn hơn Phòng thủ không làm giảm âm.
- Tự trúng không nhân Tấn công hay chí mạng.
- Cùng seed, cùng chỉ số, cùng chuỗi lệnh cho cùng chuỗi chí mạng, gió và HP. Đổi May mắn không đổi chuỗi gió.
- Chế độ Công bằng cho kết quả giống bộ mặc định.
- Nhanh nhẹn đổi thể lực và người đi trước.

## 6. Câu hỏi bổ sung

| Mã | Câu hỏi | Phương án | Khuyến nghị | Chốt |
| --- | --- | --- | --- | --- |
| G17 | Tách Hộ giáp khỏi Phòng thủ | Hai lớp như Gunny / gộp một chỉ số | Hai lớp, vì May mắn chỉ xuyên Phòng thủ tạo thế khắc chế | |
| G18 | Chí mạng (May mắn) | Như Gunny có ngẫu nhiên / hoãn ([G10](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt)) / May mắn chỉ xuyên Phòng thủ, không chí mạng | Làm khung và công thức, bật chí mạng sau chơi thử 2. Trước đó May mắn chỉ xuyên Phòng thủ | |
| G19 | Tự trúng có được giảm theo Hộ giáp, Phòng thủ của mình không | Có / không | Có, kèm sàn 1 HP ([G14](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt)) | |
| G20 | Tấn công tăng Delay | Có (`Tấn công / 10` thu nhỏ theo thang 110) / không | Chờ dữ liệu SD-08, xếp vào [G3](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt) | |
