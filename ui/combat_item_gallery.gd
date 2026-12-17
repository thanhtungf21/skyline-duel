extends RefCounted
## Read-only gallery of combat item concepts.

const ITEMS := {
	"preview_extra_one": {"name": "Tấn công +1", "effect": "Bắn thêm một phát. Mỗi viên gây 90% sát thương.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/extra_one.png")},
	"preview_extra_two": {"name": "Tấn công +2", "effect": "Bắn thêm hai phát. Mỗi viên gây 60% sát thương.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/extra_two.png")},
	"preview_triple": {"name": "Ba tia", "effect": "Mỗi phát tỏa ba tia, mỗi tia gây 50% sát thương.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/triple.png")},
	"preview_damage_30": {"name": "Sát thương +30%", "effect": "Tăng sát thương cho loạt bắn tiếp theo.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/damage_30.png")},
	"preview_damage_50": {"name": "Sát thương +50%", "effect": "Tăng sát thương cho loạt bắn tiếp theo.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/damage_50.png")},
	"preview_freeze": {"name": "Băng", "effect": "Đạn đóng băng đối thủ, làm mất lượt; bị trúng đạn sẽ tan.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/freeze.png")},
	"preview_teleport": {"name": "Bay", "effect": "Máy bay giấy đưa người bắn tới điểm đáp hợp lệ.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/teleport.png")},
	"preview_guard": {"name": "Khiên", "effect": "Giảm một nửa sát thương nhận vào đến lượt kế tiếp.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/guard.png")},
	"preview_rage": {"name": "Kích nộ", "effect": "Ô túi mua ở Phòng: +50 Nộ ngay, tối đa 100.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/rage.png")},
	"preview_stealth": {"name": "Ẩn thân", "effect": "Ẩn nhân vật trong một số lượt. Cách hiển thị đang thiết kế.", "status": "Đang thiết kế", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/stealth.png")},
	"preview_guided": {"name": "Dẫn đường", "effect": "Đạn điều hướng về mục tiêu trong phạm vi nhất định.", "status": "Đang thiết kế", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/guided.png")},
	"preview_heal": {"name": "Hồi máu", "effect": "Hồi HP cho bản thân. Lượng hồi đang thiết kế.", "status": "Đang thiết kế", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/heal.png")},
	"preview_wind": {"name": "Đổi gió", "effect": "Ô túi mua ở Phòng: đảo hướng gió, giữ nguyên sức gió.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/wind.png")},
	"preview_armor_pierce": {"name": "Xuyên giáp", "effect": "Bỏ qua một phần phòng thủ. Tỷ lệ đang thiết kế.", "status": "Đang thiết kế", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/armor_pierce.png")},
	"preview_damage_10": {"name": "Sát thương +10%", "effect": "Tăng sát thương cho loạt bắn tiếp theo.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/damage_10.png")},
	"preview_damage_20": {"name": "Sát thương +20%", "effect": "Tăng sát thương cho loạt bắn tiếp theo.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/damage_20.png")},
	"preview_damage_40": {"name": "Sát thương +40%", "effect": "Tăng sát thương cho loạt bắn tiếp theo.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/damage_40.png")},
	"preview_group_heal": {"name": "Hồi máu nhóm", "effect": "Hồi HP cho đồng đội. Phạm vi và lượng hồi đang thiết kế cho chế độ đội.", "status": "Đang thiết kế", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/group_heal.png")},
	"preview_group_stealth": {"name": "Ẩn thân nhóm", "effect": "Ẩn các thành viên trong đội. Phạm vi và thời gian đang thiết kế.", "status": "Đang thiết kế", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/group_stealth.png")},
	"preview_nuclear": {"name": "Hạt nhân", "effect": "Đạn nổ rộng gấp 1,75 lần, khoét hố 90 px, có thể làm rơi khỏi sân. 1 lần mỗi trận.", "status": "Có trong trận", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/nuclear.png")},
	"preview_lifesteal": {"name": "Hút máu", "effect": "Dự kiến hồi HP theo sát thương gây ra. Tỷ lệ và cách kích hoạt đang thiết kế.", "status": "Đang thiết kế", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/lifesteal.png")},
	"preview_seal": {"name": "Phong ấn", "effect": "Dự kiến tạm khóa sử dụng đạo cụ. Thời gian và cách hóa giải đang thiết kế.", "status": "Đang thiết kế", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/seal.png")},
	"preview_burn": {"name": "Phỏng", "effect": "Dự kiến gây sát thương theo lượt. Mức sát thương và thời gian đang thiết kế.", "status": "Đang thiết kế", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/burn.png")},
	"preview_angle_lock": {"name": "Khóa góc", "effect": "Dự kiến ngăn đối thủ đổi góc ngắm trong thời gian giới hạn.", "status": "Đang thiết kế", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/angle_lock.png")},
	"preview_weaken": {"name": "Nhược hóa", "effect": "Dự kiến giảm sát thương đối thủ gây ra. Mức giảm và thời gian đang thiết kế.", "status": "Đang thiết kế", "kind": "combat_preview", "group": "battle", "icon": preload("res://art/items/illustrated/weaken.png")},
}


## Whether the item exists in a match today; the rest are design cards (status "Đang thiết kế").
static func in_match(item_id: String) -> bool:
	return ITEMS.get(item_id, {}).get("status", "") == "Có trong trận"
