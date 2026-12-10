**English** | [한국어](README.ko.md)

# 💴✈️ When the yen gets cheaper, how much does travel to Japan grow?

> A growth-analytics mini-project that overlays the KRW/JPY exchange rate with monthly Korean visitors to Japan (2015–2026) to answer **"a 10% cheaper yen → X% more Japan trips"** with a number. (Growth data analyst portfolio, 2-day project, 2026-12-10 to 11)

## 🎯 Purpose

- Test the claim "the weak yen made Japan trips explode" as an **exchange-rate elasticity**.
- Separate non-FX shocks (2019 boycott, COVID, visa-free reopening) and seasonality.
- Ship an HTML dashboard a travel-app growth manager can use to time promotion budgets.

💡 **In plain words:** "When the exchange rate moves 1%, how many % do Japan trips move?"

## ❓ Questions

1. If the yen gets 10% cheaper, how many % more visitors?
2. After how many months does the effect appear?
3. How big were the non-FX shocks?
4. Is the Japan boom overall travel recovery or the weak yen?

## 📂 Data

| Data | Source | Period |
|---|---|---|
| 💴 KRW per 100 JPY | Computed from FRED `EXKOUS` and `EXJPUS` monthly averages | 2015-01 to 2026-11 |
| ✈️ Korean visitors to Japan (new entrants) | Japan Ministry of Justice immigration statistics (e-Stat 00250011) | 2015-01 to 2026-09 |
| 🛫 Korean departures | Korea Tourism Knowledge Information System | 2015-01 to 2026-10 |

Definitions are in the [PRD](docs/PRD.md).

## 🛠️ Tech

pandas · statsmodels (log-log regression) · Plotly · HTML dashboard · PowerShell (data collection)

## 📁 Structure

```
docs/PRD.md           Plan version A (8-section PRD)
docs/PRD-B.md         Plan version B (from my own draft: spending, auto-refresh, architecture)
docs/PRD-compare.md   A vs B comparison and merged plan
data/raw/             Raw data (FX, visitors, departures)
data/                 Processed data (monthly KRW per 100 JPY)
analysis/             Collection scripts, analysis code
dashboard/            HTML dashboards (EN/KO) + template.html
```

## 📌 Status

- [x] Topic & PRD
- [x] Data secured (3 sources)
- [x] Analysis: elasticity, lag, share
- [x] HTML dashboard (Korean/English)
- [ ] Presentation & retrospective

## 📊 Key metrics

| Metric | Value |
|---|---|
| Korean visitors to Japan, Jan–Sep 2026 | **8.07M** (**+22.1%** vs same period 2025) |
| KRW per 100 JPY (2026-11) | **845** (**−9.9%** vs 5-yr avg 937) |
| FX elasticity (2024-04 to 2026-09) | **−1.40** (R² 0.61) → yen −10% ↔ visitors **about +16%** |
| Japan's share of Korean trips abroad | **23.8%** in 2015–2018 → **31.8%** since 2023 |

## 💬 Key insights (What → So what → Now what)

1. **What:** since 2024, months when the yen was 10% cheaper than a year earlier saw about 16% more Japan trips. 2025+ alone gives −1.18, same direction.
2. **Why:** in 2016–2019 there was almost no link (elasticity −0.41, not significant) — **low-cost carrier expansion** drove growth then. The boycott (−62%) and COVID were far bigger shocks than FX.
3. **So what:** share elasticity is −0.68, so **about half the weak-yen effect is demand switching from other destinations to Japan**.
4. **Now what:** the response peaks in the same month and halves by month 6. Travel apps should run Japan promotions **without delay** in weak-yen periods and expect softer demand for other destinations at the same time.

⚠️ Association, not proof of causation. Methods and limits are in the [learning notes](LEARNING.md).

## 🖥️ Dashboard

- [dashboard/dashboard.html](dashboard/dashboard.html) (English) · [dashboard/dashboard.ko.html](dashboard/dashboard.ko.html) (Korean)
- 🏗️ Service architecture: [dashboard/architecture.html](dashboard/architecture.html) · [한국어](dashboard/architecture.ko.html). Ingest/write/read/backup design for running it as a service (AWS + MariaDB), failure handling (RTO/RPO), monthly cost by stage, real-time FX options
- 🧭 How it works: [dashboard/structure.html](dashboard/structure.html) · [한국어](dashboard/structure.ko.html). One page showing the 5 steps (collect → process → analyze → build → screen) and which data each widget uses
- Rebuild: `analysis/analyze.ps1` → `analysis/build_dashboard.ps1` (PowerShell only)

## ⏰ Daily FX refresh (GitHub Actions)

💡 **In plain words:** every weekday at 18:00 KST, fetch the Bank of Korea KRW-per-100-JPY rate and update the dashboard KPI and its 90-day mini chart automatically.

| Item | Detail |
|---|---|
| Workflow | `.github/workflows/daily-fx.yml` (can also be run manually from the Actions tab) |
| Collection | `analysis/fetch_ecos_fx.ps1` → `data/fx_daily_ecos.csv` (incremental) |
| API key | Repository secret `ECOS_API_KEY`; without it, the Bank of Korea public test key (10 rows per request) is used |
| Cost | ~1 min per run, ~25 min/month (free quota for private repos: 2,000 min) |
