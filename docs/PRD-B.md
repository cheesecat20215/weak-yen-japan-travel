**English** | [한국어](PRD-B.ko.md)

# 📄 PRD version B — When the yen gets cheaper, how much does Japan travel grow? (based on my own draft)

> **What is this?** My own 6-section draft (✍️ **Original**) is kept as written. Under it: a PRD-style rewrite (📝 **Refined**) and the issues that will come up in practice (🔍 **Review notes**).
> Version A (Claude's draft) is in [PRD.md](PRD.md); the comparison is in [PRD-compare.md](PRD-compare.md).

| Item | Detail |
|---|---|
| Core question | Does a cheaper yen **really** increase Japan trips? If so, does **spending** rise too? |
| Deliverable | A dashboard that persuades at a glance + an **FX trend refreshed once a day** + an explanation of the data architecture |
| Users | 🏢 B2B: travel agencies that secure seats in advance · 🙋 B2C: travelers who want a cheaper Japan trip |

---

## 01 Overview and motivation

> ✍️ **Original:** the yen has weakened lately — so when it gets cheaper, how much more do people travel to Japan? The relationship between FX and departures. Data probably from Korean tourism statistics and Bank of Korea FX data.

💡 **In plain words:** turn the feeling that "the weak yen boosted Japan travel" into **a number**.

📝 **Refined**
- **Motivation:** since 2023, 100 JPY fell into the 800s KRW and Japan travel surged.
- **Need:** beyond "they moved together", the travel industry needs to know **how much** demand moves when the rate moves.
- **Data:** Korean tourism statistics (departures), **Bank of Korea FX (ECOS)**, Japanese visitor statistics

🔍 **Review notes**
- The analysis currently uses FRED (KRW/USD ÷ JPY/USD). The **Bank of Korea ECOS Open API** gives KRW per 100 JPY **daily**, free with an API key — more natural for a Korean audience, and required for the "FX trend" feature in section 03.

---

## 02 Problem to solve

> ✍️ **Original:** is there really a correlation? If so, and people go, did spending rise or fall? What else does FX affect?

💡 **In plain words:** two questions — ① do more people go? ② do they spend more once there?

📝 **Refined**

| Question | Detail | Status |
|---|---|---|
| 🟨 Q1 Link | Does a cheaper yen really increase visitors? By how much? | ✅ Answered: since 2024, **yen −10% ↔ about +16%** |
| 🟨 Q2 Spending | When visitors rise, does **per-capita and total spending** rise or fall? | 🆕 **New question**, needs extra data |
| 🟨 Q3 Other drivers | Big factors besides FX (boycott, COVID, LCCs)? | ✅ Covered in the analysis |

🔍 **Review notes — spending data candidates (not yet collected)**
- 🇯🇵 Japan Tourism Agency "Consumption Trend Survey for Foreigners Visiting Japan": **per-capita travel spending by nationality (JPY)**, quarterly
- 🇰🇷 Bank of Korea "residents' card spending abroad": quarterly, not split by country
- ⚠️ The same yen spending per person means **fewer won** spent (the yen is cheaper). Decide first whether "did spending rise" is measured **in JPY or KRW**.

---

## 03 Key features

> ✍️ **Original:** it must be intuitive and persuasive at first glance. Real-time collection or live FX quotes would be nice, but that costs money — so at least a macro view of FX changes every 6 hours, 12 hours or daily.

💡 **In plain words:** real-time is expensive, so fetch the rate **on a schedule (batch)** and show the trend.

📝 **Refined**

| Priority | Feature | Detail |
|---|---|---|
| 🟥 Must | One-glance conclusion | Title line + 4 KPIs: "yen −10% → visitors +○%" |
| 🟥 Must | FX × visitors trend | Long-run monthly view (✅ in the current dashboard) |
| 🟧 Should | **FX trend (refreshed daily)** | Last 90 days of daily KRW per 100 JPY + a "○% vs 5-yr avg" badge |
| 🟧 Should | Spending change | Quarterly per-capita spending in both JPY and KRW |
| 🟦 Could | Last-updated stamp | "Last updated: 2026-12-10 09:00" (proves the automation) |

🔍 **Review notes — 6 hours vs daily**
- Bank of Korea rates are published **once per business day**, so fetching every 6 hours returns the same number → **daily is enough**.
- Intraday quotes need paid data. Travel decisions span weeks, so **daily granularity is persuasive enough**.
- A ~1-minute GitHub Actions job once a day ≈ 30 minutes/month, well inside the 2,000-minute free quota.

---

## 04 Screen layout (KPIs)

> ✍️ **Original:** real-time data is costly, so hard to include. When a country's currency falls, do people really travel there, and does shopping/spending increase?

💡 **In plain words:** build the KPIs on two tracks — **"do more people go?"** and **"do they spend more?"**

📝 **Refined**

| Track | KPI | Benchmark |
|---|---|---|
| 👣 Travel | Korean visitors to Japan · Japan share | vs same month last year |
| 💴 FX | Today's KRW per 100 JPY | vs 5-yr average |
| 📈 Link | FX elasticity (yen −10% → visitors +○%) | since 2024 |
| 🛍️ Spending | Per-capita spending (JPY / KRW) · total | vs same period last year |

---

## 05 User scenarios

> ✍️ **Original:** B2B — FX matters a lot for airfares, so if the rate hits its low this year or in October, issue tickets early to lock in cheap inventory and sell it to customers. B2C — build an app where buying is much cheaper than Google or Naver flights.

💡 **In plain words:** 🏢 agencies use it to **decide how many seats to pre-buy**, 🙋 travelers use it to **decide when a trip is a good deal**.

```mermaid
flowchart LR
  F["💴 Weak-yen signal<br/>10% below 5-yr avg"] --> B1["🏢 B2B agency<br/>expects +16% demand"] --> B2["Pre-book seat blocks<br/>(volume decision)"] --> B3["✅ Sell in peak season"]
  F --> C1["🙋 B2C app user<br/>gets value alert"] --> C2["Japan vs other<br/>destinations"] --> C3["✅ Book via affiliate link"]
  classDef sig fill:#FFE066,stroke:#E67700,stroke-width:2px,color:#212529
  classDef b2b fill:#A5D8FF,stroke:#1971C2,stroke-width:2px,color:#212529
  classDef b2c fill:#D0BFFF,stroke:#6741D9,stroke-width:2px,color:#212529
  classDef good fill:#8CE99A,stroke:#2B8A3E,stroke-width:2px,color:#212529
  class F sig
  class B1,B2 b2b
  class C1,C2 b2c
  class B3,C3 good
  linkStyle default stroke:#495057,stroke-width:2px
```

🔍 **Review notes — where the business logic needs care**

| Original idea | The catch | Refined direction |
|---|---|---|
| "Pre-book when the rate hits its low" | You only know the low **after the fact**, and this project doesn't forecast FX | Use it for **volume**, not timing: "weak-yen period → demand +16% → block that many more seats" |
| Weak yen = cheaper flights | Flights from Korea are mostly priced in **KRW**; a weak yen can **raise** fares by boosting demand. The savings are mainly **on the ground** (hotels, food, shopping) | Pitch "**Japan itself is cheaper**", not "flights are cheaper" |
| Reaction timing | The response peaks in the **same month**, so acting after seeing the rate may be too late | Send an alert **the moment** the rate drops below the 5-yr average |
| B2C "much cheaper than Google/Naver" | Metasearch compares the same inventory; undercutting needs **own inventory** (B2B seat blocks) | Phase 1: **value alerts + affiliate fees**; phase 2: connect to B2B seat blocks |

---

## 06 How it's built — including the data architecture

> ✍️ **Original:** collect from Korean tourism stats, Bank of Korea FX and Naver/Google APIs. Explain how data is collected, processed and used. It'd be good to explain read/write and master/slave structure — most people will just "click" with Claude, but clicking while understanding the structure is different. E.g., MariaDB, MySQL, AWS, Google Cloud.

💡 **In plain words:** be able to say **"I asked for it this way because the architecture works like this"**, not just "AI built it".

### 📝 Data flow (collect → process → store → use)

| Step | What happens | Now (v0) | As a service (v2) |
|---|---|---|---|
| 🟪 Collect | Fetch public APIs and files | PowerShell scripts, run by hand | Scheduler runs it daily |
| 🟦 Process | Merge by month/day, compute the rate | `analyze.ps1` → CSV | Same logic in Python/SQL |
| 🟨 Store | Keep the results | CSV/JSON files (GitHub) | **Database** (MySQL, MariaDB, PostgreSQL) |
| 🟩 Use | Show it | Static HTML dashboard | App/dashboard reads the DB through an **API** |

### 📝 Primary/replica (formerly "master/slave")

💡 **In plain words:** split the database into **one write-only primary** and **several read-only replicas**. Writes happen once a day, reads thousands of times — so readers are spread across extra counters.

```mermaid
flowchart LR
  subgraph W["✍️ Writes (once a day)"]
    S["⏰ Scheduler<br/>GitHub Actions / Cloud Scheduler"] --> C["🐍 Collector<br/>ECOS & tourism APIs"]
  end
  C -->|INSERT| M[("🗄️ Primary DB<br/>writes")]
  M -->|replication| R1[("📖 Replica 1<br/>reads")]
  M -->|replication| R2[("📖 Replica 2<br/>reads")]
  subgraph RD["👀 Reads (thousands)"]
    A["📱 App / 🖥️ Dashboard"] --> API["🔌 API server"]
  end
  API -->|SELECT| R1
  API -->|SELECT| R2
  classDef w fill:#FFE066,stroke:#E67700,stroke-width:2px,color:#212529
  classDef db fill:#A5D8FF,stroke:#1971C2,stroke-width:2px,color:#212529
  classDef r fill:#8CE99A,stroke:#2B8A3E,stroke-width:2px,color:#212529
  class S,C w
  class M,R1,R2 db
  class A,API r
  linkStyle default stroke:#495057,stroke-width:2px
```

| Cloud | Service for primary/replica | Note |
|---|---|---|
| ☁️ AWS | **RDS** (MySQL, MariaDB, PostgreSQL) + Read Replicas | The most common, industry-standard setup |
| ☁️ Google Cloud | **Cloud SQL** (MySQL, PostgreSQL) + read replicas | Easy to pair with Cloud Scheduler |
| 🟢 Supabase | PostgreSQL + read replicas (paid plans) | Good free start, auto-generated API |

### 📝 What to use at each stage

| Stage | Architecture | Cost | When |
|---|---|---|---|
| **v0 (now)** | CSV + PowerShell + static HTML | Free | Analysis & portfolio |
| **v1** | GitHub Actions fetches ECOS FX **daily** → commits JSON → dashboard refreshes | Free (within quota) | When adding the "FX trend" feature |
| **v2** | **One** managed DB (Supabase/RDS) + API | Free to tens of dollars/month | When the app gets users and alerts |
| **v3** | Primary + **replicas** | + cost per replica | When reads outgrow one DB |

🔍 **Review notes**
- At today's scale (a few hundred rows, no users), primary/replica is **over-engineering**. The point is being able to say **when it becomes necessary** → interview angle.
- Naver/Google APIs: search volume (Naver DataLab "Japan travel") could be a **leading indicator**. Flight-price APIs are mostly partner-only or paid, so hard early on.
- GitHub Pages on a private repo needs a paid plan; for v1, make the repo public or pick other free hosting.
- The ECOS API key goes into **GitHub Secrets**, never the code.

---

## ✅ Success criteria for this version
- "Yen −10% → Japan trips +○%" is readable within **5 seconds** of opening the dashboard
- The FX trend **refreshes daily** and shows its last-updated time
- "Did spending rise?" is answered **in both JPY and KRW**
- The data architecture is explained as **stages v0 → v3**, including why v0 is right for now
