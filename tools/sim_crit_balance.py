#!/usr/bin/env python3
"""Mô phỏng cân bằng bạo kích cho SD-11 (docs/plan/sd-11-equipment.md).

Dùng mô hình trừu tượng của tools/sim_stats_balance.py ở phạm vi luật đã duyệt: mỗi loạt
trúng với xác suất `acc`, hệ số khoảng cách ngẫu nhiên trong [0,6; 1], các viên của +1/+2 trúng
hoặc trượt cùng nhau. Sát thương `220 × (1 + ATK/1000) × 1000/(1000 + DEF)`, Delay
`110 + 0,5 × thể lực`, Nộ ×1,2, tối đa 30 lượt rồi so % HP. Không mô phỏng quỹ đạo, gió, địa hình.

Luật bạo kích đề xuất (Lớp 1): tỷ lệ `0,75 × L / (800 + L)`, May mắn tối đa 800 theo bộ luật,
hệ số `1,5 + 0,3 × L / (800 + L)`, trần tích Tăng sát thương × Nộ × bạo kích ×2,0, không Kháng bạo.

Các cách rút được so sánh:
  none     — không có bạo kích
  random   — mỗi viên rút độc lập
  prd      — PRD kiểu Dota: xác suất C × n, về bậc 1 sau bạo kích, chạm 100% sau khoảng 1/C lần
  prd_cap  — PRD có trần (đề xuất): xác suất min(PRD_CAP, C × n), không bao giờ chắc chắn
  meter    — tích bạo tất định: cộng tỷ lệ mỗi viên trúng, đầy 1 thì bạo kích
  aim      — bạo kích nhờ ngắm chuẩn (Lớp 2): cả loạt bạo kích khi hệ số khoảng cách thuộc nhóm
             gần tâm nhất có xác suất p. Mô hình không phân biệt độ chính xác giữa hai người nên
             chỉ kiểm tra được mức trung bình, không đo được phần thưởng kỹ năng.
Hai bản PRD mở trận ở bậc n ≈ p / C để phát đầu có tỷ lệ gần danh nghĩa.

Chạy: python3 -I tools/sim_crit_balance.py [--matches N] [--seed S]
"""
import argparse
import random

BASE_DAMAGE = 220.0
FALLOFF_MIN = 0.6
MAX_TURNS = 30
RAGE_MULTIPLIER = 1.2
RAGE_HP_PER_POINT = 4
DELAY_BASE = 110
DELAY_K = 0.5

LUCK_CAP = 800
CRIT_CAP = 0.75
CRIT_K = 800.0
CRIT_BASE = 0.5
CRIT_EXTRA = 0.3
PRD_CAP = 0.85
DAMAGE_MULT_CAP = 2.0

# (thể lực, số viên, hệ số mỗi viên) theo SD-07
POLICIES = {"thường": (0, 1, 1.0), "+1": (70, 2, 0.9), "+2": (130, 3, 0.6)}
MODES = ("none", "random", "prd", "prd_cap", "meter", "aim")


def clamp_luck(luck):
    return max(0, min(LUCK_CAP, luck))


def crit_chance(luck):
    l = clamp_luck(luck)
    return CRIT_CAP * l / (CRIT_K + l)


def crit_bonus(luck):
    """Phần cộng thêm giảm dần: 0,5 + 0,3 × L / (800 + L). May mắn 400 cho +60%, tối đa +80%."""
    l = clamp_luck(luck)
    return CRIT_BASE + CRIT_EXTRA * l / (CRIT_K + l)


def linear_bonus(luck):
    """Hệ số tuyến tính của bản đề xuất trước, chỉ dùng để so sánh."""
    return 0.5 + 0.0003 * luck


def prd_constant(p, cap=1.0):
    """Tìm C sao cho chuỗi P(n) = min(cap, C × n) có tỷ lệ trung bình bằng p."""
    if p <= 0:
        return 0.0
    lo, hi = 0.0, p
    for _ in range(60):
        c = (lo + hi) / 2
        expected, survive, n = 0.0, 1.0, 1
        while survive > 1e-12 and n < 100000:
            q = min(cap, c * n)
            expected += n * survive * q
            survive *= 1 - q
            n += 1
        if 1 / expected > p:
            hi = c
        else:
            lo = c
    return (lo + hi) / 2


class CritState:
    def __init__(self, mode, chance):
        self.mode = mode
        self.chance = chance
        self.cap = PRD_CAP if mode == "prd_cap" else 1.0
        self.c = prd_constant(chance, self.cap) if mode in ("prd", "prd_cap") else 0.0
        self.n = max(1, round(chance / self.c)) if self.c else 1
        self.meter = 0.0

    def roll(self, rng):
        if self.chance <= 0 or self.mode == "none":
            return False
        if self.mode == "random":
            return rng.random() < self.chance
        if self.mode in ("prd", "prd_cap"):
            if rng.random() < min(self.cap, self.c * self.n):
                self.n = 1
                return True
            self.n += 1
            return False
        if self.mode == "meter":
            self.meter += self.chance
            if self.meter >= 1.0:
                self.meter -= 1.0
                return True
            return False
        return False


def fighter(attack=0, defence=0, agility=0, max_hp=1000, luck=0):
    return dict(attack=attack, defence=defence, agility=agility, max_hp=max_hp, luck=luck)


def volley_damage(att, tgt, scale, rounds, fall, rage, state, rng):
    base = BASE_DAMAGE * fall * scale * (1 + att["attack"] / 1000) * 1000 / (1000 + tgt["defence"])
    crit_mult = 1 + crit_bonus(att["luck"])
    # Ngắm chuẩn: nhóm hệ số khoảng cách cao nhất có xác suất p trong phân bố đều [0,6; 1].
    aim_crit = state.mode == "aim" and state.chance > 0 and fall >= 1 - (1 - FALLOFF_MIN) * state.chance
    total = 0
    for _ in range(rounds):
        crit = aim_crit if state.mode == "aim" else state.roll(rng)
        mult = min(rage * (crit_mult if crit else 1.0), DAMAGE_MULT_CAP)
        total += round(base * mult)
    return total


def play(a, b, acc, rng, mode, policies=(("thường",), ("thường",))):
    stats = (a, b)
    hp = [a["max_hp"], b["max_hp"]]
    full = list(hp)
    states = [CritState(mode, crit_chance(stats[i]["luck"])) for i in (0, 1)]
    delay = [0, 0]
    rage = [0, 0]
    if a["agility"] != b["agility"]:
        active = 0 if a["agility"] > b["agility"] else 1
    else:
        active = rng.randrange(2)
    for _ in range(MAX_TURNS):
        att, tgt = stats[active], stats[1 - active]
        cost, rounds, scale = POLICIES["thường"]
        for name in policies[active]:
            if POLICIES[name][0] <= 240 + att["agility"] // 30:
                cost, rounds, scale = POLICIES[name]
                break
        rage_scale = 1.0
        if rage[active] >= 100:
            rage_scale = RAGE_MULTIPLIER
            rage[active] = 0
        rage[active] = min(100, rage[active] + 5)
        if rng.random() < acc[active]:
            fall = rng.uniform(FALLOFF_MIN, 1.0)
            total = volley_damage(att, tgt, scale, rounds, fall, rage_scale, states[active], rng)
            lost = min(hp[1 - active], total)
            hp[1 - active] -= lost
            rage[1 - active] = min(100, rage[1 - active] + lost // RAGE_HP_PER_POINT)
            if hp[1 - active] == 0:
                return active
        delay[active] += DELAY_BASE + round(DELAY_K * cost)
        other = 1 - active
        active = other if delay[other] <= delay[active] else active
        low = min(delay)
        delay = [d - low for d in delay]
    ra, rb = hp[0] / full[0], hp[1] / full[1]
    return 0 if ra > rb else 1 if rb > ra else -1


def win_rate(a, b, acc, mode, n, seed, **kw):
    rng = random.Random(seed)
    score = 0.0
    for _ in range(n):
        w = play(a, b, acc, rng, mode, **kw)
        score += 1.0 if w == 0 else 0.5 if w == -1 else 0.0
    return score / n


def hits_to_kill(att, tgt, mode, n, seed):
    """Số phát thường trúng thẳng (không Nộ) để hạ mục tiêu. Với bản ngắm chuẩn, trúng thẳng nằm
    trong vùng gần tâm nên luôn bạo kích."""
    rng = random.Random(seed)
    counts = {}
    for _ in range(n):
        state = CritState(mode, crit_chance(att["luck"]))
        hp, hits = tgt["max_hp"], 0
        while hp > 0:
            if mode == "aim":
                hp -= round(BASE_DAMAGE * (1 + crit_bonus(att["luck"])))
            else:
                hp -= volley_damage(att, tgt, 1.0, 1, 1.0, 1.0, state, rng)
            hits += 1
        counts[hits] = counts.get(hits, 0) + 1
    return counts


def streaks(mode, chance, rolls, seed):
    """Tỷ lệ chuỗi dài không bạo kích và chuỗi bạo kích liền nhau trên một dãy lần rút."""
    rng = random.Random(seed)
    state = CritState(mode, chance)
    dry = longest = run = 0
    pairs = 0
    last = False
    for _ in range(rolls):
        crit = rng.random() < chance if mode == "aim" else state.roll(rng)
        if crit:
            pairs += last
            run = 0
        else:
            run += 1
            longest = max(longest, run)
            if run == 8:
                dry += 1
        last = crit
    return dry / rolls * 1000, pairs / rolls * 1000, longest


def pct(x):
    return f"{x * 100:.1f}%".replace(".", ",")


def num(x, digits=2):
    return f"{x:.{digits}f}".replace(".", ",")


def table(headers, rows):
    out = ["| " + " | ".join(headers) + " |", "|" + " --- |" * len(headers)]
    out += ["| " + " | ".join(str(x) for x in r) + " |" for r in rows]
    return "\n".join(out)


PRESETS = {
    "Cân bằng": fighter(),
    "Công": fighter(attack=150, max_hp=870),
    "May mắn": fighter(luck=400, max_hp=870),
}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--matches", type=int, default=10000)
    ap.add_argument("--seed", type=int, default=20261202)
    args = ap.parse_args()
    n, seed = args.matches, args.seed
    luck = PRESETS["May mắn"]["luck"]
    p = crit_chance(luck)

    print(f"# Mô phỏng bạo kích SD-11\n\n{n} trận mỗi ô, seed {seed}. May mắn tối đa {LUCK_CAP}, "
          f"trần PRD {num(PRD_CAP)}, trần tích hệ số ×{num(DAMAGE_MULT_CAP, 1)}. Bộ May mắn: May mắn {luck}, "
          f"HP 870, tỷ lệ {pct(p)}, hệ số ×{num(1 + crit_bonus(luck))}.\n")

    print("## 1. May mắn, tỷ lệ và hệ số\n")
    rows = []
    for l in (100, 200, 400, 600, 800, 1600, 4000):
        q = crit_chance(l)
        c_dota, c_cap = prd_constant(q), prd_constant(q, PRD_CAP)
        rows.append([l, pct(q), f"×{num(1 + crit_bonus(l))}", f"×{num(1 + q * crit_bonus(l), 3)}",
                     f"×{num(1 + linear_bonus(l))}", round(1 / c_dota + 0.4999), num(c_cap, 4)])
    print(table(["May mắn", "Tỷ lệ", "Hệ số", "Sát thương trung bình", "Hệ số tuyến tính cũ",
                 "PRD Dota chắc chắn sau (lần rút)", "C của PRD có trần"], rows) + "\n")
    print(f"May mắn trên {LUCK_CAP} bị cắt về {LUCK_CAP}.\n")

    print("## 2. Sát thương một viên trúng thẳng lên mục tiêu chuẩn (May mắn 400)\n")
    rows = []
    mult_crit = 1 + crit_bonus(luck)
    for label, mult in (("Thường", 1.0), ("Nộ", 1.2), ("Tăng sát thương", 1.3), ("Tăng sát thương + Nộ", 1.56)):
        rows.append([label, round(BASE_DAMAGE * mult), round(BASE_DAMAGE * min(mult * mult_crit, DAMAGE_MULT_CAP))])
    print(table(["Hệ số trận", "Không bạo kích", "Bạo kích, trần ×2,0"], rows) + "\n")

    print("## 3. Số phát thường trúng thẳng để hạ bộ Cân bằng (1.000 HP)\n")
    rows = []
    for mode in ("none", "random", "prd", "prd_cap", "meter", "aim"):
        att = PRESETS["Công"] if mode == "none" else PRESETS["May mắn"]
        counts = hits_to_kill(att, PRESETS["Cân bằng"], mode, n, seed)
        total = sum(counts.values())
        mean = sum(k * v for k, v in counts.items()) / total
        rows.append([("Công" if mode == "none" else f"May mắn · {mode}"),
                     pct(sum(v for k, v in counts.items() if k <= 3) / total),
                     pct(counts.get(4, 0) / total), pct(sum(v for k, v in counts.items() if k >= 5) / total),
                     num(mean)])
    print(table(["Người bắn", "≤ 3 phát", "4 phát", "≥ 5 phát", "Trung bình"], rows) + "\n")

    print("## 4. Chuỗi trên 1.000.000 lần rút (May mắn 400)\n")
    rows = []
    for mode in ("random", "prd", "prd_cap", "meter"):
        dry, pairs, longest = streaks(mode, p, 1_000_000, seed)
        rows.append([mode, num(dry), num(pairs, 1), longest])
    print(table(["Cách rút", "Chuỗi ≥ 8 lần không bạo kích / 1.000 lần rút", "Hai bạo kích liền / 1.000 lần rút",
                 "Chuỗi không bạo kích dài nhất"], rows) + "\n")

    print("## 5. Tỷ lệ thắng của bộ May mắn\n")
    rows = []
    for mode in MODES:
        row = [mode]
        for bn in ("Cân bằng", "Công"):
            for acc in (0.4, 0.8):
                row.append(pct(win_rate(PRESETS["May mắn"], PRESETS[bn], (acc, acc), mode, n, seed)))
        row.append(pct(win_rate(PRESETS["May mắn"], PRESETS["Cân bằng"], (0.6, 0.6), mode, n, seed,
                                policies=(("+2", "+1"), ("+2", "+1")))))
        rows.append(row)
    print(table(["Cách rút", "Với Cân bằng 0,4", "Với Cân bằng 0,8", "Với Công 0,4", "Với Công 0,8",
                 "Với Cân bằng, cả hai +2, 0,6"], rows) + "\n")
    base = win_rate(PRESETS["Công"], PRESETS["Cân bằng"], (0.6, 0.6), "none", n, seed)
    print(f"Đối chứng: Công–Cân bằng trúng 0,6 = {pct(base)}.\n")

    print("## 6. Người trúng 0,65 gặp người trúng 0,55 cùng bộ\n")
    rows = [[f"{name} · none", pct(win_rate(PRESETS[name], PRESETS[name], (0.65, 0.55), "none", n, seed))]
            for name in ("Cân bằng", "Công")]
    for mode in MODES[1:]:
        s = PRESETS["May mắn"]
        rows.append([f"May mắn · {mode}", pct(win_rate(s, s, (0.65, 0.55), mode, n, seed))])
    print(table(["Đấu gương", "Người chính xác hơn thắng"], rows) + "\n")

    print("## 7. Dồn May mắn tới trần\n")
    rows = []
    for l, hp_value in ((600, 830), (800, 790), (800, 760)):
        s = fighter(luck=l, max_hp=hp_value)
        rows.append([l, hp_value, pct(win_rate(s, PRESETS["Cân bằng"], (0.6, 0.6), "prd_cap", n, seed)),
                     pct(win_rate(s, PRESETS["Công"], (0.6, 0.6), "prd_cap", n, seed))])
    print(table(["May mắn", "HP", "Thắng Cân bằng (prd_cap, 0,6)", "Thắng Công (prd_cap, 0,6)"], rows) + "\n")


if __name__ == "__main__":
    main()
