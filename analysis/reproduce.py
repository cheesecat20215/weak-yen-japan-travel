"""엔저 → 일본 여행 수요 분석을 SQL(DuckDB) + Python(statsmodels)으로 재현하고 검증한다.
Reproduce the weak-yen → Japan travel analysis with SQL (DuckDB) + Python (statsmodels), then stress-test it.

💡 쉽게 말해: PowerShell로 직접 계산했던 숫자를 업계 표준 도구로 다시 계산해 같은지 확인하고,
   "분석 구간을 바꿔도, 회복 추세를 빼도, 오차를 더 보수적으로 잡아도 결론이 유지되나?"를 본다.
💡 In plain words: recompute the PowerShell numbers with industry-standard tools, check they match,
   then ask whether the conclusion survives other windows, a recovery trend and more conservative errors.

실행 / Run:  python analysis/reproduce.py        (→ data/results_python.json, docs/img/robustness-*.png)
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import duckdb
import numpy as np
import pandas as pd
import statsmodels.api as sm
from scipy import stats

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw"
SQL_DIR = ROOT / "analysis" / "sql"
POST_START, PRE_WINDOW = "2024-04", ("2016-01", "2019-06")
HAC_LAGS = 12  # 전년 대비 변화는 이웃 달끼리 12개월이 겹친다 / YoY changes overlap for 12 months


# ---------- 1. SQL: 원본 → 패널 / raw → panel ----------
def load(con: duckdb.DuckDBPyConnection | None = None) -> duckdb.DuckDBPyConnection:
    con = con or duckdb.connect()
    for f in sorted(SQL_DIR.glob("*.sql")):
        con.execute(f.read_text(encoding="utf-8").replace("{raw}", RAW.as_posix()))
    return con


# ---------- 2. Python: 회귀·상관 / regression and correlation ----------
def yoy_frame(con, start: str, end: str, lag: int = 0) -> pd.DataFrame:
    return con.execute(
        "SELECT * FROM yoy_long WHERE lag = ? AND month BETWEEN ? AND ? ORDER BY month", [lag, start, end]
    ).df()


def elasticity(df: pd.DataFrame, target: str = "dlog_visitors", trend: bool = False) -> dict:
    """로그 변화끼리의 기울기 = 탄력성. / Slope between log changes = elasticity.
    일반 표준오차(OLS)와 자기상관을 고려한 표준오차(HAC, Newey-West)를 함께 낸다."""
    X = df[["dlog_fx"]].copy()
    if trend:  # 회복 추세 통제 / control for the post-COVID recovery trend
        X["t"] = np.arange(len(df)) / 12
    X = sm.add_constant(X)
    y = df[target]
    ols = sm.OLS(y, X).fit()
    hac = sm.OLS(y, X).fit(cov_type="HAC", cov_kwds={"maxlags": HAC_LAGS})
    lo, hi = hac.conf_int().loc["dlog_fx"]
    olo, ohi = ols.conf_int().loc["dlog_fx"]
    return {
        "elasticity": round(ols.params["dlog_fx"], 3),
        "se": round(ols.bse["dlog_fx"], 3),
        "ols_ci95": [round(olo, 3), round(ohi, 3)],
        "r2": round(ols.rsquared, 3),
        "n": int(ols.nobs),
        "hac_se": round(hac.bse["dlog_fx"], 3),
        "hac_ci95": [round(lo, 3), round(hi, 3)],
        "hac_p": float(f"{hac.pvalues['dlog_fx']:.3g}"),
        **({"trend_per_year": round(ols.params["t"], 3), "trend_p": round(ols.pvalues["t"], 3)} if trend else {}),
    }


def correlation(df: pd.DataFrame) -> dict:
    r, p = stats.pearsonr(df["dlog_fx"], df["dlog_visitors"])
    cheap = np.expm1(df.loc[df["dlog_fx"] < 0, "dlog_visitors"])
    dear = np.expm1(df.loc[df["dlog_fx"] >= 0, "dlog_visitors"])
    return {"r": round(r, 3), "p": float(f"{p:.3g}"), "n": len(df),
            "cheaper_avg_visitors_yoy": round(cheap.mean(), 4), "pricier_avg_visitors_yoy": round(dear.mean(), 4)}


# ---------- 3. 재현: PowerShell 결과와 대조 / reproduction check ----------
def reproduce(con) -> tuple[dict, pd.DataFrame]:
    last = con.execute("SELECT max(month) FROM panel").fetchone()[0]
    post = lambda lag=0: yoy_frame(con, POST_START, last, lag)  # noqa: E731
    k = con.execute("SELECT * FROM kpi").df().iloc[0]
    e = elasticity(post())["elasticity"]
    py = {
        "kpi": {
            "ytd_visitors_2026": int(k.ytd_visitors_2026),
            "ytd_visitors_2025_same": int(k.ytd_visitors_2025_same),
            "fx_now": round(k.fx_now, 1),
            "fx_5y_avg": round(k.fx_5y_avg, 1),
            "japan_share_2015_2018": round(k.japan_share_2015_2018, 4),
            "japan_share_2023_latest": round(k.japan_share_2023_latest, 4),
            "headline_elasticity": e,
            "visitors_change_per_10pct_cheaper": round(0.9 ** e - 1, 4),
            "value_index_implied_change": round(math.exp(e * math.log(k.fx_now / k.fx_5y_avg)) - 1, 4),
        },
        "post_lags": [{"lag": L, **elasticity(post(L))} for L in range(7)],
        "pre_lag0": elasticity(yoy_frame(con, *PRE_WINDOW)),
        "post_share": elasticity(post(), target="dlog_share"),
        "post_2025_only": elasticity(yoy_frame(con, "2025-01", last)),
        "corr_post": correlation(post()),
        "corr_pre": correlation(yoy_frame(con, *PRE_WINDOW)),
        "shocks": {"boycott_avg_yoy": round(k.boycott_avg_yoy, 3), "covid_min_visitors": int(k.covid_min_visitors)},
    }

    ps = json.loads((ROOT / "data" / "results.json").read_text(encoding="utf-8-sig"))
    pairs = [
        ("방일 한국인 1~9월 / visitors YTD", ps["kpi"]["ytd_visitors_2026"], py["kpi"]["ytd_visitors_2026"]),
        ("전년 같은 기간 / same period LY", ps["kpi"]["ytd_visitors_2025_same"], py["kpi"]["ytd_visitors_2025_same"]),
        ("100엔당 원화 / KRW per 100 JPY", ps["kpi"]["fx_now"], py["kpi"]["fx_now"]),
        ("5년 평균 / 5-year average", ps["kpi"]["fx_5y_avg"], py["kpi"]["fx_5y_avg"]),
        ("일본 점유율 2015~18 / share", ps["kpi"]["japan_share_2015_2018"], py["kpi"]["japan_share_2015_2018"]),
        ("일본 점유율 2023~ / share", ps["kpi"]["japan_share_2023_latest"], py["kpi"]["japan_share_2023_latest"]),
        ("탄력성 / elasticity", ps["yoy"]["post"]["lags"][0]["elasticity"], py["post_lags"][0]["elasticity"]),
        ("R²", ps["yoy"]["post"]["lags"][0]["r2"], py["post_lags"][0]["r2"]),
        ("엔화 10% 하락 시 / per 10% cheaper", ps["kpi"]["visitors_change_per_10pct_cheaper"], py["kpi"]["visitors_change_per_10pct_cheaper"]),
        ("시차 6개월 탄력성 / lag-6", ps["yoy"]["post"]["lags"][6]["elasticity"], py["post_lags"][6]["elasticity"]),
        ("점유율 탄력성 / share elasticity", ps["yoy"]["post_share"]["elasticity"], py["post_share"]["elasticity"]),
        ("2016~19 탄력성 / pre elasticity", ps["yoy"]["pre"]["lags"][0]["elasticity"], py["pre_lag0"]["elasticity"]),
        ("상관계수 r / correlation", ps["corr"]["post"]["r"], py["corr_post"]["r"]),
        ("2016~19 상관 p / pre p", round(ps["corr"]["pre"]["p"], 2), round(py["corr_pre"]["p"], 2)),
        ("싸진 달 평균 / cheaper months", ps["corr"]["post"]["cheaper_avg_visitors_yoy"], py["corr_post"]["cheaper_avg_visitors_yoy"]),
        ("비싸진 달 평균 / pricier months", ps["corr"]["post"]["pricier_avg_visitors_yoy"], py["corr_post"]["pricier_avg_visitors_yoy"]),
        ("노재팬 6개월 평균 / boycott", ps["shocks"]["boycott_avg_yoy"], py["shocks"]["boycott_avg_yoy"]),
        ("코로나 최저 / COVID low", ps["shocks"]["covid_min_visitors"], py["shocks"]["covid_min_visitors"]),
    ]
    check = pd.DataFrame(pairs, columns=["metric", "powershell", "python_sql"])
    check["match"] = [abs(float(a) - float(b)) <= 1e-3 * max(1.0, abs(float(a))) for a, b in zip(check.powershell, check.python_sql)]
    return py, check


# ---------- 4. 견고성 점검 / robustness ----------
def robustness(con) -> dict:
    last = con.execute("SELECT max(month) FROM panel").fetchone()[0]
    months = [r[0] for r in con.execute("SELECT month FROM panel WHERE month >= '2023-10' ORDER BY month").fetchall()]

    # (a) 시작 달 바꾸기: 2024-04를 고른 게 결과를 만든 건 아닌가? / start-month sensitivity
    starts = [m for m in months if m <= "2025-03"]
    start_rows = []
    for s in starts:
        r = elasticity(yoy_frame(con, s, last))
        start_rows.append({"start": s, **r})

    # (b) 18개월 이동 창 / rolling 18-month windows
    roll_rows = []
    post_months = [m for m in months if m >= POST_START]
    for i in range(len(post_months) - 17):
        s, e = post_months[i], post_months[i + 17]
        roll_rows.append({"start": s, "end": e, **elasticity(yoy_frame(con, s, e))})

    post = yoy_frame(con, POST_START, last)
    return {
        "headline_hac": elasticity(post),
        "with_recovery_trend": elasticity(post, trend=True),
        "start_sensitivity": start_rows,
        "rolling_18m": roll_rows,
    }


# ---------- 5. 차트 / chart ----------
CORAL, NAVY, INK = "#E8705A", "#1F3A5F", "#2B2B2B"
TXT = {
    "ko": {
        "a": "① 분석 시작 달을 바꿔도 결론이 유지되나?", "b": "② 18개월씩 밀어 가며 다시 계산",
        "xa": "분석 시작 달 (끝은 2026-09)", "xb": "18개월 창의 끝 달", "y": "탄력성 (95% 신뢰구간, HAC)",
        "pick": "발표에 쓴 시작 달 2024-04", "zero": "0 = 환율과 무관",
        "title": "엔화 탄력성 견고성 점검 — 구간을 바꿔도 음수(엔화가 싸지면 방문객 증가)인가",
        "font": "Malgun Gothic",
    },
    "en": {
        "a": "① Does the result survive other start months?", "b": "② Recomputed over rolling 18-month windows",
        "xa": "First month of the window (ends 2026-09)", "xb": "Last month of the 18-month window", "y": "Elasticity (95% CI, HAC)",
        "pick": "Start used in the talk: 2024-04", "zero": "0 = no FX effect",
        "title": "Robustness of the yen elasticity — does it stay negative (cheaper yen, more visitors)?",
        "font": "DejaVu Sans",
    },
}


def chart(rob: dict, lang: str) -> Path:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    t = TXT[lang]
    plt.rcParams.update({"font.family": t["font"], "axes.unicode_minus": False, "font.size": 10})
    fig, axes = plt.subplots(1, 2, figsize=(12, 4.6), dpi=150)
    for ax, key, xkey, title, xlabel in (
        (axes[0], "start_sensitivity", "start", t["a"], t["xa"]),
        (axes[1], "rolling_18m", "end", t["b"], t["xb"]),
    ):
        rows = rob[key]
        x = [r[xkey] for r in rows]
        e = np.array([r["elasticity"] for r in rows])
        lo = np.array([r["hac_ci95"][0] for r in rows])
        hi = np.array([r["hac_ci95"][1] for r in rows])
        ax.fill_between(range(len(x)), lo, hi, color=NAVY, alpha=0.15, linewidth=0)
        ax.plot(range(len(x)), e, color=NAVY, marker="o", markersize=4, linewidth=2)
        ax.axhline(0, color=INK, linewidth=0.8, linestyle=":")
        ax.text(len(x) - 1, 0.05, t["zero"], ha="right", va="bottom", fontsize=8, color=INK)
        if key == "start_sensitivity" and POST_START in x:
            i = x.index(POST_START)
            ax.scatter([i], [e[i]], s=110, color=CORAL, zorder=5)
            ax.annotate(f"{t['pick']}\n{e[i]:.2f}", (i, e[i]), xytext=(12, -34), textcoords="offset points",
                        color=CORAL, fontweight="bold", fontsize=9)
        step = max(1, len(x) // 6)
        ax.set_xticks(range(0, len(x), step), [x[j] for j in range(0, len(x), step)], rotation=0, fontsize=8)
        ax.set_title(title, loc="left", fontweight="bold", color=INK, fontsize=11)
        ax.set_xlabel(xlabel, fontsize=9)
        ax.set_ylabel(t["y"], fontsize=9)
        ax.spines[["top", "right"]].set_visible(False)
    fig.suptitle(t["title"], x=0.01, ha="left", fontweight="bold", fontsize=12, color=INK)
    fig.tight_layout()
    out = ROOT / "docs" / "img" / f"robustness-{lang}.png"
    fig.savefig(out, bbox_inches="tight")
    plt.close(fig)
    return out


def main() -> int:
    con = load()
    py, check = reproduce(con)
    rob = robustness(con)
    with pd.option_context("display.width", 140, "display.max_colwidth", 40):
        print(check.to_string(index=False))
    if "--check-only" not in sys.argv:  # CI는 대조만 한다 (한글 폰트 없음) / CI only checks (no Korean font)
        out = {"reproduction": py, "check_vs_powershell": check.to_dict(orient="records"), "robustness": rob}
        (ROOT / "data" / "results_python.json").write_text(json.dumps(out, ensure_ascii=False, indent=2, default=str), encoding="utf-8")
        for lang in ("ko", "en"):
            chart(rob, lang)
    h, tr = rob["headline_hac"], rob["with_recovery_trend"]
    print(f"\nheadline e={h['elasticity']} OLS se={h['se']}  HAC se={h['hac_se']} CI95={h['hac_ci95']} p={h['hac_p']}")
    print(f"+trend   e={tr['elasticity']} HAC CI95={tr['hac_ci95']} trend/yr={tr['trend_per_year']} (p={tr['trend_p']})")
    print("start sensitivity:", [(r["start"], r["elasticity"], r["hac_ci95"]) for r in rob["start_sensitivity"]])
    print("rolling 18m:", [(r["end"], r["elasticity"], r["hac_ci95"]) for r in rob["rolling_18m"]])
    if not check["match"].all():
        print("\n❌ 불일치 / mismatch:\n", check[~check["match"]].to_string(index=False))
        return 1
    print(f"\n✅ {len(check)}개 지표 모두 일치 / all {len(check)} metrics match")
    return 0


if __name__ == "__main__":
    sys.exit(main())
