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
docs/PRD.md           Plan (8-section PRD)
data/raw/             Raw data (FX, visitors, departures)
data/                 Processed data (monthly KRW per 100 JPY)
analysis/             Collection scripts, analysis code
dashboard/            HTML dashboard (coming)
```

## 📌 Status

- [x] Topic & PRD
- [x] Data secured (3 sources)
- [ ] Analysis: elasticity, lag, share
- [ ] HTML dashboard
- [ ] Presentation & retrospective

## 💬 Key insights

To be filled in as What → So what → Now what after the analysis.
