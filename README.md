**English** | [한국어](README.ko.md)

# 💴✈️ When the yen gets cheaper, how much does travel to Japan grow?

> A growth-analytics mini-project that overlays the KRW/JPY exchange rate with monthly Korean visitors to Japan (2015–2026) to answer **"a 10% cheaper yen → X% more Japan trips"** with a number. (Growth data analyst portfolio, 2-day project, Dec 10–11, 2026)

🌐 **Live site:** [https://cheesecat20215.github.io/weak-yen-japan-travel/](https://cheesecat20215.github.io/weak-yen-japan-travel/) (Home · Talk · Dashboard · Architecture · Roadmap · Insights · Retro · Travel album · Tech explained, EN/KO)

## ⚡ 30-second summary (growth analytics portfolio)

| | |
|---|---|
| ❓ **Question** | When the yen gets cheaper, **how much, where from and when** does Japan travel demand grow, and does it **always** hold? |
| 🔢 **Answer** | Yen −10% ↔ Korean visitors to Japan **+16%** (elasticity −1.40, 95% range −1.81 to −0.99, 30 months) |
| 🧩 **Where from** | Split Japan trips = market × Japan's share → **about 90%** of the Jan–Sep 2026 gain came from share |
| ⏱️ **When** | Strongest in the same month → measure effects within **0–2 months** |
| 🧪 **Always?** | Not distinguishable from 0 in 2016–2019; weaker since 2025 (−1.18) → the result is **period-specific** |
| 🛠️ **What I did** | Collected and cleaned three public datasets → log-difference regression and correlation tests → **reproduced 18 metrics independently in SQL and Python** → one-screen dashboard · A/B test design · weekday auto-refresh (GitHub Actions) |

💡 **In plain words:** each dashboard widget answers one question, and no number is shown twice.

## 🎯 Purpose

- Test the claim "the weak yen made Japan trips explode" as an **exchange-rate elasticity**.
- Separate non-FX shocks (2019 boycott, COVID, visa-free reopening) and seasonality.
- Build an analysis dashboard with **KPIs split by role**: outcome (Japan trips) · growth driver (share) · sensitivity (elasticity) · leading indicator (FX).

💡 **In plain words:** "When the exchange rate moves 1%, by what % do Japan trips move?"

## ❓ Questions

1. If the yen gets 10% cheaper, by what % do visitors rise?
2. Is the relationship real or chance? (correlation · p-value)
3. After how many months does the effect appear?
4. How big were the non-FX shocks?
5. Is the Japan boom driven by overall travel growth or the weak yen?

## 📂 Data

| Data | Source | Period |
|---|---|---|
| 💴 KRW per 100 JPY | Computed from FRED `EXKOUS` and `EXJPUS` monthly averages | 2015-01 to 2026-11 |
| ✈️ Korean visitors to Japan (new entrants) | Japan Ministry of Justice immigration statistics (e-Stat 00250011) | 2015-01 to 2026-09 |
| 🛫 Korean departures | Korea Tourism Knowledge Information System | 2015-01 to 2026-10 |

Definitions are in the [PRD](docs/PRD.md).

## 🛠️ Tech

PowerShell (collection, log-difference regression, Pearson correlation and t-test) · independent reproduction in **SQL (DuckDB)** and **Python (pandas, statsmodels, Jupyter)** · Plotly · HTML dashboard · GitHub Actions · GitHub Pages · PowerPoint/Word automation (COM)

## 📁 Structure

```
docs/PRD.md           Final PRD v2 (8 sections, with results, correlation test, competition and costs)
docs/PRD-B.md         Plan version B (from my own draft: spending, auto-refresh, architecture)
docs/PRD-compare.md   A vs B comparison and merged plan
docs/*.pptx · *.docx   Slides (script in speaker notes) · presentation script · tech explained (EN/KO; open as Google Slides/Docs after uploading to Google Drive)
docs/img/             Page screenshots (EN/KO)
data/raw/             Raw data (FX, visitors, departures)
data/                 Processed data (monthly KRW per 100 JPY)
analysis/             Collection scripts, analysis code (PowerShell)
analysis/sql/         SQL for the monthly panel, YoY changes and KPIs (DuckDB)
analysis/reproduce.*  SQL + Python reproduction and robustness checks (.py script, .ipynb notebook)
analysis/ab_test_plan.py  A/B test sample size and trigger frequency
docs/AB_TEST.md       A/B test design doc
dashboard/            HTML dashboards (EN/KO) + template.html
```

## 📌 Status

- [x] Topic & PRD
- [x] Data secured (3 sources)
- [x] Analysis: elasticity, lag, share
- [x] HTML dashboard (Korean/English)
- [x] Correlation test (r = −0.78, p < 0.001) · public site
- [x] Presentation & retrospective ([retro page](dashboard/retro.html), [script](docs/PRESENTATION.md))

## 📊 Key metrics

| Metric | Value |
|---|---|
| Korean visitors to Japan, Jan–Sep 2026 | **8.07M** (**+22.1%** vs same period 2025) |
| KRW per 100 JPY (2026-11) | **845** (**−9.9%** vs 5-yr avg 937) |
| FX elasticity (2024-04 to 2026-09) | **−1.40** (R² 0.61) → yen −10% ↔ visitors **about +16%** |
| Robustness (18 start months · 18-month windows) | always negative, no interval crosses zero → conservatively **+13–16%** |
| Japan's share of Korean trips abroad | **23.8%** in 2015–2018 → **31.8%** since 2023 |
| Correlation (2024-04 to 2026-09) | **r = −0.78**, p < 0.001 → cheaper-yen months: visitors **+27.7%** vs pricier months **+9.3%** |

## 💬 Key insights (What → Why → So what → Now what)

1. **What:** since 2024, months when the yen was 10% cheaper than a year earlier saw about 16% more Japan trips. 2025+ alone gives an elasticity of −1.18, same direction.
2. **Why:** in 2016–2019 there was almost no link (elasticity −0.41, not significant) — **low-cost carrier expansion** drove growth then. The boycott (−62%) and COVID were far bigger shocks than FX.
3. **So what:** share elasticity is −0.68, so **about half the weak-yen effect is demand switching from other destinations to Japan**.
4. **Now what:** the response peaks in the same month and falls below half by month 6. So ① track **Japan's share as its own KPI**, ② measure FX-related experiments and campaigns in a **0–2 month window**, and ③ state the **period condition** ("since 2024") with the result.

⚠️ Association, not proof of causation. Methods and limits are in the [learning notes](LEARNING.md).

## 🔁 SQL + Python reproduction and robustness checks

💡 **In plain words:** I recomputed the PowerShell numbers from scratch in **SQL (DuckDB) + Python (statsmodels)** to check they match, then changed the conditions on purpose to see if the conclusion holds.

| Check | Result |
|---|---|
| Reproduction (18 metrics) | **18/18 match** the PowerShell results |
| Other start months (2023-10 to 2025-03) | Elasticity always negative; settles near **−1.16** when starting from July 2024 onward |
| Rolling 18-month windows | −0.8 to −1.5, all clearly below zero |
| Controlling for the recovery trend | **−1.42** (trend not significant, p 0.36) |
| Allowing for autocorrelation (HAC) | Interval −1.73 to −1.06; to be conservative I use the OLS interval, −1.83 to −0.97 |

![Robustness checks](docs/img/robustness-en.png)

- Notebook: [analysis/reproduce.ipynb](analysis/reproduce.ipynb) · script: [analysis/reproduce.py](analysis/reproduce.py) · SQL: [analysis/sql/](analysis/sql/)
- Run: `pip install -r requirements.txt` → `python analysis/reproduce.py`. GitHub Actions (`reproduce.yml`) reruns the check whenever the analysis code or data change.
- Reading: the direction (cheaper yen, more visitors) holds in every window. The size depends on the window, so the +16% in the talk is at the upper end; a conservative figure is **about +13%**. Details are in [learning notes 17–18](LEARNING.md).
## 🧪 A/B test design

💡 **In plain words:** an experiment that tests the finding 'people react to a weak yen in the same month' as an actual marketing action. Design doc: [docs/AB_TEST.md](docs/AB_TEST.md)

| Item | Detail |
|---|---|
| Groups | A holdout vs B weak-yen promotion (FX card + Japan hotel coupon) |
| Primary · guardrails | 14-day Japan booking conversion · total bookings (cannibalization), unsubscribes, cancellations |
| Sample size | **80,638 per group** to detect +10% relative on a 2% baseline (α 0.05, 80% power) |
| Trigger | Cheapest 20% of the previous 60 months. As of 2026-11 the rate is **inside the zone** (844.6 < 905.4 won) |
| Honest limit | A 100-person landing page can only detect +129% or more, so start with funnel measurement |

Compute: `python analysis/ab_test_plan.py` → `data/ab_test_plan.json`, `docs/img/ab-sample-size-*.png`

## 🖥️ Dashboard

- [dashboard/dashboard.html](dashboard/dashboard.html) (English) · [dashboard/dashboard.ko.html](dashboard/dashboard.ko.html) (Korean)
- 📊 **Four questions = four widgets (one screen)**: three KPIs (Korean visitors 8.07M +22.1% · Japan share 36.6% +6.0%p · FX elasticity −1.40) → ① **How much?** yen discount ↔ visitor growth · ② **Where from?** growth split (market vs share) · ③ **When?** response timing (0–2 months) · ④ **Always?** elasticity by period with 95% ranges. Each number appears once; sources, method and limits sit in a fold-out at the bottom
- 📈 **Is it real? (correlation test)**: Home shows a 30-month scatter + correlation r = −0.78, the p-value and a cheaper-yen vs pricier-yen month comparison; the dashboard's first chart overlays visitor-change bars and a yen-discount line to show whether they rise and fall together
- 📑 **Slides & documents**: [slides](docs/presentation_weak-yen_en.pptx) (15 slides, script in speaker notes) · [presentation script](docs/presentation_script_en.docx) · [tech explained](docs/tech_explained_en.docx). Upload to Google Drive to open them as Google Slides/Docs. Rebuild: `analysis/build_slides.ps1` · `analysis/build_docs.ps1`
- 🏠 **Home**: [dashboard/index.html](dashboard/index.html). The question and answer (yen −10% ↔ visitors +16%, with the elasticity's 95% range) + today's yen (auto-refreshed on weekdays, with past elasticity applied) → **four findings** (how much · when · where from · always?) → the scatter check → a one-line data summary → where to go next. Regenerated with the latest FX every weekday
- 💡 **Key insights & competition**: [dashboard/competition.html](dashboard/competition.html). At the top, five things the data showed (how much: +16% · when: the same month · always? not in 2016–2019 · market: 31.8% · so: validate demand first) as 'what → why → so what' cards. Below, the competition analysis: Real competitors (Toss, Travel Wallet, Google Flights …), a positioning map, whether a solo builder can ship it (legal and business requirements), affiliate revenue math, and five fixes. Verdict: weak as a business so far, strong as a portfolio
- 📖 **Tech explained**: [dashboard/learn.html](dashboard/learn.html). Embeds the real architecture diagrams, with a flow script that follows the diagram numbers, 31 tool cards (🧩 what · 🍳 analogy · 🔧 in this project · 💰 cost · 🎤 interview line) and a 12-term glossary
- 🎤 **Talk screen**: [dashboard/talk.html](dashboard/talk.html). Five tabs, ① topic & problem → ② data & method → ③ key insights → ④ dashboard demo → ⑤ retrospective, advanced with the → key. Tab ④ embeds the live home and dashboard pages; clicking a user-scenario step on the left jumps to and outlines that chart
- 🪞 **Retrospective**: [dashboard/retro.html](dashboard/retro.html). What I learned · what fell short · what I improved · what's next, the project's path, and an interview line
- 🎙️ **Presentation script**: [docs/PRESENTATION.md](docs/PRESENTATION.md). ① topic & problem → ② data & method → ③ key insights → ④ dashboard demo (user scenario) → ⑤ retrospective, target 8 min 20 s (the pptx/docx/Google Slides still follow the earlier order), with on-screen cues, likely questions and a checklist
- 💰 Amounts on every page are highlighted in yellow. The top-right menu on every page links Home, Talk, Dashboard, Architecture, Roadmap, Insights, Retro, Travel album and Tech explained
- 🏗️ **Architecture** (single file, EN/KO toggle): [dashboard/architecture.html](dashboard/architecture.html). 7 tabs: today (v1) → as a service (AWS + MariaDB) → app → tech stack (21 tools: purpose, why chosen, alternatives) → security (five layers) → why (8 design decisions) → ops & cost. Each diagram has a reading-order panel and a ▶ walkthrough that steps through the flow; every box shows a 💰 monthly or per-use cost, and each tab shows a monthly min–max (today $0 → as a service $20–100)
- 🚀 **Roadmap**: [dashboard/roadmap.html](dashboard/roadmap.html). 12 improvements ranked by impact × effort, phased timeline, growth-funnel metrics
- Rebuild: `analysis/analyze.ps1` → `analysis/build_dashboard.ps1` (PowerShell only)

## ⏰ Daily FX refresh (GitHub Actions)

💡 **In plain words:** every weekday at 18:00 KST, fetch the Bank of Korea KRW-per-100-JPY rate and update the dashboard KPI and its 90-day mini chart automatically.

| Item | Detail |
|---|---|
| Workflow | `.github/workflows/daily-fx.yml` (can also be run manually from the Actions tab) |
| Collection | `analysis/fetch_ecos_fx.ps1` → `data/fx_daily_ecos.csv` (incremental) |
| API key | Repository secret `ECOS_API_KEY`; without it, the Bank of Korea public test key (10 rows per request) is used |
| Cost | ~1 min per run, ~25 min/month (free for public repositories) |
