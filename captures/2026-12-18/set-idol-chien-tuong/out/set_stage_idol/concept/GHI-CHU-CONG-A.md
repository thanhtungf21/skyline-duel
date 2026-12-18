# SD-11 · Set Idol Sân Khấu · Cổng A

`set_stage_idol` · Avatar chính diện · Thiết kế trên NV0e V3 nữ, dùng cùng các lớp trên khung nam. Trạng thái chờ duyệt concept.

## Các tờ duyệt

| Tờ | Nội dung |
| --- | --- |
| [ghép nữ](ghep-nu.png) · [ghép nam](ghep-nam.png) | Phương án cầm micro. Chồng 1:1 theo thứ tự đầu sau → áo → đầu, mặt, mắt, mày NV0e V3 → đầu trước. |
| [hai phương án](dao-cu.png) | 1. Tay trái theo người xem cầm micro, tay kia chống hông. 2. Cùng tay chỉ lên trời, tay kia chống hông. Headset có micro cài má ở cả hai dáng. |
| [so bộ mặc định](so-voi-bo-mac-dinh.png) | Idol và bộ mặc định trên cả hai khung, cùng cỡ và cùng đế. |
| [hộp và neo](hop-va-neo.png) | Chồng ba mặt nạ alpha ≥128, có hình bóng từng lớp bên phải. Hộp Áo, vùng đầu, ổ cổ, đường đế và cửa sổ mắt nam/nữ. |
| [thu nhỏ](thu-nho.png) | Lấy mẫu nearest ở 1/12 và 1/18 trên nền xám, cạnh hai bộ mặc định. |
| [đầu sau](dau-sau.png) · [áo](ao.png) · [đầu trước](dau-truoc.png) · [mặt nạ tóc](mat-na-toc.png) | PNG 1200 × 1800. Ba lớp hình là phương án 1; alpha mặt nạ bằng 0 trên hợp hai bộ tóc nền và 255 ở phần còn lại. |
| [prompt](../../PROMPTS.md) · [script dựng tờ](dung-concept.py) | ImageGen phác dáng cầm micro. Đường vẽ của concept được dựng lại ở tọa độ V3, sau đó ghép các lớp mặt gốc và xuất tờ bằng PIL. |

## Khớp và vùng lấn

- Ba lớp RGBA trong suốt. Kiểm alpha và RGB cạnh hình, không có viền xanh. Đế của cả hai dáng ở **y1560** tại alpha ≥128.
- Cả hai đầu dùng đúng pixel nguồn và đúng màu tròng V3. Lớp trước có **0 pixel alpha khác 0** trong bốn cửa sổ mắt. So pixel mặt đặc trong các cửa sổ mắt với bản đầu nguồn, khớp đúng RGBA. Cổ nối qua ổ (600, 751), nằm sau cằm 34 px trên nữ và 35 px trên nam, đo dọc x600.
- Tóc sau xuống ngang eo, nằm sau thân. Mái lệch phủ trán, vòng headset qua đỉnh, chụp tai bên phải và cần micro đi dưới mắt tới góc miệng. Lọn phải đè mép vai trước. Dải tóc mai hai bên đi sát ngoài cửa sổ mắt.
- Lớp Áo có 12.280 pixel alpha ≥128 trong vùng đầu ở phương án 1, gồm phần cổ ẩn và phần micro/tay cầm nằm cạnh má bên trái. Ở phương án 2, đầu ngón chỉ lấn vùng đầu phía trái, cách cửa sổ mắt. Set được phép lấn vùng đầu.
- Mốc vai và chân lấy theo khung nữ. Chiều dài đốt đo theo tâm khớp dùng khi vẽ, không dọc theo mép vải.

| Đốt | Chuẩn nữ (px) | Đo trên concept (px) |
| --- | ---: | ---: |
| Vai → khuỷu | 166 | tay giơ 165,5 · tay hông 166,1 |
| Khuỷu → cổ tay | 157 | tay giơ 157,0 · tay hông 156,8 |
| Hông → gối | 203 | trái 203,0 · phải 203,0 |
| Gối → cổ chân | 147 | trái 146,1 · phải 147,1 |

## Đo nét

`python3 tools/measure_line_width.py`, bước quét mặc định 10 px. Số trong ngoặc là tứ phân vị, đơn vị px.

| PNG | Viền đầu, y < 720 | Viền thân, y < 1140 | Viền chân | Nét trong |
| --- | ---: | ---: | ---: | ---: |
| Ghép nữ | 12 (9–16,5) | 8 (5–10) | 8 (8–9) | 7 (5–9) |
| Ghép nam | 12 (9–16,5) | 8 (5–10) | 8 (8–9) | 7 (5–9) |
| Đầu sau | 9 (9–10) | 9 (9–10) | — | 6 (5–6) |
| Đầu trước | 9,5 (9–14) | 10 (9–11) | — | 6 (5–8) |
| Áo | 9 (8–10) | 7 (5–9) | 8 (8–9) | 7 (4,5–8) |

Viền vùng đầu của bản ghép dày hơn mép trên của dải 8–11 px một pixel, trong dung sai ±2 px. Cả hai lớp tóc riêng nằm trong dải. Hàng y < 720 của Áo đo đoạn cổ và phần đạo cụ lấn đầu.

## Duyệt

- Chọn **1 · Cầm micro** hoặc **2 · Chỉ tay lên trời**. Mình nghiêng về 1 vì đầu micro bạc tách rõ khỏi tóc ở 640.
- Chốt ba mảng trắng ngà, than và bạch kim ánh tím, với bạc và vàng làm điểm nhấn. Kim sa là mảng bạc lớn trên ve áo, dạng mặt cắt. Ở 640 vẫn đọc được tóc sáng, chụp tai và áo trắng vai độn. Cần micro cài má, viền vàng và các mặt cắt thu lại thành nét phụ.
- Gợi ý nhận diện cho tranh trận sau này là mái bạch kim, headset và vai áo trắng. Tờ hiện tại chỉ là concept avatar.

Dừng ở Cổng A của Idol. Điểm tiếp tục là duyệt dáng, màu và chi tiết trong tờ trên.

## Kết quả duyệt (2026-12-18)

- **Đã duyệt Cổng A: phương án 1 · Cầm micro**, giữ bảng màu và chi tiết như tờ.
- Theo cơ chế Set đã chốt sau đó, Idol là một hình trọn không đổi theo giới: nguồn cổng B là [ghép nữ](ghep-nu.png) (RGBA chưa nén). [Ghép nam](ghep-nam.png) chỉ còn để tham khảo.
- Cổng B chưa làm. Giao Codex bằng [PROMPT-CODEX-IDOL-CONG-B.md](../../../PROMPT-CODEX-IDOL-CONG-B.md).
