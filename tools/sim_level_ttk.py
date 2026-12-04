#!/usr/bin/env python3
"""SD-13 LV-5: số phát hạ gục và tỷ lệ chạm trần 30 lượt theo cấp nhân vật.

Theo luật đang chạy trong battle/match_rules.gd và equipment/*.gd:
- HP = HP gốc theo cấp (bảng DDTank, SD-13 L1) + floor(Thủ / 10).
- Sát thương = round(gốc × 1,10^cường hóa) × (1 + Công/1000) × (1 − Thủ/(1000 + Thủ)) × khoảng cách
  × min(hệ số đạo cụ/Pow × chí mạng, 2,5) (SD-11, GM-3, GM-9).
- Thuộc tính vũ khí ×1,20 ở +10/+11 và ×1,56 ở +12 (bảng WOW SD-11). Chỉ tính vũ khí, chưa tính nón áo.
- Thứ tự lượt theo Delay GM-1: 1600 − 1200 × Nhanh/(Nhanh + 1200) + Công/10 + 6 × thể lực tiêu cho đạo cụ.
- Nộ GM-4: +10 mỗi lần bắn, bên bị trúng +1 mỗi 4 HP mất, đầy 100 thì phát kế tiếp dùng Pow của vũ khí.
- Chí mạng GM-9: tỷ lệ 0,75 × May/(800 + May), hệ số 1,5 + 0,3 × May/(800 + May), rút cho từng viên.

Mô hình trúng trừu tượng như tools/sim_stats_balance.py: mỗi loạt trúng với xác suất `acc`, trúng thì
hệ số khoảng cách ngẫu nhiên trong [0,6; 1]. Các viên của +1 trúng hoặc trượt cùng nhau. Mỗi trận bốc
ngẫu nhiên vũ khí cho hai ghế trong chín món, cả hai cùng tầm cường hóa theo cấp. Hết 30 lượt (tính cả
hai bên) thì xử theo % HP còn lại.

Chạy: python3 -I tools/sim_level_ttk.py [--matches N] [--seed S] [--acc A]
"""
import argparse
import json
import math
import pathlib
import random

ROOT = pathlib.Path(__file__).resolve().parent.parent

BASE_HP = [
    500, 600, 700, 800, 900, 1000, 1200, 1300, 1400, 1450,
    1530, 1610, 1690, 1770, 1850, 1970, 2090, 2210, 2330, 2450,
    2620, 2790, 2960, 3130, 3300, 3380, 3460, 3540, 3620, 3700,
    3870, 4040, 4210, 4380, 4550, 4670, 4790, 4910, 5030, 5150,
    5200, 5250, 5300, 5350, 5400, 5450, 5500, 5550, 5600, 5650,
]
FAIR_HP = 1000
DEFENCE_PER_HP = 10
ENHANCE_STEP = 1.10
FALLOFF_MIN = 0.6
MAX_TURNS = 30
DAMAGE_MULT_CAP = 2.5
MAX_STAMINA = 240
STAMINA_AGILITY_STEP = 30
SHOT_RAGE = 10
RAGE_HP_PER_POINT = 4
MAX_RAGE = 100
DELAY_BASE = 1600.0
DELAY_AGILITY_GAIN = 1200.0
DELAY_ATTACK_DIVISOR = 10.0
DELAY_STAMINA_WEIGHT = 6.0

# Đòn bẩy L8, đặt lại trong phần thử đòn bẩy: Công cộng theo cấp, hệ số cường hóa, trần lượt.
LEVER = {"attack_per_level": 0, "enhance_step": ENHANCE_STEP, "max_turns": MAX_TURNS}

# Lựa chọn mỗi lượt: (tên, thể lực, số viên, hệ số mỗi viên, cộng hệ số đạo cụ).
POLICIES = {
    "thường": ("thường", 0, 1, 1.0, 0.0),
    "đạo cụ": ("+1 +50%", 110 + 85, 2, 0.9, 0.5),
}


def tier(level):
    """Tầm cường hóa vũ khí theo cấp, khoảng +1 mỗi 4 cấp (SD-13 mục 2): 1→+0, 20→+5, 50→+12."""
    return min(12, round((level - 1) * 12 / 49))


def load_weapons():
    data = json.loads((ROOT / "equipment" / "catalog.json").read_text(encoding="utf-8"))
    items = [item for group in data["slots"].values() for item in group]
    return [item for item in items if item.get("kind") == "weapon" and "attributes" in item and "combat" in item]


def seat(weapon, level, enhance, fair=False):
    percent = 156 if enhance >= 12 else (120 if enhance >= 10 else 100)
    attrs = {k: math.floor(v * percent / 100) for k, v in weapon["attributes"].items()}
    luck = attrs["luck"]
    share = luck / (800 + luck)
    return {
        "name": weapon["name"],
        "damage": round(weapon["combat"]["damage"] * LEVER["enhance_step"] ** enhance),
        "pow": weapon["combat"].get("pow", 1.2),
        "attack": attrs["attack"] + (0 if fair else LEVER["attack_per_level"] * (level - 1)),
        "defence": attrs["defence"],
        "agility": attrs["agility"],
        "crit": 0.08 + 0.22 * luck / (luck + max(attrs["attack"], 100)),
        "crit_mult": 1.5 + 0.3 * share,
        "hp": FAIR_HP if fair else BASE_HP[level - 1] + attrs["defence"] // DEFENCE_PER_HP,
    }


def plain_hit(att, tgt):
    return att["damage"] * (1 + att["attack"] / 1000) * (1000 / (1000 + tgt["defence"]))


def turn_delay(s, spent):
    agility = s["agility"]
    base = DELAY_BASE - DELAY_AGILITY_GAIN * agility / (agility + DELAY_AGILITY_GAIN)
    return round(base + s["attack"] / DELAY_ATTACK_DIVISOR + DELAY_STAMINA_WEIGHT * spent)


def play(a, b, acc, policy, rng):
    """Trả về (bên thắng hoặc -1 nếu hòa, số lượt, có chạm trần không, số phát của bên thắng)."""
    seats = (a, b)
    hp = [a["hp"], b["hp"]]
    rage = [0, 0]
    shots = [0, 0]
    delay = [0, 0]
    active = (0 if a["agility"] > b["agility"] else 1) if a["agility"] != b["agility"] else rng.randrange(2)
    _, cost, rounds, scale, bonus = POLICIES[policy]
    max_turns = LEVER["max_turns"]
    for turn in range(1, max_turns + 1):
        att, tgt = seats[active], seats[1 - active]
        spent = cost if cost <= MAX_STAMINA + att["agility"] // STAMINA_AGILITY_STEP else 0
        bullets, per, extra = (rounds, scale, bonus) if spent else (1, 1.0, 0.0)
        multiplier = 1.0 + extra
        if rage[active] >= MAX_RAGE:
            multiplier += att["pow"] - 1.0
            rage[active] = 0
        rage[active] = min(MAX_RAGE, rage[active] + SHOT_RAGE)
        shots[active] += 1
        if rng.random() < acc:
            base = plain_hit(att, tgt) * rng.uniform(FALLOFF_MIN, 1.0) * per
            total = 0
            for _ in range(bullets):
                m = multiplier * (att["crit_mult"] if rng.random() < att["crit"] else 1.0)
                total += round(base * min(m, DAMAGE_MULT_CAP))
            lost = min(hp[1 - active], total)
            hp[1 - active] -= lost
            rage[1 - active] = min(MAX_RAGE, rage[1 - active] + lost // RAGE_HP_PER_POINT)
            if hp[1 - active] == 0:
                return active, turn, False, shots[active]
        delay[active] += turn_delay(att, spent)
        other = 1 - active
        active = other if delay[other] <= delay[active] else active
    ra, rb = hp[0] / a["hp"], hp[1] / b["hp"]
    return (0 if ra > rb else 1 if rb > ra else -1), max_turns, True, None


def matchup(weapons, levels, acc, policy, n, seed, fair=False):
    rng = random.Random(seed)
    capped = wins_a = turns = 0
    ko_shots = []
    for _ in range(n):
        a = seat(rng.choice(weapons), levels[0], tier(levels[0]), fair)
        b = seat(rng.choice(weapons), levels[1], tier(levels[1]), fair)
        winner, t, cap, shots = play(a, b, acc, policy, rng)
        turns += t
        capped += cap
        wins_a += winner == 0
        if shots is not None:
            ko_shots.append(shots)
    ko_shots.sort()
    median = ko_shots[len(ko_shots) // 2] if ko_shots else None
    mean = sum(ko_shots) / len(ko_shots) if ko_shots else None
    return {"cap": capped / n, "win_a": wins_a / n, "turns": turns / n, "ko_mean": mean, "ko_median": median}


def direct_hits(weapons, level, fair=False):
    """Số phát thường trúng thẳng để hạ gục, trung bình trên 81 cặp vũ khí cùng cấp, không chí mạng."""
    counts = []
    for wa in weapons:
        for wb in weapons:
            a, b = seat(wa, level, tier(level), fair), seat(wb, level, tier(level), fair)
            counts.append(math.ceil(b["hp"] / round(plain_hit(a, b))))
    return sum(counts) / len(counts), min(counts), max(counts)


def pct(x):
    return f"{x * 100:.1f}%"


def num(x):
    return "—" if x is None else f"{x:.1f}"


def table(headers, rows):
    out = ["| " + " | ".join(headers) + " |", "|" + " ---: |" * len(headers)]
    out += ["| " + " | ".join(str(x) for x in r) + " |" for r in rows]
    return "\n".join(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--matches", type=int, default=20000)
    ap.add_argument("--seed", type=int, default=20261203)
    ap.add_argument("--acc", type=float, default=0.6)
    args = ap.parse_args()
    weapons = load_weapons()
    n, seed, acc = args.matches, args.seed, args.acc

    print(f"## LV-5 · {n} trận mỗi ô, seed {seed}, tỷ lệ trúng {acc:.0%}, trần {MAX_TURNS} lượt cả hai bên\n")
    print("### Phát trúng thẳng để hạ gục (không chí mạng, không đạo cụ, 81 cặp vũ khí)\n")
    rows = []
    for level in (1, 10, 20, 30, 40, 50):
        mean, low, high = direct_hits(weapons, level)
        rows.append([level, f"+{tier(level)}", f"{BASE_HP[level - 1]:,}".replace(",", "."), f"{mean:.1f}", f"{low}–{high}"])
    mean, low, high = direct_hits(weapons, 1, fair=True)
    rows.append(["Công bằng", "+0", "1.000", f"{mean:.1f}", f"{low}–{high}"])
    print(table(["Cấp", "Tầm đồ", "HP gốc", "Trung bình", "Khoảng"], rows))

    for policy in ("thường", "đạo cụ"):
        print(f"\n### Cùng cấp · lựa chọn mỗi lượt: {POLICIES[policy][0]}\n")
        rows = []
        for level in (1, 10, 20, 30, 40, 50):
            r = matchup(weapons, (level, level), acc, policy, n, seed)
            rows.append([level, num(r["ko_mean"]), r["ko_median"] or "—", f"{r['turns']:.1f}", pct(r["cap"])])
        r = matchup(weapons, (1, 1), acc, policy, n, seed, fair=True)
        rows.append(["Công bằng", num(r["ko_mean"]), r["ko_median"] or "—", f"{r['turns']:.1f}", pct(r["cap"])])
        print(table(["Cấp", "Phát của bên hạ gục (TB)", "Trung vị", "Lượt TB", "Chạm trần 30"], rows))

    print("\n### Lệch 5 cấp · bắn thường\n")
    rows = []
    for level in (1, 15, 20, 45):
        r = matchup(weapons, (level, level + 5), acc, "thường", n, seed)
        rows.append([f"{level} – {level + 5}", f"+{tier(level)} / +{tier(level + 5)}", pct(1 - r["win_a"]),
                     num(r["ko_mean"]), pct(r["cap"])])
    print(table(["Kèo", "Tầm đồ", "Cấp cao thắng", "Phát hạ gục TB", "Chạm trần 30"], rows))

    print("\n### Đòn bẩy L8 · cùng cấp · bắn thường · trần / phát hạ gục TB\n")
    variants = [
        ("Hiện tại", {}),
        ("Công +10 mỗi cấp", {"attack_per_level": 10}),
        ("Công +20 mỗi cấp", {"attack_per_level": 20}),
        ("Cường hóa ×1,15 mỗi cấp", {"enhance_step": 1.15}),
        ("Trần 40 lượt", {"max_turns": 40}),
        ("Trần 50 lượt", {"max_turns": 50}),
    ]
    levels = (20, 30, 40, 50)
    rows = []
    for name, change in variants:
        LEVER.update({"attack_per_level": 0, "enhance_step": ENHANCE_STEP, "max_turns": MAX_TURNS}, **change)
        row = [name]
        for level in levels:
            r = matchup(weapons, (level, level), acc, "thường", n, seed)
            row.append(f"{pct(r['cap'])} · {num(r['ko_mean'])}")
        rows.append(row)
    LEVER.update({"attack_per_level": 0, "enhance_step": ENHANCE_STEP, "max_turns": MAX_TURNS})
    print(table(["Phương án"] + [f"Cấp {lv}" for lv in levels], rows))

    print(f"\n### Độ nhạy theo tỷ lệ trúng · cùng cấp · bắn thường\n")
    rows = []
    for level in (1, 20, 50):
        row = [level]
        for a in (0.45, 0.6, 0.75):
            row.append(pct(matchup(weapons, (level, level), a, "thường", n, seed)["cap"]))
        rows.append(row)
    print(table(["Cấp", "Trần · trúng 45%", "Trần · trúng 60%", "Trần · trúng 75%"], rows))


if __name__ == "__main__":
    main()
