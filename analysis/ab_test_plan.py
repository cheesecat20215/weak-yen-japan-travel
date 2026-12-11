"""엔저 프로모션 A/B 테스트의 표본 크기·기간을 계산한다. / Sample size and duration for the weak-yen promotion A/B test.

💡 쉽게 말해: "몇 명에게, 몇 번의 엔저 시기 동안 테스트해야 차이를 믿을 수 있나?"를 미리 계산한다 (검정력 분석).
💡 In plain words: work out in advance how many users and how many weak-yen episodes we need before a difference can be trusted (power analysis).

실행 / Run:  python analysis/ab_test_plan.py   (→ data/ab_test_plan.json, docs/img/ab-sample-size-*.png)
설계서 / Design doc: docs/AB_TEST.ko.md, docs/AB_TEST.md
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

from statsmodels.stats.power import NormalIndPower
from statsmodels.stats.proportion import proportion_effectsize

sys.path.insert(0, str(Path(__file__).resolve().parent))
import reproduce as R  # noqa: E402  SQL 뷰(fx)를 그대로 쓴다 / reuse the SQL fx view

ROOT = R.ROOT
ALPHA, POWER = 0.05, 0.80
ALPHA_ADJ = ALPHA                               # 1단계는 비교가 하나 (B vs A) / phase 1 has one comparison
ARMS = 2                                        # A 홀드아웃 · B 엔저 프로모션 / holdout · weak-yen promotion
BASELINES = [0.01, 0.02, 0.03]                  # 14일 내 일본 예약 전환율 (가정) / 14-day Japan booking conversion (assumed)
LIFTS = [0.05, 0.10, 0.15, 0.20, 0.30]          # 상대 개선 (MDE) / relative lift
WEEKLY = [20_000, 50_000, 100_000]              # 주당 새로 대상이 되는 사용자 (가정) / newly eligible users per week (assumed)
POWER_CALC = NormalIndPower()


def n_per_arm(p: float, lift: float) -> int:
    h = proportion_effectsize(p * (1 + lift), p)
    return math.ceil(POWER_CALC.solve_power(effect_size=h, alpha=ALPHA_ADJ, power=POWER, ratio=1.0, alternative="two-sided"))


def mde_for_n(p: float, n: int) -> float:
    """n명씩일 때 잡을 수 있는 최소 상대 개선. / Smallest relative lift detectable with n per arm."""
    h = POWER_CALC.solve_power(nobs1=n, alpha=ALPHA_ADJ, power=POWER, ratio=1.0, alternative="two-sided")
    target = math.sin(math.asin(math.sqrt(p)) + h / 2) ** 2  # 코헨 h를 거꾸로 풀기 / invert Cohen's h
    return target / p - 1


def triggers(con) -> dict:
    """트리거 = 월평균 환율이 직전 60개월 중 가장 싼 20% 안에 들어온 달 (미래 정보 없이 계산).
    Trigger = a month whose average rate is in the cheapest 20% of the previous 60 months (no look-ahead)."""
    df = con.execute("""
        SELECT month, krw_per_100jpy AS fx,
               quantile_cont(krw_per_100jpy, 0.2) OVER (ORDER BY month ROWS BETWEEN 60 PRECEDING AND 1 PRECEDING) AS p20,
               count(*) OVER (ORDER BY month ROWS BETWEEN 60 PRECEDING AND 1 PRECEDING) AS n_prev
        FROM fx ORDER BY month""").df()
    df = df[(df.n_prev == 60) & (df.month >= "2016-01")].copy()
    df["in_zone"] = df.fx <= df.p20
    df["entry"] = df.in_zone & ~df.in_zone.shift(1, fill_value=False)
    df["drop3"] = df.fx / df.fx.shift(1) - 1 <= -0.03   # 한 달에 3% 이상 싸진 달 / months ≥3% cheaper than the month before
    yrs = (len(df)) / 12
    last = df.iloc[-1]
    return {
        "window": f"{df.month.iloc[0]}~{df.month.iloc[-1]}",
        "months": int(len(df)),
        "months_in_zone": int(df.in_zone.sum()),
        "entries": int(df.entry.sum()),
        "entries_per_year": round(df.entry.sum() / yrs, 2),
        "entry_months": df.loc[df.entry, "month"].tolist(),
        "drop3_months": int(df.drop3.sum()),
        "drop3_per_year": round(df.drop3.sum() / yrs, 2),
        "latest": {"month": last.month, "fx": round(last.fx, 1), "p20_threshold": round(last.p20, 1), "in_zone": bool(last.in_zone)},
        # 대시보드 차트용 월별 시계열 / monthly series for the dashboard chart
        "series": [{"m": r.month, "fx": round(r.fx, 1), "p20": round(r.p20, 1), "z": int(r.in_zone), "e": int(r.entry)}
                   for r in df.itertuples()],
    }


def chart(table: list[dict], lang: str) -> Path:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    t = {
        "ko": ("Malgun Gothic", "A/B 테스트 표본 크기 — 작은 개선을 잡으려면 사람이 훨씬 많이 필요하다",
               "잡고 싶은 최소 상대 개선 (MDE)", "그룹당 필요한 사용자 수", "기준 전환율 {:.0%}",
               "그룹 2개(홀드아웃 vs 프로모션), α 0.05, 검정력 80%, 양측 검정"),
        "en": ("DejaVu Sans", "A/B test sample size — detecting small lifts takes far more users",
               "Minimum detectable relative lift (MDE)", "Users needed per arm", "baseline {:.0%}",
               "Two arms (holdout vs promotion), α 0.05, 80% power, two-sided"),
    }[lang]
    plt.rcParams.update({"font.family": t[0], "axes.unicode_minus": False, "font.size": 10})
    fig, ax = plt.subplots(figsize=(9, 4.8), dpi=150)
    colors = {0.01: "#E8705A", 0.02: "#1F3A5F", 0.03: "#C9A227"}
    for p in BASELINES:
        rows = [r for r in table if r["baseline"] == p]
        x = [r["lift"] * 100 for r in rows]
        y = [r["n_per_arm"] for r in rows]
        ax.plot(x, y, marker="o", color=colors[p], linewidth=2.2 if p == 0.02 else 1.6, label=t[4].format(p))
        for xi, yi in zip(x, y):
            if p == 0.02:
                ax.annotate(f"{yi:,}", (xi, yi), xytext=(6, 6), textcoords="offset points", fontsize=8,
                            color=colors[p], fontweight="bold")
    ax.set_yscale("log")
    ax.set_xticks([l * 100 for l in LIFTS], [f"+{int(l * 100)}%" for l in LIFTS])
    ax.set_xlabel(t[2])
    ax.set_ylabel(t[3])
    ax.legend(frameon=False)
    ax.spines[["top", "right"]].set_visible(False)
    ax.set_title(t[1], loc="left", fontweight="bold", fontsize=12, color="#2B2B2B")
    ax.text(0, -0.2, t[5], transform=ax.transAxes, fontsize=8, color="#2B2B2B")
    fig.tight_layout()
    out = ROOT / "docs" / "img" / f"ab-sample-size-{lang}.png"
    fig.savefig(out, bbox_inches="tight")
    plt.close(fig)
    return out


def main() -> int:
    con = R.load()
    table = [{"baseline": p, "lift": l, "n_per_arm": n_per_arm(p, l), "total_users": ARMS * n_per_arm(p, l)}
             for p in BASELINES for l in LIFTS]
    main_n = n_per_arm(0.02, 0.10)
    trig = triggers(con)
    duration = [{"weekly_eligible": w, "weeks_needed": math.ceil(ARMS * main_n / w)} for w in WEEKLY]
    landing = {"n_per_arm": 50, "baseline_alert_click": 0.20, "mde_relative": round(mde_for_n(0.20, 50), 2)}
    out = {"settings": {"alpha": ALPHA, "alpha_adjusted": ALPHA_ADJ, "power": POWER, "arms": ARMS},
           "main_case": {"baseline": 0.02, "lift": 0.10, "n_per_arm": main_n, "total_users": ARMS * main_n},
           "sample_size_table": table, "triggers": trig, "duration": duration, "landing_page_100": landing}
    if "--check-only" not in sys.argv:
        (ROOT / "data" / "ab_test_plan.json").write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
        # A/B 페이지가 file://로 열어도 읽히게 JS로도 내보낸다 / also emit JS so dashboard/abtest.html works from file://
        (ROOT / "dashboard" / "abtest_data.js").write_text(
            "// analysis/ab_test_plan.py 가 만든 파일 (직접 고치지 않기) / generated by analysis/ab_test_plan.py, do not edit\n"
            f"window.AB = {json.dumps(out, ensure_ascii=False)};\n", encoding="utf-8")
        for lang in ("ko", "en"):
            chart(table, lang)
    print(json.dumps({k: v for k, v in out.items() if k != "sample_size_table"}, ensure_ascii=False, indent=1))
    for r in table:
        print(f"p={r['baseline']:.0%} lift=+{r['lift']:.0%} n/arm={r['n_per_arm']:,}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
