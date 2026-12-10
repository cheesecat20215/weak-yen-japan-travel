**English** | [한국어](PRD.ko.md)

# 📄 PRD — When the yen gets cheaper, how much does travel to Japan grow? (v2 · with results)

> **One-line summary:** By linking the KRW/JPY rate to monthly Korean visitors to Japan, I showed in numbers that **a 10% cheaper yen went with about 16% more Japan trips** (correlation **r = −0.78**, p < 0.001), and turned it into a web dashboard that refreshes every weekday plus a service design.

| Item | Detail |
|---|---|
| Version | v2 · 2026-12-10 (v1 plan → updated with results after the analysis and dashboard were built) |
| Deliverables | Six-page web dashboard (Home, Dashboard, Architecture, Roadmap, Competition, Tech explained) + slides and script + this PRD |
| Users | **Growth/marketing leads** at travel apps, airlines and agencies, plus individuals planning a Japan trip |
| Running cost | <b>$0 a month</b> today (within GitHub Actions' free tier) |

---

## ❓ WHY — Why build it

### 01 Overview and need

💡 **In plain words:** Plenty of news says "the weak yen made Japan travel explode", but nobody says **by how much**. I computed that number and checked statistically whether the relationship is real.

- **Background:** Since 2023 the won has bought 100 yen for as little as the 800s (a weak yen), and Japan became Koreans' No. 1 destination. Japan's share of Korean trips abroad rose from **23.8%** (2015–2018) to **31.8%** (2023 onward).
- **Limits of existing views:** Articles and charts only show that "both went up". The post-COVID **recovery of all travel** is mixed with the **weak-yen effect**, so you can't tell how much the exchange rate really mattered.
- **Value of this analysis:** Separating the FX effect as a number lets the travel industry **adjust demand forecasts and marketing budgets when the rate moves**, and lets individuals judge "how much better is it to go now than usual?"

### 02 Problem to solve

| Step | Detail |
|---|---|
| 🟪 Situation | **8.07 million** Korean visitors to Japan in Jan–Sep 2026, **+22.1%** on the same period last year (a record) |
| 🟥 Problem | Marketing teams don't know how much Japan demand will shift when the rate moves, so they set promotion budgets and timing **by gut feeling** |
| 🟨 Questions | ① If the yen gets 10% cheaper, by what % do visitors rise? ② Is the relationship real or chance? ③ How many months later does it show? ④ How big were non-FX shocks (boycott, COVID, visa-free reopening)? ⑤ Would a service built on this survive the market? |

**✅ Answers (2024-04 to 2026-09, 30 months)**

| Question | Answer |
|---|---|
| ① How much? | Elasticity **−1.40** (SE 0.21, R² 0.61) → yen −10% ≈ visitors **+16%** |
| ② Is it real? | Correlation **r = −0.78, p < 0.001** → hard to explain by chance. In months the yen was cheaper than a year earlier (11), visitors averaged **+27.7%**; in pricier months (19), **+9.3%** → about **3×**. In 2016–2019 the link was weak (r −0.17, p 0.27); low-cost carrier growth drove travel then |
| ③ When? | Strongest in the same month (1.40), down to 0.60 by month 6, less than half → **promote as soon as the yen drops** |
| ④ Shocks | Boycott 6-month average **−62%** YoY, COVID low of **10 visitors a month**, back to 2018 levels in 2023-07 |
| ⑤ Market | B2C alerts and affiliate revenue **low**, B2B **medium** as a free report, portfolio value **high** (→ 08 Constraints) |

---

## 🎯 WHAT — What to build

### 03 Feature spec

| Priority | Feature | Description | Q | Status |
|---|---|---|---|---|
| 🟥 **Must** | KPI cards | Visitors and YoY, today's rate vs 5-yr average, elasticity, Japan share | ① | ✅ |
| 🟥 **Must** | FX × visitors trend | Monthly 2015–2026, shock periods shaded | ④ | ✅ |
| 🟥 **Must** | **Cheap yen ↔ trips correlation chart** | Home: scatter + r and p + cheaper vs pricier months / Dashboard: trend ↔ correlation toggle | ② | ✅ new |
| 🟥 **Must** | Scatter + trend line | YoY changes, since 2024 vs 2016–2019 | ①② | ✅ |
| 🟧 Should | Lag analysis | Response size 0–6 months later | ③ | ✅ |
| 🟧 Should | Automated daily FX | Bank of Korea ECOS API, GitHub Actions on weekdays at 18:00 | — | ✅ (test key) |
| 🟦 Could | Travel value index | Slider "100 JPY = ○○ KRW" → discount vs 5-yr average + past-pattern visitor change | ① applied | ✅ |
| 🟦 Could | Competition & viability | Real competitors, positioning map, money math | ⑤ | ✅ |
| ⬜ Next | Total trip cost index | FX + flights + hotels → "Is now a good time for Japan?" | ⑤ | planned (v1.5) |

### 04 Screen layout (KPIs)

| 🟧 Korean visitors, Jan–Sep 2026 | KRW per 100 JPY (weekday refresh) | FX elasticity | Japan's share of trips abroad |
|:-:|:-:|:-:|:-:|
| **8.07M** (▲ 22.1%) | **819 KRW** (▼ 12.6% vs 5-yr avg 937) | **−1.40** (yen −10% → +16%) | **31.8%** (23.8% in 2015–2018) |

```
Home      ┌ Headline +16% ─────────┬ Today's yen + 90-day line ┐
          ├ 4 KPIs ─────────────────────────────────────────┤
          ├ 📈 Correlation scatter (r = −0.78) ┬ Proof panel  ┤  ← new
          ├ Is the data actually flowing? (auto/manual/planned) ┤
          └ 4 page cards ───────────────────────────────────┘
Dashboard ┌ 4 KPIs ─────────────────────────────────────────┐
          ├ ① Trend ⇄ 🔗 Cheap yen ↔ trips (toggle) ─────────┤  ← new
          ├ ② Scatter ─┬ ③ Lag ─┬ Value slider · insights ───┤
          └ Sources · method · caveats ──────────────────────┘
```

- KPI rule: **four numbers that answer the questions**, each with a **baseline** (same period last year, 5-yr average)
- Seasonality: Japan trips peak in Jan, Aug and Oct → every change is **vs the same month last year**
- 💰 Amounts are highlighted as yellow chips on every page

### 05 User scenario

```mermaid
flowchart LR
  U["👤 Travel-app growth manager B<br/>Deciding next quarter's Japan promo"] --> S1["Sees FX news<br/>opens Home"] --> S2["Today 100 JPY = 819 KRW<br/>12.6% below 5-yr avg"] --> S3["Checks the correlation<br/>r = −0.78, cheaper months +27.7%"] --> S4["Checks the lag<br/>strongest same month"] --> S5["✅ Decision<br/>raise the Japan ad budget<br/>this month"]
  classDef raw fill:#D0BFFF,stroke:#6741D9,stroke-width:2px,color:#212529
  classDef step fill:#A5D8FF,stroke:#1971C2,stroke-width:2px,color:#212529
  classDef good fill:#8CE99A,stroke:#2B8A3E,stroke-width:2px,color:#212529
  class U raw
  class S1,S2,S3,S4 step
  class S5 good
  linkStyle default stroke:#495057,stroke-width:2px
```

**Scenario:** B sees news about the weak yen and opens Home. 100 yen is 12.6% cheaper than the five-year average, and in months the yen got cheaper, visitors grew about 3× faster than in months it got pricier (r = −0.78). Because the response is strongest in the same month, B raises the Japan ad budget **this month** instead of waiting for next quarter.

---

## 🛠️ HOW — How to build it

### 06 Build method

| Step | Work | Tools | Status |
|---|---|---|---|
| 🟪 Collect | Daily FX (ECOS API, automated on weekdays), monthly visitors (e-Stat), departures (Tourism Knowledge Information System), monthly FX (FRED) | PowerShell · GitHub Actions | ✅ |
| 🟦 Prepare | Join by month, label periods (normal, boycott, COVID, reopening), YoY log changes | PowerShell | ✅ |
| 🟦 Analyse | ① **YoY log-difference regression** → elasticity ② **Pearson correlation + t-test (p-value)** ③ 0–6 month lags ④ Japan share | `analyze.ps1` | ✅ |
| 🟦 Visualise | Trend → bars + line, relationship → scatter + trend line, correlation → bars and line overlaid | Plotly · SVG | ✅ |
| 🟩 Publish | Six static HTML pages, public address via GitHub Pages | GitHub Pages | ✅ |

**📂 Data sources**

| Data | Source | Period | Refresh |
|---|---|---|---|
| 💴 Daily FX | Bank of Korea ECOS, KRW per 100 JPY | last 90 business days | 🟢 auto (weekdays 18:00) |
| 💴 Monthly FX | FRED `EXKOUS` ÷ `EXJPUS` × 100 | 2015-01 to 2026-11 | 🟡 manual |
| ✈️ Korean visitors to Japan | Japan MOJ immigration statistics (e-Stat 00250011), new entrants = entrants − re-entrants | 2015-01 to 2026-09 | 🟡 manual (published 2–3 months late) |
| 🛫 Korean departures | Tourism Knowledge Information System, Korean outbound tourists | 2015-01 to 2026-10 | 🟡 manual |

💡 **Correlation in plain words:** a number from −1 to +1 for how closely two things move together; the further from 0, the stronger the link. The **p-value** is "the chance of seeing this much by luck if there were really no link"; below 0.05, chance is hard to believe. Elasticity (the slope) says "how much"; correlation says "how reliably they move together".

**💰 Monthly cost by stage**

| Stage | Setup | Monthly cost |
|---|---|---|
| v1 (today) | GitHub Actions + static HTML | <b>$0</b> |
| v1.5 | + total trip cost index, web-push and email alerts | <b>$0</b> |
| v2 | AWS: API + one DB + daily ingestion | <b>$20–30</b> (+ message fees) |
| v3 | DB redundancy, cache, five security layers | <b>$60–100</b> |

### 07 Design guide

| Area | Rule |
|---|---|
| 🎨 Colour | **Teal (visitors, good signals) + mustard (FX, money) + sage (secondary)**. No common grey/blue or coral/navy |
| 📐 Layout | Dashboard fits one 100% screen (1440×900): KPIs → trend → details |
| 📊 Charts | Trend → bars + line, relationship → scatter, correlation → with an r/p badge. Tooltips required |
| 🔤 Text | **Chart title = the insight** (e.g. "In months the yen was cheaper than a year earlier, Japan trips grew faster"), units, period and source shown, a 💡 plain-words line |
| 💰 Money | Highlighted as yellow chips on every page |
| 🌐 Language | Korean and English together; numbers must match in both |

### 08 Constraints

| Constraint | Detail | Response |
|---|---|---|
| 📂 Data lag | Japan's statistics come out 2–3 months late (latest 2026-09) | Monthly data stays manual; only daily FX is automated |
| 🔑 API key | Collection currently uses the ECOS **test key** | Register a real key in the repo's Secrets (never in code) |
| 🟥 Shock periods | Boycott, COVID and visa-free reopening → big moves unrelated to FX | Analyse **from 2024-04 only** (when the year-earlier comparison is also normal) |
| 🟧 Causality | r = −0.78 still isn't proof of cause (fuel surcharges, low-cost seats, social-media trends) | Say "association", remove seasonality, compare with 2016–2019, add controls next |
| 📏 Sample size | 30 months → estimation error (SE 0.21; 2025+ only gives −1.18) | Recompute as each month's data arrives |
| ⚔️ Competition | Toss, KakaoBank and Travel Wallet offer target-rate alerts **for free**; Google Flights sends free price alerts | Narrow to a **total trip cost index** (FX + flights + hotels) and **validate demand with 100 sign-ups** on a landing page before an app |
| 💸 Revenue | ~₩7,500 commission per hotel booking → ₩1M a month needs 133 bookings (6,700–13,300 clicks) | Focus on portfolio value; test affiliate revenue only once demand is proven |
| ⚖️ Regulation | KakaoTalk AlimTalk needs a business registration, privacy consent and ad disclosure | Start with web push and email; **no FX forecasts or investment advice** |

---

## ✅ Success criteria

- [x] Answer ① in one sentence with a number: "yen −10% → about +16% Korean visitors to Japan (since 2024-04)"
- [x] Answer ② statistically: r = −0.78, p < 0.001, cheaper months +27.7% vs pricier +9.3%
- [x] Write insights as What → Why → So what → Now what
- [x] State shock periods and the limits of causal reading on screen
- [x] Anyone can view it at a public address (GitHub Pages)
- [ ] Register a real ECOS key
- [ ] Total trip cost index (v1.5) + demand validation with 100 landing-page sign-ups

🎤 **Interview line:** "I quantified the link between the weak yen and Japan travel as an **FX elasticity of −1.40**, separating seasonality and shocks like COVID, confirmed it wasn't chance with a **correlation of −0.78 (p < 0.001)**, and turned the finding that the response peaks in the same month into a promotion-timing decision."
