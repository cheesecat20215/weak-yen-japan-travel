**English** | [한국어](PRD-compare.ko.md)

# ⚖️ PRD comparison — version A (Claude's draft) vs version B (my own)

💡 **In plain words:** A is strong on **"getting the analysis right"**, B on **"making it run as a service"**. Together they make a PRD that runs from analysis → automation → business.

| | 📘 Version A | 📗 Version B |
|---|---|---|
| File | [PRD.md](PRD.md) | [PRD-B.md](PRD-B.md) |
| Lens | Analyst: "is the number right?" | Planner/founder: "what do we do with it?" |
| One line | Estimate the FX elasticity precisely and isolate shocks | Look at FX's effect on travel **and spending**, and design auto-refresh and the data architecture |

---

## 1. Section-by-section

| Section | 📘 A | 📗 B | Verdict |
|---|---|---|---|
| 01 Motivation | The gap: articles never say "how much" | Weak yen felt → confirm with numbers | 🟰 Similar · A frames the gap more sharply |
| 02 Problem | 4 questions (elasticity, lag, shocks, share) | 2 questions (link, **spending**) | 📗 **B adds a new question (spending)** · 📘 A is more specific |
| 03 Features | 7 items in Must/Should/Could, analysis charts | **Daily FX refresh**, intuitiveness | 📗 **B: a new automation axis** · 📘 A: clear priorities |
| 04 KPIs | 4, each with a benchmark | Two tracks: travel + **spending** | 🟰 Best combined |
| 05 Scenarios | One: growth manager's budget decision | Two: **B2B pre-buying + B2C app** | 📗 **B is far more concrete on business** · ⚠️ logic needs work |
| 06 How it's built | Tools and data sources (✅ secured) | **Collect→store→use, primary/replica, clouds** | 📗 **B: a strong interview differentiator** · 📘 A: data actually in hand |
| 07 Design | Color, layout and chart rules | None | 📘 A |
| 08 Constraints | Blocked data, shocks, causal interpretation | Mainly cost (real-time) | 📘 A sees more risks |
| Service vision | Value index, staged roadmap, currency expansion | B2B/B2C revenue models | 🟰 B: revenue logic, A: staged plan |

---

## 2. What only one version has

### 📗 Only in B (what A missed)
1. 🛍️ **The spending question:** "do they spend more?" matters to travel and retail alike; A only counted visitors.
2. ⏰ **A sense of refresh cadence:** "real-time is expensive, so batch" is a practitioner's call → made concrete as a daily auto-refresh.
3. 🏢 **B2B pre-buying scenario:** ties into the agency **seat-block** model, so the money flow is visible.
4. 🗄️ **Explaining the data architecture:** "click with Claude, but understand the structure" is the strongest differentiator for an analyst interview in the AI era.

### 📘 Only in A (what B missed)
1. 🎯 **A defined answer format:** "yen −10% → +○%", "how many months later" — the shape of the result was set up front.
2. 🟥 **Isolating shocks:** without excluding the boycott and COVID the conclusion is wrong — this is exactly why the first model's sign flipped.
3. ⚠️ **Causation vs association:** spelled out in the document.
4. ✅ **Data actually secured:** sources, periods and definitions written down, and the analysis is done.

---

## 3. What to fix in B's ideas

| Original | Why fix | Direction |
|---|---|---|
| FX every 6 or 12 hours | Bank of Korea reference rates come out once a day | **Daily** is enough |
| Pre-buy at the lowest rate | The low is only known afterward (can't forecast) | Use it for **volume**, not timing |
| Weak yen = cheaper flights | Fares are in KRW and can rise as demand grows | Switch the message to "**on-the-ground costs** are cheaper" |
| Cheaper than Google/Naver | Beating metasearch on the same inventory needs your own inventory | Phase 1: **alerts + affiliate fees** |
| Master/slave | Over-engineered at this scale; the current term is "primary/replica" | Explain **when** it's needed via stages v0→v3 |

---

## 4. Recommendation: the merged plan

```mermaid
flowchart LR
  A1["📘 A's backbone<br/>questions · shock isolation · causal care"] --> F["⭐ Final PRD"]
  B1["📗 B's extensions<br/>spending · auto-refresh · B2B/B2C · architecture"] --> F
  F --> O1["① Analysis<br/>✅ done (elasticity −1.40)"]
  F --> O2["② Spending analysis<br/>🆕 Japan Tourism Agency data"]
  F --> O3["③ v1 automation<br/>🆕 ECOS once a day"]
  F --> O4["④ Architecture story<br/>✅ structure page + v0–v3"]
  classDef a fill:#A5D8FF,stroke:#1971C2,stroke-width:2px,color:#212529
  classDef b fill:#8CE99A,stroke:#2B8A3E,stroke-width:2px,color:#212529
  classDef f fill:#FFE066,stroke:#E67700,stroke-width:2px,color:#212529
  classDef o fill:#D0BFFF,stroke:#6741D9,stroke-width:2px,color:#212529
  class A1 a
  class B1 b
  class F f
  class O1,O2,O3,O4 o
  linkStyle default stroke:#495057,stroke-width:2px
```

| Order | Task | From | Difficulty |
|---|---|---|---|
| 1 | Keep the current analysis and dashboard | 📘 A | ✅ Done |
| 2 | **Daily ECOS FX auto-collection** (GitHub Actions) + "last 90 days" chart | 📗 B | 🟢 Easy: just needs an API key |
| 3 | **Spending analysis:** per-capita spend in JPY vs KRW | 📗 B | 🟡 Medium: data first |
| 4 | Final presentation slide: B2B/B2C scenarios + v0→v3 architecture | 📗 B + 📘 A | 🟢 Easy |

🎤 **Interview line:** "I kept analytical rigor as the baseline — isolating shocks, being careful about causation — and on top of that designed auto-refresh, the data architecture and a revenue model, so the analysis leads into a service."
