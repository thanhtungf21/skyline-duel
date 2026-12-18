# SD-11 · MB-23 · C0a · Prompt đã dùng

Dùng ImageGen tích hợp, đầu ra trong suốt. Nguồn ảnh toàn dự án Skyline Duel. Bốn lần tạo ảnh lưu trong `nguon/`: hai toàn thân và hai tờ biến thể đầu.

## Hai bản toàn thân

Ảnh tham chiếu riêng mỗi giới có chính diện `ghep-lai-*.png` ở trái, tóc trước và tóc sau V3 phía trên bên phải, đầu trọc V3 và thân đồ nền NV0d phía dưới. Các tờ SK1 và NV0b v2 được xem riêng để đọc góc và hình chiếu. Ảnh sân Tàu Mây dùng ở bước dựng tờ thu nhỏ.

> Create a new production-quality 2D game character turnaround illustration based entirely on the supplied original project artwork. The reference layout shows the approved full FRONT design at left, isolated front hair, rear hair, bare head and clothing on the right. Rotate that exact design to face screen-right, narrowly visible front chest plane and ONE NEAR EYE only, round cranium, one visible ear, small soft nose and a tapered rounded jaw, cheerful small closed smile. Show one full body standing neutrally, knee and ankle unbent, arms resting loosely down, a small part of the far arm and far foot visible. The near arm hangs close to the side but behind the small gold wing badge so the badge stays readable on the narrow front chest plane. Both shoes point to the right and stay on same horizontal baseline. Show convincing depth in the chest, back, calf, hips. Preserve the head-to-body proportions exactly: from skull crown to chin is H, chin to shoe outsole is 1.71 H. Visible eye amber or teal as specified, palm-sized white area about 23.5 percent H in height, substantial warm dark brown upper lash, one clear reflection, iris brightest lower half. Eyes and brow should preserve the expression in reference, lower face with the source's spare lines. Hair matches the exact swept locks and bright grouped copper highlight shapes of the reference, same chestnut hue. Flat-ish cel-paint with 2–3 color steps, some soft transitions, precise colored thin outlines, simple graphic highlights and warm upper-left light, identical to the reference. Keep peach skin, cream shirt, gold wing badge, teal clothes, cream outsoles. Straight-on orthographic side camera, vertically upright. One isolated complete figure only, roomy margins on all sides, transparent background, no scene, no shadow on floor, no text, no numbers, no typography, no labels, no grid.

### Nam

> Boy: amber irises; exact short, tousled overlapping chestnut locks and copper patches, near ear visible under swept sideburn, layered short nape. Cream T-shirt with dark teal neckline and sleeve cuffs, dark teal shorts, brown belt with rectangular gold buckle visible in perspective, teal lace-up shoes with cream soles.

### Nữ

> Girl: teal irises, near ear visible below the unchanged sweeping asymmetric chestnut fringe, long wavy hair flowing down the back and ending just below the waist like the reference, rolled tips and copper highlight patches. Cream T-shirt with the exact coral neckline and cuffs of the approved reference, teal pleated skirt with cream side seam light, teal lace-up shoes with coral laces and cream soles.

## Biến thể đầu

Mỗi lần dùng một crop từ bản toàn thân ImageGen cùng giới để giữ góc và đặc điểm nhận diện. Hai ô sinh ra cấp hình sọ trọc và nét mi khép.

> Create a clean production model-sheet crop from the supplied original project profile character. Show only TWO aligned floating heads, left BALD with eye OPEN, right the original HAIR with eye CLOSED MID-BLINK. Both face right, both remain identical identity and pose to the supplied crop, exact same cheek, ear, warm brown eyebrow shape, one visible eye socket, tiny upturned nose tip, mouth, chin, eye position and width, skull volume and color. No shirt, no neck, no partial torso. On the left erase all hair including hair behind neck, draw the missing smooth chibi crown and clean rounded nape and keep the visible ear and face as close to original as possible. Peach cel-painted skin tonal gradient, narrow warm brown contour and upper left light. On the right the closed eye is a single dark brown soft lower arc with the ends raised, lashes on back outer edge for girl only. Preserve hair shape and proportions of the supplied profile. Transparent all around and between, no text, no annotation, no backgrounds, no props. Equal large heads centered each in one half of a wide canvas with room around them, no overlapping or touching.

## Dựng tờ

`dung-to.py` dùng Pillow để căn mẫu theo mốc nguồn, chỉnh màu theo mẫu trung vị V3, ghép nét mi lên đúng đầu có tóc, thêm nhãn và đường đo, rồi thu nearest. Bốn ảnh thô do ImageGen xuất nằm trong `nguon/`. Chạy `python3 dung-to.py` từ thư mục bất kỳ nếu ảnh nguồn V3 và ảnh sân còn ở checkout chính.
