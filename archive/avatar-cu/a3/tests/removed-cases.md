# Ca test chỉ kiểm món đã lưu trữ (A3)

Các ca dưới đây chỉ kiểm 21 món của đợt A3, nên được gỡ khỏi bộ test đang chạy. Số dòng tính theo commit `3b0b422`. Toàn bộ thay đổi trong `tests/` ở [`tests-changed.diff`](tests-changed.diff). Ca kiểm hành vi chung (món đã lưu trữ còn trong hồ sơ, không mặc được, không bán) được giữ lại và chuyển sang id giả `retired_fixture_*`.

## `tests/wardrobe_gender.gd`, `_check_rule`, dòng 55–56

Không còn Set nữ nào. Luật chỉ một giới mặc được vẫn được kiểm bằng `shirt_nv1_cheerleader` trong `_check_catalog`.

```gdscript
	_check(Catalog.fits("outfit_female_pilot", "female") and not Catalog.fits("outfit_female_pilot", "male"),
		"A female Set fits only the female model")
```

## `tests/avatar_layers.gd`, `_check_authored_profiles`

Dòng 71–72 và 92: vòng lặp áo × mũ × kính × tóc từng chạy với mũ số 2 (mảnh mũ Bưu tá), mảnh mũ Thuyền trưởng, thân số 1 (Áo Chỉ huy) và thân số 2 (Áo Dã ngoại). Nay vòng lặp chỉ chạy với Áo Phi công (thân 0). Mũ số 3 được kiểm bằng `hat_captain` thay cho mảnh mũ Thuyền trưởng.

```gdscript
	var hats := ["", "piece_outfit_male_pilot_hat", "piece_outfit_male_courier_hat",
		"piece_outfit_male_captain_hat", "hat_chieftain", "hat_cloud_cap"]
	var shirts := ["shirt_pilot", "shirt_commander", "shirt_utility"]
```

Dòng 119–120, hai dòng trong bảng `sets` (Set che đầu):

```gdscript
		"outfit_male_captain": {"body": 1, "hat": 3, "hair": 2, "glasses": -1},
		"outfit_male_scout": {"body": 2, "hat": 0, "hair": 0, "glasses": -1},
```

Dòng 140–142:

```gdscript
	_check(StyleB.applies(Rig.new({"outfit": "outfit_male_captain", "hat": "piece_outfit_male_captain_hat"})._profile_look())
		and StyleB.applies(Rig.new({"outfit": "outfit_male_scout"})._profile_look()),
		"The captain and scout bodies with their hats now draw on the B head")
```

## `tests/avatar_layers.gd`, `_check_prone_ground_pose`, dòng 229, và `_check_idle_and_hit`, dòng 305

Một dòng trang phục trong mỗi vòng lặp. Đây là đường vẽ atlas tự dựng trong trận, không món còn giữ nào dùng. Dòng Set Phi công vẫn chạy.

```gdscript
		{"outfit": "outfit_female_courier", "weapon": "weapon_fruit"},
```

## `tests/avatar_layers.gd`, `_check_layers`, dòng 656 và 670

```gdscript
	_check(Catalog.layers("hair_ponytail").has("back"), "The ponytail hangs behind the head")
```

```gdscript
	_check(Catalog.layers("outfit_female_scout").has("back"), "The scout ponytail can move on its own")
```

## `tests/ui_smoke_client.gd`

`_check_complete_armor_and_standard_styles`, dòng 84. Thay bằng ca chung: mọi dòng bán ở mục Trang phục phải là món catalog còn định nghĩa.

```gdscript
	_check(Shop.offer("shirt_commander").is_empty(), "Áo Chỉ huy is no longer sold (Q3)")
```

`_check_lobby`, dòng 814, một vế trong ca mục Trang phục. Thay bằng vế mọi thẻ trong mục đều là món catalog còn định nghĩa.

```gdscript
		and not shop.card_ids.has("glasses_mist"),
```
