**English** | [한국어](PRD.ko.md)

# 📄 PRD — When the yen gets cheaper, how much does travel to Japan grow?

> **One-line summary:** Overlay the KRW/JPY exchange rate with monthly Korean visitors to Japan and build an HTML dashboard that answers **"a 10% cheaper yen → X% more trips to Japan"** in numbers, while separating shocks the exchange rate can't explain (the 2019 boycott, COVID, the visa-free reopening).

| Item | Detail |
|---|---|
| Nature | **Class mini-project** (SeSAC growth data analytics course). Scope: analysis + dashboard. May grow into a service after the course if it gets traction |
| Timeline | 2026-12-10 to 12-11 (2-day mini-project) |
| Deliverable | `dashboard/dashboard.html` + presentation |
| User | **Growth/marketing manager** at a travel app, airline or travel agency (hypothetical decision-maker) |

---

## ❓ WHY

### 01 Overview & need

💡 **In plain words:** headlines say "the weak yen made Japan trips explode" but never say **by how much**. This project computes that number.

- **Background:** since 2023 the yen fell to the 800s KRW per 100 JPY, and Japan became Koreans' #1 travel destination.
- **Gap:** articles and charts only show that both moved together. The post-COVID **recovery of all overseas travel** is mixed with the **weak-yen effect**, so the real impact of the exchange rate is unclear.
- **Value:** isolating the exchange-rate effect lets travel businesses **adjust demand forecasts and marketing budgets before the rate moves**.

### 02 Problem

| Step | Content |
|---|---|
| 🟪 Observation | Korean visitors to Japan hit record levels alongside the weak yen in 2023–2026 |
| 🟥 Problem | Travel-app marketers don't know how much Japan demand changes when the rate moves, so promo budgets and timing are set **by gut feel** |
| 🟨 Questions | ① If the yen gets 10% cheaper, how many % more visitors? ② After how many months does the effect show? ③ How big were the non-FX shocks (boycott, COVID, visa-free reopening)? ④ Is the Japan boom overall travel recovery or the weak yen? |

---

## 🎯 WHAT

### 03 Features

| Priority | Feature | Description | Answers |
|---|---|---|---|
| 🟥 **Must** | KPI cards | Latest month visitors & YoY, current rate vs 5-year average, **FX elasticity** | ① |
| 🟥 **Must** | Dual-axis trend: rate × visitors | Monthly 2015–2026, shaded boycott/COVID/reopening periods | ③ |
| 🟥 **Must** | Visitors by rate band | Normal periods only: < 900 / 900–1,000 / ≥ 1,000 KRW per 100 JPY | ① |
| 🟧 Should | Lag analysis | Correlation with the rate leading by 0–6 months → "how many months later?" | ② |
| 🟧 Should | Japan share | Japan's share of all Korean departures (removes overall travel recovery) | ④ |
| 🟦 Could | **Travel value index (service MVP)** | Current rate or slider "100 JPY = ___ KRW" → "travel __% cheaper than the 5-year average" + expected change in visitors | ① applied · seed of the service below |
| 🟦 Could | Country comparison | Compare with Taiwan/Hong Kong visitors to Japan (common weak-yen effect) | ④ |

### 04 Layout & KPIs

| 🟧 Korean visitors this month | YoY | KRW per 100 JPY | FX elasticity |
|:-:|:-:|:-:|:-:|
| ___ | ▲ __% | ___ KRW (▼ __% vs 5-yr avg) | **yen −10% → visitors +__%** |

```
┌──────────────────────── 4 KPI cards ────────────────────────┐
├──── ① Dual-axis trend (rate line + visitor bars, shaded shocks) ────┤
├──── ② Visitors by rate band ────┬──── ③ Lag correlation (Should) ────┤
├──────── ④ Japan share (Should) · ⑤ Simulator (Could) ────────┤
└──────── 💬 3 insights: What → So what → Now what ────────┘
```

- KPIs answer the questions, only 4, each with a baseline (same month last year, 5-year average).
- Seasonality: January, August and October are peak months → compare **year over year**.

### 05 User scenario

```mermaid
flowchart LR
  U["👤 Travel-app growth manager B<br/>deciding next quarter's Japan promo budget"] --> S1["Sees FX news<br/>opens dashboard"] --> S2["Checks KPIs<br/>100 JPY = 850 KRW, 12% below 5-yr avg"] --> S3["Checks elasticity<br/>−10% yen → +__% visitors"] --> S4["Checks lag<br/>reacts after __ months"] --> S5["✅ Decides<br/>raise Japan ad budget<br/>before peak season"]
  classDef raw fill:#D0BFFF,stroke:#6741D9,stroke-width:2px,color:#212529
  classDef step fill:#A5D8FF,stroke:#1971C2,stroke-width:2px,color:#212529
  classDef good fill:#8CE99A,stroke:#2B8A3E,stroke-width:2px,color:#212529
  class U raw
  class S1,S2,S3,S4 step
  class S5 good
  linkStyle default stroke:#495057,stroke-width:2px
```

---

## 🛠️ HOW

### 06 Method

| Step | Task | Tools |
|---|---|---|
| 🟪 Collect | ① Monthly KRW/USD and JPY/USD → KRW per 100 JPY ② Monthly Korean visitors to Japan ③ (Should) monthly Korean departures | See **Data sources** below ✅ all three secured |
| 🟦 Clean | Join on month, label periods (normal/boycott/COVID/reopening), YoY | pandas |
| 🟦 Analyze | ① **Log-log regression** on normal periods: log(visitors) ~ log(rate) + month dummies → slope = elasticity ② 0–6 month lag correlation ③ Japan share | pandas · statsmodels |
| 🟦 Visualize | Trend → dual axis, comparison → bars, relationship → scatter + fit | Plotly |
| 🟩 Dashboard | One HTML file | Claude Code |

**📂 Data sources (✅ secured 2026-12-10)**

| Data | Source | Period | Definition |
|---|---|---|---|
| 💴 Exchange rate | FRED `EXKOUS` (KRW/USD) and `EXJPUS` (JPY/USD) monthly averages → KRW per 100 JPY = KRW/USD ÷ JPY/USD × 100 | 2015-01 to 2026-11 | Monthly average |
| ✈️ Korean visitors to Japan | Japan Ministry of Justice **immigration statistics** monthly report (e-Stat code 00250011), "foreign entrants by nationality", Korea row | 2015-01 to **2026-09** (141 months, no gaps) | **New entrants = all entrants − re-entrants** (excludes Korean residents of Japan → close to travelers). 2–4% below JNTO counts (no cruise shore passes) |
| 🛫 Korean departures | Korea Culture & Tourism Institute **Tourism Knowledge Information System**, departure statistics | 2015-01 to 2026-10 | Korean nationals departing (excl. overseas Koreans) |

- Raw files and collection scripts live in `data/raw/` and `analysis/`.

💡 **Elasticity in plain words:** "when the rate moves 1%, visitors move X%". In a log-log regression the slope is that X directly. An elasticity of −1.5 means a 10% pricier yen cuts visitors by 15%.

### 07 Design guide

| Area | Rule |
|---|---|
| 🎨 Color | **Navy for visitors + coral for the rate**, shocks as light shading; no dull grey/blue palette |
| 📐 Layout | One screen at 100%: KPIs → trend → detail |
| 📊 Charts | Trend → line, comparison → bar, relationship → scatter; tooltips everywhere |
| 🔤 Text | **Chart title = insight**, units (KRW per 100 JPY, visitors), period and source shown, bold emphasis |

### 08 Constraints

| Constraint | Detail | Fallback |
|---|---|---|
| 📂 Data | JNTO site returns 403 from this environment; visitor data ends 2026-09 | ✅ Replaced with Japan immigration statistics; analyze through 2026-09 |
| 🔧 Tools | No Python installed on this PC | Install Python for pandas, or aggregate in JavaScript inside the HTML |
| 🟥 Shocks | 2019-07 boycott, 2020-03 to 2022-09 COVID entry limits, 2022-10 visa-free reopening | Estimate elasticity on **normal periods only**; mark shocks separately |
| 🟧 Causality | Moving together ≠ cause (routes, LCCs, social media trends matter too) | Say "associated", control seasonality, back it with Japan share and country comparison |
| ⏰ Time | Two days | Three Musts first; simulator only if time allows |

---

## 🚀 Service vision (after the course · optional)

💡 **In plain words:** this class builds only the **analysis + dashboard**. Thinking through "what if it became a service?" gives the talk a strong last slide and keeps a real business idea open.

**Why "travel value", not "FX alerts"**

| | Judgment |
|---|---|
| ❌ FX alerts | Banks and fintech apps already do it for free → can't compete |
| ✅ Our edge | The analysis links **FX → travel demand** (elasticity): "how much cheaper is it to go now / when will crowds come" |

**Service candidates**

| | Service | Customer | Revenue | Difficulty |
|---|---|---|---|---|
| ⭐ B2C | **"Go now?" travel value index**: per country, "at today's rate travel is __% cheaper than usual" + alerts | Koreans in their 20s–30s planning trips | **Affiliate fees** on FX, flights, hotels | 🟩 |
| ⭐ B2B | **Travel demand outlook report**: FX-based demand change by destination | Small travel agencies, travel-commerce marketing teams | Monthly report subscription / API | 🟨 forecast accuracy must be validated |
| B2B extension | Inbound version: weak KRW → foreign visitors | Duty-free, retail districts, local governments | Consulting-style reports | 🟥 needs more data |

```mermaid
flowchart LR
  A["1️⃣ Class, 2 days<br/>Japan analysis + dashboard<br/>value-index MVP"] --> B["2️⃣ 1–2 weeks<br/>more currencies<br/>USD · EUR · THB · VND"] --> C{"3️⃣ Validate demand<br/>landing page<br/>alert sign-ups"}
  C -- "traction" --> D["4️⃣ Affiliate revenue<br/>→ B2B reports"]
  C -- "weak" --> E["📚 Wrap up as portfolio<br/>write learnings"]
  classDef step fill:#A5D8FF,stroke:#1971C2,stroke-width:2px,color:#212529
  classDef q fill:#FFE066,stroke:#E67700,stroke-width:2px,color:#212529
  classDef good fill:#8CE99A,stroke:#2B8A3E,stroke-width:2px,color:#212529
  classDef key fill:#FFC078,stroke:#D9480F,stroke-width:2px,color:#212529
  class A,B step
  class C q
  class D good
  class E key
  linkStyle default stroke:#495057,stroke-width:2px
```

**Adding currencies:** 🟩 FX and the value index are easy (FRED has USD, EUR, THB, VND… in the same format). 🟥 Visitors by destination (elasticity) are hard — every country publishes differently, and Korea's "departures by destination" query returned nothing. → Value index across currencies first; demand analysis starts with Japan.

**Validation metrics (growth lens)**

| Stage | Metric |
|---|---|
| Interest | Landing page visit → **alert sign-up rate** |
| Activation | Weekly return rate, views by country (→ B2B report input) |
| Revenue | Affiliate click-through → booking conversion |

**⚠️ Before commercializing**
- **No FX direction forecasts or investment advice.** Stay with facts ("how cheap is it now vs. the past"); get expert review before monetizing.
- **Check reuse terms** of FRED, e-Stat and the tourism statistics system before a public service. Current use is class/personal analysis.

---

## ✅ Success criteria

- [ ] Answer question ① in **one sentence with a number**
- [ ] The three Must features work in one HTML file
- [ ] Three insights written as What → So what → Now what
- [ ] Shocks and causality limits stated on the dashboard
- [ ] One closing slide: "What if this became a service?" (value index · validation metrics)

🎤 **Interview line:** "I quantified the weak-yen effect on Japan travel as an **exchange-rate elasticity**, separating seasonality and shocks like COVID rather than relying on raw correlation, and turned it into a promo-timing decision."
